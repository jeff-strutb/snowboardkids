#!/usr/bin/env python3
"""globals.py: the game's data as native objects.

The game only declares its data (extern T name;). On the console the linker gave
every name its address; here each variable that no C file defines gets a native
object of the size its declared type has on the host, and the tables the converter
fills those the cartridge has values for by (platform/os/lift.c).

    python3 native/sbk2/tools/globals.py [--strict] [OUT]

OUT is the build's folder (default $OUT, else build/native/sbk2/null-null).
--strict (the build) fails when there is an error to report or a file does not
parse; without it the errors are listed and what can be made is made.
  SBK_TARGET  the machine it is for (default: this one's)
  SBK_ROM     the cartridge's ROM (tools/assets.py)

It writes, in OUT/gen:
  sbk_syms.c   the objects, and the tables of platform/include/sbk_syms.h: for each
               object where the cartridge has it, and its runs: each unit of an
               element, where it lies on the cartridge and where on the host
  objects.S    the names that lie inside another object
  layout.txt   everything the pack's bytes depend on: the objects, the functions the
               data points at, and every record of the port, field by field. Its hash
               is in the program and in the pack. Two targets with the same layout.txt
               can use the same pack.
and OUT/globals.txt, what the source must put right (errors, then notes).

Every file is read twice with libclang, as the console laid its records out (32-bit
addresses) and as the host does, and src/sbk2 once, for the sizes the variables had.
Names and addresses are those the fork was made with (fork.py: config/sbk2/names.csv,
names.d, library.csv).

The program is a main part and 21 overlays, several of which ran at the same addresses.
An address here carries its overlay's number (tools/sbk2/rom.py: 820B00C0 is 800B00C0 in
overlay 2). A pointer in an overlay's data, or in the main part's, is looked up among the
parts that one can see; the converter does the same (os/lift.c), by the table of the
parts that is written here too. An array never runs from one part into the next.

A FileRef in the data is a place on the cartridge there and a file's number here.

An array without a bound runs to the next thing: the next name, or the next thing of
another kind that a pointer of the cartridge's data points at. The things pointed at
that have no name become objects too, of the type the pointer is declared to point at
(sbk_at_800D5678). For this the pointers in the initialised data are followed here, in
the ROM, and each is checked to lead somewhere; nothing of the ROM but the places and
lengths of such things is written, and only under build/.
"""
import bisect
import hashlib
import os
import re
import struct
import subprocess
import sys
from concurrent.futures import ProcessPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
PORT = os.path.dirname(HERE)
ROOT = os.path.dirname(os.path.dirname(PORT))
sys.path[:0] = [HERE, os.path.join(ROOT, 'tools', 'sbk2')]
try:
    import clang.cindex as ci
except ImportError:
    sys.exit('globals: %s has no libclang: run this with a Python that has the libclang package (PYTHON=...)'
             % sys.executable)
import assets  # noqa: E402
import files as filelist  # noqa: E402
import fork  # noqa: E402
import rom as R  # noqa: E402

K, C = ci.TypeKind, ci.CursorKind
TOKEN = re.compile(r'^(?:func|D)_([0-9A-F]{8})(?:_end)?$')
N64 = 'mips-linux-gnu'
PAD = re.compile(r'^_*(pad|unused|unread|spare)', re.I)      # a field that stands for bytes nothing reads
WANTS = {'Gfx': 'CONV_GFX', 'Vtx': 'CONV_VTX', 'SbkImage': 'CONV_IMAGE', 'SbkPalette': 'CONV_PALETTE'}
GX_CONSOLE = 'typedef struct Gfx { uint32_t w0, w1; } Gfx;'
G_VTX, G_MTX, G_DL, G_ENDDL = 0x01, 0xDA, 0xDE, 0xDF        # commands of the console's lists
MODEL_SEGMENTS = (1, 2, 3)                      # an address there is in a model's files, or named by who draws
HEAP_HI = 0x80400000


# ------------------------------------------------------------ the parts of the program
def in_code(a):
    return R.in_text(a)


def in_data(a):
    """the cartridge has its value"""
    s = R.seg(a)
    return bool(s) and s.text <= R.real(a) < s.end


def in_zero(a):
    """it starts out zero"""
    s = R.seg(a)
    return bool(s) and s.end <= R.real(a) < s.bss


def data_end(a):
    s = R.seg(a)
    return R.key(s.n, s.end)


def zero_end(a):
    s = R.seg(a)
    return R.key(s.n, s.bss)


DATA_ENDS = [R.key(s.n, s.end) for s in R.SEGS]
ZERO_ENDS = [R.key(s.n, s.bss) for s in R.SEGS]


def lead(v, a):
    """the tool address of what a pointer v in the data at a leads to; None when nothing that a's
    part can see is there, or several overlays have something there"""
    if not 0x80000000 <= v < 0x80800000:
        return None
    c = R.choices(v, R.seg(a).n)
    return R.key(c[0], v) if len(c) == 1 else None


def target():
    return os.environ.get('SBK_TARGET') or subprocess.run(
        ['clang', '-dumpmachine'], capture_output=True, text=True).stdout.strip()


def rel(p):
    return os.path.relpath(p, PORT)


# ------------------------------------------------------------ reading the source
def sources():
    out = []
    for top in ('src', 'convert'):
        for dp, _, fn in os.walk(os.path.join(PORT, top)):
            out += [os.path.join(dp, f) for f in fn if f.endswith('.c')]
    return sorted(out)


def parse(path, tgt):
    """a file as the target tgt sees it; the console's Gfx is two words"""
    args = ['-target', tgt, '-std=gnu17', '-w', '-ferror-limit=0', '-funsigned-char', '-nostdinc', '-DSBK_TOOLS',
            '-I' + os.path.join(HERE, 'include')]
    args += ['-I' + os.path.join(PORT, d) for d in ('include', 'convert', 'platform/include', 'platform/os', 'platform/net')]
    unsaved = []
    if tgt == N64:
        gbi = os.path.join(PORT, 'include', 'gbi.h')
        text, n = re.subn(r'typedef struct Gfx \{.*?\} Gfx;', GX_CONSOLE, open(gbi, encoding='utf-8').read(), flags=re.S)
        if n != 1:
            raise SystemExit('globals: include/gbi.h: no "typedef struct Gfx {...} Gfx;"')
        unsaved = [(gbi, text)]
    return ci.Index.create().parse(path, args=args, unsaved_files=unsaved)


def cls(t):
    """how the host passes a value of this type: its kind of register and its size"""
    t = t.get_canonical()
    k = t.kind
    if k == K.VOID:
        return 'void'
    if k in (K.POINTER, K.INCOMPLETEARRAY, K.CONSTANTARRAY, K.FUNCTIONPROTO, K.FUNCTIONNOPROTO):
        return 'ptr'
    if k in (K.FLOAT, K.DOUBLE, K.LONGDOUBLE):
        return 'f%d' % (8 * t.get_size())
    if k == K.RECORD:
        return 'record %s' % t.get_declaration().spelling
    return 'i%d' % (8 * t.get_size())


def signature(t):
    """a function type as the host's calls see it; None when it has no prototype"""
    t = t.get_canonical()
    if t.kind != K.FUNCTIONPROTO:
        return None
    return '%s(%s%s)' % (cls(t.get_result()), ', '.join(cls(a) for a in t.argument_types()) or 'void',
                         ', ...' if t.is_function_variadic() else '')


