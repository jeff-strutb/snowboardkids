#!/usr/bin/env python3
"""Look for the wording of a function that compiles to the original's bytes.

    python3 tools/sbk2/search.py [--seconds N] [--jobs N] [--apply] [ADDRESS...]

For functions that are not exact yet (all of them when none is given): makes
small rewrites of the C, such as the order of two statements, the order of a
sum, a local's width, a condition turned round, a value kept in a local, and
keeps those that bring the machine code nearer the original's; changes the
result does not need are undone at the end. A rewrite may
change what the C does, so nothing but an EXACT result is ever used: --apply
puts those into the source, all others only leave a note of how near they came
in build/sbk2/search/.
"""
import argparse
import difflib
import math
import multiprocessing
import os
import random
import re
import subprocess
import sys
import time

sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'sbk'))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import codemap  # noqa: E402
import grade  # noqa: E402
import rom  # noqa: E402

OUT = os.path.join(rom.BUILD, 'search')
DEF = r'^[A-Za-z_][^\n;=]*\b%s\((?:[^;{}]*)\) \{\n(?:.*?\n)??\}\n'
WORD = r'(?:[\w.]|->|\[[\w.+\- >]*\])+'
CALL = WORD + r'(?:\([^()\n]*\))?'
TYPES = ['s32', 's16', 'u16', 'u8', 's8', 'u32']


def span(s, name):
    m = re.search(DEF % re.escape(name), s, re.M | re.S)
    return m and m.span()


def alone(s, name):
    """the file with every other function cut down to its prototype -> (before, function, after)"""
    a, b = span(s, name)

    def cut(t):
        t = re.sub(r'/\*(?! @flags).*?\*/', '', t, flags=re.S)
        return re.sub(r'^((?!#)[A-Za-z_][^\n;={}]*\([^;{}]*\)) \{\n.*?^\}\n', r'\1;\n', t, flags=re.M | re.S)
    return cut(s[:a]), s[a:b], cut(s[b:])


# ------------------------------------------------------------------ rewrites
# each takes the function's lines and a random source, and returns new lines or None

def indent(x):
    return len(x) - len(x.lstrip(' '))


def is_decl(x):
    return bool(re.match(r'    (?:const |struct |unsigned |signed )?[A-Za-z_]\w* \*?\*?\(?\*?\w+[^=()]*\)?(?:\[[^\]]*\])*;$', x)) and not x.startswith('    return')


def simple(x):
    return x.endswith(';') and not is_decl(x) and not re.match(r'\s*(return|break|continue|goto|case|default|if|for|while|\})', x)


def pick(r, v):
    return r.choice(v) if v else None


def swap_statements(L, r):
    k = pick(r, [i for i in range(1, len(L) - 1) if simple(L[i]) and simple(L[i + 1]) and indent(L[i]) == indent(L[i + 1])])
    if k is None:
        return None
    n = k + 1
    while n + 1 < len(L) and simple(L[n + 1]) and indent(L[n + 1]) == indent(L[k]) and r.random() < 0.35:
        n += 1
    x = L[:]
    if r.random() < 0.5:
        x.insert(n, x.pop(k))
    else:
        x.insert(k, x.pop(n))
    return x


def swap_decls(L, r):
    d = [i for i in range(1, len(L)) if is_decl(L[i])]
    if len(d) < 2:
        return None
    a, b = r.sample(d, 2)
    x = L[:]
    x.insert(b, x.pop(a))
    return x


def edit(L, r, rx, f):
    """one match of rx in the body's statements, replaced by f(match)"""
    at = [(i, m) for i in range(1, len(L)) if not is_decl(L[i]) for m in re.finditer(rx, L[i])]
    if not at:
        return None
    i, m = r.choice(at)
    t = f(m)
    if t is None or t == m[0]:
        return None
    x = L[:]
    x[i] = L[i][:m.start()] + t + L[i][m.end():]
    return x


