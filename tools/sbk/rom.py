"""The reference ROM and its layout.

Every tool reads the ROM through here; any dump but the pinned one is refused.
Addresses are the ones the game runs at. The boot code copies one segment
from ROM 0x1000 to 0x80000400 and jumps there; the rest of the ROM is data.
"""
import hashlib
import os
import struct

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PATH = os.path.join(ROOT, 'references', 'Snowboard Kids (USA).z64')
SHA1 = '1583bacc9046a360df8ea4d536942155247e154c'
BUILD = os.path.join(ROOT, 'build', 'sbk')
CONFIG = os.path.join(ROOT, 'config', 'sbk')
SRC = os.path.join(ROOT, 'src', 'sbk')
ASM = os.path.join(ROOT, 'asm', 'sbk')

BASE = 0x80000400                 # where the segment is loaded
ROMOFF = 0x1000                   # where it lies in the ROM
TEXT_END = 0x800B0DD0             # end of the CPU's code (RSP boot code follows)
IMAGE_END = 0x800E29C0            # end of the initialised segment, start of .bss
BSS_END = 0x80160480              # end of what the entry code clears
GAME_END = 0x800A0290             # first address of Nintendo's library

_data = None


def data():
    global _data
    if _data is None:
        _data = open(PATH, 'rb').read()
        if hashlib.sha1(_data).hexdigest() != SHA1:
            raise SystemExit('references/Snowboard Kids (USA).z64: not SHA-1 ' + SHA1)
    return _data


def off(va):
    return va - BASE + ROMOFF


def in_image(va):
    return BASE <= va < IMAGE_END


def in_text(va):
    return BASE <= va < TEXT_END


def word(va):
    return struct.unpack_from('>I', data(), off(va))[0]


def words(va, n):
    return list(struct.unpack_from('>%dI' % n, data(), off(va)))


def bytes_(va, n):
    o = off(va)
    return data()[o:o + n]


def s16(x):
    return x - 0x10000 if x & 0x8000 else x
