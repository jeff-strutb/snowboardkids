#!/usr/bin/env python3
"""Compile the C and compare every function with the ROM, word for word.

    python3 tools/sbk2/grade.py                 every file under src/sbk2
    python3 tools/sbk2/grade.py FILE...         these files
    python3 tools/sbk2/grade.py --check FILE    compile only: errors, tags, names
    python3 tools/sbk2/grade.py --local FILE    print what is not exact, leave grade.csv alone
    python3 tools/sbk2/grade.py --diff OUT ...  also write, for each function that is
                                               not exact, original against compiled

The compiler is KMC GCC 2.7.2 with GNU as 2.6 (docs/sbk2/COMPILER.md). A function is
EXACT when every word is the original's with every relocation resolved:

  jal                 the callee, by name, lies where the original calls
  %hi / %lo           name + offset is the address the original forms
  literals            strings, floats and jump tables have no name, so the
                      bytes at the original's address must be the same, and a
                      jump table's entries must be the same places in the code

Results go to build/sbk2/grade.csv: address,name,file,status,words,different.
"""
import csv
import difflib
import multiprocessing
import os
import re
import struct
import subprocess
import sys
import tempfile

sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'sbk'))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import codemap  # noqa: E402
import mips  # noqa: E402
import rom  # noqa: E402
import sym  # noqa: E402

TOOLS = os.path.join(rom.ROOT, 'tools', 'toolchains')
GCC, AS = os.path.join(TOOLS, 'kmcgcc272'), os.path.join(TOOLS, 'binutils26')
CC = [os.path.join(GCC, 'gcc'), '-B' + GCC + '/', '-B' + AS + '/']
FLAGS = ['-c', '-G0', '-mips3', '-mgp32', '-mfp32', '-O2', '-fno-builtin', '-mmemcpy', '-w', '-I' + os.path.join(rom.SRC, 'include')]
TAG = re.compile(r'@routine\s+([0-9A-Fa-f]{8})\s+(\w+)')
RESULT = os.path.join(rom.BUILD, 'grade.csv')


