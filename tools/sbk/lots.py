#!/usr/bin/env python3
"""The listings the C is written from.

    python3 tools/sbk/lots.py plan            show how the game is shared out
    python3 tools/sbk/lots.py write           write build/sbk/lots/NN.txt for every lot
    python3 tools/sbk/lots.py show NAME...    the listing of single functions

A lot is a run of neighbouring functions, whole object files where they are
small enough. Its text has the callees' signatures and the data it uses at the
top, then each function: who calls it, whether it runs an object, functions of
the same shape, and its code with names, literals and record fields worked in.
"""
import collections
import os
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import codemap  # noqa: E402
import infer  # noqa: E402
import mips  # noqa: E402
import rom  # noqa: E402
import sym  # noqa: E402

RODATA = (0x800E0580, 0x800E1C00)        # the game's literals: strings, floats, jump tables
LOTS = 20
OUT = os.path.join(rom.BUILD, 'lots')


class Lister:
    def __init__(self):
        self.fs = codemap.load()
        self.by = codemap.by_va()
        self.W = infer.load()
        self.t = sym.table()
        self.callers, self.taken = collections.defaultdict(list), collections.defaultdict(set)
        self.users = collections.defaultdict(set)
        shape = collections.defaultdict(list)
        for f in self.fs:
            for t in f.calls:
                if f.va not in self.callers[t]:
                    self.callers[t].append(f.va)
            for a in f.refs.values():
                self.users[a].add(f.va)
                if a in self.by:
                    self.taken[a].add(f.va)
            if not f.lib and f.size >= 24:
                k = tuple(i.w if i.w >> 26 not in (2, 3, 15) and n not in f.refs else i.w >> 26 for n, i in enumerate(f.ins))
                shape[k].append(f.va)
        self.twins = {v: [x for x in g if x != v] for g in shape.values() if len(g) > 1 for v in g}
        self.held = collections.defaultdict(list)      # function addresses kept in data
        for va in range(rom.TEXT_END, rom.IMAGE_END, 4):
            w = rom.word(va)
            if w in self.by:
                self.held[w].append(va)

    def name(self, va, code=False):
        return self.t.of(va, code or va in self.by)

    def signature(self, va):
        s = self.W.sig.get(va)
        if s is None:
            return ''
        a = []
        for k, t in enumerate(s['types']):
            n = self.W.find(self.W.node(('arg', va, k))) if ('arg', va, k) in self.W.key else None
            if t == 's32' and n is not None and n.fields:
                t = {'player': 'Player *', 'object': 'Object *'}.get(n.kind, 'ptr ')
            a.append(t.strip())
        ret = s['ret'] and {'int': 's32'}.get(s['ret'], s['ret']) or ('void or unused' if self.callers[va] else '?')
        return '%s (%s)' % (ret, ', '.join(a) or 'void')

    def literal(self, a, m):
        if not RODATA[0] <= a < RODATA[1]:
            return ''
        if m == 'lwc1':
            return ' = %sf' % repr(round(struct.unpack('>f', rom.bytes_(a, 4))[0], 7))
        if m == 'ldc1':
            return ' = %r (double)' % struct.unpack('>d', rom.bytes_(a, 8))[0]
        if m == 'addiu':
            b = rom.bytes_(a, 200)
            z = b.find(b'\0')
            if z > 0 and all(c in (9, 10) or 32 <= c < 127 for c in b[:z]):
                return ' = "%s"' % b[:z].decode().replace('\n', '\\n')
        return ''

    def data_line(self, a):
        n = self.W.key.get(('at', a))
        u = sorted(self.users[a])
        out = 'D_%08X' % a if a not in self.t.name else self.t.name[a]
        if n is not None:
            n = self.W.find(n)
            f = n.fields
            if n.kind == 'player':
                out += '  a Player'
            elif f:
                fs = sorted(f)
                st = sorted({x for o in fs for x in f[o]['strides'] if x > 1})
                if fs == [0]:
                    to = f[0]['to']
                    p = to is not None and self.W.find(to)
                    k = {'player': 'Player *', 'object': 'Object *'}.get(p.kind, 'pointer') if p and p.fields else infer.ctype(f[0]['use'])
                    out += '  ' + k + (' [], %s bytes apart' % '/'.join(map(str, st)) if st else '')
                else:
                    out += '  record' + ('s %s bytes apart' % '/'.join(map(str, st[:4])) if st else '') + ' {' + ', '.join(
                        '%X:%s' % (o, infer.ctype(f[o]['use'])) for o in fs[:24]) + ('...' if len(fs) > 24 else '') + '}'
        if rom.in_image(a) and a >= rom.TEXT_END:
            out += '  starts ' + rom.bytes_(a, 8).hex(' ', 2)
        elif a >= rom.IMAGE_END:
            out += '  bss'
        return out + '  (%d users%s)' % (len(u), '' if len(u) > 3 else ': ' + ' '.join(self.name(x) for x in u))

    def function(self, f):
        L = ['', '=' * 8 + ' ' + self.name(f.va, True) + '  %d bytes, object file %d' % (f.size, f.obj)]
        L.append('  signature: ' + self.signature(f.va))
        c = self.callers[f.va]
        L.append('  called by: ' + (' '.join(self.name(x) for x in c[:8]) + (' and %d more' % (len(c) - 8) if len(c) > 8 else '') if c else 'nobody directly'))
        t = sorted(self.taken[f.va])
        if t:
            L.append('  address taken by: ' + ' '.join(self.name(x) for x in t[:8]))
        if self.held[f.va]:
            L.append('  held in data at: ' + ' '.join('%08X' % x for x in self.held[f.va][:6]))
        if not c and not t and not self.held[f.va]:
            L.append('  nothing is known to reach it')
        if f.va in self.twins:
            L.append('  same code but for names: ' + ' '.join(self.name(x) for x in self.twins[f.va][:10]))
        lab = {i.target for i in f.ins if i.kind == 'branch' or i.m == 'j'}
        for _, va, ts in f.tables:
            lab |= set(ts)
        lab = {v: 'L%d' % k for k, v in enumerate(sorted(x for x in lab if f.va <= x < f.va + f.size + 8), 1)}
        jump = {k: ts for k, _, ts in f.tables}
        hi = {k: a for k, a in f.his.items()}
        for k, i in enumerate(f.ins):
            a = i.args
            note = ''
            if k in f.refs:
                v = f.refs[k]
                a = a[:-1] + (['%lo(' + self.name(v) + ')'] if i.m == 'addiu' else ['%s(%s)' % (self.name(v), mips.REG[i.rs])])
                note = self.literal(v, i.m)
            elif k in hi:
                a = [a[0], '%hi(' + self.name(hi[k]) + ')']
            elif i.m == 'jal':
                a = [self.name(i.target, True)]
            elif i.target is not None:
                a = a[:-1] + [lab.get(i.target, a[-1])]
            if k in jump:
                note = ' cases 0..%d: ' % (len(jump[k]) - 1) + ' '.join(lab.get(x, '?') for x in jump[k])
            ac = self.W.access.get(i.pc)
            if ac and k not in f.refs:
                n = self.W.find(ac[0])
                if n.kind == 'player' and 0 <= ac[1] < 0x60C:
                    note += ' Player+%03X' % ac[1]
                elif ac[1] < 0x18 and n.kind == 'object' and ac[1] >= 0:
                    note += ' Object.' + {0: 'prev', 4: 'next', 8: 'update', 12: 'pool', 14: 'priority', 16: 'arg', 20: 'drawn', 22: 'active'}.get(ac[1], '%X' % ac[1])
                g = [r[1] for r in n.roots if r[0] == 'at']
                if n.kind is None and len(g) == 1:
                    note += ' %s+%X' % (self.name(g[0]), ac[1])
            if i.pc in lab:
                L.append(lab[i.pc] + ':')
            L.append('    %s %s%s' % (i.m, ','.join(a), '  ;' + note if note else ''))
        return L


