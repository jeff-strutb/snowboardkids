#!/usr/bin/env python3
"""assets.py: what the build needs from the cartridge, taken from the player's ROM.

The game is compiled from its source, so of the ROM only the data is needed: the
initialised data of the program and of its overlays, and all the files. The header, the
boot code and the compiled code are left behind.

    python3 native/sbk2/tools/assets.py OUT_DIR [--rom FILE]

writes OUT_DIR/romdata.bin: ROM 0x85420 (where the program's data starts) to its end, in
the cartridge's byte order, with zeros where the overlays' code was.
The game's --convert reads it (platform/os/romdata.c); a built game needs neither.
The ROM is FILE, else $SBK_ROM, else references/Snowboard Kids 2 (USA).z64, in any of
the three byte orders ROMs come in. The file is written only when it changes.
"""
import hashlib
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
sys.path.append(os.path.join(ROOT, 'tools', 'sbk2'))
import rom as R  # noqa: E402  (the layout of the ROM, and which one it is)

FIRST = R.SEGS[0].rom + R.SEGS[0].text - R.SEGS[0].va   # the first byte the build reads


def path():
    return os.environ.get('SBK_ROM') or R.PATH


def big_endian(b):
    """the cartridge's own order: a .v64 has the bytes of each half swapped, a .n64 of each word"""
    if b[:4] == b'\x37\x80\x40\x12':
        o = bytearray(b)
        o[0::2], o[1::2] = b[1::2], b[0::2]
        return bytes(o)
    if b[:4] == b'\x40\x12\x37\x80':
        o = bytearray(b)
        o[0::4], o[1::4], o[2::4], o[3::4] = b[3::4], b[2::4], b[1::4], b[0::4]
        return bytes(o)
    return b


def load(p=None):
    """the whole ROM, checked"""
    p = p or path()
    if not os.path.isfile(p):
        sys.exit('assets: no ROM at %s: the build takes the game\'s data from your ROM of Snowboard Kids 2 (USA); '
                 'name it with SBK_ROM=FILE' % p)
    b = open(p, 'rb').read()
    b = big_endian(b) if len(b) % 4 == 0 else b
    h = hashlib.sha1(b).hexdigest()
    if h != R.SHA1:
        sys.exit('assets: %s is not Snowboard Kids 2 (USA) (SHA-1 %s, expected %s)' % (p, h, R.SHA1))
    return b


def main():
    a = sys.argv[1:]
    p = None
    if '--rom' in a:
        i = a.index('--rom')
        if i + 1 == len(a):
            sys.exit(__doc__)
        p = a[i + 1]
        del a[i:i + 2]
    if len(a) != 1:
        sys.exit(__doc__)
    data = bytearray(load(p)[FIRST:])
    for s in R.SEGS[1:]:
        data[s.rom - FIRST:s.rom + s.text - s.va - FIRST] = bytes(s.text - s.va)
    os.makedirs(a[0], exist_ok=True)
    out = os.path.join(a[0], 'romdata.bin')
    if os.path.exists(out) and open(out, 'rb').read() == data:
        return
    open(out, 'wb').write(data)
    print('assets: %d bytes of the cartridge\'s data (ROM 0x%X on)' % (len(data), FIRST))


if __name__ == '__main__':
    main()
