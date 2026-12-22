#!/usr/bin/env python3
"""check_payload.py: prove that what the Builder ships carries none of the games' data.

The games are built with their data left out (ROMDATA=file): the code is ours, and the data
is converted from the player's ROM when a game is built. This samples what the converter reads
of each ROM (romdata.bin, native/sbkN/tools/assets.py) in windows of 32 bytes, keeps those with
enough different bytes to mean something, and fails if one is found in any file of the
payload. A window that is all text is passed over: the games' messages are string
literals of the decompiled source, so the code has them as the original did.

    check_payload.py --data ROMDATA... --in DIR...
                every file below each DIR; those inside an .apk are read as well
"""
import os
import sys
import zipfile

WIN = 32
STEP = 128


def is_text(w):
    return all(32 <= b < 127 or b in (0, 9, 10, 13) for b in w)


def files(top):
    for d, _, names in os.walk(top):
        for n in names:
            p = os.path.join(d, n)
            if os.path.islink(p):
                continue
            with open(p, "rb") as f:
                yield os.path.relpath(p, top), f.read()
            if n.endswith(".apk"):
                with zipfile.ZipFile(p) as z:
                    for i in z.namelist():
                        yield os.path.relpath(p, top) + "!" + i, z.read(i)


def main():
    a = sys.argv[1:]
    if a[:1] != ["--data"] or "--in" not in a:
        sys.exit(__doc__)
    data, tops = a[1:a.index("--in")], a[a.index("--in") + 1:]
    if not data or not tops:
        sys.exit(__doc__)
    binary = {}
    for path in data:
        with open(path, "rb") as f:
            d = f.read()
        for o in range(0, len(d) - WIN, STEP):
            w = d[o:o + WIN]
            if len(set(w)) >= 12 and not is_text(w):
                binary[w] = "%s+0x%X" % (path, o)
    # each file is walked once: a window's first 8 bytes at every offset, then the whole
    heads = {}
    for w in binary:
        heads.setdefault(w[:8], []).append(w)
    bad = n = size = 0
    for top in tops:
        for name, body in files(top):
            n += 1
            size += len(body)
            if os.path.basename(name) == "sbkdata.bin" or body[:8] == b"SBKPACK\1":
                print("%s is a game's data" % name)
                bad += 1
                continue
            hits = 0
            for o in range(len(body) - WIN + 1):
                for w in heads.get(body[o:o + 8], ()):
                    if body[o:o + WIN] == w:
                        hits += 1
                        if hits <= 3:
                            print("%s+0x%X: %s" % (name, o, binary[w]))
            bad += hits
    if not n:
        sys.exit("check_payload: no files in %s" % " ".join(tops))
    if bad:
        sys.exit("check_payload: the games' data is in the payload")
    print("check_payload: clean (%d files, %.1f MB, against %d windows of the ROMs)" % (n, size / 1e6, len(binary)))


if __name__ == "__main__":
    main()
