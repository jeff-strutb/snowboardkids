#!/usr/bin/env python3
"""games_h.py TREE OUT GAME/BUILD...: games.h for the core (build.c), of the sources in TREE and
the builds named (sbk1/ios-metal: TREE/build/native/sbk1/ios-metal).

Of each ROM, what the game's converter is given: from where the data begins (tools/assets.py's
FIRST) to the end, and in the second game's the code of its overlays, which is cleared. And
the layout of each game's data, which its build wrote (gen/layout.hash): one for every system,
or this fails."""
import json
import os
import subprocess
import sys

TREE, OUT = sys.argv[1], sys.argv[2]


def parts(game, size):
    """asked of the game's own assets.py, in a program of its own: each has a module rom"""
    got = subprocess.run([sys.executable, "-c", "import sys, json; sys.path.insert(0, sys.argv[1]); import assets as A; "
                          "print(json.dumps([A.FIRST] + ([[s.rom, s.rom + s.text - s.va] for s in A.R.SEGS[1:]]"
                          " if hasattr(A.R, 'SEGS') else [])))",
                          os.path.join(TREE, "native", game, "tools")], stdout=subprocess.PIPE, check=True).stdout
    first, *code = json.loads(got)
    return [(first, size)] + code


def layout(game):
    found = {}
    for b in sys.argv[3:]:
        if b.split("/")[0] == game:
            h = open(os.path.join(TREE, "build", "native", b, "gen", "layout.hash")).read().strip()
            found.setdefault(h, []).append(b.split("/")[1])
    if len(found) != 1:
        sys.exit("games_h: %s's data is not laid out alike everywhere: %s" % (game, found or "nothing is built"))
    (h, where), = found.items()
    print("%s: layout %s in %s" % (game, h, ", ".join(sorted(where))))
    return h


with open(OUT, "w") as f:
    f.write("/* games.h: made by builder/tools/games_h.py */\n#include <stdint.h>\n"
            "typedef struct { uint32_t from, to; } rb_rom_part;\n")
    for g, size in (("sbk1", 0x800000), ("sbk2", 0x1000000)):
        f.write("/* the data, then the code within it */\nstatic const rb_rom_part k_%s_rom[] = {\n" % g)
        for a, b in parts(g, size):
            f.write("    { 0x%X, 0x%X },\n" % (a, b))
        f.write("    { 0, 0 },\n};\n#define RB_%s_LAYOUT 0x%sULL\n" % (g.upper(), layout(g)))