def commute(L, r):
    return edit(L, r, r'(?<![\w.>*&/\-] )(?<![\w.>\]])(%s) (\+|\*|&|\||==|!=) (%s)(?![\w(\[.]|->)' % (CALL, CALL), lambda m: '%s %s %s' % (m[3], m[2], m[1]))


def turn_compare(L, r):
    other = {'<': '>', '>': '<', '<=': '>=', '>=': '<='}
    return edit(L, r, r'(?<![\w.>\]] )(?<![\w.>\]])(%s) (<=|>=|<|>) (%s)(?=[);&| ])' % (CALL, CALL), lambda m: '%s %s %s' % (m[3], other[m[2]], m[1]))


def edge(L, r):
    def f(m):
        n = int(m[2], 0)
        return {'<': '<= %d' % (n - 1), '>': '>= %d' % (n + 1), '<=': '< %d' % (n + 1), '>=': '> %d' % (n - 1)}[m[1]]
    return edit(L, r, r'(<=|>=|<|>) (-?(?:0x[0-9A-Fa-f]+|\d+))(?=[); ])', f)


def regroup(L, r):
    def f(m):
        a, b, c = m[1], m[2], m[3]
        return r.choice(['%s + (%s + %s)' % (a, b, c), '%s + %s + %s' % (a, c, b), '%s + %s + %s' % (b, c, a), '(%s + %s) + %s' % (a, b, c)])
    return edit(L, r, r'(?<![\w.>*/\-] )(?<![\w.>\]])(%s) \+ (%s) \+ (%s)(?![\w(\[.]| [*/]|->)' % (CALL, CALL, CALL), f)


def shift(L, r):
    if r.random() < 0.5:
        return edit(L, r, r' \* (0x[0-9A-Fa-f]+|\d+)\b', lambda m: ' << %d' % int(math.log2(int(m[1], 0)))
                    if int(m[1], 0) > 1 and int(m[1], 0) & (int(m[1], 0) - 1) == 0 else None)
    return edit(L, r, r'(%s) << (\d+)' % CALL, lambda m: '%s * 0x%X' % (m[1], 1 << int(m[2])))


def spell_step(L, r):
    if r.random() < 0.5:
        return edit(L, r, r'(%s) ([-+*|&])= ([^;]+);' % WORD,
                    lambda m: r.choice(['%s = %s %s %s;' % (m[1], m[1], m[2], m[3] if re.match(CALL + '$', m[3]) else '(' + m[3] + ')'),
                                        '%s = %s %s %s;' % (m[1], '(' + m[3] + ')', m[2], m[1]) if m[2] != '-' else m[0]]))
    return edit(L, r, r'(%s) = \1 ([-+*|&]) (%s);' % (WORD, CALL), lambda m: '%s %s= %s;' % (m[1], m[2], m[3]))


def width(L, r):
    d = [i for i in range(0, len(L)) if re.match(r'    (%s) \w+;$' % '|'.join(TYPES), L[i])]
    if d and r.random() < 0.8:
        i = r.choice(d)
        return L[:i] + [re.sub(r'\w+', r.choice(TYPES), L[i], count=1)] + L[i + 1:]
    m = pick(r, list(re.finditer(r'\b(%s)(?= \w+[,)])' % '|'.join(TYPES), L[0])))
    return m and [L[0][:m.start()] + r.choice(TYPES) + L[0][m.end():]] + L[1:]


def cast(L, r):
    if r.random() < 0.3:
        return edit(L, r, r'\((?:%s)\)' % '|'.join(TYPES), lambda m: '')
    return edit(L, r, r'(?<=[(=+\-*,] )(?<!\w )(%s)(?=[ ;,)])|(?<=\()(%s)(?=[ ;,)])' % (CALL, CALL),
                lambda m: '(%s)%s' % (r.choice(TYPES), m[0]) if not re.match(r'\d|if|return', m[0]) else None)


