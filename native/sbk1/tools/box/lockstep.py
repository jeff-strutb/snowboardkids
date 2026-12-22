#!/usr/bin/env python3
"""lockstep.py: is the port's game the original's, frame by frame?

    lockstep.py [--game PROGRAM] [--frames N] [-v] [--wide] [SCRIPT ...]

Runs every script (all of tools/box/scripts when none is named) on both: the original ROM
(sbkbox.py) and the port (--headless, SBK_STATELOG). At the end of every game frame
(TaskRunFrame) it compares the game's state, field by field: every variable of the game
that both have, among them the riders, the cameras, the numbers at random, the saved games;
the running tasks with what each keeps; every object of the pool with its routine and its
record; and the riders' figures of the menus, rewards and endings, which lie in memory the
game takes for itself. Not the rest of that memory: files, matrices, the snow (drawn from the
numbers at random), a run being recorded (seen when it is kept, packed, in the saved game). Prints how many frames are identical, and
for every field that comes to differ the first frame, both values and the routine of the
original that wrote it last.

What is not compared, and why, is in SKIP and MASK below.

Exit: 0 when every frame of every script is identical.
"""
import argparse
import os
import pickle
import re
import shutil
import struct
import subprocess
import sys
import tempfile
import time

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import sbkbox  # noqa: E402
import layouts  # noqa: E402
from sbkbox import R, ROOT, sym  # noqa: E402

GAME = os.path.join(ROOT, 'build', 'native', 'sbk1', 'lockstep', 'snowboardkids')
PIECE = 64
OBJECTS, OBJECT, HEAD = 0xD8, 0x118, 0x18
TASKS, TASK = 8, 0x28
FIGURES, FIGURE_BLOCK = 6, 0x2D         # src/rider/figure.c

# Variables that are not compared.
SKIP = {
    'gfx_next': 'a place in the display list',
    'frames_free': 'the console draws a frame while the next is built; here a frame is drawn at once',
    'song_table': 'places on the cartridge',
}
# Fields that differ and do not matter: (pattern of the whole name, why)
MASK = [
    (r'loaded_blocks\[[01235]\]', 'the heaps and the sound\'s memory, which are the host\'s own here'),
    (r'loaded_blocks\[32\]', 'memory for a moment\'s work: BestRunKeep copies the kept runs through it and gives it back with its '
                            'number left there (here they go through memory of its own); unpack.c alone uses the slot too'),
    (r'goal_gate_models\[\d+\]', 'a gate the course has not got: the original has a number there that leads nowhere '
                                  '(CourseMakeObjects makes the first gate on course 0 only, none on 2 and 7)'),
    (r'cameras\[\d\]\.facing@place', 'the place is never set by the original, and FrameBuild clears it in its copy'),
    (r'riders\[\d\]\.(fan\.(frame|blades)_mtx|part_matrices\[\d+\]|shadow_matrix|shadow_vertices)',
     'made anew in every frame that draws it'),
    (r'object_pool\[\d+\] BoxPieceFly\.(pitch|roll)', 'how a piece of a broken box begins to tumble: the original never sets it, '
                                                      'so it is what the object before it left; seen for ten frames, read by nothing'),
    (r'object_pool\[\d+\] LandingSpeckUpdate\.shown', 'counted up from what the object before it left there, and read by nothing'),
]
# With --wide the port shows more of a course than the console did, so it draws more: what the drawing alone keeps
WIDE = [
    (r'object_pool\[\d+\] .*(mtx|redo|moved|stale|fresh)(\[\d+\])?', 'a matrix, or whether it is to be made: only the drawing knows'),
]
# Fields src/sbk and the port call by different names, as patterns of 'variable.field'
RENAMED = [(re.compile(p), n) for p, n in (
    (r'cameras\.view\.', 'look.'),
)]
# What a value means where the two keep it differently: how the original's is read.
HALVED = 'halved'                       # there it counts bytes, here half words
LOADED = 'loaded'                       # a block's number: only whether there is one
MEANS = {'riders.motion_start': HALVED, 'riders.motion_at': HALVED, 'loaded_blocks': LOADED}
# Tables src/sbk declares as plain bytes, by what their readers make of them: (kind, bytes)
RETYPE = {'effect_priority_table': ('i', 4), 'music_wave_detune_table': ('f', 4), 'effect_track_table': ('p', 4)}


