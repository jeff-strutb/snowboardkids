#!/usr/bin/env python3
"""The README's progress blocks and pictures for this game, from what the tools measured.

    python3 tools/sbk2/progress.py            rewrite the two blocks between README.md's markers,
                                              docs/sbk2/progress.svg and docs/sbk2/progress-map.svg,
                                              and print the summary
    python3 tools/sbk2/progress.py --check    change nothing; exit 1 if any of them is stale
    python3 tools/sbk2/progress.py --print    print the blocks only

The measures are the first game's and so is the code (tools/sbk/progress.py), at
work on this game's files: code bytes over all the code bytes of the game (class
game in config/sbk2/functions.csv), code nothing reaches included, the library
left out. M1 is C certified, byte exact or behaviour exact; M2 is byte exact, no
placeholder left in it, and its assembly in a build with no differing byte. C
that is only written counts in neither.

The inputs are under build/sbk2: grade.csv (grade.py), equiv.csv (equiv.py) and
image.json (build.py). One that is not there counts as nothing, and the block
says so. The blocks stand between <!-- sbk2-progress:start --> and :end, and
<!-- sbk2-progress-detail:start --> and :end; without them the README stays as it
is, the pictures are written, and the exit code is 1.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import first  # noqa: E402

first.paths()
import names  # noqa: E402,F401  this game's, before the first game's module asks for one
import rom  # noqa: E402

base = first.module('progress')
README = base.README
base.PICTURES = PICTURES = 'docs/sbk2/progress.svg', 'docs/sbk2/progress-map.svg'
BLOCKS = 'sbk2-progress', 'sbk2-progress-detail'


def ours(s):
    for a, b in (('Snowboard Kids: ', 'Snowboard Kids 2: '), ('tools/sbk/', 'tools/sbk2/'), ('build/sbk/', 'build/sbk2/')):
        s = s.replace(a, b)
    return s


def main(argv):
    m = base.Measured()
    blocks = ours(base.status_block(m)), ours(base.detail_block(m))
    if m.stale:
        print('%d behaviour verdicts are for older C and were not counted: run tools/sbk2/equiv.py again' % m.stale, file=sys.stderr)
    if m.old:
        print('progress: a source is newer than build/sbk2/grade.csv; run tools/sbk2/grade.py first', file=sys.stderr)
    if '--print' in argv:
        print('\n\n'.join(blocks))
        return 0
    want = {os.path.join(rom.ROOT, PICTURES[0]): ours(base.bars(m)), os.path.join(rom.ROOT, PICTURES[1]): ours(base.treemap(m))}
    s = open(README, encoding='utf-8').read()
    lack = [x for n in BLOCKS for x in ('<!-- %s:start -->' % n, '<!-- %s:end -->' % n) if s.count(x) != 1]
    if lack:
        print('progress: README.md left as it is, it needs each of these once: ' + ' '.join(lack), file=sys.stderr)
    else:
        for n, b in zip(BLOCKS, blocks):
            s = base.put_block(s, n, b)
        want[README] = s
    stale = [p for p, t in want.items() if not os.path.exists(p) or open(p, encoding='utf-8').read() != t]
    if '--check' in argv:
        if stale:
            print('progress: stale: ' + ', '.join(os.path.relpath(p, rom.ROOT) for p in stale), file=sys.stderr)
        return int(bool(stale or lack))
    for p in stale:
        os.makedirs(os.path.dirname(p), exist_ok=True)
        open(p, 'w', encoding='utf-8', newline='\n').write(want[p])
    for name, status in (('M1', base.CERTIFIED), ('byte exact', (base.M2, base.EXACT)), ('M2', (base.M2,)), ('behaviour exact', (base.SAME,)),
                         ('written, not certified', (base.WRITTEN,)), ('to do', (base.TODO,))):
        b, n = m.of(*status)
        print('%-24s %6s %9s of %s bytes %6s routines' % (name, base.pct(b, m.code), base.num(b), base.num(m.code), base.num(n)))
    return int(bool(lack))


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
