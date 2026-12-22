#!/usr/bin/env python3
"""play.py: plays the original by a plan and writes what was pressed as a script.

    python play.py [NAME ...]       record NAME.txt (all of them when none is named)
    python play.py -l               the plans

A plan (plans.py) is a generator: each yield is a step of the game. It looks into the
original's memory to know which scene runs and where the riders are, so it finds its way
through any menu and round any course; the script that comes out is only buttons at their
times, and is what lockstep.py gives to both. The scripts go to build/native/sbk2/notes/box/scripts.
"""
import argparse
import ctypes as C
import math
import multiprocessing
import os
import random
import sys
import time

import sbk2box

SCRIPTS = os.path.join(sbk2box.OUT, 'scripts')
RIDER = 0xBE8                   # the size of a rider's record
FULL_TURN = 0x2000
RACE = ('RaceSceneRun', 'RaceSceneStart')
TRICKS = ('CU', 'CD', 'CL', 'CR')


class Stuck(Exception):
    pass


class Play:
    def __init__(self, name, pads=1, seed=1):
        self.name, self.pads = name, pads
        script = sbk2box.Script()
        script.pads = pads
        self.box = sbk2box.Box(script)
        self.va = self.box.names.va
        self.random = random.Random(seed)
        self.now = [(0, 0, 0)] * 4              # what each pad holds: buttons, stick
        self.given = [(0, 0, 0)] * 4
        self.lines, self.notes, self.log = [], [], []
        self.steps = 0
        self.sticks = [min(range(81), key=lambda raw: abs(self.seen(raw) - v)) for v in range(32)]

    @staticmethod
    def seen(raw):
        """what the game makes of a stick this far over"""
        return 0 if raw < 8 else min(raw - 7, 55) * 30 // 55 + 1

    # ---- the memory
    def s(self, va, size=4):
        va &= 0x3fffff
        return int.from_bytes(self.box.ram[va:va + size], 'big', signed=True)

    def u(self, va, size=4):
        va &= 0x3fffff
        return int.from_bytes(self.box.ram[va:va + size], 'big')

    def var(self, name, size=4, at=0):
        return self.s(self.va[name] + at, size)

    def scenes(self):
        """{what a scene does now: the scene}, the last made first"""
        out, at = {}, self.u(self.va['scene_list'] + 4)
        while at:
            update = self.u(at + 0x10)
            out.setdefault(self.box.names.of(self.box.tool(update), True) if update else '', at)
            at = self.u(at + 4)
        return out

    def work(self, *steps):
        """the memory of the scene that does one of these, or 0"""
        s = self.scenes()
        return next((self.u(s[n] + 0x28) for n in steps if n in s), 0)

    # ---- the pads
    def hold(self, buttons='', x=0, y=0, pad=0):
        b = 0
        for w in buttons.split('+') if buttons else ():
            b |= sbk2box.Script.BITS[w]
        self.now[pad] = (b, x, y)

    def free(self):
        for pad in range(self.pads):
            self.hold(pad=pad)

    def step(self):
        at = self.box.retrace + 4               # (the pads for the next step are read already)
        for pad in range(self.pads):
            if self.now[pad] != self.given[pad]:
                b, x, y = self.given[pad] = self.now[pad]
                self.box.lib.box_line(pad, at, b, x, y, 0)
                self.lines.append((at, pad, b, x, y))
        if not self.box.frame():
            raise Stuck(self.box.over)
        self.steps += 1
        doing = [s for s in self.scenes() if s != 'SoundSceneUpdate']
        if not self.log or self.log[-1][1] != doing:
            self.log.append((self.box.retrace, doing))

    def run(self, plan):
        ok = True
        try:
            for _ in plan(self):
                self.step()
        except Stuck as e:
            print('%s: stuck at retrace %d in %s: %s' % (self.name, self.box.retrace, ' '.join(self.scenes()), e))
            ok = False
        try:
            self.free()
            for _ in range(60):
                self.step()
        except Stuck:
            ok = False
        return ok

    def note(self, text):
        self.notes.append((self.box.retrace, text))
        print('  %s: %d: %s' % (self.name, self.box.retrace, text), flush=True)

    def write(self, about):
        os.makedirs(SCRIPTS, exist_ok=True)
        names = [(v, k) for k, v in sbk2box.Script.BITS.items()]
        rows = [(at, 0, '# ' + text) for at, text in self.notes]
        for at, pad, b, x, y in self.lines:
            buttons = '+'.join(k for v, k in names if b & v) or '-'
            rows.append((at, 1, '%s%d %s%s' % ('p%d ' % (pad + 1) if pad else '', at, buttons, ' %d %d' % (x, y) if x or y else '')))
        rows.sort(key=lambda r: r[:2])
        with open(os.path.join(SCRIPTS, self.name + '.txt'), 'w') as f:
            f.write('# %s\n# (recorded by play.py)\npads %d\nframes %d\n' % (about, self.pads, self.box.retrace))
            f.writelines(text + '\n' for _, _, text in rows)

    # ---- the pieces plans are made of
    def wait(self, steps):
        for _ in range(steps):
            yield

    def until(self, *steps, limit=3000):
        for _ in range(limit):
            if any(s in steps for s in self.scenes()):
                return
            yield
        raise Stuck('waited for ' + ', '.join(steps))

    def tap(self, buttons='', pad=0, x=0, y=0, hold=2, rest=3):
        self.hold(buttons, x, y, pad)
        yield from self.wait(hold)
        self.hold(pad=pad)
        yield from self.wait(rest)

    def to_title(self):
        """from the start: the intro left with START"""
        yield from self.until('RaceSceneRun')
        yield from self.wait(30)
        yield from self.tap('START')
        yield from self.until('TitleMenuUpdate')
        yield from self.wait(10)

    def title_code(self):
        """the title's own code that opens everything in the saved game; it leaves the story's page open"""
        for w in 'Z B CU DD LEFT RIGHT DU R Z A'.split():
            if w in ('LEFT', 'RIGHT'):
                yield from self.tap(x=80 if w == 'RIGHT' else -80)
            else:
                yield from self.tap(w)

    # ---- the menus: what each scene wants pressed. A press is (pad, buttons, stick x, stick y)
    def press_course(self, w):
        """the course wanted, for one lap"""
        state = self.u(w + 0xB2F, 1)
        if state == 0:
            row = [self.u(w + 0xB33 + i, 1) for i in range(self.u(w + 0xB43, 1))]
            if self.course not in row:
                raise Stuck('course %d is not on the list: %s' % (self.course, row))
            at, to = self.u(w + 0xB2C, 1), row.index(self.course)
            if at != to:
                return [(0, 'DD' if at < to else 'DU')]
        elif state == 1:                        # (the pictures turn over)
            return []
        elif state == 3 and self.u(w + 0xB46, 1) != 1:
            return [(0, 'DL')]
        return [(0, 'A')]

    def press_count(self, w):
        if self.u(w + 0x1E6, 1) == 0 and self.u(w + 0x1E2, 2) != self.players - 1:
            return [(0, 'DR' if self.u(w + 0x1E2, 2) < self.players - 1 else 'DL')]
        return [(0, 'A')]

    def press_slots(self, w):
        """nothing while the cartridge's memory is read or written: the original does not look at the pads then"""
        return [] if self.u(w + 0xAC6, 2) in (20, 21, 24, 40, 41) or self.var("pads_command_running", 1) else [(0, 'A')]

    def press_any(self, w):
        """each player looks round a little before he takes one"""
        out = []
        for pad in range(self.pads):
            look = self.random.random() < 0.3
            out.append((pad, self.random.choice(('DR', 'DR', 'DL', 'DU', 'DD')) if look else 'A'))
        return out

    def press_plain(self, w):
        return [(pad, 'A') for pad in range(self.pads)]

    PRESS = {'SaveSlotsUpdate': press_slots, 'CourseSelectUpdate': press_course, 'PlayerCountChoose': press_count, 'RiderChoiceUpdate': press_any, 'RiderSelectUpdate': press_any}

    def through(self, *goals, every=8, limit=9000, town=None):
        """through whatever follows, a press now and then, to one of these. town: what to do there (a door, or 'out')"""
        before = None
        for _ in range(limit):
            scenes = self.scenes()
            if any(s in goals for s in scenes):
                self.free()
                return
            if list(scenes) != before:          # (a scene may begin by asking the cartridge's memory)
                before = list(scenes)
                yield from self.wait(4)
                continue
            if 'TownUpdate' in scenes and town is not None:
                yield from self.walk(town)
                yield
                continue
            press = next((self.PRESS[s](self, self.u(at + 0x28)) for s, at in scenes.items() if s in self.PRESS), None)
            for pad, buttons in self.press_plain(0) if press is None else press:
                self.hold(buttons, pad=pad)
            yield from self.wait(2)
            self.free()
            yield from self.wait(every - 2)
        raise Stuck('%s never came' % ', '.join(goals))
    course, players = 0, 1

    # ---- the town
    def walk(self, to, limit=4000):
        """to a door (0 to 9) and in, or 'out' at one end"""
        places = self.va['town_door_places']
        for n in range(limit):
            w = self.work('TownUpdate')
            if not w:
                self.free()
                return
            x, z = self.s(w + 0x3EC) / 65536, self.s(w + 0x3F0) / 65536
            if to != 'out' and self.u(w + 0x424, 1) and self.u(w + 0x425, 1) == to:
                yield from self.tap('A', rest=4)
                continue
            r = math.hypot(x, z) or 1
            at_door = self.u(w + 0x424, 1)
            if to == 'out':
                go_x, go_z = z / r, -x / r
                in_out = 80 - r         # on round the ring, near its outer edge
            else:
                if to < 6:
                    tx, tz = self.s(places + 4 * to, 2), self.s(places + 4 * to + 2, 2)
                else:                           # no door: a stretch of the ring, looked at from its middle
                    end, start = (self.s(self.va['town_door_ranges'] + 4 * to + i, 2) for i in (0, 2))
                    a, far = -(end + start) / 2 * 2 * math.pi / FULL_TURN, 0x54 if to == 8 else 0x7C
                    tx, tz = far * math.sin(a), -far * math.cos(a)
                go_x, go_z = tx - x, tz - z
                in_out = (go_x * x + go_z * z) / r
            across = (go_x * z - go_z * x) / r
            sx = 0 if to != 'out' and abs(across) < 4 else -80 if across > 0 else 80
            sy = 0 if abs(in_out) < 4 and sx else 80 if in_out > 0 or not sx else -80
            if n % 150 > 135:               # somebody or something stands there
                sx, sy = self.random.choice(((80, 80), (-80, 80), (80, -80), (-80, -80)))
            self.hold('A' if n % 30 == 28 and not at_door else '', sx, sy)
            yield
        raise Stuck('does not get to %s in the town' % to)

    # ---- riding
    def rider(self, n, at, size=4):
        return self.s(self.riders + n * RIDER + at, size)

    def aim(self, n):
        """where the original would steer a computer's rider in this place: ComputerAim"""
        ram, p = self.box.ram, self.riders + n * RIDER
        ways = next((self.rider(i, 0x28) for i in range(1, 4) if self.rider(i, 0x28)), 0) if self.computers else 0
        put = [(self.va['scene_now'] & 0x3fffff, self.race_scene), ((p & 0x3fffff) + 0x28, ways & 0xffffffff)]
        kept = [bytes(ram[a:a + 4]) for a, _ in put]
        for a, v in put:
            ram[a:a + 4] = v.to_bytes(4, 'big')
        out, none = (C.c_ubyte * 12)(), (C.c_uint32 * 1)()
        self.box.lib.box_ask(C.c_uint32(sbk2box.R.real(self.va['ComputerAim'])), C.c_uint32(p), 0, 0, 0, none, 0, C.c_uint32(p + 0xA7C), out, 12)
        for (a, _), v in zip(put, kept):
            ram[a:a + 4] = v
        b = bytes(out)
        return int.from_bytes(b[:4], 'big', signed=True), int.from_bytes(b[8:], 'big', signed=True)

    def ride(self, n, wild):
        """one step of rider n: along a computer rider's lane, with jumps, tricks and what he holds on the way"""
        r, rnd = self.riding[n], self.random.random
        x, z = self.aim(n)
        dx, dz = self.rider(n, 0x434) - x, self.rider(n, 0x43C) - z
        way = -math.atan2(dx, -dz) * FULL_TURN / (2 * math.pi)
        turn = int(way - self.rider(n, 0xA94, 2)) % FULL_TURN
        turn -= FULL_TURN if turn > FULL_TURN // 2 else 0
        steer = max(-700, min(700, turn >> 1))
        size = min(7, abs(steer) // 50)
        sx = self.sticks[min(31, 4 * size + 1) if size else 0] * (-1 if steer > 0 else 1)
        sy = -80 if abs(steer) > 350 else 0
        buttons = []
        speed = math.hypot(self.rider(n, 0x44C), self.rider(n, 0x454))
        r['slow'] = r['slow'] + 1 if speed < 0x18000 else 0
        if r['jump'] > 0:                           # gathers strength, and lets go with a trick at the end
            r['jump'] -= 1
            buttons.append('A')
            if r['jump'] == 0 and rnd() < 0.7:
                r['trick'] = (self.random.choice((-80, 0, 80)), self.random.choice((-80, 0, 80)), self.random.choice(TRICKS + ('',)))
        elif r['trick'] and r['air'] < 40:
            r['air'] += 1
            sx, sy = r['trick'][:2]
            if r['trick'][2]:
                buttons.append(r['trick'][2])
        else:
            r['trick'], r['air'] = None, 0
            if r['slow'] > 45:
                r['jump'], r['slow'] = 8, 0
            elif rnd() < 0.02 * wild and abs(turn) < 0x200:
                r['jump'] = self.random.choice((4, 12, 25, 40))
        if self.steps & 1:
            if rnd() < 0.06 * wild:
                buttons.append('Z')
            if rnd() < 0.05 * wild:
                buttons.append('B')
            if rnd() < 0.01 * wild:
                buttons.append(self.random.choice(TRICKS))
        self.hold('+'.join(buttons), sx, sy, n)

    def race(self, wild=1.0, limit=26000, pause=0):
        """from the race's load to the end of its own scene. pause: START pressed after so many steps, and again"""
        self.riding = [dict(jump=0, slow=0, trick=None, air=0) for _ in range(4)]
        run = 0
        for _ in range(limit):
            s = self.scenes()
            at = next((s[k] for k in RACE if k in s), 0)
            if not at:
                if run:
                    break
                yield
                continue
            race = self.u(at + 0x28)
            self.race_scene, self.riders = at, self.u(race + 0x10)
            human, riders = self.u(race + 0x5F, 1), self.u(race + 0x5E, 1)
            self.computers = riders > human
            if 'RaceSceneRun' in s:
                run += 1
                if pause and run in (pause, pause + 40):
                    self.free()
                    yield from self.tap('START')
                    continue
                if self.u(race + 0x78, 1) or self.u(race + 0x76, 1):    # a lesson's text, or the pause
                    self.hold('A' if run % 12 < 2 else '')
                else:
                    for n in range(human):
                        self.ride(n, wild)
            yield
        else:
            raise Stuck('the race does not end: cells and laps %s' % [(self.rider(n, 0xB94, 2), self.rider(n, 0xBC5, 1)) for n in range(human)])
        self.free()
        self.note('race on course %d ended after %d steps: places %s' % (self.u(race + 0x5C, 1), run, [self.rider(n, 0xBC4, 1) for n in range(riders)]))


def record(name):
    import plans
    about, pads, plan = plans.PLANS[name]
    t = time.time()
    play = Play(name, pads, plans.seed(name))
    ok = play.run(plan)
    play.write(about)
    print('%-20s %6d retraces, %d lines, %.0f s%s' % (name, play.box.retrace, len(play.lines), time.time() - t, '' if ok else ': NOT TO THE END'))
    if not ok:
        for at, doing in play.log[-12:]:
            print('    %d: %s' % (at, ' '.join(doing)))
    sys.stdout.flush()
    return ok


def main():
    import plans
    ap = argparse.ArgumentParser()
    ap.add_argument('names', nargs='*')
    ap.add_argument('-l', action='store_true')
    ap.add_argument('--jobs', type=int, default=3)
    a = ap.parse_args()
    if a.l:
        for name, (about, pads, _) in plans.PLANS.items():
            print('%-20s %s' % (name, about))
        return 0
    with multiprocessing.Pool(a.jobs, maxtasksperchild=1) as pool:     # (one box to a process)
        return 0 if all(pool.map(record, a.names or list(plans.PLANS), chunksize=1)) else 1


if __name__ == '__main__':
    sys.exit(main())
