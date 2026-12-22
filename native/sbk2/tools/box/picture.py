#!/usr/bin/env python3
"""picture.py: pictures of the original at retraces of a script (draw.c draws them).

    python picture.py OUT.png RETRACE [RETRACE ...] [--script FILE]     OUT-RETRACE.png for each when there are more

A picture is made of all the lists the game handed over for it in that step.
"""
import argparse
import ctypes as C
import os
import struct
import subprocess
import sys
import zlib

import numpy as np

import sbk2box

W, H = 640, 480


class Pictures:
    """draws what a box hands over from now on"""
    def __init__(self, box):
        src, lib = os.path.join(sbk2box.HERE, 'draw.c'), os.path.join(sbk2box.OUT, 'draw.dylib' if sys.platform == 'darwin' else 'draw.so')
        if not os.path.exists(lib) or os.path.getmtime(lib) < os.path.getmtime(src):
            new = '%s.%d' % (lib, os.getpid())
            subprocess.check_call([os.environ.get('HOSTCC', 'clang'), '-O2', '-shared', '-fPIC', '-Wall', '-o', new, src, '-lm'])
            os.rename(new, lib)
        self.box, self.lib = box, C.CDLL(lib)
        C.c_uint32.in_dll(self.lib, 'draw_depth').value = box.names.va['depth_buffer'] & 0x3fffff
        self.on(True)

    def on(self, on):
        C.c_void_p.in_dll(self.box.lib, 'box_drawer').value = C.cast(self.lib.draw_list, C.c_void_p).value if on else None

    def number(self, name):
        return C.c_int.in_dll(self.lib, name).value

    def now(self):
        """the picture: an array of rows of red, green, blue"""
        return np.ctypeslib.as_array((C.c_ubyte * (W * H * 4)).in_dll(self.lib, 'draw_out')).reshape(H, W, 4)[:240, :320, :3].copy()


def save(path, a):
    h, w, _ = a.shape
    raw = b''.join(b'\0' + a[y].tobytes() for y in range(h))

    def chunk(k, d):
        return struct.pack('>I', len(d)) + k + d + struct.pack('>I', zlib.crc32(k + d))
    with open(path, 'wb') as f:
        f.write(b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 2, 0, 0, 0)) + chunk(b'IDAT', zlib.compress(raw)) + chunk(b'IEND', b''))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('out')
    ap.add_argument('retraces', type=int, nargs='+')
    ap.add_argument('--script')
    a = ap.parse_args()
    box = sbk2box.Box(sbk2box.Script(a.script))
    draw = Pictures(box)
    for r in sorted(a.retraces):
        while box.retrace < r:
            draw.on(box.retrace > r - 12)       # (the depth is cleared a picture earlier)
            if not box.frame():
                break
        path = a.out if len(a.retraces) == 1 else '%s-%d%s' % (*os.path.splitext(a.out)[:1], r, os.path.splitext(a.out)[1])
        save(path, draw.now())
        print('%s: retrace %d, %d triangles and rectangles, %d things not known' % (
            path, box.retrace, draw.number('draw_triangles'), draw.number('draw_unknown')))


if __name__ == '__main__':
    main()
