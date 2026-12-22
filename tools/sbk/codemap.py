#!/usr/bin/env python3
"""The static code map: functions, object files, jump tables, data references.

    python3 tools/sbk/codemap.py            write config/sbk/functions.csv, print a summary
    python3 tools/sbk/codemap.py --check    rebuild it and compare with the committed file

A function starts at a call's target, or at the first word after a return that
no branch or jump table of the function before it reaches past. IDO pads each
object file's code to 16 bytes, so zero words left between a return and the
next function are the end of an object file; a boundary that needed no padding
is not seen, and two such objects stand as one here.

load() gives the map to the other tools, cached under build/ by the hash of
this file.
"""
import bisect
import csv
import hashlib
import os
import pickle
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mips  # noqa: E402
import rom  # noqa: E402


class Func:
    """va, size (bytes, padding left out), end (next start), obj (index of its
    object file), lib (Nintendo's library), ins (decoded), refs {index: address}
    for each low half that completes an address, his {index: address} for the
    lui of each, tables [(jr index, table address, [targets])], calls [address]."""


def _tables(ins):
    """jump tables: jr reg after lui/addu/lw from sltiu's bound."""
    out = []
    for k, i in enumerate(ins):
        if i.m != 'jr' or i.rs == 31:
            continue
        lw = next((j for j in range(k - 1, max(-1, k - 6), -1) if ins[j].m == 'lw' and ins[j].rt == i.rs), None)
        if lw is None:
            continue
        base = ins[lw].rs
        hi = next((ins[j].uimm for j in range(lw - 1, max(-1, lw - 8), -1)
                   if ins[j].m == 'lui' and ins[j].rt == base), None)
        n = next((ins[j].uimm for j in range(lw - 1, max(-1, lw - 16), -1) if ins[j].m == 'sltiu'), None)
        if hi is None or n is None:
            continue
        va = ((hi << 16) + ins[lw].imm) & 0xffffffff
        if rom.in_image(va):
            out.append((k, va, rom.words(va, n)))
    return out


