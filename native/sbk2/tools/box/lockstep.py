#!/usr/bin/env python3
"""lockstep.py: is the port's game the original's, step by step?

    lockstep.py [--game PROGRAM] [--frames N] [-v] [--from N] [--first N] [SCRIPT ...]

Runs every script (none pressed when none is named) on both: the original ROM (sbk2box.py)
and the port (--headless, SBK2_TICK=30, SBK_STATELOG). At the end of every step
(PictureBuild) it compares the game's state, field by field: every variable of the game
that both have; every scene with its routine, its tasks in their order, each with its
routine and its record; the scene's own memory; and what all of these lead to: every
block of memory, by the records their pointers point at. A pointer to a file or a table
has to lead to the same thing every time. Prints how many steps are identical, and for
every field that comes to differ the first step, both values and the routine of the
original that wrote it last.

What is not compared, and why, is in SKIP and MASK below.

Exit: 0 when every step of every script is identical.
"""
import argparse
import bisect
import os
import re
import struct
import subprocess
import sys
import tempfile
import threading
import time

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import sbk2box  # noqa: E402
import layouts  # noqa: E402
from sbk2box import R, ROOT  # noqa: E402

GAME = os.path.join(ROOT, 'build', 'native', 'sbk2', 'box-a', 'snowboardkids2')
PIECE = 64
POOL = 0x200000