def by_address(L, r):
    if r.random() < 0.3:
        return edit(L, r, r'\*&(?=D_)', lambda m: '')
    return edit(L, r, r'(?<![&\w])D_[0-9A-F]{8}(?:\[[^\[\]]+\])+(?:\.\w+)*(?=[ ;,)])(?! [-+|&*]?= )', lambda m: '*&' + m[0])


def turn_if(L, r):
    at = []
    for i, x in enumerate(L):
        if re.match(r' +if \(.*\) \{$', x):
            p = indent(x)
            e = next((j for j in range(i + 1, len(L)) if indent(L[j]) == p and L[j].strip().startswith('}')), None)
            if e and L[e].strip() == '} else {':
                z = next((j for j in range(e + 1, len(L)) if indent(L[j]) == p and L[j].strip() == '}'), None)
                if z:
                    at.append((i, e, z))
    if not at:
        return None
    i, e, z = r.choice(at)
    c = re.match(r' +if \((.*)\) \{$', L[i])[1]
    neg = {'==': '!=', '!=': '==', '<': '>=', '>=': '<', '>': '<=', '<=': '>'}
    m = re.match(r'([^&|()]*(?:\([^()]*\))?[^&|()]*) (==|!=|<=|>=|<|>) ([^&|()]+)$', c)
    if m:
        c = '%s %s %s' % (m[1], neg[m[2]], m[3])
    elif re.match(CALL + '$', c):
        c = c + ' == 0'
    else:
        c = '!(%s)' % c
    return L[:i] + [' ' * indent(L[i]) + 'if (%s) {' % c] + L[e + 1:z] + [L[e]] + L[i + 1:e] + L[z:]


def split_and(L, r):
    at = [i for i, x in enumerate(L) if re.match(r' +if \([^|]* && [^|]*\) \{$', x)]
    k = pick(r, at)
    if k is None:
        return None
    p = indent(L[k])
    e = next((j for j in range(k + 1, len(L)) if indent(L[j]) == p and L[j].strip().startswith('}')), None)
    if e is None or L[e].strip() != '}':
        return None
    c = re.match(r' +if \((.*)\) \{$', L[k])[1].split(' && ')
    n = r.randrange(1, len(c))
    a, b = ' && '.join(c[:n]), ' && '.join(c[n:])
    if a.count('(') != a.count(')'):
        return None
    return L[:k] + [' ' * p + 'if (%s) {' % a, ' ' * p + '    if (%s) {' % b] + ['    ' + x for x in L[k + 1:e]] + [' ' * p + '    }'] + L[e:]


def keep(L, r):
    """a value put in a local first"""
    at = [(i, m) for i in range(1, len(L)) if simple(L[i]) for m in re.finditer(r'(?<=[(=,+\-*] )(%s)(?=[;,)]| [-+*])|(?<=\()(%s)(?=[,)]| [-+*])' % (CALL, CALL), L[i])]
    at = [(i, m) for i, m in at if not re.match(r'(0x[0-9A-Fa-f]+|\d+|sizeof.*|[su](8|16|32))$', m[0]) and ('->' in m[0] or '.' in m[0] or '(' in m[0] or '[' in m[0])]
    if not at or 'kept' in ''.join(L):
        return None
    i, m = r.choice(at)
    x = L[:]
    x[i] = L[i][:m.start()] + 'kept' + L[i][m.end():]
    x.insert(i, ' ' * indent(L[i]) + 'kept = %s;' % m[0])
    d = max([j for j in range(1, len(L)) if is_decl(L[j])] or [0])
    x.insert(d + 1, '    %s kept;' % r.choice(['s32', 's32', 's16', 'u16', 'u8']))
    return x


