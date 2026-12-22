#!/usr/bin/env python3
"""sbkbox.py: the original ROM's run, a game frame at a time (box.c does the work).

    python sbkbox.py [--script FILE] [--frames N]       run it, and say how it went

The scripts are the port's (platform/os/si.c), their times in retraces, counted as the
port counts them: the first is 1. One line more is only for a comparison:

    #set RETRACE NAME VALUE     after the game frame of that retrace the variable is changed, in
                                both games: '#set 900 riders[0].money 50000'. It takes a script where
                                its rider would not get
    #note PAD SLOT PAGES NAME   a note of some other game lies on the pak of that pad from the start
"""
import argparse
import ctypes as C
import os
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(HERE))))
sys.path[:0] = [os.path.join(ROOT, 'tools', 'sbk')]
import rom as R  # noqa: E402
import sym  # noqa: E402

OUT = os.path.join(ROOT, 'build', 'native', 'sbk1', 'box')
RDRAM = 0x400000
# of the library, but not in config/sbk/library.csv (asm/sbk/library)
MORE = dict(osStopThread=0x800A3B90, osSetIntMask=0x800A4DC0, osPfsRepairId=0x800A29A0)


class Script:
    """The port's scripts: [pN] RETRACE BUTTONS [X Y]; pads N; frames N."""
    BITS = dict(A=0x8000, B=0x4000, Z=0x2000, START=0x1000, DU=0x800, DD=0x400, DL=0x200, DR=0x100, L=0x20, R=0x10,
                CU=8, CD=4, CL=2, CR=1)

    def __init__(self, path=None):
        self.lines, self.pads, self.frames, self.sets, self.notes = [], 0, 0, [], []
        for text in open(path) if path else ():
            if text.startswith('#set '):        # (a remark to the port; lockstep.py does it in both games)
                _, at, name, value = text.split()
                self.sets.append((int(at), name, int(value, 0)))
                continue
            if text.startswith('#note '):
                _, pad, slot, pages, name = text.split()
                self.notes.append((int(pad) - 1, int(slot), int(pages), name))
                continue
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


NOTE_GAME, NOTE_COMPANY = 0x4E5A5A00, 0x5A5A       # the codes of the invented notes: no game has them


def letters(text, size):
    """a text in the letters of a Controller Pak"""
    return bytes([0x10 + int(c) if c.isdigit() else 0x0F if c == ' ' else 0x1A + ord(c.upper()) - 65 for c in text]).ljust(size, b'\0')


def pak_file(notes):
    """the 32 KB of a Controller Pak with these notes on it, as platform/os/io.c lays them out"""
    b = bytearray(0x8000)

    def put(at, *halves):
        for h in halves:
            b[at:at + 2] = h.to_bytes(2, 'big')
            at += 2
    ident = [0xFFFF, 0xFFFF] + [0x1234] * 10 + [1, 0x100]
    total = sum(ident) & 0xFFFF
    for at in (0x20, 0x60, 0x80, 0xC0):
        put(at, *ident, total, 0xFFF2 - total & 0xFFFF)
    after, page = [0] * 5 + [3] * 123, 5
    for slot, pages, name in notes:
        put(0x300 + 32 * slot, NOTE_GAME >> 16, NOTE_GAME + slot & 0xFFFF, NOTE_COMPANY, page, 0x200)
        b[0x310 + 32 * slot:0x320 + 32 * slot] = letters(name, 16)
        for i in range(pages):
            b[page * 256:page * 256 + 256] = bytes((i * 256 + k) * 7 + slot & 0xFF for k in range(256))
            after[page] = page + 1 if i + 1 < pages else 1
            page += 1
    put(0x100, *after)
    b[0x101] = sum(b[0x10A:0x200]) & 0xFF
    b[0x200:0x300] = b[0x100:0x200]
    return bytes(b)


