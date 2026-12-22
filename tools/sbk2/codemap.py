#!/usr/bin/env python3
"""The static code map: functions, object files, jump tables, data references.

    python3 tools/sbk2/codemap.py            write config/sbk2/functions.csv, print a summary
    python3 tools/sbk2/codemap.py --check    rebuild it and compare with the committed file

A function starts at a call's target, or at the first word after a return that
no branch or jump table of the function before it reaches past. The assembler
pads each object file's code to 16 bytes, so zero words between a return and
the next function are the end of an object file; a boundary that needed no
padding is not seen, and two such objects stand as one here.

Addresses are the tools' own (rom.py): an overlay's carry its number. Where code
names an address that several overlays share, the one meant is the one where a
function starts there, or the one the rest of the function speaks of.

load() gives the map to the other tools, cached under build/ by the hash of
this file.
"""
import bisect
import collections
import csv
import hashlib
import os
import pickle
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'sbk'))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mips  # noqa: E402
import rom  # noqa: E402

LIBRARY = [(0x800750E0, 0x80084820)]      # Nintendo's library and the compiler's own
CODE_END = 0x800845F0                     # the main program's text goes on with microcode for the RSP: data
UNCALLED = [0x800844D0]                   # starts nothing calls and no padding shows: __moddi3


class Func:
    """va, size (bytes, padding left out), end (next start), obj (index of its
    object file), seg (its segment), lib (library), ins (decoded), refs {index: address}
    for each low half that completes an address, his {index: address} for the
    lui of each, tables [(jr index, table address, [targets])], calls [address],
    unsure [real address] what no single overlay could be found for."""


def decode(w, va):
    i = mips.decode(w, va)
    if i.m in ('j', 'jal'):
        i.target = 0x80000000 | i.target & 0x0fffffff
        if i.m == 'j' and rom.holds(rom.seg(va), i.target):
            i.target = rom.key(rom.seg(va).n, i.target)
    return i


def _tables(ins):
    """jump tables: jr reg after lui/addu/lw from sltiu's bound."""
    out = []
    for k, i in enumerate(ins):
        if i.m != 'jr' or i.rs == 31:
            continue
        lw = next((j for j in range(k - 1, max(-1, k - 6), -1) if ins[j].m == 'lw' and ins[j].rt == i.rs), None)
        if lw is None:
            continue
        base, low = ins[lw].rs, ins[lw].imm
        n = next((ins[j].uimm for j in range(lw - 1, max(-1, lw - 20), -1) if ins[j].m == 'sltiu'), None)
        hi = next((j for j in range(lw - 1, max(-1, lw - 8), -1) if ins[j].m == 'lui' and ins[j].rt == base), None)
        if hi is None:                                          # the table's address kept in a register across a loop
            add = next((ins[j] for j in range(lw - 1, max(-1, lw - 8), -1) if ins[j].m == 'addu' and ins[j].rd == base), None)
            for r in [x for x in ((add.rs, add.rt) if add else ()) if x != base]:
                j = next((j for j in range(lw - 1, -1, -1) if ins[j].m == 'addiu' and ins[j].rt == r and ins[j].rs == r), None)
                h = None if j is None else next((q for q in range(j - 1, -1, -1) if ins[q].m == 'lui' and ins[q].rt == r), None)
                if h is not None:
                    hi, low = h, low + ins[j].imm
                    break
        if hi is None or n is None:
            continue
        s = rom.seg(i.pc).n
        va = rom.key(s, (ins[hi].uimm << 16) + low)
        if rom.in_image(va):
            out.append((k, va, [rom.key(s, w) for w in rom.words(va, n)]))
    return out


def text_end(s):
    return CODE_END if s.n == 0 else rom.key(s.n, s.text)


