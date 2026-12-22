#!/usr/bin/env python3
"""Certify a compiled function by running it against the original.

    python3 tools/sbk/equiv.py                 every function graded, but not EXACT
    python3 tools/sbk/equiv.py NAME|ADDRESS..  these functions
    python3 tools/sbk/equiv.py --all           every graded function, EXACT ones too
        -v                                     what ran, what was stood in for, the inputs
        --seed N                               other states than the usual ones
        --trials N                             most states per round (default 6000)
    python3 tools/sbk/equiv.py --self N        N original functions against byte copies
                                               of themselves elsewhere: all must agree
                                               (--self NAME.. for these)
    python3 tools/sbk/equiv.py --plant N       N functions broken on purpose, one
                                               instruction each: how many are noticed
        --self                                 break copies of the original's functions
                                               instead of EXACT compiled ones

The compiled function is linked at 0x80400000 with its file's literals behind
it. Its calls go to the ORIGINAL's functions and its data is the original's,
so each function is checked alone. It and the original run in an interpreter
(equiv.c) from the same made-up states: memory as the ROM loads it, made-up
.bss, arguments and heap, with a valid pointer put wherever the original
follows one. New states are bred towards branches that have not been taken.
That is done over in 3 rounds from scratch, in up to 8 while a doubt is left.
What then never happened, in the original or in the compiled code, is first
tried for a proof that it cannot (Proof: ranges, known bits and stack words
followed over the function's own code; nothing is assumed of globals and
arguments but the width of a load), and what stays is hunted: chains of small
changes to a state that came near the branch, and calls made to have changed a
word the function reads again. A disagreement in a state of that last kind is
no DIFFERS, since no real callee may do that, but leaves the function UNTESTED.

WHAT IS COMPARED, for every state the original gets through:
  - all of RAM after the return, but for the function's own dead stack, the
    argument home area 0(sp)..0xC(sp) and the function's own stack parameters,
    which belong to it by the calling convention
  - v0, v1, f0, f1: the bits some caller reads, found by following them through
    every caller; indirect calls count for functions whose address is taken.
    With no caller known, v0 is compared when the original sets it on every
    path and the C returns something
  - s0-s8, f20-f31 and sp are given back
  - the sequence of calls it makes, with the bits of the argument registers and
    stack arguments that the callee reads
  - reads and writes of hardware registers, in order, with their values. An
    address there that came out of a made-up pointer is no register: the
    pointer is mended to lead into RAM
  - a0 of an indirect call only when it was set since the last call on every
    way there, or is still the function's own: else it is a leftover

WHAT IS NOT COMPARED: the order of ordinary RAM writes between two calls (the
compiler schedules them), reads of RAM (a wrong one shows only when it changes
something), the addresses of locals (two pointers into the dead frame count as
equal), a literal's address (its contents must agree), and time.

CALLEES run for real. The library's functions that wait, switch threads or
touch the machine are stood in for: both sides get the same made-up result and
the call is compared. So are callees that run too long or fault, and in every
fourth state all of them, because that opens paths real results hardly ever
do. If the sides then differ, the callees are made real one by one, the last
before the difference first, and only a difference that stays counts.

WHAT A VERDICT MEANS
  SAME      every state agreed, enough of them returned, every instruction of the
            original and of the compiled code ran, every branch went both ways,
            but for what is proven impossible (the note counts it), and every
            callee ran for real at least once, but for the library's that
            cannot; at those the RAM they would see is compared too. It is a
            test over many states, not a proof over all.
  DIFFERS   some state did not agree; the note gives the first difference.
  UNTESTED  it could not be run, or something is left in doubt: instructions no
            state reached, a branch that only went one way, a callee that never
            ran for real, a difference that was excused as the work of a made-up
            result. The note says which. Never counted as certified, even when
            all states agreed.
The instructions that must run ('instructions'), and the ways a branch must go,
leave out what no path leads to, what the constants in the code rule out, and
the traps the compiler puts behind a division. A function with no way to return
is compared up to its Nth call, for many N: events in order, and all of RAM as
it is when that call is made. Half the states have room in the frame's heap
(HEAP), which made-up words alone would hardly ever give.

Results go to build/sbk/equiv.csv: address,name,file,verdict,trials,covered,
instructions,standins,note,hash. standins is the number of callees that never
ran for real, the library's included. hash says what was certified: the first
12 hex digits of the SHA-1 of the compiled function's words, linked at
0x80400000 with every relocation resolved, but the 16-bit halves of references
to the file's own literals zeroed, and after the words each literal's contents.
So it changes when the function's code or a literal it uses changes, and not
when another function of the file does. source_hashes(path) gives the hashes of
a file as it is now; a row with another hash is stale and certifies nothing.
"""
import collections
import concurrent.futures
import concurrent.futures.process
import csv
import ctypes
import hashlib
import multiprocessing
import os
import pickle
import random
import re
import struct
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import codemap  # noqa: E402
import grade  # noqa: E402
import infer  # noqa: E402
import mips  # noqa: E402
import rom  # noqa: E402
import sym  # noqa: E402

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(rom.BUILD, 'equiv')
RESULT = os.path.join(rom.BUILD, 'equiv.csv')
COLS = 'address name file verdict trials covered instructions standins note hash'.split()
LINK, DATA, OPAQUE, SP0 = 0x80400000, 0x80440000, 0x804F0000, 0x807F0000
HEAP = 0x801121BC, 0x801121C0     # the next free word of the frame's heap, and its start
RODATA = 0x800E05A0               # jump tables and literals from here to the image's end
WANT = 1000                       # states to look for in a round
SURE = 3                          # rounds, each from scratch: what one learns of the data sticks, right or wrong
ROUNDS = 8                        # and at most, where something is left in doubt
HUNT = 40000000                   # steps of the original spent on a way a branch has not gone
LEAST = 48                        # and how many must agree
ALL = 0xffffffff


# ---------------------------------------------------------------- what cannot happen
# A proof that a branch never goes a way, or that an instruction never runs.
# The function's code is followed with a symbol for every value nothing is known
# of: what an argument, a call or a load gives, whatever its width allows. A
# state holds the expression in each register and in the words of memory written
# or read since the last call, and for each expression its bounds, the bits known
# of it and values it cannot have; a branch narrows them. States that reach a
# place with the same constants in the same registers are made one, a loop's
# until nothing changes. Only what no state does is ruled out. What it relies
# on: RAM holds what was last stored there (no other thread writes in between),
# a callee gives the saved registers back and leaves alone the locals whose
# address was never taken, and pointers from elsewhere do not lead into the
# function's own frame.
MIN, MAX = -1 << 31, (1 << 31) - 1
NONE = frozenset()
TOP = (MIN, MAX, 0, 0, NONE)


class Never(Exception):
    """no machine is in this state"""


class NoProof(Exception):
    """something the proof does not follow"""


def s32(x):
    return (x & ALL ^ 0x80000000) - 0x80000000


def bounds(lo, hi, kz=0, ko=0, ne=NONE):
    """(least, most, bits that are 0, bits that are 1, values it is not), each made to say what the others do"""
    while True:
        old = lo, hi, kz, ko
        if kz & ko:
            raise Never
        if kz >> 31:
            lo = max(lo, ko & MAX)
            hi = min(hi, ~kz & MAX)
        elif ko >> 31:
            lo = max(lo, s32(ko))
            hi = min(hi, s32(~kz))
        while lo in ne:
            lo += 1
        while hi in ne:
            hi -= 1
        if lo > hi:
            raise Never
        if lo >= 0 or hi < 0:                   # the bits above the first in which the two ends differ
            n = (lo ^ hi).bit_length()
            m = ALL >> n << n
            ko |= lo & m
            kz |= ~lo & m
        if (lo, hi, kz, ko) == old:
            return lo, hi, kz, ko, frozenset(x for x in ne if lo < x < hi) if ne else ne


def meet(a, b):
    if b is TOP or a is b:
        return a
    return bounds(max(a[0], b[0]), min(a[1], b[1]), a[2] | b[2], a[3] | b[3], a[4] | b[4] if len(a[4]) < 6 else a[4])


def hull(a, b):
    ne = frozenset(x for x in a[4] | b[4] if (x in a[4] or not a[0] <= x <= a[1]) and (x in b[4] or not b[0] <= x <= b[1]))
    return bounds(min(a[0], b[0]), max(a[1], b[1]), a[2] & b[2], a[3] & b[3], ne)


class Expr:
    """op: 'c' a constant, 's' a symbol, '+' (expression, constant), or an operation"""
    __slots__ = 'op a leaves depth base n'.split()


class State:
    def __init__(self, reg, mem, rng):
        self.reg, self.mem, self.rng, self.memo = reg, mem, rng, {}

    def copy(self):
        return State(dict(self.reg), dict(self.mem), dict(self.rng))


