#!/usr/bin/env python3
"""Rebuild the ROM from the assembly and compare it with the original.

    python3 tools/sbk2/build.py             build, compare, print the result
    python3 tools/sbk2/build.py --plant     change one operand in a copy; the
                                           comparison must notice

Every .s under asm/sbk2 and build/sbk2/asm/unfiled (tools/sbk2/asmgen.py writes
them) is assembled with llvm-mc. Each routine and each jump table goes to the
address its header line gives and every relocation is worked out here: against
the labels of the other files first, then the names of config/sbk2, then the
machine's registers. A tool address becomes the one the game runs at
(rom.real) in every word that holds it. What no routine claims (the data, and the rest of the
16 MB) comes from the reference ROM.

The image goes to build/sbk2/image.z64 and the result to build/sbk2/image.json,
which progress.py reads. Exit 0 only when every routine of the code map is
there, whole, and 0 bytes differ.
"""
import json
import os
import re
import struct
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'sbk'))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import asmgen  # noqa: E402
import codemap  # noqa: E402
import grade  # noqa: E402
import rom  # noqa: E402
import sym  # noqa: E402

HEAD = re.compile(r'^# @(routine|library|unfiled|table|microcode) ([0-9A-F]{8}) (\w+)', re.M)
R_32, R_26, R_HI16, R_LO16, R_PC16 = 2, 4, 5, 6, 10


def assemble(job):
    path, out = job
    p = subprocess.run(asmgen.MC + ['-o', out, path], capture_output=True, text=True)
    if p.returncode or p.stderr:
        raise SystemExit('build: ' + (p.stderr or 'llvm-mc failed on ' + path)[:2000])
    return grade.Obj(open(out, 'rb').read())


def link(objs, heads):
    """objs: [(file, Obj)]; heads: {name: address} -> [(address, name, file, bytes)]"""
    t, place, where = sym.table(), {}, {}
    for n, (file, o) in enumerate(objs):
        for k, s in enumerate(o.secs):
            m = re.match(r'\.(?:text|rodata)\.(\w+)$', s['name'])
            if m and s['type'] == 1:
                if m.group(1) not in heads:
                    raise SystemExit('build: %s: %s has no header line with its address' % (file, m.group(1)))
                place[n, k] = heads[m.group(1)]
    for n, (file, o) in enumerate(objs):
        for s in o.syms:
            if s['name'] and s['type'] != 3 and (n, s['sec']) in place:
                if s['name'] in where:
                    raise SystemExit('build: %s: %s is defined twice' % (file, s['name']))
                where[s['name']] = place[n, s['sec']] + s['value']

    def address(n, s):
        if s['sec']:
            return place[n, s['sec']] + s['value']
        v = where.get(s['name'], asmgen.HARDWARE.get(s['name']))
        v = t.resolve(s['name']) if v is None else v
        if v is None:
            raise SystemExit('build: %s: no address for %s; run tools/sbk2/asmgen.py' % (objs[n][0], s['name']))
        return v

    out = []
    for (n, k), base in place.items():
        file, o = objs[n]
        s = o.secs[k]
        b = bytearray(o.d[s['off']:s['off'] + s['size']])
        rel = o.rels.get(k, [])
        for j, (off, kind, y) in enumerate(rel):
            w, = struct.unpack_from('>I', b, off)
            to = rom.real(address(n, o.syms[y]))
            if kind == R_32:
                w = (w + to) & 0xffffffff
            elif kind == R_26:
                w = w & 0xfc000000 | (((w & 0x3ffffff) << 2) + to >> 2) & 0x3ffffff
            elif kind == R_LO16:
                w = w & 0xffff0000 | (w + to) & 0xffff
            elif kind == R_HI16:                    # the rest of its offset is in the next %lo of the symbol
                lo = next((x for x in rel[j:] if x[1] == R_LO16 and x[2] == y), None)
                if lo is None:
                    raise SystemExit('build: %s: %%hi(%s) has no %%lo' % (file, o.syms[y]['name']))
                add = ((w & 0xffff) << 16) + rom.s16(struct.unpack_from('>I', o.d, s['off'] + lo[0])[0] & 0xffff)
                w = w & 0xffff0000 | (add + to + 0x8000 >> 16) & 0xffff
            elif kind == R_PC16:
                w = w & 0xffff0000 | (rom.s16(w & 0xffff) + (to - rom.real(base) - off >> 2)) & 0xffff
            else:
                raise SystemExit('build: %s: relocation type %d' % (file, kind))
            struct.pack_into('>I', b, off, w)
        out.append((base, s['name'].split('.', 2)[2], file, bytes(b)))
    return sorted(out, key=lambda p: rom.off(p[0]))


