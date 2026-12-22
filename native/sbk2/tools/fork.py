#!/usr/bin/env python3
"""fork.py: how native/sbk2/src was made from the decompilation, src/sbk2.

    python3 native/sbk2/tools/fork.py            make the fork (refuses to overwrite one)
    python3 native/sbk2/tools/fork.py --protos   write include/functions.h again from the
                                                 definitions now in native/sbk2/src

The fork is the decomp's own C with the machine taken out of it. This script did
the part that needs no judgement:

  - calls that only served the N64's caches are gone;
  - a file's own prototypes of the game's functions are gone. The game's files
    declared what they called each in its own way, which a 32-bit machine
    forgave; a 64-bit one does not. include/functions.h has the one prototype of
    every function, taken from its definition.

  - a record without a tag has its name as one, for the prototypes;
  - the tokens that have a name (config/sbk2/names.csv, names.d, library.csv) are
    given it. The decompilation puts its names in at its very end.

Everything else was ported by hand. src/sbk2 is never edited for the port.
"""
import csv
import glob
import os
import re
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
PORT = os.path.dirname(HERE)
ROOT = os.path.dirname(os.path.dirname(PORT))
FROM = os.path.join(ROOT, 'src', 'sbk2')
SRC = os.path.join(PORT, 'src')
OUT = os.path.join(PORT, 'include', 'functions.h')

CONFIG = os.path.join(ROOT, 'config', 'sbk2')
TOKEN = re.compile(r'\b(?:func_[0-9A-F]{8}|D_[0-9A-F]{8}|pl[0-9A-F]{3})(?=_end\b|\b)')
CACHE = re.compile(r'^[ \t]*(?:void )?os(?:WritebackDCache|WritebackDCacheAll|InvalDCache|InvalICache)\([^;]*\);[^\n]*\n', re.M)
DEF = re.compile(r'^((?:[A-Za-z_][\w]*[ \t]+)+\**)([A-Za-z_]\w*)\(([^;{}]*)\)[ \t]*\{', re.M)
PROTO = re.compile(r'^((?:extern )?(?:[A-Za-z_][\w]*[ \t]+)+\**)([A-Za-z_]\w*)\(((?:[^;{}])*)\);[^\n]*\n', re.M)
# types every file has: the language's and what sbk.h and the headers it includes define.
# A record of another header (figure.h, menu.h) goes by its tag, as a file's own does.
SHARED = set('void char unsigned signed short long int float double const struct va_list'.split())
OTHERS = ''
_every = set(re.findall(r'#include "(\w+\.h)"', open(os.path.join(PORT, 'include', 'sbk2.h'), encoding='utf-8').read())) | {'sbk2.h'}
for h in glob.glob(os.path.join(PORT, 'include', '*.h')) + [os.path.join(PORT, 'platform', 'include', 'sbk_image.h')]:
    if h != OUT:
        t = re.sub(r'/\*.*?\*/', '', open(h, encoding='utf-8').read(), flags=re.S)
        if os.path.dirname(h) == os.path.dirname(OUT) and os.path.basename(h) not in _every:
            OTHERS += t
            continue
        SHARED |= set(re.findall(r'\}\s*(\w+)\s*;', t))
        SHARED |= set(re.findall(r'^\s*typedef\s+[^{};]*?(\w+)\s*;', t, re.M))


TAGLESS = re.compile(r'^typedef struct \{((?:[^{}]|\{(?:[^{}]|\{[^{}]*\})*\})*)\}\s*(\w+);', re.M)