# Variables that are not compared: patterns of the whole name, and why
SKIP = [
    (r'scene_(pool|list|free|now)|task_now', 'gone through scene by scene'),
    (r'(frame_drawn|frame_made|framebuffer.*|draw_list_.*|draw_first_time|picture_.*|graphics_.*|clear_tasks)',
     'the console\'s pictures and how they take turns'),
    (r'(view_now|view_turn_matrix|drawn_last|clip_edges|clip_middle.*|view_now_kind|draw_layer|draw_count)',
     'only while a picture is built'),
    (r'(node_memory|frame_memory).*', 'the memory for a picture\'s things'),
    (r'pads_(held_before|command.*|next.*|reading|status|raw|save.*|read_.*|port.*)', 'how the console talks to its controllers'),
    (r'rumble_state', 'the same'),
    (r'(turn_scratch|unturned_place)', 'set before each use; the last to use them may be something drawn'),
    (r'(music|sound|song|synth|voice|echo|wave|player|channel|effect)_.*', 'the sound, which keeps its own time'),
]
# Files of the port whose variables are not compared
SKIP_FILES = ('src/sound/',)
NO_PART = 'a figure without a board or a thing in his hand, or that does not show it: the place of the part, which is not drawn, comes of nothing'
BUSY = 'set by the drawing: the console leaves a picture out while it is busy with the last one, as with four views'
NOT_DRAWN = 'set by the drawing, and still 0 there: ' + BUSY.split(': ')[1]
TURNS = 'changes with every picture there and with every step here: one step off once the console has left out a picture'
SLOW_TURNS = 'the same, with every fourth picture and step'
PHASE = 1                   # the original's count of pictures runs so far ahead of the steps while it leaves none out
# Fields that differ and do not matter: (pattern of the whole name, why)
# (a pattern of 'name = the port\'s value', why)
MASK = [
    (r'SlotTitleDraw\(\d+\)\.help\.text = .*', 'not written while it would stand above the console\'s screen'),
    (r'PictureBoardsRun\(\d+\)\.clock = .*', 'the original counts on from what stood in the memory; only which picture is shown comes of it'),
    (r'cutscene_script_size = .*', 'the size of a record of the port'),
    (r'.*\.parts\[1[67]\]\.at\..* = .*', NO_PART),
    (r'LiftGateDraw\(\d+\)\.(top|wheel)\.(light|shade|count|alpha)\b.* = .*', 'copied from a model in which nobody has set it'),
    (r'(TrickPointsShow|CornerSignShow|TimeLeftRun|PlacePanelShow|ItemPanelShow\w*|LapPanelShow\w*|ProgressBarRun|BossGaugeRun|ShotCountShow|HitCountShow|ItemBoxAloneShow|RaceClockRun|CoinPanelShow\w*)\(\d+\)\.([\w.\[\]]+\.)?[xy] = 0 .*',
     'the port gives a panel its place when it is first shown'),
    (r'TrickPointsShow\(\d+\)\.blink = .*', 'counted down before the panel is drawn and not after it: the same is shown'),
    (r'Duo\w+\(\d+\)\.riders\[\d\]\.rounds = .*', 'counted on from what stood in the memory; nobody reads it there'),
    (r'(PlacedCoins|TargetBoards)Run\(\d+\)\.file(->.*)? = .*', 'the port gives the list back once it has its copy'),
    (r'Town\w+\(\d+\)\.kept_face = .*', 'the original kept the state before a talk in the same place'),
    (r'CoinThiefSwoop\(\d+\)\.fresh = .*', 'a mark of the port: its picture is not drawn between the two places'),
    (r'RoundsWonShow\(\d+\)\.amount = 0 .*', 'the original has the rider in the same place'),
    (r'CoinsWonShow\(\d+\)\.rider = .*', 'the original kept the amount in the same place'),
    (r'PaintList\w+\(\d+\)\.price\.text-> = 0 .*', 'the port writes the price when it is first shown'),
    (r'(.*\.)?(riders\[\d\]|rider->|target->)\.?shadow_is_new = 0 .*', BUSY),
    (r'PlacedCoinsRun\(\d+\)\.coins->(\[\d+\])?\.(seen|shown) = .*', BUSY),
    (r'EnclosingModelHold\(\d+\)\.model\.at\.t\.[xyz] = .*', NOT_DRAWN),
    (r'WornRocket(Carry|FallOff)\(\d+\)\.flame\.lists leads = .*', TURNS),
    (r'WornModelCarry\(\d+\)\.body\.lists leads = .*', SLOW_TURNS),
    (r'(.*\.)?(riders\[\d\]|rider->|target->)\.?parts\[(0|16)\]\.(light|shade)\[\d\] = .*', TURNS),
    (r'CoinPanelShowSmall\(\d+\)\.line\.palette = 0 .*', 'the port gives a panel its colour when it is first shown'),
]
MADE = 'not written yet'
# Counters which nobody sets at the start: the original counts on from what stood in the memory, the port from 0. The two
# must stay equally far apart as long as the task lives. (the counter, where it goes round, what is made from it)
COUNTERS = [
    (r'HauntingGhost\w+\(\d+\)\.turn', 0x2000, r'HauntingGhost\w+\(\d+\)\.sprite\.at\.[xyz]'),
    (r'RocketFan\w+\(\d+\)\.spin', 0x2000, r'RocketFan\w+\(\d+\)\.blades\.at\..*'),
    (r'WornFan\w+\(\d+\)\.turn', 0x2000, r'WornFan\w+\(\d+\)\.blades\.at\..*'),
    (r'WhirlingModel\w+\(\d+\)\.turn', 0x2000, r'WhirlingModel\w+\(\d+\)\.model\.at\.m.*'),
    (r'WheelModelRun\(\d+\)\.turn', 0x2000, r'WheelModelRun\(\d+\)\.model\.at\.m.*'),
    (r'TurningModelRun\(\d+\)\.turn', 0x2000, r'TurningModelRun\(\d+\)\.body\.at\.m.*'),
    (r'HelicopterUpdate\(\d+\)\.spin', 0x2000, r'HelicopterUpdate\(\d+\)\.rotor\.at\..*'),
    (r'LeapingSprite\w+\(\d+\)\.clock', 0x10, r'LeapingSprite\w+\(\d+\)\.sprite\.(image|palette|width|height)'),
    (r'PassingCarDrive\(\d+\)\.roll', 0x2000, r'PassingCarDrive\(\d+\)\.(axles|wheels)\[\d\]\.(at\.)?m.*'),
    (r'PathFlyerFly\(\d+\)\.roll', 0x2000, r'PathFlyerFly\(\d+\)\.model\.at\.m.*'),
    (r'ThrownThing\w+\(\d+\)\.roll', 0x2000, r'ThrownThing\w+\(\d+\)\.model\.at\.m.*'),
    (r'TumblingFlyer\w+\(\d+\)\.(pitch|turn)', 0x2000, r'TumblingFlyer\w+\(\d+\)\.body\.at\.m.*'),
    (r'SpringPost\w+\(\d+\)\.turn', 0x2000, r'SpringPost\w+\(\d+\)\.(post|top)\.at\.m.*'),
    (r'LiftGateDraw\(\d+\)\.wheel_turn', 0x2000, r'LiftGateDraw\(\d+\)\.wheel\.at\.m.*'),
    (r'LiftFlyer\w+\(\d+\)\.beat', 0x2000, r'LiftFlyer\w+\(\d+\)\.(left|right)_wing\.at\.m.*'),
    (r'FallingPicture\w+\(\d+\)\.step', 4, r'FallingPicture\w+\(\d+\)\.sprite\.frame'),
    (r'BobbingSpriteRun\(\d+\)\.angle', 0x2000, r'BobbingSpriteRun\(\d+\)\.sprite\.at\.y'),
]
FROM = 'counted on from what stood in the memory, by the same steps, and what is made from it'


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