def unkeep(L, r):
    """a local used once goes away"""
    at = []
    for i in range(1, len(L)):
        m = re.match(r' +(\w+) = ([^=;]+);$', L[i])
        if m:
            u = [j for j in range(1, len(L)) if j != i and not is_decl(L[j]) and re.search(r'\b%s\b' % m[1], L[j])]
            if len(u) == 1 and u[0] > i and len(re.findall(r'\b%s\b' % m[1], L[u[0]])) == 1:
                at.append((i, u[0], m))
    if not at:
        return None
    i, j, m = r.choice(at)
    x = L[:]
    v = m[2] if re.match(CALL + '$', m[2]) else '(' + m[2] + ')'
    x[j] = re.sub(r'\b%s\b' % m[1], lambda _: v, L[j])
    del x[i]
    return x


def chain(L, r):
    at = [i for i in range(1, len(L) - 1) if re.match(r' +%s = -?\w+;$' % WORD, L[i]) and re.match(r' +%s = -?\w+;$' % WORD, L[i + 1])
          and L[i].split(' = ')[1] == L[i + 1].split(' = ')[1] and indent(L[i]) == indent(L[i + 1])]
    k = pick(r, at)
    if k is not None and r.random() < 0.6:
        a, b = L[k].strip(), L[k + 1].strip()
        if r.random() < 0.5:
            a, b = b, a
        return L[:k] + [' ' * indent(L[k]) + a.split(' = ')[0] + ' = ' + b] + L[k + 2:]
    k = pick(r, [i for i in range(1, len(L)) if re.match(r' +%s = %s = [^=;]+;$' % (WORD, WORD), L[i])])
    if k is None:
        return None
    a, b, c = L[k].strip()[:-1].split(' = ')
    v = [' ' * indent(L[k]) + '%s = %s;' % (a, c), ' ' * indent(L[k]) + '%s = %s;' % (b, c)]
    r.shuffle(v)
    return L[:k] + v + L[k + 1:]


def loop(L, r):
    k = pick(r, [i for i in range(1, len(L)) if re.match(r' +(for|while) \(', L[i]) and L[i].endswith('{')])
    if k is None:
        return None
    m = re.match(r'( +)for \((.*?); (.*?); (.*?)\) \{$', L[k])
    if m:
        p = len(m[1])
        e = next((j for j in range(k + 1, len(L)) if indent(L[j]) == p and L[j].strip() == '}'), None)
        if e is None or any('continue' in x for x in L[k:e]):
            return None
        if r.random() < 0.5 and m[2]:
            return L[:k] + [m[1] + m[2] + ';', m[1] + 'do {'] + L[k + 1:e] + [m[1] + '    ' + m[4] + ';', m[1] + '} while (%s);' % m[3]] + L[e + 1:]
        v = re.match(r'(\w+) < (%s)$' % WORD, m[3])
        return v and L[:k] + ['%sfor (%s; %s != %s; %s) {' % (m[1], m[2], v[1], v[2], m[4])] + L[k + 1:]
    return None


MOVES = [(swap_statements, 6), (swap_decls, 3), (commute, 5), (turn_compare, 2), (edge, 1), (regroup, 3), (shift, 1), (spell_step, 2), (width, 5),
         (cast, 3), (by_address, 2), (turn_if, 2), (split_and, 1), (keep, 3), (unkeep, 3), (chain, 2), (loop, 1)]
BAG = [f for f, n in MOVES for _ in range(n)]


# ------------------------------------------------------------------ the search

def score(d, before, body, after, name, va, theirs):
    c = os.path.join(d, 'a.c')
    with open(c, 'w', encoding='utf-8') as h:
        h.write(before + body + after)
    try:
        o, _ = grade.compile_c(c)
        if o is None:
            return None
        g = grade.Grader(o, {name: va})
        if name not in g.fn:
            return None
        x = g.grade(name, va)
    except (subprocess.SubprocessError, OSError, ValueError, IndexError, KeyError):
        return None
    if x['status'] == 'EXACT':
        return 0
    return x['different'] + 0.5 * abs(g.fn[name][1] - g.fn[name][0] - 4 * theirs) / 4 + 0.5