class NoLayout(Exception):
    pass


# A layout is a tuple, seen from both sides (c the console's, n the host's):
#   ('n', size)                           a number
#   ('p', want, pointee, signature)       a pointer: 4 bytes there, 8 here
#   ('M',) ('G',)                         a Mtx, a Gfx
#   ('F',)                                a file: where it starts there, its number here
#   ('a', count, cstride, nstride, layout)
#   ('r', csize, nsize, ((coffset, noffset, name, layout), ...))
def build(t0, t1, reg):
    t0, t1 = t0.get_canonical(), t1.get_canonical()
    k = t0.kind
    if k == K.ENUM and t0.get_declaration().spelling == 'FileId':
        return ('F',)
    if k == K.POINTER:
        return pointer(t0, t1, reg)
    if k == K.CONSTANTARRAY:
        e0, e1 = t0.element_type, t1.element_type
        if t0.element_count != t1.element_count:
            raise NoLayout('%s has %d elements on the console and %d here' % (
                t1.spelling, t0.element_count, t1.element_count))
        return ('a', t1.element_count, e0.get_canonical().get_size(), e1.get_canonical().get_size(), build(e0, e1, reg))
    if k == K.RECORD:
        d0 = t0.get_declaration()
        if d0.spelling == 'Mtx':
            return ('M',)
        if d0.spelling == 'Gfx':
            return ('G',)
        if t0.get_size() < 0 or t1.get_size() < 0:
            raise NoLayout('%s is not defined' % t0.spelling)
        f0, f1 = list(t0.get_fields()), list(t1.get_fields())
        if len(f0) != len(f1):
            raise NoLayout('%s has other fields on the console' % t0.spelling)
        if d0.kind == C.UNION_DECL:             # as its first member has it: the whole of a union is that
            if any(f.type.get_size() > f0[0].type.get_size() for f in f0):
                raise NoLayout('union %s: its first member is not the largest' % t0.spelling)
            f0, f1 = f0[:1], f1[:1]
        out = []
        for a, b in zip(f0, f1):
            if a.is_bitfield():
                raise NoLayout('%s.%s is a bit-field' % (t0.spelling, a.spelling))
            if a.type.get_canonical().kind == K.INCOMPLETEARRAY:
                raise NoLayout('%s.%s has no length' % (t0.spelling, a.spelling))
            out.append((a.get_field_offsetof() // 8, b.get_field_offsetof() // 8, a.spelling,
                        build(a.type, b.type, reg)))
        return ('r', t0.get_size(), t1.get_size(), tuple(out))
    if k in (K.VOID, K.FUNCTIONPROTO, K.FUNCTIONNOPROTO, K.INCOMPLETEARRAY):
        raise NoLayout('%s has no layout' % t0.spelling)
    if t0.get_size() <= 0 or t0.get_size() != t1.get_size():
        raise NoLayout('%s is %d bytes on the console and %d here' % (t0.spelling, t0.get_size(), t1.get_size()))
    return ('n', t0.get_size())


def pointer(t0, t1, reg):
    p0, p1 = t0.get_pointee().get_canonical(), t1.get_pointee().get_canonical()
    if p0.kind in (K.FUNCTIONPROTO, K.FUNCTIONNOPROTO):
        return ('p', 'function', None, signature(p1))
    if p0.kind == K.VOID or p0.kind == K.INCOMPLETEARRAY:
        return ('p', None, None, None)
    want = WANTS.get(p0.get_declaration().spelling) if p0.kind == K.RECORD else None
    if want in ('CONV_IMAGE', 'CONV_PALETTE'):
        return ('p', want, None, None)
    d = p0.get_declaration()
    key = p0.spelling.replace('const ', '').replace('volatile ', '')
    if d.location.file:
        key += '@%s:%d' % (rel(d.location.file.name), d.location.line)
    if key not in reg:
        reg[key] = None                         # (a record that points at its own kind)
        try:
            reg[key] = (p0.get_size(), p1.get_size(), p1.get_align(), build(p0, p1, reg))
        except NoLayout:
            pass
    return ('p', want, key, None)


def errors_of(tu):
    """[(file, line, text)] of what stops a file"""
    out = []
    for d in tu.diagnostics:
        if d.severity >= ci.Diagnostic.Error:
            f = d.location.file
            out.append((f.name if f else tu.spelling, d.location.line, d.spelling))
    return out


def scan(job):
    """everything globals.py needs of one file"""
    path, tgt = job
    reg, decls, defs, funcs, records = {}, [], {}, {}, {}
    host, console = parse(path, tgt), parse(path, N64)
    errs = errors_of(host)
    bad = {(f, n) for f, n, _ in errs}
    there = {}
    for c in console.cursor.get_children():
        if c.kind == C.VAR_DECL:
            there.setdefault(c.spelling, []).append(c)
        elif c.kind == C.TYPEDEF_DECL and c.spelling in ('Gfx', 'Mtx', 'Vtx'):
            there[c.spelling] = c
    count = {}

    def record(c):
        d = c.type.get_canonical().get_declaration()
        name, size = d.spelling or c.spelling, c.type.get_size()
        if size > 0:
            records[name, '%s:%d' % (rel(c.location.file.name), c.location.line)] = (
                size, tuple((f.spelling, f.get_field_offsetof(), f.type.get_size()) for f in c.type.get_canonical().get_fields()))

    for c in host.cursor.get_children():
        f = c.location.file.name if c.location.file else ''
        if not f.startswith(PORT) or f.startswith(os.path.join(HERE, 'include')):
            continue
        if c.kind == C.FUNCTION_DECL and c.is_definition() and c.storage_class != ci.StorageClass.STATIC:
            funcs[c.spelling] = (rel(f), signature(c.type))
        elif c.kind in (C.STRUCT_DECL, C.UNION_DECL) and c.is_definition():
            record(c)
        elif c.kind == C.TYPEDEF_DECL and c.spelling in ('Gfx', 'Mtx', 'Vtx') and c.spelling in there:
            t0, t1 = there[c.spelling].type.get_canonical(), c.type.get_canonical()
            reg['=' + c.spelling] = (t0.get_size(), t1.get_size(), t1.get_align(), build(t0, t1, reg))
        if c.kind != C.VAR_DECL:
            continue
        name = c.spelling
        i = count[name] = count.get(name, -1) + 1
        d = dict(name=name, file=rel(f), line=c.location.line, spelling=c.type.spelling)
        if (f, c.location.line) in bad:
            d['err'] = 'its declaration does not compile'
            decls.append(d)
            continue
        # (an extern with a value is a definition too; the names in an array's bounds are no value)
        if c.storage_class != ci.StorageClass.EXTERN or c.is_definition():
            defs[name] = (rel(f), c.storage_class == ci.StorageClass.STATIC)
            continue
        t1 = c.type.get_canonical()
        c0 = there.get(name, [])
        if i >= len(c0):
            d['err'] = 'it is not declared for the console'
            decls.append(d)
            continue
        t0 = c0[i].type.get_canonical()
        d['converted'] = any(x.kind == C.ANNOTATE_ATTR and x.spelling == 'converted' for x in c.get_children())
        d['array'] = t1.kind in (K.CONSTANTARRAY, K.INCOMPLETEARRAY)
        n0 = n1 = 1
        e0, e1 = t0, t1
        if d['array']:
            e0, e1 = t0.element_type.get_canonical(), t1.element_type.get_canonical()
            n0 = n1 = None
            if t1.kind == K.CONSTANTARRAY:
                n0, n1 = t0.element_count, t1.element_count
        d.update(n=n1, n0=n0, cel=e0.get_size(), nel=e1.get_size(), align=e1.get_align(), layout=None)
        if e1.get_size() <= 0 or e0.get_size() <= 0:
            d['err'] = '%s has no size there' % e1.spelling
        else:
            try:
                d['layout'] = build(e0, e1, reg)
            except NoLayout as x:
                d['nolayout'] = str(x)
        decls.append(d)
    return dict(file=rel(path), errs=[(rel(f) if f.startswith('/') else f, n, s) for f, n, s in errs], decls=decls,
                defs=defs, funcs=funcs, records=records, reg=reg)


