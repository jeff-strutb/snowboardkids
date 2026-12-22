#!/usr/bin/env python3
"""Certify a compiled function by running it against the original.

    python3 tools/sbk2/equiv.py                 every function graded, but not EXACT
    python3 tools/sbk2/equiv.py NAME|ADDRESS..  these functions
    python3 tools/sbk2/equiv.py FILE.c ...      every function of these files, graded or not
    python3 tools/sbk2/equiv.py --all           every graded function, EXACT ones too
        -v                                      what ran, what was stood in for, the inputs
        --seed N                                other states than the usual ones
        --trials N                              most states per round (default 6000)
        --jobs N                                processes at a time (default 10)
    python3 tools/sbk2/equiv.py --self N        N original functions, some of every segment,
                                                against byte copies of themselves elsewhere:
                                                all must agree (--self NAME.. for these)
    python3 tools/sbk2/equiv.py --plant N       N functions broken on purpose, one
                                                instruction each: how many are noticed
        --self                                  break copies of the original's functions
                                                instead of EXACT compiled ones

This is the first game's check, tools/sbk/equiv.py, with the same rules: what is
compared, what is not, how states are made and bred, what is stood in for and
what a verdict means are said at its head and hold here word for word. SAME is a
test over many states, not a proof over all; anything left in doubt is UNTESTED
and certifies nothing. This file holds what differs in this game.

MEMORY. The main program and, beside it, the overlays the function can see lie
at the addresses the game runs them at (sets()): those it is part of, those it
calls or names, and those its callees need. Where two of them would lie in one
place (80049CA8 calls into five courses) the rounds take turns. Memory no
overlay fills is made up like .bss. The machine has 8 MB; the compiled function,
the made-up records and the stack lie in the upper half, which the game never
touches. In half the states the frame's memory (ARENA) has room.

THE COMPILER. GCC's branch-likely runs its delay slot only when taken: so do the
interpreter and what is read off the code (reachable, Demand, Proof). Its moves
are addu with zero. s8 is one of the saved registers, which must all come back.
Outgoing arguments lie at the bottom of the frame and saved registers at its
top, the other way round than in the first game. The 64-bit divisions are calls
with a register pair each, compared and run like any other callee.

THE LIBRARY is config/sbk2/library.csv and class library of functions.csv. Its
functions that wait, switch threads or touch the machine are stood in for.

Results go to build/sbk2/equiv.csv, with the first game's columns and hash.
"""
import bisect
import collections
import concurrent.futures
import concurrent.futures.process
import copy
import csv
import ctypes
import functools
import hashlib
import multiprocessing
import os
import pickle
import random
import re
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import first  # noqa: E402
first.paths()
import codemap  # noqa: E402
import grade  # noqa: E402
import infer  # noqa: E402
import mips  # noqa: E402
import rom  # noqa: E402
import sym  # noqa: E402
base = first.module('equiv')

HERE = os.path.dirname(os.path.abspath(__file__))
LINK, DATA, OPAQUE, SP0, SLOT, ALL = base.LINK, base.DATA, base.OPAQUE, base.SP0, base.SLOT, base.ALL
REGION, REGIONSIZE, REGIONS = 0x80530000, 0x4000, 112           # equiv.c's made-up records
ARENA = 0x800A3564, 0x800A3568          # the next free byte of the frame's memory, and its end (func_8006F580)
JOBS = 10
files = []                              # the source files named on the command line


# ---------------------------------------------------------------- the original's code
def plain(ins):
    """GCC's move is addu with zero: called by its name, so that it is known for one"""
    for i in ins:
        if i.m == 'addu' and i.rt == 0:
            i.m = 'move'
        elif i.m == 'addu' and i.rs == 0:
            i.m, i.rs, i.rt = 'move', i.rt, 0
    return ins


def likely(i):
    """a branch whose delay slot runs only when it is taken"""
    return i.kind == 'branch' and i.m[-1] == 'l'


@functools.lru_cache(None)
def functions():
    infer.load()                        # it reads the moves in its own way
    fs = codemap.load()
    for f in fs:
        have = {k for k, _, _ in f.tables}
        f.tables = f.tables + [t for t in map(lambda k: table(f, k), [k for k, i in enumerate(f.ins) if i.kind == 'jump' and i.m == 'jr' and k not in have]) if t]
        plain(f.ins)
    return fs


