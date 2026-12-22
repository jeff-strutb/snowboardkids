#!/usr/bin/env python3
"""fork.py: how native/sbk1/src was made from the decompilation, src/sbk.

    python3 native/sbk1/tools/fork.py            make the fork (refuses to overwrite one)
    python3 native/sbk1/tools/fork.py --protos   write include/functions.h again from the
                                                 definitions now in native/sbk1/src

The fork is the decomp's own C with the machine taken out of it. This script did
the part that needs no judgement:

  - calls that only served the N64's caches are gone;
  - a file's own prototypes of the game's functions are gone. The game's files
    declared what they called each in its own way, which a 32-bit machine
    forgave; a 64-bit one does not. include/functions.h has the one prototype of
    every function, taken from its definition.

Everything else was ported by hand. src/sbk is never edited for the port.
"""
import glob
import os
import re
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
PORT = os.path.dirname(HERE)
ROOT = os.path.dirname(os.path.dirname(PORT))
FROM = os.path.join(ROOT, 'src', 'sbk')
SRC = os.path.join(PORT, 'src')
OUT = os.path.join(PORT, 'include', 'functions.h')

CACHE = re.compile(r'^[ \t]*(?:void )?os(?:WritebackDCache|WritebackDCacheAll|InvalDCache|InvalICache)\([^;]*\);[^\n]*\n', re.M)
DEF = re.compile(r'^((?:[A-Za-z_][\w]*[ \t]+)+\**)([A-Za-z_]\w*)\(([^;{}]*)\)[ \t]*\{', re.M)
PROTO = re.compile(r'^((?:extern )?(?:[A-Za-z_][\w]*[ \t]+)+\**)([A-Za-z_]\w*)\(((?:[^;{}])*)\);[^\n]*\n', re.M)
# types every file has: the language's and what sbk.h and the headers it includes define.
# A record of another header (figure.h, menu.h) goes by its tag, as a file's own does.
SHARED = set('void char unsigned signed short long int float double const struct va_list'.split())
OTHERS = ''
_every = set(re.findall(r'#include "(\w+\.h)"', open(os.path.join(PORT, 'include', 'sbk.h'), encoding='utf-8').read())) | {'sbk.h'}
for h in glob.glob(os.path.join(PORT, 'include', '*.h')) + [os.path.join(PORT, 'platform', 'include', 'sbk_image.h')]:
    if h != OUT:
        t = re.sub(r'/\*.*?\*/', '', open(h, encoding='utf-8').read(), flags=re.S)
        if os.path.dirname(h) == os.path.dirname(OUT) and os.path.basename(h) not in _every:
            OTHERS += t
            continue
        SHARED |= set(re.findall(r'\}\s*(\w+)\s*;', t))
        SHARED |= set(re.findall(r'^\s*typedef\s+[^{};]*?(\w+)\s*;', t, re.M))


def files():
    out = []
    for dp, _, fn in os.walk(SRC):
        out += [os.path.join(dp, f) for f in fn if f.endswith('.c')]
    return sorted(out)


def strip_comments(t):
    return re.sub(r'/\*.*?\*/', '', t, flags=re.S)


def definitions():
    """[(file, return type, name, parameters)] in the order of the files"""
    out = []
    for f in files():
        t = strip_comments(open(f, encoding='utf-8').read())
        for m in DEF.finditer(t):
            ret = ' '.join(m.group(1).split())
            if ret.split()[0] in ('else', 'return', 'static', 'typedef', 'struct') and ret.split()[0] != 'struct':
                continue
            out.append((f, ret, m.group(2), ' '.join(m.group(3).split()), t))
    return out


def tag_of(name, text):
    """the struct tag behind a file's own typedef; None when it is not a record"""
    if re.search(r'typedef\s+struct\s+%s\b' % re.escape(name), text):
        return name
    m = re.search(r'typedef\s+struct\s+(\w+)\s*\{(?:[^{}]|\{[^{}]*\})*\}\s*%s\s*;' % re.escape(name), text)
    return m.group(1) if m else None


def spell(decl, text, bad):
    def sub(m):
        w = m.group(0)
        if w in SHARED or w == 'struct':
            return w
        if re.match(r'^[A-Z]', w):
            tag = tag_of(w, text) or tag_of(w, OTHERS)
            if tag:
                return 'struct ' + tag
            bad.append(w)
        return w
    return re.sub(r'(?<!struct )\b[A-Za-z_]\w*\b(?=\s*\*|\s+\w)', sub, decl)


def protos():
    lines, skipped = [], []
    area = None
    tags = set()
    for f, ret, name, params, text in definitions():
        bad = []
        line = '%s%s%s(%s);' % (spell(ret + ' x', text, bad)[:-2], '' if ret.endswith('*') else ' ', name,
                                spell(params, text, bad) if params not in ('', 'void') else 'void')
        rel = os.path.relpath(f, SRC)
        if bad:
            skipped.append('%s in %s: %s has no tag' % (name, rel, ', '.join(sorted(set(bad)))))
            continue
        tags |= set(re.findall(r'struct (\w+)', line))
        if rel != area:
            lines += ['', '/* %s */' % rel]
            area = rel
        lines.append(line)
    head = ['/* functions.h: every function of the game, once, as it is defined.',
            ' * Written by tools/fork.py --protos from the definitions in src; do not edit.',
            ' * A record of a file\'s own is named by its tag. */',
            '#ifndef SBK_FUNCTIONS_H', '#define SBK_FUNCTIONS_H', '']
    head += ['struct %s;' % t for t in sorted(tags)]
    tmp = '%s.%d' % (OUT, os.getpid())
    open(tmp, 'w', encoding='utf-8').write('\n'.join(head + lines + ['', '#endif', '']))
    os.replace(tmp, OUT)      # several people port at once
    print('functions.h: %d prototypes, %d left out' % (sum(l.endswith(');') for l in lines), len(skipped)))
    for s in skipped:
        print('  ' + s)


def fork():
    if os.path.exists(os.path.join(SRC, 'FORKED-FROM')):
        sys.exit('fork.py: native/sbk1/src is there already; it is ported by hand from here on')
    for area in sorted(os.listdir(FROM)):
        p = os.path.join(FROM, area)
        if os.path.isdir(p) and area != 'include':
            shutil.copytree(p, os.path.join(SRC, area), ignore=shutil.ignore_patterns('.DS_Store'))
    names = {n for _, _, n, _, _ in definitions()}
    for f in files():
        t = open(f, encoding='utf-8').read()
        t = CACHE.sub('', t)
        t = PROTO.sub(lambda m: '' if m.group(2) in names else m.group(0), t)
        t = re.sub(r'\n{3,}', '\n\n', t)
        open(f, 'w', encoding='utf-8').write(t)
    head = subprocess.run(['git', 'rev-parse', 'HEAD'], cwd=ROOT, capture_output=True, text=True).stdout
    open(os.path.join(SRC, 'FORKED-FROM'), 'w').write(head)
    print('forked %d files' % len(files()))


if __name__ == '__main__':
    if '--protos' not in sys.argv:
        fork()
    protos()