def leftover(ins, va, end):
    """Is this the way out the compiler still puts after an endless loop?
    Registers taken back from the stack, jr ra, the frame given back: nothing
    calls it and nothing gets there; it belongs to the function before."""
    back = False
    while va + 4 < end:
        i = ins[va]
        if i.m == 'jr':
            d = ins[va + 4]
            return i.rs == 31 and back and d.m == 'addiu' and d.rt == d.rs == 29 and d.imm > 0
        if i.kind != 'load' or i.rs != 29:
            return False
        back = True
        va += 4
    return False


def starts_of(s, ins, calls):
    """-> (starts, pads) of one segment"""
    lo, end = rom.key(s.n, s.va), text_end(s)
    va = lo + (0x50 if s.n == 0 else 0)
    starts, far = [lo] + ([va] if va != lo else []), va
    pads = {lo, va}
    while va < end:
        i = ins[va]
        if va in calls and va > starts[-1] and va >= far:
            starts.append(va)
        if i.kind == 'branch' or (i.m == 'j' and i.target > va and i.target - va < 0x8000):
            far = max(far, i.target)
        if i.m == 'jr' and i.rs != 31:
            a = starts[-1]
            for _, _, t in _tables([ins[x] for x in range(a, va + 4, 4)]):
                far = max([far] + t)
        if i.m in ('jr', 'eret', 'j') and far <= va + (4 if i.m != 'eret' else 0) and (i.m != 'jr' or i.rs in (31, 26, 27, 10)):
            n = va + (8 if i.m != 'eret' else 4)
            z = n
            while z < end and ins[z].w == 0:
                z += 4
            if z > n:
                pads.add(z)
            if z < end and z != starts[-1] and not (i.m == 'j' and i.target <= va and z not in calls and leftover(ins, z, end)):
                starts.append(z)
            va = far = z
            continue
        va += 4
    return starts, pads