def table(f, k):
    """a switch whose table's address was put in a register before a loop -> (index of jr, table, targets) or None"""
    back = lambda j, ok: next((x for x in range(j - 1, -1, -1) if ok(f.ins[x])), None)
    lw = back(k, lambda i: i.m == 'lw' and i.rt == f.ins[k].rs)
    add = lw is not None and back(lw, lambda i: i.m == 'addu' and i.rd == f.ins[lw].rs)
    n = lw is not None and back(lw, lambda i: i.m == 'sltiu')
    for r in (f.ins[add].rs, f.ins[add].rt) if add and n else ():
        j = back(add, lambda i: i.m == 'addiu' and i.rt == r)
        if j in f.refs:
            a = f.refs[j] + f.ins[lw].imm
            return k, a, [rom.key(f.seg, w) for w in rom.words(a, f.ins[n].uimm)]
    return None


@functools.lru_cache(None)
def libraries():
    p = os.path.join(rom.CONFIG, 'library.csv')
    named = {int(r['address'], 16) for r in csv.DictReader(open(p))} if os.path.exists(p) else set()
    return named | {f.va for f in codemap.load() if f.lib}


def reachable(f):
    """as the first game's, but that a likely branch not taken leaves its slot out"""
    bl = {b[0]: b for b in base._blocks(f)}
    known, work, ins, ret, went = {0: {0: frozenset([0])}}, [0], set(), False, set()

    def step(i, S, tests):
        d, v = base._value(i, S)
        if not d:
            return
        for r in [r for r, t in tests.items() if r == d or t[0] == d]:
            del tests[r]
        if i.m == 'slti' and i.rs != d:
            tests[d] = (i.rs, i.imm)
        if v is None:
            S.pop(d, None)
        else:
            S[d] = v
    while work:
        a = work.pop()
        _, e, br, succ = bl[a]
        S, tests = dict(known[a]), {}
        k = a
        while k < (e if br is None else br):
            i = f.ins[k]
            if i.kind == 'call' and k + 1 < len(f.ins):
                step(f.ins[k + 1], S, tests)
                for r in [r for r in S if r and not (16 <= r < 24 or r == 30)]:
                    del S[r]
                tests.clear()
                k += 2
                continue
            step(i, S, tests)
            k += 1
        ins |= set(range(a, e))
        if br is None:
            out = [(x, S) for x in succ]
        else:
            i = f.ins[br]
            slot = f.ins[br + 1] if br + 1 < len(f.ins) else None
            ins.add(br)
            ret |= i.kind == 'ret'
            if i.kind == 'branch':
                j = i
                if likely(i):
                    j = copy.copy(i)
                    j.m = i.m[:-1]
                two = base._ways(j, S, tests) if i.w >> 26 != 17 else [(True, dict(S)), (False, dict(S))]
                if i.m == 'b':
                    two = [(t, T) for t, T in two if t]
                went |= {(br, 2 if t else 1) for t, _ in two}
                ways = [((i.target - f.va) // 4 if t else br + 2, T, t or not likely(i)) for t, T in two]
            else:
                ways = [(x, dict(S), True) for x in succ]
            if slot is not None and (any(r for _, _, r in ways) or not ways):
                ins.add(br + 1)
            out = []
            for x, T, runs in ways:
                if slot is not None and runs:
                    step(slot, T, {})
                out.append((x, T))
        for x, T in out:
            if x not in bl:
                continue
            new = base._join(known[x], T) if x in known else T
            if x not in known or new != known[x]:
                known[x] = new
                work.append(x)
    trap = base.traps(f.ins)
    return ins - trap, ret, {(k, w) for k, w in went if k not in trap and (w == 2 or k + 2 not in trap)}


def sets_register(i, r):
    d = i.rd if i.w >> 26 == 0 else i.rt if i.kind not in ('store', 'branch') and (i.w >> 26 not in (17, 49, 53) or i.w >> 26 == 17 and i.rs == 0) else 0
    return bool(i.w) and d == r


def always_sets_v0(f):
    """does every path to a return set v0?"""
    bl = {b[0]: b for b in base._blocks(f)}
    sets = lambda i: i.kind == 'call' or sets_register(i, 2)
    seen, work = set(), [0]
    while work:
        a = work.pop()
        if a in seen or a not in bl:
            continue
        seen.add(a)
        _, e, br, succ = bl[a]
        if any(sets(i) for i in f.ins[a:e]):
            continue
        if br is not None:
            i = f.ins[br]
            if any(sets(x) for x in f.ins[br + 1:br + 2]):
                if not likely(i):
                    continue
                succ = [br + 2]                 # only the way that is taken has set it
            if i.kind == 'ret':
                return False
        work += succ
    return True


class Demand(base.Demand):
    def _sure(self, f):
        bl = {b[0]: b for b in self.bl[f.va]}
        good, work, out = {0: True}, [0], {}
        while work:
            a = work.pop()
            _, e, br, succ = bl[a]
            a0, k = good[a], a
            while k < e:
                i = f.ins[k]
                if i.kind == 'call' and k + 1 < len(f.ins):
                    out[k] = a0 or sets_register(f.ins[k + 1], 4)
                    a0, k = False, k + 2
                    continue
                a0, k = a0 or sets_register(i, 4), k + 1
            for x in succ:
                now = a0
                if br is not None and br + 1 < len(f.ins) and not (likely(f.ins[br]) and x == br + 2):
                    now = a0 or sets_register(f.ins[br + 1], 4)
                if x in bl and (x not in good or good[x] and not now):
                    good[x] = now and good.get(x, True)
                    work.append(x)
        return {k for k, g in out.items() if g}


class Proof(base.Proof):
    def _live(self, n):
        # Called once the frame is known: what callees get is what lies below
        # all the function reads back itself, saves or gives the address of.
        fr = next((-i.imm for i in self.ins[:40] if i.m == 'addiu' and i.rt == i.rs == 29 and i.imm < 0), 0)
        mine = [i.imm for i in self.ins if i.rs == 29 and (i.kind == 'load' or i.w >> 26 == 9 and i.rt != 29)]
        self.given = min([self.given] + [x - fr for x in mine if 0 <= x < fr])
        # A likely branch's slot is not sure to run: it reads, but ends no register's life.
        real = self.ins
        self.ins = [_reads(i) if k and likely(real[k - 1]) else i for k, i in enumerate(real)]
        try:
            return super()._live(n)
        finally:
            self.ins = real

    def step(self, S, i):
        """as the first game's, with bounds for the high half of a product: GCC divides by a constant so"""
        if i.m in ('mult', 'multu') and i.w >> 26 == 0:
            x, y = (self.ev(S, self.get(S, r))[:2] for r in (i.rs, i.rt))
            if i.m == 'multu':
                x, y = ((0, ALL) if a < 0 <= b else (a & ALL, b & ALL) for a, b in (x, y))
            p = [a * b >> 32 for a in x for b in y]
            super().step(S, i)
            S.reg[32] = self.fresh(base.bounds(min(p), max(p)) if max(p) <= base.MAX else base.TOP)
        else:
            super().step(S, i)

    def join(self, J, S, bound, widen):
        """As the first game's, but two like expressions meet in their parts. GCC
        puts a compare in the slot of the branch before, so that a place where
        ways meet lies between it and its own branch: it must stay a compare
        of the register it is of."""
        N, pair, mine = base.State({}, {}, {}), {}, set()

        def both(a, b):
            ra, r = self.ev(J, a), base.hull(self.ev(J, a), self.ev(S, b))
            if widen and r != ra:
                lo, hi, z, o, ne = r
                if lo < ra[0]:
                    lo = max(x for x in self.steps_ if x <= lo)
                if hi > ra[1]:
                    hi = min(x for x in self.steps_ if x >= hi)
                r = base.bounds(lo, hi, z if z == ra[2] else 0, o if o == ra[3] else 0, ne if ne == ra[4] else base.NONE)
            return r

        def one(a, b):
            if a is b and not a.leaves & bound:
                return a
            e = pair.get((a, b))
            if e is None:
                if a.op == b.op and a.op not in ('s', 'c', 'at') and all(x is y or isinstance(x, base.Expr) and isinstance(y, base.Expr) for x, y in zip(a.a, b.a)):
                    e = self.make(a.op, *[one(x, y) if isinstance(x, base.Expr) else x for x, y in zip(a.a, b.a)])
                else:
                    e = a if a in bound and a not in mine else self.fresh()
                    mine.add(e)
                pair[a, b] = e
                r = both(a, b)
                if r != base.TOP:
                    N.rng[e] = r
            return e
        for r in J.reg.keys() & S.reg.keys():
            N.reg[r] = one(J.reg[r], S.reg[r])
        for q in J.mem.keys() & S.mem.keys():
            if q[0] is None or not q[0].leaves & bound:
                N.mem[q] = one(J.mem[q], S.mem[q])
        for e in J.rng:
            if e not in N.rng and not e.leaves & bound:
                r = both(e, e)
                if r != base.TOP:
                    N.rng[e] = r
        changed = N.reg != J.reg or N.mem != J.mem or N.rng != {e: r for e, r in J.rng.items() if r != base.TOP}
        return N, frozenset(mine), changed


def _reads(i):
    two = i.w >> 26 == 0 or i.kind == 'store'
    return mips.decode(0xAC000000 | i.rs << 21 | (i.rt if two else 0) << 16, i.pc) if i.w else i


# ---------------------------------------------------------------- the memory a function runs in
def room(s):
    return s.va, max(s.end, s.bss)


def fits(n, have):
    a, b = room(rom.SEGS[n])
    return all(b <= c or d <= a for c, d in (room(rom.SEGS[k]) for k in have))


def with_(n, have):
    """have and segment n with what it sees, or None when they would not fit"""
    new = [k for k in rom.SEGS[n].sees if k not in have]
    return have + new if all(fits(k, have) for k in new) else None


@functools.lru_cache(None)
def sets(va):
    """-> the sets of segments to run a function in: one, or several to take turns with"""
    by = {f.va: f for f in functions()}
    f = by[va]
    own = list(rom.SEGS[f.seg].sees)
    own += [1] if 1 not in own else []                          # the counters are always there
    named = [rom.seg(a).n for a in f.calls if rom.seg(a)]
    named += [rom.seg(a).n for k, a in sorted(f.refs.items()) if rom.seg(a) and a not in by]
    out = []
    for n in dict.fromkeys(named):
        for k, s in enumerate(out or [own]):
            t = with_(n, s)
            if t is not None:
                out[k:k + 1] = [t]
                break
        else:
            t = with_(n, own)
            out += [t] if t else []
    out = out or [own]
    for j, s in enumerate(out):                                 # and what the callees need, the nearest first
        seen, work = {va}, collections.deque(f.calls)
        while work:
            a = work.popleft()
            if a in seen or a not in by:
                continue
            seen.add(a)
            s = with_(rom.seg(a).n, s) or s
            work += by[a].calls
        out[j] = s
    return [tuple(s) for s in out]


class Machine:
    """the interpreter, with a function's overlays put in place before each round"""

    def __init__(self, lib):
        self.lib, self.sets, self.turn, self.now = lib, [(0, 1)], 0, None

    def __getattr__(self, n):
        return getattr(self.lib, n)

    def wants(self, va):
        self.sets, self.turn = sets(va), 0
        self.put(self.sets[0])

    def put(self, s):
        if s != self.now:
            self.lib.eq_load((base.U32 * len(s))(*s), len(s))
            self.now = s

    def eq_run(self, job, result):
        self.put(self.sets[self.turn % len(self.sets)])
        self.turn += 1
        return self.lib.eq_run(job, result)


def here(a):
    """the tool address of a real one, by what is in memory now, or None"""
    now = base._lib.now if base._lib else (0, 1)
    return next((rom.key(n, a) for n in now if room(rom.SEGS[n])[0] <= a < room(rom.SEGS[n])[1]), None)


def fixed(a):
    """the word the original's constants hold at a real address, or None"""
    k = here(a)
    return rom.word(k) if k is not None and facts().constant[rom.seg(k).n] <= k and rom.in_image(k) else None


# ---------------------------------------------------------------- what the code says
class Facts:
    """What the machine code says about every function: cached by the hash of the tools."""

    def __init__(self):
        fs = functions()
        by = {f.va: f for f in fs}
        lib = libraries() & by.keys()
        d = Demand(fs)
        self.arg, self.ret, self.jmask, self.varargs, self.indirect = d.arg, d.ret, d.jmask, d.varargs, d.indirect
        self.callers = {k: sorted(v) for k, v in d.callers.items()}
        # functions whose address is taken: in code, or in any word of data that can mean one
        self.taken = {a for f in fs for a in f.refs.values() if a in by}
        for s in rom.SEGS:
            top = rom.key(s.n, s.text)
            self.taken |= {rom.key(n, w) for w in rom.words(top, (s.end - s.text) // 4) for n in rom.choices(w, s.n)} & by.keys()
        self.constant = self._constants(fs)
        bad = {va for va in lib if any(i.w >> 26 == 16 or i.m in ('cache', 'eret', 'll', 'sc', '.word') for i in by[va].ins)
               or any(0xA0000000 <= a < 0xC0000000 for a in by[va].refs.values())}
        more = True
        while more:
            more = {va for va in lib - bad if any(t in bad for t in by[va].calls)}
            bad |= more
        self.unfit = bad
        # those that store to their own frame only, and call none that do more
        pure = {f.va for f in fs if f.va not in bad and not any(
            i.kind == 'store' and i.rs != 29 or i.m in ('jalr', 'cache') or i.m == 'j' and not f.va <= i.target < f.end for i in f.ins)}
        more = True
        while more:
            more = {va for va in pure if any(t not in pure for t in by[va].calls)}
            pure -= more
        self.pure = pure
        self.never = {f.va for f in fs if not reachable(f)[1]}
        W = infer.load()
        self.kind, self.through = {}, {}
        for f in fs:
            for r in range(4):
                n = W.key.get(('arg', f.va, r))
                if n is None:
                    continue
                n = W.find(n)
                off = sorted({o & ~3 for o, x in n.fields.items() if 0 <= o < 0x400 and not x['strides'] and
                              any(u in mips.LOADS for u in x['use'])})
                self.through.setdefault(f.va, []).extend(r << 16 | o for o in off)
                at = [x[1] for x in n.roots if x[0] == 'at' and rom.in_data(x[1])]
                if n.kind != 'player' and at:
                    self.kind[f.va, r] = ('ptr', min(at))
                elif n.kind == 'player' or len(n.fields) > 1:
                    self.kind[f.va, r] = ('ptr', 0)

    @staticmethod
    def _constants(fs):
        """segment -> where its jump tables, literals and formats begin: they lie behind
        all its data, so behind the last word a store names"""
        out = {}
        for s in rom.SEGS:
            end = rom.key(s.n, s.end)
            here = [(a, f.ins[k].kind == 'store') for f in fs for k, a in f.refs.items() if rom.seg(a) is s and rom.in_data(a) and rom.in_image(a)]
            last = max([a for a, st in here if st], default=0)
            known = [a for f in fs for _, a, _ in f.tables if rom.seg(a) is s] + \
                [a for f in fs for k, a in f.refs.items() if rom.seg(a) is s and rom.in_data(a) and f.ins[k].m in ('ldc1', 'lwc1')]
            known += [a for a, st in here if not st and not a & 15 and re.match(rb'[ -~\n]*%[ -~\n]*\0', rom.bytes_(a, min(64, end - a)))]   # a format
            out[s.n] = min([a & ~15 for a in known if last < a < end], default=end)
        return out


def facts():
    if base._facts is None:
        sys.setrecursionlimit(100000)
        own = [os.path.join(HERE, n) for n in ('equiv.py', 'infer.py', 'codemap.py', 'rom.py')] + [base.__file__, mips.__file__]
        own += [p for p in [os.path.join(rom.CONFIG, 'library.csv')] if os.path.exists(p)]
        h = hashlib.sha1(b''.join(open(p, 'rb').read() for p in own)).hexdigest()[:12]
        p = os.path.join(base.OUT, 'facts-%s.pkl' % h)
        if os.path.exists(p):
            base._facts = pickle.load(open(p, 'rb'))
        else:
            os.makedirs(base.OUT, exist_ok=True)
            for n in os.listdir(base.OUT):
                if n.startswith('facts-'):
                    os.unlink(os.path.join(base.OUT, n))
            base._facts = Facts()
            pickle.dump(base._facts, open(p + '.%d' % os.getpid(), 'wb'))
            os.replace(p + '.%d' % os.getpid(), p)
    return base._facts


# ---------------------------------------------------------------- running
def start():
    """in each process: load the interpreter and tell it about the ROM"""
    if base._lib is not None:
        return
    lib = ctypes.CDLL(base.library())
    for k, c in enumerate((base.Job, base.Result, base.Sig)):
        if lib.eq_sizes(k) != ctypes.sizeof(c):
            raise SystemExit('equiv.c and equiv.py disagree on ' + c.__name__)
    F, t = facts(), sym.table()
    lib.eq_init(*ARENA)
    for s in rom.SEGS:
        n = s.end - s.va
        lib.eq_segment(s.n, rom.bytes_(rom.key(s.n, s.va), n), n, s.va, s.text - s.va, rom.real(F.constant[s.n]))
    for n, f in enumerate(functions()):
        s, a = base.Sig(), F.arg[f.va]
        for k in range(4):
            s.a[k] = a.get(4 + k, 0)
            s.f[k] = a.get(44 + k, 0)
        for k in range(8):
            s.st[k] = a.get(SLOT + 16 + 4 * k, 0)
        s.flags = (f.va in F.unfit) | (f.va in F.varargs) << 1 | (t.of(f.va, True) == 'osRecvMesg') << 2
        rd = F.through.get(f.va, [])[:24]
        s.nrd = len(rd)
        s.rd[:len(rd)] = rd
        if f.va in F.varargs:                   # only what every caller must give
            for k in range(2, 4):
                s.a[k] = 0
        lib.eq_func(n, f.va, ctypes.byref(s))
    for pc, m in F.jmask.items():
        lib.eq_jalr(pc, m)
    base._lib = Machine(lib)


def run(t):
    """one task -> a row for the table"""
    if not t.get('why'):
        functions()
        start()
        base._lib.wants(t['va'])
    return first_run(t)


class Linker(base.Linker):
    def target(self, y, add, me=None):
        v, lit = super().target(y, add, me)
        return rom.real(v), lit                 # the code holds the addresses the game runs at

    def words(self, name):
        """GCC jumps about in a function with j, which has a relocation: such a jump
        stays in the compiled copy, it must never land in the original"""
        ws, lits, at = super().words(name)
        s, e = self.g.fn[name]
        for o, t, y in self.g.rel:
            i = (o - s) // 4
            if t == 4 and s <= o < e and i < len(ws) and ws[i] >> 26 == 2 and self.o.syms[y]['type'] == 3:
                to = (struct.unpack_from('>I', self.g.text, o)[0] & 0x3ffffff) << 2
                if s <= to < e:
                    ws[i] = 0x08000000 | (LINK + to - s) >> 2 & 0x3ffffff
        return ws, lits, at


def itself(f):
    """a function as a byte copy of itself; its own jumps go to the copy, as its jump tables do"""
    t = first_itself(f)
    for k, i in enumerate(f.ins):
        if i.m == 'j' and f.va <= i.target < f.va + 4 * len(f.ins):
            t['words'][k] = 0x08000000 | (LINK + i.target - f.va) >> 2 & 0x3ffffff
    return t


def spell(a):
    """a real address, as something to look for"""
    a &= ALL
    if REGION <= a < REGION + REGIONS * REGIONSIZE:
        o = (a - REGION) % REGIONSIZE - 0x800
        return 'made-up record %d%s0x%X' % ((a - REGION) // REGIONSIZE, '+' if o >= 0 else '-', abs(o))
    for lo, hi, how in ((LINK, LINK + 0x40000, 'the copy+0x%X'), (DATA, LINK + 0x80000, 'its own data+0x%X'), (SP0, SP0 + 0x100, 'stack parameter at entry sp+0x%X')):
        if lo <= a < hi:
            return how % (a - lo)
    if OPAQUE <= a < OPAQUE + 0x1000:
        return 'made-up routine %d' % ((a - OPAQUE) // 16)
    if 0x80700000 <= a < SP0:
        return 'a local (entry sp-0x%X)' % (SP0 - a)
    k = a if a >> 24 != 0x80 else here(a)
    if k is None or rom.seg(k) is None:
        return '%08X' % a
    t = sym.table()
    if rom.in_text(k):
        F = codemap.containing(k)
        return t.of(F.va, True) + ('+0x%X' % (k - F.va) if k != F.va else '') if F else '%08X' % k
    v = names_at()
    n = bisect.bisect_right(v, k) - 1
    if n >= 0 and k - v[n] < 0x40:
        return t.of(v[n]) + ('+0x%X' % (k - v[n]) if k != v[n] else '')
    return 'D_%08X' % k


@functools.lru_cache(None)
def names_at():
    return sorted(a for a in sym.table().name if rom.in_data(a))


def pool(fn, jobs):
    """in order of completion, over at most JOBS processes"""
    facts()
    base.library()
    if len(jobs) == 1:
        yield fn(jobs[0])
        return
    ctx = multiprocessing.get_context('fork')
    late = []
    with concurrent.futures.ProcessPoolExecutor(min(JOBS, os.cpu_count() or 4, max(1, len(jobs))), mp_context=ctx) as p:
        to = {p.submit(fn, x): k for k, x in enumerate(jobs)}
        for f in concurrent.futures.as_completed(to):
            try:
                r = f.result()
            except concurrent.futures.process.BrokenProcessPool:
                late.append(to[f])
                continue
            yield r
    for k in sorted(late):                  # a process died: find out over which job
        with concurrent.futures.ProcessPoolExecutor(1, mp_context=ctx) as p:
            try:
                yield p.submit(fn, jobs[k]).result()
            except concurrent.futures.process.BrokenProcessPool:
                raise SystemExit('the check itself crashed over %s' % (jobs[k].get('name') if isinstance(jobs[k], dict) else jobs[k][0]))


# ---------------------------------------------------------------- the self test
def game(only):
    return [f for f in functions() if f.va not in libraries() and f.va != rom.BASE and (not only or f.va in only)]


def sample(fs, n, rnd):
    """n functions, a fair share of each segment but at least four"""
    by, out = collections.defaultdict(list), []
    for f in fs:
        by[f.seg].append(f)
    for s in by.values():
        rnd.shuffle(s)
        k = min(len(s), max(4, n * len(s) // len(fs)))
        out += s[:k]
        del s[:k]
    rest = [f for s in by.values() for f in s]
    rnd.shuffle(rest)
    return out + rest[:max(0, n - len(out))]


def selftest(n, opt, only):
    fs = game(only)
    pick = fs if only else sample(fs, n, random.Random(opt['seed'] + 1))
    rows = list(pool(run, [dict(itself(f), **opt) for f in sorted(pick, key=lambda f: -f.size)]))
    tell = lambda what, rs: print('%s: %d functions against copies of themselves: %d SAME, %d DIFFERS, %d UNTESTED; %d of %d instructions ran' % (
        what, len(rs), *[sum(r['verdict'] == v for r in rs) for v in ('SAME', 'DIFFERS', 'UNTESTED')],
        sum(r['covered'] for r in rs), sum(r['instructions'] for r in rs)))
    for s in rom.SEGS:
        mine = [r for r in rows if rom.seg(int(r['address'], 16)) is s]
        if mine:
            tell('  %-12s' % s.name, mine)
    tell('self test', rows)
    base.show([r for r in rows if only or r['verdict'] != 'SAME'])
    return any(r['verdict'] == 'DIFFERS' for r in rows)


# ---------------------------------------------------------------- the first game's check, with this game's parts in place
first_run, first_itself, first_graded, first_decode = base.run, base.itself, base.graded, mips.decode
base.HERE, base.__doc__ = HERE, __doc__
for part in (reachable, always_sets_v0, Demand, Proof, fixed, Facts, facts, start, run, Linker, itself, spell, pool, game, selftest):
    setattr(base, part.__name__, part)


class _Mips:
    """mips.py as the first game's check sees it: a move is called one"""

    def __getattr__(self, n):
        return getattr(mips, n)

    @staticmethod
    def decode(w, pc=0):
        return plain([first_decode(w, pc)])[0]


base.mips = _Mips()
source_hash, source_hashes = base.source_hash, base.source_hashes      # for progress.py


def graded():
    if files:
        gone = [p for p in files if not os.path.exists(p)]
        if gone:
            print('no such file, left out: ' + ' '.join(os.path.relpath(p, rom.ROOT) for p in gone), file=sys.stderr)
        return [r for p in files if p not in gone for r in grade.run(p)[0] if r['status'] not in ('NOWHERE', 'UNTAGGED') and r['address'] != '00000000']
    if not os.path.exists(grade.RESULT):
        raise SystemExit('no build/sbk2/grade.csv: run tools/sbk2/grade.py first, or name the C files')
    return first_graded()


base.graded = graded


def main():
    global JOBS
    a = sys.argv[1:]
    if '--jobs' in a:
        k = a.index('--jobs')
        JOBS = int(a[k + 1])
        del a[k:k + 2]
    files[:] = [os.path.abspath(x) for x in a if x.endswith('.c')]
    if files:
        codemap.load()
        a = [x for x in a if not x.endswith('.c')] + ['%08X' % va for p in files if os.path.exists(p) for va, _ in grade.tags(p)]
    sys.argv[1:] = ['0x' + x if re.fullmatch('[0-9A-Fa-f]{8}', x) else x for x in a]     # so that no address is taken for --self's N
    return base.main()


if __name__ == '__main__':
    import equiv
    sys.exit(equiv.main())