def build():
    end = rom.TEXT_END
    ins = {va: mips.decode(w, va) for va, w in zip(range(rom.BASE, end, 4), rom.words(rom.BASE, (end - rom.BASE) // 4))}
    calls = {i.target for i in ins.values() if i.m == 'jal' and rom.in_text(i.target)}
    starts, far, va = [rom.BASE, rom.BASE + 0x50], rom.BASE + 0x50, rom.BASE + 0x50
    pads = set()
    while va < end:
        i = ins[va]
        if va in calls and va > starts[-1] and va >= far:
            starts.append(va)
        if i.kind == 'branch' or (i.m == 'j' and i.target > va and i.target - va < 0x4000):
            far = max(far, i.target)
        if i.m == 'jr' and i.rs != 31:
            lo = max(starts[-1], va - 64)
            seq = [ins[a] for a in range(lo, va + 4, 4)]
            for _, _, t in _tables(seq):
                far = max([far] + t)
        if i.m in ('jr', 'eret', 'j') and far <= va + (4 if i.m != 'eret' else 0) and (i.m != 'jr' or i.rs in (31, 26, 27, 10)):
            n = va + (8 if i.m != 'eret' else 4)
            z = n
            while z < end and ins[z].w == 0:
                z += 4
            if z > n:
                pads.add(z)
            if z < end and z != starts[-1]:
                starts.append(z)
            va = far = z
            continue
        va += 4
    starts = sorted(set(starts) | calls)
    out, obj = [], 0
    for k, s in enumerate(starts):
        f = Func()
        f.va, f.end = s, starts[k + 1] if k + 1 < len(starts) else end
        e = f.end
        while e - 4 > s and ins[e - 4].w == 0:
            e -= 4
        if ins[e - 4].m in ('jr', 'j', 'jal') and e < f.end:
            e += 4
        f.size = e - s
        if s in pads and s % 16 == 0:
            obj += 1
        f.obj, f.lib = obj, s >= rom.GAME_END
        f.ins = [ins[a] for a in range(s, e, 4)]
        f.tables = _tables(f.ins)
        f.calls = [i.target for i in f.ins if i.m == 'jal']
        f.refs, f.his = _refs(f)
        out.append(f)
    return out


def _refs(f):
    """Follow lui values along the code, keeping a register's value into the
    blocks a branch enters, so a %lo in a delay slot or past a branch pairs
    with its %hi."""
    refs, his = {}, {}
    ins, base = f.ins, f.va
    idx = lambda t: (t - base) // 4 if base <= t < base + 4 * len(ins) else None
    state = {0: {}}
    k, cur = 0, {}
    pend = None
    for k, i in enumerate(ins):
        if k in state:
            m = state[k]
            cur = dict(m) if cur is None else {r: v for r, v in cur.items() if m.get(r) == v} | \
                {r: v for r, v in m.items() if r not in cur}
        elif cur is None:
            cur = {}
        w = None
        if i.m == 'lui':
            cur[i.rt] = (i.uimm << 16, k, True)
            w = -1
        elif i.m in mips.WIDTH or i.m == 'addiu':
            h = cur.get(i.rs)
            if h and h[2]:
                a = (h[0] + i.imm) & 0xffffffff
                if rom.BASE <= a < rom.BSS_END + 0x200000 or 0xA4000000 <= a < 0xA4900000 or 0x80000000 <= a < rom.BASE:
                    refs[k] = a
                    his[h[1]] = a
            if i.m == 'addiu':
                w = i.rt
            elif i.kind == 'load' and i.m not in ('lwc1', 'ldc1'):
                w = i.rt
        elif i.m == 'addu' and i.rs in cur and i.rs != 0 and cur[i.rs][2] and i.rd == i.rs:
            w = -1                                  # lui at; addu at,at,x; lw lo(at)
        elif i.m == 'addu' and i.rt in cur and i.rt != 0 and cur[i.rt][2] and i.rd == i.rt:
            w = -1
        elif i.w and i.kind not in ('branch', 'jump', 'ret', 'store', 'call') and i.m[0] not in 'mc' or i.m in ('mflo', 'mfhi', 'move'):
            w = i.rd if i.w >> 26 == 0 else i.rt
        elif i.m == 'mfc1':
            w = i.rt
        if w is not None and w >= 0:
            cur.pop(w, None)
        if pend is not None:                        # this was a delay slot
            t, stop, call = pend
            for x in t:
                j = idx(x)
                if j is not None and j > k - 1:
                    old = state.get(j)
                    state[j] = dict(cur) if old is None else {r: v for r, v in old.items() if cur.get(r) == v}
            if call:
                cur = {r: v for r, v in cur.items() if 16 <= r <= 23 or r == 30}
            pend = None
            if stop:
                cur = None
                if k + 1 not in state and k + 1 < len(ins):
                    state.setdefault(k + 1, {})
                continue
        if i.kind in ('branch', 'jump', 'call', 'ret'):
            t = [i.target] if i.kind == 'branch' or i.m == 'j' else []
            for q, _, tt in f.tables:
                if q == k:
                    t = tt
            pend = (t, i.m in ('b', 'j', 'jr'), i.kind == 'call')
    return refs, his


_map = None


def load():
    global _map
    if _map is None:
        h = hashlib.sha1(b''.join(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), n), 'rb').read()
                                  for n in ('codemap.py', 'mips.py', 'rom.py'))).hexdigest()[:12]
        p = os.path.join(rom.BUILD, 'map-%s.pkl' % h)
        if os.path.exists(p):
            _map = pickle.load(open(p, 'rb'))
        else:
            sys.modules.setdefault('codemap', sys.modules[__name__])
            _map = build()
            os.makedirs(rom.BUILD, exist_ok=True)
            Func.__module__ = 'codemap'
            pickle.dump(_map, open(p + '.%d' % os.getpid(), 'wb'))
            os.replace(p + '.%d' % os.getpid(), p)
    return _map


def by_va():
    return {f.va: f for f in load()}


def containing(va):
    m = load()
    k = bisect.bisect_right([f.va for f in m], va) - 1
    return m[k] if k >= 0 and va < m[k].end else None


def rows():
    return [['%08X' % f.va, f.size, f.obj, 'library' if f.lib else 'boot' if f.va == rom.BASE else 'game'] for f in load()]


if __name__ == '__main__':
    p = os.path.join(rom.CONFIG, 'functions.csv')
    r = [['address', 'bytes', 'object', 'class']] + [[str(c) for c in x] for x in rows()]
    if '--check' in sys.argv:
        ok = list(csv.reader(open(p))) == r
        print('functions.csv', 'agrees' if ok else 'DIFFERS')
        sys.exit(not ok)
    csv.writer(open(p, 'w', newline=''), lineterminator='\n').writerows(r)
    m = load()
    g = [f for f in m if not f.lib]
    print('%d functions, %d of the game in %d bytes, %d object files; %d library functions, %d bytes' % (
        len(m), len(g), sum(f.size for f in g), len({f.obj for f in g}), len(m) - len(g), sum(f.size for f in m if f.lib)))
    print('jump tables: %d; data and hardware references: %d; unpaired lui: %d' % (
        sum(len(f.tables) for f in m), sum(len(f.refs) for f in m),
        sum(1 for f in m for k, i in enumerate(f.ins) if i.m == 'lui' and 0x8000 <= i.uimm < 0x8020 and k not in f.his)))
