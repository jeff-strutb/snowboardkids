#!/usr/bin/env python3
"""Try the regular respellings of a function that is close to the ROM, all at once.

    python3 tools/sbk/respell.py                every function that is not exact
    python3 tools/sbk/respell.py ADDR...        these functions
    options: --seconds N (per function, 40)  --keep (write what matched into src)

IDO turns the same meaning into different words when operands, neighbouring
statements, declarations or the width of a local change places. This program
makes those changes one at a time, keeps the closest few, and goes on from them.
Only a respelling whose every word is the ROM's is ever written into the source,
so nothing it changes can be wrong; what stays unmatched is left as it was.
"""
import csv
import multiprocessing
import os
import re
import sys
import tempfile
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import grade  # noqa: E402
import rom  # noqa: E402

FUNC = r'(?m)^[A-Za-z][^;\n{}=]*\b%s\s*\([^;{}]*\)\s*\{.*?^\}'
ANYF = re.compile(r'(?m)^([A-Za-z][^;\n{}=]*\bfunc_[0-9A-F]{8}\s*\([^;{}]*\))\s*\{.*?^\}', re.S)
TYPES = ['s32', 's16', 'u16', 'u8', 's8', 'u32']
DECL = re.compile(r'^(\s+)((?:s|u)(?:8|16|32)) (\w+);$')
FLIP = {'==': '==', '!=': '!=', '<': '>', '>': '<', '<=': '>=', '>=': '<='}


def span_left(s, i):
    d = 0
    j = i - 1
    while j >= 0:
        c = s[j]
        if c in ')]':
            d += 1
        elif c in '([':
            if d == 0:
                break
            d -= 1
        elif d == 0 and (c in ',;?:{}\n' or s[j - 1:j + 1] in ('&&', '||') or
                         (c == '=' and s[j - 1] not in '=!<>' and s[j + 1] != '=')):
            break
        j -= 1
    return j + 1


def span_right(s, i):
    d = 0
    j = i
    while j < len(s):
        c = s[j]
        if c in '([':
            d += 1
        elif c in ')]':
            if d == 0:
                break
            d -= 1
        elif d == 0 and (c in ',;?:{}\n' or s[j:j + 2] in ('&&', '||')):
            break
        j += 1
    return j