def scan_original(path):
    """the sizes src/sbk2 declares: {name: (whole size or 0, size of an element)}"""
    out = {}
    tu = ci.Index.create().parse(path, args=['-target', N64, '-std=gnu89', '-w', '-nostdinc', '-ferror-limit=0',
                                             '-I' + os.path.join(R.SRC, 'include')])
    for c in tu.cursor.get_children():
        if c.kind == C.VAR_DECL and c.storage_class != ci.StorageClass.STATIC:
            t = c.type.get_canonical()
            whole = max(t.get_size(), 0)
            el = t.element_type.get_canonical().get_size() if t.kind in (K.CONSTANTARRAY, K.INCOMPLETEARRAY) else whole
            out.setdefault(c.spelling, set()).add((whole, el))
    return out


def platform_defs():
    """what platform/ defines: names at the start of a line, not extern or static; and the
    tables sbk_syms.h declares, which this tool writes (gen/sbk_syms.c)"""
    syms = os.path.join(PORT, 'platform', 'include', 'sbk_syms.h')
    out = {n: 'gen/sbk_syms.c' for n in re.findall(r'^extern\s[^;]*?(\w+)(?:\[\])?;', open(syms, encoding='utf-8').read(), re.M)}
    for dp, _, fn in os.walk(os.path.join(PORT, 'platform')):
        for f in fn:
            if f.endswith(('.c', '.m')):
                for m in re.finditer(r'^(?!extern\b|static\b|typedef\b|return\b|#)[A-Za-z_][^\n;=(){}]*[;=]',
                                     open(os.path.join(dp, f), encoding='utf-8', errors='replace').read(), re.M):
                    for n in re.findall(r'\b(\w+)\s*(?:\[[^\]]*\]\s*)*[,;=]', m.group(0)):
                        out[n] = rel(os.path.join(dp, f))
    return out


# ------------------------------------------------------------ layouts
def csize(l):
    return {'n': lambda: l[1], 'p': lambda: 4, 'F': lambda: 4, 'M': lambda: 64, 'G': lambda: 8, 'a': lambda: l[1] * l[2],
            'r': lambda: l[1]}[l[0]]()


def units(l, c=0, n=0, pad=False):
    """(console offset, host offset, unit, whether it is padding) of every unit in a layout"""
    if l[0] == 'a':
        for i in range(l[1]):
            yield from units(l[4], c + i * l[2], n + i * l[3], pad)
    elif l[0] == 'r':
        for co, no, name, f in l[3]:
            yield from units(f, c + co, n + no, pad or bool(PAD.match(name)))
    else:
        yield c, n, l, pad


def host_place(l, d, path=''):
    """(host offset, the member's name) of byte d of a layout, or None when it is no unit's"""
    if l[0] == 'a':
        i = d // l[2]
        r = host_place(l[4], d - i * l[2], '%s[%d]' % (path, i)) if i < l[1] else None
        return r and (r[0] + i * l[3], r[1])
    if l[0] == 'r':
        for co, no, name, f in l[3]:
            if co <= d < co + csize(f):
                r = host_place(f, d - co, '%s.%s' % (path, name))
                return r and (r[0] + no, r[1])
        return None
    return (0, path) if d == 0 else (d, path) if l[0] == 'n' and d < l[1] else None


def shape(u):
    """what two declarations of a unit must agree in"""
    return u[:1] if u[0] in 'pMGF' else u


