#!/usr/bin/env python3
"""pace.py: does a second hold the same at 60 ticks as at the console's 30?

    pace.py [--game PROGRAM] [--runs N] [--own] [-v] [SCRIPT ...]     a race (race0 when none is named)
    pace.py --all [--game PROGRAM] [--runs N]                                       all nine race courses
    pace.py --screens [--game PROGRAM] [SCRIPT ...]                                 the screens (attract)
    pace.py --start [--game PROGRAM] [--runs N] [SCRIPT ...]                        the first ten seconds of every course

Runs the port against itself, SBK_TICK=30 and 60, on the same script, and prints in seconds
or per second what a player would notice, with the ratio of 60 to 30. A line that is off by
more than 2 % is marked: !! when that is more than the runs differ among themselves, ? when
it may be chance. Lines not marked are left out unless -v is given.

A race: the menus are gone through at 30 in both, and at the step before the race is set up
(RaceInit) the one goes over to 60, so both begin alike. The computer rides for all four
(--own: the script's player rides himself; he presses at fixed times, so he soon rides another
way, and only the first jumps say something). Each of the --runs has other random numbers.

Screens: the whole script at 60 against 30: how long each screen, each object and each of its
steps lasted, and how often it came. A screen that ends by the same press in both is not marked for
having begun a little sooner. Where presses are close together they soon land on other screens: use a
script that waits between them.

The state is taken at the end of each of the console's frames: at 60 after the second of its two
ticks. It is read from the port as lockstep.py does (platform/os/statelog.c).
"""
import argparse
import math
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
import layouts  # noqa: E402
from lockstep import GAME, PIECE, OBJECTS, TASKS, H_VIEWS, natives, spread  # noqa: E402
from sbkbox import Script  # noqa: E402

SRC = os.path.join(layouts.PORT, 'src')
READ = ('rider/rider_step.c', 'race/race_run.c', 'race/race_order.c', 'race/camera.c', 'object/object_list.c', 'system/game_tasks.c',
        'system/main_thread.c', 'math/random.c', 'course/snowfall.c')
UNIT = 65536.0                  # of a place
AIR = 0x200                     # Player.flags: in the air
GOAL = 0x40                     # past the goal
SCALARS = ('random_place', 'random_course_place', 'scene_signal', 'course', 'lap_count', 'rider_count', 'player_count', 'screen_dark',
           'tick_hz', 'tick_half', 'frame_counter', 'race_paused')
RIDER = ('pos.x', 'pos.y', 'pos.z', 'speed.x', 'speed.y', 'speed.z', 'ground_speed', 'heading', 'state', 'motion', 'flags', 'lap',
         'path_piece', 'place', 'coins', 'coins_earned', 'item', 'shot', 'shot_count', 'item_new', 'rider_random_place', 'by_computer',
         'character', 'board', 'friction_across', 'speed_limit', 'body_height', 'pitch', 'board_roll', 'plan', 'fan_time', 'tricks_done')
CAMERA = ('eye.x', 'eye.y', 'eye.z', 'target.x', 'target.y', 'target.z', 'pitch', 'yaw', 'mode')


class Layout:
    """where what is read lies, from the sources and the program's own symbols"""
    def __init__(self, program):
        self.program = program
        target = subprocess.run(['clang', '-dumpmachine'], capture_output=True, text=True).stdout.strip()
        side = layouts.Side([layouts.scan((os.path.join(SRC, f), False, target)) for f in READ])
        self.nat, self.code = natives(program)
        self.regions, self.first, self.fields = [], 0, []
        for v in SCALARS:
            self.one(side, v, ('',), 1)
        self.riders = self.one(side, 'riders', RIDER, 4)
        self.cameras = self.one(side, 'cameras', CAMERA, 1)
        head = side.vars['object_pool'][0]
        self.object, self.update, self.active = head[4], *(next(l[0] for l in head[5] if l[4] == n) for n in ('update', 'active'))
        self.snow = {l[4]: l[0] for l in side.funcs['SnowfallUpdate'][1][1]}
        self.pool = [self.region(self.nat['object_pool'] + i * self.object, max(self.active, self.snow['count']) + 2) for i in range(OBJECTS)]
        task = side.vars['task_pool'][0]
        at = {l[4]: l for l in task[5]}
        self.task_at = self.region(self.nat['task_pool'], TASKS * task[4])
        self.task, self.step, self.id, self.state = task[4], at['step[]'][0], at['id'][0], at['state'][0]
        self.free = self.region(self.nat['object_free_stack'], 8)
        self.states = self.region(self.nat['rider_states'], 58 * 8)
        self.files = {}
        for path in layouts.files(SRC):
            for m in re.finditer(r'^(?:static )?\w[\w ]*[ *](\w+)\([^;]*\) \{', open(path).read(), re.M):
                self.files[m.group(1)] = os.path.relpath(path, SRC)

    def region(self, at, size):
        first = self.first
        self.regions.append((at, size))
        self.first += (size + PIECE - 1) // PIECE * PIECE
        return first

    def one(self, side, name, names, count):
        d = max(side.vars[name], key=lambda d: len(d[5]))
        base = self.region(self.nat[name], d[4] * count)
        by = {p: (a, l) for l in d[5] for a, p in spread(l)}
        for i in range(count):
            for n in names:
                a, l = by[n]
                label = name if not n else '%s%d.%s' % (name[:-1], i, n)
                self.fields.append((label, base + i * d[4] + a, l[2], l[1], self.nat[name] + i * d[4] + a))
        return base


