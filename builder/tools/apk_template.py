#!/usr/bin/env python3
"""apk_template.py IN.apk OUT.apk: the package without its signature, for the Builder to add the
data to and sign with the player's own key. Taken out are the signing block, which stands before
the central directory, and a v1 signature's files (META-INF/), which apksigner puts after all the
others; nothing else moves, so what was on a page's edge stays there."""
import struct
import sys
import zipfile

d = open(sys.argv[1], "rb").read()
end = d.rfind(b"PK\5\6")
count, size, cd = struct.unpack_from("<HII", d, end + 10)
assert end + 22 + struct.unpack_from("<H", d, end + 20)[0] == len(d) and cd + size == end, "not a plain zip"
stop = cd                               # where the files end
if d[cd - 16:cd] == b"APK Sig Block 42":
    n, = struct.unpack_from("<Q", d, cd - 24)
    stop = cd - n - 8
    assert struct.unpack_from("<Q", d, stop)[0] == n, "a signing block of two sizes"
keep, last, signs = [], 0, []
at = cd
for _ in range(count):
    a, b, c = struct.unpack_from("<HHH", d, at + 28)
    where, = struct.unpack_from("<I", d, at + 42)
    name = d[at + 46:at + 46 + a]
    entry = d[at:at + 46 + a + b + c]
    if name.startswith(b"META-INF/"):
        signs.append(where)
    else:
        keep.append(entry)
        last = max(last, where)
    at += len(entry)
if signs:
    assert min(signs) > last, "a signature's file among the others"
    stop = min(signs)
body = b"".join(keep)
with open(sys.argv[2], "wb") as f:
    f.write(d[:stop] + body + struct.pack("<4sHHHHIIH", b"PK\5\6", 0, 0, len(keep), len(keep), len(body), stop, 0))
with zipfile.ZipFile(sys.argv[2]) as z:
    assert z.testzip() is None and len(z.namelist()) == len(keep)
    assert not [n for n in z.namelist() if n.endswith("sbkdata.bin")], "a game's data is inside"