def build():
    ins, by_seg = {}, []
    for s in rom.SEGS:
        lo = rom.key(s.n, s.va)
        for k, w in enumerate(rom.words(lo, (s.text - s.va) // 4)):
            ins[lo + 4 * k] = decode(w, lo + 4 * k)
    named = collections.defaultdict(set)                       # segment -> real targets it calls
    for va, i in ins.items():
        if i.m == 'jal':
            named[rom.seg(va).n].add(i.target)
    found = {}
    for s in rom.SEGS:
        calls = set()
        for n, ts in named.items():
            for t in ts:
                if s.va <= t < s.text and rom.choices(t, n) == [s.n]:
                    calls.add(rom.key(s.n, t))
        if s.n == 0:
            calls = {a for a in calls | set(UNCALLED) if a < CODE_END}
        st, pads = starts_of(s, ins, calls)
        found[s.n] = (sorted(set(st) | calls), pads)
    allst = {a for st, _ in found.values() for a in st}
    out, obj = [], 0
    for s in rom.SEGS:
        st, pads = found[s.n]
        end = text_end(s)
        for k, a in enumerate(st):
            f = Func()
            f.va, f.end, f.seg = a, st[k + 1] if k + 1 < len(st) else end, s.n
            e = f.end
            while e - 4 > a and ins[e - 4].w == 0:
                e -= 4
            if ins[e - 4].m in ('jr', 'j', 'jal') and e < f.end:
                e += 4
            f.size = e - a
            if a in pads and a % 16 == 0:
                obj += 1
            f.obj = obj
            f.lib = s.n == 0 and any(x <= a < y for x, y in LIBRARY)
            f.ins = [ins[x] for x in range(a, e, 4)]
            f.tables = _tables(f.ins)
            f.refs, f.his = _refs(f)
            out.append(f)
    for f in out:
        settle(f, allst)
    # what a function alone does not tell, its neighbours of the same object file or the callers may
    for _ in range(3):
        byobj = collections.defaultdict(collections.Counter)
        for f in out:
            byobj[f.obj].update(f.meant)
        for f in out:
            if f.unsure:
                settle(f, allst, byobj[f.obj])
    return out


def settle(f, starts, hint=None):
    """real addresses -> tool addresses, by the overlay the function speaks of"""
    if not hasattr(f, 'raw'):
        f.raw = (dict(f.refs), dict(f.his), [(k, i.target) for k, i in enumerate(f.ins) if i.m == 'jal'])
    refs, his, calls = f.raw
    every = [a for _, a in calls] + list(refs.values())
    votes = collections.Counter()
    for k, a in calls + [(k, a) for k, a in refs.items() if f.ins[k].m == 'addiu']:
        c = [n for n in rom.choices(a, f.seg) if rom.key(n, a) in starts]
        if len(c) == 1 and len(rom.choices(a, f.seg)) > 1:
            votes[c[0]] += 1
    f.meant = votes
    order = [n for n, _ in votes.most_common()] + [n for n, _ in (hint or collections.Counter()).most_common()]
    f.unsure = []

    def key(a, code):
        c = rom.choices(a, f.seg)
        if not c:
            return a
        if len(c) > 1:
            d = [n for n in c if rom.key(n, a) in starts] if code else []
            c = d if len(d) == 1 else [n for n in order if n in c][:1] or c
        if len(c) > 1:
            f.unsure.append(a)
        return rom.key(c[0], a)
    f.refs = {k: key(a, f.ins[k].m == 'addiu') for k, a in refs.items()}
    f.his = {}
    low = {}
    for k, a in refs.items():
        low.setdefault(a, f.refs[k])
    for k, a in his.items():
        f.his[k] = low.get(a, a)
    f.calls = []
    for k, a in calls:
        f.ins[k].target = key(a, True)
        f.calls.append(f.ins[k].target)


def _refs(f):
    """Follow lui values along the code, keeping a register's value into the
    blocks a branch enters, so a %lo in a delay slot or past a branch pairs
    with its %hi."""
    refs, his = {}, {}
    ins, base = f.ins, f.va
    idx = lambda t: (t - base) // 4 if base <= t < base + 4 * len(ins) else None
    state = {0: {}}
    k, cur = 0, {}
    pend = None
    for k, i in enumerate(ins):
        if k in state:
            m = state[k]
            cur = dict(m) if cur is None else {r: v for r, v in cur.items() if m.get(r) == v} | \
                {r: v for r, v in m.items() if r not in cur}
        elif cur is None:
            cur = {}
        w = None
        if i.m == 'lui':
            cur[i.rt] = (i.uimm << 16, k, True)
            w = -1
        elif i.m in mips.WIDTH or i.m == 'addiu':
            h = cur.get(i.rs)
            if h and h[2]:
                a = (h[0] + i.imm) & 0xffffffff
                if 0x80000000 <= a < 0x80400000 or 0xA4000000 <= a < 0xA4900000:
                    refs[k] = a
                    his[h[1]] = a
            if i.m == 'addiu':
                w = i.rt
            elif i.kind == 'load' and i.m not in ('lwc1', 'ldc1'):
                w = i.rt
        elif i.m == 'addu' and i.rs in cur and i.rs != 0 and cur[i.rs][2] and i.rd == i.rs:
            w = -1                                  # lui at; addu at,at,x; lw lo(at)
        elif i.m == 'addu' and i.rt in cur and i.rt != 0 and cur[i.rt][2] and i.rd == i.rt:
            w = -1
        elif i.w and i.kind not in ('branch', 'jump', 'ret', 'store', 'call') and i.m[0] not in 'mc' or i.m in ('mflo', 'mfhi', 'move'):
            w = i.rd if i.w >> 26 == 0 else i.rt
        elif i.m == 'mfc1':
            w = i.rt
        if w is not None and w >= 0:
            cur.pop(w, None)
        if pend is not None:                        # this was a delay slot
            t, stop, call = pend
            for x in t:
                j = idx(x)
                if j is not None and j > k - 1:
                    old = state.get(j)
                    state[j] = dict(cur) if old is None else {r: v for r, v in old.items() if cur.get(r) == v}
            if call:
                cur = {r: v for r, v in cur.items() if 16 <= r <= 23 or r == 30}
            pend = None
            if stop:
                cur = None
                if k + 1 not in state and k + 1 < len(ins):
                    state.setdefault(k + 1, {})
                continue
        if i.kind in ('branch', 'jump', 'call', 'ret'):
            t = [i.target] if i.kind == 'branch' or i.m == 'j' else []
            for q, _, tt in f.tables:
                if q == k:
                    t = tt
            pend = (t, i.m in ('b', 'j', 'jr'), i.kind == 'call')
    # one counter through two arrays: the offset of the other array (addiu K, zero, C)
    # is taken off the table's address, which then seems to lie in the code
    for k, a in refs.items():
        i = ins[k]
        if i.kind not in ('load', 'store') or k == 0 or ins[k - 1].m != 'addu' or not any(s.va <= a < s.text for s in rom.SEGS):
            continue
        for r in (ins[k - 1].rs, ins[k - 1].rt):
            last = next((x for x in reversed(ins[:k - 1]) if x.kind not in ('store', 'branch') and (x.rd if x.w and x.w >> 26 == 0 else x.rt) == r), None)
            if r != i.rs and last is not None and last.m == 'addiu' and last.rs == 0 and last.imm > 0:
                c = last.imm
                refs[k] = a + c
                his.update({h: a + c for h, b in his.items() if b == a})
                break
    return refs, his


_map = None


def load():
    global _map
    if _map is None:
        h = hashlib.sha1(b''.join(open(n, 'rb').read()
                                  for n in (os.path.abspath(__file__), mips.__file__, rom.__file__))).hexdigest()[:12]
        p = os.path.join(rom.BUILD, 'map-%s.pkl' % h)
        if os.path.exists(p):
            _map = pickle.load(open(p, 'rb'))
        else:
            sys.modules.setdefault('codemap', sys.modules[__name__])
            _map = build()
            os.makedirs(rom.BUILD, exist_ok=True)
            Func.__module__ = 'codemap'
            pickle.dump(_map, open(p + '.%d' % os.getpid(), 'wb'))
            os.replace(p + '.%d' % os.getpid(), p)
    return _map


def by_va():
    return {f.va: f for f in load()}


def containing(va):
    m = load()
    k = bisect.bisect_right([f.va for f in m], va) - 1
    return m[k] if k >= 0 and va < m[k].end else None


def rows():
    return [['%08X' % f.va, f.size, f.obj, 'library' if f.lib else 'boot' if f.va == rom.BASE else 'game', rom.SEGS[f.seg].name] for f in load()]


if __name__ == '__main__':
    p = os.path.join(rom.CONFIG, 'functions.csv')
    r = [['address', 'bytes', 'object', 'class', 'segment']] + [[str(c) for c in x] for x in rows()]
    if '--check' in sys.argv:
        ok = list(csv.reader(open(p))) == r
        print('functions.csv', 'agrees' if ok else 'DIFFERS')
        sys.exit(not ok)
    csv.writer(open(p, 'w', newline=''), lineterminator='\n').writerows(r)
    m = load()
    g = [f for f in m if not f.lib]
    print('%d functions, %d of the game in %d bytes, %d object files; %d library functions, %d bytes' % (
        len(m), len(g), sum(f.size for f in g), len({f.obj for f in g}), len(m) - len(g), sum(f.size for f in m if f.lib)))
    print('jump tables: %d; data and hardware references: %d; unpaired lui: %d' % (
        sum(len(f.tables) for f in m), sum(len(f.refs) for f in m),
        sum(1 for f in m for k, i in enumerate(f.ins) if i.m == 'lui' and 0x8000 <= i.uimm < 0x800C and k not in f.his)))
    u = [f for f in m if f.unsure]
    print('functions naming an overlay address no one overlay could be found for: %d' % len(u))
    for f in u:
        print('  %08X' % f.va, ' '.join('%08X' % a for a in sorted(set(f.unsure))[:8]))
