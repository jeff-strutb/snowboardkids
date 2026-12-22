#!/usr/bin/env python3
"""The README's progress blocks and pictures, from what the tools measured.

    python3 tools/sbk/progress.py            rewrite the two blocks between README.md's markers,
                                             docs/sbk/progress.svg and docs/sbk/progress-map.svg,
                                             and print the summary
    python3 tools/sbk/progress.py --check    change nothing; exit 1 if any of them is stale
    python3 tools/sbk/progress.py --print    print the blocks only

Progress is code bytes over all the code bytes of the game (class game in
config/sbk/functions.csv), code nothing reaches included, Nintendo's library
left out. A routine's bytes count

  written     when its C is there but neither proof holds yet;
  M1          when its C is certified: byte exact or behaviour exact;
  byte exact  when grade.py found every word the original's;
  M2          when it is byte exact, no placeholder is left in its name or its
              body, and its assembly is in a build with no differing byte.

What is written counts in neither M1 nor M2. The inputs are under build/sbk:
grade.csv (grade.py), equiv.csv (equiv.py) and image.json (build.py). One that
is not there counts as nothing, and the block says so.
"""
import csv
import html
import json
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import grade  # noqa: E402
import names  # noqa: E402
import rom  # noqa: E402

README = os.path.join(rom.ROOT, 'README.md')
PICTURES = 'docs/sbk/progress.svg', 'docs/sbk/progress-map.svg'
UNFILED = 'Not filed yet'
BAR_W, CELL_W = 40, 12

M2, EXACT, SAME, WRITTEN, TODO = 'M2', 'byte exact', 'behaviour exact', 'written', 'to do'
ORDER = (M2, EXACT, SAME, WRITTEN, TODO)
CERTIFIED = (M2, EXACT, SAME)
COLOUR = {M2: '#1f6feb', EXACT: '#8cb4f5', SAME: '#6fc3a5', WRITTEN: '#e3b341', TODO: '#d0d7de'}
LEGEND = {M2: 'M2: byte exact and fully named', EXACT: 'byte exact, names missing', SAME: 'behaviour exact',
          WRITTEN: 'C written, not certified', TODO: 'to do'}
INK, SUB, TRACK = '#24292f', '#57606a', '#e6e9ed'


# ---------------------------------------------------------------- what is measured

def table(name):
    p = os.path.join(rom.BUILD, name)
    return list(csv.DictReader(open(p, encoding='utf-8'))) if os.path.exists(p) else None


def definition(code, name):
    """the text of a function's definition, from its return type to its last brace"""
    for m in re.finditer(r'\b%s\s*\(' % re.escape(name), code):
        k, depth = m.end(), 1
        while k < len(code) and depth:
            depth += {'(': 1, ')': -1}.get(code[k], 0)
            k += 1
        r = re.match(r'\s*(?:[\w\s*,\[\]]+;\s*)*\{', code[k:])      # parameters declared the old way included
        if not r:
            continue
        a = max(code.rfind(c, 0, m.start()) for c in ';}\n') + 1
        k, depth = k + r.end(), 1
        while k < len(code) and depth:
            depth += {'{': 1, '}': -1}.get(code[k], 0)
            k += 1
        return code[a:k]
    return None


class Routine:
    def __init__(self, va, size):
        self.va, self.size, self.name, self.file, self.area, self.status = va, size, 'func_%08X' % va, None, UNFILED, TODO
        self.tokens, self.exact = [], False


def current(rows):
    """The verdicts made on the C as it is now, and how many were made on older C."""
    if not rows:
        return [], 0
    import equiv
    now = {}
    for f in sorted({r['file'] for r in rows}):
        p = os.path.join(rom.ROOT, f)
        if os.path.exists(p):
            now[f] = {(a if isinstance(a, int) else int(a, 16), n): h for (a, n), h in equiv.source_hashes(p).items()}
    good = [r for r in rows if r['hash'] and now.get(r['file'], {}).get((int(r['address'], 16), r['name'])) == r['hash']]
    return good, len(rows) - len(good)