class Obj:
    """An object file: sections, symbols, relocations."""

    def __init__(self, d):
        self.d = d
        shoff, = struct.unpack_from('>I', d, 0x20)
        ent, num, strx = struct.unpack_from('>HHH', d, 0x2e)
        self.secs = [dict(zip('name type flags addr off size link info align ent'.split(),
                              struct.unpack_from('>10I', d, shoff + i * ent))) for i in range(num)]
        names = self.secs[strx]
        for s in self.secs:
            s['name'] = self._str(names, s['name'])
        self.index = {s['name']: i for i, s in enumerate(self.secs)}
        self.syms, self.rels = [], {}
        for s in self.secs:
            if s['type'] == 2:
                for k in range(s['size'] // 16):
                    n, v, z, info, _, x = struct.unpack_from('>IIIBBH', d, s['off'] + k * 16)
                    self.syms.append(dict(name=self._str(self.secs[s['link']], n), value=v, size=z, type=info & 15, sec=x))
            elif s['type'] == 9:
                self.rels.setdefault(s['info'], []).extend(
                    (o, i & 255, i >> 8) for o, i in struct.iter_unpack('>II', d[s['off']:s['off'] + s['size']]))

    def _str(self, s, o):
        b = s['off'] + o
        return self.d[b:self.d.index(b'\0', b)].decode('latin1')

    def section(self, name):
        i = self.index.get(name)
        if i is None:
            return b''
        s = self.secs[i]
        return b'\0' * s['size'] if s['type'] == 8 else self.d[s['off']:s['off'] + s['size']]

    def functions(self):
        """name -> (start, end) in .text"""
        t = self.index['.text']
        f = sorted((s['value'], s['name']) for s in self.syms if s['sec'] == t and s['type'] == 2)
        ends = [v for v, _ in f[1:]] + [len(self.section('.text'))]
        return {n: (v, e) for (v, n), e in zip(f, ends)}


def flags(path):
    """the game's flags; a file built another way says so: a line '/* @flags -O0: why */'"""
    m = re.search(r'^/\* @flags (-O\d)\b', open(path, encoding='utf-8').read(), re.M)
    return [m.group(1) if m and f == '-O2' else f for f in FLAGS]


LOST = re.compile(r'\.section\t\.rodata\n\t\.align\t2\n(\.LC\d+):\n\t\.word\t0x00000000\t\t# \S+ \(float\)\n\t\.text\n')


def two_to_the_31(s):
    """the compiler as built for this machine loses the constant 2^31 in a cast from float to
    unsigned and compares with a literal of 0 instead (docs/sbk2/COMPILER.md); a real 0 is never
    a literal, it is mtc1 $0. This puts back what it writes for that constant anywhere else."""
    for name in LOST.findall(s):
        m = re.search(r'\tl\.s\t(\$f\d+),%s\n' % re.escape(name), s)
        use = m and re.search(r'%s\b' % re.escape(m.group(1)), s[m.end():])
        if not use or not s[:m.end() + use.start()].endswith('\tc.le.s\t'):
            continue
        s = s[:m.start()] + '\tli.s\t%s,2.14748364800000000000e9\n' % m.group(1) + s[m.end():]
        if not re.search(r'%s\n' % re.escape(name), s):
            s = re.sub(r'\.section\t\.rodata\n\t\.align\t2\n%s:\n.*\n\t\.text\n' % re.escape(name), '', s)
    return s


def compile_c(path):
    """-> (Obj, '') or (None, the compiler's errors)"""
    fd, o = tempfile.mkstemp(suffix='.o')
    os.close(fd)
    try:
        here = dict(capture_output=True, encoding='latin1', cwd=os.path.dirname(o))
        p = subprocess.run(CC + flags(path) + ['-S', '-o', o + '.s', path], **here)
        if not p.returncode:
            s = open(o + '.s', encoding='latin1').read()
            new = two_to_the_31(s)
            if new != s:
                open(o + '.s', 'w', encoding='latin1').write(new)
            p = subprocess.run(CC + flags(path) + ['-o', o, o + '.s'], **here)
        if p.returncode or not os.path.getsize(o):
            return None, (p.stderr + p.stdout).strip() or 'no object'
        return Obj(open(o, 'rb').read()), ''
    finally:
        for x in (o, o + '.s'):
            os.path.exists(x) and os.unlink(x)


def tags(path):
    """-> [(address, name)] in the file's order"""
    return [(int(a, 16), n) for a, n in TAG.findall(open(path, encoding='utf-8').read())]


def trim(ws):
    ws = list(ws)
    while ws and ws[-1] == 0:
        ws.pop()
    return ws


class Grader:
    def __init__(self, obj, where):
        """where: function name -> address, for the functions this file defines"""
        self.o, self.where, self.t = obj, where, sym.table()
        self.text = obj.section('.text')
        self.ti = obj.index['.text']
        self.fn = obj.functions()
        self.rel = sorted(obj.rels.get(self.ti, []))

    def place(self, off):
        """an offset in our .text -> the original's address"""
        for n, (s, e) in self.fn.items():
            if s <= off < e and n in self.where:
                return self.where[n] + off - s
        return None

    def address(self, name):
        v = self.where.get(name)
        return self.t.resolve(name) if v is None else v

    def literal(self, sec, add, va, width):
        """does the section's data at add read as the original's at va?"""
        if not rom.in_image(va):
            return False
        blob = self.o.section(sec)
        if sec not in ('.rodata', '.lit4', '.lit8', '.data', '.rdata'):
            return False
        jt = {o: s for o, t, s in self.o.rels.get(self.o.index[sec], []) if t == 2}
        if add in jt:
            k = add
            while k in jt:
                if self.place(struct.unpack_from('>I', blob, k)[0]) != rom.key(self.seg, rom.word(va + k - add)):
                    return k > add and not rom.in_text(rom.key(self.seg, rom.word(va + k - add)))
                k += 4
                if k - add >= self.bound:
                    break
            return True
        if width:
            return blob[add:add + width] == rom.bytes_(va, width)
        z = blob.find(b'\0', add)
        n = max(z + 1 - add, 1)
        if z == add or not all(9 <= c < 127 for c in blob[add:z]):
            nxt = [a for a in self.adds.get(sec, []) if a > add]
            n = (min(nxt) if nxt else len(blob)) - add
            seg = blob[add:add + n]
            return seg.rstrip(b'\0') == rom.bytes_(va, n)[:len(seg.rstrip(b'\0'))]
        return blob[add:add + n] == rom.bytes_(va, n)

    def resolve(self, name, va, theirs):
        """-> (our words with relocations resolved, notes)"""
        s, e = self.fn[name]
        ws = trim(struct.unpack_from('>%dI' % ((e - s) // 4), self.text, s))
        notes, out = [], list(ws)
        rel = [(o, t, y) for o, t, y in self.rel if s <= o < e]
        self.adds, hi = {}, {}
        pairs = []
        for k, (o, t, y) in enumerate(rel):
            i = (o - s) // 4
            if i >= len(ws):
                continue
            if t == 5:
                hi.setdefault(y, []).append(i)
                self.last = hi
                pairs.append((i, None, y))
            elif t == 6:
                h = hi.get(y, [])
                pairs.append((i, h[-1] if h else None, y))
        lo_for = {}
        los = [(i, y) for i, h, y in pairs if ws[i] >> 26 != 15]
        for i, h, y in pairs:
            if ws[i] >> 26 == 15:
                lo_for[i] = next((j for j, z in los if z == y and j > i), next((j for j, z in los if z == y), None))
        val, mate = {}, {}
        for i, y in los:
            hs = [j for j, h, z in pairs if z == y and ws[j] >> 26 == 15 and j < i]
            r = (ws[i] >> 21) & 31
            hh = [j for j in hs if (ws[j] >> 16) & 31 == r] or hs
            if not hh:
                notes.append('%lo without %hi')
                continue
            mate[i] = hh[-1]
            val[i] = ((ws[hh[-1]] & 0xffff) << 16) + rom.s16(ws[i] & 0xffff)
        for i, y in los:
            q = self.o.syms[y]
            if q['type'] == 3 and i in val:
                self.adds.setdefault(self.o.secs[q['sec']]['name'], set()).add(val[i])
        self.bound = 1 << 30
        got = {}
        for i, y in los:
            if i not in val:
                continue
            q, add = self.o.syms[y], val[i] & 0xffffffff
            sec = self.o.secs[q['sec']]['name'] if q['type'] == 3 else None
            if sec == '.text':
                tgt = self.place(add)
            elif sec:
                a = theirs[mate[i]] if mate[i] < len(theirs) else 0
                b = theirs[i] if i < len(theirs) else 0
                tgt = rom.key(self.seg, ((a & 0xffff) << 16) + rom.s16(b & 0xffff))
                w = mips.WIDTH.get(mips.decode(ws[i]).m)
                j = next((k for k in range(i, max(-1, i - 14), -1) if ws[k] >> 26 == 11), None)
                self.bound = 4 * (ws[j] & 0xffff) if j is not None else 1 << 30
                if not self.literal(sec, add, tgt, w):
                    notes.append('literal %s+0x%X is not at %08X' % (sec, add, tgt))
                    continue
            else:
                v = self.address(q['name'])
                tgt = None if v is None else (v + add) & 0xffffffff
            if tgt is None:
                notes.append('no address for ' + (q['name'] or '.text'))
                continue
            got[i] = tgt = rom.real(tgt)
            out[i] = ws[i] & 0xffff0000 | tgt & 0xffff
        for i, j in lo_for.items():
            tgt = got.get(next((x for x in got if mate.get(x) == i), j))
            if tgt is not None:
                out[i] = ws[i] & 0xffff0000 | ((tgt + 0x8000) >> 16) & 0xffff
        for o, t, y in rel:
            i = (o - s) // 4
            if t == 4 and i < len(ws):
                q = self.o.syms[y]
                add = (ws[i] & 0x3ffffff) << 2
                v = self.place(add) if q['type'] == 3 else self.address(q['name'])
                if v is None:
                    notes.append('no address for ' + (q['name'] or 'a call'))
                    continue
                v = rom.real(v + (add if q['type'] != 3 else 0))
                out[i] = ws[i] & 0xfc000000 | (v >> 2) & 0x3ffffff
        return out, notes

    def grade(self, name, va):
        """-> dict(status, words, different, note, ours, theirs)"""
        f = codemap.by_va()[va]
        theirs = trim(i.w for i in f.ins)
        self.seg = f.seg
        ours, notes = self.resolve(name, va, theirs)
        n = max(len(ours), len(theirs))
        if len(ours) == len(theirs):
            d = sum(a != b for a, b in zip(ours, theirs))
        else:
            sm = difflib.SequenceMatcher(None, ours, theirs, autojunk=False)
            d = n - sum(b.size for b in sm.get_matching_blocks())
        st = 'EXACT' if d == 0 and len(ours) == len(theirs) and not notes else 'SIZE' if len(ours) != len(theirs) else 'DIFF'
        if len(ours) != len(theirs):
            notes.insert(0, '%d words for %d' % (len(ours), len(theirs)))
        return dict(status=st, words=len(theirs), different=d, note='; '.join(dict.fromkeys(notes))[:200], ours=ours, theirs=theirs)


def text(w, pc, t):
    i = codemap.decode(w, pc)
    if i.m == 'jal':
        n = rom.seg(pc).n
        return 'jal ' + t.of(rom.resolve(i.target, n) or i.target, True)
    return re.sub(r'L([0-9A-F]{8})', lambda m: '%+d' % ((int(m.group(1), 16) - pc) // 4), repr(i))


def diff(r, va, t):
    """Original against compiled, lined up by operation; runs that agree are
    one line."""
    A = [text(w, va + 4 * k, t) for k, w in enumerate(r['theirs'])]
    B = [text(w, va + 4 * k, t) for k, w in enumerate(r['ours'])]
    ka, kb = [x.split()[0] for x in A], [x.split()[0] for x in B]
    out, same = [], 0
    sm = difflib.SequenceMatcher(None, ka, kb, autojunk=False)

    def flush():
        nonlocal same
        if same:
            out.append('   = %d' % same)
        same = 0
    for op, a, b, c, d in sm.get_opcodes():
        if op == 'equal':
            for x, y, z in zip(A[a:b], B[c:d], range(a, b)):
                if x == y:
                    same += 1
                else:
                    flush()
                    out.append(' r %-3d %-36s | %s' % (z, x, y))
        else:
            flush()
            out += [' - %-3d %s' % (z, A[z]) for z in range(a, b)] + [' +     %s' % x for x in B[c:d]]
    flush()
    return out


def run(path):
    rel = os.path.relpath(path, rom.ROOT)
    tg = tags(path)
    m = codemap.by_va()
    row = lambda va, n, st, w=0, d=0, note='', r=None: dict(address='%08X' % va, name=n, file=rel, status=st, words=w, different=d, note=note, r=r)
    o, err = compile_c(path)
    if o is None:
        return [row(va, n, 'ERROR', len(m[va].ins) if va in m else 0, 0, err.split('\n')[0][:300]) for va, n in tg] or \
            [row(0, '', 'ERROR', note=err[:300])], err
    g, out = Grader(o, {n: va for va, n in tg}), []
    for va, n in tg:
        if va not in m:
            out.append(row(va, n, 'NOWHERE', note='no function starts there'))
        elif n not in g.fn:
            out.append(row(va, n, 'MISSING', len(m[va].ins), note='the file defines no such function (static?)'))
        else:
            r = g.grade(n, va)
            out.append(row(va, n, r['status'], r['words'], r['different'], r['note'], r))
    known = {n for _, n in tg}
    out += [row(0, n, 'UNTAGGED', note='defined without a header') for n in g.fn if n not in known]
    return out, ''


def sources():
    return sorted(os.path.join(d, f) for d, _, fs in os.walk(rom.SRC) for f in fs if f.endswith('.c'))


def grade_all(paths):
    codemap.load()
    with multiprocessing.get_context('fork').Pool(min(10, os.cpu_count() or 4)) as p:
        return p.map(run, paths, chunksize=1)


def main():
    a = sys.argv[1:]
    check = '--check' in a
    local = '--local' in a
    a = [x for x in a if x not in ('--check', '--local')]
    dd = None
    if '--diff' in a:
        k = a.index('--diff')
        dd = a[k + 1]
        del a[k:k + 2]
    paths = [os.path.abspath(x) for x in a] or sources()
    res = grade_all(paths)
    if check:
        bad = 0
        for p, (rows, err) in zip(paths, res):
            msgs = [err] if err else ['%s %s: %s %s' % (r['address'], r['name'], r['status'], r['note'])
                                      for r in rows if r['status'] in ('NOWHERE', 'MISSING', 'UNTAGGED')] + \
                sorted({m for r in rows for m in r['note'].split('; ') if m.startswith('no address')})
            bad += bool(msgs)
            print(os.path.relpath(p, rom.ROOT), 'compiles, %d functions' % len(rows) if not msgs else '')
            for m in msgs:
                print('   ', m)
        return bool(bad)
    rows = [r for rs, _ in res for r in rs]
    if dd:
        os.makedirs(dd, exist_ok=True)
        t = sym.table()
        for p, (rs, _) in zip(paths, res):
            lines = []
            for r in rs:
                if r['r'] and r['status'] != 'EXACT':
                    lines += ['', '## %s %s %s %d of %d words %s' % (r['address'], r['name'], r['status'], r['different'], r['words'], r['note'])]
                    lines += diff(r['r'], int(r['address'], 16), t)
            open(os.path.join(dd, os.path.basename(p)[:-2] + '.diff'), 'w').write('\n'.join(lines) + '\n')
    if local:
        for r in rows:
            if r['status'] != 'EXACT':
                print(r['address'], r['status'], '%s of %s' % (r['different'], r['words']), os.path.basename(r['file']), r['note'])
        print('%d of %d exact' % (sum(r['status'] == 'EXACT' for r in rows), len(rows)))
        return 0
    keep = []
    if a and os.path.exists(RESULT):
        mine = {os.path.relpath(p, rom.ROOT) for p in paths}
        keep = [r for r in csv.DictReader(open(RESULT)) if r['file'] not in mine]
    cols = 'address name file status words different note'.split()
    for r in rows:
        r.pop('r', None)
    with open(RESULT + '.%d' % os.getpid(), 'w', newline='') as fh:
        w = csv.DictWriter(fh, cols, lineterminator='\n')
        w.writeheader()
        w.writerows(sorted(keep + rows, key=lambda r: (r['address'], r['name'])))
    os.replace(RESULT + '.%d' % os.getpid(), RESULT)
    tot = {}
    for r in rows:
        n, b = tot.get(r['status'], (0, 0))
        tot[r['status']] = (n + 1, b + 4 * int(r['words']))
    for k in sorted(tot):
        print('%-9s %5d functions %8d bytes' % (k, *tot[k]))
    return 0


if __name__ == '__main__':
    sys.exit(main())
