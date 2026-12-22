#!/usr/bin/env python3
"""play.py: plays the original by a plan and writes what was pressed as a script.

    python play.py [NAME ...]       record scripts/NAME.txt (all of them when none is named)
    python play.py -l               the plans

A plan (plans.py) is a generator: each yield is a frame of the game. It looks into the
original's memory to know which screen it is on and where the riders are, so it finds its
way through any menu and round any course; the script that comes out is only buttons at
their times, and is what lockstep.py gives to both.
"""
import argparse
import ctypes as C
import math
import multiprocessing
import os
import random
import re
import sys
import time

import layouts
import sbkbox

SCRIPTS = os.path.join(sbkbox.HERE, 'scripts')
RIDER = 0x60C
TIPPED, REST = 45, 0
LOOK_AHEAD = 0xC00000


class Stuck(Exception):
    pass


class Play:
    def __init__(self, name, pads=1, seed=1, notes=()):
        self.name, self.pads = name, pads
        script = sbkbox.Script()
        script.pads, script.notes = pads, list(notes)
        self.box = sbkbox.Box(script)
        self.va = self.box.names.va
        self.random = random.Random(seed)
        self.now = [(0, 0, 0)] * 4              # what each pad holds: buttons, stick
        self.given = [(0, 0, 0)] * 4
        self.lines, self.notes, self.frames, self.sets = [], [], 0, []
        self.log = []
        self.steps_seen = {}
        self.curve = None

    # ---- the memory
    def s(self, va, size=4):
        va &= 0x3fffff
        return int.from_bytes(self.box.ram[va:va + size], 'big', signed=True)

    def u(self, va, size=4):
        va &= 0x3fffff
        return int.from_bytes(self.box.ram[va:va + size], 'big')

    def var(self, name, size=4, at=0):
        return self.s(self.va[name] + at, size)

    def rider(self, n, at, size=4):
        return self.s(self.va['riders'] + n * RIDER + at, size)

    def tasks(self):
        """{id: (step, address)} of the tasks that run"""
        out, at = {}, self.u(self.va['task_list'] + 4)
        while at:
            if self.u(at + 0x16, 2) != self.paused:
                step = self.u(at + 8)
                out[self.u(at + 0x15, 1)] = (self.box.names.of(step, True) if step else '', at)
            at = self.u(at + 4)
        return out
    paused = 2

    def step(self):
        """the step of the screen that runs"""
        t = self.tasks()
        return t[max(t)][0] if t else ''

    def work(self, n):
        t = self.tasks()
        return self.s(t[max(t)][1] + 0x18 + 4 * n)

    # ---- the pads
    def hold(self, buttons='', x=0, y=0, pad=0):
        b = 0
        for w in buttons.split('+') if buttons else ():
            b |= sbkbox.Script.BITS[w]
        self.now[pad] = (b, x, y)

    def frame(self):
        at = self.box.retrace + 1
        for pad in range(self.pads):
            if self.now[pad] != self.given[pad]:
                b, x, y = self.given[pad] = self.now[pad]
                self.box.lib.box_line(pad, at, b, x, y, 0)
                self.lines.append((at, pad, b, x, y))
        for name, value in self.sets:           # (asked for after the last frame)
            var = re.match(r'\w+', name).group()
            a, size = layouts.place(self.fields.vars[var], name)
            a += self.va[var] & 0x3fffff
            self.box.ram[a:a + size] = (value & (1 << 8 * size) - 1).to_bytes(size, 'big')
            self.notes.append((self.box.retrace, None, name, value))
        self.sets = []
        if not self.box.frame():
            raise Stuck(self.box.over)
        self.frames += 1
        step = self.step()
        if not self.log or self.log[-1][1] != step:
            self.log.append((self.box.retrace, step))

    def run(self, plan):
        try:
            for _ in plan(self):
                self.frame()
        except Stuck as e:
            print('%s: stuck at retrace %d in %s: %s' % (self.name, self.box.retrace, self.step(), e))
            return False
        for pad in range(self.pads):
            self.hold(pad=pad)
        for _ in range(60):
            self.frame()
        return True

    def set(self, name, value):
        """changes a variable of the game, for what its rider would not get to; the script tells both sides to"""
        if self.fields is None:
            type(self).fields = layouts.Side([layouts.scan((os.path.join(sbkbox.R.SRC, f), True, '')) for f in ('race/race_results.c', 'race/race_run.c')])
        self.sets.append((name, value))
    fields = None

    def note(self, text):
        self.notes.append((self.box.retrace + 1, text))

    def write(self, about):
        path = os.path.join(SCRIPTS, self.name + '.txt')
        names = [(v, k) for k, v in sbkbox.Script.BITS.items()]
        rows = [(n[0], 0, '# ' + n[1]) if n[1] else (n[0], 0, '#set %d %s %d' % (n[0], n[2], n[3])) for n in self.notes]
        for at, pad, b, x, y in self.lines:
            buttons = '+'.join(k for v, k in names if b & v) or '-'
            rows.append((at, 1, '%s%d %s%s' % ('p%d ' % (pad + 1) if pad else '', at, buttons, ' %d %d' % (x, y) if x or y else '')))
        rows.sort(key=lambda r: r[:2])
        with open(path, 'w') as f:
            f.write('# %s\n# (recorded by play.py)\npads %d\nframes %d\n' % (about, self.pads, self.box.retrace))
            f.writelines('#note %d %d %d %s\n' % (n[0] + 1, n[1], n[2], n[3]) for n in self.box.script.notes)
            f.writelines(text + '\n' for _, _, text in rows)

    # ---- the pieces plans are made of
    def wait(self, frames):
        for _ in range(frames):
            yield

    def until(self, *steps, limit=3000):
        """until one of these steps runs"""
        for _ in range(limit):
            if self.step() in steps:
                return
            yield
        raise Stuck('waited for %s' % ', '.join(steps))

    def left(self, step, limit=3000):
        for _ in range(limit):
            if self.step() != step:
                return
            yield
        raise Stuck('waited for the end of ' + step)

    def tap(self, buttons, pad=0, x=0, y=0, hold=2, rest=3):
        self.hold(buttons, x, y, pad)
        yield from self.wait(hold)
        self.hold(pad=pad)
        yield from self.wait(rest)

    def leave(self, step, buttons='A', pad=0, limit=400, rest=6):
        """presses until the step is over"""
        for _ in range(limit):
            if self.step() != step:
                return
            yield from self.tap(buttons, pad, rest=rest)
        raise Stuck('cannot leave ' + step)

    def pick(self, get, want, pad=0, more='DD', less='DU', limit=60):
        """moves a cursor until it stands there"""
        for _ in range(limit):
            v = get()
            if v == want:
                return
            yield from self.tap(more if v < want else less, pad)
        raise Stuck('the cursor stands at %d and not at %d' % (get(), want))

    # ---- riding
    def ask_aim(self, n, line):
        """where the original would steer a computer rider in this place: SegmentAimFind"""
        out = (C.c_ubyte * 8)()
        more = (C.c_uint32 * 3)(0x803FF004, line, n)
        self.box.lib.box_ask(self.va['SegmentAimFind'], C.c_uint32(self.rider(n, 0x502, 2) & 0xffffffff),
                             C.c_uint32(self.rider(n, 0x1C) & 0xffffffff), C.c_uint32(self.rider(n, 0x24) & 0xffffffff),
                             C.c_uint32(0x803FF000), more, 3, C.c_uint32(0x803FF000), out, 8)
        b = bytes(out)
        return int.from_bytes(b[:4], 'big', signed=True), int.from_bytes(b[4:], 'big', signed=True)

    def stick(self, want):
        """the stick that makes the game see this much"""
        if self.curve is None:
            c = [self.s(self.va['stick_curve'] + i, 1) for i in range(46)]
            self.curve = [min(range(46), key=lambda i: abs(c[i] - v)) for v in range(46)]
        return self.curve[min(45, abs(want))] * (1 if want >= 0 else -1)

    def ride(self, n, line=None, wild=1.0):
        """one frame of rider n: down the line a computer rider would take, with jumps, tricks, shots and items on
        the way. wild: how much of that; 0 is a rider who wants to win: he jumps for the push alone"""
        if self.var('scene_signal') & 1:            # before the start: nothing counts
            self.hold(pad=n)
            self.riding[n] = dict(jump=0, stick=None, buttons='', started=False)
            return
        r = self.riding[n]
        x, z = self.ask_aim(n, n if line is None else line)
        way = -math.atan2(x - self.rider(n, 0x1C), -(z - self.rider(n, 0x24))) * 4096 / (2 * math.pi)
        turn = int(way - self.rider(n, 0x2EC, 2)) % 4096
        turn -= 4096 if turn > 2048 else 0
        if abs(turn) < 6:
            turn = 0
        want = max(-31, min(31, turn // 2))
        sx, sy = self.stick(-want), 0
        if abs(turn) > 0x60:
            sy = -self.stick(31)                    # pulled back: the sharp circle
        air = self.rider(n, 0x2FC) & 0x200
        buttons = []
        if not r['started']:                        # a jump in the first frames pushes far ahead
            r['started'], r['jump'] = True, 1
        if r['jump'] > 0:
            r['jump'] -= 1
            buttons.append('A')
            if r['jump'] == 0:
                buttons.pop()
        elif air:
            if r['stick'] is None and self.random.random() < 0.08 * wild:
                r['stick'] = (self.random.choice((-45, 0, 45)), self.random.choice((-45, 0, 45)))
                r['buttons'] = self.random.choice(('CU', 'CD', 'CL', 'CR', 'A', 'CU+CR', ''))
            if r['stick']:
                sx, sy = r['stick']
                if r['buttons']:
                    buttons.append(r['buttons'])
        else:
            r['stick'] = None
            slow = abs(self.rider(n, 0x29C)) < 0x8000
            r['slow'] = r.get('slow', 0) + 1 if slow else 0
            if r['slow'] > 90:                      # stands before something: hop
                r['jump'], r['slow'] = 8, 0
            elif not wild and abs(turn) < 0x20 and self.random.random() < self.springs and self.rider(n, 0x29C) > 0xA0000:
                r['jump'] = 67
            elif self.random.random() < 0.02 * wild and abs(turn) < 0x100:
                r['jump'] = self.random.choice((8, 30, 66, 66, 66))
            elif self.random.random() < 0.006 * wild:
                r['spin'] = 8                       # the stick once around: a trick on the next jump
        if r.get('spin'):
            r['spin'] -= 1
            a = r['spin'] * math.pi / 4
            sx, sy = int(45 * math.sin(a)), int(45 * math.cos(a))
        if self.random.random() < (0.05 * wild or self.eager) and self.frames & 1:
            buttons.append('Z')
        if self.random.random() < (0.03 * wild or self.eager) and self.frames & 1:
            buttons.append('B')
        self.hold('+'.join(buttons), sx, sy, n)

    def race(self, wild=1.0, during=None, line=None, limit=30000):
        """from the choice of a course to the end of the race's own screens. during(play): called for each frame of
        the race, True when it has set the pads itself"""
        self.riding = [dict(jump=0, stick=None, buttons='', started=False) for _ in range(4)]
        self.at_race = 0
        for _ in range(limit):
            step = self.step()
            if step in ('RaceRun', 'RaceWaitStart'):
                break
            yield
        else:
            raise Stuck('no race')
        for _ in range(limit):
            step = self.step()
            if step == 'RaceRun' or step == 'RaceWaitStart':
                self.at_race += step == 'RaceRun'
                if not (during and during(self)):
                    for n in range(self.players()):
                        self.ride(n, line, wild)
            else:
                break
            yield
        else:
            raise Stuck('the race does not end: %s' % [(self.rider(n, 0x502, 2), self.rider(n, 0x508, 1)) for n in range(4)])
        self.placed = [self.rider(n, 0x509, 1) for n in range(4)]
        self.said('race on course %d over at %d: places %s, lap %d, coins %d' % (
            self.var('course', 2), self.box.retrace, self.placed, self.rider(0, 0x508, 1), self.rider(0, 0x568)))
        for n in range(self.pads):
            self.hold(pad=n)

    def said(self, text):
        if self.loud:
            print('  %s: %s' % (self.name, text))
        self.note(text)
    loud = True
    springs = 0.0                       # how often he jumps for the push
    eager = 0.03                        # how soon a rider who wants to win fires

    def players(self):
        return self.var('player_count', 1)

    # ---- the menus, from one to the next
    def to_title(self):
        """from the start: the opening left with START"""
        yield from self.until('DemoSceneRun')
        yield from self.wait(30)
        yield from self.leave('DemoSceneRun', 'START')
        yield from self.until('TitleRun')
        while self.work(0):
            yield
        yield from self.wait(10)

    def title(self, line):
        yield from self.pick(lambda: self.work(1), line)
        yield from self.leave('TitleRun', 'A')

    CODE = 'DOWN UP DD DU CD CU L R Z DL CR UP B DR CL START'

    def title_code(self):
        """the title's own code: a new game then has every course, board and rider"""
        for w in self.CODE.split():
            if w in ('UP', 'DOWN'):
                yield from self.tap('', y=80 if w == 'UP' else -80)
            else:
                yield from self.tap(w)

    def new_game(self, players=1, answers=None):
        """the title's first line, how many play, and what the Controller Paks say (there is none on them)"""
        if self.step() == 'TitleRun':
            yield from self.title(0)
        yield from self.until('PlayerCountRun')
        while self.work(1) != 1:
            yield from self.tap('A', rest=8)
            if self.step() != 'PlayerCountRun':
                raise Stuck('players not chosen')
        yield from self.pick(lambda: self.var('player_count', 1), players)
        yield from self.leave('PlayerCountRun', 'A')
        for _ in range(300):
            if self.step() == 'RiderSelectRun':
                break
            for n in range(players):
                if self.step() == 'PakScreenRun' or n == 0:
                    yield from self.tap('A', n, rest=2)
            if self.step() == 'RumbleScreenRun' and self.s(self.va['rumble_order'], 1) == 9:
                yield from self.pick(lambda: self.rumble_choice(), 0)
            yield from self.wait(6)
        yield from self.until('RiderSelectRun')

    def rumble_choice(self):
        return 0

    def riders_pick(self, characters):
        """one rider for each player, by name"""
        for _ in range(400):
            step = self.step()
            if step not in ('RiderSelectRun', 'RiderSelectConfirm'):
                return
            if step == 'RiderSelectConfirm':
                yield from self.tap('A', rest=10)
                continue
            for n, want in enumerate(characters):
                at = self.rider(n, 0x5, 1)
                if self.rider(n, 0x8, 1) == 0:
                    if at != want and self.random.random() < 0.95:
                        yield from self.tap('DR' if at < want else 'DL', n)
                    else:
                        yield from self.tap('A', n)
            if self.step() == 'RiderSelectRun':
                yield from self.tap('A', rest=4) if self.rider(0, 0x5, 1) == characters[0] or self.rider(0, 0x8, 1) else self.wait(1)
            yield from self.wait(4)
        raise Stuck('riders %s of %s' % ([self.rider(n, 5, 1) for n in range(4)], characters))

    def mode(self, which):
        """what to play: 0 a race, 1 a skill game, 2 time trial, 3 the shop, 4 to save and leave"""
        yield from self.until('GameSelectRun')
        yield from self.wait(5)
        for _ in range(100):
            if self.step() != 'GameSelectRun':
                return
            at = self.var('menu_mode', 1)
            if at != which:
                yield from self.tap('DD' if at < which else 'DU')
            else:
                yield from self.tap('A', rest=5)
        raise Stuck('mode %d' % which)

    def course(self, which):
        """a course by its number"""
        yield from self.until('CourseSelectRun')
        for _ in range(300):
            step = self.step()
            if step == 'CourseSelectConfirm':
                if self.var('menu_question_step', 2) in (3, 4):
                    yield from self.pick(lambda: self.var('menu_question_step', 2), 3)
                yield from self.tap('A', rest=10)
                continue
            if step != 'CourseSelectRun':
                return
            place, courses = self.var('course', 2), self.u(self.va['course_list'])
            row = []
            while self.s(courses + 2 * len(row), 2) != -1:
                row.append(self.s(courses + 2 * len(row), 2))
            if which not in row:
                raise Stuck('course %d is not on the list: %s' % (which, row))
            if self.rider(0, 0x8, 1) == 0 and self.var('choice_blink', 1) == 0:
                if place != row.index(which):
                    yield from self.tap('DD' if place < row.index(which) else 'DU')
                    continue
                yield from self.tap('A', rest=4)
            yield from self.wait(2)
        raise Stuck('course %d: %s' % (which, self.step()))

    def boards(self, kinds=(0, 0, 0, 0), levels=(0, 0, 0, 0)):
        """a board for each player: its column and its level"""
        yield from self.until('BoardSelectRun')
        yield from self.wait(20)
        for _ in range(400):
            if self.step() != 'BoardSelectRun':
                return
            for n in range(self.players()):
                q, stage = self.s(self.va['menu_question_step'] + 2 * n, 2), self.rider(n, 0x8, 1)
                if q == 0 and stage == 0:
                    at = self.s(self.va['menu_places'] + n, 1)
                    if at != kinds[n]:
                        yield from self.tap('DD' if at < kinds[n] else 'DU', n)
                    else:
                        yield from self.tap('A', n)
                elif 2 <= q < 5 and stage != 2:
                    if q - 2 < levels[n] and self.random.random() < 0.9:
                        yield from self.tap('DD', n)
                    else:
                        yield from self.tap('A', n)
            yield from self.wait(4)
        raise Stuck('boards: %s' % [(self.s(self.va['menu_question_step'] + 2 * n, 2), self.rider(n, 8, 1)) for n in range(4)])

    def mash(self, frames, buttons, every, pads=1):
        """presses one of these now and then"""
        for i in range(frames):
            for n in range(pads):
                if i % every == 0:
                    self.hold(self.random.choice(buttons), pad=n)
                elif i % every == every // 2:
                    self.hold(pad=n)
            yield

    def lessons(self, wild, limit=14000):
        """the lessons that are ridden, one after the other, each gone on from"""
        self.riding = [dict(jump=0, stick=None, buttons='', started=False) for _ in range(4)]
        for i in range(limit):
            step = self.step()
            if step == 'LessonTryRun':
                self.ride(0, wild=wild)
            elif step == 'TitleRun':
                return
            elif i % 12 == 0:
                self.hold('A')
            elif i % 12 == 2:
                self.hold()
            yield
        raise Stuck('the lessons do not end')

    def after(self, *goals, limit=6000, press='A', every=12):
        """through whatever follows, pressing A now and then, to one of these steps"""
        for i in range(limit):
            if self.step() in goals:
                return
            if i % every == 0:
                self.hold(press)
            elif i % every == 2:
                self.hold()
            yield
        raise Stuck('%s never came' % ', '.join(goals))


def record(name):
    import plans
    about, pads, plan = plans.PLANS[name]
    t = time.time()
    play = Play(name, pads, plans.seed(name), getattr(plan, 'notes', ()))
    ok = play.run(plan)
    play.write(about)
    print('%-20s %6d retraces, %d lines, %.0f s%s' % (name, play.box.retrace, len(play.lines), time.time() - t, '' if ok else ': NOT TO THE END'))
    sys.stdout.flush()
    return ok


def main():
    import plans
    ap = argparse.ArgumentParser()
    ap.add_argument('names', nargs='*')
    ap.add_argument('-l', action='store_true')
    ap.add_argument('--jobs', type=int, default=6)
    a = ap.parse_args()
    if a.l:
        for name, (about, pads, _) in plans.PLANS.items():
            print('%-20s %s' % (name, about))
        return 0
    with multiprocessing.Pool(a.jobs, maxtasksperchild=1) as pool:     # (one box to a process)
        return 0 if all(pool.map(record, a.names or list(plans.PLANS), chunksize=1)) else 1


if __name__ == '__main__':
    sys.exit(main())
