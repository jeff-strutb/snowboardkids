"""layouts.py: how the original and the port lay the game's records out.

The port's sources are read with libclang twice, for the host and for the console's
processor. Every record of the port (RECORDS[key]) gets its fields with their place on
either side:

  the host's   as the compiler lays them out
  the console's   as the comment in front of the field says (/* 0x1C */). A field without
                  one in a record that has them is new in the port and is not compared. In
                  a record without any, a field lies where the field of that name lies in
                  the original's record of that name, else behind the one before it.

A record's size on the console is what the comment behind it says, or that of the record
of the same name in src/sbk2, whose files are read too.

A type is a tuple:
  ('n', kind, csize, hsize)     a number: kind i, u or f
  ('c',)                        a pointer to code
  ('p', type or None, const)    a pointer
  ('a', count, type)            an array; count None for no bound
  ('r', key)                    a record
  ('F',)                        a file: where it starts there, its number here
  ('x',)                        what is not compared: a Mtx, a Gfx
"""
import os
import pickle
import re
import sys
from concurrent.futures import ProcessPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
PORT = os.path.dirname(os.path.dirname(HERE))
ROOT = os.path.dirname(os.path.dirname(PORT))
sys.path[:0] = [os.path.join(ROOT, 'tools', 'sbk2')]
import clang.cindex as ci  # noqa: E402
import rom as R  # noqa: E402

K, CK = ci.TypeKind, ci.CursorKind
N64 = 'mips-linux-gnu'
SIGNED = (K.CHAR_S, K.SCHAR, K.SHORT, K.INT, K.LONG, K.LONGLONG, K.ENUM)
OFFSET = re.compile(r'/\*\s*0x([0-9A-Fa-f]+)\s*\*/')
SIZE = re.compile(r'/\*\s*0x([0-9A-Fa-f]+)\b')
OPAQUE = {'Mtx', 'Gfx', 'SbkImage', 'SbkPalette'}
SKIP = re.compile(r'^_*(pad[0-9A-F]*|unused\w*)$')
# Fields that lie elsewhere in the original, or that are not to be compared (None): the edges of the views, which the
# port sets further out where the original leaves a dark border, and what they are filled with
INSTEAD = {('View', a): None for a in (
    'own_center_x', 'own_center_y', 'own_left', 'own_top', 'own_right', 'own_bottom', 'center_x', 'center_y',
    'clip_left', 'clip_top', 'clip_right', 'clip_bottom', 'left', 'top', 'right', 'bottom',
    'clears', 'clear_red', 'clear_green', 'clear_blue')}
INSTEAD.update({('BoneStep', a): None for a in ('half', 'rest', 'keys', 'places')})
SCENE_CALLS = {'SceneMemory', 'SceneGetMemory'}
_lines = {}


def lines(path):
    if path not in _lines:
        _lines[path] = open(path, encoding='utf-8').read().split('\n')
    return _lines[path]


def name_of(decl):
    """a record's key: its name, with its file when that is a .c file"""
    f = decl.location.file.name if decl.location.file else ''
    n = decl.spelling
    if not n or ' ' in n:
        n = '@%d.%d' % (decl.location.line, decl.location.column)
        return os.path.basename(f) + ':' + n
    return n if f.endswith('.h') else os.path.relpath(f, PORT) + ':' + n


def place(f):
    """the offset a field's comment gives it, or None"""
    text = lines(f.location.file.name)[f.location.line - 1][:f.location.column - 1]
    m = OFFSET.search(text)
    return int(m.group(1), 16) if m else None


