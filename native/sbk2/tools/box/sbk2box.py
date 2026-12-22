#!/usr/bin/env python3
"""sbk2box.py: the original ROM's run, a step at a time (box.c does the work).

    python sbk2box.py [--script FILE] [--frames N]      run it, and say how it went

The scripts are the port's (platform/os/si.c), their times in retraces, counted as the
port counts them: the first is 1. A step is every second retrace.
"""
import argparse
import bisect
import csv
import ctypes as C
import os
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(HERE))))
sys.path[:0] = [os.path.join(ROOT, 'tools', 'sbk2')]
import first  # noqa: E402
import rom as R  # noqa: E402

sym = first.module('sym')
OUT = os.path.join(ROOT, 'build', 'native', 'sbk2', 'notes', 'box')
RDRAM = 0x400000
SEGMENTS = 22


class Script:
    """The port's scripts: [pN] RETRACE BUTTONS [X Y]; pads N; frames N."""
    BITS = dict(A=0x8000, B=0x4000, Z=0x2000, START=0x1000, DU=0x800, DD=0x400, DL=0x200, DR=0x100, L=0x20, R=0x10,
                CU=8, CD=4, CL=2, CR=1)

    def __init__(self, path=None):
        self.lines, self.pads, self.frames = [], 0, 0
        for text in open(path) if path else ():
            w = text.split('#')[0].split()
            if not w:
                continue
            if w[0] == 'frames':
                self.frames = self.frames or int(w[1])
            elif w[0] == 'pads':
                self.pads = int(w[1])
            else:
                n = 0
                if w[0][0] in 'pP':
                    n, w = int(w[0][1:]) - 1, w[1:]
                names = [] if w[1] == '-' else w[1].upper().split('+')
                x, y = (max(-80, min(80, int(v))) for v in w[2:4]) if len(w) > 2 else (0, 0)
                self.lines.append((n, int(w[0]), sum(self.BITS[b] for b in names if b != 'OUT'), x, y, 'OUT' in names))
        if not self.pads:
            self.pads = max([line[0] + 1 for line in self.lines] + [0])


def library():
    """box.c, built when it has changed"""
    os.makedirs(OUT, exist_ok=True)
    src, lib = os.path.join(HERE, 'box.c'), os.path.join(OUT, 'box.dylib' if sys.platform == 'darwin' else 'box.so')
    if not os.path.exists(lib) or os.path.getmtime(lib) < os.path.getmtime(src):
        new = '%s.%d' % (lib, os.getpid())
        subprocess.check_call([os.environ.get('HOSTCC', 'clang'), '-O2', '-g', '-shared', '-fPIC', '-fwrapv', '-ffp-contract=off',
                               '-fno-strict-aliasing', '-w', '-o', new, src, '-lm'])
        os.rename(new, lib)
    return C.CDLL(lib)


class Box:
    """one to a process: box.c keeps its state in its own variables"""
    def __init__(self, script=None, eeprom=None):
        self.script, self.names = script or Script(), sym.table()
        l = self.lib = library()
        l.box_frame.restype = C.c_char_p
        l.box_model_name.restype = C.c_char_p
        l.box_instructions.restype = C.c_uint64
        self.rom = R.data()
        for s in R.SEGS:
            l.box_segment(s.n, s.rom, s.romend, s.va)
        call = 0x0C000000 | (self.names.va['PictureBuild'] >> 2 & 0x3ffffff)
        at = self.names.va['MainThread']
        while R.word(at) != call:
            at += 4
        main = R.SEGS[0]
        l.box_start(self.rom, len(self.rom), main.end - main.va, at + 8)
        for i in range(l.box_models()):
            l.box_model(i, self.names.va[l.box_model_name(i).decode()])
        l.box_pads(self.script.pads)
        for pad, retrace, buttons, x, y, out in self.script.lines:
            l.box_line(pad, retrace, buttons, x, y, int(out))
        self.eeprom = (C.c_ubyte * 0x200).in_dll(l, 'box_eeprom')
        if eeprom:
            self.eeprom[:len(eeprom)] = eeprom
        self.ram = memoryview((C.c_ubyte * RDRAM).in_dll(l, 'box_ram')).cast('B')
        self.writer = memoryview((C.c_uint32 * (RDRAM // 4)).in_dll(l, 'box_writer')).cast('B').cast('I')
        self.when = memoryview((C.c_uint32 * RDRAM).in_dll(l, 'box_when')).cast('B').cast('I')
        self._retrace = C.c_uint32.in_dll(l, 'box_retrace')
        self._picture = [C.c_uint32.in_dll(l, n) for n in ('box_picture', 'box_picture_size', 'box_pictures')]
        self.over = None

    def frame(self, frames=0):
        """on to the end of the next step; False when the run is over (over says why)"""
        why = self.lib.box_frame(frames)
        self.over = why.decode() if why else None
        return why is None

    @property
    def retrace(self):
        return self._retrace.value

    @property
    def picture(self):
        """(display list, its size, how many there were)"""
        return tuple(v.value for v in self._picture)

    def u32(self, va):
        return int.from_bytes(self.ram[va & 0x3fffff:(va & 0x3fffff) + 4], 'big')

    def segments(self):
        """the segments whose code is in memory now, the last first"""
        n = self.lib.box_owner
        n.restype = C.c_int
        return [k for k in (n(0x800BB2B0), n(0x800B00C0), n(0x800AFF30)) if k] + [0]

    def tool(self, va):
        """the tool address of a real one, by what is in memory now"""
        for k in self.segments():
            s = R.SEGS[k]
            if s.va <= va < max(s.end, s.bss):
                return R.key(k, va)
        return va

    def wrote(self, va):
        """the routine that last wrote there"""
        pc = self.writer[(va & 0x3fffff) >> 2]
        return routine(pc) if pc else 'a transfer, or nobody'

    def entered(self, tool):
        """whether the routine at a tool address was ever called"""
        words = (0x800BCC80 - 0x80000400) // 4 + 1
        at = ((tool >> 24) - 0x80) * words + (R.real(tool) - 0x80000400 >> 2)
        return bool(C.c_ubyte.from_address(C.addressof(C.c_ubyte.in_dll(self.lib, 'box_entered')) + at).value)

    def calls(self):
        n = self.lib.box_models()
        c = (C.c_uint64 * n).in_dll(self.lib, 'box_calls')
        return {self.lib.box_model_name(i).decode(): c[i] for i in range(n) if c[i]}


_starts = None


def routine(pc):
    """the name of the routine a tool address lies in"""
    global _starts
    if _starts is None:
        _starts = sorted(int(r['address'], 16) for r in csv.DictReader(open(os.path.join(R.CONFIG, 'functions.csv'))))
    i = bisect.bisect_right(_starts, pc) - 1
    return '%s+%X' % (sym.table().of(_starts[i], True), pc - _starts[i]) if i >= 0 else '%08X' % pc


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--script')
    ap.add_argument('--frames', type=int, default=0)
    a = ap.parse_args()
    script = Script(a.script)
    box = Box(script)
    n, t, frames = 0, time.time(), a.frames or script.frames or 600
    while box.frame(frames):
        n += 1
    t = time.time() - t
    print('%s: %d retraces, %d steps, %d pictures, %.2f s, %.0f million instructions a second, float flags %X' % (
        box.over, box.retrace, n, box.picture[2], t, box.lib.box_instructions() / t / 1e6, box.lib.box_float_flags()))
    print(' '.join('%s:%d' % kv for kv in sorted(box.calls().items(), key=lambda kv: -kv[1])))
    return 0 if box.over == 'frames' else 1


if __name__ == '__main__':
    sys.exit(main())