def differ(a, na, b, nb, data, limit=1 << 16):
    """where two layouts (na, nb elements of each; None: no bound) lay the same bytes out differently: text, or None"""
    def table(l, n, cel, nel, upto):
        t = {}
        for i in range(n):
            if i * nel >= upto:
                break
            for c, h, u, p in units(l, i * cel, i * nel):
                t[h] = (c, u, p)
        return t
    (la, ca, ha), (lb, cb, hb) = a, b
    upto = min([limit] + [n * h for n, h in ((na, ha), (nb, hb)) if n is not None])
    if na is None and nb is None:
        upto = min(limit, ha * hb)
    ta = table(la, na if na is not None else upto // ha + 1, ca, ha, upto)
    tb = table(lb, nb if nb is not None else upto // hb + 1, cb, hb, upto)

    def covers(t, h, c, size):
        """bytes of padding stand for the unit there"""
        return all(h + i in t and t[h + i][2] and t[h + i][1] == ('n', 1) and (not data or t[h + i][0] == c + i)
                   for i in range(size))
    for x, y in ((ta, tb), (tb, ta)):
        for h, (c, u, p) in x.items():
            if h >= upto or p:
                continue
            o = y.get(h)
            if o and shape(o[1]) == shape(u) and (not data or o[0] == c):
                continue
            if u[0] == 'n' and covers(y, h, c, u[1]):
                continue
            if o and o[2]:
                continue
            if not o and not any(hh in y for hh in range(h - 7, h + 8)):
                continue                        # (a hole the compiler left: nothing is declared there)
            return '+0x%X' % h
    return None


def runs_of(l):
    """a layout's units as runs: [console offset, host offset, kind, size, count, console stride, host stride, want]"""
    if l[0] == 'a':
        inner = runs_of(l[4])
        if all(r[4] == 1 for r in inner):
            return [r[:4] + (l[1], l[2], l[3], r[7]) for r in inner]
        if len(inner) == 1 and inner[0][4] * inner[0][5] == l[2] and inner[0][4] * inner[0][6] == l[3]:
            r = inner[0]
            return [r[:4] + (r[4] * l[1],) + r[5:]]
        return [(r[0] + i * l[2], r[1] + i * l[3]) + r[2:] for i in range(l[1]) for r in inner]
    if l[0] == 'r':
        return [(r[0] + co, r[1] + no) + r[2:] for co, no, _, f in l[3] for r in runs_of(f)]
    if l[0] == 'n':
        return [(0, 0, 'SBK_RUN_NUMBER', l[1], 1, 0, 0, '0')]
    if l[0] == 'F':
        return [(0, 0, 'SBK_RUN_FILE', 4, 1, 0, 0, '0')]
    if l[0] == 'p':
        return [(0, 0, 'SBK_RUN_POINTER', 4, 1, 0, 0, '1 + ' + l[1] if (l[1] or '').startswith('CONV') else '0')]
    return [(0, 0, 'SBK_RUN_MATRIX' if l[0] == 'M' else 'SBK_RUN_LIST', csize(l), 1, 0, 0, '0')]


# ------------------------------------------------------------ the game's objects
class Obj:
    """a stretch of the console's memory of one type: el its element (console size, host size, alignment, layout)"""
    def __init__(self, name, addr, el, n, named=True):
        self.name, self.addr, self.el, self.n, self.named = name, addr, el, n, named
        self.count = n                          # settled later when there is no bound
        self.span = None                        # bytes on the console
        self.nat = None                         # bytes here
        self.aliases = []                       # [(name, host offset)]

    def end(self):
        return self.addr + (self.count or 0) * self.el[0]


class Image:
    """the cartridge's initialised data, by tool addresses"""
    def __init__(self):
        self.b = assets.load()

    def word(self, a):
        return struct.unpack_from('>I', self.b, R.off(a))[0]

    def bytes(self, a, n):
        return self.b[R.off(a):R.off(a) + n]


class Names:
    """what the fork calls things: va {name: address}, name {address: name}"""
    def __init__(self):
        self.token = fork.names()
        self.va, self.name = {}, {}
        for tok, name in self.token.items():
            m = TOKEN.match(tok)
            if m:
                a = int(m.group(1), 16)
                self.va.setdefault(name, a)
                if not tok.endswith('_end'):    # what starts at an address names it, not what ends there
                    self.name.setdefault(a, name)

    def of(self, a, code=False):
        return self.name.get(a) or ('func_%08X' if code else 'D_%08X') % a


class Tool:
    def __init__(self, out, strict):
        self.out, self.gen, self.strict = out, os.path.join(out, 'gen'), strict
        self.errors, self.notes = [], []
        self.target = target()
        self.names = Names()
        ids = [f for k, _, _ in filelist.KINDS for f in filelist.files() if f.kind == k]
        self.starts = {f.start: (i, f.name) for i, f in enumerate(ids, 1)}     # {place on the cartridge: FileId, name}
        self.image = Image()

    def error(self, s, *a):
        self.errors.append(s % a if a else s)

    def note(self, s, *a):
        self.notes.append(s % a if a else s)

    def address(self, name):
        if name in self.names.va:
            return self.names.va[name]
        m = TOKEN.match(name)
        return int(m.group(1), 16) if m else None

    # -------------------------------------------------- the source
    def read(self):
        with ProcessPoolExecutor() as ex:
            old = ex.map(scan_original, [os.path.join(dp, f) for dp, _, fn in os.walk(R.SRC) for f in fn if f.endswith('.c')],
                         chunksize=8)
            tus = list(ex.map(scan, [(p, self.target) for p in sources()], chunksize=2))
            self.old = {}
            for t in old:
                for n, s in t.items():
                    self.old.setdefault(self.names.token.get(n, n), set()).update(s)
        self.reg, self.funcs, self.records, self.defs = {}, {}, {}, {}
        decls, seen = {}, set()
        self.unparsed = {}
        for t in tus:
            for f, n, s in t['errs']:
                self.unparsed.setdefault(f, []).append('%s:%s: %s' % (f, n, s))
            for k, v in t['reg'].items():
                if v is not None or k not in self.reg:
                    self.reg[k] = v
            self.funcs.update(t['funcs'])
            self.records.update(t['records'])
            for n, (f, static) in t['defs'].items():
                if not static:
                    self.defs.setdefault(n, set()).add(f)
            for d in t['decls']:
                k = (d['name'], d['file'], d['line'])
                if k not in seen:
                    seen.add(k)
                    decls.setdefault(d['name'], []).append(d)
        self.decls = decls

    def used(self, name):
        if not hasattr(self, 'text'):
            self.text = {p: re.sub(r'/\*.*?\*/|//[^\n]*', '', open(p, encoding='utf-8').read(), flags=re.S) for p in sources()}
        pat = re.compile(r'\b%s\b' % re.escape(name))
        return [rel(p) for p, t in self.text.items()
                if any(not re.match(r'\s*(extern|CONVERTED)\b', line) for line in t.split('\n') if pat.search(line))]

    def blank(self, a, old):
        """a variable of the initialised data that is all zero there: only its size here matters"""
        n = max([w for w, _ in old] + [0])
        return n > 0 and not any(self.image.bytes(a, n))

    def where(self, ds):
        return ', '.join('%s:%d %s' % (d['file'], d['line'], d['spelling']) for d in ds)

    def agree(self, name, ds, data):
        """one declaration to go by, of all there are of a variable"""
        good = []
        for d in ds:
            if d.get('err'):
                self.error('%s: %s:%d: %s', name, d['file'], d['line'], d['err'])
            else:
                good.append(d)
        if not good:
            return None
        if data and not self.blank(self.address(name), self.old.get(name, set())):
            for d in good:
                if d.get('nolayout'):
                    self.error('%s: %s:%d: the cartridge has a value for it, but %s', name, d['file'], d['line'], d['nolayout'])
        conv = {d['converted'] for d in good}
        if len(conv) > 1:
            self.error('%s: CONVERTED in some files and not in others: %s', name, self.where(good))
        # by kind of declaration, the first of each
        kinds = {}
        for d in good:
            kinds.setdefault((d['spelling'], d['cel'], d['nel'], d['layout'] and repr(d['layout'])), []).append(d)
        best = max(good, key=lambda d: (d['n'] is not None, (d['n'] or 0) * d['nel'], d['layout'] is not None,
                                        self.known(d['layout'])))
        whole = {}
        for d in good:
            if d['n'] is not None:
                whole.setdefault((d['n'] * d['nel'], d['n0'] * d['cel'] if data else 0), []).append(d)
        if len(whole) > 1:
            self.error('%s: declared at different sizes: %s', name, '; '.join(
                '%s is %d bytes%s' % (self.where(v), k[0], ' (%d on the console)' % k[1] if data else '')
                for k, v in sorted(whole.items())))
        elif len(kinds) > 1:
            for k, v in kinds.items():
                d = v[0]
                if d is best or not d['layout'] or not best['layout']:
                    continue
                if repr(d['layout']) == repr(best['layout']) and d['cel'] == best['cel']:
                    continue
                at = differ((d['layout'], d['cel'], d['nel']), d['n'], (best['layout'], best['cel'], best['nel']), best['n'], data)
                if at:
                    self.error('%s: declarations lay it out differently at %s: %s; %s', name, at,
                               self.where(v), self.where([best]))
                else:
                    self.note('%s: declared as different types that agree in layout: %s; %s', name, self.where(v),
                              self.where([best]))
        return best

    @staticmethod
    def known(l):
        """how much a declaration says: units that are not padding"""
        if l is None:
            return -1
        n = 0
        for i, (_, _, _, p) in enumerate(units(l)):
            n += not p
            if i > 5000:
                break
        return n

    def settle(self):
        """self.objs: every variable that needs an object; self.converted: those only the converter knows"""
        self.objs, self.converted, plat = {}, [], None
        for name in sorted(self.decls):
            ds = self.decls[name]
            files = sorted({d['file'] for d in ds})
            if name in self.defs:
                if len(self.defs[name]) > 1:
                    self.error('%s: defined in %s', name, ' and in '.join(sorted(self.defs[name])))
                a = self.address(name)
                if a is not None and in_data(a):
                    self.error('%s: defined in %s, but the cartridge has its value (%08X): declare it extern', name,
                               ', '.join(self.defs[name]), a)
                elif a is not None and in_zero(a) and R.seg(a).n:
                    self.error('%s: defined in %s, but it is an overlay\'s (%08X), which OverlayEnter clears: declare it extern',
                               name, ', '.join(self.defs[name]), a)
                self.agree(name, [d for d in ds if not d.get('nolayout')], False)
                continue
            if all(d.get('converted') for d in ds):
                d = self.agree(name, ds, False)
                if d and d['n'] is None:
                    self.error('%s: CONVERTED without a length (%s)', name, self.where(ds))
                elif d:
                    o = Obj(name, 0, (d['cel'], d['nel'], d['align'], d['layout']), d['n'])
                    o.nat = d['n'] * d['nel']
                    self.converted.append(o)
                continue
            a = self.address(name)
            if a is None or not (in_data(a) or in_zero(a)):
                if plat is None:
                    plat = platform_defs()
                if name in plat:
                    continue
                use = self.used(name)
                what = 'no C file defines it and config/sbk2 has no such name' if a is None else \
                    'a place on the cartridge (%X), not in memory' % a if a < 0x80000000 else \
                    '%08X lies in the code' % a if in_code(a) else '%08X is not in the game\'s memory' % a
                (self.error if use else self.note)('%s: %s; declared in %s, %s', name, what, ', '.join(files),
                                                   'used in ' + ', '.join(use) if use else 'not used')
                continue
            data = in_data(a)
            d = self.agree(name, ds, data)
            old = self.old.get(name, set())
            if not d or (data and not d['layout'] and not self.blank(a, old)):
                continue
            if data and old:
                els = {e for _, e in old}
                wholes = {w for w, _ in old if w}
                size = d['n'] and d['n0'] * d['cel']
                # (shorter is right when it ends where the next name begins, longer when the port
                # has put it and what lies behind it in one record)
                if size and wholes and size < max(wholes) and size not in wholes and a + size not in self.names.name:
                    self.error('%s: %d bytes on the console as declared in %s, %s in src/sbk2', name, size,
                               self.where([d]), ' or '.join(map(str, sorted(wholes))))
                elif size and wholes and size > max(wholes):
                    self.note('%s: %d bytes on the console as declared in %s, more than the %d in src/sbk2', name, size,
                              self.where([d]), max(wholes))
                elif d['n'] is None and d['cel'] not in els:
                    self.error('%s: an element is %d bytes on the console as declared in %s, %s in src/sbk2', name, d['cel'],
                               self.where([d]), ' or '.join(map(str, sorted(els))))
            el = (d['cel'], d['nel'], d['align'], d['layout'])
            o = Obj(name, a, el, d['n'])
            o.file = d['file']
            # how far it went on the console: by src/sbk2, since a record of zero memory may have changed
            o.span = max([w for w, _ in old] + [0]) or (d['n0'] or 0) * d['cel']
            if data and d['n0']:
                o.span = d['n0'] * d['cel']
            o.oldel = max([e for _, e in old] + [0]) or d['cel']
            o.blank = data and not d['layout']
            self.objs[name] = o

    # -------------------------------------------------- names inside another object
    def nest(self):
        """a name that lies in another object becomes an alias of it"""
        order = sorted(self.objs.values(), key=lambda o: (o.addr, -(o.span or 0), o.name))
        self.alias, top = {}, []
        for o in order:
            box = next((t for t in reversed(top[-64:]) if t.addr <= o.addr < t.addr + max(t.span, t.oldel)), None)
            if not box:
                top.append(o)
                continue
            d = o.addr - box.addr
            room = max(box.span, box.oldel)
            if (o.span or o.el[0]) + d > room:
                self.error('%s (%08X, %d bytes, %s) runs past the end of %s, in which it starts (%08X, %d bytes, %s)', o.name,
                           o.addr, o.span or o.el[0], o.file, box.name, box.addr, room, box.file)
            here = self.inside(box, d)
            if not here:
                self.error('%s (%s) lies at +0x%X of %s (%s), which has nothing there now: use the member, not the name',
                           o.name, o.file, d, box.name, box.file)
                continue
            nat, path, l = here
            rest = (o.n if o.n is not None else max(1, (room - d) // o.el[0])) * o.el[1]
            if nat % o.el[2]:
                self.error('%s (%s) would lie at +0x%X of %s, not aligned to %d', o.name, o.file, nat, box.name, o.el[2])
            if o.el[3] and l is not None and not self.same_units(box, d, nat, o):
                self.error('%s (%s) is laid out differently from %s%s (%s), where it lies', o.name, o.file, box.name, path,
                           box.file)
            box.need = max(getattr(box, 'need', 0), nat + (rest if o.n is not None else o.el[1]))
            box.aliases.append((o.name, nat))
            self.alias[o.name] = (box, d)
            both = sorted(set(self.used(o.name)) & set(self.used(box.name)))
            if both:
                self.error('%s is %s%s by another name, and %s use both: the compiler takes them for two variables', o.name,
                           box.name, path, ', '.join(both))
            else:
                self.note('%s is %s%s by another name (%s; %s)', o.name, box.name, path, o.file, box.file)
            if rest >= 16 and nat % 16:
                self.error('%s (%s) lies at +0x%X of %s: x86-64 compilers take an array of 16 bytes for aligned to 16; '
                           'use the member', o.name, o.file, nat, box.name)
        self.top = top

    @staticmethod
    def inside(box, d):
        """(host offset, member, layout) of byte d on the console of an object"""
        cel, nel, _, l = box.el
        if box.oldel != cel and not (box.n == 1 and box.oldel == box.span == cel):
            return None if d else (0, '', l)
        i = d // cel
        if l is None:
            return (0, '', l) if d == 0 else None
        r = host_place(l, d - i * cel)
        name = '[%d]' % i if box.n != 1 else ''
        return r and (r[0] + i * nel, name + r[1], l)

    @staticmethod
    def same_units(box, d, nat, o):
        cel, nel, _, l = box.el
        n = o.n if o.n is not None else 1
        have = {}
        for i in range(d // cel, min((d + n * o.el[0]) // cel + 1, d // cel + 64)):
            for c, h, u, p in units(l, i * cel, i * nel):
                have[h - nat] = (u, p)
        for i in range(min(n, 64)):
            for c, h, u, p in units(o.el[3], 0, i * o.el[1]):
                if h in have and not p and not have[h][1] and shape(have[h][0]) != shape(u):
                    return False
                if h not in have and not p and h < max(have, default=0):
                    return False
        return True

    # -------------------------------------------------- the initialised data
    def follow(self):
        """bounds for the arrays without one, and objects for what the data points at and nobody names"""
        im = self.image
        fixed = sorted((o for o in self.top if in_data(o.addr) and not o.blank), key=lambda o: o.addr)
        marks = sorted({a for a in list(self.names.name) + [o.addr for o in self.objs.values()] if in_data(a)} | set(DATA_ENDS))
        # (a name in an object with a bound, or in an array's first element, is a member's)
        marks = [m for m in marks if not any(o.addr < m < max(o.end(), o.addr + o.el[0]) for o in fixed)]
        named = {o.addr for o in fixed}
        self.odd = {}

        def limit(starts, o, sig):
            """where an object without a bound ends at the latest"""
            i = bisect.bisect_right(marks, o.addr)
            end = min(marks[i], data_end(o.addr))
            for a in starts:
                if o.addr < a < end and (starts[a][1] != sig or (a - o.addr) % o.el[0]):
                    end = a
            return end

        def sane(v, l, a):
            """whether v at a can be the pointer, or the file, that l says"""
            if v == 0:
                return True
            if l[0] == 'F':
                return v in self.starts
            if v >> 24 in MODEL_SEGMENTS:
                return l[1] is not None and l[1].startswith('CONV')
            v = lead(v, a)
            if v is None:
                return False
            if l[1] == 'function':
                return in_code(v) and v % 4 == 0
            if not (in_data(v) or in_zero(v)):
                return False
            t = self.reg.get(l[2]) if l[2] else None
            return not t or v % min(4, t[0] if t[0] in (1, 2) else 4 if t[3][0] != 'r' else self.calign(t[3])) == 0

        def walk(starts, depth):
            """the objects those starts make, and the starts their pointers make; only depth elements of an open one"""
            objs, more = [], {}
            order = sorted(starts)
            cover = 0
            for a in order:
                o0, sig = starts[a]
                if a < cover and o0.name not in keep:
                    continue
                o = Obj(o0.name, a, o0.el, o0.n, o0.named)
                o.src = o0
                o.sig = sig
                ps = [(c, u) for c, _, u, _ in units(o.el[3]) if u[0] == 'p']
                known = [(c, u) for c, _, u, _ in units(o.el[3]) if u[0] in 'pF']
                if o.n is None:
                    end = limit(starts, o, sig)
                    n = (end - a) // o.el[0]
                    if o.el[3][0] == 'G':       # a list ends with its end, or where it goes on elsewhere
                        n = next((i + 1 for i in range(n) if im.word(a + 8 * i) >> 24 == G_ENDDL or
                                  im.word(a + 8 * i) >> 16 == G_DL << 8 | 1), n)
                    for i in range(n if known else 0):
                        wrong = [(c, im.word(a + i * o.el[0] + c)) for c, u in known if not sane(im.word(a + i * o.el[0] + c), u, a)]
                        if wrong:
                            o.stop = (i, wrong[0][1])
                            n = i
                            break
                    o.count = n
                    o.room = end - a
                else:
                    o.count = o.n
                objs.append(o)
                cover = max(cover, o.end())
                upto = o.count if o.n is not None else min(o.count, depth)
                for i in range(upto if ps else 0):
                    for c, u in ps:
                        v = lead(im.word(a + i * o.el[0] + c), a)
                        if v is not None and in_data(v) and u[1] != 'function':
                            more.setdefault(v, []).append((u[2], o.name, i * o.el[0] + c))
                if o.el[3][0] == 'G':
                    for i in range(o.count):
                        w0, w1 = im.word(a + 8 * i), lead(im.word(a + 8 * i + 4), a)
                        kind = {G_VTX: '=Vtx', G_DL: '=Gfx', G_MTX: '=Mtx'}.get(w0 >> 24)
                        if kind and w1 is not None and in_data(w1):
                            more.setdefault(w1, []).append((kind, o.name, 8 * i))
                            if kind == '=Vtx':
                                self.vertices[w1] = max(self.vertices.get(w1, 0), w0 >> 12 & 0xFF)
            return objs, more

        keep = {o.name for o in fixed}
        base = {o.addr: (o, self.sig(o.el)) for o in fixed}
        starts, depth, seen = dict(base), 1, 0
        self.vertices = {}
        while True:
            objs, more = walk(starts, depth)
            new = dict(base)
            byaddr = sorted(objs, key=lambda o: o.addr)
            at = [o.addr for o in byaddr]
            for v, refs in more.items():
                if v in named:
                    continue
                i = bisect.bisect_right(at, v) - 1
                box = byaddr[i] if i >= 0 and v < byaddr[i].end() else None
                kinds = [r[0] for r in refs if r[0] and self.reg.get(r[0])]
                key = min(kinds, key=lambda k: (k[0] != '=', k)) if kinds else None
                el = self.reg[key] if key else (1, 1, 1, ('n', 1))
                if box and box.n is not None:
                    continue                    # in an object with a bound: a place in it
                sig = self.sig(el)
                # (one in an array of its own kind is no object of its own, for walk passes it over; but it is
                # one when the array turns out to end before it)
                n = Obj('sbk_at_%08X' % v, v, el, None, False)
                n.refs = refs
                new[v] = (n, sig)
            same = {a: s for a, (_, s) in new.items()} == {a: s for a, (_, s) in starts.items()}
            starts = new
            seen = seen + 1 if same else 0
            if same or seen > 50:
                if depth > max(s.end - s.text for s in R.SEGS) // 4:
                    break
                depth *= 2
            self.rounds = getattr(self, 'rounds', 0) + 1
            if self.rounds > 400:
                self.error('the arrays of the initialised data do not settle')
                break
        self.data = sorted(objs, key=lambda o: o.addr)
        for o in self.data:
            old = o.src
            if o.named:
                old.count, old.span = o.count, max(o.count * o.el[0], 0)
            if hasattr(o, 'stop') and o.stop[0] and (o.room - o.count * o.el[0]) >= o.el[0]:
                self.note('%s has %d elements: what follows (%08X) is no pointer or file', o.name, *o.stop)
            if o.count == 0:
                self.error('%s: no room for one element before the next thing (%s)', o.name,
                           o.src.file if o.named else 'pointed at by ' + ', '.join(sorted({r[1] for r in o.src.refs})))
        self.data = [o for o in self.data if o.count]
        self.overlaps(more)
        self.data += [o for o in self.top if in_data(o.addr) and o.blank]
        self.data.sort(key=lambda o: o.addr)

    def overlaps(self, more):
        """pointers of different kinds to the same things, and pointers that only say bytes"""
        at, raw = [o.addr for o in self.data], {}
        for v, refs in sorted(more.items()):
            o = self.data[bisect.bisect_right(at, v) - 1]
            inside = o.addr <= v < o.end()
            for key, who, d in refs:
                el = self.reg.get(key) if key else None
                if el is None or el[0] == 1:
                    raw.setdefault((who, key or 'void'), []).append(v)
                if not el or not inside:
                    continue
                mine = differ((el[3], el[0], el[1]), None, (o.el[3], o.el[0], o.el[1]), None, True)
                if o.el[3] and (mine or (v - o.addr) % o.el[0] % max(1, self.calign(el[3]))) and self.sig(el) != self.sig(o.el):
                    if host_place(o.el[3], (v - o.addr) % o.el[0]) and not o.named or v == o.addr:
                        self.error('%08X is pointed at as %s by %s+0x%X, and is %s %s', v, key.lstrip('='), who, d,
                                   'part of' if v != o.addr else 'there as', o.name)
                elif self.sig(el) == self.sig(o.el) and (v - o.addr) % o.el[0]:
                    self.error('%s+0x%X points into the middle of an element of %s (%08X)', who, d, o.name, v)
        for (who, key), vs in sorted(raw.items()):
            self.note('%s points at bytes (%s) in %d places, from %08X: they stay bytes, so what is read there as wider '
                      'numbers must be declared so', who, key.split('@')[0], len(set(vs)), min(vs))

    @staticmethod
    def calign(l):
        """a console record's alignment"""
        best = 1
        for _, _, u, _ in units(l):
            best = max(best, {'n': u[1] if u[0] == 'n' else 0, 'p': 4, 'M': 4, 'G': 4, 'F': 4}[u[0]])
            if best >= 4:
                break
        return min(best, 4)

    @staticmethod
    def sig(el):
        """two arrays of the same kind of element are one array"""
        return el[0], el[1], tuple((c, h, shape(u)) for c, h, u, _ in units(el[3]))

    def check(self):
        """every pointer of the initialised data leads somewhere"""
        self.targets = {}                       # functions
        every = sorted(self.data + [o for o in self.top if in_zero(o.addr)], key=lambda o: o.addr)
        at = [o.addr for o in every]
        rev = {}
        for n in self.funcs:
            a = self.address(n)
            if a is not None and in_code(a):
                rev[a] = n
        self.function_at = rev
        for o in self.data:
            heap, lost = [], []
            for c, _, u, _ in units(o.el[3]) if o.el[3] else ():
                if u[0] == 'n' and u[1] == 4 and o.named:
                    hits = [i for i in range(o.count) if R.choices(self.image.word(o.addr + i * o.el[0] + c), R.seg(o.addr).n)]
                    if hits and o.el[0] == 4 or len(hits) > o.count // 2:
                        self.note('%s (%s): numbers at +0x%X that are addresses of the program, %d of them', o.name, o.src.file,
                                  hits[0] * o.el[0] + c, len(hits))
                if u[0] == 'F':
                    for i in range(o.count):
                        d = i * o.el[0] + c
                        v = self.image.word(o.addr + d)
                        if v and v not in self.starts:
                            self.error('%s+0x%X (%s): no file starts at %X of the cartridge', o.name, d,
                                       o.src.file if o.named else 'pointed at by ' + o.src.refs[0][1], v)
                    continue
                if u[0] != 'p':
                    continue
                for i in range(o.count):
                    d = i * o.el[0] + c
                    v = self.image.word(o.addr + d)
                    who = '%s+0x%X (%s)' % (o.name, d, o.src.file if o.named else 'pointed at by ' + o.src.refs[0][1])
                    if v == 0:
                        continue
                    if v >> 24 in MODEL_SEGMENTS and (u[1] or '').startswith('CONV'):
                        continue
                    if not R.choices(v, R.seg(o.addr).n) and R.SEGS[0].bss <= v < HEAP_HI:
                        heap.append(d)
                        continue
                    raw, v = v, lead(v, o.addr)
                    if v is None:
                        if len(R.choices(raw, R.seg(o.addr).n)) > 1:
                            self.error('%s holds %08X, which overlays %s all have', who, raw,
                                       ', '.join(str(n) for n in R.choices(raw, R.seg(o.addr).n)))
                        else:
                            lost.append((d, raw))
                        continue
                    if u[1] in ('CONV_IMAGE', 'CONV_PALETTE') and in_data(v):
                        continue
                    if in_code(v):
                        f = rev.get(v)
                        if u[1] != 'function':
                            self.error('%s holds %08X, code, and is no pointer to a function', who, v)
                        elif not f:
                            self.error('%s points at %s (%08X), no function of the port that other files can see', who,
                                       self.names.of(v, True), v)
                        else:
                            self.targets[v] = f
                            s = self.funcs[f][1]
                            if s != u[3]:
                                self.error('%s points at %s, which is %s in %s, and is called as %s', who, f, s,
                                           self.funcs[f][0], u[3])
                        continue
                    i2 = bisect.bisect_right(at, v) - 1
                    t = every[i2] if i2 >= 0 else None
                    if not t or v >= max(t.addr + (t.span or 0), t.end()):
                        lost.append((d, v))
                    elif v != t.addr and t.el[3] is None:
                        self.error('%s points into %s, which has no layout', who, t.name)
                    elif v != t.addr:
                        if in_zero(t.addr) and t.oldel != t.el[0]:
                            self.error('%s points into %s, whose record has changed', who, t.name)
                        elif host_place(t.el[3], (v - t.addr) % t.el[0]) is None:
                            self.error('%s points at +0x%X of %s, which is no member', who, v - t.addr, t.name)
                        elif in_zero(t.addr):
                            t.pointed = True
            who = '%s (%s)' % (o.name, o.src.file if o.named else 'pointed at by ' + o.src.refs[0][1])
            if lost:
                self.error('%s: %d of its pointers lead where the port has nothing, the first %08X at +0x%X%s', who,
                           len(lost), min(lost)[1], min(lost)[0],
                           ' (places on the cartridge are numbers, not pointers)' if min(lost)[1] < 0x1000000 else '')
            if heap:
                self.note('%s: %d of its pointers (+0x%X the first) are to memory the game had taken when the data was made: '
                          'NULL here', who, len(heap), min(heap))

    def size(self):
        """the memory that starts out zero: its sizes here"""
        marks = sorted({a for a in list(self.names.name) + [o.addr for o in self.objs.values()] if in_zero(a)} | set(ZERO_ENDS))
        for o in self.top:
            if in_data(o.addr):
                continue
            if o.n is None:
                end = min(marks[bisect.bisect_right(marks, o.addr)], zero_end(o.addr))
                if o.span:                      # another file of src/sbk2 knows its length
                    end = o.addr + o.span
                o.count = (end - o.addr) // o.oldel
                o.span = end - o.addr
                if not o.count:
                    self.error('%s (%s): an element is %d bytes and the next name is %d on', o.name, o.file, o.oldel, end - o.addr)
                    o.count = 1
        for o in self.data + [o for o in self.top if in_zero(o.addr)]:
            src = getattr(o, 'src', o)
            o.nat = max(o.count * o.el[1], getattr(src, 'need', 0))
            for d in self.decls.get(o.name, []):
                if d.get('n'):
                    o.nat = max(o.nat, d['n'] * d['nel'])
            o.aliases = src.aliases
            o.span = max(o.span or 0, o.count * o.el[0]) if in_data(o.addr) else o.span or o.count * o.el[0]
        self.all = sorted(self.data + [o for o in self.top if in_zero(o.addr)], key=lambda o: o.addr) + self.converted

    # -------------------------------------------------- what is written
    def emit(self):
        os.makedirs(self.gen, exist_ok=True)
        runs, where = [], {}

        def runs_at(l):
            r = tuple(runs_of(l))
            if r not in where:
                where[r] = len(runs)
                runs.extend(r)
            return where[r], len(r)
        rows, text = [], []
        for i, o in enumerate(self.all):
            data = 1 if o.addr and in_data(o.addr) and o.el[3] else 0
            r0, nr = runs_at(o.el[3]) if data or getattr(o, 'pointed', False) else (0, 0)
            rows.append((o, data, r0, nr))
            text.append('object %d %s %08X %d %d: %d of %d %d, data %d, runs %d %d' % (
                i, o.name, o.addr, o.span or 0, o.nat, o.count, o.el[0], o.el[1], data, r0, nr))
            text += ['  name %s +0x%X' % a for a in sorted(o.aliases)]
        text += ['run %d %d %s %d %d %d %d %s' % r for r in runs]
        fns = sorted(self.targets.items())
        text += ['function %08X %s' % f for f in fns]
        text += ['file %d %s %06X' % (i, n, a) for a, (i, n) in sorted(self.starts.items())]
        for (name, at), (size, fields) in sorted(self.records.items()):
            text.append('record %s %s %d' % (name, at, size))
            text += ['  %s %d %d' % f for f in fields]
        text = '\n'.join(text) + '\n'
        h = hashlib.sha256(text.encode()).hexdigest()[:16]
        L = ['/* Written by tools/globals.py: the game\'s data, each variable a native object, and the',
             ' * tables the converter fills them by (platform/os/lift.c). */',
             '#include "sbk_syms.h"', '#include "convert.h"', '',
             'const uint64_t sbk_layout_hash = 0x%sull;' % h, '', '/* the objects */']
        L[3:4] = ['enum { CONV_GFX, CONV_VTX, CONV_IMAGE, CONV_PALETTE };     /* (convert.h) */']
        for o in self.all:
            L.append('extern unsigned char %s[];' % o.name if o.aliases else
                     '_Alignas(16) unsigned char %s[%d];' % (o.name, o.nat))
        L += ['', '/* the units of an element */', 'const SbkRun sbk_runs[] = {']
        L += ['    {0x%X, 0x%X, %s, %d, %d, %d, %d, %s},' % r for r in runs]
        L += ['    {0, 0, 0, 0, 0, 0, 0, 0}', '};', '', 'const SbkObj sbk_objs[] = {']
        L += ['    {0x%08X, %d, %s, %d, %d, %d, %d, %d, %d, %d, "%s"},' % (
            o.addr, o.span or 0, o.name, o.nat, o.count, o.el[0], o.el[1], data, r0, nr, o.name) for o, data, r0, nr in rows]
        L += ['};', 'const int sbk_nobjs = %d;' % len(rows), '', '/* the functions the data points at */']
        L += ['extern char %s[];' % n for _, n in fns]
        L += ['const SbkFn sbk_fns[] = {'] + ['    {0x%08X, (void *)%s},' % f for f in fns] + ['    {0, 0}', '};',
              'const int sbk_nfns = %d;' % len(fns), '', '/* the parts of the program: the main one, then the overlays */',
              'const SbkPart sbk_parts[] = {']
        L += ['    {0x%06X, 0x%08X, 0x%08X, 0x%08X, 0x%08X, 0x%X},     /* %d */' % (
            s.rom, s.va, s.text, s.end, s.bss, sum(1 << k for k in s.sees), s.n) for s in R.SEGS]
        L += ['};', 'const int sbk_nparts = %d;' % len(R.SEGS), '']
        mac = any(x in self.target for x in ('apple', 'darwin'))
        win = any(x in self.target for x in ('mingw', 'windows', 'w64'))
        us = '_' if mac else ''
        A = ['/* Written by tools/globals.py: the objects that have other names inside them. */']
        for o in self.all:
            if not o.aliases:
                continue
            if mac:
                A += ['.globl _%s' % o.name, '.zerofill __DATA,__bss,_%s,%d,4' % (o.name, o.nat)]
            else:
                A += ['.globl %s' % o.name, '.bss', '.p2align 4']
                A += [] if win else ['.type %s, @object' % o.name, '.size %s, %d' % (o.name, o.nat)]
                A += ['%s:' % o.name, '.space %d' % o.nat]
            for n, d in o.aliases:
                A += ['.globl %s%s' % (us, n), '%s%s = %s%s + 0x%X' % (us, n, us, o.name, d)]
        if not mac and not win:
            A.append('.section .note.GNU-stack,"",@progbits')
        for name, body in (('sbk_syms.c', '\n'.join(L)), ('objects.S', '\n'.join(A) + '\n'), ('layout.txt', text),
                           ('layout.hash', h + '\n')):
            put(os.path.join(self.gen, name), body)

    def report(self):
        broken = sorted(self.unparsed)
        lines = ['# errors: %d' % len(self.errors)] + sorted(self.errors) + ['', '# files that do not compile: %d' % len(broken)]
        for f in broken:
            lines += self.unparsed[f][:3]
        lines += ['', '# notes: %d' % len(self.notes)] + sorted(self.notes)
        put(os.path.join(self.out, 'globals.txt'), '\n'.join(lines) + '\n')
        anon = sum(not o.named for o in self.data)
        print('globals: %d objects (%d with values, %d of them unnamed, %d made by the converter), %d functions pointed at' % (
            len(self.all), len(self.data), anon, len(self.converted), len(self.targets)))
        print('globals: %d errors, %d files that do not compile, %d notes (%s)' % (
            len(self.errors), len(broken), len(self.notes), os.path.relpath(os.path.join(self.out, 'globals.txt'), ROOT)))
        return bool(self.errors or broken)

    def run(self):
        self.read()
        self.settle()
        self.nest()
        self.follow()
        self.check()
        self.size()
        self.emit()
        bad = self.report()
        if bad and self.strict:
            for e in sorted(self.errors)[:40] + [x for v in self.unparsed.values() for x in v[:1]][:20]:
                print('  ' + e, file=sys.stderr)
        return 1 if bad and self.strict else 0


def put(path, text):
    """write a file only when it changes, so that what is made from it is not made again"""
    if os.path.exists(path) and open(path, encoding='utf-8').read() == text:
        return
    open(path, 'w', encoding='utf-8').write(text)


def stamp(tgt):
    """a hash of all this depends on"""
    h = hashlib.sha256(tgt.encode())
    files = [os.path.abspath(__file__), assets.path()]
    for top in (os.path.join(PORT, d) for d in ('src', 'convert', 'include', 'platform')):
        files += [os.path.join(dp, f) for dp, _, fn in os.walk(top) for f in fn if f.endswith(('.c', '.h', '.m'))]
    files += [os.path.join(dp, f) for dp, _, fn in os.walk(R.CONFIG) for f in fn if f.endswith('.csv')]
    files += [os.path.join(HERE, 'files.py'), os.path.join(HERE, 'fork.py'), os.path.join(ROOT, 'tools', 'sbk2', 'rom.py')]
    files += [os.path.join(dp, f) for dp, _, fn in os.walk(R.SRC) for f in fn]
    for f in sorted(files):
        h.update(f.encode() + b'\0' + hashlib.sha256(open(f, 'rb').read()).digest())
    return h.hexdigest()


def main():
    args = [a for a in sys.argv[1:] if not a.startswith('-')]
    strict = '--strict' in sys.argv
    out = os.path.join(ROOT, args[0] if args else os.environ.get('OUT', 'build/native/sbk2/null-null'))
    os.makedirs(os.path.join(out, 'gen'), exist_ok=True)
    s, p = stamp(target()), os.path.join(out, 'gen', 'globals.stamp')
    if strict and os.path.exists(p) and open(p).read() == s:
        return 0                                # nothing has changed since it last came out right
    t = Tool(out, strict)
    r = t.run()
    if not t.errors and not t.unparsed:
        open(p, 'w').write(s)
    elif os.path.exists(p):
        os.remove(p)
    return r


if __name__ == '__main__':
    sys.exit(main())