class Reader:
    def __init__(self):
        self.records = {}

    def type(self, h, c):
        """a type as the host (h) and the console (c) have it"""
        h, c = h.get_canonical(), c.get_canonical()
        k = h.kind
        if k == K.POINTER:
            p, q = h.get_pointee(), c.get_pointee()
            pk = p.get_canonical().kind
            if pk in (K.FUNCTIONPROTO, K.FUNCTIONNOPROTO):
                return ('c',)
            if pk == K.VOID:
                return ('p', None, p.is_const_qualified())
            return ('p', self.type(p, q), p.is_const_qualified())
        if k == K.CONSTANTARRAY:
            return ('a', h.element_count, self.type(h.element_type, c.element_type))
        if k == K.INCOMPLETEARRAY:
            return ('a', None, self.type(h.element_type, c.element_type))
        if k == K.RECORD:
            d = h.get_declaration()
            if d.spelling in OPAQUE:
                return ('x',)
            key = name_of(d)
            if key not in self.records:
                self.records[key] = None
                if h.get_size() > 0:
                    self.records[key] = self.record(h, c, d)
            return ('r', key)
        if h.get_size() <= 0:
            return ('x',)
        if k == K.ENUM and h.get_declaration().spelling == 'FileId':
            return ('F',)
        kind = 'f' if k in (K.FLOAT, K.DOUBLE) else 'i' if k in SIGNED else 'u'
        return ('n', kind, c.get_size(), h.get_size())

    def record(self, h, c, d):
        """(console's size or None, host's size, [(name, the comment's place or None, host's place, type, line)],
        is it a union, has it comments)"""
        fh, fc = list(h.get_fields()), list(c.get_fields())
        out = [(f.spelling, place(f), f.get_field_offsetof() // 8,
                ('x',) if f.is_bitfield() else self.type(f.type, g.type), f.location.line) for f, g in zip(fh, fc)]
        end = d.extent.end
        m = SIZE.search(lines(d.location.file.name)[end.line - 1][end.column - 1:])
        size = int(m.group(1), 16) if m else None
        return size, h.get_size(), out, d.kind == CK.UNION_DECL, any(f[1] is not None for f in out)


def calls(node):
    """the records a routine takes the running scene's memory for"""
    out = []

    def called(n):
        while n.kind in (CK.UNEXPOSED_EXPR, CK.CSTYLE_CAST_EXPR, CK.PAREN_EXPR):
            kids = list(n.get_children())
            if not kids:
                return None
            n = kids[-1]
        return n.spelling if n.kind == CK.CALL_EXPR else None

    def walk(n):
        kids = list(n.get_children())
        if n.kind == CK.VAR_DECL and kids and called(kids[-1]) in SCENE_CALLS:
            out.append((n.location.line, n.location.column))
        elif n.kind == CK.BINARY_OPERATOR and len(kids) == 2 and called(kids[1]) in SCENE_CALLS and kids[0].referenced:
            d = kids[0].referenced
            out.append((d.location.line, d.location.column))
        for k in kids:
            walk(k)
    walk(node)
    return out


def args_for(target):
    a = ['-target', target, '-std=gnu17', '-w', '-ferror-limit=0', '-funsigned-char', '-nostdinc', '-DSBK_TOOLS',
         '-I' + os.path.join(PORT, 'tools', 'include')]
    return a + ['-I' + os.path.join(PORT, d) for d in ('include', 'convert', 'platform/include', 'platform/os')]


def scan(job):
    """a file of the port"""
    path, target = job
    index = ci.Index.create()
    th, tc = (index.parse(path, args=args_for(t)) for t in (target, N64))
    r = Reader()
    vs, fs = [], {}
    for h, c in zip(th.cursor.get_children(), tc.cursor.get_children()):
        f = h.location.file
        if not f or not f.name.startswith(PORT):
            continue
        if h.spelling != c.spelling:
            raise SystemExit('%s: the two readings do not go together at %s' % (path, h.spelling))
        if h.kind == CK.VAR_DECL:
            vs.append((h.spelling, r.type(h.type, c.type), '%s:%d' % (os.path.relpath(f.name, PORT), h.location.line),
                       h.is_definition() or h.storage_class != ci.StorageClass.EXTERN))
        elif h.kind == CK.FUNCTION_DECL and h.is_definition() and not f.name.endswith('.h'):
            a, b = list(h.get_arguments()), list(c.get_arguments())
            first = r.type(a[0].type, b[0].type) if a else None
            scene = None
            where = calls(h)
            if where:
                decls = {}

                def find(x, y):
                    for p, q in zip(x.get_children(), y.get_children()):
                        if p.kind == CK.VAR_DECL:
                            decls[p.location.line, p.location.column] = p.type, q.type
                        find(p, q)
                find(h, c)
                for w in where:
                    if w in decls:
                        scene = r.type(*decls[w])
                        if scene[0] == 'p' and scene[1]:
                            break
            fs[h.spelling] = (first, scene)
    return os.path.relpath(path, PORT), r.records, vs, fs


