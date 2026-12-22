#!/usr/bin/env python3
"""Names: collected from the writers, checked, and put in place of the tokens.

    python3 tools/sbk/names.py merge     fold config/sbk/names.d/*.csv into config/sbk/names.csv
    python3 tools/sbk/names.py apply     put the names in the C and its headers; safe to repeat
    python3 tools/sbk/names.py left      the tokens still in src/sbk, most used first

A token stands for a thing until it has a name: func_80012345, D_80012345, or a
record's prefix and the field's offset (pl2F4, unk12). A prefix is whatever a
header uses that way: /* 0x2F4 */ s16 pl2F4;

Proposals are rows of token,name,meaning, and lot if known: the CSV of the lot
that holds the function (its file name without .csv). Without it the listings
under build/sbk/lots tell: NN.txt belongs to lotNN.csv. Where they disagree about
a function, the proposal from its own lot wins; otherwise the name most files
propose. What that does not settle is printed and left out, and so is a name
that is taken, that is a word of C, or that only says an address or an offset
again. A token that has a name in names.csv keeps it: change it there by hand.
Exit 1 when something was left out.
"""
import collections
import csv
import glob
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rom  # noqa: E402
import sym  # noqa: E402

NAMES = os.path.join(rom.CONFIG, 'names.csv')
PROPOSED = os.path.join(rom.CONFIG, 'names.d')
WORD = re.compile(r'[A-Za-z_]\w*')
COMMENT = re.compile(r'/\*.*?\*/|//[^\n]*|"(?:\\.|[^"\\\n])*"', re.S)
FIELD = re.compile(r'/\*\s*0x([0-9A-Fa-f]+)\s*\*/[^;/]*?\b([a-z][a-z_]*?)([0-9A-F]{2,4})\b\s*(?:\[[^;]*)?;')
GENERIC = ('field unk unknown func function sub fn loc data dat var d pl off offset byte half word val value flag flags arr '
           'array ptr struct member global g gbl s u bss table tbl item obj object player param arg pad at').split()
NOTHING = 'field unk unknown func function sub fn loc dat d off offset'.split()       # say nothing before any number
KEYWORDS = set('''auto break case char const continue default do double else enum extern float for goto if int long register
    return short signed sizeof static struct switch typedef union unsigned void volatile while inline restrict asm
    s8 u8 s16 u16 s32 u32 s64 u64 f32 f64 NULL TRUE FALSE'''.split())


def sources():
    return sorted(os.path.join(d, f) for d, _, fs in os.walk(rom.SRC) for f in fs if f.endswith(('.c', '.h')))


def read(path):
    return open(path, encoding='utf-8').read()


def code(s):
    """a source without its comments and strings"""
    return COMMENT.sub(' ', s)


_prefixes = None


def prefixes():
    """what the headers and files put before a field's offset"""
    global _prefixes
    if _prefixes is None:
        _prefixes = {'pl', 'unk'}
        for p in sources():
            for at, pre, digits in FIELD.findall(read(p)):
                if int(at, 16) == int(digits, 16):
                    _prefixes.add(pre)
        _prefixes.discard('pad')
    return _prefixes


def token_rx():
    return re.compile(r'\b(?:(?:func|D)_[0-9A-F]{8}(?:_end)?|(?:%s)[0-9A-F]{2,4})\b' % '|'.join(sorted(prefixes())))


# What a name must not look like to count as one: the tokens, and the names a
# machine draft gives to what nobody has looked at.
DRAFT = r'pad[0-9A-F]{2,4}|arg\d+|(?:temp|var|phi)_\w+|sp[0-9A-F]{2,3}'


def placeholders(text):
    """the placeholder tokens in a piece of C, comments left out"""
    rx = re.compile(r'%s|\b(?:%s)\b' % (token_rx().pattern, DRAFT))
    return sorted(set(rx.findall(code(text))))


def digits(token):
    m = sym.TOKEN.match(token)
    return m.group(1) if m else re.search(r'[0-9A-F]+$', token).group(0)


def restates(token, name):
    """does the name only say where the thing lies?"""
    d = digits(token).lstrip('0') or '0'
    m = re.match(r'(.*?)_*(?:0x)?([0-9A-Fa-f]+)$', name)
    if len(d) >= 7 and d[-5:].lower() in name.lower():
        return True
    if token_rx().fullmatch(name):
        return True
    if not m:
        return False
    rest = m.group(1).lower().strip('_')
    n = m.group(2).lstrip('0').upper() or '0'
    if not re.search(r'\d', n):
        return False
    if rest in GENERIC or rest in prefixes() or not rest:
        return n == d or len(m.group(2)) > 1 or rest in NOTHING
    return len(d) > 1 and n == d and '_' + m.group(2) in name


