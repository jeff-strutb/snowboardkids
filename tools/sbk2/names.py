#!/usr/bin/env python3
"""Names: collected from the writers, checked, and put in place of the tokens.

    python3 tools/sbk2/names.py merge     fold config/sbk2/names.d/*.csv into config/sbk2/names.csv
    python3 tools/sbk2/names.py apply     put the names in the C and its headers; safe to repeat
    python3 tools/sbk2/names.py left      the tokens still in src/sbk2, most used first

The rules are the first game's and so is the code (tools/sbk/names.py), at work
on this game's files. A token stands for a thing until it has a name:
func_820B00C0, D_860BAE10 (tool addresses: the second byte is the segment, see
rom.py), or a record's prefix and the field's offset (plB84, unk12).

Proposals are rows of token,name,meaning, and lot if known. The listings under
build/sbk2/lots tell which lot holds a function: NN.txt belongs to lotNN.csv,
and its proposal wins; otherwise the name most files propose. What that does
not settle is printed and left out, and so is a name that is taken, that is a
word of C, or that only says an address or an offset again. A token that has a
name in names.csv keeps it: change it there by hand. Exit 1 when something was
left out.
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import first  # noqa: E402

base = first.module('names')
code, placeholders, sources, rows = base.code, base.placeholders, base.sources, base.rows      # for progress.py
merge, apply, left = base.merge, base.apply, base.left

if __name__ == '__main__':
    todo = {'merge': merge, 'apply': apply, 'left': left}
    if len(sys.argv) != 2 or sys.argv[1] not in todo:
        raise SystemExit(__doc__)
    sys.exit(todo[sys.argv[1]]())
