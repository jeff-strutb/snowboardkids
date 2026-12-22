#!/usr/bin/env python3
"""ico.py OUT.ico PNG...: an icon of square pictures, each kept as the PNG it is."""
import struct
import sys

pics = []
for p in sys.argv[2:]:
    d = open(p, "rb").read()
    pics.append((struct.unpack_from(">I", d, 16)[0], d))
pics.sort(key=lambda t: t[0])
at = 6 + 16 * len(pics)
head, body = struct.pack("<HHH", 0, 1, len(pics)), b""
for w, d in pics:
    head += struct.pack("<BBBBHHII", w & 255, w & 255, 0, 0, 1, 32, len(d), at + len(body))
    body += d
open(sys.argv[1], "wb").write(head + body)
