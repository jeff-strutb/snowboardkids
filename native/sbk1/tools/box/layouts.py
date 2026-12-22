"""layouts.py: how the original and the port lay the game's records out.

Both sources are read with libclang: src/sbk for the console's processor, native/sbk1/src
for the host. A record becomes its leaves: every number and pointer in it, by its name
(riders is [].pos.x and so on, an array one leaf with its length), its place and its kind.
A thing is the same in both when it has the same name, wherever it lies.
"""
import hashlib
import os
import pickle
import re
import sys
from concurrent.futures import ProcessPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
PORT = os.path.dirname(os.path.dirname(HERE))
ROOT = os.path.dirname(os.path.dirname(PORT))
sys.path[:0] = [os.path.join(ROOT, 'tools', 'sbk')]
import clang.cindex as ci  # noqa: E402
import rom as R  # noqa: E402

K, CK = ci.TypeKind, ci.CursorKind
PAD = re.compile(r'(^|\.)_*(pad[0-9A-F]*|unused\w*|unread\w*|spare\w*|padding|force_structure_alignment)(\[\])*$')
SIGNED = (K.CHAR_S, K.SCHAR, K.SHORT, K.INT, K.LONG, K.LONGLONG, K.ENUM)


def leaves(t, at=0, dims=(), path=''):
    """[(place, kind, bytes, ((count, stride), ...), name)] of a type; kind i, u, f, p (pointer), c (to code), M (Mtx)"""
    t = t.get_canonical()
    k = t.kind
    if k == K.POINTER:
        p = t.get_pointee().get_canonical()
        return [(at, 'c' if p.kind in (K.FUNCTIONPROTO, K.FUNCTIONNOPROTO) else 'p', t.get_size(), dims, path)]
    if k == K.CONSTANTARRAY:
        e = t.element_type
        return leaves(e, at, dims + ((t.element_count, e.get_canonical().get_size()),), path + '[]')
    if k == K.INCOMPLETEARRAY:
        return []
    if k == K.RECORD:
        if t.get_declaration().spelling == 'Mtx':
            return [(at, 'M', 64, dims, path)]
        out = []
        for f in t.get_fields():
            if f.is_bitfield():
                continue
            out += leaves(f.type, at + f.get_field_offsetof() // 8, dims, (path + '.' if path else '') + f.spelling)
        return out
    n = t.get_size()
    if n <= 0:
        return []
    return [(at, 'f' if k in (K.FLOAT, K.DOUBLE) else 'i' if k in SIGNED else 'u', n, dims, path)]


def scan(job):
    path, old, target = job
    if old:
        args = ['-target', 'mips-linux-gnu', '-std=gnu89', '-w', '-nostdinc', '-ferror-limit=0', '-fsigned-char',
                '-I' + os.path.join(R.SRC, 'include')]
        top = R.SRC
    else:
        args = ['-target', target, '-std=gnu17', '-w', '-ferror-limit=0', '-funsigned-char', '-nostdinc', '-DSBK_TOOLS',
                '-I' + os.path.join(PORT, 'tools', 'include')]
        args += ['-I' + os.path.join(PORT, d) for d in ('include', 'convert', 'platform/include', 'platform/os')]
        top = PORT
    tu = ci.Index.create().parse(path, args=args)
    vs, fs, task, recs = [], {}, None, {}
    for c in tu.cursor.get_children():
        f = c.location.file
        if not f or not f.name.startswith(top):
            continue
        if c.kind == CK.VAR_DECL:
            t = c.type.get_canonical()
            if c.spelling == 'current_task' and t.kind == K.POINTER:
                p = t.get_pointee()
                task = (p.get_size(), leaves(p))
            n = None                        # elements; None for no bound
            el = t
            if t.kind in (K.CONSTANTARRAY, K.INCOMPLETEARRAY):
                el = t.element_type.get_canonical()
                n = t.element_count if t.kind == K.CONSTANTARRAY else None
                array = True
            else:
                n, array = 1, False
            vs.append((c.spelling, c.storage_class == ci.StorageClass.STATIC, array, n, max(el.get_size(), 0), leaves(el),
                       '%s:%d' % (os.path.relpath(f.name, top), c.location.line), t.spelling))
        elif c.kind == CK.STRUCT_DECL and c.is_definition() and c.type.get_size() > 0:
            recs[c.spelling] = (c.type.get_size(), leaves(c.type))
        elif c.kind == CK.FUNCTION_DECL and c.is_definition():
            a = [x.type.get_canonical() for x in c.get_arguments()]
            rec = None
            if a and a[0].kind == K.POINTER and a[0].get_pointee().get_canonical().kind == K.RECORD:
                p = a[0].get_pointee()
                rec = (p.get_size(), leaves(p), p.get_canonical().get_declaration().spelling)
            fs[c.spelling] = rec
    return os.path.relpath(path, top), vs, fs, task, recs


class Side:
    """one of the two sources: vars {name: [declaration]}, funcs {name: (file, its record)}, tasks {file: record},
    records {file: {name: record}}"""
    def __init__(self, rows):
        self.vars, self.funcs, self.tasks, self.records = {}, {}, {}, {}
        for file, vs, fs, task, recs in rows:
            self.records[file] = recs
            for v in vs:
                self.vars.setdefault(v[0], [])
                if v[1:6] not in [w[1:6] for w in self.vars[v[0]]]:
                    self.vars[v[0]].append(v)
            for n, rec in fs.items():
                self.funcs[n] = (file, rec)
            self.tasks[file] = task


def place(decls, name):
    """(bytes from the variable's start, size) of a field named as in 'riders[0].money', among a variable's declarations"""
    m = re.fullmatch(r'(\w+)(?:\[(\d+)\])?(?:\.(.+))?', name)
    path = m.group(3) or ''
    for d in sorted(decls, key=lambda d: -len(d[5])):
        for at, _, size, dims, leaf in d[5]:
            if re.sub(r'\[\d+\]', '[]', path) == leaf:
                for (_, stride), i in zip(dims, re.findall(r'\[(\d+)\]', path)):
                    at += stride * int(i)
                return int(m.group(2) or 0) * d[4] + at, size
    raise KeyError(name)


def files(top):
    return sorted(os.path.join(dp, f) for dp, _, fn in os.walk(top) for f in fn if f.endswith(('.c', '.h')))


def load(target, cache):
    """(the original's Side, the port's). SBK_LAYOUTS names a file that has them already: a comparison
    keeps those it began with, whatever is done to the sources meanwhile"""
    if os.environ.get('SBK_LAYOUTS'):
        with open(os.environ['SBK_LAYOUTS'], 'rb') as f:
            return pickle.load(f)
    old, new = files(R.SRC), files(os.path.join(PORT, 'src'))
    h = hashlib.sha256(target.encode())
    for p in old + new + files(os.path.join(PORT, 'include')) + files(os.path.join(PORT, 'platform', 'include')) + [__file__]:
        h.update(p.encode() + open(p, 'rb').read())
    at = os.path.join(cache, 'layouts-%s.pickle' % h.hexdigest()[:16])
    if os.path.exists(at):
        return pickle.load(open(at, 'rb'))
    with ProcessPoolExecutor() as ex:
        rows = list(ex.map(scan, [(p, True, target) for p in old if p.endswith('.c')] +
                           [(p, False, target) for p in new if p.endswith('.c')], chunksize=4))
    n = sum(p.endswith('.c') for p in old)
    both = Side(rows[:n]), Side(rows[n:])
    os.makedirs(cache, exist_ok=True)
    for f in os.listdir(cache):
        if f.startswith('layouts-'):
            try:
                os.remove(os.path.join(cache, f))
            except OSError:
                pass
    tmp = at + '.%d' % os.getpid()
    pickle.dump(both, open(tmp, 'wb'))
    os.rename(tmp, at)
    return both