class Run:
    """one run of the port, and what was seen of it"""
    def __init__(self, layout, script, hz, start=None, seed=0, own=False, frames=0, brief=0):
        self.l, self.hz, self.start_step, self.seed, self.own = layout, hz, start, seed, own
        self.brief, self.flakes, self.blocks = brief, [], {}   # brief: only so many seconds after the start signal; and the snow with it
        self.image = bytearray(layout.first)
        self.himage = np.frombuffer(self.image, np.uint8)
        self.hv = {k: np.frombuffer(self.image, v) for k, v in H_VIEWS.items()}
        self.groups = {}
        for i, (_, at, size, _, _) in enumerate(layout.fields):
            self.groups.setdefault(size, []).append((i, at // size))
        self.groups = [(self.hv[s], np.array([a for a, _ in v]), np.array([b for _, b in v])) for s, v in self.groups.items()]
        self.place = {f[0]: (f[4], f[2]) for f in layout.fields}
        self.at = {f[0]: i for i, f in enumerate(layout.fields)}
        self.sign = np.array([f[2] if f[3] == 'i' else 0 for f in layout.fields])
        self.frames = frames or Script(script).frames or 3600
        self.times, self.rows = [], []
        self.lives, self.steps, self.open, self.tasks_now = [], [], {}, {}
        self.go(script)

    def go(self, script):
        l = self.l
        run = l.nat['GameRun']
        with tempfile.TemporaryDirectory(prefix='pace-') as d:
            of, state, poke = (os.path.join(d, n) for n in ('of', 'state', 'poke'))
            with open(of, 'w') as f:
                f.writelines('%d %d\n' % (at - run, size) for at, size in l.regions)
            os.mkfifo(state)
            os.mkfifo(poke)
            env = dict(os.environ, SBK_STATELOG=state, SBK_STATELOG_OF=of, SBK_STATELOG_SHORT='1', SBK_STATEPOKE=poke, SBK_ORIGINAL='1',
                       SBK_TICK='30' if self.hz == 30 or self.start_step else '60')
            if self.brief:
                del env['SBK_STATELOG_SHORT']
            game = subprocess.Popen([l.program, '--headless', '--frames', str(self.frames), '--script', script], env=env,
                                    stderr=subprocess.PIPE, stdout=subprocess.DEVNULL)
            words = []
            t = threading.Thread(target=lambda: words.append(game.stderr.read().decode(errors='replace')), daemon=True)
            t.start()
            with open(state, 'rb', buffering=1 << 20) as pipe, open(poke, 'wb', buffering=0) as back:
                try:
                    while True:
                        b = pipe.read(8)
                        if len(b) < 8:
                            break
                        retrace, n = struct.unpack('<2I', b)
                        rec = np.frombuffer(pipe.read(n * (4 + PIECE)), np.dtype([('at', '<u4'), ('b', 'u1', PIECE)]))
                        self.himage.reshape(-1, PIECE)[rec['at']] = rec['b']
                        for _ in range(struct.unpack('<I', pipe.read(4))[0]):
                            at, size = struct.unpack('<QI', pipe.read(12))
                            self.blocks[at] = pipe.read(size)
                        out = self.frame(retrace)
                        if out is None:
                            game.kill()
                            break
                        back.write(struct.pack('<I', len(out)) + b''.join(
                            struct.pack('<qI', self.place[name][0] - run, self.place[name][1]) + (value & (1 << 64) - 1).to_bytes(8, 'little')
                            for name, value in out))
                except BrokenPipeError:
                    pass
            game.wait()
            t.join()
            if game.returncode not in (0, -9):
                print('the port came to its end with %d: %s' % (game.returncode, words[0].strip()[-300:]))
        for slot in list(self.open):
            self.end(slot, None)
        self.rows = np.array(self.rows, np.int64).reshape(-1, len(l.fields))
        self.times = np.array(self.times)

    def names(self, pointers):
        return [self.l.code.get(int(p) - self.slide, '') if p else '' for p in pointers]

    def get(self, name):
        return int(self.row[self.at[name]])

    def end(self, slot, retrace):
        first, routine, new = self.open.pop(slot)
        self.lives.append((routine, first, retrace, new))

    def frame(self, retrace):
        """takes a tick in; what is to be changed after it, or None to stop"""
        l = self.l
        if not hasattr(self, 'slide'):
            self.slide = int(self.hv[8][l.free >> 3]) - l.nat['object_pool']
            self.started, self.raced, self.over = self.start_step is None, False, 0
            self.up = np.array([(a + l.update) >> 3 for a in l.pool])
            self.act = np.array([(a + l.active) >> 1 for a in l.pool])
            self.before = np.zeros(OBJECTS, np.uint64)
            self.state_names = self.names(self.hv[8][l.states >> 3:(l.states >> 3) + 58])
        row = np.empty(len(l.fields), np.int64)
        for view, i, a in self.groups:
            row[i] = view[a]
        for s in (1, 2, 4):
            m = (self.sign == s) & (row >= 1 << (8 * s - 1))
            row[m] -= 1 << (8 * s)
        self.row = row
        # the steps of the screens
        base = l.task_at
        live = {}
        for i in range(TASKS):
            p = int(self.hv[8][(base + i * l.task + l.step) >> 3])
            if p:
                live[i] = p
        step = ''
        now = {}
        for i, p in live.items():
            n = self.l.code.get(p - self.slide, '?')
            now[i] = n
            if self.tasks_now.get(i, (None,))[0] != n:
                if i in self.tasks_now:
                    self.steps.append((i,) + self.tasks_now[i] + (retrace,))
                self.tasks_now[i] = (n, retrace)
        for i in [i for i in self.tasks_now if i not in now]:
            self.steps.append((i,) + self.tasks_now.pop(i) + (retrace,))
        out = []
        if not self.started:
            if self.start_step in now.values():
                self.started = True
                self.t0 = retrace
                out += [('random_place', self.seed * 37 & 0xFF)]
            else:
                return out
        if self.start_step and self.hz == 60:       # in every tick: started at 30, the game holds itself to that (TickSet)
            out += [('tick_most', 60), ('tick_next', 60)]
        if self.start_step and not self.own and not self.raced and retrace > self.t0 and self.start_step not in now.values():
            self.raced = True                   # the race stands: the computer rides for the player too
            for i in range(self.get('player_count')):
                out += [('rider%d.by_computer' % i, 1), ('rider%d.friction_across' % i, 0xC0000 if self.get('rider%d.character' % i) == 5 else 0x10000)]
        # the objects
        update = np.where(self.hv[2][self.act] != 0, self.hv[8][self.up], 0)
        for slot in np.nonzero(update != self.before)[0]:
            slot = int(slot)
            new = self.before[slot] == 0
            if slot in self.open:
                self.end(slot, retrace)
            if update[slot]:
                self.open[slot] = (retrace, self.names([update[slot]])[0], bool(new))
        self.before = update
        # the console's frames
        if self.get('tick_hz') == 30 or self.get('tick_half') == 1:
            self.times.append(retrace)
            self.rows.append(row)
            if self.brief:
                self.take_snow(retrace)
        if self.brief:
            signal = self.get('scene_signal') & 1
            if signal:
                self.waited = retrace
            if hasattr(self, 'waited') and retrace - self.waited > 60 * self.brief + 10:
                return None
        if self.start_step:
            if any(self.get('rider%d.flags' % i) & GOAL for i in range(self.get('player_count'))) or 'RaceEnd' in now.values():
                self.over += 1
                if self.over > 120 * self.hz // 60:
                    return None
        return out

    def take_snow(self, retrace):
        for slot, (_, routine, _) in self.open.items():
            if routine == 'SnowfallUpdate':
                at = self.l.pool[slot]
                block = self.blocks.get(int(self.hv[8][(at + self.l.snow['flakes']) >> 3]), b'')
                count = int(self.hv[2][(at + self.l.snow['count']) >> 1])
                if len(block) >= 12 * count:
                    self.flakes.append((retrace, np.frombuffer(block, '<i4', 3 * count).reshape(-1, 3) / UNIT))

    def col(self, name):
        return self.rows[:, self.at[name]]


def layout_with(program):
    l = Layout(program)
    # (what is only changed, not read)
    for name, size in (('tick_most', 4), ('tick_next', 4)):
        l.fields.append((name, l.region(l.nat[name], 4), size, 'i', l.nat[name]))
    return l


# ---- what is told of a race
def spans(on):
    """[(from, to)] of the runs of True"""
    d = np.diff(np.concatenate(([0], on.astype(np.int8), [0])))
    return list(zip(np.nonzero(d == 1)[0], np.nonzero(d == -1)[0]))


class Table:
    """samples of many things, by name, one list for each rate"""
    def __init__(self, fixed=False):
        self.rows, self.fixed = {}, fixed          # fixed: chance has no part in it

    def add(self, hz, name, values, unit='', quantum=0.0):
        if name not in self.rows:
            self.rows[name] = ({30: [], 60: []}, unit, quantum)
        self.rows[name][0][hz].extend(np.atleast_1d(values).astype(float).tolist())

    def print(self, title, all_, few=3):
        shown = []
        for name, (v, unit, quantum) in self.rows.items():
            a, b = np.array(v[30]), np.array(v[60])
            if not len(a) or not len(b):
                if len(a) + len(b) >= few:
                    shown.append('  ?  %-46s only at %d: %d times' % (name, 30 if len(a) else 60, len(a) + len(b)))
                continue
            x, y = a.mean(), b.mean()
            se = math.sqrt(a.var(ddof=1) / len(a) + b.var(ddof=1) / len(b)) if len(a) > 1 and len(b) > 1 else 0.0
            off = abs(y - x) > 0.02 * max(abs(x), 1e-9) and abs(y - x) > quantum + 1e-9
            sure = abs(y - x) > 2.5 * se if min(len(a), len(b)) > 1 else self.fixed
            mark = '' if not off else '!!' if sure else '?'
            if mark or all_:
                shown.append('  %-2s %-46s %10.3f %10.3f %-7s x%.3f  +-%.0f%%  (%d, %d)' % (
                    mark, name, x, y, unit, y / x if x else float('inf') if y else 1, 100 * 2 * se / abs(x) if x else 0, len(a), len(b)))
        print('%s%s' % (title, '' if shown else ': all within 2 %'))
        if shown:
            print('  %-49s %10s %10s' % ('', 'at 30', 'at 60'))
            print('\n'.join(shown))
        print()


def race_facts(r):
    """{table: [(name, values, unit, quantum)]} of one run"""
    out = {k: [] for k in ('start', 'ride', 'jumps', 'states', 'motions', 'camera', 'objects', 'counts', 'laps')}
    t = r.times / 60.0
    signal = r.col('scene_signal') & 1
    waits = np.nonzero(signal)[0]
    go = waits[-1] + 1 if len(waits) else 0
    if not len(waits) or go >= len(t) - 60:
        return None
    riders = range(int(r.col('rider_count')[go]))
    end = len(t)
    out['start'].append(('from the set-up to the start signal', [t[go] - r.t0 / 60], 's', 0.034))
    seconds = t[end - 1] - t[go]
    fair = {}
    for n in riders:
        g = lambda f: r.col('rider%d.%s' % (n, f))[go:end]
        x, y, z = (g('pos.' + c) / UNIT for c in 'xyz')
        d = np.hypot(np.diff(x), np.diff(z))
        jump = d > 60                                   # set back, or carried up by the lift
        d[jump] = 0
        way = np.concatenate(([0], np.cumsum(d)))
        for s in (0.5, 1, 2, 5, 10, 20, 40):
            if s * 30 < len(way):
                out['start'].append(('rider %d: way ridden in the first %g s' % (n, s), [way[int(s * 30)]], '', 1.5 * d[max(int(s * 30) - 3, 0):int(s * 30) + 1].max()))
        air = (g('flags') & AIR) != 0
        ground = ~air[1:] & ~jump
        states = g('state')
        goal = (g('flags') & GOAL) != 0
        riding = ground & ~goal[1:]
        speed = d * 30
        if riding.sum() > 30:
            out['ride'].append(('way a second, on the ground', [speed[riding].mean()], '', 0))
            out['ride'].append(('way a second, over all', [speed[~goal[1:]].mean()], '', 0))
            out['ride'].append(('way a second, the fastest twentieth', [np.percentile(speed[riding], 95)], '', 0))
            sp = np.hypot(g('speed.x'), g('speed.z'))[1:] / UNIT
            fast = riding & (sp > 1)
            if fast.sum():
                out['ride'].append(('way a console\'s frame / his speed', [d[fast].sum() / sp[fast].sum()], '', 0))
            out['ride'].append(('his speed (Player.speed)', [sp[riding].mean()], '', 0))
            out['ride'].append(('speed limit', [g('speed_limit')[1:][riding].mean() / UNIT], '', 0))
            turn = np.abs((np.diff(g('heading')) + 2048) % 4096 - 2048)
            out['ride'].append(('turn a second, on the ground', [turn[riding & (turn < 500)].mean() * 30], '/4096', 0))
        for a, b in spans(air & ~goal):
            if b - a < 6 or a == 0 or b >= len(y) - 1:
                continue
            yy = y[a - 1:b + 1]
            if np.abs(np.diff(yy)).max() > 60 or jump[a:b].any():
                continue
            kind = 'he springs' if 'Jump' in r.state_names[states[a - 1]] or 'Jump' in r.state_names[states[a]] else 'off an edge'
            up = g('speed.y')[a:b] / UNIT * 30
            for what, v, unit in (('time in the air', (b - a) / 30, 's'), ('height over where he left the ground', yy.max() - yy[0], ''),
                                  ('length', d[a - 1:b].sum(), ''), ('speed upward, the most', up.max(), '/s'),
                                  ('fall (loss of speed, the middle one)', -np.median(np.diff(yy, 2)[1:-1]) * 900, '/s2')):
                out['jumps'].append(('%s: %s' % (kind, what), [v], unit, 0.034 if unit == 's' else 0))
        out['jumps'].append(('jumps a minute', [sum(b - a >= 6 for a, b in spans(air)) / seconds * 60], '', 0))
        for a, b in episodes(states):
            if a and b < len(states):
                name = r.state_names[states[a]] if 0 <= states[a] < 58 else '?'
                out['states'].append(('%d %s: lasts' % (states[a], name), [(b - a) / 30], 's', 0.034))
        for s in set(states.tolist()):
            out['states'].append(('%d %s: share of the race' % (s, r.state_names[s]), [100 * (states == s).mean()], '%', 0.5))
        m = g('motion')
        for a, b in episodes(m):
            if a and b < len(m):
                out['motions'].append(('motion %d: lasts' % m[a], [(b - a) / 30], 's', 0.034))
        gained = np.diff(g('coins'))
        out['counts'].append(('coins gained by a rider a minute', [gained[gained > 0].sum() / seconds * 60], '', 0))
        out['counts'].append(('shots fired by a rider a minute', [(np.diff(g('shot_count')) == -1).sum() / seconds * 60], '', 0))
        out['counts'].append(('items got by a rider a minute', [((g('item')[1:] != 0) & (np.diff(g('item')) != 0)).sum() / seconds * 60], '', 0))
        out['counts'].append(('shots got by a rider a minute', [((g('shot')[1:] != 0) & (np.diff(g('shot')) != 0)).sum() / seconds * 60], '', 0))
        dr = np.diff(g('rider_random_place')) % 256
        out['counts'].append(('random numbers drawn for a rider a second', [dr.sum() / seconds], '', 0))
        lap = g('lap')
        fair[n] = way[-1]
        at = [i + 1 for i in np.nonzero(np.diff(lap) > 0)[0]]
        for k, i in enumerate(at):
            out['laps'].append(('lap %d done after' % (k + 1), [i / 30], 's', 0.034))
        done = np.nonzero(goal)[0]
        if len(done):
            out['laps'].append(('the player\'s place through the goal after' if n == 0 else 'at the goal after', [done[0] / 30], 's', 0.034))
    places = [int(r.col('rider%d.place' % n)[-1]) for n in riders]
    names = [int(r.col('rider%d.character' % n)[-1]) for n in riders]
    for n in riders:
        out['laps'].append(('place at the end of the rider with character %d' % names[n], [places[n] + 1], '', 0))
    if len(riders) > 1:
        out['laps'].append(('way ridden, the longest less the shortest', [max(fair.values()) - min(fair.values())], '', 0))
        place = np.array([r.col('rider%d.place' % n)[go:end] for n in riders])
        out['laps'].append(('changes of place a minute', [(np.diff(place, axis=1) != 0).sum() / 2 / seconds * 60], '', 0))
    for name, f in (('random numbers a second (RandomDraw)', 'random_place'), ('random numbers for the course a second', 'random_course_place')):
        dr = np.diff(r.col(f)[go:end]) % 256
        out['counts'].append((name, [dr.sum() / seconds], '', 0))
    # the camera of the first view
    c = lambda f: r.col('camera0.' + f)[go:end]
    p = [r.col('rider0.pos.' + k)[go:end] / UNIT for k in 'xyz']
    e = [c('eye.' + k) / UNIT for k in 'xyz']
    mode = c('mode')
    for m in set(mode.tolist()):
        on = mode == m
        if on.sum() < 60:
            continue
        for a, b in [(k * 300, k * 300 + 300) for k in range(len(on) // 300)]:
            w = on[a:b]
            if w.sum() < 150:
                continue
            out['camera'].append(('mode %d: distance, level' % m, [np.hypot(e[0][a:b] - p[0][a:b], e[2][a:b] - p[2][a:b])[w].mean()], '', 0))
            out['camera'].append(('mode %d: height over the rider' % m, [(e[1][a:b] - p[1][a:b])[w].mean()], '', 0))
            out['camera'].append(('mode %d: pitch' % m, [((c('pitch')[a:b] + 2048) % 4096 - 2048)[w].mean()], '/4096', 8))
            lag = np.abs((c('yaw')[a:b] - r.col('rider0.heading')[go:end][a:b] + 1024) % 2048 - 1024)
            out['camera'].append(('mode %d: angle to the rider\'s way' % m, [lag[w].mean()], '/4096', 4))
            yaw = np.abs((np.diff(c('yaw')[a:b]) + 2048) % 4096 - 2048)
            out['camera'].append(('mode %d: turn a second' % m, [yaw[w[1:]].mean() * 30], '/4096', 0))
    # the things
    first, last = r.times[go], r.times[end - 1]
    made = {}
    for routine, a, b, new in r.lives:
        if a < first - 60:                      # (from a second before the signal: the start's own signs are among them)
            continue
        made[routine] = made.get(routine, 0) + 1
        if b is not None:
            out['objects'].append(('%s %s: lasts' % (r.l.files.get(routine, '?'), routine), [(b - a) / 60], 's', 0.034))
    for routine in {x[0] for x in r.lives}:
        out['objects'].append(('%s %s: times a minute' % (r.l.files.get(routine, '?'), routine), [made.get(routine, 0) / seconds * 60], '', 0.5 / seconds * 60))
    where, home = stands(r, go)
    return out, dict(seconds=seconds, places=places, characters=names, stands=where, home=home, ended=r.over > 0)


def stand(x, z, near=400):
    """(samples, first sample) of the longest time within so many units of where it began"""
    best = 0, 0
    for k in range(0, len(x), 15):
        if len(x) - k <= best[0]:
            break
        away = np.nonzero(np.hypot(x[k:] - x[k], z[k:] - z[k]) > near)[0]
        n = int(away[0]) if len(away) else len(x) - k
        if n > best[0]:
            best = n, k
    return best


def stands(r, go):
    """[(seconds, retrace, rider, character, lap, piece, x, z)] the longest stand of each rider before his goal; and who came in"""
    out, home = [], []
    for n in range(int(r.col('rider_count')[go])):
        g = lambda f: r.col('rider%d.%s' % (n, f))[go:]
        goal = np.nonzero(g('flags') & GOAL)[0]
        to = int(goal[0]) if len(goal) else len(r.times) - go
        if len(goal):
            home.append(n)
        if not to:
            continue
        x, z = g('pos.x')[:to] / UNIT, g('pos.z')[:to] / UNIT
        s, k = stand(x, z)
        out.append((s / 30, int(r.times[go + k]), n, int(g('character')[k]), int(g('lap')[k]), int(g('path_piece')[k]), x[k], z[k]))
    return out, home


def episodes(v):
    """[(from, to)] of the runs of one value"""
    cut = np.nonzero(np.diff(v))[0] + 1
    return list(zip([0] + cut.tolist(), cut.tolist() + [len(v)]))


TITLES = dict(start='The start, from the same moment', ride='Riding', jumps='Jumps', states='What the riders do (Player.state)',
              motions='Their movements (Player.motion)', camera='The camera', objects='The things on the course and in the air (by file and routine)',
              counts='Counts', laps='Laps and places')


def race_job(job):
    program, script, hz, seed, own, frames = job
    l = layout_with(program)
    r = Run(l, script, hz, 'RaceInit', seed, own, frames)
    if not hasattr(r, 't0'):
        return job, 'no race seen'
    rates = set(r.col('tick_hz')[np.searchsorted(r.times, r.t0 + 4):].tolist())
    if rates != {hz}:                           # (nothing told of such a run would be true)
        return job, 'NOT COUNTED: the race ran at %s ticks a second' % ' and '.join(str(v) for v in sorted(rates))
    return job, race_facts(r)


# ---- the start on every course, and the snow
def start_job(job):
    program, script, hz, seed, own, _ = job
    r = Run(layout_with(program), script, hz, 'RaceInit', seed, own, brief=11)
    signal = np.nonzero(r.col('scene_signal') & 1)[0]
    rates = set(r.col('tick_hz')[np.searchsorted(r.times, r.t0 + 4):].tolist()) if hasattr(r, 't0') else 'no race'
    if rates != {hz} or not len(signal):
        return job, None, None
    go, ways = signal[-1] + 1, {}
    for n in range(1 if own else int(r.col('rider_count')[go])):
        x, z = (r.col('rider%d.pos.%s' % (n, c))[go:] / UNIT for c in 'xz')
        d = np.hypot(np.diff(x), np.diff(z))
        ways[n] = [d[:30 * s].sum() if len(d) >= 30 * s else None for s in (1, 2, 5, 10)]
    snow = None
    if len(r.flakes) > 60:
        at = np.array([f[0] for f in r.flakes])
        f = np.array([f[1] for f in r.flakes])
        d = np.diff(f, axis=0)
        anew = d[:, :, 0] < 0                   # come in again at the other side
        fall = -np.where(d[:, :, 1] > 128, d[:, :, 1] - 256, d[:, :, 1])
        seconds = (at[-1] - at[0]) / 60
        snow = dict(flakes=f.shape[1], fall=fall[~anew].mean() * 30, drift=d[:, :, 0][~anew].mean() * 30, anew=anew.sum() / seconds)
    return job, ways, snow


def starts(a, scripts):
    from multiprocessing import get_context
    jobs = [(a.game, s, hz, seed + 1, own, 0) for s in scripts for own in (False, True) for seed in range(1 if own else a.runs) for hz in (30, 60)]
    got, snow, bad = {}, {}, 0
    with get_context('spawn').Pool(min(a.jobs, len(jobs)), maxtasksperchild=4) as pool:
        for (_, script, hz, seed, own, _), ways, flakes in pool.imap(start_job, jobs):
            name = os.path.splitext(os.path.basename(script))[0]
            if ways is None:
                print('%s at %d: no race, or not at that rate: NOT COUNTED' % (name, hz))
                bad += 1
                continue
            for n, w in ways.items():
                got.setdefault((name, 'the script\'s rider' if own else 'computer, rider %d' % n), {30: [], 60: []})[hz].append(w)
            if flakes:
                for k, v in flakes.items():
                    snow.setdefault((name, k), {30: [], 60: []})[hz].append(v)
    print('Way ridden after the start signal, at 60 to at 30: after 1, 2, 5 and 10 s (!! off by more than 2 % and by more than a frame\'s way)')
    for (name, who), v in got.items():
        cells = []
        for i, s in enumerate((1, 2, 5, 10)):
            x, y = ([w[i] for w in v[hz] if w[i] is not None] for hz in (30, 60))
            if not x or not y:
                cells.append('%24s' % '-')
                continue
            x, y = np.mean(x), np.mean(y)
            cells.append('%7.0f %7.0f x%.3f%s' % (x, y, y / x if x else 0, '!!' if abs(y - x) > max(0.02 * x, 1.5 * x / (15 * s)) else '  '))
        print('  %-8s %-20s %s' % (name, who, ' '.join(cells)))
    for (name, k), v in snow.items():
        x, y = np.mean(v[30]), np.mean(v[60])
        print('  %-8s snow: %-40s %8.2f %8.2f  x%.3f %s' % (name, dict(flakes='flakes', fall='falls, units a second', drift='drifts, units a second',
                                                              anew='flakes come in anew a second')[k], x, y, y / x, '!!' if abs(y / x - 1) > 0.02 else ''))
    return 1 if bad else 0


# ---- what is told of the screens
def screen_job(job):
    program, script, hz, frames = job
    r = Run(layout_with(program), script, hz, None, frames=frames)
    for i, (name, first) in r.tasks_now.items():
        r.steps.append((i, name, first, None))
    keep = [r.at['rider%d.%s' % (n, f)] for n in range(4) for f in ('pos.x', 'pos.y', 'pos.z', 'speed.x', 'speed.y', 'speed.z', 'heading', 'state')]
    return r.steps, [x[:3] for x in r.lives], r.times, r.rows[:, keep], r.col('tick_hz'), {f: r.l.files.get(f, '?') for f in {x[0] for x in r.lives} | {x[1] for x in r.steps}}


def screens(a, scripts):
    import difflib
    from multiprocessing import get_context
    began = time.time()
    jobs = [(a.game, s, hz, a.frames) for s in scripts for hz in (30, 60)]
    with get_context('spawn').Pool(min(a.jobs, len(jobs)), maxtasksperchild=4) as pool:
        got = list(pool.imap(screen_job, jobs))
    for s, x, y in zip(scripts, got[::2], got[1::2]):
        print('%s: the screens, each step in its turn (from, in seconds; how long)' % os.path.splitext(os.path.basename(s))[0])
        files, off, seen, last = dict(x[5], **y[5]), 0, 0, None
        for slot in sorted({k[0] for k in x[0] + y[0]}):
            p, q = ([k for k in g[0] if k[0] == slot] for g in (x, y))
            for tag, i, j, m, n in difflib.SequenceMatcher(None, [k[1] for k in p], [k[1] for k in q], False).get_opcodes():
                if tag != 'equal':
                    for k, at in [(k, 30) for k in p[i:j]] + [(k, 60) for k in q[m:n]]:
                        off += 1
                        print('  !! %-44s only at %d, from %.2f' % (files[k[1]] + ' ' + k[1], at, k[2] / 60))
                    continue
                for k, l in zip(p[i:j], q[m:n]):
                    if k[3] is None or l[3] is None:
                        continue
                    d, e = (k[3] - k[2]) / 60, (l[3] - l[2]) / 60
                    seen += 1
                    wrong = abs(d - e) > max(0.02 * d, 0.034) and abs(k[3] - l[3]) > 2     # (ended by the same press: no fault of its own)
                    off += wrong
                    if wrong or a.v:
                        print('  %-2s %-44s %8.2f %8.2f   %8.3f s %8.3f s  x%.3f' % ('!!' if wrong else '', files[k[1]] + ' ' + k[1], k[2] / 60, l[2] / 60, d, e, e / d))
                    if (y[4][np.searchsorted(y[2], l[2]):np.searchsorted(y[2], l[3])] == 30).all():      # a recording
                        u = x[3][np.searchsorted(x[2], k[2]):np.searchsorted(x[2], k[3])]
                        v = y[3][np.searchsorted(y[2], l[2]):np.searchsorted(y[2], l[3])]
                        c = min(len(u), len(v))
                        if c < 20:
                            continue
                        best = max(((u[max(-o, 0):c - max(o, 0)] == v[max(o, 0):c - max(-o, 0)]).all(axis=1).mean(), -abs(o)) for o in range(-8, 9) if c > abs(o) + 8)
                        print('  %-2s     played at 30 ticks: the riders are where they were in %.1f %% of its %d frames' % (
                            '' if best[0] > 0.99 else '!!', 100 * best[0], c))
        print('  %d steps in both, %d not as long, or in one only' % (seen, off))
        print()
        t = Table(True)
        by = [{}, {}]
        for g, lives in zip((x, y), by):
            for routine, first, to in sorted(g[1], key=lambda l: l[1]):
                lives.setdefault('%s %s' % (files[routine], routine), []).append((first, to))
        for name in sorted(set(by[0]) | set(by[1])):
            p, q = by[0].get(name, []), by[1].get(name, [])
            if len(p) == len(q):                # each beside its like
                for i, (k, l) in enumerate(zip(p, q)):
                    if k[1] is not None and l[1] is not None and abs(k[1] - l[1]) <= 2:
                        q[i] = (k[0], k[1])     # (ended by the same press)
            for hz, lives in ((30, p), (60, q)):
                if lives:
                    t.add(hz, name + ': times', [len(lives)], '', 1)
                    t.add(hz, name + ': lasts', [(to - first) / 60 for first, to in lives if to is not None], 's', 0.034)
        t.print('  the things on them, by file and routine', a.v, 1)
    print('(%.0f s)' % (time.time() - began))


def find(name):
    return name if os.path.exists(name) else os.path.join(HERE, 'scripts', name if name.endswith('.txt') else name + '.txt')


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--game', default=GAME)
    ap.add_argument('--runs', type=int, default=4, help='of each script at each rate, with other random numbers')
    ap.add_argument('--frames', type=int, default=0)
    ap.add_argument('--own', action='store_true', help='the script\'s player rides himself')
    ap.add_argument('--all', action='store_true', help='all nine race courses')
    ap.add_argument('--start', action='store_true', help='the way ridden in the first seconds on every course, and the snow')
    ap.add_argument('--screens', action='store_true', help='the whole script: its screens, not its race')
    ap.add_argument('--jobs', type=int, default=2)
    ap.add_argument('-v', action='store_true', help='all lines')
    ap.add_argument('scripts', nargs='*')
    a = ap.parse_args()
    scripts = [find(s) for s in (['race%d' % n for n in (0, 1, 2, 3, 4, 5, 6, 8, 9)] if a.all else a.scripts or [('race0', 'attract')[a.screens]])]
    if a.start:
        return starts(a, scripts if a.scripts else [find('race%d' % n) for n in (0, 1, 2, 3, 4, 5, 6, 8, 9)])
    if a.screens:
        return screens(a, scripts)
    jobs = [(a.game, s, hz, seed + 1, a.own, a.frames) for s in scripts for seed in range(a.runs) for hz in (30, 60)]
    tables = {k: Table(k == 'start') for k in TITLES}
    began, wrong, races = time.time(), 0, {}
    from multiprocessing import get_context
    with get_context('spawn').Pool(min(a.jobs, len(jobs)), maxtasksperchild=4) as pool:
        for (_, script, hz, seed, _, _), facts in pool.imap(race_job, jobs):
            name = os.path.splitext(os.path.basename(script))[0]
            if facts is None or isinstance(facts, str):
                print('%s at %d, run %d: %s' % (name, hz, seed, facts or 'the race did not begin'))
                wrong += 1
                continue
            facts, about = facts
            print('%s at %d, run %d: %.1f s; characters by place: %s' % (
                name, hz, seed, about['seconds'], ' '.join(str(about['characters'][n]) for n in sorted(range(len(about['places'])), key=lambda n: about['places'][n]))))
            sys.stdout.flush()
            races.setdefault(name, {30: [], 60: []})[hz].append((seed, about))
            for k, rows in facts.items():
                for n, v, unit, quantum in rows:
                    if k in ('start', 'laps') and len(scripts) > 1:
                        n = '%s: %s' % (name, n)
                    tables[k].add(hz, n, v, unit, quantum)
    print()
    if wrong:
        print('%d of %d runs are not counted: what follows says nothing of them' % (wrong, len(jobs)))
        if not tables['ride'].rows or any(not v[30] or not v[60] for v, _, _ in tables['ride'].rows.values()):
            return 1
    print('Does every race end, and how long does a rider stand (within 400 units of one place, before his goal)')
    for name, v in races.items():
        for hz in (30, 60):
            if not v[hz]:
                continue
            (s, at, n, who, lap, piece, x, z), seed = max(((max(b['stands']), seed) for seed, b in v[hz] if b['stands']), default=((0,) * 8, 0))
            print('  %-7s at %d: %d of %d ended, the longest took %.0f s; longest stand %5.1f s: run %d, rider %d (character %d), from retrace %d, lap %d, piece %d, at %.0f, %.0f' % (
                name, hz, sum(b['ended'] for _, b in v[hz]), len(v[hz]), max(b['seconds'] for _, b in v[hz]), s, seed, n, who, at, lap, piece, x, z))
        long = {hz: max((max(b['stands'])[0] for _, b in v[hz] if b['stands']), default=0) for hz in (30, 60)}
        if any(not b['ended'] for _, b in v[60]) or long[60] > max(1.5 * long[30], long[30] + 5):
            print('  !! %s: %s' % (name, 'a race at 60 did not end' if any(not b['ended'] for _, b in v[60]) else 'riders stand longer at 60'))
    print()
    for k, title in TITLES.items():
        tables[k].print(title, a.v)
    print('(%.0f s; ratio x: 60 to 30; +-: how far chance alone may take it; in brackets the samples at each)' % (time.time() - began))


if __name__ == '__main__':
    sys.exit(main())
