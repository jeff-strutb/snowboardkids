"""The reference ROM of Snowboard Kids 2 and its layout.

The game is one main program and a set of overlays: pieces of code the main
program copies in when a screen or a course needs them. Several overlays run at
the same address, one at a time. So that every routine has one address of its
own, a tool's address carries the number of its segment in the second byte:

    80xxxxxx   the main program
    81xxxxxx.. overlay 1 and on (SEGS below)

real() gives the address the game runs at, resolve() goes the other way: which
segment a real address means when a given routine uses it. The low three bytes
are the same in both.
"""
import collections
import hashlib
import os
import struct

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
TITLE = 'Snowboard Kids 2 (USA).z64'
PATH = os.path.join(ROOT, 'references', TITLE)
SHA1 = '5ce896fd64276948bc2b8cccd8cd51c25a9f32aa'
GAME = 'sbk2'
BUILD = os.path.join(ROOT, 'build', GAME)
CONFIG = os.path.join(ROOT, 'config', GAME)
SRC = os.path.join(ROOT, 'src', GAME)
ASM = os.path.join(ROOT, 'asm', GAME)

BASE = 0x80000400                 # where the main program is loaded

# name, place in the ROM, its end, address, end of code, end of data, end of .bss, the segments it can see
Seg = collections.namedtuple('Seg', 'n name rom romend va text end bss sees')
_course = [(5, 0xAB160, 0xABAE0, 0xBBC0, 0xBC30), (7, 0xABAE0, 0xACD30, 0xC440, 0xC500), (13, 0xACD30, 0xAD670, 0xBBB0, 0xBBF0),
           (8, 0xAD670, 0xAEFA0, 0xCA30, 0xCBE0), (9, 0xAEFA0, 0xB07A0, 0xC7F0, 0xCAB0), (11, 0xB07A0, 0xB2030, 0xC9F0, 0xCB40),
           (10, 0xB2030, 0xB2750, 0xB7B0, 0xB9D0), (12, 0xB2750, 0xB2870, 0xB3D0, 0xB3D0), (3, 0xB2870, 0xB4240, 0xCB20, 0xCC80),
           (2, 0xB4240, 0xB4BB0, 0xBB90, 0xBC20), (0, 0xB4BB0, 0xB54C0, 0xBB50, 0xBBC0), (4, 0xB54C0, 0xB5B90, 0xB930, 0xB980),
           (15, 0xB5B90, 0xB74F0, 0xBA30, 0xCC10), (6, 0xB74F0, 0xB7E70, 0xBB90, 0xBC30)]
SEGS = [Seg(0, 'main', 0x1000, 0x9FDF0, 0x80000400, 0x80084820, 0x8009F1F0, 0x800AFF30, (0,)),
        Seg(1, 'counters', 0x9FDF0, 0x9FF70, 0x800AFF30, 0x800AFFB0, 0x800B00B0, 0x800B00C0, (0, 1)),
        Seg(2, 'race', 0x9FF70, 0xAB160, 0x800B00C0, 0x800BAA30, 0x800BB2B0, 0x800BB2B0, (0, 1, 2)),
        Seg(3, 'scene_a', 0x1DA660, 0x1DB7A0, 0x800B00C0, 0x800B1140, 0x800B1200, 0x800B1200, (0, 1, 3)),
        Seg(4, 'scene_b', 0x1DB7A0, 0x1DC0D0, 0x800B00C0, 0x800B09A0, 0x800B09F0, 0x800B09F0, (0, 1, 4)),
        Seg(5, 'scene_c', 0x1DC260, 0x1DD170, 0x800B00C0, 0x800B0EE0, 0x800B0FD0, 0x800B0FD0, (0, 1, 5)),
        Seg(6, 'scene_d', 0x1DD170, 0x1E7F60, 0x800B00C0, 0x800B9C70, 0x800BAEB0, 0x800BAF10, (0, 1, 6))]
SEGS += [Seg(7 + k, 'course_%d' % n, a, b, 0x800BB2B0, 0x800B0000 + t, 0x800B0000 + e, 0x800B0000 + e, (0, 1, 2, 7 + k))
         for k, (n, a, b, t, e) in enumerate(_course)]
# behind scene_d in the ROM and in memory; nothing in the program copies it in
SEGS += [Seg(21, 'scene_d_rest', 0x1E7F60, 0x1E8900, 0x800BAF10, 0x800BB8B0, 0x800BB8B0, 0x800BB8B0, (0, 1, 6, 21))]

_data = None


def data():
    global _data
    if _data is None:
        _data = open(PATH, 'rb').read()
        if hashlib.sha1(_data).hexdigest() != SHA1:
            raise SystemExit('references/%s: not SHA-1 %s' % (TITLE, SHA1))
    return _data


def seg(a):
    """the segment a tool address belongs to, or None"""
    n = (a >> 24) - 0x80
    return SEGS[n] if 0 <= n < len(SEGS) else None


def base(n):
    return 0x80000000 + (n << 24)


def key(n, va):
    """the tool address of a real address in segment n"""
    return base(n) | va & 0xffffff


def real(a):
    """the address the game runs at; hardware addresses stay as they are"""
    return 0x80000000 | a & 0xffffff if 0x81000000 <= a < 0x80000000 + (len(SEGS) << 24) else a


def holds(s, va):
    return s.va <= va < max(s.bss, s.end)


def choices(va, n):
    """the segments a real address can mean when code of segment n uses it"""
    if not 0x80000000 <= va < 0x80800000:
        return []
    own = [k for k in SEGS[n].sees if holds(SEGS[k], va)]
    return own or [s.n for s in SEGS if holds(s, va)]


def resolve(va, n):
    """-> the tool address, or None when several segments could be meant"""
    c = choices(va, n)
    return key(c[0], va) if len(c) == 1 else None if c else va


def off(a):
    s = seg(a)
    return real(a) - s.va + s.rom


def in_image(a):
    s = seg(a)
    return bool(s) and s.va <= real(a) < s.end


def in_text(a):
    s = seg(a)
    return bool(s) and s.va <= real(a) < s.text


def in_data(a):
    """initialised data or .bss, not code"""
    s = seg(a)
    return bool(s) and s.text <= real(a) < max(s.bss, s.end)


def word(a):
    return struct.unpack_from('>I', data(), off(a))[0]


def words(a, n):
    return list(struct.unpack_from('>%dI' % n, data(), off(a)))


def bytes_(a, n):
    o = off(a)
    return data()[o:o + n]


def s16(x):
    return x - 0x10000 if x & 0x8000 else x