def natives(program):
    """{name: address} of the program's own symbols, those that are there once; and code by address"""
    out = subprocess.run(['nm', program], capture_output=True, text=True, check=True).stdout
    at, twice, code = {}, set(), {}
    for line in out.splitlines():
        w = line.split()
        if len(w) != 3:
            continue
        n = w[2][1:] if sys.platform == 'darwin' else w[2]
        if n in at:
            twice.add(n)
        at[n] = int(w[0], 16)
        if w[1] in 'tT':
            code[int(w[0], 16)] = n
    return {n: a for n, a in at.items() if n not in twice}, code


class Pairs:
    """fields to compare: where each lies on either side, grouped by kind so that numpy takes them at once"""
    def __init__(self):
        self.groups, self.names = {}, []

    def add(self, kind, c, h, name):
        self.groups.setdefault(kind, []).append((c, h, len(self.names)))
        self.names.append(name)

    def close(self):
        self.groups = {k: tuple(np.array(x, np.int64) for x in zip(*v)) for k, v in self.groups.items()}
        return self


C_VIEWS = {1: '>u1', 2: '>u2', 4: '>u4', 8: '>u8'}
H_VIEWS = {1: '<u1', 2: '<u2', 4: '<u4', 8: '<u8'}


def spread(leaf):
    """[(place, name)] of a leaf's elements"""
    at, _, _, dims, path = leaf
    out = [(at, path)]
    for count, stride in dims:
        out = [(a + i * stride, p.replace('[]', '[%d]' % i, 1)) for a, p in out for i in range(count)]
    return out


def match(old, new, name=''):
    """pairs [(old leaf, new leaf)] of the leaves that are the same thing; and those of the original that found none
    (one that lies where a paired one does is only another name for it)"""
    by = {}
    for l in new:
        by.setdefault((l[4], tuple(d[0] for d in l[3])), l)
    out, lost, seen = [], [], set()
    for l in old:
        if layouts.PAD.search(l[4]):
            continue
        key = (l[4], tuple(d[0] for d in l[3]))
        if key in seen:
            continue
        seen.add(key)
        m = by.get(key)
        for p, to in RENAMED:
            if m is None and p.match('%s.%s' % (name, l[4])):
                m = by.get((p.sub(to, '%s.%s' % (name, l[4]), count=1), key[1]))
        if m is None:
            lost.append(l)
        else:
            out.append((l, m))
    covered = {a + i for l, _ in out for a, _ in spread(l) for i in range(l[2])}
    return out, [l for l in lost if not all(a + i in covered for a, _ in spread(l) for i in range(l[2]))]


def kind_of(o, n):
    """how a pair is compared: (original's kind and size, port's)"""
    if o[1] == 'M' and n[1] == 'M':
        return 'M'
    if o[1] in 'pc' and n[1] in 'pc':
        return 'p'
    if o[1] in 'iuf' and n[1] in 'iuf' and (o[1] == 'f') == (n[1] == 'f'):
        if o[2] == n[2]:
            return 'n%d' % o[2]
        return '%s%d%s%d' % (o[1], o[2], n[1], n[2])
    return None