def rows(path):
    with open(path, encoding='utf-8', newline='') as f:
        return [{k: (v or '').strip() for k, v in r.items() if k} for r in csv.DictReader(f)]


def group(token):
    """tokens whose names share one space: a record's fields, or all the rest"""
    m = sym.TOKEN.match(token)
    return '' if m else re.match(r'[a-z_]+', token).group(0)


def records(texts):
    """the words of each struct and union, those of a macro it is built with included"""
    whole = '\n'.join(texts)
    macro = {n: set(WORD.findall(b)) for n, b in re.findall(r'^\s*#\s*define\s+(\w+)((?:[^\n]*\\\n)+[^\n]*)', whole, re.M)}
    out = list(macro.values())
    for b in re.findall(r'\b(?:struct|union)\b[^;{}()]*\{((?:[^{}]|\{[^{}]*\})*)\}', whole):
        w = set(WORD.findall(b))
        for n in w & set(macro):
            w = w | macro[n]
        out.append(w)
    return out


def merge():
    have = rows(NAMES) if os.path.exists(NAMES) else []
    named = {r['token']: r['name'] for r in have}
    library = {r['name'] for r in rows(os.path.join(rom.CONFIG, 'library.csv'))}
    libtok = {'func_' + r['address'].upper() for r in rows(os.path.join(rom.CONFIG, 'library.csv'))}
    said, own, refused = collections.defaultdict(list), collections.defaultdict(set), []
    for p in glob.glob(os.path.join(rom.BUILD, 'lots', '*.txt')):
        for t in re.findall(r'^======== (func_[0-9A-F]{8})\b', read(p), re.M):
            own[t].add('lot' + os.path.splitext(os.path.basename(p))[0])
    rx = token_rx()
    for p in sorted(glob.glob(os.path.join(PROPOSED, '*.csv'))):
        lot = os.path.splitext(os.path.basename(p))[0]
        for r in rows(p):
            t, n = r.get('token', ''), r.get('name', '')
            if not t or not n or t == n:
                continue
            if r.get('lot'):
                own[t].add(os.path.splitext(r['lot'])[0])
            why = None
            if not rx.fullmatch(t):
                why = 'no token'
            elif t in libtok:
                why = 'Nintendo\'s library has a name for it'
            elif not re.fullmatch(r'[A-Za-z_]\w*', n):
                why = 'no identifier'
            elif n in KEYWORDS:
                why = 'a word of C'
            elif restates(t, n):
                why = 'only says where it lies'
            if why:
                refused.append('%s: %s for %s: %s' % (lot, n, t, why))
            else:
                said[t].append((lot, n, r.get('meaning', '')))

    pick = {}
    for t, ps in sorted(said.items()):
        kinds = {n for _, n, _ in ps}
        if t in named:
            if kinds != {named[t]}:
                refused.append('%s is %s already; also proposed: %s' % (t, named[t], ', '.join(sorted(kinds - {named[t]}))))
            continue
        home = [x for x in ps if x[0] in own[t]] if t.startswith('func_') else []
        votes = collections.Counter(n for n in (dict((l, n) for l, n, _ in (home or ps))).values())
        top = votes.most_common()
        if len(top) > 1 and top[0][1] == top[1][1]:
            refused.append('%s: no majority: %s' % (t, ', '.join('%s (%s)' % (n, ' '.join(sorted({l for l, m, _ in ps if m == n})))
                                                                 for n in sorted(kinds))))
            continue
        n = top[0][0]
        if len(kinds) > 1:
            print('chosen: %s for %s; also proposed: %s' % (n, t, ', '.join(sorted(kinds - {n}))))
        pick[t] = (n, next(m for _, x, m in sorted(ps, key=lambda x: (x[0] not in own[t], not x[2])) if x == n))

    # one name, one thing: among functions and data, and inside one record
    taken = collections.defaultdict(set)
    for t, n in named.items():
        taken[n].add(t)
    for t, (n, _) in pick.items():
        taken[n].add(t)
    texts = {p: code(read(p)) for p in sources()}
    words = {p: set(WORD.findall(s)) for p, s in texts.items()}
    macros = {m for s in texts.values() for m in re.findall(r'^\s*#\s*define\s+(\w+)', s, re.M)}
    types = {n for s in texts.values() for two in re.findall(r'\}\s*(\w+)\s*;|\btypedef\b[^;{}]*?(\w+)\s*;', s) for n in two if n}
    recs = records(texts.values())
    out = []
    for t, (n, why) in sorted(pick.items()):
        g = group(t)
        rivals = [x for x in taken[n] if x != t and (group(x) == g or not g or not group(x))]
        clash = None
        if rivals:
            clash = 'also the name of ' + ', '.join(sorted(rivals))
        elif n in library and not g:
            clash = 'a name of Nintendo\'s library'
        elif n in macros or n in types:
            clash = 'a macro or type has the name'
        elif not g and any(t in w and n in w for w in words.values()):
            clash = 'used for something else in ' + ', '.join(os.path.relpath(p, rom.ROOT) for p, w in words.items() if t in w and n in w)
        elif g and any(t in b and n in b for b in recs):
            clash = 'its record has a field of that name'
        if clash:
            refused.append('%s for %s: %s' % (n, t, clash))
        else:
            out.append(dict(token=t, name=n, meaning=why))
    order = lambda r: (group(r['token']), r['token'])
    allrows = sorted([dict(token=r['token'], name=r['name'], meaning=r.get('meaning', '')) for r in have] + out, key=order)
    if out:
        with open(NAMES + '.new', 'w', encoding='utf-8', newline='') as f:
            w = csv.DictWriter(f, ['token', 'name', 'meaning'], lineterminator='\n')
            w.writeheader()
            w.writerows(allrows)
        os.replace(NAMES + '.new', NAMES)
    for x in refused:
        print('left out:', x)
    print('%d names added, %d in all, %d proposals left out' % (len(out), len(allrows), len(refused)))
    return bool(refused)


