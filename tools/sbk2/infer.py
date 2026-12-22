#!/usr/bin/env python3
"""Types and signatures read off the machine code, for the listings.

    python3 tools/sbk2/infer.py          print a summary of the records found

Every register is followed through each function as a constant, a pointer (a
record and an offset) or an index (a scaled unknown). Two pointers that the code
shows to be one and the same (an argument and its parameter, a stored and a
loaded field) have one record. What each access tells (offset, width, sign,
float, array stride) is kept on the record.

A task's work needs one rule of its own: what it holds depends on the routine
that runs the task, so a record goes from a routine to the ones it sets as the
task's next routine, and to what makes the task, never through the lists.
"""
import collections
import hashlib
import os
import pickle
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'sbk'))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import codemap  # noqa: E402
import mips  # noqa: E402
import rom  # noqa: E402

SCENE = {0x800693C4, 0x80069470, 0x800697CC, 0x8006982C, 0x8006983C}    # take a scene's routine, which has no parameter
SPAWN = {0x800699F4}                                                    # makes a task, gives its work
SET_UPDATE = {0x80069CC0, 0x80069CD0, 0x80069CE8}                       # another routine for the running task
WORK = {0x80069854, 0x800698BC}                                         # the running scene's own memory
PLAYER, PLAYER_MARK = 0xBE8, 0xB84          # a rider's record: its size, and a place only it reaches
SHARED = 6          # called from so many object files, a routine is a helper
OPAQUE = SCENE | SPAWN | SET_UPDATE | WORK | {0x8006A1C0, 0x8006A200, 0x8006A258, 0x8006A3FC, 0x80069E3C, 0x80069F94, 0x8006A0EC}


def _data(v, n):
    """a real address of initialised data or .bss, seen from segment n -> the tool address, or None"""
    v &= 0xffffffff
    if not 0x80000000 <= v < 0x80800000:
        return None
    c = [k for k in rom.choices(v, n) if rom.in_data(rom.key(k, v))]
    return rom.key(c[0], v) if len(c) == 1 or c and rom.SEGS[n].sees[-1] == c[0] else None


class Node:
    __slots__ = 'up fields users roots ident kind'.split()

    def __init__(self, ident):
        self.up, self.fields, self.users, self.roots, self.ident = None, {}, set(), set(), ident
        self.kind = None


class World:
    def __init__(self):
        self.nodes, self.key = [], {}
        self.sig, self.refused = {}, collections.Counter()
        self.where, self.access = None, {}

    def node(self, key):
        n = self.key.get(key)
        if n is None:
            n = self.key[key] = Node(len(self.nodes))
            n.roots.add(key)
            self.nodes.append(n)
        return self.find(n)

    @staticmethod
    def find(n):
        while n.up is not None:
            if n.up.up is not None:
                n.up = n.up.up
            n = n.up
        return n

    def join(self, a, b):
        work = [(a, b)]
        while work:
            a, b = work.pop()
            a, b = self.find(a), self.find(b)
            if a is b:
                continue
            if a.kind and b.kind and a.kind != b.kind:
                self.refused[self.where] += 1
                continue
            kind = a.kind or b.kind
            if len(a.fields) < len(b.fields):
                a, b = b, a
            b.up, a.kind = a, kind
            a.users |= b.users
            a.roots |= b.roots
            for off, f in b.fields.items():
                g = a.fields.get(off)
                if g is None:
                    a.fields[off] = f
                else:
                    g['use'].update(f['use'])
                    g['strides'] |= f['strides']
                    if f['to'] is not None:
                        if g['to'] is None:
                            g['to'] = f['to']
                        else:
                            work.append((g['to'], f['to']))
            b.fields = {}

    def field(self, n, off):
        n = self.find(n)
        f = n.fields.get(off)
        if f is None:
            f = n.fields[off] = {'use': collections.Counter(), 'strides': set(), 'to': None}
        return f

    def target(self, n, off):
        f = self.field(n, off)
        if f['to'] is None:
            t = Node(len(self.nodes))
            self.nodes.append(t)
            f['to'] = t
        return self.find(f['to'])