def plant(paths, d):
    """a copy of one file with one operand changed -> its path, what was done"""
    path = next(p for p in paths if '/library/' not in p)
    s = open(path, encoding='utf-8').read()
    m = re.search(r'^( +addiu \$sp, \$sp, -0x)([0-9A-F]+)$', s, re.M) or re.search(r'^( +li \$\w+, 0x)([0-9A-F]+)$', s, re.M)
    new = '%X' % (int(m.group(2), 16) + 8)
    copy = os.path.join(d, 'planted.s')
    open(copy, 'w', encoding='utf-8').write(s[:m.start(2)] + new + s[m.end(2):])
    return path, copy, '%s: "%s" becomes "%s%s"' % (os.path.relpath(path, rom.ROOT), m.group(0).strip(), m.group(1).strip(), new)


def main():
    paths = sorted(asmgen.on_disk())
    if not paths:
        raise SystemExit('build: no assembly; run tools/sbk2/asmgen.py')
    data = rom.data()
    with tempfile.TemporaryDirectory() as d:
        use = {p: p for p in paths}
        if '--plant' in sys.argv:
            path, copy, what = plant(paths, d)
            use[path] = copy
            print('planted in a copy of', what)
        heads, kept, filed = {}, 0, set()
        for p in paths:
            s = open(use[p], encoding='utf-8').read()
            kept += 0 if '# @microcode' in s else len(re.findall(r'^ +\.word 0x', s, re.M))
            for kind, va, name in HEAD.findall(s):
                if name in heads:
                    raise SystemExit('build: %s: %s has two header lines' % (p, name))
                heads[name] = int(va, 16)
                if kind == 'routine':
                    filed.add(int(va, 16))
        with ThreadPoolExecutor(10) as pool:
            objs = list(pool.map(assemble, [(use[p], os.path.join(d, '%d.o' % k)) for k, p in enumerate(paths)]))
        pieces = link([(os.path.relpath(p, rom.ROOT), o) for p, o in zip(paths, objs)], heads)

    image, end = bytearray(), 0
    code, bad, whole, held = 0, [], {}, set()
    for va, name, file, b in pieces:
        at = rom.off(va)
        if at < end:
            raise SystemExit('build: %s: %s overlaps the routine before it' % (file, name))
        image += data[end:at] + b
        end = at + len(b)
        code += len(b)
        whole[va] = len(b)
        held.update(range(va, va + len(b), 4))
        n = sum(x != y for x, y in zip(b, data[at:end]))
        if n:
            bad.append((name, file, n))
    image += data[end:]
    diff = sum(n for _, _, n in bad) + abs(len(image) - len(data))
    if (diff == 0) != (bytes(image) == data):
        raise SystemExit('build: the count of differing bytes is wrong')
    missing = [f for f in codemap.load() if whole.get(f.va) != f.size and not (
        asmgen.micro(f.va) and held.issuperset(range(f.va, f.va + f.size, 4)))]
    for f in missing[:10]:
        print('not whole: %s, %s bytes for %d' % (sym.table().of(f.va, True), whole.get(f.va, 0), f.size))
    for name, file, n in bad[:10]:
        print('differs: %s in %s, %d bytes' % (name, file, n))
    print('assembled: %d files, %d routines and tables, %s bytes; %d instructions kept as .word' % (
        len(paths), len(pieces), format(code, ','), kept))
    print('from the ROM: %s bytes no routine claims' % format(len(image) - code, ','))
    print('differing bytes: %s of %s' % (format(diff, ','), format(len(image), ',')))
    ok = not diff and not missing
    if '--plant' in sys.argv:
        print('the planted change was', 'noticed' if diff else 'NOT NOTICED')
        return not diff
    open(os.path.join(rom.BUILD, 'image.z64'), 'wb').write(image)
    wrong = {n for n, _, _ in bad}
    json.dump({'diff': diff, 'missing': len(missing), 'assembled': code, 'from_rom': len(image) - code, 'kept_words': kept,
               'filed': ['%08X' % va for va, n, _, _ in pieces if va in filed and n not in wrong]},
              open(os.path.join(rom.BUILD, 'image.json'), 'w'), indent=0)
    return not ok


if __name__ == '__main__':
    sys.exit(main())