def scan_old(path):
    """a file of the original: {record: (size, {field: (place, bytes)})}"""
    tu = ci.Index.create().parse(path, args=['-target', N64, '-std=gnu89', '-w', '-nostdinc', '-ferror-limit=0', '-fsigned-char',
                                             '-I' + os.path.join(R.SRC, 'include')])
    out = {}

    def fields(t, at=0, path=''):
        got = {}
        for f in t.get_fields():
            if not f.is_bitfield():
                got[f.spelling] = f.get_field_offsetof() // 8, f.type.get_size()
        return got
    for c in tu.cursor.get_children():
        f = c.location.file
        if f and f.name.startswith(R.SRC) and c.kind == CK.STRUCT_DECL and c.is_definition() and c.type.get_size() > 0:
            out[c.spelling] = c.type.get_size(), fields(c.type)
        elif f and f.name.startswith(R.SRC) and c.kind == CK.TYPEDEF_DECL:
            t = c.type.get_canonical()
            if t.kind == K.RECORD and t.get_size() > 0:
                out[c.spelling] = t.get_size(), fields(t)
    return os.path.relpath(path, R.SRC), out


def files(top, ends=('.c',)):
    return sorted(os.path.join(dp, f) for dp, _, fn in os.walk(top) for f in fn if f.endswith(ends))