def hidden(text, to):
    """(token, name) of globals whose name a local or a parameter in the file already has:
    in place of the token it would name that instead"""
    s = code(text)
    while True:                                    # a record's fields hide nothing
        new = re.sub(r'\b(struct|union|enum)\b([^;{}()]*)\{[^{}]*\}', r'\1\2', s)
        if new == s:
            break
        s = new
    free = set(re.findall(r'(?<![\w.])(?<!->)[A-Za-z_]\w*', s))
    return sorted((t, to[t]) for t in free & set(to) if not group(t) and to[t] in free)


def apply():
    to = {t: n for t, n in ((r['token'], r['name']) for r in (rows(NAMES) if os.path.exists(NAMES) else []))}
    for r in rows(os.path.join(rom.CONFIG, 'library.csv')):
        to.setdefault('func_' + r['address'].upper(), r['name'])
    rx = token_rx()
    bad = [(p, t, n) for p in sources() for t, n in hidden(read(p), to)]
    for p, t, n in bad:
        print('nothing done: %s has its own %s, which would hide %s' % (os.path.relpath(p, rom.ROOT), n, t))
    if bad:
        return 1
    files = n = 0
    for p in sources():
        s = read(p)
        hits = 0

        def swap(m):
            nonlocal hits
            hits += m.group(0) in to
            return to.get(m.group(0), m.group(0))
        new = rx.sub(swap, s)
        if new != s:
            open(p + '.new', 'w', encoding='utf-8').write(new)
            os.replace(p + '.new', p)
            files += 1
            n += hits
    print('%d tokens named in %d files' % (n, files))
    return 0


def left():
    c, where = collections.Counter(), collections.defaultdict(set)
    rx = token_rx()
    for p in sources():
        for t in rx.findall(read(p)):
            c[t] += 1
            where[t].add(p)
    for t, n in sorted(c.items(), key=lambda x: (-x[1], x[0])):
        print('%6d  %-16s in %d files' % (n, t, len(where[t])))
    kinds = collections.Counter({'func_': 'functions', 'D_': 'data'}.get(t[:t.find('_') + 1], 'fields') for t in c)
    print('%d tokens left: %s' % (len(c), ', '.join('%d %s' % (kinds[k], k) for k in ('functions', 'data', 'fields'))))
    return 0


if __name__ == '__main__':
    todo = {'merge': merge, 'apply': apply, 'left': left}
    if len(sys.argv) != 2 or sys.argv[1] not in todo:
        raise SystemExit(__doc__)
    sys.exit(todo[sys.argv[1]]())