class Flat:
    """a type (count of them in a row) as bytes to compare: which byte there is which byte here"""
    def __init__(self, L, t, count):
        self.L = L
        c, h, names, self.odd, self.points, self.names = [], [], [], [], [], []
        cs, hs = L.csize(t), L.hsize(t)
        for i in range(count):
            self.walk(t, i * cs, i * hs, '[%d]' % i if count > 1 else '', c, h, names)
        self.c, self.h, self.n = (np.array(x, np.int64) for x in (c, h, names))
        self.leaf_c = {}
        self.csize, self.hsize = cs * count, hs * count

    def walk(self, t, c, h, name, cs, hs, ns):
        k = t[0]
        if k == 'n':
            if t[2] == t[3]:
                n = len(self.names)
                self.names.append((name, c, h, t))
                for i in range(t[2]):
                    cs.append(c + t[2] - 1 - i)
                    hs.append(h + i)
                    ns.append(n)
            else:
                self.odd.append((c, h, t, name))
        elif k in 'pcF':
            self.points.append((c, h, t, name))
        elif k == 'a':
            a, b = self.L.csize(t[2]), self.L.hsize(t[2])
            for i in range(t[1] or 0):
                self.walk(t[2], c + i * a, h + i * b, '%s[%d]' % (name, i), cs, hs, ns)
        elif k == 'r':
            r = self.L.records.get(t[1])
            if r and not r[3]:
                for f, at, to, ft in r[2]:
                    if at is not None:
                        self.walk(ft, c + at, h + to, name + '.' + f, cs, hs, ns)


def value(b, kind):
    """bytes, the high one first, as a number"""
    if kind == 'f' and len(b) == 4:
        return '%g (%s)' % (struct.unpack('>f', b)[0], b.hex())
    v = int.from_bytes(b, 'big', signed=kind == 'i')
    return '%d (%X)' % (v, v & (1 << 8 * len(b)) - 1)


class Game:
    def __init__(self, program):
        self.program = program
        self.L = layouts.load(program)
        self.nat, self.code = natives(program)
        self.sorted = sorted((a, n) for n, a in self.nat.items())
        self.names = sbk2box.sym.table()
        self.regions, self.first = {}, 0
        self.flats = {}
        self.vars, self.skipped = [], []
        counts = {}
        for line in open(os.path.join(os.path.dirname(program), 'gen', 'layout.txt')):
            m = re.match(r'object \d+ (\S+) ([0-9A-F]{8}) (\d+) (\d+): (\d+) of (\d+) (\d+),', line)
            if m:
                counts[m.group(1)] = int(m.group(5))
        for name in sorted(self.L.vars):
            t, where = self.L.vars[name]
            va = self.names.va.get(name)
            if va is None or not R.in_data(va) or name not in self.nat:
                continue
            if any(re.fullmatch(p, name) for p, _ in SKIP) or where.startswith(SKIP_FILES):
                self.skipped.append(name)
                continue
            if t[0] == 'a' and not t[1]:
                t = 'a', counts.get(name, 0), t[2]
            n = self.L.hsize(t)
            if n:
                self.vars.append((name, va, t, self.region(name, n)))
        for name in ('scene_pool', 'scene_list', 'frame_counter'):
            self.region(name, self.L.hsize(self.L.vars[name][0]))

    def region(self, name, size):
        if name not in self.regions:
            self.regions[name] = self.nat[name], size, self.first
            self.first += (size + PIECE - 1) // PIECE * PIECE
        return self.regions[name][2]

    def flat(self, t, count=1):
        f = self.flats.get((t, count))
        if f is None:
            f = self.flats[t, count] = Flat(self.L, t, count)
        return f