def library():
    """box.c, built when it has changed; a copy of its own for every process that loads it"""
    os.makedirs(OUT, exist_ok=True)
    src, lib = os.path.join(HERE, 'box.c'), os.path.join(OUT, 'box.dylib' if sys.platform == 'darwin' else 'box.so')
    if not os.path.exists(lib) or os.path.getmtime(lib) < os.path.getmtime(src):
        new = '%s.%d' % (lib, os.getpid())
        subprocess.check_call([os.environ.get('HOSTCC', 'clang'), '-O2', '-g', '-shared', '-fPIC', '-fwrapv', '-ffp-contract=off',
                               '-fno-strict-aliasing', '-o', new, src, '-lm'])
        os.rename(new, lib)
    return C.CDLL(lib)


class Box:
    """one to a process: box.c keeps its state in its own variables"""
    def __init__(self, script=None):
        self.script, self.names = script or Script(), sym.table()
        l = self.lib = library()
        l.box_frame.restype = C.c_char_p
        l.box_model_name.restype = C.c_char_p
        l.box_instructions.restype = C.c_uint64
        self.rom = R.data()
        call = 0x0C000000 | (self.names.va['TaskRunFrame'] >> 2 & 0x3ffffff)
        at = self.names.va['MainGameThread']
        while R.word(at) != call:
            at += 4
        l.box_start(self.rom, len(self.rom), R.IMAGE_END - R.BASE, at + 8, self.names.va['retrace_queue'])
        for i in range(l.box_models()):
            name = l.box_model_name(i).decode()
            l.box_model(i, MORE.get(name) or self.names.va[name])
        l.box_pads(self.script.pads)
        for pad, slot, pages, name in self.script.notes:
            l.box_note(pad, slot, letters(name, 16), letters('', 4), C.c_uint32(NOTE_GAME + slot), NOTE_COMPANY, pages)
        for pad, retrace, buttons, x, y, out in self.script.lines:
            l.box_line(pad, retrace, buttons, x, y, int(out))
        self.ram = memoryview((C.c_ubyte * RDRAM).in_dll(l, 'box_ram')).cast('B')
        self.writer = memoryview((C.c_uint32 * (RDRAM // 4)).in_dll(l, 'box_writer')).cast('B').cast('I')
        self.when = memoryview((C.c_uint32 * RDRAM).in_dll(l, 'box_when')).cast('B').cast('I')
        self._retrace = C.c_uint32.in_dll(l, 'box_retrace')
        self._picture = [C.c_uint32.in_dll(l, n) for n in ('box_picture', 'box_picture_size', 'box_pictures')]
        self.over = None

    def frame(self, frames=0):
        """on to the end of the next game frame; False when the run is over (over says why)"""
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

    def wrote(self, va):
        """the routine that last wrote there"""
        pc = self.writer[(va & 0x3fffff) >> 2]
        return routine(pc) if pc else 'a transfer, or nobody'

    def entered(self, va):
        """whether the routine at an address was ever called"""
        return bool(C.c_ubyte.from_address(C.addressof(C.c_ubyte.in_dll(self.lib, 'box_entered')) + (va - R.BASE >> 2)).value)

    def calls(self):
        n = self.lib.box_models()
        c = (C.c_uint64 * n).in_dll(self.lib, 'box_calls')
        return {self.lib.box_model_name(i).decode(): c[i] for i in range(n) if c[i]}


_starts = None


def routine(pc):
    """the name of the routine an address of the program lies in"""
    global _starts
    if _starts is None:
        _starts = sorted(int(line.split(',')[0], 16) for line in open(os.path.join(R.CONFIG, 'functions.csv')) if line[0] in '08')
    import bisect
    i = bisect.bisect_right(_starts, pc) - 1
    return sym.table().of(_starts[i], True) if i >= 0 else '%08X' % pc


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
    print('%s: %d retraces, %d game frames, %d pictures, %.2f s, %.0f million instructions a second, float flags %X' % (
        box.over, box.retrace, n, box.picture[2], t, box.lib.box_instructions() / t / 1e6, box.lib.box_float_flags()))
    print(' '.join('%s:%d' % kv for kv in sorted(box.calls().items(), key=lambda kv: -kv[1])))
    return 0 if box.over == 'frames' else 1


if __name__ == '__main__':
    sys.exit(main())