def mutations(b):
    out = []
    head = b.index('{') + 1

    def put(new):
        if new != b:
            out.append(new)
    # comparisons with their sides changed over
    for m in re.finditer(r' (==|!=|<=|>=|<|>) ', b[head:]):
        i = head + m.start()
        a, e = span_left(b, i), span_right(b, i + len(m[0]))
        l, r = b[a:i].strip(), b[i + len(m[0]):e].strip()
        if re.fullmatch(r'-?\w+', r) and not re.match(r'[a-zA-Z]', r):
            pass
        elif l and r:
            lead = b[a:i][:len(b[a:i]) - len(b[a:i].lstrip())]
            put(b[:a] + lead + r + ' ' + FLIP[m[1]] + ' ' + l + b[e:])
        if m[1] in '<!=' and 'for' in b[b.rfind('\n', 0, i):i]:
            put(b[:i] + (' != ' if m[1] == '<' else ' < ') + b[i + len(m[0]):])
    # sums and products with their terms changed over
    for m in re.finditer(r' ([+*|&]) ', b[head:]):
        i = head + m.start()
        a, e = span_left(b, i), span_right(b, i + 3)
        prev = [x.end() for x in re.finditer(r' [-+*|&] | (?:<<|>>|==|!=|<=|>=|<|>|\+=|-=|=) |return ', b[a:i])]
        # smallest left term, and the whole left side
        d = 0
        for st in {a, a + (prev[-1] if prev else 0)}:
            l = b[st:i]
            nx = re.search(r' [-+*|&] | (?:<<|>>|==|!=|<=|>=|<|>) ', b[i + 3:e])
            for en in {e, i + 3 + nx.start() if nx else e}:
                r = b[i + 3:en]
                if l.count('(') == l.count(')') and r.count('(') == r.count(')') and l.count('[') == l.count(']') and \
                        r.count('[') == r.count(']') and l.strip() and r.strip() and '=' not in l + r:
                    lead = l[:len(l) - len(l.lstrip())]
                    if l.strip().startswith('return '):
                        lead, l = 'return ', l.strip()[7:]
                    put(b[:st] + lead + r + ' ' + m[1] + ' ' + l.strip() + b[en:])
    lines = b.split('\n')
    simple = [bool(re.match(r'^\s+[^/{}]*;$', x)) and not re.match(r'^\s+(return|break|goto|for|continue)\b', x) for x in lines]
    isdecl = [bool(re.match(r'^\s+(?:struct )?[A-Za-z]\w* \**\w+(\[[^=]*\])*;$', x)) and not re.match(r'^\s+return ', x) for x in lines]

    def join(ls):
        put('\n'.join(ls))
    for i in range(len(lines) - 1):
        ind = len(lines[i]) - len(lines[i].lstrip())
        if simple[i]:
            for k in (1, 2, 3):
                if i + k < len(lines) and all(simple[i:i + k + 1]) and isdecl[i] == isdecl[i + k] and \
                        len({len(x) - len(x.lstrip()) for x in lines[i:i + k + 1]}) == 1:
                    ls = lines[:i] + lines[i + 1:i + k + 1] + [lines[i]] + lines[i + k + 1:]
                    join(ls)
                    if k > 1:
                        join(lines[:i] + [lines[i + k]] + lines[i:i + k] + lines[i + k + 1:])
        # x = a; x op= b;  as one
        m = re.match(r'^(\s+)([^=;]+?) = (.*);$', lines[i])
        if m and i + 1 < len(lines):
            n = re.match(r'^(\s+)([^=;]+?) ([-+*/&|]|<<|>>)= (.*);$', lines[i + 1])
            if n and n[2] == m[2]:
                join(lines[:i] + ['%s%s = (%s) %s %s;' % (m[1], m[2], m[3], n[3], n[4])] + lines[i + 2:])
            n = re.match(r'^(\s+)([^=;]+?) = (.*);$', lines[i + 1])
            if n and n[3] == m[3] and re.fullmatch(r'-?\w+', m[3]):
                join(lines[:i] + ['%s%s = %s = %s;' % (m[1], m[2], n[2], m[3])] + lines[i + 2:])
                join(lines[:i] + ['%s%s = %s = %s;' % (m[1], n[2], m[2], m[3])] + lines[i + 2:])
        n = re.match(r'^(\s+)([^=;]+?) ([-+*/&|]|<<|>>)= (.*);$', lines[i])
        if n:
            r = n[4] if re.fullmatch(r'[\w.\[\]>-]+|\(.*\)', n[4]) else '(' + n[4] + ')'
            join(lines[:i] + ['%s%s = %s %s %s;' % (n[1], n[2], n[2], n[3], r)] + lines[i + 1:])
            if n[3] in '+*&|':
                join(lines[:i] + ['%s%s = %s %s %s;' % (n[1], n[2], r, n[3], n[2])] + lines[i + 1:])
        n = re.match(r'^(\s+)([^=;]+?) = (.*?) ([-+*/&|]|<<|>>) (.*);$', lines[i])
        if n and n[3] == n[2]:
            join(lines[:i] + ['%s%s %s= %s;' % (n[1], n[2], n[4], n[5])] + lines[i + 1:])
        m = DECL.match(lines[i])
        if m:
            for t in TYPES:
                if t != m[2]:
                    join(lines[:i] + ['%s%s %s;' % (m[1], t, m[3])] + lines[i + 1:])
            if m[3].startswith('unused'):
                join(lines[:i] + lines[i + 1:])
        m = re.match(r'^(\s+for \(.*; )(.+?), (.+)\) \{$', lines[i])
        if m:
            join(lines[:i] + ['%s%s, %s) {' % (m[1], m[3], m[2])] + lines[i + 1:])
        # if / else with its arms changed over
        m = re.match(r'^(\s+)if \((.*)\) \{$', lines[i])
        if m:
            try:
                e = lines.index(m[1] + '} else {', i)
                z = lines.index(m[1] + '}', e)
                if all(len(x) - len(x.lstrip()) > len(m[1]) for x in lines[i + 1:e] if x):
                    c = re.fullmatch(r'([^&|]+) (==|!=) ([^&|]+)', m[2])
                    if c:
                        neg = '%s %s %s' % (c[1], '!=' if c[2] == '==' else '==', c[3])
                    else:
                        neg = '!(%s)' % m[2]
                    join(lines[:i] + ['%sif (%s) {' % (m[1], neg)] + lines[e + 1:z] + [lines[e]] + lines[i + 1:e] + lines[z:])
            except ValueError:
                pass
    ds = [i for i, x in enumerate(isdecl) if x and i < 40]
    top = b[:head].count('\n')
    first = ds[0] if ds else top + 1
    last = first
    while last < len(lines) and isdecl[last]:
        last += 1
    k = 0
    while re.search(r'\bunused%s\b' % (k or ''), b):
        k += 1
    u = '    s32 unused%s;' % (k or '')
    for at in sorted({first, last} | set(range(first, last))):
        join(lines[:at] + [u] + lines[at:])
    return list(dict.fromkeys(out))