def frame_size(ins):
    return next((-i.imm for i in ins if i.m == 'addiu' and i.rt == i.rs == 29 and i.imm < 0), 0)


def walk(W, f, known):
    """One pass over f. known: every function start -> Func."""
    ins, base, seg = f.ins, f.va, f.seg
    known_at = {rom.real(a): a for a in f.refs.values() if rom.in_data(a)}
    serial = [0]

    def fresh():
        serial[0] += 1
        return ('s', serial[0], 1)

    cur = {r: ('p', W.node(('arg', f.va, r - 4)), 0, 0) for r in range(4, 8)}
    cur[29] = ('sp', 0)
    cur[0] = ('c', 0)
    state, stack, frame = {0: cur}, {}, 0
    frame = frame_size(ins)
    mul, pend = None, None

    def get(r):
        return cur.get(r) or ('x',)

    def place(v, stride):
        k = known_at.get(v) or _data(v, seg)
        return ('p', W.node(('at', k)), 0, stride) if k else ('x',)

    def ptr(v):
        if v[0] == 'p':
            return v
        if v[0] == 'c' and _data(v[1], seg):
            return ('p', W.node(('at', _data(v[1], seg))), 0, 0)
        return None

    def add(a, b):
        for a, b in ((a, b), (b, a)):
            if a[0] == 'c' and b[0] == 'c':
                return ('c', (a[1] + b[1]) & 0xffffffff)
            if a[0] == 'p' and b[0] == 'c':
                n = b[1] if b[1] < 0x80000000 else b[1] - (1 << 32)
                if _data(b[1], seg):
                    return ('p', W.node(('at', _data(b[1], seg))), 0, 1)
                return ('p', a[1], a[2] + n, a[3])
            if a[0] == 'sp' and b[0] == 'c':
                n = b[1] if b[1] < 0x80000000 else b[1] - (1 << 32)
                return ('sp', a[1] + n)
        for a, b in ((a, b), (b, a)):
            if a[0] == 's' and b[0] in ('s', 'x', 'p') and not (b[0] == 'p' and a[2] > 1 and True):
                if b[0] == 's' and a[1] == b[1]:
                    return ('s', a[1], a[2] + b[2])
            if a[0] == 's' and b[0] == 'p':
                return ('p', b[1], b[2], a[2])
            if a[0] == 's' and b[0] == 'c':
                v = b[1]
                if v & 0xffff == 0 and 0x80000000 <= v < 0x80400000:
                    return ('hi', v, a[2])
                if _data(v, seg):
                    return ('p', W.node(('at', _data(v, seg))), 0, a[2])
                return a
            if a[0] in ('p', 'x') and b[0] == 'c' and b[1] & 0xffff == 0 and 0x80000000 <= b[1] < 0x80400000:
                return ('hi', b[1], 1)
        return ('x',)

    for k, i in enumerate(ins):
        W.where = i.pc
        if k in state:
            m = state[k]
            if cur is None:
                cur = dict(m)
            else:
                cur = {r: v for r, v in cur.items() if m.get(r) == v}
        elif cur is None:
            cur = {29: ('sp', -frame), 0: ('c', 0)}
        m, d, v = i.m, None, None
        if m == 'lui':
            d, v = i.rt, ('c', i.uimm << 16)
        elif m in ('addiu', 'addi'):
            d, v = i.rt, add(get(i.rs), ('c', i.imm & 0xffffffff))
            if get(i.rs)[0] == 'hi':
                h = get(i.rs)
                v = place((h[1] + i.imm) & 0xffffffff, h[2])
        elif m == 'ori' and get(i.rs)[0] == 'c':
            d, v = i.rt, ('c', get(i.rs)[1] | i.uimm)
        elif m == 'move' or m == 'addu' and i.rt == 0:
            d, v = i.rd, get(i.rs)
        elif m in ('addu', 'add'):
            d, v = i.rd, add(get(i.rs), get(i.rt))
        elif m in ('subu', 'sub'):
            a, b = get(i.rs), get(i.rt)
            d, v = i.rd, ('s', a[1], a[2] - b[2]) if a[0] == b[0] == 's' and a[1] == b[1] and a[2] > b[2] else fresh()
        elif m == 'sll':
            a = get(i.rt)
            if a[0] != 's':
                a = fresh()
                cur[i.rt] = a if cur.get(i.rt, ('x',))[0] == 'x' else cur[i.rt]
                if cur[i.rt] != a:
                    a = ('s', ('r', i.rt, id(cur[i.rt])), 1)
            d, v = i.rd, ('s', a[1], a[2] << i.sa)
        elif m in ('mult', 'multu'):
            a, b = get(i.rs), get(i.rt)
            c = next((x[1] for x in (a, b) if x[0] == 'c'), None)
            mul = ('s', fresh()[1], c) if c and c < 0x100000 else fresh()
            o = b if a[0] == 'c' else a
            if c and c < 0x100000 and o[0] == 's':
                mul = ('s', o[1], o[2] * c)
        elif m == 'mflo':
            d, v = i.rd, mul or fresh()
        elif i.kind in ('load', 'store'):
            b, off = get(i.rs), i.imm
            if b[0] == 'hi':
                b, off = place((b[1] + off) & 0xffffffff, b[2]), 0
            elif b[0] == 'c':
                a = (b[1] + off) & 0xffffffff
                b, off = place(a, 0), 0
            if b[0] == 'sp':
                at = b[1] + off
                if i.kind == 'store':
                    if m == 'sw':
                        stack[at] = get(i.rt)
                    if m == 'sw' and at >= -frame + 0x10:
                        pass
                elif m == 'lw':
                    v = stack.get(at)
                    if v is None and at >= 16:
                        v = ('p', W.node(('arg', f.va, at // 4)), 0, 0)
                        stack[at] = v
                    d, v = i.rt, v or ('x',)
                else:
                    d, v = (i.rt, fresh()) if m not in ('lwc1', 'ldc1') else (None, None)
            elif b[0] == 'p':
                o = b[2] + off
                fld = W.field(b[1], o)
                W.access[i.pc] = (b[1], o, b[3])
                fld['use'][m] += 1
                if b[3]:
                    fld['strides'].add(b[3])
                W.find(b[1]).users.add(f.va)
                if m == 'lw':
                    d, v = i.rt, ('p', W.target(b[1], o), 0, 0)
                elif m == 'sw':
                    p = ptr(get(i.rt))
                    if p and p[2] == 0:
                        W.join(W.target(b[1], o), p[1])
                elif i.kind == 'load' and m not in ('lwc1', 'ldc1'):
                    d, v = i.rt, fresh()
            elif i.kind == 'load' and m not in ('lwc1', 'ldc1'):
                d, v = i.rt, fresh()
        elif m in ('mfc1', 'mfhi', 'mfc0', 'lwl', 'lwr'):
            d, v = (i.rd if m == 'mfhi' else i.rt), fresh()
        elif i.w >> 26 == 0 and i.kind == '' and m not in ('nop', 'div', 'divu', 'mthi', 'mtlo', 'break', 'syscall', 'sync'):
            d, v = i.rd, fresh()
        elif 8 <= i.w >> 26 <= 14:
            d, v = i.rt, fresh()
            if m == 'andi' and i.uimm in (0xff, 0xffff) and get(i.rs)[0] == 's':
                v = get(i.rs)
        if d:
            cur[d] = v
        if pend is not None:
            t, stop, call = pend
            for x in t:
                if base <= x < base + 4 * len(ins):
                    j = (x - base) // 4
                    if j > k - 1:
                        old = state.get(j)
                        state[j] = dict(cur) if old is None else {r: v for r, v in old.items() if cur.get(r) == v}
            if call is not None:
                after(W, f, call, cur, stack, ptr, known, frame)
                ret = cur.pop('ret', None)
                for r in list(cur):
                    if not (16 <= r <= 23 or r in (0, 28, 29, 30)):
                        del cur[r]
                cur[2] = ret or ('x',)
            pend = None
            if stop:
                cur = None
                continue
        if i.kind in ('branch', 'jump', 'call', 'ret'):
            t = [i.target] if i.kind == 'branch' or m == 'j' else []
            for q, _, tt in f.tables:
                if q == k:
                    t = tt
            call = None
            if i.kind == 'call':
                call = i.target if m == 'jal' else get(i.rs)
            if i.kind == 'ret':
                call = None
                nxt = ins[k + 1] if k + 1 < len(ins) else None
                rv = get(2)
                if nxt is not None and nxt.m == 'addu' and nxt.rt == 0 and nxt.rd == 2:
                    rv = get(nxt.rs)
                p = ptr(rv)
                if p and p[2] == 0:
                    W.join(W.node(('ret', f.va)), p[1])
            pend = (t, m in ('b', 'j', 'jr'), call)


def after(W, f, callee, cur, stack, ptr, known, frame):
    if not isinstance(callee, int):
        return
    if callee in SET_UPDATE:
        fn = cur.get(4)
        fn = fn and fn[0] == 'c' and f.key(fn[1])
        if fn and fn in known:                       # it goes on with the same work
            W.join(W.node(('arg', f.va, 0)), W.node(('arg', fn, 0)))
        return
    if callee in SPAWN:
        fn = cur.get(4)
        fn = fn and fn[0] == 'c' and f.key(fn[1])
        if fn and fn in known:
            cur['ret'] = ('p', W.node(('arg', fn, 0)), 0, 0)
        return
    if callee in WORK:
        cur['ret'] = ('p', W.node(('work', f.obj)), 0, 0)
        return
    g = known.get(callee)
    if g is None or g.lib or callee in OPAQUE or callee in W.shared:
        return
    n = W.sig[callee]['n'] if callee in W.sig else 4
    for r in range(min(4, n)):
        p = ptr(cur.get(4 + r) or ('x',))
        if p and p[2] == 0:
            W.join(p[1], W.node(('arg', callee, r)))
    for a in range(4, n):
        p = ptr(stack.get(-frame + 4 * a) or ('x',))
        if p and p[2] == 0:
            W.join(p[1], W.node(('arg', callee, a)))
    if W.sig.get(callee, {}).get('ret') == 'int':
        cur['ret'] = ('p', W.node(('ret', callee)), 0, 0)


def signatures(fs, known):
    """Arguments a function reads before it sets them, and whether any caller
    uses what it returns."""
    sig = {}
    for f in fs:
        ins, frame = f.ins, frame_size(f.ins)
        opened = next((k for k, i in enumerate(ins) if i.m == 'addiu' and i.rt == i.rs == 29), 0)
        seen, use, n, flo = set(), {}, 0, {}
        homes = set()
        for k, i in enumerate(ins):
            srcs = []
            op = i.w >> 26
            if i.w:
                if op == 0:
                    srcs = [i.rs, i.rt] if i.m not in ('sll', 'srl', 'sra') else [i.rt]
                    dst = i.rd
                elif i.kind == 'store':
                    srcs, dst = [i.rs] + ([i.rt] if i.m not in ('swc1', 'sdc1') else []), None
                elif i.kind in ('branch', 'call', 'jump'):
                    srcs, dst = ([i.rs, i.rt] if op in (4, 5) else [i.rs] if op in (1, 6, 7) else []), None
                elif op == 15:
                    dst = i.rt
                elif op == 17:
                    srcs, dst = ([i.rt] if i.rs in (4, 5) else []), (i.rt if i.rs in (0, 2) else None)
                    fs_ = [i.fs] + ([i.ft] if i.rs in (16, 17) and i.w & 63 < 4 or i.w & 63 >= 48 else []) if i.rs in (16, 17, 20) else []
                    for r in fs_:
                        if r in (12, 14) and ('f', r) not in seen:
                            flo[r] = 'f64' if i.rs == 17 else 'f32'
                    if i.rs in (4, 5):
                        seen.add(('f', i.fs))
                    elif i.rs in (16, 17, 20, 21) and i.w & 63 < 48:
                        seen.add(('f', i.fd))
                else:
                    srcs, dst = [i.rs], (i.rt if i.m not in ('lwc1', 'ldc1') else None)
                    if i.m in ('lwc1', 'ldc1'):
                        seen.add(('f', i.rt))
                if k < opened and i.rs == 29 and i.kind in ('load', 'store'):
                    continue
                home = i.m == 'sw' and i.rs == 29 and i.imm == frame + 4 * (i.rt - 4) and 4 <= i.rt < 8
                for r in srcs:
                    if 4 <= r < 8 and r not in seen:
                        if home and r == i.rt:
                            homes.add(r)
                            continue
                        n = max(n, r - 3)
                        use.setdefault(r, []).append(
                            'u16' if i.m == 'andi' and i.uimm == 0xffff else 'u8' if i.m == 'andi' and i.uimm == 0xff
                            else 's16' if i.m == 'sll' and i.sa == 16 else 's8' if i.m == 'sll' and i.sa == 24 else 's32')
                if i.m in ('swc1', 'sdc1') and i.rt in (12, 14) and ('f', i.rt) not in seen:
                    flo[i.rt] = 'f32' if i.m == 'swc1' else 'f64'
                if dst:
                    seen.add(dst)
                if i.kind in ('load',) and i.rs == 29 and i.imm >= frame + 16:
                    n = max(n, (i.imm - frame) // 4 + 1)
                if i.kind == 'load' and i.rs == 29 and frame <= i.imm < frame + 16:
                    n = max(n, (i.imm - frame) // 4 + 1)
            if k and ins[k - 1].kind == 'call':        # its delay slot has run
                seen |= {4, 5, 6, 7, ('f', 12), ('f', 14)}
        t = []
        for a in range(n):
            u = set(use.get(4 + a, []))
            if a < 2 and flo.get(12 + 2 * a) and 4 + a not in use and all(12 + 2 * b in flo for b in range(a)):
                t.append(flo[12 + 2 * a])
            elif len(u) == 1:
                t.append(u.pop())
            else:
                t.append('s32')
        if not t and 12 in flo:
            t = [flo[12]] + ([flo[14]] if 14 in flo else [])
            n = len(t)
        sig[f.va] = {'n': n, 'types': t, 'ret': None, 'given': collections.Counter()}
    for f in fs:
        for k, i in enumerate(f.ins):
            if i.m != 'jal' or i.target not in sig:
                continue
            s = sig[i.target]
            for j in range(k + 2, min(k + 14, len(f.ins))):
                q = f.ins[j]
                op = q.w >> 26
                r = [q.rs, q.rt] if op == 0 or q.kind == 'store' and q.m not in ('swc1', 'sdc1') or op in (4, 5) \
                    else [q.rs] if op not in (2, 3, 15, 17) else []
                if q.w and 2 in r:
                    s['ret'] = s['ret'] or 'int'
                    break
                if op == 17 and q.rs in (16, 17) and 0 in ([q.fs] + ([q.ft] if q.w & 63 < 4 or q.w & 63 >= 48 else [])) \
                        or q.m == 'swc1' and q.rt == 0:
                    s['ret'] = 'f32' if q.rs != 17 else 'f64'
                    break
                if q.kind in ('call', 'ret', 'jump', 'branch') and op != 1:
                    if q.kind != 'branch':
                        break
                if q.w and (op == 0 and q.rd == 2 or 8 <= op < 16 and q.rt == 2 or q.kind == 'load' and q.rt == 2 and 'c1' not in q.m):
                    break
                if q.m in ('lwc1', 'ldc1') and q.rt == 0 or op == 17 and q.rs == 4 and q.fs == 0:
                    break
    return sig


def riders(W, game, known):
    """Finds the riders' records: walked alone, a function shows one by a field no other record has."""
    A = World()
    A.sig, A.shared = W.sig, set(known)
    for f in game:
        walk(A, f, known)
    for key, n in list(A.key.items()):
        n = A.find(n)
        if n.fields and PLAYER_MARK <= max(n.fields) < PLAYER and min(n.fields) >= 0 and key[0] in ('arg', 'at', 'work'):
            if key[0] != 'work':
                W.node(key).kind = 'player'
                W.join(W.node(('player',)), W.node(key))
    W.node(('player',)).kind = 'player'
    W.alone = A


def build():
    fs = codemap.load()
    known = {f.va: f for f in fs}
    W, tables = World(), []
    W.sig = signatures(fs, known)
    by = collections.defaultdict(set)
    for f in fs:
        for t in f.calls:
            by[t].add(f.obj)
    # helpers most of the game calls take a pointer to anything: nothing is joined through them
    W.shared = {t for t, o in by.items() if len(o) >= SHARED}
    game = [f for f in fs if not f.lib]
    for f in fs:
        code = {rom.real(a): a for a in list(f.refs.values()) + f.calls if a in known}
        f.key = lambda v, code=code, n=f.seg: code.get(v) or (rom.resolve(v, n) if rom.choices(v, n) else None)
    riders(W, game, known)
    # routines that stand side by side in a table are called alike
    run = []
    for g in rom.SEGS:
        for va in range(rom.key(g.n, (g.text + 3) & ~3), rom.key(g.n, g.end) + 4, 4):
            w = rom.word(va) if rom.in_image(va) else 1
            k = rom.resolve(w, g.n) if w & 0xff000000 == 0x80000000 else None
            if k in known and not known[k].lib:
                run.append(k)
            elif w:
                if len(run) > 2:
                    tables.append(run)
                run = []
    for _ in range(3):
        for f in game:
            walk(W, f, known)
        for run in tables:
            for a in run[1:]:
                W.where = a
                W.join(W.node(('arg', run[0], 0)), W.node(('arg', a, 0)))
    return W


_w = None


def load():
    global _w
    if _w is None:
        sys.setrecursionlimit(100000)
        h = hashlib.sha1(b''.join(open(n, 'rb').read()
                                  for n in (os.path.abspath(__file__), codemap.__file__, mips.__file__, rom.__file__))).hexdigest()[:12]
        p = os.path.join(rom.BUILD, 'types-%s.pkl' % h)
        if os.path.exists(p):
            _w = pickle.load(open(p, 'rb'))
        else:
            if __name__ == '__main__':
                import infer
                return infer.load()
            _w = build()
            for f in codemap.load():
                f.__dict__.pop('key', None)
            pickle.dump(_w, open(p + '.%d' % os.getpid(), 'wb'))
            os.replace(p + '.%d' % os.getpid(), p)
    return _w


CT = {'lb': 's8', 'lbu': 'u8', 'sb': 'b8', 'lh': 's16', 'lhu': 'u16', 'sh': 'h16', 'lw': 's32', 'sw': 'w32',
      'lwc1': 'f32', 'swc1': 'f32', 'ldc1': 'f64', 'sdc1': 'f64'}


def ctype(use):
    """The C type an access count points to; stores say only the width."""
    t = {CT.get(m, m) for m in use}
    for w, names in ((8, ('f64',)), (4, ('f32', 's32', 'w32')), (2, ('s16', 'u16', 'h16')), (1, ('s8', 'u8', 'b8'))):
        hit = [n for n in names if n in t]
        if hit:
            other = t - set(names)
            n = hit[0]
            if len(hit) > 1 and hit[0] in ('s16', 's8') and hit[1] in ('u16', 'u8'):
                n = hit[0] + '/' + hit[1]
            return {'w32': 's32', 'h16': 's16', 'b8': 's8'}.get(n, n) + ('!' if other else '')
    return 's32'


if __name__ == '__main__':
    W = load()
    live = {}
    for n in W.nodes:
        r = World.find(n)
        live[id(r)] = r
    big = sorted((n for n in live.values() if len(n.fields) > 1), key=lambda n: -len(n.users))
    print(len(big), 'records with more than one field')
    for n in big[:int(sys.argv[1]) if len(sys.argv) > 1 else 40]:
        offs = sorted(n.fields)
        roots = sorted(('%s:%s' % (r[0], '%08X' % r[1] + (':%d' % r[2] if len(r) > 2 else ''))) for r in n.roots)
        print('users %d fields %d off %X..%X roots %d: %s' % (len(n.users), len(offs), offs[0] & 0xffffffff, offs[-1], len(roots),
                                                            ' '.join([x for x in roots if x[:2] == 'at'][:6] + roots[:4])))