class Layouts:
    """records {key: (console's size, host's size, fields, union)}, vars {name: (type, where)}, funcs {name: (type of what
    it takes, type of the scene's memory, file)}, notes [text]"""
    def __init__(self, new, old):
        self.records, self.vars, self.funcs, self.notes = {}, {}, {}, []
        olds = {}                               # name: [(file, size, fields)]
        for file, recs in old:
            for n, (size, fields) in recs.items():
                olds.setdefault(n, []).append((file, size, fields))
        raw = {}
        for file, recs, vs, fs in new:
            for k, r in recs.items():
                if r is not None or k not in raw:
                    raw[k] = r
            for n, t, where, made in vs:
                if n not in self.vars or self.bound(t) > self.bound(self.vars[n][0]):
                    self.vars[n] = t, where
            for n, (first, scene) in fs.items():
                self.funcs[n] = first, scene, file
        self.raw = raw
        for k in raw:
            self.size(k, olds)
        for k, r in self.records.items():
            if r:
                self.check(k, r, olds)
        del self.raw
        self.joints()
        for k in list(self.records):
            self.fit(k)

    def joints(self):
        """an actor's joint is not a rider's bone in the original: it keeps where its keys are, not which one it is at"""
        bone, actor = self.records.get('BoneStep'), self.records.get('Actor')
        if not bone or not actor:
            return
        at = {'left': 0x48, 'angle_left': 0x4A, 'from': 0, 'now': 0x20}
        self.records['ActorJoint'] = 0x4C, bone[1], [(n, at.get(n), h, t) for n, _, h, t in bone[2]], False
        self.records['Actor'] = actor[:2] + ([(n, c, h, ('p', ('r', 'ActorJoint'), False) if n == 'joints' else t)
                                              for n, c, h, t in actor[2]], actor[3])

    def fit(self, k):
        """cuts the records inside a record to the room the original has for them: some are longer in the port"""
        r = self.records[k]
        if not r or r[3]:
            return
        starts = sorted({f[1] for f in r[2] if f[1] is not None} | {r[0]})
        out = []
        for n, c, h, t in r[2]:
            room = min([s for s in starts if c is not None and s > c] or [0]) - (c or 0)
            if room > 0:
                t = self.cut(t, room)
            out.append((n, c, h, t))
        self.records[k] = r[0], r[1], out, r[3]

    def cut(self, t, room):
        if t[0] == 'a' and t[1] and t[2][0] == 'r' and self.csize(t) > room:
            return 'a', t[1], self.cut(t[2], room // t[1])
        if t[0] != 'r' or self.csize(t) <= room:
            return t
        k, r = '%s<%X' % (t[1], room), self.records[t[1]]
        if k not in self.records:
            out = []
            for n, c, h, u in r[2]:
                if c is not None and c < room:
                    u = self.cut(u, room - c)
                if c is not None and c + self.csize(u) > room:
                    c = None
                out.append((n, c, h, u))
            self.records[k] = room, r[1], out, r[3]
        return 'r', k

    @staticmethod
    def bound(t):
        return (t[1] or 0) if t[0] == 'a' else 1

    def csize(self, t):
        if t[0] == 'n':
            return t[2]
        if t[0] in 'pcF':
            return 4
        if t[0] == 'a':
            return (t[1] or 0) * self.csize(t[2])
        if t[0] == 'r':
            r = self.records.get(t[1])
            return r[0] if r else 0
        return 0

    def hsize(self, t):
        if t[0] == 'n':
            return t[3]
        if t[0] in 'pc':
            return 8
        if t[0] == 'F':
            return 4
        if t[0] == 'a':
            return (t[1] or 0) * self.hsize(t[2])
        if t[0] == 'r':
            r = self.records.get(t[1])
            return r[1] if r else 0
        return 0

    def align(self, t):
        if t[0] == 'n':
            return t[2]
        if t[0] in 'pcF':
            return 4
        if t[0] == 'a':
            return self.align(t[2])
        if t[0] == 'r':
            r = self.records.get(t[1])
            return max([self.align(f[3]) for f in r[2]] + [1]) if r else 1
        return 8

    def size(self, k, olds):
        """settles a record's places and size on the console"""
        if k in self.records:
            return
        r = self.raw[k]
        self.records[k] = None
        if r is None:
            return
        size, hsize, fields, union, said = r

        def inside(t):
            if t[0] == 'r':
                self.size(t[1], olds)
            elif t[0] == 'a':
                inside(t[2])
        for f in fields:
            inside(f[3])
        file, _, name = k.rpartition(':')
        same = [(s, fs) for f, s, fs in olds.get(name, ()) if file and 'src/' + f == file]
        if not same and not file:
            same = [(s, fs) for f, s, fs in olds.get(name, ())]
        at, line, out = 0, None, []
        starts = sorted({f[1] for f in fields if f[1] is not None})
        for n, c, h, t, l in fields:
            if (name, n) in INSTEAD:
                out.append((n, INSTEAD[name, n], h, t))
                continue
            if t[0] == 'n':                     # a number the port keeps in more bytes than the original
                room = 8
                if c is not None and not union:
                    many = sum(f[4] == l for f in fields)
                    room = (min([s for s in starts if s > c] + [c + 8 * many]) - c) // many
                was = {fs[n][1] for f, fs in same if n in fs}
                if len(was) == 1 and min(was) in (1, 2, 4):
                    room = min(room, min(was))
                if room < t[2]:
                    t = 'n', t[1], 2 if room == 3 else max(room, 1), t[3]
            al = self.align(t)
            if said:
                if c is None or (line == l and c == first):
                    c = (at + al - 1) // al * al if line == l else None
                else:
                    first = c
                line = l
            else:
                known = {fs[n][0] for _, fs in same if n in fs}
                c = 0 if union else known.pop() if len(known) == 1 else (at + al - 1) // al * al
                if same and all(n not in fs and c + self.csize(t) > s for s, fs in same):
                    c = None                    # behind the original's end: new in the port
            if c is not None and not union:
                at = c + self.csize(t)
            out.append((n, None if SKIP.match(n) or t[0] == 'x' else c, h, t))
        end = max([c + self.csize(t) for _, c, _, t in out if c is not None] + [at])
        al = max([self.align(f[3]) for f in fields] + [1])
        end = (end + al - 1) // al * al
        if size is None:
            size = max([s for s, _ in same if s >= end] + [end])
        self.records[k] = size, hsize, out, union

    def check(self, k, r, olds):
        """what the port says against the original's records of the same name"""
        file, _, name = k.rpartition(':')
        for f, s, fields in olds.get(name, ()):
            if file and 'src/' + f != file:
                continue
            for n, at, _, _ in r[2]:
                if at is not None and n in fields and fields[n][0] != at:
                    self.notes.append('%s.%s is at %X here, at %X in %s' % (k, n, at, fields[n][0], f))


def make(target):
    new, old = files(os.path.join(PORT, 'src')), files(R.SRC)
    with ProcessPoolExecutor(4) as ex:
        a = list(ex.map(scan, [(p, target) for p in new], chunksize=8))
        b = list(ex.map(scan_old, old, chunksize=8))
    return Layouts(a, b)


def load(program):
    """the layouts of the sources a program was built from, as they were read then (this file, run after the build)"""
    with open(os.path.join(os.path.dirname(program), 'layouts'), 'rb') as f:
        return pickle.load(f)


if __name__ == '__main__':
    import subprocess
    if len(sys.argv) != 2:
        sys.exit('usage: layouts.py OUT    (the build\'s folder; writes OUT/layouts)')
    import layouts                              # (the records are of the module, not of this run)
    L = layouts.make(subprocess.run(['clang', '-dumpmachine'], capture_output=True, text=True).stdout.strip())
    with open(os.path.join(sys.argv[1], 'layouts'), 'wb') as f:
        pickle.dump(L, f)
    print('%d records, %d variables, %d routines' % (len(L.records), len(L.vars), len(L.funcs)))
    print('\n'.join(L.notes))