class Measured:
    def __init__(self):
        self.all = {}
        for r in csv.DictReader(open(os.path.join(rom.CONFIG, 'functions.csv'))):
            if r['class'] == 'game':
                self.all[int(r['address'], 16)] = Routine(int(r['address'], 16), int(r['bytes']))
        self.grades, self.equiv = table('grade.csv'), table('equiv.csv')
        p = os.path.join(rom.BUILD, 'image.json')
        self.image = json.load(open(p)) if os.path.exists(p) else None
        at = lambda r: (int(r['address'], 16), r['file'])
        exact = {at(r) for r in self.grades or () if r['status'] == 'EXACT'}
        self.same, self.stale = current([r for r in self.equiv or () if r['verdict'] == 'SAME'])
        same = {at(r) for r in self.same}
        built = {int(a, 16) for a in self.image['filed']} if self.image and not self.image['diff'] and not self.image['missing'] else set()
        newest = 0
        for path in grade.sources():
            s = open(path, encoding='utf-8').read()
            code, rel = names.code(s), os.path.relpath(path, rom.ROOT)
            newest = max(newest, os.path.getmtime(path))
            area = os.path.relpath(path, rom.SRC).split(os.sep)
            for va, name in grade.tags(path):
                r = self.all.get(va)
                if r is None or r.file:
                    continue
                body = definition(code, name)
                r.name, r.file = name, rel
                r.area = area[0].replace('_', ' ').capitalize() if len(area) > 1 else 'Whole game'
                if body is None:
                    continue
                r.tokens, r.exact = names.placeholders(body), (va, rel) in exact
                r.status = (M2 if not r.tokens and va in built else EXACT) if r.exact else SAME if (va, rel) in same else WRITTEN
        p = os.path.join(rom.BUILD, 'grade.csv')
        self.old = os.path.exists(p) and os.path.getmtime(p) < newest
        self.code = sum(r.size for r in self.all.values())

    def of(self, *status, area=None):
        """(bytes, routines) with one of these statuses"""
        rs = [r for r in self.all.values() if r.status in status and area in (None, r.area)]
        return sum(r.size for r in rs), len(rs)

    def areas(self):
        """the areas, largest first, what is not filed last"""
        size = {}
        for r in self.all.values():
            size[r.area] = size.get(r.area, 0) + r.size
        return sorted(size.items(), key=lambda x: (x[0] == UNFILED, -x[1], x[0]))


# ---------------------------------------------------------------- the blocks