def plan():
    """Runs of functions of about equal length, cut at object files where that
    leaves neither side small."""
    fs = [f for f in codemap.load() if not f.lib and f.va != rom.BASE]
    total = sum(f.size for f in fs)
    lots, cur, n = [], [], 0
    left, k = total, LOTS
    for j, f in enumerate(fs):
        cur.append(f)
        n += f.size
        want = left / k
        nxt = fs[j + 1] if j + 1 < len(fs) else None
        if nxt is None:
            break
        edge = nxt.obj != f.obj
        if n >= want * (0.86 if edge else 1.12) and k > 1:
            lots.append(cur)
            left -= n
            cur, n, k = [], 0, k - 1
    lots.append(cur)
    return lots


def main():
    c = sys.argv[1] if len(sys.argv) > 1 else 'plan'
    if c == 'plan':
        for k, l in enumerate(plan(), 1):
            print('%02d %08X-%08X %4d functions %6d bytes, object files %d-%d' % (
                k, l[0].va, l[-1].va, len(l), sum(f.size for f in l), l[0].obj, l[-1].obj))
        return
    ls = Lister()
    if c == 'show':
        for a in sys.argv[2:]:
            v = ls.t.resolve(a) or int(a, 16)
            print('\n'.join(ls.function(ls.by[v])))
        return
    os.makedirs(OUT, exist_ok=True)
    for k, l in enumerate(plan(), 1):
        mine = {f.va for f in l}
        L = ['LOT %02d  %s to %s  %d functions, %d bytes' % (k, ls.name(l[0].va, True), ls.name(l[-1].va, True), len(l), sum(f.size for f in l)), '',
             'OBJECT FILES (padding shows a new one starts here at the latest):']
        o = collections.OrderedDict()
        for f in l:
            o.setdefault(f.obj, []).append(f)
        L += ['  %d: %s to %s, %d functions' % (n, ls.name(v[0].va, True), ls.name(v[-1].va, True), len(v)) for n, v in o.items()]
        out = collections.Counter(t for f in l for t in f.calls if t not in mine)
        L += ['', 'CALLED OUTSIDE THIS LOT (as the code shows them; times called here):']
        L += ['  %s  %s  x%d' % (ls.name(t, True), ls.signature(t) if t in ls.by and not ls.by[t].lib else 'library', n) for t, n in sorted(out.items())]
        data = sorted({a for f in l for a in f.refs.values() if a not in ls.by and a >= rom.TEXT_END and not RODATA[0] <= a < RODATA[1]})
        L += ['', 'DATA USED (types as the accesses show them; record {offset:type}; ! = more than one width seen):']
        L += ['  ' + ls.data_line(a) for a in data]
        L += ['', 'CODE']
        for f in l:
            L += ls.function(f)
        p = os.path.join(OUT, '%02d.txt' % k)
        open(p, 'w').write('\n'.join(L) + '\n')
        print(p, os.path.getsize(p) // 1024, 'KB')


if __name__ == '__main__':
    main()