class Run:
    def __init__(self, game, script=None, frames=0, eeprom=None, every=1):
        self.every, self.compared = every, 0
        self.g, self.L = game, game.L
        self.script = sbk2box.Script(script)
        self.frames = frames or self.script.frames or 3600
        self.box = sbk2box.Box(self.script)
        self.ram = np.frombuffer(self.box.ram, np.uint8)
        self.writer = np.frombuffer(self.box.writer, np.uint32)
        self.image = bytearray(game.first)
        self.himage = np.frombuffer(self.image, np.uint8)
        self.differs = {}                       # name: (step, retrace, theirs, ours, who)
        self.now = set()
        self.masked = {}
        self.same_as = {}                       # where a pointer leads there: where it leads here
        self.holders = {}                       # where the figure with these parts is
        self.kept = {}                          # the kind of a scene's memory, by where that is
        self.n = self.same = self.nothing = 0
        self.mask = [(re.compile(p), why) for p, why in MASK]
        self.counters = [(re.compile(p), n, re.compile(q)) for p, n, q in COUNTERS]
        self.apart = {}                         # how far apart such a counter is there and here
        self.untyped = {}
        self.slide = None
        self.history = []                       # (step, retrace, the scenes)
        self.start(script)

    # ------------------------------------------------------ the port
    def start(self, script):
        g = self.g
        self.dir = tempfile.mkdtemp(prefix='lockstep-')
        of, pipe = os.path.join(self.dir, 'of'), os.path.join(self.dir, 'state')
        run = g.nat['MainThread']
        with open(of, 'w') as f:
            for at, size, _ in g.regions.values():
                f.write('%d %d\n' % (at - run, size))
        os.mkfifo(pipe)
        env = dict(os.environ, SBK_STATELOG=pipe, SBK_STATELOG_OF=of, SBK2_TICK='30')
        env.pop('SBK_SAVEDIR', None)
        cmd = [g.program, '--headless', '--frames', str(self.frames)] + (['--script', script] if script else [])
        self.game = subprocess.Popen(cmd, env=env, stderr=subprocess.PIPE, stdout=subprocess.DEVNULL)
        self.words = []
        self.listener = threading.Thread(target=lambda: self.words.append(self.game.stderr.read().decode(errors='replace')), daemon=True)
        self.listener.start()
        self.pipe = open(pipe, 'rb', buffering=1 << 20)

    def take(self, n):
        b = self.pipe.read(n)
        if len(b) != n:
            raise EOFError
        return b

    def port_frame(self):
        """the port's next step into the image; its retrace, or None at the end"""
        try:
            retrace, n = struct.unpack('<2I', self.take(8))
            rec = np.frombuffer(self.take(n * (4 + PIECE)), np.dtype([('at', '<u4'), ('b', 'u1', PIECE)]))
            self.himage.reshape(-1, PIECE)[rec['at']] = rec['b']
            self.blocks = {}
            for _ in range(struct.unpack('<I', self.take(4))[0]):
                at, size = struct.unpack('<QI', self.take(12))
                self.blocks[at] = np.frombuffer(self.take(size), np.uint8)
        except EOFError:
            return None
        self.block_list = sorted(self.blocks)
        return retrace

    def here(self, a):
        """(bytes, offset, where the block begins) of an address of the port, or None"""
        i = bisect.bisect_right(self.block_list, a) - 1
        if i >= 0:
            b = self.block_list[i]
            if a < b + len(self.blocks[b]):
                return self.blocks[b], a - b, b
        return None

    def native(self, v):
        """a routine's name"""
        return self.g.code.get(v - self.slide, '%X' % v) if v else 'NULL'

    def native_data(self, v):
        i = bisect.bisect_right(self.g.sorted, (v - self.slide, '~')) - 1
        a, n = self.g.sorted[i]
        return '%s+%X' % (n, v - self.slide - a) if v - self.slide - a < 0x100000 else '%X' % v

    # ------------------------------------------------------ the original
    def u32(self, a):
        return int.from_bytes(self.box.ram[a & 0x3fffff:(a & 0x3fffff) + 4], 'big')

    def u(self, a, n):
        return int.from_bytes(self.box.ram[a & 0x3fffff:(a & 0x3fffff) + n], 'big')

    def original(self, v):
        return self.g.names.of(self.box.tool(v), True) if v else 'NULL'

    def heads(self):
        """the original's blocks: [(address, bytes, owner)]"""
        out, b = [], self.u32(self.g.names.va['block_first'])
        while b:
            if self.u32(b + 0xC):
                out.append((b + 0x20, self.u32(b + 0x10) - 0x20, self.u32(b + 8), b))
            b = self.u32(b + 4)
        self.head_list = out
        self.head_at = [h[0] for h in out]

    def there(self, a):
        i = bisect.bisect_right(self.head_at, a) - 1
        if i >= 0 and a < self.head_at[i] + self.head_list[i][1]:
            return self.head_list[i]
        return None

    # ------------------------------------------------------ comparing
    def note(self, name, theirs, ours, at=0, made=0, who=None):
        if name in self.now:
            return
        for p, why in self.mask:
            if p.fullmatch('%s = %s' % (name, ours)) and self.excused(why, name, theirs, at):
                self.masked.setdefault(p.pattern, [0, why])[0] += 1
                return
        for p, round_, made_from in self.counters:
            if p.fullmatch(name):
                off = (int(theirs.split()[0]) - int(ours.split()[0])) % round_
                if self.apart.setdefault((at, made), off) != off:
                    break
            elif not made_from.fullmatch(name):
                continue
            self.masked.setdefault(p.pattern, [0, FROM])[0] += 1
            return
        if made and self.box.when[at & 0x3fffff] < made:
            self.masked.setdefault(MADE, [0, 'a field nobody has set since its task began or its block was taken'])[0] += 1
            return
        self.now.add(name)
        if name not in self.differs:
            self.differs[name] = [self.n, self.box.retrace, theirs, ours, who or self.box.wrote(at), 0]
        self.differs[name][5] += 1

    def excused(self, why, name, theirs, at):
        """whether what a reason speaks of is so just now"""
        if why == NO_PART:
            return self.no_part(name, at)
        if why == NOT_DRAWN:
            return str(theirs).startswith('0 ')
        if why == SLOW_TURNS:
            return self.left_out() % 8 != 0
        return why != TURNS or self.left_out() % 2 != 0

    def left_out(self):
        """how many pictures the original has left out so far"""
        made = self.u32(self.g.names.va['frame_made'])
        steps = self.g.regions['frame_counter'][2]
        return int.from_bytes(self.image[steps:steps + 2], 'little') + PHASE - made

    def no_part(self, name, at):
        """whether the part of a figure whose place this is has no model"""
        m = re.search(r'\.at\.(?:m\[(\d)\]\[(\d)\]|t\.([xyz]))$', name)
        off = 0x14 + 4 * 'xyz'.index(m.group(3)) if m.group(3) else 6 * int(m.group(1)) + 2 * int(m.group(2))
        part = (at & 0x3fffff) - off
        if self.u32(part + 0x20) == 0:
            return True
        return '.parts[17].' in name and not self.held_shown(part - 17 * 0x3C)

    def held_shown(self, parts):
        """whether the figure with these parts shows the thing in his hand (Actor: 0x4E)"""
        a = self.holders.get(parts)
        if a is None or self.u32(a) & 0x3fffff != parts:
            for a in np.flatnonzero(np.frombuffer(self.box.ram, '>u4')[:0x100000] == (parts | 0x80000000)) * 4:
                a = int(a)
                if self.u32(a + 4) >> 24 == 0x80 and self.u32(a + 0x10) >> 24 == 0x80:
                    self.holders[parts] = a
                    break
            else:
                return True
        return self.u(a + 0x4E, 1) != 0

    def compare(self, t, count, c, hb, h, name, made=0):
        """count things of a type in a row: c an address of the original, hb and h the port's bytes and the place in them"""
        c &= 0x3fffff
        key = (c, id(hb), h, t)
        if key in self.seen:
            return
        self.seen.add(key)
        f = self.g.flat(t, count)
        if len(f.c):
            if h + int(f.hsize) > len(hb):
                self.note(name, '%d bytes' % f.csize, 'only %d of %d bytes' % (len(hb) - h, f.hsize), c)
                return
            a, b = self.ram[f.c + c], hb[f.h + h]
            if not np.array_equal(a, b):
                for i in np.unique(f.n[a != b]):
                    n, x, y, nt = f.names[i]
                    p, q = self.ram[c + x:c + x + nt[2]].tobytes(), hb[h + y:h + y + nt[3]].tobytes()[::-1]
                    self.note(name + n, value(p, nt[1]), value(q, nt[1]), c + x, made)
        for x, y, nt, n in f.odd:
            p, q = self.ram[c + x:c + x + nt[2]].tobytes(), hb[h + y:h + y + nt[3]].tobytes()[::-1]
            if nt[1] == 'f' or int.from_bytes(p, 'big', signed=nt[1] == 'i') != int.from_bytes(q, 'big', signed=nt[1] == 'i'):
                self.note(name + n, value(p, nt[1]), value(q, nt[1]), c + x, made)
        for x, y, nt, n in f.points:
            v = self.u32(c + x)
            w = int.from_bytes(hb[h + y:h + y + (4 if nt[0] == 'F' else 8)].tobytes(), 'little')
            self.pointer(nt, v, w, c + x, name + n, made)

    def pointer(self, t, v, w, at, name, made):
        if not v and not w:
            return
        if t[0] == 'F':
            first = self.same_as.setdefault(('rom', v), (w, name, self.n))
            if first[0] != w:
                self.note(name, '%06X as %s at step %d' % (v, first[1], first[2]), '%d, not %d' % (w, first[0]), at, made)
            return
        if t[0] == 'c':
            if self.original(v) != self.native(w):
                self.note(name, self.original(v), self.native(w), at, made)
            return
        if not v or not w:
            if t[1] != ('x',):                  # (a matrix is there only while it is drawn)
                self.note(name, self.original(v), 'NULL' if not w else 'something', at, made)
            return
        if t[1] == ('x',):
            return
        head, here = self.there(v), self.here(w)
        if head and not head[2]:                # a block of its own
            if here is None:
                if made and self.box.when[at] < made:
                    return
                self.note(name, 'a block', 'no block: ' + self.native_data(w), at, made)
                return
            if made and self.box.when[at] < made:
                return
            hb, h, _ = here
            made = self.box.when[(head[3] + 0x10) & 0x3fffff]
            if t[1] is None or self.L.csize(t[1]) == 0:
                self.untyped[name] = self.n
                return
            cs, hs = self.L.csize(t[1]), self.L.hsize(t[1])
            count = 1
            if v == head[0] and h == 0:         # a whole block: as many as fit
                count = max(1, min(head[1] // cs, len(hb) // hs))
            self.compare(t[1], count, v, hb, h, name + ('->' if count == 1 else ''), made)
            return
        if made and self.box.when[at] < made:
            return
        if here is not None:                    # the port has a copy of its own, or an address of the console in one
            if head and t[1] is not None and not t[2] and self.L.csize(t[1]):
                self.compare(t[1], 1, v, here[0], here[1], name + '->')
            return
        there = ('file', head[2], v - head[0]) if head else ('at', self.box.tool(v))
        if there[0] == 'at' and 0x80000000 <= v < 0x80400000 and not R.in_data(there[1]):
            return
        first = self.same_as.setdefault(there + (t,), (w, name, self.n))
        if first[0] != w:
            self.note(name + ' leads', '%s as %s at step %d' % (self.show(there), first[1], first[2]),
                      '%s, not %s' % (self.native_data(w), self.native_data(first[0])), at, made)

    @staticmethod
    def show(there):
        return '%06X+%X' % there[1:] if there[0] == 'file' else sbk2box.sym.table().of(there[1])

    def frame(self):
        g = self.g
        self.now, self.seen = set(), set()
        self.heads()
        live = self.box.segments()
        for name, va, t, base in g.vars:
            if (va >> 24) - 0x80 in live and (not R.in_image(va) or self.touched(name, va, t)):
                self.compare(t, 1, va, self.himage, base, name)
        self.scenes()

    def touched(self, name, va, t):
        """whether the original ever wrote to a variable the cartridge has a value for"""
        a = (va & 0x3fffff) >> 2
        return self.writer[a:a + (self.L.csize(t) + 3 >> 2)].any()

    def scenes(self):
        names = self.g.names.va
        a = self.u32(names['scene_list'] + 4)
        sc = self.L.records['Scene']
        tk = self.L.records['Task']
        so, to = {f[0]: f[2] for f in sc[2]}, {f[0]: f[2] for f in tk[2]}
        list_at = self.g.regions['scene_list'][2]
        base, size, off = self.g.regions['scene_pool']

        def r(b, at, n=8):
            return int.from_bytes(b[at:at + n].tobytes(), 'little')
        w = r(self.himage, list_at + so['next'])
        said, k = [], 0
        while a or w:
            if not a or not w:
                self.note('scene %d' % k, self.original(self.u32(a + 0x10)) if a else 'no more',
                          self.native(r(self.himage, off + w - self.slide - base + so['update'])) if w else 'no more')
                break
            h = off + w - self.slide - base
            f, f2 = self.original(self.u32(a + 0x10)), self.native(r(self.himage, h + so['update']))
            state = self.u(a + 0x18, 1)
            said.append(f)
            s = 'scene %d ' % k
            if f != f2:
                self.note(s + 'update', f, f2, a + 0x10)
            for n, at, bytes_ in (('state', 0x18, 1), ('priority', 0x19, 1), ('mark', 0x1A, 1), ('pool_size', 0x48, 2),
                                  ('result', 0x4A, 2), ('children', 0x4C, 2)):
                x, y = self.u(a + at, bytes_), r(self.himage, h + so[n], bytes_)
                if x != y:
                    self.note(s + f + ' ' + n, x, y, a + at)
            if self.u32(a + 0x2C):
                x = [self.u(a + 0x38 + 2 * i, 2) for i in range(8)]
                y = [r(self.himage, h + so['budget'] + 2 * i, 2) for i in range(8)]
                if x != y:
                    self.note(s + f + ' budget', x, y, a + 0x38)
            cw, hw = self.u32(a + 0x28), r(self.himage, h + so['work'])
            if state != 4 and f == f2:
                if bool(cw) != bool(hw):
                    self.note(s + f + ' work', cw, hw, a + 0x28)
                elif cw:
                    t = (self.g.L.funcs.get(f) or (None, None))[1]
                    if t and t[0] == 'p' and t[1]:
                        self.kept[cw, hw] = t
                    t = self.kept.get((cw, hw))
                    if t:
                        self.pointer(t, cw, hw, a + 0x28, s + t[1][-1].split(':')[-1], 0)
                    else:
                        self.untyped[s + f] = self.n
                if f != 'SoundSceneUpdate':         # (the sound keeps its own time)
                    self.tasks(s, self.u32(a + 0x30), r(self.himage, h + so['tasks']), to)
            a, w = self.u32(a + 4), r(self.himage, h + so['next'])
            k += 1
        if not self.history or self.history[-1][2] != said:
            self.history.append((self.n, self.box.retrace, said))

    def tasks(self, scene, a, w, to):
        k = 0
        x, y, l, m = [], [], a, w
        while l:
            x.append(l)
            l = self.u32(l + 4)

        def r(m, at, n):
            b, o, _ = self.here(m)
            return int.from_bytes(b[o + at:o + at + n].tobytes(), 'little')
        while m:
            y.append(m)
            m = r(m, to['next'], 8)
        fx = [(self.original(self.u32(i + 0x20)), self.u(i + 0xD, 1)) for i in x]
        fy = [(self.native(r(i, to['update'], 8)), r(i, to['id'], 1)) for i in y]
        if fx != fy:
            i = next((i for i, (p, q) in enumerate(zip(fx, fy)) if p != q), min(len(fx), len(fy)))
            self.note(scene + 'tasks', '%d: %s' % (len(fx), ' '.join('%s#%d' % f for f in fx[i:i + 4])),
                      '%d: %s' % (len(fy), ' '.join('%s#%d' % f for f in fy[i:i + 4])), (x[i] if i < len(x) else x[-1] if x else 0) + 0x20)
        seen = {}
        # tasks that are in one list only are left out
        i = j = 0
        while i < len(x) and j < len(y):
            if fx[i] != fy[j]:
                if fx[i] in fy[j:] and (fy[j] not in fx[i:] or fy[j:].index(fx[i]) <= fx[i:].index(fy[j])):
                    j += 1
                elif fy[j] in fx[i:]:
                    i += 1
                else:
                    i, j = i + 1, j + 1
                continue
            l, m, f = x[i], y[j], fx[i][0]
            i, j = i + 1, j + 1
            k = seen[f] = seen.get(f, -1) + 1
            name = '%s(%d)' % (f, k)
            for n, at in (('kind', 0xC), ('state', 0xE), ('priority', 0xF)):
                p, q = self.u(l + at, 1), r(m, to[n], 1)
                if p != q:
                    self.note(name + ' ' + n, p, q, l + at)
            p, q = self.original(self.u32(l + 0x24)), self.native(r(m, to['on_end'], 8))
            if p != q:
                self.note(name + ' on_end', p, q, l + 0x24)
            t = (self.g.L.funcs.get(f) or (None, None))[0]
            if t and t[0] == 'p' and t[1] and t[1][0] == 'r':
                b, o, _ = self.here(m)
                self.compare(t[1], 1, l + 0x28, b, o + to['work'], name, self.box.when[(l + 0xC) & 0x3fffff])
            elif t:
                self.untyped[name] = self.n

    def step(self):
        """one step of both; False when the run is over"""
        r = self.port_frame()
        more = self.box.frame(self.frames)
        if r is None or not more:
            self.trouble = None
            if more:
                self.trouble = 'the port ends at step %d, retrace %d, before the original' % (self.n, self.box.retrace)
            elif self.box.over != 'frames':
                self.trouble = 'the original: ' + self.box.over
            elif r is not None:
                self.trouble = 'the port goes on after the original has ended'
            return False
        if self.slide is None:                  # where the program was loaded, by a pointer both know
            at = self.g.regions['scene_list'][2] + next(f[2] for f in self.L.records['Scene'][2] if f[0] == 'next')
            v = int.from_bytes(self.image[at:at + 8], 'little')
            size = self.L.records['Scene'][1]
            self.slide = (v - self.g.regions['scene_pool'][0]) // 0x1000 * 0x1000
            assert (v - self.slide - self.g.regions['scene_pool'][0]) % size == 0
        if r != self.box.retrace:
            self.trouble = 'step %d is retrace %d in the port, %d in the original' % (self.n, r, self.box.retrace)
            return False
        self.n += 1
        self.now = set()
        if self.n % self.every == 0:
            self.compared += 1
            self.frame()
            self.same += not self.now
        return True

    def close(self):
        self.pipe.close()
        if self.game.poll() is None:
            try:
                self.game.wait(5)
            except subprocess.TimeoutExpired:
                self.game.terminate()
                self.game.wait()
        self.listener.join(5)
        for f in os.listdir(self.dir):
            os.remove(os.path.join(self.dir, f))
        os.rmdir(self.dir)
        if self.game.returncode not in (0, -13, -15):
            self.trouble = (self.trouble or '') + ' (the port came to its end with %d: %s)' % (
                self.game.returncode, (self.words or [''])[0].strip()[-400:])


def report(r, seconds, verbose=False, most=40):
    print('%d of %d steps identical%s (%.0f s)%s' % (r.same, r.compared, ', one in %d of %d' % (r.every, r.n) if r.every > 1 else '', seconds, '  ' + r.trouble if r.trouble else ''))
    kinds = {}
    for name, d in sorted(r.differs.items(), key=lambda kv: kv[1][0]):
        kinds.setdefault(name if verbose else re.sub(r'\[\d+\]|\(\d+\)', '[]', name), []).append((name, d))
    for (name, (n, retrace, theirs, ours, who, steps)), *more in list(kinds.values())[:None if verbose else most]:
        print('  step %d (retrace %d) %s: %s, here %s; %d steps; written by %s%s' % (
            n, retrace, name, theirs, ours, steps, who, ' (and %d like it)' % len(more) if more else ''))
    if len(kinds) > most and not verbose:
        print('  and %d more fields' % (len(kinds) - most))
    for p, (n, why) in r.masked.items():
        print('  not counted: %s, %d times: %s' % (p, n, why))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--game', default=GAME, help='the port\'s program, in the folder it was built to (OUT)')
    ap.add_argument('--frames', type=int, default=0, help='retraces, else what the script says')
    ap.add_argument('-v', action='store_true', help='every field that differs')
    ap.add_argument('--stop', type=int, default=0, help='stop so many steps after the first that differs')
    ap.add_argument('--every', type=int, default=1, help='compare one step in so many (all of them run)')
    ap.add_argument('--scenes', action='store_true', help='the scenes that ran, and when')
    ap.add_argument('--most', type=int, default=40)
    ap.add_argument('scripts', nargs='*')
    a = ap.parse_args()
    game = Game(a.game)
    wrong = 0
    for script in a.scripts or [None]:          # (one to a process: box.c keeps its state)
        if script != (a.scripts or [None])[-1]:
            pid = os.fork()
            if pid:
                wrong += os.waitpid(pid, 0)[1] != 0
                continue
        t = time.time()
        r = Run(game, script, a.frames, every=a.every)
        first = None
        while r.step():
            if r.now and first is None:
                first = r.n
            if r.n % 1000 == 0:
                print('step %d, %d identical, %.0f s' % (r.n, r.same, time.time() - t), file=sys.stderr, flush=True)
            if a.stop and first and r.n >= first + a.stop:
                r.trouble = 'stopped'
                break
        r.close()
        print('%s: ' % (os.path.basename(script) if script else 'nothing pressed'), end='')
        report(r, time.time() - t, a.v, a.most)
        if a.scenes:
            for n, retrace, s in r.history:
                print('  step %d (%d): %s' % (n, retrace, ' '.join(s)))
        if a.v and r.untyped:
            print('  not known what it is: ' + ', '.join(sorted(r.untyped)))
        sys.stdout.flush()
        wrong += bool(r.trouble or r.same != r.compared)
        if script != (a.scripts or [None])[-1]:
            os._exit(1 if wrong else 0)
    return 1 if wrong else 0


if __name__ == '__main__':
    sys.exit(main())