def least(first, found, exact):
    """undo every change the result does not need"""
    again = True
    while again:
        again = False
        for op, a, b, c, d in difflib.SequenceMatcher(None, first, found, autojunk=False).get_opcodes():
            if op != 'equal':
                x = found[:c] + first[a:b] + found[d:]
                if exact('\n'.join(x)):
                    found, again = x, True
                    break
    return found


def work(job):
    path, name, va, seconds, seed = job
    r = random.Random(seed)
    before, body, after = alone(open(path, encoding='utf-8').read(), name)
    d = os.path.join(OUT, 'tmp-%08X-%d' % (va, seed))
    os.makedirs(d, exist_ok=True)
    n, end = 0, time.time() + seconds
    theirs = len(codemap.by_va()[va].ins)
    first = best = here = score(d, before, body, after, name, va, theirs)
    bl = hl = body.split('\n')
    seen = {body}
    while best and time.time() < end:
        x = hl
        for _ in range(r.choice((1, 1, 1, 2, 2, 3))):
            x = r.choice(BAG)(x, r) or x
        t = '\n'.join(x)
        if t in seen:
            continue
        seen.add(t)
        n += 1
        s = score(d, before, t, after, name, va, theirs)
        if s is None:
            continue
        if s <= here or r.random() < math.exp((here - s) / 0.7):
            hl, here = x, s
        if s < best:
            bl, best = x, s
        if n % 400 == 0:                        # go back to the best now and then
            hl, here = bl, best
    if best == 0 and first:
        bl = least(body.split('\n'), bl, lambda t: score(d, before, t, after, name, va, theirs) == 0)
    for f in os.listdir(d):
        os.unlink(os.path.join(d, f))
    os.rmdir(d)
    t = '\n'.join(bl)
    if best is not None and (first is None or best < first):
        open(os.path.join(OUT, '%08X.c' % va), 'w', encoding='utf-8').write('/* %s: %s before, %s now */\n%s' % (path, first, best, t))
    return path, name, va, first, best, n, t


def main():
    a = argparse.ArgumentParser()
    a.add_argument('--seconds', type=float, default=40)
    a.add_argument('--jobs', type=int, default=6)
    a.add_argument('--seed', type=int, default=1)
    a.add_argument('--most', type=float, default=1e9, help='leave out functions with more words different than this')
    a.add_argument('--apply', action='store_true')
    a.add_argument('--skip', default='', help='files to leave alone, a regular expression')
    a.add_argument('address', nargs='*')
    a = a.parse_args()
    want = {int(x, 16) for x in a.address}
    os.makedirs(OUT, exist_ok=True)
    jobs = []
    for rows, _ in grade.grade_all(grade.sources()):
        for x in rows:
            va = int(x['address'], 16)
            if x['status'] in ('DIFF', 'SIZE') and (va in want or not want) and x['different'] <= a.most:
                p = os.path.join(rom.ROOT, x['file'])
                if (a.skip and re.search(a.skip, p)) or not span(open(p, encoding='utf-8').read(), x['name']):
                    print('left out %08X %s' % (va, x['file']))
                    continue
                jobs.append((x['different'], (p, x['name'], va, a.seconds, a.seed)))
    jobs = [j for _, j in sorted(jobs)]
    print('%d functions, about %d s' % (len(jobs), len(jobs) * a.seconds / a.jobs + 5), flush=True)
    done = 0
    with multiprocessing.get_context('fork').Pool(a.jobs) as p:
        for path, name, va, first, best, n, t in p.imap_unordered(work, jobs):
            if best == 0:
                done += 1
                if a.apply:
                    s = open(path, encoding='utf-8').read()
                    i, j = span(s, name)
                    open(path, 'w', encoding='utf-8').write(s[:i] + t + s[j:])
            print('%08X %-26s %s -> %s  (%d tries)' % (va, os.path.basename(path), first, 'EXACT' if best == 0 else best, n), flush=True)
    print('%d of %d found' % (done, len(jobs)))


if __name__ == '__main__':
    main()
