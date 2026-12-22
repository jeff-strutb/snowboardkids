#!/usr/bin/env python3
"""ico.py OUT.ico PNG...: a Windows icon of these square pictures, each as it is
(game_rc.sh)."""
import struct
import sys

pictures = sorted((struct.unpack(">I", d[16:20])[0], d) for d in (open(p, "rb").read() for p in sys.argv[2:]))
at = 6 + 16 * len(pictures)
head = struct.pack("<HHH", 0, 1, len(pictures))
for n, data in pictures:                # (a side of 256 is written as 0)
    head += struct.pack("<BBBBHHII", n % 256, n % 256, 0, 0, 1, 32, len(data), at)
    at += len(data)
with open(sys.argv[1], "wb") as f:
    f.write(head + b"".join(d for _, d in pictures))