def names():
    """{token: name}; names.csv before the writers' own files, the library's last"""
    out, taken = {}, set()
    for f in [os.path.join(CONFIG, 'names.csv')] + sorted(glob.glob(os.path.join(CONFIG, 'names.d', '*.csv'))):
        for r in csv.reader(open(f, encoding='utf-8')):
            if len(r) > 1 and r[0] != 'token' and r[0] not in out and r[1] not in taken:
                out[r[0]] = r[1]
                taken.add(r[1])
    for r in csv.reader(open(os.path.join(CONFIG, 'library.csv'), encoding='utf-8')):
        if len(r) > 1 and r[0] != 'address':
            out.setdefault('func_' + r[0], r[1])
    return out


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
    """'struct TAG' or 'union TAG' behind a file's own typedef; None when it is not a record"""
    m = re.search(r'typedef\s+(struct|union)\s+%s\b' % re.escape(name), text)
    if m:
        return '%s %s' % (m.group(1), name)
    m = re.search(r'typedef\s+(struct|union)\s+(\w+)\s*\{(?:[^{}]|\{[^{}]*\})*\}\s*%s\s*;' % re.escape(name), text)
    return '%s %s' % m.groups() if m else None


def spell(decl, text, bad):
    def sub(m):
        w = m.group(0)
        if w in SHARED or w in ('struct', 'union'):
            return w
        if re.match(r'^[A-Z]', w):
            tag = tag_of(w, text) or tag_of(w, OTHERS)
            if tag:
                return tag
            bad.append(w)
        return w
    return re.sub(r'(?<!struct )(?<!union )\b[A-Za-z_]\w*\b(?=\s*\*|\s+\w)', sub, decl)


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
        tags |= set(re.findall(r'(?:struct|union) \w+', line))
        if rel != area:
            lines += ['', '/* %s */' % rel]
            area = rel
        lines.append(line)
    head = ['/* functions.h: every function of the game, once, as it is defined.',
            ' * Written by tools/fork.py --protos from the definitions in src; do not edit.',
            ' * A record of a file\'s own is named by its tag. */',
            '#ifndef SBK2_FUNCTIONS_H', '#define SBK2_FUNCTIONS_H', '']
    head += ['%s;' % t for t in sorted(tags)]
    tmp = '%s.%d' % (OUT, os.getpid())
    open(tmp, 'w', encoding='utf-8').write('\n'.join(head + lines + ['', '#endif', '']))
    os.replace(tmp, OUT)      # several people port at once
    print('functions.h: %d prototypes, %d left out' % (sum(l.endswith(');') for l in lines), len(skipped)))
    for s in skipped:
        print('  ' + s)


def fork():
    if os.path.exists(os.path.join(SRC, 'FORKED-FROM')):
        sys.exit('fork.py: native/sbk2/src is there already; it is ported by hand from here on')
    for area in sorted(os.listdir(FROM)):
        p = os.path.join(FROM, area)
        if os.path.isdir(p) and area != 'include':
            shutil.copytree(p, os.path.join(SRC, area), ignore=shutil.ignore_patterns('.DS_Store'))
    called = names()
    for f in files():
        t = open(f, encoding='utf-8').read()
        t = TOKEN.sub(lambda m: called.get(m.group(0), m.group(0)), t)
        t = TAGLESS.sub(lambda m: 'typedef struct %s {%s} %s;' % (m.group(2), m.group(1), m.group(2)), t)
        open(f, 'w', encoding='utf-8').write(t)
    defined = {n for _, _, n, _, _ in definitions()}
    for f in files():
        t = open(f, encoding='utf-8').read()
        t = CACHE.sub('', t)
        t = PROTO.sub(lambda m: '' if m.group(2) in defined else m.group(0), t)
        t = re.sub(r'\n{3,}', '\n\n', t)
        open(f, 'w', encoding='utf-8').write(t)
    head = subprocess.run(['git', 'rev-parse', 'HEAD'], cwd=ROOT, capture_output=True, text=True).stdout
    open(os.path.join(SRC, 'FORKED-FROM'), 'w').write(head)
    base = os.path.join(ROOT, 'build', 'native', 'sbk2', 'fork-base')
    shutil.rmtree(base, ignore_errors=True)
    shutil.copytree(SRC, base)
    print('forked %d files' % len(files()))


if __name__ == '__main__':
    if '--protos' not in sys.argv:
        fork()
    protos()