class Proof:
    STEPS, DEPTH = 1400000, 12

    def __init__(self, ins, va, word, tables=None, keys=48):
        self.ins, self.va, self.word, self.tables, self.KEYS = ins, va, word, tables or {}, keys
        self.all, self.count, self.ran, self.went = {}, 0, set(), set()
        self.pure = facts().pure if _facts else ()
        self.zero, self.sp = self.const(0), self.fresh()
        esc = [i.imm for i in ins if i.w >> 26 == 9 and i.rs == 29 and i.rt != 29]
        fr = next((-i.imm for i in ins[:40] if i.m == 'addiu' and i.rt == i.rs == 29 and i.imm < 0), 0)
        # offsets from the entry's sp: from here up a local's address is known elsewhere;
        # below the lowest saved register lies what callees get, which is theirs to change
        self.shared = min(esc) - fr if esc else 1 << 30
        self.given = min([i.imm - fr for i in ins if i.m == 'sw' and i.rs == 29 and (16 <= i.rt < 24 or i.rt in (30, 31))], default=1 << 30)
        if any(i.m in ('.word', 'eret') or i.m[0] == 'd' and i.m not in ('div', 'divu', 'div.s', 'div.d') or i.m in ('ld', 'sd', 'll', 'sc', 'lwu', 'cvt.l.s') for i in ins) or \
                any(i.w and 29 in (i.rs, i.rt, i.rd) and i.w >> 26 == 0 and i.kind != 'call' for i in ins):
            raise NoProof
        k = {0, 1, -1, MIN, MAX, 255, 256, 65535, 65536}
        for i in ins:
            if i.m in ('slti', 'sltiu', 'addiu', 'andi', 'ori'):
                x = i.imm if i.m not in ('andi', 'ori') else i.uimm
                k |= {x - 1, x, x + 1}
        self.steps_ = sorted(k)
        n = len(ins)
        self.lead = {0}
        for k, i in enumerate(ins):
            if i.kind == 'branch' or i.m == 'j':
                self.lead.add((i.target - va) // 4)
            if i.kind in ('branch', 'jump', 'ret'):
                self.lead.add(k + 2)
        for t in self.tables.values():
            self.lead |= {(x - va) // 4 for x in t}
        self.live = self._live(n)
        self.at = {}
        self.work = []
        self.left = self.STEPS
        self.arrive(0, State({0: self.zero, 29: self.sp}, {}, {}))
        while self.work:
            k, key = self.work.pop()
            self.at[k][key][3] = False
            try:
                self.walk(k, self.at[k][key][0].copy())
            except Never:                       # no machine is in that state: this path ends
                pass

    # -- expressions
    def make(self, op, *a):
        e = self.all.get((op, a))
        if e is None:
            e = Expr()
            e.op, e.a, e.base = op, a, TOP
            sub = [x for x in a if isinstance(x, Expr)]
            e.leaves = frozenset().union(*[x.leaves for x in sub]) if sub else NONE
            e.depth = 1 + max([x.depth for x in sub], default=0)
            self.count += 1
            e.n = self.count
            self.all[op, a] = e
        return e

    def const(self, x):
        x = s32(x)
        e = self.make('c', x)
        if e.base is TOP:
            e.base = bounds(x, x)
        return e

    def fresh(self, r=TOP):
        e = self.make('s', self.count + 1)
        e.leaves, e.base = frozenset([e]), r
        return e

    def ev(self, S, e):
        if e.op == 'c':
            return e.base
        r = S.memo.get(e)
        if r is None:
            r = e.base if e.op in ('s', 'at') else self.range(S, e)
            k = S.rng.get(e)
            if k is not None:
                r = meet(r, k)
            S.memo[e] = r
        return r

    def range(self, S, e):
        op, a = e.op, e.a
        x = self.ev(S, a[0])
        if op == '+':
            k = a[1]
            tz = min(_low0(x), (k & -k).bit_length() - 1 if k else 32)
            if x[0] + k < MIN or x[1] + k > MAX:
                if not (x[0] + k > MAX or x[1] + k < MIN):
                    return bounds(MIN, MAX, (1 << tz) - 1)
                d = -(1 << 32) if x[0] + k > MAX else 1 << 32
                return bounds(x[0] + k + d, x[1] + k + d, (1 << tz) - 1)
            return bounds(x[0] + k, x[1] + k, (1 << tz) - 1, 0, frozenset(v + k for v in x[4]))
        if op == 'sext':
            n = a[1]
            m, h = (1 << n) - 1, 1 << (n - 1)
            if -h <= x[0] and x[1] < h:
                return x
            z = x[2] & m | (ALL ^ m if x[2] & h else 0)
            o = x[3] & m | (ALL ^ m if x[3] & h else 0)
            return bounds(-h, h - 1, z, o)
        if op == 'sll':
            k = a[1]
            z, o = (x[2] << k | (1 << k) - 1) & ALL, x[3] << k & ALL
            if x[0] << k >= MIN and x[1] << k <= MAX:
                return bounds(x[0] << k, x[1] << k, z, o, frozenset(v << k for v in x[4]))
            return bounds(MIN, MAX, z, o)
        if op == 'sra':
            k = a[1]
            return bounds(x[0] >> k, x[1] >> k)
        if op == 'srl':
            k = a[1]
            if x[0] >= 0:
                return bounds(x[0] >> k, x[1] >> k)
            return bounds(0, ALL >> k, x[2] >> k | (ALL ^ ALL >> k), x[3] >> k) if k else x
        y = self.ev(S, a[1])
        if op == 'and':
            return bounds(MIN, min(x[1], y[1]) if x[0] >= 0 and y[0] >= 0 else x[1] if x[0] >= 0 else y[1] if y[0] >= 0 else MAX, x[2] | y[2], x[3] & y[3])
        if op == 'or':
            return bounds(max(x[0], y[0]) if x[0] >= 0 and y[0] >= 0 else MIN, MAX, x[2] & y[2], x[3] | y[3])
        if op == 'xor':
            return bounds(MIN, MAX, x[2] & y[2] | x[3] & y[3], x[2] & y[3] | x[3] & y[2])
        if op == 'nor':
            return bounds(MIN, MAX, x[3] | y[3], x[2] & y[2])
        if op == 'add':
            z = (1 << min(_low0(x), _low0(y))) - 1
            if x[0] + y[0] >= MIN and x[1] + y[1] <= MAX:
                return bounds(x[0] + y[0], x[1] + y[1], z)
            return bounds(MIN, MAX, z)
        if op == 'sub':
            z = (1 << min(_low0(x), _low0(y))) - 1
            # x less a part of x: x >> n, x & m, x / n
            if x[0] >= 0 and (a[1].op in ('sra', 'srl', 'srav', 'srlv', 'and') and a[0] in a[1].a[:2] and (a[1].op == 'and' or a[1].a[0] is a[0])):
                return bounds(0, x[1], z)
            if x[0] - y[1] >= MIN and x[1] - y[0] <= MAX:
                return bounds(x[0] - y[1], x[1] - y[0], z)
            return bounds(MIN, MAX, z)
        if op in ('srav', 'srlv'):
            if x[0] >= 0:
                return bounds(0, x[1])
            return TOP if op == 'srlv' else bounds(min(x[0], 0), max(x[1], 0))
        if op == 'mul':
            p = [u * v for u in x[:2] for v in y[:2]]
            z = (1 << min(32, _low0(x) + _low0(y))) - 1
            if min(p) >= MIN and max(p) <= MAX:
                return bounds(min(p), max(p), z)
            return bounds(MIN, MAX, z)
        if op in ('div', 'divu') and x[0] >= 0 and y[0] >= 1:
            return bounds(x[0] // y[1], x[1] // y[0])
        if op == 'divu' and y[0] >= 2:
            return bounds(0, ALL // y[0])
        if op in ('rem', 'remu') and y[0] >= 1:
            if x[0] >= 0:
                return bounds(0, min(x[1], y[1] - 1))
            return bounds(0 if op == 'remu' else 1 - y[1], y[1] - 1)
        if op == 'slt':
            return ONE if x[1] < y[0] else ZERO if x[0] >= y[1] else BOOL
        if op == 'sltu':
            if x[0] >= 0 and y[0] >= 0 or x[1] < 0 and y[1] < 0:
                return ONE if x[1] < y[0] else ZERO if x[0] >= y[1] else BOOL
            return ONE if x[0] >= 0 and y[1] < 0 else ZERO if x[1] < 0 and y[0] >= 0 else BOOL
        return TOP

    def narrow(self, S, e, r):
        """in S, e is within r: what follows for what e is made of"""
        old = self.ev(S, e)
        new = meet(old, r)
        if new == old:
            return
        S.rng[e] = new
        S.memo = {}
        op, a = e.op, e.a
        lo, hi, kz, ko, ne = new
        go = self.narrow
        if op == '+':
            k = a[1]
            if lo - k >= MIN and hi - k <= MAX:
                go(S, a[0], bounds(lo - k, hi - k, 0, 0, frozenset(x - k for x in ne)))
        elif op == 'sext':
            m = (1 << a[1] - 1) - 1
            go(S, a[0], bounds(MIN, MAX, kz & m, ko & m))
            x = self.ev(S, a[0])
            if x[0] >= 0 and lo >= 0 and x[1] <= 2 * m + 1:
                go(S, a[0], bounds(lo, hi))
        elif op == 'sll':
            k = a[1]
            go(S, a[0], bounds(MIN, MAX, kz >> k, ko >> k))
            x = self.ev(S, a[0])
            if x[0] << k >= MIN and x[1] << k <= MAX:
                go(S, a[0], bounds(-(-lo >> k), hi >> k, 0, 0, frozenset(v >> k for v in ne if v & (1 << k) - 1 == 0)))
        elif op == 'sra' or op == 'srl' and self.ev(S, a[0])[0] >= 0:
            k = a[1]
            go(S, a[0], bounds(max(MIN, lo << k), min(MAX, (hi << k) + (1 << k) - 1)))
        elif op == 'srl':
            go(S, a[0], bounds(MIN, MAX, kz << a[1] & ALL, ko << a[1] & ALL))
        elif op == 'and':
            for x, y in (a, a[::-1]):
                m = self.ev(S, y)
                go(S, x, bounds(MIN, MAX, kz & m[3], ko))
                if (lo > 0 or 0 in ne) and ~m[2] & ALL and (~m[2] & ALL) & (~m[2] & ALL) - 1 == 0:
                    go(S, x, bounds(MIN, MAX, 0, ~m[2] & ALL))
        elif op == 'or':
            for x, y in (a, a[::-1]):
                go(S, x, bounds(MIN, MAX, kz, ko & self.ev(S, y)[2]))
        elif op == 'xor':
            y = self.ev(S, a[1])
            if a[1].op == 'c':
                c = a[1].a[0]
                go(S, a[0], bounds(MIN, MAX, kz & y[2] | ko & y[3], ko & y[2] | kz & y[3], frozenset([c]) if 0 in ne or lo > 0 or hi < 0 else NONE))
        elif op == 'add' or op == 'sub':
            x, y = self.ev(S, a[0]), self.ev(S, a[1])
            if op == 'add' and x[0] + y[0] >= MIN and x[1] + y[1] <= MAX:
                go(S, a[0], _clip(lo - y[1], hi - y[0]))
                go(S, a[1], _clip(lo - x[1], hi - x[0]))
            elif op == 'sub' and x[0] - y[1] >= MIN and x[1] - y[0] <= MAX:
                go(S, a[0], _clip(lo + y[0], hi + y[1]))
                go(S, a[1], _clip(x[0] - hi, x[1] - lo))
            elif op == 'sub' and lo == hi == 0:
                go(S, a[0], y)
                go(S, a[1], x)
        elif op == 'mul' and (lo > 0 or 0 in ne or hi < 0):
            for x in a:
                go(S, x, NOT0)
        elif op in ('slt', 'sltu') and lo == hi:
            x, y = self.ev(S, a[0]), self.ev(S, a[1])
            plain = op == 'slt' or x[0] >= 0 and y[0] >= 0
            if plain and lo:
                go(S, a[0], _clip(MIN, y[1] - 1))
                go(S, a[1], _clip(x[0] + 1, MAX))
            elif plain:
                go(S, a[0], _clip(y[0], MAX))
                go(S, a[1], _clip(MIN, x[1]))
            elif lo and y[0] >= 0:                      # below something not negative, unsigned
                go(S, a[0], _clip(0, y[1] - 1))
            elif lo and x[1] < 0:
                go(S, a[1], _clip(x[0] + 1, -1))

    # -- one operation, in a state
    def do(self, S, op, x, y=None):
        """the expression for op of x and y (y: an Expr, or a number for '+', shifts and 'sext')"""
        c = self.const
        rx = self.ev(S, x)
        if rx[0] == rx[1] and x.op != 'c':
            x = c(rx[0])
        if isinstance(y, Expr):
            ry = self.ev(S, y)
            if ry[0] == ry[1] and y.op != 'c':
                y = c(ry[0])
            if x.op == 'c' and op in ('add', 'and', 'or', 'xor', 'nor', 'mul'):
                x, y = y, x
            k = y.a[0] if y.op == 'c' else None
            if op == 'add' and k is not None:
                return self.do(S, '+', x, k)
            if op == 'sub' and k is not None:
                return self.do(S, '+', x, -k)
            if op == 'sub' and x is y or op == 'xor' and x is y:
                return self.zero
            if op in ('and', 'or') and x is y:
                return x
            if op in ('slt', 'sltu') and x is y:
                return self.zero
            if op == 'or' and k == 0 or op == 'xor' and k == 0:
                return x
            if op in ('sllv', 'srlv', 'srav') and k is not None:
                return self.do(S, op[:3], x, k & 31)
            if op == 'and' and k is not None:
                rx = self.ev(S, x)
                if ALL & ~(k | rx[2]) == 0:             # nothing is masked off
                    return x
                if x.op == 'and' and x.a[1].op == 'c':
                    return self.do(S, 'and', x.a[0], c(k & x.a[1].a[0]))
                if x.op == 'sext' and 0 <= k < 1 << x.a[1]:
                    return self.do(S, 'and', x.a[0], y)
            if op == 'add':                             # the constants outside, so that places can be told apart
                kx, ky = 0, 0
                if x.op == '+':
                    x, kx = x.a
                if y.op == '+':
                    y, ky = y.a
                if x.n > y.n:
                    x, y = y, x
                if kx or ky:
                    return self.do(S, '+', self.do(S, 'add', x, y), kx + ky)
            if op == 'sub' and x.op == '+' and y.op == '+' and x.a[0] is y.a[0]:
                return c(x.a[1] - y.a[1])
            if op == 'sub' and x.op == '+' and x.a[0] is y:
                return c(x.a[1])
            if op in ('and', 'or', 'xor', 'nor', 'mul') and k is None and x.n > y.n:
                x, y = y, x
        else:
            if op == '+':
                y = s32(y)
                if x.op == '+':
                    x, y = x.a[0], s32(x.a[1] + y)
                if x.op == 'c':
                    return c(x.a[0] + y)
                if y == 0:
                    return x
            elif op in ('sll', 'srl', 'sra'):
                if y == 0:
                    return x
                if op == 'sra' and x.op == 'sll' and x.a[1] == y and y in (16, 24):
                    return self.do(S, 'sext', x.a[0], 32 - y)
                if op == 'srl' and x.op == 'sll' and x.a[1] == y:
                    return self.do(S, 'and', x.a[0], c(ALL >> y))
                if op == 'srl' and self.ev(S, x)[0] >= 0:
                    op = 'sra'
            elif op == 'sext':
                if -1 << y - 1 <= rx[0] and rx[1] < 1 << y - 1:
                    return x
                if x.op == 'and' and x.a[1].op == 'c' and x.a[1].a[0] & (1 << y) - 1 == (1 << y) - 1:
                    return self.do(S, 'sext', x.a[0], y)
        e = self.make(op, x, y)
        r = self.ev(S, e)
        if r[0] == r[1]:
            return c(r[0])
        if e.depth > self.DEPTH or len(e.leaves) > 10:
            return self.fresh(r)
        return e

    def get(self, S, r):
        e = S.reg.get(r)
        if e is None:
            e = S.reg[r] = self.fresh()
        return e

    # -- memory: {(what the address is reckoned from or None, offset, width): the bits, as a number not negative}
    @staticmethod
    def place(e):
        return e.a if e.op == '+' else (None, e.a[0]) if e.op == 'c' else (e, 0)

    def local(self, root, off):
        return root is self.sp and off < self.shared

    def load(self, S, e, w, signed):
        root, off = self.place(e)
        if root is None:
            v = self.word(off & ALL & ~3)
            if v is not None and w <= 4:
                v = v >> 8 * (4 - w - (off & 3)) & (1 << 8 * w) - 1
                return self.const(v - (1 << 8 * w) if signed and v >> 8 * w - 1 else v)
            if not 0x80000000 <= off & ALL < 0x80800000:
                return self.fresh(bounds(-1 << 8 * w - 1, (1 << 8 * w - 1) - 1) if signed and w < 4 else bounds(0, (1 << 8 * w) - 1) if w < 4 else TOP)
        x = S.mem.get((root, off, w))
        if x is None:
            if w == 4 and root is not None and root.op == 'sll':        # a jump table's: the address is kept
                x = self.make('at', e, self.count)
                x.leaves |= {x}
            else:
                x = self.fresh(bounds(0, (1 << 8 * w) - 1) if w < 4 else TOP)
            S.mem[root, off, w] = x
        return self.do(S, 'sext', x, 8 * w) if signed and w < 4 else x

    def store(self, S, e, w, x, back=0):
        root, off = self.place(e)
        mine = self.local(root, off)
        for q in list(S.mem):
            r, o, n = q
            if r is root:
                gone = o < off + w and off - back < o + n
            elif self.local(r, o) or mine:
                gone = False
            else:
                gone = True
            if gone:
                del S.mem[q]
        if x is not None and (root is not None or 0x80000000 <= off & ALL < 0x80800000):
            S.mem[root, off, w] = x if w >= 4 else self.do(S, 'and', x, self.const((1 << 8 * w) - 1))

    def call(self, S, to):
        for q in list(S.mem):
            if q[0] is self.sp and q[1] < self.given or not (to in self.pure or self.local(*q[:2])):
                del S.mem[q]
        for r in list(S.reg):
            if r and not (16 <= r < 24 or r in (28, 29, 30)):
                del S.reg[r]

    # -- the walk
    def step(self, S, i):
        op, m, w = i.w >> 26, i.m, i.w
        if not w:
            return
        R = lambda r: self.get(S, r)

        def put(d, e):
            if d:
                S.reg[d] = e
        if op == 0:
            if m == 'move':
                put(i.rd, R(i.rs))
            elif m in ('sll', 'srl', 'sra'):
                put(i.rd, self.do(S, m, R(i.rt), i.sa))
            elif m in ('sllv', 'srlv', 'srav'):
                put(i.rd, self.do(S, m, R(i.rt), R(i.rs)))
            elif m in ('addu', 'subu', 'add', 'sub', 'and', 'or', 'xor', 'nor', 'slt', 'sltu'):
                put(i.rd, self.do(S, m[:3] if m in ('addu', 'subu') else m, R(i.rs), R(i.rt)))
            elif m in ('mult', 'multu'):
                S.reg[33] = self.do(S, 'mul', R(i.rs), R(i.rt))
                S.reg[32] = self.fresh()
            elif m in ('div', 'divu'):
                x, y = R(i.rs), R(i.rt)
                u = 'u' if m == 'divu' else ''
                S.reg[33] = self.make_(S, 'div' + u, x, y)
                S.reg[32] = self.make_(S, 'rem' + u, x, y)
            elif m in ('mfhi', 'mflo'):
                put(i.rd, R(32 if m == 'mfhi' else 33))
            elif m in ('mthi', 'mtlo'):
                S.reg[32 if m == 'mthi' else 33] = R(i.rs)
            elif m not in ('break', 'sync'):
                raise NoProof
        elif op == 9 or op == 8:
            put(i.rt, self.do(S, '+', R(i.rs), i.imm))
        elif op in (10, 11):
            put(i.rt, self.do(S, 'slt' if op == 10 else 'sltu', R(i.rs), self.const(i.imm)))
        elif op in (12, 13, 14):
            put(i.rt, self.do(S, ('and', 'or', 'xor')[op - 12], R(i.rs), self.const(i.uimm)))
        elif op == 15:
            put(i.rt, self.const(i.uimm << 16))
        elif i.kind == 'load':
            e = self.do(S, '+', R(i.rs), i.imm)
            if m in ('lb', 'lbu', 'lh', 'lhu', 'lw'):
                put(i.rt, self.load(S, e, mips.WIDTH[m], m in ('lb', 'lh')))
            elif m in ('lwl', 'lwr'):
                put(i.rt, self.fresh())
        elif i.kind == 'store':
            e = self.do(S, '+', R(i.rs), i.imm)
            if m in ('sb', 'sh', 'sw'):
                self.store(S, e, mips.WIDTH[m], R(i.rt))
            elif m in ('swl', 'swr'):
                self.store(S, e, 4, None, 3)
            else:
                self.store(S, e, mips.WIDTH[m], None)
        elif op == 17:
            if i.rs == 0 or i.rs == 2:
                put(i.rt, self.fresh())
        elif op == 16:
            if i.rs == 0:
                put(i.rt, self.fresh())
        elif m != 'cache':
            raise NoProof

    def make_(self, S, op, x, y):
        rx, ry = self.ev(S, x), self.ev(S, y)
        if rx[0] == rx[1] and ry[0] == ry[1] and rx[0] >= 0 and ry[0] > 0:
            return self.const(rx[0] // ry[0] if op[:3] == 'div' else rx[0] % ry[0])
        e = self.make(op, x, y)
        return self.fresh(self.ev(S, e)) if e.depth > self.DEPTH else e

    def differ(self, S, x, y):
        """an expression that is 0 when x and y are equal"""
        return self.do(S, 'sub', x, y) if x.n < y.n or y.op == 'c' else self.do(S, 'sub', y, x)

    def branch(self, S, i, taken):
        """S narrowed to the branch going that way, or Never"""
        m, x = i.m, self.get(S, i.rs)
        if m.startswith('bc1'):
            return
        if m.endswith('l') and m not in ('bl',):
            m = m[:-1]
        if m in ('beq', 'bne', 'b'):
            y = self.get(S, i.rt)
            if taken == (m != 'bne'):
                if x is y:
                    return
                self.narrow(S, x, self.ev(S, y))
                self.narrow(S, y, self.ev(S, x))
                self.narrow(S, self.differ(S, x, y), ZERO)
            else:
                if x is y:
                    raise Never
                for a, b in ((x, y), (y, x)):
                    r = self.ev(S, b)
                    if r[0] == r[1]:
                        self.narrow(S, a, bounds(MIN, MAX, 0, 0, frozenset([r[0]])))
                self.narrow(S, self.differ(S, x, y), NOT0)
            return
        r = {'bgez': (0, MAX), 'bltz': (MIN, -1), 'bgtz': (1, MAX), 'blez': (MIN, 0)}[m]
        if not taken:
            r = {'bgez': (MIN, -1), 'bltz': (0, MAX), 'bgtz': (MIN, 0), 'blez': (1, MAX)}[m]
        self.narrow(S, x, bounds(*r))

    def walk(self, k, S):
        ins, n = self.ins, len(self.ins)
        while True:
            if k >= n:
                return
            self.left -= 1
            if self.left < 0:
                raise NoProof
            i = ins[k]
            self.ran.add(k)
            if i.kind in ('branch', 'jump', 'ret', 'call'):
                slot = ins[k + 1] if k + 1 < n else None
                if slot is not None and slot.kind in ('branch', 'jump', 'ret', 'call'):
                    raise NoProof
                if i.kind == 'call':
                    if i.m in ('bltzal', 'bgezal'):
                        raise NoProof
                    if slot is not None:
                        self.ran.add(k + 1)
                        self.step(S, slot)
                    self.call(S, i.target)
                    k += 2
                    if k in self.lead:
                        return self.arrive(k, S)
                    continue
                if i.kind == 'branch':
                    for taken in (True, False):
                        T = S.copy()
                        try:
                            self.branch(T, i, taken)
                            for e in T.rng:             # does all that is known still go together?
                                self.ev(T, e)
                            self.went.add((k, 2 if taken else 1))
                            if slot is not None and (taken or i.m[-1] != 'l' or i.m == 'bl'):
                                self.ran.add(k + 1)
                                self.step(T, slot)
                        except Never:
                            continue
                        self.arrive((i.target - self.va) // 4 if taken else k + 2, T)
                    return
                ran = S
                to = []
                if i.kind == 'ret':
                    pass
                elif i.m == 'j':
                    to = [(i.target - self.va) // 4]
                else:
                    to = self.jumps(S, k, i)
                if slot is not None:
                    self.ran.add(k + 1)
                    self.step(ran, slot)
                for t in to:
                    self.arrive(t, ran.copy())
                return
            if i.m == 'break':
                return
            self.step(S, i)
            k += 1
            if k in self.lead:
                return self.arrive(k, S)

    def jumps(self, S, k, i):
        if k in self.tables:
            return sorted({(x - self.va) // 4 for x in self.tables[k]})
        e = self.get(S, i.rs)
        if e.op == 'c' and 0 <= (e.a[0] & ALL) - self.va < 4 * len(self.ins):
            k = ((e.a[0] & ALL) - self.va) // 4
            self.lead.add(k)
            return [k]
        if e.op != 'at':
            raise NoProof
        root, off = self.place(e.a[0])
        r = self.ev(S, root) if root is not None else ZERO
        if r[1] - r[0] > 4096:
            raise NoProof
        out = set()
        for x in range(r[0], r[1] + 1, 4):
            v = self.word(x + off & ALL)
            if v is None or not 0 <= v - self.va < 4 * len(self.ins) or v & 3:
                raise NoProof
            out.add((v - self.va) // 4)
        self.lead |= out
        return sorted(out)

    # -- where ways meet
    def _live(self, n):
        """registers that may still be read, by leader: the others need not be told apart"""
        use, kill = [0] * n, [0] * n
        for k, i in enumerate(self.ins):
            op = i.w >> 26
            if not i.w:
                continue
            if op == 0:
                use[k] = 1 << i.rs | 1 << i.rt
                kill[k] = 1 << i.rd
                if i.m in ('mult', 'multu', 'div', 'divu'):
                    kill[k] = 3 << 32
                elif i.m in ('mfhi', 'mflo'):
                    use[k] = 1 << (32 if i.m == 'mfhi' else 33)
                elif i.kind == 'ret':
                    use[k] |= 1 << 2 | 1 << 3
                    kill[k] = 0
                elif i.kind == 'call':
                    use[k] |= 0xF0
                    kill[k] = 0
            elif i.kind == 'call':
                use[k] = 0xF0
            elif i.kind == 'branch':
                use[k] = 1 << i.rs | 1 << i.rt
            elif i.kind == 'store' or i.m in ('lwl', 'lwr'):
                use[k] = 1 << i.rs | 1 << i.rt
            elif op == 17:
                use[k] = 1 << i.rt if 4 <= i.rs < 8 else 0
                kill[k] = 1 << i.rt if i.rs < 4 else 0
            else:
                use[k] = 1 << i.rs
                kill[k] = 0 if op in (49, 53, 16) else 1 << i.rt
        live = [0] * (n + 2)
        every = sorted(self.lead)
        more = True
        while more:
            more = False
            for k in range(n - 1, -1, -1):
                i = self.ins[k]
                if i.kind == 'ret':
                    out = 0
                elif i.kind == 'branch' or i.m == 'j':
                    t = (i.target - self.va) // 4
                    out = (live[t] if 0 <= t < n else ALL) | (0 if i.m in ('b', 'j') else live[k + 2])
                elif i.kind == 'jump':
                    out = 0
                    for x in ([(x - self.va) // 4 for x in self.tables[k]] if k in self.tables else every):
                        out |= live[x] if 0 <= x < n else 0
                else:
                    out = live[k + 1]
                if i.kind in ('branch', 'jump', 'ret') and k + 1 < n:           # the slot runs before what follows
                    out = out & ~kill[k + 1] | use[k + 1]
                new = out & ~kill[k] | use[k]
                if new & ~live[k]:
                    live[k] |= new
                    more = True
        return live

    def arrive(self, k, S):
        if k >= len(self.ins) or k < 0:
            raise NoProof
        self.left -= len(S.reg) + len(S.mem) + len(S.rng)       # what meeting costs, in steps
        S.memo = {}
        try:
            live = self.live[k]
            for r in list(S.reg):
                e = S.reg[r]
                if r and r != 29 and not live >> r & 1:
                    del S.reg[r]
                elif e.op != 'c':
                    v = self.ev(S, e)
                    if v[0] == v[1]:
                        S.reg[r] = self.const(v[0])
            for q, e in S.mem.items():
                if e.op != 'c':
                    v = self.ev(S, e)
                    if v[0] == v[1]:
                        S.mem[q] = self.const(v[0])
            for e in S.rng:
                self.ev(S, e)
        except Never:
            return
        keep = set()
        for e in list(S.reg.values()) + list(S.mem.values()) + [q[0] for q in S.mem if q[0] is not None]:
            keep |= e.leaves
        S.rng = {e: r for e, r in S.rng.items() if e.leaves <= keep}
        key = tuple(sorted((r, e.a[0]) for r, e in S.reg.items() if e.op == 'c')) + \
            tuple(sorted((q[1], q[2], e.a[0]) for q, e in S.mem.items() if e.op == 'c' and (q[0] is None or q[0] is self.sp)))
        here = self.at.setdefault(k, {})
        if key not in here and len(here) >= self.KEYS:
            key = None
        old = here.get(key)
        if old is None:
            here[key] = [S, frozenset(), 0, True]
            self.work.append((k, key))
            return
        J, bound, n, queued = old
        try:
            new, bound, changed = self.join(J, S, bound, n > 3)
        except Never:                           # what S knows contradicts itself: no machine gets here so
            return
        if changed:
            here[key] = [new, bound, n + 1, True]
            if not queued:
                self.work.append((k, key))

    def join(self, J, S, bound, widen):
        """one state for the two. bound: the symbols this place stands for a value
        of its own with; what still names one of them speaks of the last time round"""
        N, pair, mine = State({}, {}, {}), {}, set()

        def both(a, b):
            ra, r = self.ev(J, a), hull(self.ev(J, a), self.ev(S, b))
            if widen and r != ra:
                lo, hi, z, o, ne = r
                if lo < ra[0]:
                    lo = max(x for x in self.steps_ if x <= lo)
                if hi > ra[1]:
                    hi = min(x for x in self.steps_ if x >= hi)
                r = bounds(lo, hi, z if z == ra[2] else 0, o if o == ra[3] else 0, ne if ne == ra[4] else NONE)
            return r

        def one(a, b):
            if a is b and not a.leaves & bound:
                return a
            e = pair.get((a, b))
            if e is None:
                e = a if a in bound and a not in mine else self.fresh()
                mine.add(e)
                pair[a, b] = e
                r = both(a, b)
                if r != TOP:
                    N.rng[e] = r
            return e
        for r in J.reg.keys() & S.reg.keys():
            N.reg[r] = one(J.reg[r], S.reg[r])
        for q in J.mem.keys() & S.mem.keys():
            if q[0] is None or not q[0].leaves & bound:
                N.mem[q] = one(J.mem[q], S.mem[q])
        for e in J.rng:
            if e not in N.rng and not e.leaves & bound:
                r = both(e, e)
                if r != TOP:
                    N.rng[e] = r
        changed = N.reg != J.reg or N.mem != J.mem or N.rng != {e: r for e, r in J.rng.items() if r != TOP}
        return N, frozenset(mine), changed


def fixed(a):
    """the word the original's constants hold there, or None"""
    return rom.words(a, 1)[0] if RODATA <= a < rom.IMAGE_END else None


def constant(t, a):
    """the same for a compiled function"""
    k = (a - DATA) // 4
    return t['data'][k] if t.get('data') and 0 <= k < min(len(t['data']), t.get('constants', 1 << 20)) else fixed(a)


def proof(ins, va, word, tables, ks, ws):
    """-> (the instructions ks, the ways ws (branch, 1 on or 2 taken)) that are
    not proven impossible. Where the proof fails, nothing is."""
    for keys in (6, 48):                # telling more states apart takes longer
        try:
            p = Proof(ins, va, word, tables, keys)
        except (NoProof, Never, RecursionError):
            continue
        ks, ws = ks & p.ran, ws & p.went
        if not ks and not ws:
            break
    return ks, ws


def _low0(r):
    """how many low bits are 0"""
    z = ~r[2] & ALL
    return (z & -z).bit_length() - 1 if z else 32


def _clip(lo, hi):
    return bounds(max(lo, MIN), min(hi, MAX))


ZERO, ONE, BOOL, NOT0 = bounds(0, 0), bounds(1, 1), bounds(0, 1), (MIN, MAX, 0, 0, frozenset([0]))


# ---------------------------------------------------------------- what is read
# Bits demanded, backwards: which bits of a function's arguments it reads, and
# which bits of a function's result its callers read.
HI, LO, FCC, SLOT = 64, 65, 66, 1000
CLOBBER = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 24, 25, HI, LO] + [32 + k for k in range(20)]


def _low(d):
    return (1 << d.bit_length()) - 1


def _frame(f):
    return next((-i.imm for i in f.ins[:40] if i.m == 'addiu' and i.rt == i.rs == 29 and i.imm < 0), 0)


def _escapes(f, fr):
    """the lowest stack offset whose address the function forms, or None"""
    e = [i.imm for i in f.ins if i.m == 'addiu' and i.rs == 29 and i.rt != 29]
    return (min(e) if e else None), [k for k in e if k >= fr]


def _blocks(f):
    """-> [(first, end, branch or None, [successors], falls)] by index, delay
    slots inside the block of their branch"""
    n, base = len(f.ins), f.va
    tab = {k: t for k, _, t in f.tables}
    lead = {0}
    for k, i in enumerate(f.ins):
        t = [i.target] if i.kind == 'branch' or i.m == 'j' else tab.get(k, [])
        lead |= {(x - base) // 4 for x in t if base <= x < base + 4 * n}
        if i.kind in ('branch', 'jump', 'ret'):
            lead.add(k + 2)
    lead = sorted(x for x in lead if x < n)
    out = []
    for j, a in enumerate(lead):
        e = lead[j + 1] if j + 1 < len(lead) else n
        br = next((k for k in range(a, e) if f.ins[k].kind in ('branch', 'jump', 'ret')), None)
        if br is None:
            out.append((a, e, None, [e] if e < n else []))
            continue
        i = f.ins[br]
        t = [i.target] if i.kind == 'branch' or i.m == 'j' else tab.get(br, [])
        s = [(x - base) // 4 for x in t if base <= x < base + 4 * n]
        if i.kind == 'branch' and i.m != 'b' and br + 2 < n:
            s.append(br + 2)
        out.append((a, br, br, s))
    return out


NONNEG = 'not negative'


def _value(i, S):
    """(register, what is known of its value after i): a set of constants, that
    it is not negative, or nothing (None)"""
    op, m = i.w >> 26, i.m
    if not i.w or i.kind in ('store', 'branch', 'ret', 'jump') or op in (49, 53) or op == 17 and i.rs > 2 or op == 16 and i.rs == 4:
        return 0, None
    d = i.rd if op == 0 else i.rt
    a, v = S.get(i.rs), None
    s32 = lambda x: (x & 0xffffffff ^ 0x80000000) - 0x80000000
    if m == 'move':
        v = a
    elif m == 'addiu' and isinstance(a, frozenset):
        v = frozenset(s32(x + i.imm) for x in a)
    elif m == 'ori' and i.rs == 0:
        v = frozenset([i.uimm])
    elif m == 'lui':
        v = frozenset([s32(i.uimm << 16)])
    elif m in ('sll', 'sra') and isinstance(S.get(i.rt), frozenset):
        v = frozenset(s32(x << i.sa) if m == 'sll' else x >> i.sa for x in S[i.rt])
    elif m == 'sra' and S.get(i.rt) == NONNEG or m == 'srl' and i.sa or m in ('lbu', 'lhu', 'andi', 'slti', 'sltiu', 'slt', 'sltu'):
        v = NONNEG
    return d, v


def _join(a, b):
    out = {}
    for r in a.keys() & b.keys():
        x, y = a[r], b[r]
        if x == y:
            out[r] = x
        elif NONNEG not in (x, y) and len(x | y) <= 64:
            out[r] = x | y
        elif all(v == NONNEG or min(v) >= 0 for v in (x, y)):
            out[r] = NONNEG
    return out


def _ways(i, S, tests):
    """-> [(taken, state)] for the ways a branch can go"""
    A = S.get(i.rs, None)
    out = []
    for taken in (True, False):
        T, can = dict(S), True
        if i.m in ('beq', 'bne', 'b'):
            eq = taken == (i.m != 'bne')
            for x, y in ((i.rs, i.rt), (i.rt, i.rs)):
                a, b = S.get(x), S.get(y)
                if isinstance(a, frozenset) and isinstance(b, frozenset) and len(b) == 1:
                    T[x] = frozenset(v for v in a if (v in b) == eq)
                    can &= bool(T[x])
                elif eq and x == 0 and b == NONNEG:
                    T[y] = frozenset([0])
            t = tests.get(i.rs)
            if t and i.rt == 0:                     # slti at, r, n and then beq/bne at, zero
                r, n = t
                a = S.get(r)
                if isinstance(a, frozenset):
                    T[r] = frozenset(v for v in a if (v < n) == (not eq))
                    can &= bool(T[r])
        elif i.m in ('bgez', 'bltz', 'bgtz', 'blez') and A is not None:
            holds = {'bgez': lambda v: v >= 0, 'bltz': lambda v: v < 0, 'bgtz': lambda v: v > 0, 'blez': lambda v: v <= 0}[i.m]
            if A == NONNEG:
                can = taken == (i.m == 'bgez') if i.m in ('bgez', 'bltz') else True
            else:
                T[i.rs] = frozenset(v for v in A if holds(v) == taken)
                can = bool(T[i.rs])
        if can:
            T[0] = frozenset([0])
            out.append((taken, T))
    return out


def traps(ins):
    """the traps of a division: break, and the test for 0x80000000 / -1, which does nothing else"""
    trap = {k for k, i in enumerate(ins) if i.m == 'break'}
    for k in list(trap):
        if k >= 4 and ins[k].w == 0x0006000D and ins[k - 1].w == 0 and ins[k - 2].m == 'bne' and ins[k - 2].rt == 1 \
                and ins[k - 3].w == 0x3C018000:
            trap |= {k - 1, k - 2}
    return trap


def reachable(f):
    """-> (the instructions something can reach, whether it can return, ways). A way
    is left out only when the values known to be in the registers (constants,
    counters that start and end at constants, bytes) rule it out. Last, the
    ways its branches can go: (branch, 1 on or 2 taken)."""
    bl = {b[0]: b for b in _blocks(f)}
    known, work, ins, ret, went = {0: {0: frozenset([0])}}, [0], set(), False, set()
    while work:
        a = work.pop()
        _, e, br, succ = bl[a]
        S, tests = dict(known[a]), {}

        def step(i):
            d, v = _value(i, S)
            if not d:
                return
            for r in [r for r, t in tests.items() if r == d or t[0] == d]:
                del tests[r]
            if i.m == 'slti' and i.rs != d:
                tests[d] = (i.rs, i.imm)
            if v is None:
                S.pop(d, None)
            else:
                S[d] = v
        k = a
        while k < (e if br is None else br):
            i = f.ins[k]
            if i.kind == 'call' and k + 1 < len(f.ins):
                step(f.ins[k + 1])
                for r in [r for r in S if r and not (16 <= r < 24 or r == 30)]:
                    del S[r]
                tests.clear()
                k += 2
                continue
            step(i)
            k += 1
        ins |= set(range(a, e))
        if br is None:
            out = [(x, S) for x in succ]
        else:
            i = f.ins[br]
            slot = f.ins[br + 1] if br + 1 < len(f.ins) else None
            ins |= {br} | ({br + 1} if slot else set())
            ret |= i.kind == 'ret'
            if i.kind == 'branch' and i.w >> 26 in (1, 4, 5, 6, 7) and i.m[-1] != 'l':
                to = (i.target - f.va) // 4
                taken = _ways(i, S, tests)
                ways = [(to if t else br + 2, T) for t, T in taken]
                went |= {(br, 2 if t else 1) for t, _ in taken}
                ways = [w for w in ways if w[0] in succ]
            else:
                ways = [(x, dict(S)) for x in succ]
                if i.kind == 'branch':
                    went |= {(br, 1), (br, 2)}
            out = []
            for x, S in ways:
                tests.clear()
                if slot is not None:
                    step(slot)
                out.append((x, S))
        for x, T in out:
            if x not in bl:
                continue
            new = _join(known[x], T) if x in known else T
            if x not in known or new != known[x]:
                known[x] = new
                work.append(x)
    trap = traps(f.ins)
    return ins - trap, ret, {(k, w) for k, w in went if k not in trap and (w == 2 or k + 2 not in trap)}


class Demand:
    def __init__(self, fs):
        self.f = {f.va: f for f in fs}
        self.arg = {f.va: {} for f in fs}               # variable -> bits read at entry
        self.ret = {f.va: [0, 0, 0, 0] for f in fs}     # bits of v0 v1 f0 f1 read by callers
        self.jmask, self.varargs, self.indirect = {}, set(), [0, 0, 0, 0]
        self.callers = collections.defaultdict(set)
        self.bl, self.fr, self.esc = {}, {}, {}
        for f in fs:
            self.bl[f.va] = _blocks(f)
            fr = self.fr[f.va] = _frame(f)
            self.esc[f.va], va = _escapes(f, fr)
            if va:
                self.varargs.add(f.va)
            for t in f.calls:
                self.callers[t].add(f.va)
            sure = self._sure(f) if any(i.m == 'jalr' for i in f.ins) else ()
            for k, i in enumerate(f.ins):
                if i.m == 'jalr':
                    self.jmask[i.pc] = self._given(f, k) | (k in sure)
        work, queued = collections.deque(f.va for f in reversed(fs)), {f.va for f in fs}
        while work:
            va = work.popleft()
            queued.discard(va)
            old = dict(self.arg[va])
            new, rets = self._scan(self.f[va])
            again = set()
            if new != old:
                self.arg[va] = new
                again |= self.callers[va]
            for t, r in rets.items():
                if t in self.ret and any(x & ~y for x, y in zip(r, self.ret[t])):
                    self.ret[t] = [x | y for x, y in zip(r, self.ret[t])]
                    again.add(t)
            for x in again - queued:
                queued.add(x)
                work.append(x)

    def _sure(self, f):
        """the calls at which a0 can be an argument: on every way there it was set
        since the last call, or is still the function's own. Elsewhere it is
        what some callee left in it."""
        bl = {b[0]: b for b in self.bl[f.va]}
        good, work, out = {0: True}, [0], {}

        def after(i, a0):
            d = i.rd if i.w >> 26 == 0 else i.rt if i.kind not in ('store', 'branch') and i.w >> 26 not in (17, 49, 53) else 0
            return a0 or bool(i.w) and d == 4
        while work:
            a = work.pop()
            _, e, br, succ = bl[a]
            a0, k = good[a], a
            while k < e:
                i = f.ins[k]
                if i.kind == 'call' and k + 1 < len(f.ins):
                    out[k] = after(f.ins[k + 1], a0)
                    a0, k = False, k + 2
                    continue
                a0, k = after(i, a0), k + 1
            if br is not None and br + 1 < len(f.ins):
                a0 = after(f.ins[br + 1], a0)
            for x in succ:
                if x in bl and (x not in good or good[x] and not a0):
                    good[x] = a0 and good.get(x, True)
                    work.append(x)
        return {k for k, g in out.items() if g}

    @staticmethod
    def _given(f, k):
        """argument registers an indirect call is given: those set since the
        last call or label before it, and a0 where _sure"""
        m = 0
        for j in [k + 1] + list(range(k - 1, max(-1, k - 14), -1)):
            if j >= len(f.ins):
                continue
            i = f.ins[j]
            if i.kind in ('call', 'ret', 'jump') or i.kind == 'branch':
                break
            d = i.rd if i.w >> 26 == 0 else i.rt if i.kind != 'store' and i.w >> 26 not in (17, 49, 53) else 0
            if i.w and 4 <= d < 8:
                m |= 1 << (d - 4)
        return m

    def _scan(self, f):
        bl, fr, esc = self.bl[f.va], self.fr[f.va], self.esc[f.va]
        first = {b[0]: n for n, b in enumerate(bl)}
        inn = [None] * len(bl)
        pred = collections.defaultdict(set)
        for n, b in enumerate(bl):
            for s in b[3]:
                if s in first:
                    pred[first[s]].add(n)
        work, inq = list(range(len(bl))), set(range(len(bl)))
        rets = {}
        while work:
            n = work.pop()
            inq.discard(n)
            a, e, br, succ = bl[n]
            D = {}
            for s in succ:
                x = inn[first[s]] if s in first else None
                if x:
                    for r, m in x.items():
                        D[r] = D.get(r, 0) | m
            if br is not None:
                i = f.ins[br]
                if i.kind == 'ret':
                    for r, m in zip((2, 3, 32, 33), self.ret[f.va]):
                        if m:
                            D[r] = D.get(r, 0) | m
                d = f.ins[br + 1] if br + 1 < len(f.ins) else None
                if d is not None:
                    if i.m[-1] == 'l' and i.kind == 'branch' and i.m != 'bl':
                        E = dict(D)
                        self._step(d, E, fr, esc)
                        for r, m in E.items():
                            D[r] = D.get(r, 0) | m
                    else:
                        self._step(d, D, fr, esc)
                self._step(i, D, fr, esc)
            k = e - 1
            while k >= a:
                i = f.ins[k]
                if k - 1 >= a and f.ins[k - 1].kind == 'call':
                    c = f.ins[k - 1]
                    self._call(f, c, D, fr, rets)
                    self._step(i, D, fr, esc)
                    if c.m == 'jalr':
                        D[c.rs] = ALL
                    k -= 2
                    continue
                self._step(i, D, fr, esc)
                k -= 1
            D.pop(0, None)
            D.pop(29, None)
            if D != inn[n]:
                inn[n] = D
                for p in pred[n]:
                    if p not in inq:
                        inq.add(p)
                        work.append(p)
        x = inn[0] or {}
        keep = {}
        for r, m in x.items():
            if m and (4 <= r < 8 or 44 <= r < 48 or r >= SLOT and 16 <= r - SLOT - fr < 48):
                keep[r - fr if r >= SLOT else r] = m
        return keep, rets

    def _call(self, f, c, D, fr, rets):
        r = [D.get(x, 0) for x in (2, 3, 32, 33)]
        for x in CLOBBER:
            D.pop(x, None)
        if c.m == 'jal':
            t = c.target
            if t in self.f:
                o = rets.setdefault(t, [0, 0, 0, 0])
                rets[t] = [x | y for x, y in zip(o, r)]
                for x, m in self.arg[t].items():
                    D[x] = D.get(x, 0) | m
                return
            m = 15
        else:
            self.indirect = [x | y for x, y in zip(self.indirect, r)]
            m = self.jmask[c.pc]
        for k in range(4):
            if m >> k & 1:
                D[4 + k] = ALL

    @staticmethod
    def _step(i, D, fr, esc):
        op, w = i.w >> 26, i.w
        if not w:
            return
        get = lambda r: D.get(r, 0)

        def need(r, m):
            if m:
                D[r] = D.get(r, 0) | m
        k = i.kind
        if k == 'load' or k == 'store':
            fp, wide = i.m[-2:] == 'c1', mips.WIDTH[i.m]
            if i.rs == 29:
                s, at = SLOT + (i.imm & ~3), i.imm & 3
                full = esc is not None and i.imm >= esc
                if wide == 8:
                    for q in (0, 1):
                        r = 32 + (i.rt | 1 if q == 0 else i.rt & 30) if fp else i.rt
                        if k == 'load':
                            need(s + 4 * q, D.pop(r, 0) if fp else get(r))
                        else:
                            need(r, ALL if full else D.pop(s + 4 * q, 0))
                    if k == 'load' and not fp:
                        D.pop(i.rt, None)
                    return
                sh = 32 - 8 * (at + wide) if wide < 4 else 0
                m = ALL if wide == 4 else ((1 << 8 * wide) - 1) << sh
                r = 32 + i.rt if fp else i.rt
                if i.m in ('lwl', 'lwr', 'swl', 'swr'):
                    need(s, ALL if k == 'load' else 0)
                    need(r, ALL)
                elif k == 'load':
                    d = D.pop(r, 0)
                    need(s, d if wide == 4 else m if d else 0)
                elif full:
                    need(r, m >> sh)
                else:
                    d = get(s)
                    need(r, (d & m) >> sh)
                    if d & ~m:
                        D[s] = d & ~m
                    else:
                        D.pop(s, None)
                return
            if k == 'load':
                if wide == 8 and fp:
                    D.pop(32 + (i.rt | 1), None)
                    D.pop(32 + (i.rt & 30), None)
                elif i.m not in ('lwl', 'lwr'):
                    D.pop(32 + i.rt if fp else i.rt, None)
            else:
                m = (1 << 8 * wide) - 1 if wide < 4 else ALL
                if fp and wide == 8:
                    need(32 + (i.rt | 1), ALL)
                    need(32 + (i.rt & 30), ALL)
                else:
                    need(32 + i.rt if fp else i.rt, m)
            need(i.rs, ALL)
            return
        if op == 0:
            n = i.m
            if n in ('jr', 'jalr'):
                if i.rs != 31:
                    need(i.rs, ALL)
                return
            if n in ('mult', 'multu', 'div', 'divu', 'dmult', 'dmultu', 'ddiv', 'ddivu'):
                h, l = D.pop(HI, 0), D.pop(LO, 0)
                m = ALL if h or 'd' in n else _low(l)
                need(i.rs, m)
                need(i.rt, m)
                return
            if n in ('mfhi', 'mflo'):
                need(HI if n == 'mfhi' else LO, D.pop(i.rd, 0))
                return
            if n in ('mthi', 'mtlo'):
                need(i.rs, D.pop(HI if n == 'mthi' else LO, 0))
                return
            if n in ('break', 'sync', 'syscall', '.word'):
                return
            d = D.pop(i.rd, 0)
            if not d:
                return
            if n == 'sll':
                need(i.rt, d >> i.sa)
            elif n == 'srl':
                need(i.rt, (d << i.sa) & ALL)
            elif n == 'sra':
                need(i.rt, (d << i.sa) & ALL | (0x80000000 if d.bit_length() + i.sa > 32 else 0))
            elif n in ('addu', 'subu', 'add', 'sub'):
                need(i.rs, _low(d))
                need(i.rt, _low(d))
            elif n in ('and', 'or', 'xor', 'nor', 'move'):
                need(i.rs, d)
                need(i.rt, d)
            else:
                need(i.rs, ALL)
                need(i.rt, ALL)
            return
        if k == 'branch' and op != 17:
            if op in (4, 5, 20, 21):
                need(i.rs, ALL)
                need(i.rt, ALL)
            else:
                need(i.rs, 0x80000000 if op == 1 else ALL)
            return
        if 8 <= op <= 15 or op in (24, 25):
            d = D.pop(i.rt, 0)
            if not d or op == 15:
                return
            need(i.rs, _low(d) if op in (8, 9) else d & i.uimm if op == 12 else d & ~i.uimm & ALL if op == 13
                 else d if op == 14 else ALL)
            return
        if op == 17:
            n = w & 63
            if i.rs == 0:
                need(32 + i.fs, D.pop(i.rt, 0))
            elif i.rs == 4:
                need(i.rt, D.pop(32 + i.fs, 0))
            elif i.rs == 2:
                D.pop(i.rt, None)
            elif i.rs == 6:
                need(i.rt, ALL)
            elif i.rs in (16, 17, 20):
                srcs = [i.fs] + ([i.ft] if n < 4 or n >= 48 else [])
                if n < 48:
                    dbl = i.rs == 17 and n < 32 and n not in (12, 13, 14, 15) or n == 33
                    ds = [i.fd | 1, i.fd & 30] if dbl else [i.fd]
                    if not any(D.pop(32 + r, 0) for r in ds):
                        return
                for r in srcs:
                    for q in ([r | 1, r & 30] if i.rs == 17 else [r]):
                        need(32 + q, ALL)
            return
        if op == 16:
            if i.rs == 0:
                D.pop(i.rt, None)
            elif i.rs == 4:
                need(i.rt, ALL)


def always_sets_v0(f):
    """does every path to a return set v0?"""
    bl = {b[0]: b for b in _blocks(f)}
    sets = lambda i: i.w and (i.kind == 'call' or (i.rd if i.w >> 26 == 0 else i.rt if i.kind != 'store' and
                                                   i.kind != 'branch' and i.w >> 26 not in (17, 49, 53) or
                                                   i.w >> 26 == 17 and i.rs == 0 else 0) == 2)
    seen, work = set(), [0]
    while work:
        a = work.pop()
        if a in seen or a not in bl:
            continue
        seen.add(a)
        _, e, br, s = bl[a]
        body = f.ins[a:e] + (f.ins[br:br + 2] if br is not None else [])
        if any(sets(i) for i in body):
            continue
        if br is not None and f.ins[br].kind == 'ret':
            return False
        work += s
    return True


class Facts:
    """What the machine code says about every function: cached by the hash of the tools."""

    def __init__(self):
        fs = codemap.load()
        d = Demand(fs)
        self.arg, self.ret, self.jmask, self.varargs, self.indirect = d.arg, d.ret, d.jmask, d.varargs, d.indirect
        self.callers = {k: sorted(v) for k, v in d.callers.items()}
        starts = {f.va for f in fs}
        self.taken = {a for f in fs for a in f.refs.values() if a in starts}
        self.taken |= set(rom.words(rom.TEXT_END, (RODATA - rom.TEXT_END) // 4)) & starts
        by = {f.va: f for f in fs}
        bad = {f.va for f in fs if f.lib and (any(i.w >> 26 == 16 or i.m in ('cache', 'eret', 'll', 'sc', '.word') for i in f.ins)
                                              or any(a >= 0xA0000000 for a in f.refs.values()))}
        more = True
        while more:
            more = {f.va for f in fs if f.lib and f.va not in bad and any(t in bad for t in f.calls)}
            bad |= more
        self.unfit = bad
        # those that store to their own frame only, and call none that do more
        pure = {f.va for f in fs if f.va not in bad and not any(
            i.kind == 'store' and i.rs != 29 or i.m in ('jalr', 'cache') or i.kind == 'jump' and i.m == 'j' for i in f.ins)}
        more = True
        while more:
            more = {va for va in pure if any(t not in pure for t in by[va].calls)}
            pure -= more
        self.pure = pure
        self.never = {va for va, f in by.items() if not reachable(f)[1]}
        W = infer.load()
        self.kind, self.through = {}, {}
        for f in fs:
            for r in range(4):
                n = W.key.get(('arg', f.va, r))
                if n is None:
                    continue
                n = W.find(n)
                off = sorted({o & ~3 for o, x in n.fields.items() if 0 <= o < 0x400 and not x['strides'] and
                              any(u in mips.LOADS for u in x['use'])})
                self.through.setdefault(f.va, []).extend(r << 16 | o for o in off)
                at = [x[1] for x in n.roots if x[0] == 'at' and x[1] < rom.BSS_END]
                if n.kind == 'player' or infer.PLAYERS[0] in at:
                    self.kind[f.va, r] = ('player', 0)
                elif n.kind == 'object':
                    self.kind[f.va, r] = ('ptr', 0)
                elif at:
                    self.kind[f.va, r] = ('ptr', min(at))
                elif len(n.fields) > 1:
                    self.kind[f.va, r] = ('ptr', 0)


_facts = None


def facts():
    global _facts
    if _facts is None:
        sys.setrecursionlimit(100000)
        h = hashlib.sha1(b''.join(open(os.path.join(HERE, n), 'rb').read()
                                  for n in ('equiv.py', 'infer.py', 'codemap.py', 'mips.py', 'rom.py'))).hexdigest()[:12]
        p = os.path.join(OUT, 'facts-%s.pkl' % h)
        if os.path.exists(p):
            _facts = pickle.load(open(p, 'rb'))
        else:
            os.makedirs(OUT, exist_ok=True)
            for n in os.listdir(OUT):
                if n.startswith('facts-'):
                    os.unlink(os.path.join(OUT, n))
            sys.modules.setdefault('equiv', sys.modules[__name__])
            Facts.__module__ = 'equiv'
            _facts = Facts()
            pickle.dump(_facts, open(p + '.%d' % os.getpid(), 'wb'))
            os.replace(p + '.%d' % os.getpid(), p)
    return _facts


# ---------------------------------------------------------------- the interpreter
U32 = ctypes.c_uint32


class Sig(ctypes.Structure):
    _fields_ = [('a', U32 * 4), ('f', U32 * 4), ('st', U32 * 8), ('ret', U32 * 4), ('flags', U32),
                ('nrd', U32), ('rd', U32 * 24)]


class Event(ctypes.Structure):
    _fields_ = [('type', U32), ('target', U32), ('pc', U32), ('stood', U32), ('result', U32), ('a', U32 * 4), ('f', U32 * 4),
                ('st', U32 * 8), ('ma', U32 * 4), ('mf', U32 * 4), ('mst', U32 * 8),
                ('np', U32), ('pat', U32 * 24), ('pw', U32 * 24)]


class Job(ctypes.Structure):
    _fields_ = [('a', U32), ('an', U32), ('b', U32), ('bn', U32), ('nconst', U32), ('consts', U32 * 64), ('ret', U32 * 4),
                ('nparams', U32), ('argkind', U32 * 4), ('argbase', U32 * 4), ('minuse', U32), ('maxtrials', U32), ('want', U32), ('never', U32),
                ('maxsteps', ctypes.c_uint64), ('seed', ctypes.c_uint64), ('nitems', U32), ('items', U32 * 2 * 1024)]


class Diff(ctypes.Structure):
    _fields_ = [('kind', ctypes.c_int32)] + [(n, U32) for n in 'where a b index pc addr alias stood stopped'.split()] + \
        [('ea', Event), ('eb', Event), ('arg', U32 * 4), ('farg', U32 * 2), ('nin', U32), ('inputs', U32 * 2 * 32)]


class Result(ctypes.Structure):
    _fields_ = [(n, U32) for n in 'trials agreed differ aliasonly softened covered stopped junk runs lastfault lastpc lastaddr never returned'.split()] + \
        [('steps', ctypes.c_uint64), ('cov', ctypes.c_uint8 * 2048), ('way', ctypes.c_uint8 * 2048), ('covb', ctypes.c_uint8 * 2048), ('wayb', ctypes.c_uint8 * 2048), ('latediffer', U32), ('nstood', U32), ('stood', U32 * 64), ('nran', U32), ('ran', U32 * 256), ('diff', Diff)]


PTR, PLAYER, ARG8, ARG16 = 6, 9, 10, 11
FAULTS = {3: 'an address outside memory', 4: 'a write to code or constants', 5: 'a division trap', 6: 'a jump to no function',
          7: 'too many steps', 8: 'too many calls', 10: 'an instruction the interpreter lacks',
          104: 'its own frame overwritten'}


def library():
    """the interpreter, built when its source changed"""
    src = os.path.join(HERE, 'equiv.c')
    so = os.path.join(OUT, 'equiv-%s.so' % hashlib.sha1(open(src, 'rb').read()).hexdigest()[:12])
    if not os.path.exists(so):
        os.makedirs(OUT, exist_ok=True)
        for n in os.listdir(OUT):
            if n.startswith('equiv-'):
                os.unlink(os.path.join(OUT, n))
        t = so + '.%d' % os.getpid()
        subprocess.run(['clang', '-O2', '-ffp-contract=off', '-shared', '-fPIC', '-w', '-o', t, src, '-lm'], check=True)
        os.replace(t, so)
    return so


_lib = None


def start():
    """in each process: load the interpreter and tell it about the ROM"""
    global _lib
    if _lib is not None:
        return
    _lib = ctypes.CDLL(library())
    for k, c in enumerate((Job, Result, Sig)):
        if _lib.eq_sizes(k) != ctypes.sizeof(c):
            raise SystemExit('equiv.c and equiv.py disagree on ' + c.__name__)
    F, t = facts(), sym.table()
    _lib.eq_init(rom.bytes_(rom.BASE, rom.IMAGE_END - rom.BASE), rom.IMAGE_END - rom.BASE, rom.TEXT_END - rom.BASE, RODATA)
    for n, f in enumerate(codemap.load()):
        s, a = Sig(), F.arg[f.va]
        for k in range(4):
            s.a[k] = a.get(4 + k, 0)
            s.f[k] = a.get(44 + k, 0)
        for k in range(8):
            s.st[k] = a.get(SLOT + 16 + 4 * k, 0)
        s.flags = (f.va in F.unfit) | (f.va in F.varargs) << 1 | (t.of(f.va, True) == 'osRecvMesg') << 2
        rd = F.through.get(f.va, [])[:24]
        s.nrd = len(rd)
        s.rd[:len(rd)] = rd
        if f.va in F.varargs:                   # only what every caller must give
            for k in range(2, 4):
                s.a[k] = 0
        _lib.eq_func(n, f.va, ctypes.byref(s))
    for pc, m in F.jmask.items():
        _lib.eq_jalr(pc, m)
    _lib.eq_heap(*HEAP)


# ---------------------------------------------------------------- linking
class NoLink(Exception):
    pass


class Linker:
    """One object file: each function linked alone at LINK, the file's literals
    and unnamed data at DATA."""

    def __init__(self, obj, where):
        self.o, self.where = obj, where
        self.g = grade.Grader(obj, where)
        self.base, at = {}, DATA
        for n in ('.rodata', '.rdata', '.lit8', '.lit4', '.data', '.sdata', '.bss', '.sbss'):
            if n in obj.index:
                at = (at + 15) & ~15
                self.base[n] = at
                at += len(obj.section(n))
        if at > DATA + 0x40000:
            raise NoLink('more than 256 KB of data in the file')
        self.end = at
        self.top = {i: n for n, i in obj.index.items()}
        self.cuts = collections.defaultdict(set)
        self.pairs = {n: self._pairs(n) for n in self.g.fn}
        for p in self.pairs.values():
            for sec, add in p[2]:
                self.cuts[sec].add(add)
        for n in self.base:
            blob = obj.section(n)
            for o, t, y in obj.rels.get(obj.index[n], []):
                q = obj.syms[y]
                if t == 2 and q['type'] == 3 and self.top[q['sec']] in self.base:
                    self.cuts[self.top[q['sec']]].add(struct.unpack_from('>I', blob, o)[0])
        for q in obj.syms:
            if q['type'] != 3 and self.top.get(q['sec']) in self.base:
                self.cuts[self.top[q['sec']]].add(q['value'])

    def _pairs(self, name):
        """-> ({lo index: (hi index, addend, symbol)}, {hi index: lo index}, [(section, addend)])"""
        s, e = self.g.fn[name]
        rel = [((o - s) // 4, t, y) for o, t, y in self.g.rel if s <= o < e]
        ws = struct.unpack_from('>%dI' % ((e - s) // 4), self.g.text, s)
        los, his, secs = {}, {}, []
        hs = collections.defaultdict(list)
        for i, t, y in rel:
            if t == 5:
                hs[y].append(i)
        for i, t, y in rel:
            if t != 6:
                continue
            r = (ws[i] >> 21) & 31
            c = [j for j in hs[y] if j < i] or hs[y]
            c = [j for j in c if (ws[j] >> 16) & 31 == r] or c
            if not c:
                continue
            h = c[-1]
            add = ((ws[h] & 0xffff) << 16) + rom.s16(ws[i] & 0xffff)
            los[i] = (h, add, y)
            his.setdefault(h, i)
            q = self.o.syms[y]
            if q['type'] == 3 and q['sec'] != self.g.ti:
                secs.append((self.o.secs[q['sec']]['name'], add))
        # as1 copies a lui into the delay slot of a branch past the original one;
        # the copy has no %lo of its own: it is that of the next use of the symbol
        for y, hi in hs.items():
            use = [i for i in los if los[i][2] == y]
            for h in hi:
                if h not in his and use:
                    r = (ws[h] >> 16) & 31
                    same = [i for i in use if (ws[i] >> 21) & 31 == r] or use
                    his[h] = min([i for i in same if i > h], default=max(same))
        return los, his, secs

    def target(self, y, add, me=None):
        """-> (address of symbol y + add, the literal it is or None)"""
        q = self.o.syms[y]
        if q['type'] == 3:
            sec = self.o.secs[q['sec']]['name']
            if sec == '.text':
                if me and self.g.fn[me][0] <= add < self.g.fn[me][1] and add != self.g.fn[me][0]:
                    return LINK + add - self.g.fn[me][0], None
                v = self.g.place(add)
                if v is None:
                    raise NoLink('calls or names a function without an address')
                return v, None
            c = max(((s['value'], s['name']) for s in self.o.syms if s['sec'] == q['sec'] and s['type'] != 3 and s['value'] <= add), default=None)
            if c and self.g.address(c[1]) is not None:
                return self.g.address(c[1]) + add - c[0], None
            if sec not in self.base:
                raise NoLink('refers to section ' + sec)
            return self.base[sec] + add, (sec, add)
        v = self.g.address(q['name'])
        if v is None:
            raise NoLink('no address for ' + (q['name'] or 'a symbol'))
        return (v + add) & ALL, None

    def item(self, sec, add):
        """a literal's extent"""
        c = sorted(self.cuts[sec] | {len(self.o.section(sec))})
        return max([x for x in c if x <= add], default=add), min([x for x in c if x > add], default=add)

    def words(self, name):
        """-> (the function's words linked at LINK, [(literal section, addend)], [index of a literal's reference])"""
        s, e = self.g.fn[name]
        ws = grade.trim(struct.unpack_from('>%dI' % ((e - s) // 4), self.g.text, s))
        if len(ws) < 2 or mips.decode(ws[-1]).kind in ('ret', 'jump', 'branch', 'call'):
            ws.append(0)
        if len(ws) > 0x10000:
            raise NoLink('too long')
        los, his, _ = self.pairs[name]
        lits, at = [], []
        for i, (h, add, y) in los.items():
            if i >= len(ws):
                continue
            v, lit = self.target(y, add, name)
            ws[i] = ws[i] & 0xffff0000 | v & 0xffff
            if his[h] == i:
                ws[h] = ws[h] & 0xffff0000 | ((v + 0x8000) >> 16) & 0xffff
            if lit:
                lits.append(lit)
                at += [i, h]
        for h, i in his.items():
            if los[i][0] != h and h < len(ws):
                v, lit = self.target(los[i][2], los[i][1], name)
                r = (ws[h] >> 16) & 31          # whichever use it belongs to, the half must be the same
                if any(((self.target(y, add, name)[0] + 0x8000) >> 16) != ((v + 0x8000) >> 16)
                       for j, (_, add, y) in los.items() if y == los[i][2] and j < len(ws) and (ws[j] >> 21) & 31 == r):
                    raise NoLink('a lui whose %lo is not certain')
                ws[h] = ws[h] & 0xffff0000 | ((v + 0x8000) >> 16) & 0xffff
                if lit:
                    at.append(h)
        for o, t, y in self.g.rel:
            i = (o - s) // 4
            if not s <= o < e or i >= len(ws):
                continue
            if t == 4:
                q = self.o.syms[y]
                add = (ws[i] & 0x3ffffff) << 2
                v, _ = self.target(y, add if q['type'] == 3 else 0)
                ws[i] = ws[i] & 0xfc000000 | (v >> 2) & 0x3ffffff
            elif t not in (5, 6):
                raise NoLink('relocation type %d in the code' % t)
        return ws, lits, at

    def data(self, name):
        """the file's own sections as words from DATA on, pointers resolved"""
        b = bytearray(self.end - DATA + 3 & ~3)
        for n, a in self.base.items():
            blob = bytearray(self.o.section(n))
            for o, t, y in self.o.rels.get(self.o.index[n], []):
                if t == 2:
                    try:
                        v, _ = self.target(y, struct.unpack_from('>I', blob, o)[0], name)
                    except NoLink:
                        v = 0xDEAD0000
                    struct.pack_into('>I', blob, o, v)
            b[a - DATA:a - DATA + len(blob)] = blob
        return list(struct.unpack('>%dI' % (len(b) // 4), bytes(b)))

    def constants(self):
        """how many words of the data nothing can write to"""
        return min([a for n, a in self.base.items() if n not in ('.rodata', '.rdata', '.lit8', '.lit4')], default=self.end) - DATA >> 2

    def items(self):
        out = []
        for n, a in self.base.items():
            c = sorted(self.cuts[n] | {0, len(self.o.section(n))})
            out += [(a + x, a + y) for x, y in zip(c, c[1:])]
        return sorted(out)[:1024]

    def hash(self, name):
        """sha1 (12 digits) of the function's words, linked, with the literals it
        refers to by content, so that nothing else in the file can change it"""
        ws, lits, at = self.words(name)
        for i in at:
            ws[i] &= 0xffff0000
        h = hashlib.sha1(struct.pack('>%dI' % len(ws), *ws))
        data = self.data(name)
        for sec, add in lits:
            a, b = self.item(sec, add)
            blob = struct.pack('>%dI' % len(data), *data)
            h.update(b'%d:' % (add - a) + blob[self.base[sec] - DATA + a:self.base[sec] - DATA + b].rstrip(b'\0'))
        return h.hexdigest()[:12]


def source_hash(obj, where, name):
    """What the 'hash' column holds, for progress.py: obj from
    grade.compile_c, where {function name: address} from grade.tags. '' when
    the function cannot be linked."""
    try:
        return Linker(obj, where).hash(name)
    except NoLink:
        return ''


def source_hashes(path):
    """-> {(address, name): hash} for every function of a source file"""
    path = os.path.join(rom.ROOT, path)
    o, _ = grade.compile_c(path)
    if o is None:
        return {}
    tg = grade.tags(path)
    try:
        L = Linker(o, {n: va for va, n in tg})
    except NoLink:
        return {}
    out = {}
    for va, n in tg:
        if n in L.g.fn:
            try:
                out[va, n] = L.hash(n)
            except NoLink:
                pass
    return out


def is_void(text, name):
    return bool(re.search(r'^\s*(?:static\s+)?void\s+%s\s*\([^;{]*\)\s*\{' % re.escape(name), text, re.M))


def prepare(job):
    """(file, [(address, name)]) -> tasks, one for each function"""
    path, want = job
    rel, m = os.path.relpath(path, rom.ROOT), codemap.by_va()
    text = open(path, encoding='utf-8').read()
    o, err = grade.compile_c(path)
    out, L = [], None
    why = 'does not compile: ' + err.split('\n')[0][:200] if o is None else ''
    if o is not None:
        try:
            L = Linker(o, {n: va for va, n in grade.tags(path)})
        except NoLink as x:
            why = str(x)
    for va, n in want:
        t = dict(va=va, name=n, file=rel, why=why, void=is_void(text, n))
        if L is not None:
            if va not in m:
                t['why'] = 'no function starts there'
            elif n not in L.g.fn:
                t['why'] = 'the file defines no such function'
            else:
                try:
                    t.update(words=L.words(n)[0], data=L.data(n), items=L.items(), hash=L.hash(n), constants=L.constants())
                except NoLink as x:
                    t['why'] = str(x)
        out.append(t)
    return out


# ---------------------------------------------------------------- running
def compared(f, void):
    """-> ([bits of v0 v1 f0 f1 to compare], a word on why)"""
    F = facts()
    r, note = list(F.ret[f.va]), ''
    if f.va in F.taken:
        i = F.indirect
        if any(i) and not (void and not any(r)):
            r = [x | y for x, y in zip(r, i)]
    elif not F.callers.get(f.va):
        note = 'no caller known'
        if not void and always_sets_v0(f):
            r[0] = ALL
    return r, note


def run(t):
    """one task -> a row for the table, with 'text' for -v"""
    row = dict(address='%08X' % t['va'], name=t['name'], file=t['file'], verdict='UNTESTED', trials=0, covered=0, instructions=0,
               standins=0, note=t.get('why', ''), hash=t.get('hash', ''), text='', cov=None)
    if t.get('why'):
        return row
    start()
    F, f = facts(), codemap.by_va()[t['va']]
    reach, _, ways = reachable(f)
    row['instructions'] = len(reach)
    if len(f.ins) > 2000:
        row['note'] = 'longer than the check takes'
        return row
    j, r = Job(), Result()
    ins = f.ins + ([mips.decode(0)] if f.ins[-1].kind in ('ret', 'jump', 'branch', 'call') else [])
    j.a, j.an, j.b, j.bn = f.va, len(ins), LINK, len(t['words'])
    c = set()
    for i in f.ins:
        if i.m in ('slti', 'sltiu', 'andi', 'xori') or i.m in ('addiu', 'ori') and i.rs == 0:
            c |= {i.imm & ALL} if i.m not in ('andi', 'xori', 'ori') else {i.uimm}
        elif i.m == 'lui' and not 0x8000 <= i.uimm < 0x8100:
            c.add(i.uimm << 16)
    c = sorted(c)[:64]
    j.nconst = len(c)
    j.consts[:len(c)] = c
    ret, why = compared(f, t.get('void'))
    j.ret[:] = ret
    a = F.arg[f.va]
    j.nparams = max([(k - SLOT - 16) // 4 + 1 for k in a if k >= SLOT], default=0)
    for k in range(4):
        kind, base = F.kind.get((f.va, k), (None, 0))
        m = a.get(4 + k, 0)
        if kind and m == ALL:
            j.argkind[k], j.argbase[k] = (PLAYER, 0) if kind == 'player' else (PTR, base)
        elif m and m <= 0xffff:
            j.argkind[k] = ARG8 if m <= 0xff else ARG16
    j.minuse, j.maxtrials, j.maxsteps = min(WANT, t.get('trials', 6000)), t.get('trials', 6000), 100000000
    j.want, j.never = len(reach), f.va in F.never
    items = t.get('items', [])
    j.nitems = len(items)
    for k, (x, y) in enumerate(items):
        j.items[k][0], j.items[k][1] = x, y
    w = list(t['words'])
    if t.get('data'):
        w += [0] * ((DATA - LINK) // 4 - len(w)) + t['data']
    _lib.eq_link((U32 * len(w))(*w), len(w))
    # A few rounds, and more where something is left in doubt; what each round
    # ran counts, and what none ran for real is what was never run for real.
    # Before the last of the few, what is left is held against a proof that it
    # cannot happen, and what it does not rule out is hunted for.
    cov, fake, excused, agreed, enough, steps, late, dead = set(), None, 0, 0, 0, 0, 0, None
    copy = [mips.decode(x, LINK + 4 * k) for k, x in enumerate(t['words'][:2048])]
    trap = traps(copy)
    left2 = set(range(len(copy))) - trap
    ways2 = {(k, w) for k, i in enumerate(copy) if i.kind == 'branch' for w in ((1, 2) if i.m != 'b' else (2,))
             if k not in trap and (w == 2 or k + 2 not in trap)}
    gone = 0
    for turn in range(ROUNDS):
        j.seed = f.va + (t.get('seed', 0) * ROUNDS + turn) * 0x100000001
        _lib.eq_run(ctypes.byref(j), ctypes.byref(r))
        bad = r.differ or r.aliasonly or not r.agreed or r.softened
        for again in (0, 1):
            cov |= {k for k in reach if r.cov[k]}
            ways -= {(k, w) for k, w in ways if r.way[k] & w}
            left2 -= {k for k in left2 if r.covb[k]}
            ways2 -= {(k, w) for k, w in ways2 if r.wayb[k] & w}
            if again or bad or turn + 1 < SURE:
                break
            if dead is None:
                dead = True
                if len(cov) < len(reach) or ways:
                    a, b = proof(f.ins, f.va, fixed, {k: x for k, _, x in f.tables}, reach - cov, set(ways))
                    a, b = reach - cov - a, ways - b
                    reach, ways = reach - a, ways - b
                    gone += len({k for k, _ in b} | a)
                if left2 or ways2:
                    left2, ways2 = proof(copy, LINK, lambda a: constant(t, a), None, left2, ways2)
            what = sorted(x for x in ways if x[0] in cov)[:32]
            if not what:
                break
            _lib.eq_hunt((U32 * (2 * len(what)))(*[v for x in what for v in x]), len(what), HUNT, ctypes.byref(r))
            bad = r.differ or r.aliasonly
        now, seen = {r.stood[k] for k in range(r.nstood)}, {r.ran[k] for k in range(r.nran)}
        ran = seen if fake is None else ran | seen
        fake = (now if fake is None else fake | now) - ran
        excused += r.softened
        late += r.latediffer
        agreed += r.agreed
        enough += r.agreed if j.never else r.returned
        steps += r.steps
        if bad or turn + 1 >= SURE and len(cov) == len(reach) and not ways and not left2 and not ways2 and enough >= LEAST and not fake - F.unfit:
            break
    row['instructions'] = len(reach)
    row.update(trials=agreed, covered=len(cov), standins=len(fake), cov=cov, steps=steps, ways=ways, ways2=ways2, left2=left2)
    notes = []
    if r.differ or r.aliasonly:
        row['verdict'] = 'DIFFERS'
        notes.append(tell(r.diff, f, t))
        if r.differ:
            notes.append('in %d of %d states' % (r.differ, r.agreed + r.differ + r.aliasonly))
        else:
            notes.append('in %d states, all with two pointers to one place' % r.aliasonly)
        if r.diff.stood:
            notes.append('with stand-ins for callees that could not run for real there' if r.diff.stood == 1 else
                         'under made-up results of the kind the callees give')
    elif not enough and not j.never:
        notes.append('no state got it to return (%s at %08X)' % (FAULTS.get(r.lastfault, '?'), r.lastpc)
                     + (', though it agreed up to a call in %d' % r.agreed if r.agreed else ''))
    elif enough < LEAST:
        notes.append('only %d states returned (%s at %08X)' % (enough, FAULTS.get(r.lastfault, '?'), r.lastpc))
    else:
        # whatever leaves a doubt is not certified
        fake = sorted(fake - F.unfit)
        doubt = []
        if len(cov) < len(reach):
            doubt.append('instructions no state reached: ' + ranges(reach - cov))
        oneway = {k for k, w in ways if k in cov}
        if oneway:
            doubt.append('branches that only ever went one way: ' + ranges(oneway))
        if left2 or ways2:
            doubt.append('the compiled code has ' + ' and '.join((['instructions no state reached: ' + ranges(left2)] if left2 else []) + (
                ['branches that only ever went one way: ' + ranges({k for k, _ in ways2})] if ways2 else [])))
        if late:
            doubt.append('%d states differed when a callee was made to change memory' % late)
        if fake:
            doubt.append('never ran for real: ' + ', '.join(spell(x) for x in fake[:4]))
        if excused:
            doubt.append('%d states differed under made-up results, though not with the real ones' % excused)
        row['verdict'] = 'UNTESTED' if doubt else 'SAME'
        notes += ['all states agreed, but ' + ', and '.join(doubt)] if doubt else []
        if gone:
            notes.append('%d places proven impossible' % gone)
        if r.never:
            notes.append('never returns: compared up to its calls')
    if r.junk:
        notes.append('the original reads stack it never set')
    if why:
        notes.append(why + (', v0 compared' if ret[0] else ', results not compared'))
    row['note'] = '; '.join(notes)
    if t.get('verbose'):
        row['text'] = detail(r, f, t, ret, reach - cov, sorted(fake))
    return row


def spell(a):
    """an address, as something to look for"""
    a &= ALL
    F = codemap.containing(a) if rom.in_text(a) else None
    t = sym.table()
    if F:
        return t.of(F.va, True) + ('+0x%X' % (a - F.va) if a != F.va else '')
    p = a - infer.PLAYERS[0]
    if 0 <= p < 4 * 0x60C:
        return 'player[%d]+0x%03X' % divmod(p, 0x60C)
    p = a - 0x80200000
    if 0 <= p < 200 * 0x2000:
        o = (p & 0x1fff) - 0x800
        return 'made-up record %d%s0x%X' % (p >> 13, '+' if o >= 0 else '-', abs(o))
    if LINK <= a < LINK + 0x40000:
        return 'the copy+0x%X' % (a - LINK)
    if DATA <= a < LINK + 0x80000:
        return 'its own data+0x%X' % (a - DATA)
    if OPAQUE <= a < OPAQUE + 0x1000:
        return 'made-up routine %d' % ((a - OPAQUE) // 16)
    if 0x80700000 <= a < SP0:
        return 'a local (entry sp-0x%X)' % (SP0 - a)
    if SP0 <= a < SP0 + 0x100:
        return 'stack parameter at entry sp+0x%X' % (a - SP0)
    if rom.TEXT_END <= a < rom.BSS_END:
        k = max((x for x in t.name if rom.TEXT_END <= x <= a and a - x < 0x40), default=a)
        return t.of(k) + ('+0x%X' % (a - k) if a != k else '')
    return '%08X' % a


def origin(p):
    if 0xF00010 <= p < 0xF00020:
        return 'a%d' % ((p - 0xF00010) // 4)
    if 0xF00100 <= p < 0xF00180:
        return 'f%d' % ((p - 0xF00100) // 4)
    if 0xE00000 <= p < 0xE10000:
        return '%s of stand-in %d' % (('v0', 'v1', 'f0', 'f1')[(p >> 2) & 3], (p - 0xE00000) // 16)
    if 0xD00000 <= p < 0xE00000:
        return 'hardware read %d' % ((p - 0xD00000) // 4)
    return spell(p | 0x80000000)


def call(e):
    if e.type:
        return '%s of %08X%s' % (('', 'a read', 'a write')[e.type], e.target, ' = 0x%X' % e.a[1] if e.type == 2 else '')
    a = ['a%d=%X' % (k, e.a[k]) for k in range(4) if e.ma[k]] + ['f%d=%08X' % (12 + k, e.f[k]) for k in range(4) if e.mf[k]] + \
        ['%d(sp)=%X' % (16 + 4 * k, e.st[k]) for k in range(8) if e.mst[k]]
    return '%s(%s)' % (spell(e.target), ', '.join(a))


def where(pc, f):
    return 'compiled +0x%X' % (pc - LINK) if pc >= LINK else spell(pc)


def tell(d, f, t):
    """the first difference in a line"""
    k = d.kind
    if k == 1 and d.where != 99:
        for n in range(8):
            d.eb.ma[n % 4], d.eb.mf[n % 4], d.eb.mst[n] = d.ea.ma[n % 4], d.ea.mf[n % 4], d.ea.mst[n]
        w = d.where
        if w >= 32:
            at = d.ea.pat[w - 32]
            return 'call %d, %s: the local a%d points to holds 0x%X for 0x%X at +0x%X (%s)' % (
                d.index, spell(d.ea.target), at >> 16, d.eb.pw[w - 32], d.ea.pw[w - 32], at & 0xffff, where(d.pc, f))
        what = 'a%d' % w if w < 8 else 'f%d' % (4 + w) if w < 16 else '%d(sp)' % (16 + 4 * (w - 16))
        x, y = (d.ea.a[w], d.eb.a[w]) if w < 8 else (d.ea.f[w - 8], d.eb.f[w - 8]) if w < 16 else (d.ea.st[w - 16], d.eb.st[w - 16])
        if d.ea.type:
            return 'hardware event %d: %s for %s' % (d.index, call(d.eb), call(d.ea))
        return 'call %d, %s: %s is 0x%X for 0x%X (%s)' % (d.index, spell(d.ea.target), what, y, x, where(d.pc, f))
    if k == 1:
        return 'call %d is %s, the original makes %s (%s)' % (d.index, call(d.eb), call(d.ea), where(d.pc, f))
    if k == 2:
        return 'call %d, %s, is one the original does not make (%s)' % (d.index, call(d.eb), where(d.pc, f))
    if k == 3:
        return 'it returns before call %d, %s' % (d.index, call(d.ea))
    if k == 4:
        return '%s, %08X, at %s; the original gets through' % (FAULTS.get(d.where, '?'), d.addr, where(d.pc, f))
    if k == 5:
        return 'it runs on where the original returns'
    if k in (6, 7):
        return '%s is not given back: 0x%X for 0x%X' % (mips.REG[d.where] if k == 6 else 'f%d' % d.where, d.b, d.a)
    if k in (8, 9, 10, 11):
        return 'returns %s = 0x%X for 0x%X' % (('v0', 'v1', 'f0', 'f1')[k - 8], d.b, d.a)
    if k == 12:
        return 'memory: %s (%08X) is 0x%08X for 0x%08X, 0x%08X before' % (spell(d.where), d.where, d.b, d.a, d.addr)
    return 'they differ'


def ranges(ks):
    out, ks = [], sorted(ks)
    while ks:
        n = 1
        while n < len(ks) and ks[n] == ks[0] + n:
            n += 1
        out.append('%d..%d' % (ks[0], ks[n - 1]) if n > 1 else '%d' % ks[0])
        ks = ks[n:]
    return ' '.join(out)


def detail(r, f, t, ret, left, fake):
    o = ['  last round: states tried %d, agreed %d, differed %d, runs of the original %d, %.1f million steps' % (r.trials, r.agreed, r.differ, r.runs, r.steps / 1e6),
         '  results compared: ' + (', '.join('%s&%X' % (n, m) for n, m in zip(('v0', 'v1', 'f0', 'f1'), ret) if m) or 'none')]
    if fake:
        o.append('  never ran for real: ' + ', '.join(spell(x) for x in fake))
    if left:
        o.append('  instructions no state reached (index): ' + ranges(left))
    d = r.diff
    if d.kind:
        o.append('  inputs: ' + ', '.join(['a%d=%s' % (k, '0x%X' % d.arg[k] if d.arg[k] >> 28 != 8 else spell(d.arg[k])) for k in range(4)]
                                          + ['f%d=%08X' % (12 + 2 * k, d.farg[k]) for k in range(2)]))
        for k in range(d.nin):
            v = d.inputs[k][1]
            o.append('    %-36s 0x%08X%s' % (origin(d.inputs[k][0]), v, '  ' + spell(v) if v >> 24 == 0x80 else ''))
        if d.kind == 1:
            o.append('    original: ' + call(d.ea))
            o.append('    compiled: ' + call(d.eb))
    return '\n'.join(o)


def pool(fn, jobs):
    """in order of completion, over at most 10 processes"""
    facts()
    library()
    if len(jobs) == 1:
        yield fn(jobs[0])
        return
    ctx = multiprocessing.get_context('fork')
    done, late = set(), []
    with concurrent.futures.ProcessPoolExecutor(min(10, os.cpu_count() or 4, max(1, len(jobs))), mp_context=ctx) as p:
        to = {p.submit(fn, x): k for k, x in enumerate(jobs)}
        for f in concurrent.futures.as_completed(to):
            try:
                r = f.result()
            except concurrent.futures.process.BrokenProcessPool:
                late.append(to[f])
                continue
            yield r
    for k in sorted(late):                  # a process died: find out over which job
        with concurrent.futures.ProcessPoolExecutor(1, mp_context=ctx) as p:
            try:
                yield p.submit(fn, jobs[k]).result()
            except concurrent.futures.process.BrokenProcessPool:
                raise SystemExit('the check itself crashed over %s' % (jobs[k].get('name') if isinstance(jobs[k], dict) else jobs[k][0]))


# ---------------------------------------------------------------- the self test and the plants
def itself(f):
    """a function as a byte copy of itself; its jump tables are copied with it,
    or it would jump back into the original"""
    w = [i.w for i in f.ins]
    if f.ins[-1].kind in ('ret', 'jump', 'branch', 'call'):
        w.append(0)
    data = []
    for _, at, to in f.tables:
        new = DATA + 4 * len(data)
        lo, hi = [k for k, a in f.refs.items() if a == at], [k for k, a in f.his.items() if a == at]
        if len(lo) != 1 or len(hi) != 1:
            continue
        w[lo[0]], w[hi[0]] = w[lo[0]] & 0xffff0000 | new & 0xffff, w[hi[0]] & 0xffff0000 | new >> 16
        data += [LINK + x - f.va if f.va <= x < f.va + 4 * len(f.ins) else x for x in to]
    return dict(va=f.va, name=sym.table().of(f.va, True), file='', words=w, data=data)


def spoil(w, rnd):
    """change one instruction so that it does something else -> (index, before, after) or None"""
    c = []
    flip = {4: 5, 5: 4, 6: 7, 7: 6, 20: 21, 21: 20}
    for k, x in enumerate(w):
        i = mips.decode(x, 4 * k)
        op = x >> 26
        if not x or i.rs == 29 or op == 0 and 29 in (i.rs, i.rd) or i.m in ('break', 'jr', '.word', 'jal', 'jalr', 'j', 'b'):
            continue
        if i.kind == 'branch' and op in flip:
            if i.rs or i.rt:
                c.append((k, x ^ (flip[op] ^ op) << 26))
        elif op == 1:
            c.append((k, x ^ 1 << 16))
        elif op == 17 and i.rs == 8:
            c.append((k, x ^ 1 << 16))
        elif i.kind in ('load', 'store'):
            if i.m not in ('lwl', 'lwr', 'swl', 'swr'):
                c.append((k, x & 0xffff0000 | (i.uimm + mips.WIDTH[i.m]) & 0xffff))
                if i.kind == 'store' and 'c1' not in i.m:
                    c.append((k, x ^ 1 << 16))
        elif op in (8, 9, 10, 11, 12, 13, 14, 15):
            c.append((k, x & 0xffff0000 | (i.uimm + 1) & 0xffff))
        elif op == 0 and i.m in ('sll', 'srl', 'sra'):
            c.append((k, x ^ 1 << 6))
        elif op == 0 and i.m not in ('mfhi', 'mflo', 'mthi', 'mtlo', 'sync'):
            c.append((k, x ^ (1 << 16 if i.rt else 1 << 21)))
        elif op == 17 and i.rs in (16, 17, 20):
            c.append((k, x ^ 1 << 12))
    if not c:
        return None
    k, x = rnd.choice(c)
    old = w[k]
    w[k] = x
    return k, repr(mips.decode(old)), repr(mips.decode(x))


def game(only):
    return [f for f in codemap.load() if not f.lib and f.va != rom.BASE and (not only or f.va in only)]


def selftest(n, opt, only):
    fs = game(only)
    pick = random.Random(opt['seed'] + 1).sample(fs, min(n, len(fs)))
    rows = list(pool(run, [dict(itself(f), **opt) for f in sorted(pick, key=lambda f: -f.size)]))
    c = collections.Counter(r['verdict'] for r in rows)
    print('self test: %d functions against copies of themselves: %d SAME, %d DIFFERS, %d UNTESTED; %d of %d instructions ran' % (
        len(rows), c['SAME'], c['DIFFERS'], c['UNTESTED'], sum(r['covered'] for r in rows), sum(r['instructions'] for r in rows)))
    show([r for r in rows if only or r['verdict'] != 'SAME'])
    return bool(c['DIFFERS'])


def plants(n, opt, own, only):
    rnd = random.Random(opt['seed'] + 2)
    if own:
        base = [itself(f) for f in game(only) if len(f.ins) > 3]
        base = rnd.sample(base, min(n, len(base)))
    else:
        base = tasks([r for r in graded() if r['status'] == 'EXACT' and (not only or int(r['address'], 16) in only)])
        base = [t for t in base if not t.get('why') and len(t['words']) > 3]
    if not base:
        raise SystemExit('no EXACT function to break; try --plant N --self')
    jobs = []
    for k in range(n):
        t = dict(base[k % len(base)], **opt)
        t['words'] = list(t['words'])
        t['plant'] = spoil(t['words'], rnd)
        t['va_'] = k
        if t['plant']:
            jobs.append(t)
    sound = {(r['address'], r['name']): r for r in pool(run, [dict(t, **opt) for t in base[:n]])}
    jobs = [t for t in jobs if sound['%08X' % t['va'], t['name']]['verdict'] == 'SAME']
    rows = list(pool(planted, jobs))
    miss = [(t, r) for t, r in rows if r['verdict'] != 'DIFFERS']
    dark = [x for x in miss if x[1]['cov'] is None or x[0]['plant'][0] not in x[1]['cov']]
    print('%d functions broken on purpose, %d noticed (%.1f%%); of the %d not noticed, %d sit in instructions no state reached' % (
        len(rows), len(rows) - len(miss), 100 * (len(rows) - len(miss)) / max(1, len(rows)), len(miss), len(dark)))
    for t, r in sorted(miss, key=lambda x: x[0]['va']):
        k, a, b = t['plant']
        print('  not noticed: %08X %s +0x%X: %s  ->  %s%s%s' % (t['va'], t['name'], 4 * k, a, b, '; ' + r['note'] if r['note'] else '', '  (never ran)' if r['cov'] is None or k not in r['cov'] else ''))
    return 0


def planted(t):
    return {k: t[k] for k in ('va', 'name', 'plant')}, run(t)


# ---------------------------------------------------------------- the command
def graded():
    if not os.path.exists(grade.RESULT):
        raise SystemExit('no build/sbk/grade.csv: run tools/sbk/grade.py first')
    ok = []
    for r in csv.DictReader(open(grade.RESULT)):
        if r['status'] in ('NOWHERE', 'UNTAGGED') or not os.path.exists(os.path.join(rom.ROOT, r['file'])):
            continue
        ok.append(r)
    return ok


def tasks(rows):
    by = collections.defaultdict(list)
    for r in rows:
        by[os.path.join(rom.ROOT, r['file'])].append((int(r['address'], 16), r['name']))
    return [t for ts in pool(prepare, sorted(by.items())) for t in ts]


def show(rows):
    for r in sorted(rows, key=lambda r: (r['verdict'], r['address'])):
        print('%-8s %s %-28s %3s trials, %s of %s instructions%s%s' % (
            r['verdict'], r['address'], r['name'], r['trials'], r['covered'], r['instructions'],
            ', %d stood in for' % r['standins'] if r['standins'] else '', ': ' + r['note'] if r['note'] else ''))
        if r['text']:
            print(r['text'])


def main():
    a = sys.argv[1:]

    def opt(n, d):
        if n not in a:
            return d
        k = a.index(n)
        a.pop(k)
        return int(a.pop(k)) if k < len(a) and a[k].isdigit() else True

    def flag(n):
        if n in a:
            a.remove(n)
            return True
        return False
    o = dict(seed=opt('--seed', 0), trials=opt('--trials', 6000), verbose=flag('-v'))
    every, plant, own = flag('--all'), opt('--plant', 0), opt('--self', 0)
    if [x for x in a if x.startswith('-')]:
        raise SystemExit(__doc__)
    want = set()
    for x in a:
        v = sym.table().resolve(x)
        if v is None and re.fullmatch(r'(?:0x)?[0-9A-Fa-f]{8}', x):
            v = int(x, 16)
        v = v if v is not None else next((int(r['address'], 16) for r in graded() if r['name'] == x), None)
        if v is None:
            raise SystemExit('no function is called ' + x)
        want.add(v)
    if plant:
        return plants(100 if plant is True else plant, o, bool(own), want)
    if own:
        return selftest(300 if own is True else own, o, want)
    rows = graded()
    if a:
        rows = [r for r in rows if int(r['address'], 16) in want]
        gone = want - {int(r['address'], 16) for r in rows}
        if gone:
            raise SystemExit('not graded: ' + ' '.join('%08X' % x for x in sorted(gone)))
    elif not every:
        rows = [r for r in rows if r['status'] != 'EXACT']
    if not rows:
        print('nothing to check')
        return 0
    m = codemap.by_va()
    ts = sorted((dict(t, **o) for t in tasks(rows)), key=lambda t: -(m[t['va']].size if t['va'] in m else 0))
    res = list(pool(run, ts))
    keep = []
    if a and os.path.exists(RESULT):
        mine = {(r['address'], r['name']) for r in res}
        keep = [r for r in csv.DictReader(open(RESULT)) if r.get('hash') and (r['address'], r['name']) not in mine]
    with open(RESULT + '.%d' % os.getpid(), 'w', newline='') as fh:
        w = csv.DictWriter(fh, COLS, lineterminator='\n', extrasaction='ignore')
        w.writeheader()
        w.writerows(sorted(keep + res, key=lambda r: (r['address'], r['name'])))
    os.replace(RESULT + '.%d' % os.getpid(), RESULT)
    show(res if a or o['verbose'] else [r for r in res if r['verdict'] != 'SAME'])
    c = collections.Counter(r['verdict'] for r in res)
    print('%d functions: %d SAME, %d DIFFERS, %d UNTESTED; %d of %d instructions ran' % (
        len(res), c['SAME'], c['DIFFERS'], c['UNTESTED'], sum(r['covered'] for r in res), sum(r['instructions'] for r in res)))
    return bool(c['DIFFERS'])


if __name__ == '__main__':
    import equiv
    sys.exit(equiv.main())