def pct(a, b):
    """One decimal, rounded down: 100.0% is said of nothing unfinished."""
    return '%.1f%%' % (1000 * a // b / 10) if b else '0.0%'


def num(n):
    return format(n, ',')


def bar(a, b, width):
    n = width * a // b if b else 0
    return '█' * n + '░' * (width - n)


def headline(m):
    return 'M1 %s, M2 %s' % (pct(m.of(*CERTIFIED)[0], m.code), pct(m.of(M2)[0], m.code))


def status_block(m):
    m1, ex, m2, wr = m.of(*CERTIFIED), m.of(M2, EXACT), m.of(M2), m.of(WRITTEN)
    out = ['**%s** of %s B of the game\'s code, code nothing reaches included; byte exact alone, named or not: %s.' % (
        headline(m), num(m.code), pct(ex[0], m.code)), '', '```']
    for what, (b, n) in (('M1          C certified, byte exact or behaviour exact', m1),
                         ('Byte exact  the compiler gives back the original\'s words', ex),
                         ('M2          byte exact, every name in place, assembly in the build', m2)):
        out += [what, '    %s  %6s   %s / %s B, %s of %s routines' % (
            bar(b, m.code, BAR_W), pct(b, m.code), num(b), num(m.code), num(n), num(len(m.all)))]
    out += ['```']
    lack = [what for what, x in (('the C against the original\'s words (`grade.py`)', m.grades), ('the C by running it (`equiv.py`)', m.equiv),
                                 ('the assembly against the ROM (`build.py`)', m.image)) if x is None]
    if lack:
        out += ['', 'Not measured yet, so counted as 0 above: %s.' % '; '.join(lack)]
    out += ['', '![Progress of the whole game and by area](%s)' % PICTURES[0], '',
            '![Every routine by area, coloured by status](%s)' % PICTURES[1], '',
            'Every box is one routine, sized by its code bytes and grouped by area: blue M2, light blue byte exact '
            'with names missing, green behaviour exact, amber C written but not certified, grey to do. Hover a box '
            'for its name and place.', '', '| | |', '|---|---|']
    if m.image:
        i = m.image
        out += ['| ROM image rebuilt from the assembly | %s differing byte%s |' % (num(i['diff']), '' if i['diff'] == 1 else 's'),
                '| Bytes of it that came from assembled code | %s; the other %s are data, from your ROM |' % (
                    num(i['assembled']), num(i['from_rom'])),
                '| Instructions the assembler could not spell, kept as `.word` | %s |' % num(i['kept_words'])]
    same = num(m.of(SAME)[1])
    if 0 < m.of(SAME)[1] <= 3:
        same += ': ' + ', '.join('`%s`' % x.name for x in m.all.values() if x.status == SAME)
    out += ['| Routines byte exact | %s of %s |' % (num(ex[1]), num(len(m.all))),
            '| Routines behaviour exact, not byte exact | %s |' % same,
            '| C written, neither proof yet | %s routines, %s B |' % (num(wr[1]), num(wr[0]))]
    if m.same:
        ran, of = (sum(int(r[k] or 0) for r in m.same) for k in ('covered', 'instructions'))
        out += ['| Instructions the behaviour check ran, of those it certified | %s of %s |' % (num(ran), num(of))]
    out += ['', 'Percentages are rounded down. Written C counts in neither M1 nor M2 until it is certified. '
            'Nintendo\'s library is assembled but not counted. Generated by `tools/sbk/progress.py`.']
    return '\n'.join(out)


def cell(a, b, bars=True):
    return '%s%s: %s B' % ('`%s` ' % bar(a, b, CELL_W) if bars else '', pct(a, b), num(a))


def detail_block(m):
    out = ['| Area | Routines | Code | Written, not certified | Behaviour exact | Byte exact | M1 | M2 |',
           '|---|--:|--:|--:|--:|--:|---|---|']
    for name, size in m.areas() + [(None, m.code)]:
        of = lambda *s: m.of(*s, area=name)[0]
        n = sum(1 for r in m.all.values() if name in (None, r.area))
        out.append('| %s | %s | %s B | %s | %s | %s | %s | %s |' % (
            name or '**All**', num(n), num(size), cell(of(WRITTEN), size, False), cell(of(SAME), size, False),
            cell(of(M2, EXACT), size, False), cell(of(*CERTIFIED), size), cell(of(M2), size)))
    return '\n'.join(out)


# ---------------------------------------------------------------- the pictures

def head(w, h):
    return ['<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d" '
            'font-family="-apple-system,Segoe UI,Helvetica,Arial,sans-serif">' % (w, h, w, h),
            '<rect width="%d" height="%d" fill="#ffffff"/>' % (w, h)]


def text(x, y, size, s, fill=INK, more=''):
    return '<text x="%g" y="%g" font-size="%d" fill="%s"%s>%s</text>' % (x, y, size, fill, more, html.escape(s))


def legend(y):
    out, x = [], 16
    for k in ORDER:
        out.append('<rect x="%d" y="%d" width="12" height="12" fill="%s"/>' % (x, y, COLOUR[k]))
        out.append(text(x + 16, y + 10, 11, LEGEND[k], SUB))
        x += 28 + 6 * len(LEGEND[k])
    return out


def bars(m):
    """one bar for each measure of the whole game, one for each area"""
    W, L, H, STEP, BOLD = 930, 170, 16, 22, ' font-weight="600"'
    w, y, body = W - L - 220, 84, []

    def row(name, parts, note):
        nonlocal y
        body.append(text(L - 8, y + 12, 12, name, INK, ' text-anchor="end"'))
        body.append('<rect x="%d" y="%d" width="%d" height="%d" rx="3" fill="%s"/>' % (L, y, w, H, TRACK))
        x = L
        for share, colour in parts:
            if share > 0:
                body.append('<rect x="%.1f" y="%d" width="%.1f" height="%d" fill="%s"/>' % (x, y, w * share, H, colour))
                x += w * share
        body.append(text(L + w + 8, y + 12, 11, note, SUB))
        y += STEP
    body.append(text(16, y, 14, 'Whole game', INK, BOLD))
    y += 10
    for name, status in (('M1', CERTIFIED), ('Byte exact', (M2, EXACT)), ('M2', (M2,))):
        row(name, [(m.of(s)[0] / m.code, COLOUR[s]) for s in status],
            '%s of %.1f KB' % (pct(m.of(*status)[0], m.code), m.code / 1024))
    y += 24
    body.append(text(16, y, 14, 'By area', INK, BOLD))
    y += 10
    for name, size in m.areas():
        b = m.of(*CERTIFIED, area=name)[0]
        row(name, [(m.of(s, area=name)[0] / size, COLOUR[s]) for s in ORDER[:-1]],
            'M1 %s, M2 %s of %.1f KB' % (pct(b, size), pct(m.of(M2, area=name)[0], size), size / 1024))
    out = head(W, y + 14)
    out += [text(16, 28, 17, 'Snowboard Kids: ' + headline(m), INK, BOLD)] + legend(42)
    return '\n'.join(out + body + ['</svg>']) + '\n'


def squarify(items, x, y, w, h):
    """[(weight, thing)], largest first -> (x, y, w, h, thing), filling the rectangle with near squares."""
    items = [i for i in items if i[0] > 0]
    if not items or w <= 0 or h <= 0:
        return
    scale = w * h / sum(i[0] for i in items)
    i = 0
    while i < len(items):
        side = min(w, h)
        row, area, worst = [], 0.0, None
        for weight, thing in items[i:]:
            a = weight * scale
            thick = (area + a) / side
            now = max(max(b * scale / thick ** 2, thick ** 2 / (b * scale)) for b, _ in row + [(weight, thing)])
            if worst is not None and now > worst:
                break
            row.append((weight, thing))
            area, worst = area + a, now
        i += len(row)
        thick, off = area / side, 0.0
        for weight, thing in row:
            length = weight * scale / thick
            yield (x + off, y, length, thick, thing) if w < h else (x, y + off, thick, length, thing)
            off += length
        if w < h:
            y, h = y + thick, h - thick
        else:
            x, w = x + thick, w - thick


def treemap(m):
    W, H, T, PAD = 1200, 760, 52, 1.5
    out = head(W, H + T) + [text(16, 22, 16, 'Snowboard Kids: %s. Every routine, sized by its code bytes' % headline(m),
                                 INK, ' font-weight="600"')] + legend(32)
    parts = {}
    for r in m.all.values():
        parts.setdefault(r.area, []).append(r)
    big_first = sorted(((sum(r.size for r in rs), (part, rs)) for part, rs in parts.items()), key=lambda i: (-i[0], i[1][0]))
    for gx, gy, gw, gh, (part, rs) in squarify(big_first, 0, T, W, H):
        label = 14 if gw > 60 and gh > 24 else 0
        out.append('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="#f6f8fa" stroke="#ffffff"/>' % (gx, gy, gw, gh))
        if label:
            out.append(text(round(gx + 3, 1), round(gy + 11, 1), 10, part))
        items = sorted(((r.size, r) for r in rs), key=lambda i: (-i[0], i[1].va))
        for bx, by, bw, bh, r in squarify(items, gx + PAD, gy + PAD + label, gw - 2 * PAD, gh - 2 * PAD - label):
            out.append('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="%s"><title>%s</title></rect>' % (
                bx, by, max(bw - .5, .3), max(bh - .5, .3), COLOUR[r.status],
                html.escape('%s  %08X  %s B  %s  [%s]' % (r.name, r.va, num(r.size), r.status, r.file or part))))
    return '\n'.join(out + ['</svg>']) + '\n'


# ---------------------------------------------------------------- writing them

def put_block(s, name, body):
    start, end = '<!-- %s:start -->' % name, '<!-- %s:end -->' % name
    i, j = s.find(start), s.find(end)
    if i < 0 or j < i:
        raise SystemExit('progress: README.md has no %s markers' % name)
    return s[:i] + start + '\n' + body + '\n' + s[j:]


def main(argv):
    m = Measured()
    status, detail = status_block(m), detail_block(m)
    if m.stale:
        print('%d behaviour verdicts are for older C and were not counted: run equiv.py again' % m.stale)
    if m.old:
        print('progress: a source is newer than build/sbk/grade.csv; run tools/sbk/grade.py first', file=sys.stderr)
    if '--print' in argv:
        print(status + '\n\n' + detail)
        return 0
    want = {README: put_block(put_block(open(README, encoding='utf-8').read(), 'progress', status), 'progress-detail', detail),
            os.path.join(rom.ROOT, PICTURES[0]): bars(m), os.path.join(rom.ROOT, PICTURES[1]): treemap(m)}
    stale = [p for p, s in want.items() if not os.path.exists(p) or open(p, encoding='utf-8').read() != s]
    if '--check' in argv:
        if stale:
            print('progress: stale: ' + ', '.join(os.path.relpath(p, rom.ROOT) for p in stale), file=sys.stderr)
        return int(bool(stale))
    for p in stale:
        os.makedirs(os.path.dirname(p), exist_ok=True)
        open(p, 'w', encoding='utf-8', newline='\n').write(want[p])
    for name, status in (('M1', CERTIFIED), ('byte exact', (M2, EXACT)), ('M2', (M2,)), ('behaviour exact', (SAME,)),
                         ('written, not certified', (WRITTEN,)), ('to do', (TODO,))):
        b, n = m.of(*status)
        print('%-24s %6s %9s of %s bytes %6s routines' % (name, pct(b, m.code), num(b), num(m.code), num(n)))
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