class Game:
    """what is compared, and where it lies on both sides"""
    def __init__(self, program):
        self.program = program
        target = subprocess.run(['clang', '-dumpmachine'], capture_output=True, text=True).stdout.strip()
        self.old, self.new = layouts.load(target, sbkbox.OUT)
        self.nat, self.code = natives(program)
        self.names = sym.table()
        self.counts = self.sizes()
        self.regions, self.first = [], 0        # (name, address here, bytes, place in the image)
        self.lost = {}                          # what the port has nothing for
        self.plan()

    def sizes(self):
        """the elements and bytes of the variables without a bound, as the build settled them (gen/layout.txt)"""
        out = {}
        for line in open(os.path.join(os.path.dirname(self.program), 'gen', 'layout.txt')):
            m = re.match(r'object \d+ (\S+) ([0-9A-F]{8}) (\d+) (\d+): (\d+) of (\d+) (\d+),', line)
            if m:
                out[m.group(1)] = (int(m.group(5)), int(m.group(4)))
        return out

    def region(self, name, size):
        for r in self.regions:
            if r[0] == name:
                return r[3]
        at = self.first
        self.regions.append((name, self.nat[name], size, at))
        self.first += (size + PIECE - 1) // PIECE * PIECE
        return at

    @staticmethod
    def best(ds):
        """of a variable's declarations: the leaves of all that agree in an element's size with the fullest"""
        ds = [d for d in ds if d[5]]
        if not ds:
            return None
        def full(d):
            return sum(not layouts.PAD.search(l[4]) for l in d[5])
        top = max(ds, key=lambda d: ((d[3] or 0) * d[4], full(d)))
        all_ = [l for d in sorted(ds, key=full, reverse=True) if d[4] == top[4] for l in d[5]]
        n = max([d[3] or 0 for d in ds if d[4] == top[4]])
        return n, top[4], all_, top[2]

    def plan(self):
        marks = sorted(set(self.names.name) | {R.BSS_END})
        import bisect
        self.small, self.large, self.vars = Pairs(), [], []
        special = {'object_pool', 'task_pool'}
        for name in sorted(self.old.vars):
            va = self.names.va.get(name)
            if va is None or not R.TEXT_END <= va < R.BSS_END or name in SKIP:
                continue
            old = self.best(self.old.vars[name])
            if not old:
                continue
            new = self.best(self.new.vars[name]) if name in self.new.vars else None
            if not new or name not in self.nat:
                self.lost[name] = 'no such variable'
                continue
            if name in RETYPE:
                kind, size = RETYPE[name]
                old = (0, size, [(0, kind, size, (), '')], True)
            n, size = old[0], old[1]
            if not n:                           # to the next name
                n = max(1, (marks[bisect.bisect_right(marks, va)] - va) // size)
            m = new[0] or self.counts.get(name, (0, 0))[0]
            count = min(n, m)
            if not count:
                self.lost[name] = 'no length'
                continue
            base = self.region(name, max(m * new[1], self.counts.get(name, (0, 0))[1]))
            self.vars.append((name, va, n * size, base, m * new[1], size, new[1]))
            if name in special:
                continue
            pairs, lost = match(old[2], new[2], name)
            for l in lost:
                self.lost['%s.%s' % (name, l[4]) if l[4] else name] = 'no such field'
            rows = []
            for o, h in pairs:
                k = kind_of(o, h)
                if k is None:
                    self.lost['%s.%s' % (name, o[4])] = 'another kind: %s%d, %s%d' % (o[1], o[2], h[1], h[2])
                    continue
                for (a, p), (b, _) in zip(spread(o), spread(h)):
                    rows.append((MEANS.get('%s.%s' % (name, o[4]) if o[4] else name, k), a, b, p))
            into = self.small if len(rows) * count <= 256 else Pairs()
            for i in range(count):
                at = '%s[%d]' % (name, i) if old[3] else name
                for k, a, b, p in rows:
                    into.add(k, (va & 0x3fffff) + i * size + a, base + i * new[1] + b, at + ('.' + p if p and p[0] != '[' else p))
            if into is not self.small:
                self.large.append((name, va & 0x3fffff, n * size, base, m * new[1], into.close()))
        self.small.close()
        # the objects and the tasks: their heads, then each record by its routine
        self.pool, self.pool_h = self.names.va['object_pool'] & 0x3fffff, self.region('object_pool', 0)
        ob, nb = self.best(self.old.vars['object_pool']), self.best(self.new.vars['object_pool'])
        self.object_h = nb[1]
        self.heads = Pairs()
        for o, h in match(ob[2], nb[2])[0]:
            if o[0] < HEAD:
                for i in range(OBJECTS):
                    self.heads.add(kind_of(o, h), self.pool + i * OBJECT + o[0], self.pool_h + i * nb[1] + h[0],
                                   'object_pool[%d].%s' % (i, o[4]))
        self.heads.close()
        self.update_h = next(l[0] for l in nb[2] if l[4] == 'update')
        self.tasks, self.tasks_h = self.names.va['task_pool'] & 0x3fffff, self.region('task_pool', 0)
        ob, nb = self.best(self.old.vars['task_pool']), self.best(self.new.vars['task_pool'])
        self.task_h = nb[1]
        self.task_heads = Pairs()
        for o, h in match(ob[2], nb[2])[0]:
            if o[0] < 0x18:
                for (a, p), (b, _) in zip(spread(o), spread(h)):
                    for i in range(TASKS):
                        self.task_heads.add(kind_of(o, h), self.tasks + i * TASK + a, self.tasks_h + i * nb[1] + b,
                                            'task_pool[%d].%s' % (i, p))
        self.task_heads.close()
        self.records = {}
        # the figures: blocks FIGURE_BLOCK on, found in the port by their size and number
        o, n = (s.records[f]['Figure'] for s, f in ((self.old, 'rider/figure.c'), (self.new, 'src/rider/figure.c')))
        self.figure_h, self.figure = n[0], Pairs()
        for a, b in match([l for l in o[1] if not l[4].startswith('place')], n[1])[0]:
            for (x, p), (y, _) in zip(spread(a), spread(b)):
                self.figure.add(kind_of(a, b), x, y, p)
        self.figure.close()

    def record(self, routine, task=False):
        """the fields a routine's record keeps after its head: Pairs from the record's start"""
        key = (routine, task)
        if key in self.records:
            return self.records[key]
        out = Pairs()
        fo, fn = self.old.funcs.get(routine), self.new.funcs.get(routine)
        if task:
            o, n = fo and self.old.tasks.get(fo[0]), fn and self.new.tasks.get(fn[0])
        else:
            o, n = fo and fo[1], fn and fn[1]
            if o and n and o[2] == 'Object' != n[2]:    # (the original takes the plain object, and says in the routine what it is)
                o = self.old.records[fo[0]].get(n[2]) or o
        if o and n:
            head = 0x18
            pairs, lost = match([l for l in o[1] if l[0] >= head], n[1])
            for l in lost:
                self.lost['%s: %s' % (routine, l[4])] = 'no such field'
            for a, b in pairs:
                k = kind_of(a, b)
                if k is None:
                    self.lost['%s: %s' % (routine, a[4])] = 'another kind: %s%d, %s%d' % (a[1], a[2], b[1], b[2])
                    continue
                for (x, p), (y, _) in zip(spread(a), spread(b)):
                    out.add(k, x, y, p)
        elif not task:
            self.lost['%s: its record' % routine] = 'not known here' if o else 'not known in src/sbk'
        self.records[key] = out.close()
        return out


class Pointers:
    """what a pointer means, on either side the same: a number for 0, for a variable's element, for a routine, for
    anything else"""
    NONE, OTHER = 0, 1

    def __init__(self, game, box):
        self.g, self.box = game, box
        self.ids = {}
        self.c, self.h = {0: 0}, {0: 0}
        self.vc = sorted((v[1], v[1] + v[2], v[0], v[5]) for v in game.vars)
        self.slide = 0
        base = {r[0]: r for r in game.regions}
        self.vh = sorted((base[v[0]][1], base[v[0]][1] + max(v[4], 1), v[0], v[6]) for v in game.vars)

    def name(self, text):
        return self.ids.setdefault(text, len(self.ids) + 2)

    def text(self, token):
        if token < 2:
            return ('NULL', 'some memory')[token]
        return next(k for k, v in self.ids.items() if v == token)

    @staticmethod
    def within(table, v):
        import bisect
        i = bisect.bisect_right(table, (v, 1 << 62)) - 1
        if i >= 0 and table[i][0] <= v < table[i][1]:
            _, _, name, size = table[i]
            return '&%s[%d]' % (name, (v - table[i][0]) // size)
        return None

    def console(self, v):
        t = self.c.get(v)
        if t is None:
            if R.BASE <= v < R.TEXT_END:
                t = self.name(self.g.names.of(v, True))
            else:
                x = self.within(self.vc, v)
                t = self.name(x) if x else self.OTHER
            self.c[v] = t
        return t

    def here(self, v):
        t = self.h.get(v)
        if t is None:
            a = v - self.slide
            if a in self.g.code:
                t = self.name(self.g.code[a])
            else:
                x = self.within(self.vh, a)
                t = self.name(x) if x else self.OTHER
            self.h[v] = t
        return t


class Run:
    def __init__(self, game, script, frames=0, verbose=False, wide=False):
        self.g = game
        self.script = sbkbox.Script(script)
        self.frames = frames or self.script.frames or 3600
        self.box = sbkbox.Box(self.script)
        self.ptr = Pointers(game, self.box)
        self.image = bytearray(game.first)
        self.ram = np.frombuffer(self.box.ram, np.uint8)
        self.himage = np.frombuffer(self.image, np.uint8)
        self.cv = {k: np.frombuffer(self.box.ram, v) for k, v in C_VIEWS.items()}
        self.hv = {k: np.frombuffer(self.image, v) for k, v in H_VIEWS.items()}
        self.differs = {}                       # name: (frame, retrace, theirs, ours, who)
        self.now = set()                        # what differs in this frame
        self.last = {}
        self.verbose = verbose
        self.n = self.same = 0
        self.bad = {}                           # a large variable: whether it differed when last looked at
        self.mask = [(re.compile(p), why) for p, why in MASK + (WIDE if wide else [])]
        self.wide = wide
        self.masked = {}
        self.path = script
        self.start(script)

    def start(self, script):
        g = self.g
        self.dir = tempfile.mkdtemp(prefix='lockstep-')
        of, pipe, back = (os.path.join(self.dir, n) for n in ('of', 'state', 'back'))
        run = g.nat['GameRun']
        with open(of, 'w') as f:
            for _, at, size, _ in g.regions:
                f.write('%d %d\n' % (at - run, size))
        os.mkfifo(pipe)
        env = dict(os.environ, SBK_STATELOG=pipe, SBK_STATELOG_OF=of, SBK_ORIGINAL='0' if self.wide else '1',
                   SBK_TICK='30')       # the original's step: a game frame every second retrace
        if self.wide:
            env['SBK_SIZE'] = '3440x1080'
        if self.script.sets:                    # what the script changes, in both
            os.mkfifo(back)
            env['SBK_STATEPOKE'] = back
        if self.script.notes:                   # the paks, as files
            env['SBK_SAVEDIR'] = os.path.join(self.dir, 'paks')
            os.mkdir(env['SBK_SAVEDIR'])
            for pad in {n[0] for n in self.script.notes}:
                with open(os.path.join(env['SBK_SAVEDIR'], 'controller-pak-%d.mpk' % (pad + 1)), 'wb') as f:
                    f.write(sbkbox.pak_file([n[1:] for n in self.script.notes if n[0] == pad]))
        cmd = [g.program, '--headless', '--frames', str(self.frames)] + (['--script', script] if script else [])
        self.game = subprocess.Popen(cmd, env=env, stderr=subprocess.PIPE, stdout=subprocess.DEVNULL)
        import threading
        self.words = []
        threading.Thread(target=lambda: self.words.append(self.game.stderr.read().decode(errors='replace')), daemon=True).start()
        self.pipe = open(pipe, 'rb', buffering=1 << 20)
        self.back = open(back, 'wb', buffering=0) if self.script.sets else None

    def take(self, n):
        b = self.pipe.read(n)
        if len(b) != n:
            raise EOFError
        return b

    def port_frame(self):
        """the port's next frame into the image; its retrace, or None at the end"""
        try:
            retrace, n = struct.unpack('<2I', self.take(8))
            rec = np.frombuffer(self.take(n * (4 + PIECE)), np.dtype([('at', '<u4'), ('b', 'u1', PIECE)]))
            self.himage.reshape(-1, PIECE)[rec['at']] = rec['b']
            self.pieces = rec['at']
            self.blocks = {}
            for _ in range(struct.unpack('<I', self.take(4))[0]):
                at, size = struct.unpack('<QI', self.take(12))
                self.blocks[at] = self.take(size)
        except EOFError:
            return None
        return retrace

    def change(self):
        """the script's changes after this frame, in both games"""
        out = []
        for at, name, value in self.script.sets:
            if at == self.box.retrace:
                var = re.match(r'\w+', name).group()
                a, size = layouts.place(self.g.old.vars[var], name)
                a += self.g.names.va[var] & 0x3fffff
                self.box.ram[a:a + size] = (value & (1 << 8 * size) - 1).to_bytes(size, 'big')
                b, size = layouts.place(self.g.new.vars[var], name)
                out.append(struct.pack('<qI', self.g.nat[var] + b - self.g.nat['GameRun'], size) + (value & (1 << 64) - 1).to_bytes(8, 'little'))
        try:
            self.back.write(struct.pack('<I', len(out)) + b''.join(out))
        except BrokenPipeError:
            pass                                # (the port has ended: the next frame will tell)

    # ------------------------------------------------------ comparing
    def compare(self, pairs, c0=0, h0=0, prefix='', made=0):
        """notes every field of a set of pairs that differs, lying c0 and h0 further on. made: when an object was
        made; what it has not written since is what the object before it left there, and is not compared"""
        self.made = made
        for kind, (c, h, names) in pairs.groups.items():
            c, h = c + c0, h + h0
            if kind == 'p':
                a, b = self.cv[4][c >> 2], self.hv[8][h >> 3]
                fc, fh = self.ptr.c, self.ptr.h
                for i in range(len(c)):
                    x, y = int(a[i]), int(b[i])
                    x = fc[x] if x in fc else self.ptr.console(x)
                    y = fh[y] if y in fh else self.ptr.here(y)
                    if x != y and not (x and y and (x == 1 or y == 1)):
                        self.note(prefix + pairs.names[names[i]], self.ptr.text(x), self.ptr.text(y), int(c[i]))
                continue
            if kind == 'M':                     # 16 whole halves, then 16 fractions
                at = c[:, None] + np.arange(16) * 2
                a = self.cv[2][at >> 1].astype(np.uint32) << 16 | self.cv[2][(at + 32) >> 1]
                b = self.hv[4][(h[:, None] + np.arange(16) * 4) >> 2]
                bad = a != b
                place = bad[:, 12:15].any(axis=1) & ~np.delete(bad, (12, 13, 14), 1).any(axis=1)
                for i in np.nonzero(place)[0]:
                    self.note(prefix + pairs.names[names[i]] + '@place', a[i][12:15], b[i][12:15], int(c[i]) + 24)
                bad = bad.any(axis=1) & ~place
            elif kind == HALVED:
                a, b = self.cv[4][c >> 2].astype(np.int32) >> 1, self.hv[4][h >> 2].astype(np.int32)
                bad = a != b
            elif kind == LOADED:
                a, b = self.cv[2][c >> 1] != 0xFFFF, self.hv[2][h >> 1] != 0xFFFF
                bad = a != b
            elif kind[0] == 'n':
                s = int(kind[1:])
                sh = {1: 0, 2: 1, 4: 2, 8: 3}[s]
                a, b = self.cv[s][c >> sh], self.hv[s][h >> sh]
                bad = a != b
            else:                               # of different sizes: as whole numbers
                m = re.match(r'([iuf])(\d)([iuf])(\d)', kind)
                a = self.cv[int(m.group(2))][c // int(m.group(2))].astype('u%s' % m.group(2)).view(m.group(1) + m.group(2))
                b = self.hv[int(m.group(4))][h // int(m.group(4))].astype('u%s' % m.group(4)).view(m.group(3) + m.group(4))
                bad = a.astype(np.int64) != b.astype(np.int64)
            if bad.any():
                for i in np.nonzero(bad)[0]:
                    self.note(prefix + pairs.names[names[i]], a[i], b[i], int(c[i]))

    def note(self, name, theirs, ours, at):
        if name in self.now:
            return
        for p, why in self.mask:
            if p.fullmatch(name):
                self.masked.setdefault(p.pattern, [0, why])[0] += 1
                return
        if self.box.when[at] < self.made:
            self.masked.setdefault('not written yet', [0, 'a field its object has not set since it was made'])[0] += 1
            return
        self.now.add(name)
        if name not in self.differs:
            def show(v):
                if isinstance(v, str):
                    return v
                if isinstance(v, np.ndarray):
                    return ' '.join('%X' % x for x in v[:16])
                return '%d (%X)' % (int(v), int(v))
            self.differs[name] = (self.n, self.box.retrace, show(theirs), show(ours), self.box.wrote(at))

    def frame(self):
        g = self.g
        self.now = set()
        self.compare(g.small)
        touched = np.zeros(len(self.image) // PIECE + 1, bool)
        touched[self.pieces] = True
        for name, va, size, base, hsize, pairs in g.large:
            c = self.ram[va:va + size]
            old = self.last.get(name)
            if old is not None and not self.bad[name] and not touched[base // PIECE:(base + hsize) // PIECE + 1].any() \
                    and np.array_equal(old, c):
                continue
            self.last[name] = c.copy()
            k = len(self.now)
            self.compare(pairs)
            self.bad[name] = len(self.now) != k
        self.compare(g.heads)
        self.compare(g.task_heads)
        for i in range(OBJECTS):
            at = g.pool + i * OBJECT
            if self.ram[at + 0x17]:
                f = self.ptr.console(int(self.cv[4][(at + 8) >> 2]))
                h = g.pool_h + i * g.object_h
                if f > 1 and f == self.ptr.here(int(self.hv[8][(h + g.update_h) >> 3])):
                    f = self.ptr.text(f)
                    self.compare(g.record(f), at, h, 'object_pool[%d] %s.' % (i, f), self.box.when[at + 0xC])
        for i in range(TASKS):
            at = g.tasks + i * TASK
            f = self.ptr.console(int(self.cv[4][(at + 8) >> 2]))
            if f > 1:
                f = self.ptr.text(f)
                self.compare(g.record(f, True), at, g.tasks_h + i * g.task_h, 'task_pool[%d] %s.' % (i, f))
        self.figures()

    def figures(self):
        g = self.g
        here = {struct.unpack('<H', b[:2])[0]: b for b in self.blocks.values() if len(b) == g.figure_h}
        for i in range(FIGURES):
            block = int(self.cv[2][((g.names.va['loaded_blocks'] & 0x3fffff) >> 1) + FIGURE_BLOCK + i])
            if block == 0xFFFF:
                continue
            at = int(self.cv[4][((g.names.va['block_records'] & 0x3fffff) + block * 0x14 + 8) >> 2]) & 0x3fffff
            if int(self.cv[2][at >> 1]) != i or not at:
                continue
            self.figures_seen = getattr(self, 'figures_seen', 0) + 1
            if i not in here:
                self.note('figure %d' % i, 'there', 'not there', at)
                continue
            keep = self.hv
            self.hv = {k: np.frombuffer(here[i], v) for k, v in H_VIEWS.items() if not len(here[i]) % k}
            self.compare(g.figure, at, 0, 'figure[%d].' % i, self.box.when[at])
            self.hv = keep

    def run(self):
        t = time.time()
        trouble = None
        while True:
            r = self.port_frame()
            more = self.box.frame(self.frames)
            if r is None or not more:
                if more:
                    trouble = 'the port ends at frame %d, retrace %d, before the original' % (self.n, self.box.retrace)
                elif self.box.over != 'frames':
                    trouble = 'the original: ' + self.box.over
                elif r is not None:
                    trouble = 'the port goes on after the original has ended'
                break
            if self.n == 0:                     # where the program was loaded: by a pointer both know
                self.find_slide()
            if r != self.box.retrace:
                trouble = 'frame %d is retrace %d in the port, %d in the original' % (self.n, r, self.box.retrace)
                break
            self.n += 1
            self.frame()
            self.same += not self.now
            if self.back:
                self.change()
        self.pipe.close()
        if self.back:
            self.back.close()
        self.game.wait()
        shutil.rmtree(self.dir)
        if self.game.returncode:
            trouble = (trouble or '') + ' (the port came to its end with %d: %s)' % (
                self.game.returncode, (self.words or [''])[0].strip()[-300:])
        self.trouble, self.seconds = trouble, time.time() - t
        return trouble

    def find_slide(self):
        """task_free_stack[0] is &task_pool[0]..., so its value tells where the program lies"""
        at = next(r[3] for r in self.g.regions if r[0] == 'object_free_stack')
        pool = next(r[1] for r in self.g.regions if r[0] == 'object_pool')
        v = self.hv[8][at >> 3]
        self.ptr.slide = int(v) - pool


def routines():
    """{address: (name, file)} of the game's routines, as src/sbk heads them"""
    out = {}
    for path in layouts.files(R.SRC):
        for m in re.finditer(r'@routine ([0-9A-F]{8}) (\w+)', open(path).read()):
            out[int(m.group(1), 16)] = m.group(2), os.path.relpath(path, R.SRC)
    return out


def one(job):
    program, script, frames, verbose, wide = job
    r = Run(Game(program), script, frames, verbose, wide)
    r.run()
    order = sorted(r.differs.items(), key=lambda kv: kv[1][0])
    return dict(name=os.path.splitext(os.path.basename(script))[0] if script else 'nothing pressed', n=r.n, same=r.same,
                trouble=r.trouble, differs=order, masked=r.masked, seconds=r.seconds, lost=r.g.lost, figures=getattr(r, 'figures_seen', 0),
                entered={va for va in routines() if r.box.entered(va)})


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--game', default=GAME, help='the port\'s program, in the folder it was built to (OUT): OUT/snowboardkids')
    ap.add_argument('--frames', type=int, default=0, help='retraces, else what the script says')
    ap.add_argument('-v', action='store_true', help='every field that differs')
    ap.add_argument('--lost', action='store_true', help='what the port has nothing for, and so is not compared')
    ap.add_argument('--wide', action='store_true', help='the port with its picture filling a wide window')
    ap.add_argument('--routines', action='store_true', help='the routines of the original that no script reached')
    ap.add_argument('--jobs', type=int, default=6)
    ap.add_argument('scripts', nargs='*')
    a = ap.parse_args()
    scripts = a.scripts or [os.path.join(HERE, 'scripts', f) for f in sorted(os.listdir(os.path.join(HERE, 'scripts')))]
    sbkbox.library()
    game = Game(a.game)                         # (what it reads is kept for the others)
    keep = tempfile.TemporaryDirectory(prefix='lockstep-')
    os.environ['SBK_LAYOUTS'] = os.path.join(keep.name, 'layouts')
    with open(os.environ['SBK_LAYOUTS'], 'wb') as f:
        pickle.dump((game.old, game.new), f)
    from multiprocessing import get_context
    total, same, wrong, lost, entered = 0, 0, 0, {}, set()
    with get_context('spawn').Pool(min(a.jobs, len(scripts)), maxtasksperchild=1) as pool:
        for r in pool.imap(one, [(a.game, s, a.frames, a.v, a.wide) for s in scripts], chunksize=1):
            total, same = total + r['n'], same + r['same']
            wrong += bool(r['trouble'] or r['same'] != r['n'])
            print('%-24s %6d of %6d frames identical  (%.0f s)%s' % (r['name'], r['same'], r['n'], r['seconds'],
                                                                      '  ' + r['trouble'] if r['trouble'] else ''))
            kinds = {}                          # an array's elements are one field here
            for name, d in r['differs']:
                kinds.setdefault(name if a.v else re.sub(r'\[\d+\]', '[]', name), []).append((name, d))
            for (name, (n, retrace, theirs, ours, who)), *more in list(kinds.values())[:None if a.v else 40]:
                print('    frame %d (retrace %d) %s: %s, here %s; written by %s%s' % (
                    n, retrace, name, theirs, ours, who, ' (and %d like it)' % len(more) if more else ''))
            if len(kinds) > 40 and not a.v:
                print('    and %d more fields' % (len(kinds) - 40))
            if a.v:
                for p, (n, why) in r['masked'].items():
                    print('    not counted: %s, %d times: %s' % (p, n, why))
            lost.update(r['lost'])
            entered |= r['entered']
            sys.stdout.flush()
    print('%d of %d frames identical, in %d scripts' % (same, total, len(scripts)))
    every, files = routines(), {}
    print('%d of the original\'s %d routines were run' % (len(entered), len(every)))
    if a.routines:
        for va in sorted(set(every) - entered):
            files.setdefault(every[va][1], []).append(every[va][0])
        for f in sorted(files):
            print('  never run, %s: %s' % (f, ' '.join(files[f])))
    if a.lost:
        for k in sorted(lost):
            print('  %s: %s' % (k, lost[k]))
    return 1 if wrong else 0


if __name__ == '__main__':
    sys.exit(main())