def score(r):
    return (0 if r['status'] == 'EXACT' else 1, int(r['different']) + (3 if r['status'] == 'SIZE' else 0))


def work(job):
    addr, path, limit = job
    t0 = time.time()
    text = open(path, encoding='utf-8').read()
    m = re.search(FUNC % ('func_' + addr), text, re.S)
    if not m:
        return addr, path, None, None, 0
    pre = ANYF.sub(lambda k: k[1] + ';', text[:m.start()])
    post = ANYF.sub(lambda k: k[1] + ';', text[m.end():])
    fd, tmp = tempfile.mkstemp('.c')
    os.close(fd)
    seen = set()
    n = 0

    def rate(b):
        nonlocal n
        n += 1
        open(tmp, 'w', encoding='utf-8').write(pre + b + post)
        rows, err = grade.run(tmp)
        for r in rows if not err else []:
            if r['address'].upper() == addr:
                return score(r)
        return (9, 9999)
    base = m[0]
    s0 = rate(base)
    beam = [(s0, base)]
    best = (s0, base)
    try:
        for depth in range(6):
            nxt = []
            for _, b in beam:
                for v in mutations(b):
                    if v in seen:
                        continue
                    seen.add(v)
                    s = rate(v)
                    if s[0] == 0:
                        return addr, path, v, s0, n
                    if s[0] == 1:
                        nxt.append((s, v))
                    if time.time() - t0 > limit:
                        raise TimeoutError
            nxt.sort(key=lambda x: (x[0], len(x[1])))
            nxt = [x for x in nxt if x[0] <= best[0]]
            if not nxt:
                break
            best = min(best, nxt[0], key=lambda x: x[0])
            beam = nxt[:3]
    except TimeoutError:
        pass
    finally:
        os.remove(tmp)
    return addr, path, None, (s0, best[0], best[1] if best[0] < s0 else ''), n


def main():
    a = sys.argv[1:]
    keep = '--keep' in a
    limit = 40
    if '--seconds' in a:
        k = a.index('--seconds')
        limit = float(a[k + 1])
        del a[k:k + 2]
    want = {x.upper() for x in a if not x.startswith('--')}
    rows = [r for r in csv.DictReader(open(grade.RESULT)) if r['status'] in ('DIFF', 'SIZE') and (not want or r['address'].upper() in want)]
    rows.sort(key=lambda r: -int(r['words']))
    jobs = [(r['address'].upper(), os.path.join(rom.ROOT, r['file']), limit) for r in rows]
    won, closer, tried = [], [], 0
    with multiprocessing.Pool(10) as p:
        for addr, path, v, info, n in p.imap_unordered(work, jobs, chunksize=1):
            tried += n
            if v:
                won.append((addr, path, v))
            elif info and info[2]:
                closer.append((addr, info))
    if keep:
        for addr, path, v in won:
            t = open(path, encoding='utf-8').read()
            m = re.search(FUNC % ('func_' + addr), t, re.S)
            open(path, 'w', encoding='utf-8').write(t[:m.start()] + v + t[m.end():])
    os.makedirs(os.path.join(rom.BUILD, 'closer'), exist_ok=True)
    for addr, i in closer:
        open(os.path.join(rom.BUILD, 'closer', addr + '.c'), 'w').write('/* %s -> %s */\n%s\n' % (i[0], i[1], i[2]))
    print('%d functions, %d spellings tried: %d now exact, %d closer (build/sbk/closer)' % (len(jobs), tried, len(won), len(closer)))
    print(' '.join(sorted(x[0] for x in won)))
    return 0


if __name__ == '__main__':
    sys.exit(main())
