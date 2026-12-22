"""Names and addresses.

config/sbk/library.csv      address,name          Nintendo's library, by its own names
config/sbk/names.csv        token,name,meaning    the game's functions, data and record fields

A token is what a thing is called until it has a name: func_80012345 for a
function, D_80012345 for data, pl2F4 for the field of Player at 0x2F4 (each
shared record has a prefix of its own). A token always resolves; a name
resolves through the tables.
"""
import csv
import os
import re

import rom

TOKEN = re.compile(r'^(?:func|D)_([0-9A-F]{8})(?:_end)?$')
_t = None


def _read(name):
    p = os.path.join(rom.CONFIG, name)
    return list(csv.DictReader(open(p, encoding='utf-8'))) if os.path.exists(p) else []


class Table:
    def __init__(self):
        self.va, self.name, self.fields = {}, {}, {}
        for r in _read('library.csv'):
            self._add(int(r['address'], 16), r['name'])
        for r in _read('names.csv'):
            m = TOKEN.match(r['token'])
            if m:
                self._add(int(m.group(1), 16), r['name'])
            else:
                self.fields[r['token']] = r['name']

    def _add(self, va, name):
        if name in self.va and self.va[name] != va:
            raise SystemExit('name %s given to %08X and %08X' % (name, self.va[name], va))
        self.va[name] = va
        if not name.endswith('_end') or va not in self.name:       # what starts at an address names it, not what ends there
            self.name[va] = name

    def resolve(self, name):
        """-> the address of a symbol, or None"""
        if name in self.va:
            return self.va[name]
        m = TOKEN.match(name)
        if m:
            return int(m.group(1), 16)
        # the end of a packed file is a second symbol for the start of the next one
        return self.resolve(name[:-4]) if name.endswith('_end') else None

    def of(self, va, code=False):
        """-> the name of an address (its token when it has none)"""
        return self.name.get(va) or ('func_%08X' if code else 'D_%08X') % va


def table():
    global _t
    if _t is None:
        _t = Table()
    return _t
