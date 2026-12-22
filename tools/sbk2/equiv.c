/* equiv.c: runs one function of the game and its compiled copy from the same
 * made-up states and compares what they do. equiv.py builds this as a shared
 * library, links the copy, and says in its docstring what is proven.
 *
 * This is the first game's interpreter (tools/sbk/equiv.c) with this game's
 * memory: a main program and overlays, of which eq_load puts some in place at
 * a time. Python speaks of addresses that carry their overlay's number
 * (rom.py); in here they are the ones the game runs at, REAL(a).
 *
 * Side 0 is the original at its own address, side 1 the copy at LINK. Every
 * word of memory is a Cell with a value per side; a cell gets its first value
 * when either side first touches it, so a state is made as it is read.
 *
 * On side 0 every register carries its origins: the memory (or argument, or
 * stand-in result) its value was read from. When the original goes through a
 * bad pointer, the origin is where a good one has to be put; when a branch
 * has only ever gone one way, the origin is what has to change. */
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef uint8_t u8;
typedef uint16_t u16;
typedef uint32_t u32;
typedef uint64_t u64;
typedef int8_t s8;
typedef int16_t s16;
typedef int32_t s32;
typedef int64_t s64;
#define INL static inline __attribute__((always_inline))
#define UNLIKELY(x) __builtin_expect(!!(x), 0)

enum {
    RAM = 0x800000, TEXT = 0x400,            /* physical */
    AREA = 0xBD000 - TEXT, SEGS = 32,        /* what the program and its overlays may fill */
    LINK = 0x400000, LINKSIZE = 0x80000,     /* the copy, its literals and data */
    OPAQUE = 0x4F0000,                       /* made-up code addresses */
    REGION = 0x530000, REGIONSIZE = 0x4000, REGIONS = 112,      /* made-up records, clear of the game's own heap */
    SP0 = 0x7F0000, STACK = 0x700000,        /* the function's sp, and how far down it goes */
    HWR = 0xD00000, STAND = 0xE00000, ARG = 0xF00000, FARG = 0xF00100,  /* origins that are not memory */
    MAGIC = 0x4FFFF0, RETS = 0x510000, MAXINS = 2048, MAXEV = 4096, MAXPATCH = 256, MAXFN = 4096
};
#define K0(p) ((p) | 0x80000000u)
#define REAL(a) ((a) >= 0x81000000u && (a) < 0x80000000u + (SEGS << 24) ? K0((a) & 0xffffff) : (a))
#define NOORG 0xFFFFFFFFu
#define SCALED 0x80000000u

enum { K_NONE, K_BYTE, K_HALF, K_WORD = 4, K_FLOAT, K_PTR, K_CODE, K_INDEX, K_ARG8, K_ARG16 };

typedef struct { u32 stamp, init, v[2], org[4], off[4]; } Cell;    /* origins by byte */
typedef struct { u8 kind, tries; u32 base, hint, hintmask; } Info;      /* hint: what once ended a loop that read it */
typedef struct { u8 op, rs, rt, rd; s32 imm; } Dec;
typedef struct { u32 p, mask, val; } Patch;
typedef struct {
    u64 seed, alt[4];           /* alt: a quarter of the places drawn anew, each time */
    u32 mode, np, nstand, nreal;
    u16 stand[16], real[16];
    u32 nlate, call[4];         /* what a callee is made to have left in memory: which call, and what */
    Patch late[4];
    Patch patch[MAXPATCH];
} State;
enum { M_STAND = 1, M_ALIAS = 2, M_STOP = 4 };

typedef struct {                /* what a callee reads and its callers use, as bit masks */
    u32 a[4], f[4], st[8], v0, v1, f0, f1, flags;
    u32 nrd, rd[24];            /* what it reads through its pointers: argument << 16 | offset */
} Sig;
enum { F_UNFIT = 1, F_VARARGS = 2, F_RECV = 4 };

typedef struct {
    u32 type, target, pc, stood, result;
    u32 a[4], f[4], st[8], ma[4], mf[4], mst[8];
    u32 np, pat[24], pw[24];    /* words of locals a stood-in callee was handed */
} Event;
enum { E_CALL, E_READ, E_WRITE };

typedef struct {
    u32 a, an, b, bn;
    u32 nconst, consts[64];
    u32 ret[4], nparams;
    u32 argkind[4], argbase[4];
    u32 minuse, maxtrials, want, never;
    u64 maxsteps, seed;
    u32 nitems, items[1024][2];
} Job;

enum { D_NONE, D_EVENT, D_EXTRA, D_FEWER, D_FAULT, D_LONG, D_SAVED, D_FSAVED, D_V0, D_V1, D_F0, D_F1, D_MEM, D_NORETURN };
typedef struct {
    s32 kind;
    u32 where, a, b, index, pc, addr, alias, stood, stopped;
    Event ea, eb;
    u32 arg[4], farg[2], nin, in[32][2];
} Diff;

typedef struct {
    u32 trials, agreed, differ, aliasonly, softened, covered, stopped, junk, runs;
    u32 lastfault, lastpc, lastaddr, never, returned;
    u64 steps;
    u8 cov[MAXINS];
    u8 way[MAXINS];             /* the ways each branch went: 1 on, 2 taken */
    u8 covb[MAXINS], wayb[MAXINS];      /* the same of the copy */
    u32 latediffer;             /* states that differed when a callee was made to change memory */
    u32 nstood, stood[64];      /* callees that never ran for real */
    u32 nran, ran[256];         /* and those that did */
    Diff diff;
} Result;

static Cell *C;
static Info *I;
static u32 img[AREA / 4], linkwords[LINKSIZE / 4];
static u8 what[AREA / 4], segof[AREA / 4], loaded[SEGS];
enum { W_NONE, W_DATA, W_CONST, W_TEXT };       /* what lies there now: nothing, data, constants, code */
static struct { u32 *w, p, n, text, constant; } seg[SEGS];      /* address, words, and how many are code; the first constant */
static Dec dtext[AREA / 4], dlink[LINKSIZE / 4];
static int fno[AREA / 4];
static Sig *sig;
static u8 jmask[AREA / 4];
static u32 jcalls[4096][2], njcalls, nfn;
static u32 fnva[MAXFN];
static u32 epoch = 1, *touched, nt, *known, nknown;
static Job J;
static Result Q;

/* ------------------------------------------------------------------ */
enum {
    BAD, SLL, SRL, SRA, SLLV, SRLV, SRAV, JR, JALR, BREAK, SYNC, MFHI, MTHI, MFLO, MTLO, DSLLV, DSRLV, DSRAV,
    MULT, MULTU, DIV, DIVU, DMULT, DMULTU, DDIV, DDIVU, ADDU, SUBU, AND, OR, XOR, NOR, SLT, SLTU, DADDU, DSUBU,
    DSLL, DSRL, DSRA, DSLL32, DSRL32, DSRA32, BLTZ, BGEZ, BLTZL, BGEZL, JJ, JAL, BEQ, BNE, BLEZ, BGTZ, BEQL, BNEL,
    BLEZL, BGTZL, ADDIU, SLTI, SLTIU, ANDI, ORI, XORI, LUI, DADDIU, LB, LH, LWL, LW, LBU, LHU, LWR, LWU, SB, SH,
    SWL, SW, SWR, CACHE, LWC1, LDC1, SWC1, SDC1, LD, SD, MFC0, MTC0, MFC1, MTC1, CFC1, CTC1, BC1F, BC1T, BC1FL,
    BC1TL, NOCODE, FADD, FSUB, FMUL, FDIV, FSQRT, FABS, FMOV, FNEG, CVTS, CVTD, CVTW, ROUNDW, TRUNCW, CEILW, FLOORW, CMP, TEQ
};

static Dec decode(u32 w) {
    Dec d = { BAD, (w >> 21) & 31, (w >> 16) & 31, (w >> 11) & 31, (s16)w };
    u32 op = w >> 26, f = w & 63;
    static const u8 sp[64] = {
        [0] = SLL, [2] = SRL, [3] = SRA, [4] = SLLV, [6] = SRLV, [7] = SRAV, [8] = JR, [9] = JALR, [13] = BREAK,
        [15] = SYNC, [16] = MFHI, [17] = MTHI, [18] = MFLO, [19] = MTLO, [20] = DSLLV, [22] = DSRLV, [23] = DSRAV,
        [24] = MULT, [25] = MULTU, [26] = DIV, [27] = DIVU, [28] = DMULT, [29] = DMULTU, [30] = DDIV, [31] = DDIVU,
        [32] = ADDU, [33] = ADDU, [34] = SUBU, [35] = SUBU, [36] = AND, [37] = OR, [38] = XOR, [39] = NOR,
        [42] = SLT, [43] = SLTU, [44] = DADDU, [45] = DADDU, [46] = DSUBU, [47] = DSUBU, [52] = TEQ, [56] = DSLL,
        [58] = DSRL, [59] = DSRA, [60] = DSLL32, [62] = DSRL32, [63] = DSRA32 };
    static const u8 top[64] = {
        [2] = JJ, [3] = JAL, [4] = BEQ, [5] = BNE, [6] = BLEZ, [7] = BGTZ, [8] = ADDIU, [9] = ADDIU, [10] = SLTI,
        [11] = SLTIU, [12] = ANDI, [13] = ORI, [14] = XORI, [15] = LUI, [20] = BEQL, [21] = BNEL, [22] = BLEZL,
        [23] = BGTZL, [24] = DADDIU, [25] = DADDIU, [32] = LB, [33] = LH, [34] = LWL, [35] = LW, [36] = LBU,
        [37] = LHU, [38] = LWR, [39] = LWU, [40] = SB, [41] = SH, [42] = SWL, [43] = SW, [46] = SWR, [47] = CACHE,
        [49] = LWC1, [53] = LDC1, [55] = LD, [57] = SWC1, [61] = SDC1, [63] = SD };
    static const u8 fp[64] = {
        [0] = FADD, [1] = FSUB, [2] = FMUL, [3] = FDIV, [4] = FSQRT, [5] = FABS, [6] = FMOV, [7] = FNEG,
        [12] = ROUNDW, [13] = TRUNCW, [14] = CEILW, [15] = FLOORW, [32] = CVTS, [33] = CVTD, [36] = CVTW };
    if (op == 0) {
        d.op = sp[f];
        d.imm = (w >> 6) & 31;
        if (d.op == BREAK) d.imm = (w >> 16) & 0x3ff;
    } else if (op == 1) {
        d.op = d.rt == 0 ? BLTZ : d.rt == 1 ? BGEZ : d.rt == 2 ? BLTZL : d.rt == 3 ? BGEZL : BAD;
    } else if (op == 16) {
        d.op = d.rs == 0 ? MFC0 : d.rs == 4 ? MTC0 : BAD;
    } else if (op == 17) {
        if (d.rs == 0) d.op = MFC1;
        else if (d.rs == 2) d.op = CFC1;
        else if (d.rs == 4) d.op = MTC1;
        else if (d.rs == 6) d.op = CTC1;
        else if (d.rs == 8) d.op = d.rt == 0 ? BC1F : d.rt == 1 ? BC1T : d.rt == 2 ? BC1FL : BC1TL;
        else if (d.rs == 16 || d.rs == 17 || d.rs == 20) {
            /* rs: format, rt: ft, rd: fs, imm: fd or the condition */
            d.op = f >= 48 ? CMP : fp[f];
            d.imm = f >= 48 ? f & 15 : (w >> 6) & 31;
        }
    } else {
        d.op = top[op];
        if (op == 2 || op == 3) d.imm = (w & 0x3ffffff) << 2;
        else if (op >= 12 && op <= 14) d.imm = w & 0xffff;
        else if (op == 15) d.imm = (s32)(w << 16);
    }
    return d;
}

/* ------------------------------------------------------------------ */
static u64 mix(u64 x) {
    x += 0x9E3779B97F4A7C15ull;
    x = (x ^ (x >> 30)) * 0xBF58476D1CE4E5B9ull;
    x = (x ^ (x >> 27)) * 0x94D049BB133111EBull;
    return x ^ (x >> 31);
}
static u64 rng;
static u32 rnd(void) { rng = mix(rng); return (u32)(rng >> 16); }

static State *cur;              /* the state being run */
static u32 regions;
static int usedalias;

static u32 newregion(void) { return K0(REGION + (regions++ % REGIONS) * REGIONSIZE + 0x800); }

static float asf(u32 x) { float f; memcpy(&f, &x, 4); return f; }
static u32 asu(float f) { u32 x; memcpy(&x, &f, 4); return x; }

static u32 small(u64 h, int bits) {
    /* a value for a field of this many bits */
    u32 m = bits == 32 ? ~0u : (1u << bits) - 1, k = (h >> 8) & 31, r = (u32)(h >> 32);
    if ((cur->seed >> 60 & 3) == 0 && h & 1) return 0;
    if (k < 7) return 0;
    if (k < 16) return r % 5;
    if (k < 20) return r % 20;
    if (k < 24 && J.nconst) return (J.consts[(r >> 2) % J.nconst] + ((r & 3) == 1) - ((r & 3) == 2)) & m;
    if (k < 26) return -(r % 4) & m;
    if (k < 28) return bits == 32 ? (u32)(s32)(s16)r : r & 0x7f;
    if (k < 30) return bits == 32 ? r & 0xfffff : r & 0xfff & m;
    return r & m;
}

static u64 cellseed(u32 p) {
    int k;
    for (k = 3; k >= 0; k--) if (cur->alt[k] && !(mix(cur->alt[k] + p) & 3)) return cur->alt[k];
    return cur->seed;
}

static u32 gen(u32 p, u32 kind, u32 base) {
    u64 h = mix(cellseed(p) ^ (u64)p * 0x10001);
    u32 r = (u32)(h >> 24);
    switch (kind) {
    case K_BYTE:
        return small(h, 8) << 24 | small(mix(h), 8) << 16 | small(mix(h + 1), 8) << 8 | small(mix(h + 2), 8);
    case K_HALF:
        return small(h, 16) << 16 | small(mix(h), 16);
    case K_FLOAT:
        switch (h & 7) {
        case 0: return 0;
        case 1: return asu(1.0f);
        case 2: return asu(-1.0f);
        case 3: return asu((float)(s32)(r % 2001) - 1000.0f);
        case 4: return asu(((s32)(r % 200001) - 100000) * 0.001f);
        case 5: return asu((float)(s32)(r % 21) - 10.0f);
        case 6: return asu(((s32)(r % 2001) - 1000) * 0.001f);
        default: return asu((float)(s16)r * 16.0f);
        }
    case K_PTR:
        if ((h & 15) < 2) return 0;
        if ((h & 15) == 2 && cur->mode & M_ALIAS && regions) {
            usedalias = 1;
            return K0(REGION + (r % (regions < REGIONS ? regions : REGIONS)) * REGIONSIZE + 0x800);
        }
        return base;
    case K_CODE:
        return K0(OPAQUE + (r & 3) * 16);
    case K_INDEX:
        return (r & 3) * ((r & 4) ? 4 : 1);
    case K_ARG8: case K_ARG16: {        /* a narrow argument: widened, or now and then with junk above it */
        int bits = kind == K_ARG8 ? 8 : 16;
        u32 v = small(h, bits), up = ~0u << bits;
        if ((r & 15) == 0) return v | ((u32)(h >> 40) << bits);
        return r & 16 && v >> (bits - 1) & 1 ? v | up : v;
    }
    default:
        return small(h, 32);
    }
}

INL int isimage(u32 p) { return p - TEXT < AREA && what[(p - TEXT) >> 2]; }
INL int isfixed(u32 p) { return p - TEXT < AREA && what[(p - TEXT) >> 2] >= W_CONST; }

static void fill(Cell *c, u32 p, u32 kind) {
    u32 v;
    Info *i = &I[p >> 2];
    c->stamp = epoch;
    memset(c->org, 0, sizeof c->org + sizeof c->off);
    if (nt < 0x400000) touched[nt++] = p >> 2;
    if (p >= STACK && p < SP0) {
        v = (u32)mix(cur->seed ^ 77) | 1;       /* junk, the same all over the stack */
    } else if (p - LINK < LINKSIZE) {
        v = linkwords[(p - LINK) >> 2];
    } else {
        if (!i->kind) {
            i->kind = kind ? kind : K_WORD;
            known[nknown++] = p >> 2;
        }
        if (isimage(p)) {
            v = img[(p - TEXT) >> 2];
            if (!isfixed(p) && !v && (mix(cellseed(p) + p) & 3) == 0) v = gen(p, i->kind, i->base);
        } else {
            v = gen(p, i->kind, i->base);
        }
        if (i->hintmask && mix(cellseed(p) + p * 7) & 3) v = (v & ~i->hintmask) | i->hint;
    }
    c->init = c->v[0] = c->v[1] = v;
}

INL Cell *cell(u32 p, u32 kind) {
    Cell *c = &C[p >> 2];
    if (UNLIKELY(c->stamp != epoch)) fill(c, p, kind);
    return c;
}

static int setpatch(State *s, u32 p, u32 mask, u32 val) {
    u32 k;
    for (k = 0; k < s->np; k++)
        if (s->patch[k].p == p) {
            s->patch[k].val = (s->patch[k].val & ~mask) | (val & mask);
            s->patch[k].mask |= mask;
            return 1;
        }
    if (s->np == MAXPATCH) return 0;
    s->patch[s->np++] = (Patch){ p, mask, val & mask };
    return 1;
}

/* ------------------------------------------------------------------ */
typedef struct { s64 r[32], hi, lo; u32 f[32], fcr, pc, npc; } Regs;
static Regs R[2], R0;
/* Of each register: its origins, the main one and another, and how a value put
 * there reaches it: to make the register v, the place must hold v + off, or
 * off - v when neg. k: what the register was compared with or masked by. */
typedef struct { u32 o, off, k, neg; } Org;
typedef struct { Org a, b; } Orgs;
static Orgs og[32];
static u32 foa[32], fkk, forg, forg2;
static Org jumpon;              /* the last bounds check, and its bound */
typedef struct { u32 run, taken, bound, pc, nload, alt[4]; Org o[4]; } Branch;
static Branch blog[MAXINS], deep;
static u32 ndeep, arenanext, arenaend;
static Branch trace[4096];      /* when hunting: the branches in the order they came */
static u32 ntrace, tracing;
static Branch spin[64];         /* the last branches before a run was found to go on for ever */
static u32 nspin, spun, marked; /* marked: the stores made when three quarters of the steps allowed were run */
static struct { u32 p, w, call; } loads[64];    /* the function's own last loads, and after how many calls */
static u32 nload;
static u32 recent[64], nrecent; /* the last whole words read, by any function */
static u8 dseen[AREA / 4][2];  /* how often each branch of a callee went each way, up to DEEP */
enum { DEEP = 8 };
static u32 runno;
static u16 edge[MAXINS][2], aimed[MAXINS];
static u8 covrun[MAXINS], cov[MAXINS], way[MAXINS], covrunb[MAXINS];
static Event ev[MAXEV];
static u32 nev, evi, nstand, nhw, stopat, nstops, ncalls;
static struct { u32 ra, fno, back; } cs[256];
static u32 depth;
static u64 steps[2], lastcall;
static u32 nstore;
static Diff dif;
static u32 inlog[32][2], nin, junkread;
static u8 fnstand[MAXFN], fnranreal[MAXFN], fnstood[MAXFN];
static u16 fnfail[MAXFN];
static struct { u32 n, nv, max, or, v[9]; } obs[MAXFN];      /* results seen from the real callees */

static void observe(u32 f, u32 v) {
    u32 k;
    obs[f].n++, obs[f].or |= v;
    if (v > obs[f].max) obs[f].max = v;
    for (k = 0; k < obs[f].nv; k++) if (obs[f].v[k] == v) return;
    if (obs[f].nv < 9) obs[f].v[obs[f].nv++] = v;
}

static int ispointer(u32 v) { return v >> 29 == 4 && (v & 0x1FFFFFFF) < RAM; }

/* is a made-up result of the kind the real callee was seen to give? */
static int plausible(u32 f, u32 v) {
    u32 k, m = obs[f].or, ptr = 0;
    if (!sig[f].v0) return 1;
    for (k = 0; k < obs[f].nv; k++) {
        if (obs[f].v[k] == v) return 1;
        ptr |= ispointer(obs[f].v[k]);
    }
    if (ptr) return ispointer(v) && !(v & 3);
    if (obs[f].nv < 9) return 0;
    for (k = 1; k < 32; k <<= 1) m |= m >> k;
    return v <= obs[f].max && !(v & ~m);
}

enum { X_OK = 1, X_STOP, X_ADDR, X_RO, X_BREAK, X_JUMP, X_LIMIT, X_EVENTS, X_DIFF, X_BAD, X_SPIN };
static struct { u32 kind, pc, addr, o1, o2; } flt;

static int instack(u32 a) { a &= 0x1FFFFFFF; return a >= STACK && a < SP0; }

/* one value to its reader on either side: equal, both places in the dead
 * frame, or a literal of the copy that reads as the original's */
static int same(u32 a, u32 b, int deep) {
    u32 lo = 0, hi = J.nitems, k, pa = a & 0x1FFFFFFF, pb = b & 0x1FFFFFFF;
    if (a == b) return 1;
    if (a >> 29 != 4 || b >> 29 != 4) return 0;
    if (a - J.a < 4 * J.an && b - J.b == a - J.a) return 1;     /* a place in its own code, left over from a switch */
    if (instack(a) && instack(b)) return 1;
    if (deep > 4 || pb - LINK >= LINKSIZE || !isimage(pa)) return 0;
    while (lo < hi) {
        k = (lo + hi) / 2;
        if (J.items[k][1] <= b) lo = k + 1; else hi = k;
    }
    if (lo == J.nitems || b < J.items[lo][0]) return 0;
    hi = J.items[lo][1];
    for (k = 0; b + k < hi; k++) {
        u32 x, y;
        if (!isimage(pa + k)) return 0;
        if (!((b + k) & 3) && !((a + k) & 3) && b + k + 4 <= hi && isimage(pa + k + 3)) {
            x = img[(pa + k - TEXT) >> 2], y = linkwords[(pb + k - LINK) >> 2];
            if (x == y || same(x, y, deep + 1)) { k += 3; continue; }
        }
        x = img[(pa + k - TEXT) >> 2] >> (24 - 8 * ((pa + k) & 3)) & 255;
        y = linkwords[(pb + k - LINK) >> 2] >> (24 - 8 * ((pb + k) & 3)) & 255;
        if (x != y) {
            for (; b + k < hi; k++)             /* only padding left */
                if (linkwords[(pb + k - LINK) >> 2] >> (24 - 8 * ((pb + k) & 3)) & 255) return 0;
            return 1;
        }
    }
    return 1;
}
static int same_m(u32 a, u32 b, u32 m) { return m == ~0u ? same(a, b, 0) : !((a ^ b) & m); }

/* an event: noted on side 0, held against the note on side 1 */
static int event(int side, const Event *e) {
    u32 k;
    const Event *a;
    if (side == 0) {
        if (nev == MAXEV) { flt.kind = X_EVENTS; return 0; }
        ev[nev++] = *e;
        return 1;
    }
    a = &ev[evi];
    dif.index = evi;
    dif.eb = *e;
    if (evi == nev) { dif.kind = D_EXTRA; dif.pc = e->pc; return 0; }
    dif.ea = *a;
    evi++;
    if (a->type == e->type && a->target == e->target) {
        for (k = 0; k < 4; k++) if (!same_m(a->a[k], e->a[k], a->ma[k])) { dif.where = k; goto bad; }
        for (k = 0; k < 4; k++) if ((a->f[k] ^ e->f[k]) & a->mf[k]) { dif.where = 8 + k; goto bad; }
        for (k = 0; k < a->np; k++) if (k >= e->np || a->pat[k] != e->pat[k] || !same(a->pw[k], e->pw[k], 0)) { dif.where = 32 + k; goto bad; }
        for (k = 0; k < 8; k++) if (!same_m(a->st[k], e->st[k], a->mst[k])) { dif.where = 16 + k; goto bad; }
        return 1;
    }
    dif.where = 99;
bad:
    dif.kind = D_EVENT;
    dif.pc = e->pc;
    return 0;
}

/* an access outside RAM: hardware, or a fault. 1: done, *v holds a load's word */
static int outside(int side, u32 a, u32 w, int store, u32 *v, u32 pc, u32 rs) {
    /* The code names the registers of the machine itself. An address up there
     * that came out of the made-up data is a bad pointer like any other. */
    if (!(a & (w - 1)) && a >= 0xA3000000 && a < 0xC0000000 && (side == 1 || !(og[rs].a.o | og[rs].b.o))) {
        Event e = { 0 };
        e.type = store ? E_WRITE : E_READ;
        e.target = a;
        e.pc = pc;
        e.ma[0] = e.ma[1] = ~0u;
        e.a[0] = w;
        if (store) e.a[1] = *v & (w == 4 ? ~0u : (1u << 8 * w) - 1);
        if (!event(side, &e)) return 0;
        if (!store) *v = cell(HWR + (nhw++ & 0x3fff) * 4, K_WORD)->init;
        return 1;
    }
    if (side == 1 && !store && !(a & (w - 1)) && a >> 30 == 2) {
        *v = 0xDEADBEEF;        /* no memory there, but the machine goes on */
        return 1;
    }
    flt.kind = X_ADDR, flt.pc = pc, flt.addr = a, flt.o1 = og[rs].a.o, flt.o2 = og[rs].b.o;
    return 0;
}

/* a stored value takes its origin along */
INL void sorg(Cell *c, u32 p, u32 w, u32 o, u32 off) {
    u32 k, code = o >> 24 & 7;
    if (!o) o = NOORG;
    else if (!(o & SCALED) && w < 4 && code > w) o = ((o & 0xFFFFFF) + (code == 3 ? 4 : code) - w) | w << 24;
    for (k = 0; k < w; k++) c->org[(p + k) & 3] = o, c->off[(p + k) & 3] = off;
}

static int has(const u16 *l, u32 n, u32 x) { while (n--) if (l[n] == x) return 1; return 0; }

/* a call of the function's own is over: leave what the state says it left */
static void leave(int side) {
    u32 k;
    for (k = 0; k < cur->nlate; k++)
        if (cur->call[k] == ncalls) {
            const Patch *q = &cur->late[k];
            Cell *c = cell(q->p, K_WORD);
            c->v[side] = (c->v[side] & ~q->mask) | q->val;
            if (side == 0) sorg(c, 0, 4, 0, 0);
        }
}

/* The callee is about to run. 1: go on (for real, or it was stood in for);
 * 0: stop with flt or dif set. */
static int enter(int side, u32 via) {
    Regs *q = &R[side];
    u32 t = q->pc, p = t & 0x1FFFFFFF, k;
    int f = -1, st, opaque = p >= OPAQUE && p < OPAQUE + 0x1000 && t >> 29 == 4;
    const Sig *s;
    if (!opaque) {
        if (t >> 29 != 4 || p < TEXT || p - TEXT >= AREA || t & 3 || (f = fno[(p - TEXT) >> 2]) < 0) {
            flt.kind = X_JUMP, flt.pc = via, flt.addr = t;
            return 0;
        }
        s = &sig[f];
        st = s->flags & F_UNFIT || fnstand[f] || has(cur->stand, cur->nstand, f);
        if (!st && depth == 0 && cur->mode & M_STAND && !(s->flags & F_VARARGS) && !has(cur->real, cur->nreal, f)) {
            st = 1;
            for (k = 0; k < 4; k++) if (s->a[k] && instack((u32)q->r[4 + k])) st = 0;
        }
    } else {
        st = 1;
        s = NULL;
    }
    if (depth == 0 || st) {
        Event e = { 0 };
        e.type = E_CALL, e.target = t, e.pc = via, e.stood = st;
        if (depth == 0) {
            /* a function that never returns is compared at any call, another
             * at the calls that are never made for real */
            if (cur->mode & M_STOP && (Q.never || (st && (!s || s->flags & F_UNFIT))) && nstops++ == stopat) { flt.kind = X_STOP; return 0; }
            ncalls++;
        }
        if (s) {
            memcpy(e.ma, s->a, sizeof e.ma);
            memcpy(e.mf, s->f, sizeof e.mf);
            memcpy(e.mst, s->st, sizeof e.mst);
        } else if (via - K0(TEXT) < AREA) {
            for (k = 0; k < 4; k++) e.ma[k] = jmask[(via - K0(TEXT)) >> 2] >> k & 1 ? ~0u : 0;
        }
        for (k = 0; k < 4; k++) e.a[k] = (u32)q->r[4 + k], e.f[k] = q->f[12 + k];
        for (k = 0; k < 8; k++)
            if (e.mst[k]) {
                u32 a = ((u32)q->r[29] & 0x1FFFFFFF) + 16 + 4 * k;
                e.st[k] = a < RAM ? cell(a & ~3u, K_WORD)->v[side] : 0;
            }
        if (st && s && depth == 0)
            for (k = 0; k < s->nrd; k++) {
                u32 a = (u32)q->r[4 + (s->rd[k] >> 16)];
                if (!instack(a) || a & 3) continue;
                a = (a & 0x1FFFFFFF) + (s->rd[k] & 0xffff);
                if (a >= SP0) continue;
                e.pat[e.np] = s->rd[k];
                e.pw[e.np++] = cell(a, K_WORD)->v[side];
            }
        if (!event(side, &e)) return 0;
    }
    if (st) {
        u32 b = STAND + (nstand++ & 0xfff) * 16, junk = (u32)mix(b ^ cur->seed);
        if (side == 0 && f >= 0) fnstood[f] = 1;
        if (s && s->flags & F_RECV && (u32)q->r[5]) {
            u32 a = (u32)q->r[5] & 0x1FFFFFFF;
            if (a < RAM && !(a & 3) && !isfixed(a)) {
                Cell *c = cell(a, K_WORD);
                c->v[side] = cell(b + 4, K_WORD)->init;
                if (side == 0) sorg(c, 0, 4, (b + 4) | 3u << 24, 0);
            }
        }
        for (k = 1; k < 32; k++)
            if (k < 16 || k == 24 || k == 25) q->r[k] = (s32)(junk + k), og[k] = (Orgs){ 0 };
        for (k = 0; k < 20; k++) q->f[k] = 0x3F800000 + k, foa[k] = 0;
        q->hi = q->lo = (s32)junk;
        q->r[2] = (s32)cell(b, K_WORD)->init;
        if (side == 0) ev[nev - 1].result = (u32)q->r[2];
        q->r[3] = (s32)cell(b + 4, K_WORD)->init;
        q->f[0] = cell(b + 8, K_FLOAT)->init;
        q->f[1] = cell(b + 12, K_FLOAT)->init;
        if (side == 0) og[2].a.o = b | 3u << 24, og[3].a.o = (b + 4) | 3u << 24, foa[0] = (b + 8) | 3u << 24;
        q->pc = (u32)q->r[31];
        q->npc = q->pc + 4;
        if (depth == 0 && cur->nlate) leave(side);
        return 1;
    }
    if (depth == 255) { flt.kind = X_LIMIT; return 0; }
    cs[depth].back = (u32)q->r[31];
    /* the same return address on both sides: it is left lying in the stack */
    if (depth == 0) q->r[31] = (s32)K0(RETS + (ncalls & 0x1fff) * 8);
    cs[depth].ra = (u32)q->r[31];
    cs[depth].fno = f;
    depth++;
    return 1;
}

static u32 fbits(float f) { return f != f ? 0x7FBFFFFF : asu(f); }
static u64 dbits(double d) { u64 x; memcpy(&x, &d, 8); return d != d ? 0x7FF7FFFFFFFFFFFFull : x; }

INL double getd(const u32 *f, int k) {
    u64 x = (u64)f[k | 1] << 32 | f[k & 30];
    double d;
    memcpy(&d, &x, 8);
    return d;
}

/* d comes of x and y, no telling how */
INL void scaled(Orgs *d, const Orgs *x, const Orgs *y, u32 sc) {
    Orgs n = { 0 };
    n.a.o = x->a.o ? x->a.o : y ? y->a.o : 0;
    n.b.o = x->a.o ? (y && y->a.o ? y->a.o : x->b.o) : y ? y->b.o : 0;
    if (n.a.o) n.a.o |= sc;
    if (n.b.o) n.b.o |= sc;
    *d = n;
}
/* d = x + y, or x - y */
INL void sum(Orgs *d, const Orgs *x, u32 ux, const Orgs *y, u32 uy, int minus) {
    Orgs n = { 0 };
    Org p = x->a.o ? x->a : x->b, q = y->a.o ? y->a : y->b;
    if (!q.o && x->a.o) q = x->b, q.off -= (q.neg ? -1 : 1) * (minus ? -uy : uy);
    else if (minus) q.off += (q.neg ? -1 : 1) * ux, q.neg = !q.neg;
    else q.off -= (q.neg ? -1 : 1) * ux;
    p.off -= (p.neg ? -1 : 1) * (minus ? -uy : uy);
    p.k = q.k = 0;
    if (p.o) n.a = p, n.b = q; else n.a = q;
    if (!n.a.o) n.a = (Org){ 0 };
    if (!n.b.o) n.b = (Org){ 0 };
    *d = n;
}
/* d is x against y */
INL void against(Orgs *d, const Orgs *x, u32 ux, const Orgs *y, u32 uy) {
    Orgs n = { x->a, y->a };
    if (!n.b.o) n.b = x->b, n.b.k = uy; else n.b.k = ux;
    n.a.k = uy;
    if (!n.a.o) n.a = n.b, n.b = (Org){ 0 };
    if (!n.a.o) n = (Orgs){ 0 };
    *d = n;
}
/* the same value, or with a constant k added or compared */
INL void with(Orgs *d, const Orgs *x, u32 add, u32 k) {
    Orgs n = *x;
    n.a.off -= n.a.neg ? -add : add, n.b.off -= n.b.neg ? -add : add;
    n.a.k = n.b.k = k;
    if (!n.a.o) n.a = (Org){ 0 };
    if (!n.b.o) n.b = (Org){ 0 };
    *d = n;
}
#define SUM(to, m) do { if (S == 0) sum(&og[to], &og[d->rs], U(d->rs), &og[d->rt], U(d->rt), m); } while (0)
#define AGAINST do { if (S == 0) against(&og[d->rd], &og[d->rs], U(d->rs), &og[d->rt], U(d->rt)); } while (0)
#define WITH(add, k) do { if (S == 0) with(&og[d->rt], &og[d->rs], add, k); } while (0)

/* where a loaded value came from */
INL void lorg(Cell *c, u32 p, u32 w, u32 rs, u32 rt, u32 dep) {
    u32 o = c->org[p & 3], code = w == 4 ? 3 : w;
    if (isfixed(p)) {
        scaled(&og[rt], &og[rs], NULL, SCALED);
        return;
    }
    if (o == NOORG) o = 0;
    else if (o == 0) {
        o = p | code << 24;
        if (p >= STACK && p < SP0) { if (dep == 0) junkread = 1; }
        else if (dep == 0 && nin < 32) inlog[nin][0] = p, inlog[nin++][1] = c->init;
    } else if (!(o & SCALED) && (o >> 24 & 7) == 3 && w < 4) o = ((o & 0xFFFFFF) + (p & 3)) | code << 24;
    Org index = isimage(p) && og[rs].a.o ? (Org){ og[rs].a.o | SCALED } : (Org){ 0 };    /* one of a table's */
    og[rt] = (Orgs){ { o, o ? c->off[p & 3] : 0, 0, 0 }, index };
}

static void note(Branch *b) {
    b->nload = nload;
    if (ntrace < 4096) trace[ntrace++] = *b;
}

INL int run(const int S) {
    Regs *q = &R[S];
    s64 *r = q->r;
    u32 *f = q->f;
    u32 pend = 0, via = 0, divorg = 0, done = 0;
    Regs snap;
    memset(&snap, 0, sizeof snap);
    nstore = 0;
    u64 n = 0, own = 0;
    const u64 lim = S ? steps[0] * 2 + 20000 : 400000, ownlim = S ? lim : 120000;
    const u32 base = S ? J.b : J.a;
    q->pc = base, q->npc = base + 4;
    *q = R0;
    q->pc = base, q->npc = base + 4;
    depth = nstand = nhw = ncalls = nstops = 0;
    if (S == 0) {
        nev = 0;
        nin = 0;
        lastcall = 0;
        runno++;
        ndeep = 0;
        ntrace = nload = nspin = nrecent = 0;
        memset(covrun, 0, J.an);
    } else {
        evi = 0;
        memset(covrunb, 0, sizeof covrunb);
    }
#define FAULT(K, A) do { flt.kind = K, flt.pc = pc, flt.addr = A, flt.o1 = flt.o2 = 0; goto out; } while (0)
#define NOORGS(d) do { if (S == 0) og[d] = (Orgs){ 0 }; } while (0)
#define ORG2(d, x, y, sc) do { if (S == 0) scaled(&og[d], &og[x], &og[y], sc); } while (0)
#define SX(x) ((s64)(s32)(x))
#define U(x) ((u32)r[x])
#define SETD(k, v) do { u64 v_ = (v); f[(k) | 1] = (u32)(v_ >> 32); f[(k) & 30] = (u32)v_; } while (0)
    for (;;) {
        u32 pc = q->pc, idx;
        const Dec *d;
        if (UNLIKELY(pend) && --pend == 0) {
            if (via) {
                if (S == 0 && depth == 0) lastcall = n;
                if (!enter(S, via)) goto out;
                via = 0;
                continue;
            }
            if (depth == 0) {
                if (pc != K0(MAGIC)) FAULT(X_JUMP, pc);
                flt.kind = X_OK;
                goto out;
            }
            depth--;
            if (pc != cs[depth].ra) FAULT(X_JUMP, pc);
            if (S == 0) fnranreal[cs[depth].fno] = 1;
            if (depth == 0) {
                if (S == 0) observe(cs[0].fno, U(2));
                pc = cs[0].back, q->pc = pc, q->npc = pc + 4;
                if (cur->nlate) leave(S);
            }
        }
        if (depth == 0) {
            idx = (pc - base) >> 2;
            if (S == 0 && idx < J.an) covrun[idx] |= 1;
            if (S == 1 && idx < MAXINS) covrunb[idx] |= 1;
            if (++own > ownlim) FAULT(X_LIMIT, 0);
            /* the very state it was in before, with nothing done since: it is there for good */
            if (UNLIKELY(own >= 1024)) {
                if ((own & (own - 1)) == 0) snap = *q, done = nstore + ncalls + nhw;
                else if (pc == snap.pc && done == nstore + ncalls + nhw && !memcmp(q, &snap, sizeof snap)) FAULT(X_SPIN, 0);
            }
        } else idx = MAXINS;
        if (UNLIKELY(n == lim / 4 * 3 || own == ownlim / 4 * 3)) marked = nstore;
        if (++n > lim) FAULT(X_LIMIT, 0);
        if (pc - K0(TEXT) < AREA) d = &dtext[(pc - K0(TEXT)) >> 2];
        else if (pc - K0(LINK) < 0x40000) d = &dlink[(pc - K0(LINK)) >> 2];
        else FAULT(X_JUMP, pc);
        q->pc = q->npc;
        q->npc += 4;
        switch (d->op) {
        case SLL: r[d->rd] = SX(U(d->rt) << d->imm); ORG2(d->rd, d->rt, 0, SCALED); break;
        case SRL: r[d->rd] = SX(U(d->rt) >> d->imm); ORG2(d->rd, d->rt, 0, SCALED); break;
        case SRA: r[d->rd] = SX((s32)U(d->rt) >> d->imm); ORG2(d->rd, d->rt, 0, SCALED); break;
        case SLLV: r[d->rd] = SX(U(d->rt) << (U(d->rs) & 31)); ORG2(d->rd, d->rt, d->rs, SCALED); break;
        case SRLV: r[d->rd] = SX(U(d->rt) >> (U(d->rs) & 31)); ORG2(d->rd, d->rt, d->rs, SCALED); break;
        case SRAV: r[d->rd] = SX((s32)U(d->rt) >> (U(d->rs) & 31)); ORG2(d->rd, d->rt, d->rs, SCALED); break;
        case DSLL: r[d->rd] = (s64)((u64)r[d->rt] << d->imm); ORG2(d->rd, d->rt, 0, SCALED); break;
        case DSRL: r[d->rd] = (s64)((u64)r[d->rt] >> d->imm); ORG2(d->rd, d->rt, 0, SCALED); break;
        case DSRA: r[d->rd] = r[d->rt] >> d->imm; ORG2(d->rd, d->rt, 0, SCALED); break;
        case DSLL32: r[d->rd] = (s64)((u64)r[d->rt] << (32 + d->imm)); ORG2(d->rd, d->rt, 0, SCALED); break;
        case DSRL32: r[d->rd] = (s64)((u64)r[d->rt] >> (32 + d->imm)); ORG2(d->rd, d->rt, 0, SCALED); break;
        case DSRA32: r[d->rd] = r[d->rt] >> (32 + d->imm); ORG2(d->rd, d->rt, 0, SCALED); break;
        case DSLLV: r[d->rd] = (s64)((u64)r[d->rt] << (r[d->rs] & 63)); ORG2(d->rd, d->rt, d->rs, SCALED); break;
        case DSRLV: r[d->rd] = (s64)((u64)r[d->rt] >> (r[d->rs] & 63)); ORG2(d->rd, d->rt, d->rs, SCALED); break;
        case DSRAV: r[d->rd] = r[d->rt] >> (r[d->rs] & 63); ORG2(d->rd, d->rt, d->rs, SCALED); break;
        case JR:
            q->npc = U(d->rs);
            if (d->rs == 31) pend = 2;
            else if (S == 0) {
                if (idx < J.an) {
                    Branch *b = &blog[idx];
                    b->run = runno, b->taken = 2;
                    b->o[0] = og[d->rs].a, b->o[1] = og[d->rs].b, b->o[2] = b->o[3] = (Org){ 0 };
                }
                if (U(d->rs) & 3) FAULT(X_JUMP, U(d->rs));
            }
            break;
        case JALR:
            if (S == 0 && idx < J.an && og[d->rs].b.o) {        /* a routine out of a table: the index is worth changing */
                Branch *b = &blog[idx];
                b->run = runno, b->taken = 2, b->bound = 0;
                b->o[0] = og[d->rs].b, b->o[1] = b->o[2] = b->o[3] = (Org){ 0 };
            }
            if (S == 0) flt.o1 = og[d->rs].a.o, flt.o2 = og[d->rs].b.o;
            q->npc = U(d->rs), r[d->rd] = SX(pc + 8), pend = 2, via = pc;
            NOORGS(d->rd);
            break;
        case JAL: q->npc = (pc & 0xF0000000) | d->imm, r[31] = SX(pc + 8), pend = 2, via = pc, flt.o1 = flt.o2 = 0; break;
        case JJ: q->npc = (pc & 0xF0000000) | d->imm; break;
        case BREAK:
            FAULT(X_BREAK, d->imm);
        case TEQ: if (r[d->rs] == r[d->rt]) FAULT(X_BREAK, 0); break;
        case SYNC: case CACHE: break;
        case MFHI: r[d->rd] = q->hi; if (S == 0) og[d->rd] = (Orgs){ { divorg, 0, 0, 0 }, { 0 } }; break;
        case MFLO: r[d->rd] = q->lo; if (S == 0) og[d->rd] = (Orgs){ { divorg, 0, 0, 0 }, { 0 } }; break;
        case MTHI: q->hi = r[d->rs]; break;
        case MTLO: q->lo = r[d->rs]; break;
        case MULT: { s64 x = SX(U(d->rs)) * SX(U(d->rt)); q->lo = SX(x), q->hi = x >> 32; } goto muldiv;
        case MULTU: { u64 x = (u64)U(d->rs) * U(d->rt); q->lo = SX(x), q->hi = SX(x >> 32); } goto muldiv;
        case DIV: {
            s32 x = U(d->rs), y = U(d->rt);
            if (y == 0) q->lo = x < 0 ? 1 : -1, q->hi = x;
            else if (y == -1) q->lo = SX(-(u32)x), q->hi = 0;
            else q->lo = x / y, q->hi = x % y;
            goto muldiv;
        }
        case DIVU: {
            u32 x = U(d->rs), y = U(d->rt);
            if (y == 0) q->lo = -1, q->hi = SX(x);
            else q->lo = SX(x / y), q->hi = SX(x % y);
            goto muldiv;
        }
        case DMULT: { __int128 x = (__int128)r[d->rs] * r[d->rt]; q->lo = (s64)x, q->hi = (s64)(x >> 64); } goto muldiv;
        case DMULTU: { unsigned __int128 x = (unsigned __int128)(u64)r[d->rs] * (u64)r[d->rt]; q->lo = (s64)x, q->hi = (s64)(x >> 64); } goto muldiv;
        case DDIV:
            if (r[d->rt] == 0) q->lo = r[d->rs] < 0 ? 1 : -1, q->hi = r[d->rs];
            else if (r[d->rt] == -1) q->lo = (s64)-(u64)r[d->rs], q->hi = 0;
            else q->lo = r[d->rs] / r[d->rt], q->hi = r[d->rs] % r[d->rt];
            goto muldiv;
        case DDIVU:
            if (r[d->rt] == 0) q->lo = -1, q->hi = r[d->rs];
            else q->lo = (s64)((u64)r[d->rs] / (u64)r[d->rt]), q->hi = (s64)((u64)r[d->rs] % (u64)r[d->rt]);
        muldiv:
            /* a division's own origin is its divisor: that is what a break wants changed */
            if (S == 0) {
                int dv = d->op == DIV || d->op == DIVU || d->op == DDIV || d->op == DDIVU;
                u32 x = og[d->rs].a.o, y = og[d->rt].a.o;
                divorg = dv ? (y ? y : x) : x ? x : y;
                if (divorg) divorg |= SCALED;
            }
            break;
        case ADDU:
            if (S == 0) {       /* with nothing added it is a move */
                if (d->rt == 0) og[d->rd] = og[d->rs]; else if (d->rs == 0) og[d->rd] = og[d->rt];
                else sum(&og[d->rd], &og[d->rs], U(d->rs), &og[d->rt], U(d->rt), 0);
            }
            r[d->rd] = SX(U(d->rs) + U(d->rt));
            break;
        case SUBU: SUM(d->rd, 1); r[d->rd] = SX(U(d->rs) - U(d->rt)); break;
        case DADDU: r[d->rd] = (s64)((u64)r[d->rs] + (u64)r[d->rt]); ORG2(d->rd, d->rs, d->rt, 0); break;
        case DSUBU: r[d->rd] = (s64)((u64)r[d->rs] - (u64)r[d->rt]); ORG2(d->rd, d->rs, d->rt, 0); break;
        case AND: AGAINST; r[d->rd] = r[d->rs] & r[d->rt]; break;
        case OR:
            if (S == 0) { if (d->rt == 0) og[d->rd] = og[d->rs]; else if (d->rs == 0) og[d->rd] = og[d->rt]; else scaled(&og[d->rd], &og[d->rs], &og[d->rt], 0); }
            r[d->rd] = r[d->rs] | r[d->rt];
            break;
        case XOR: AGAINST; r[d->rd] = r[d->rs] ^ r[d->rt]; break;
        case NOR: r[d->rd] = ~(r[d->rs] | r[d->rt]); ORG2(d->rd, d->rs, d->rt, SCALED); break;
        case SLT: AGAINST; r[d->rd] = r[d->rs] < r[d->rt]; break;
        case SLTU: AGAINST; r[d->rd] = (u64)r[d->rs] < (u64)r[d->rt]; break;
        case SLTI: WITH(0, d->imm); r[d->rt] = r[d->rs] < d->imm; break;
        case SLTIU: WITH(0, d->imm); r[d->rt] = (u64)r[d->rs] < (u64)(s64)d->imm; if (S == 0 && depth == 0) jumpon = og[d->rt].a; break;
        case ADDIU: WITH(d->imm, 0); r[d->rt] = SX(U(d->rs) + d->imm); break;
        case DADDIU: r[d->rt] = r[d->rs] + d->imm; ORG2(d->rt, d->rs, 0, 0); break;
        case ANDI: WITH(0, d->imm); r[d->rt] = r[d->rs] & d->imm; break;
        case ORI: WITH(0, 0); r[d->rt] = r[d->rs] | d->imm; break;
        case XORI: WITH(0, d->imm); r[d->rt] = r[d->rs] ^ d->imm; break;
        case LUI: r[d->rt] = d->imm; NOORGS(d->rt); break;

#define BR(cond, likely) { \
            int t = (cond); \
            if (S == 0 && UNLIKELY(n + 512 > lim || own + 512 > ownlim)) { \
                Branch *b = &spin[nspin++ & 63]; \
                *b = (Branch){ 0, t }; \
                b->o[0] = og[d->rs].a, b->o[1] = og[d->rs].b; \
                if (d->op == BEQ || d->op == BNE || d->op == BEQL || d->op == BNEL) \
                    b->o[2] = og[d->rt].a, b->o[3] = og[d->rt].b, b->alt[0] = b->alt[1] = U(d->rt), b->alt[2] = b->alt[3] = U(d->rs); \
            } \
            int keep = idx < J.an; \
            if (S == 0 && keep) covrun[idx] |= 2 << t; \
            if (S == 1 && idx < MAXINS) covrunb[idx] |= 2 << t; \
            if (S == 0 && depth) {      /* one of the callees' branches that seldom go the other way */ \
                u8 *w = dseen[(pc - K0(TEXT)) >> 2]; \
                if (w[t] < DEEP) w[t]++; \
                if (w[!t] < DEEP) { \
                    ndeep++; \
                    keep = mix((u64)ndeep << 32 | runno) % ndeep == 0; \
                } \
            } \
            if (S == 0 && keep) { \
                Branch *b = idx < J.an ? &blog[idx] : &deep; \
                b->run = runno, b->taken = t, b->pc = pc; \
                b->o[0] = og[d->rs].a, b->o[1] = og[d->rs].b, b->alt[0] = b->alt[1] = 0; \
                if (d->op == BEQ || d->op == BNE || d->op == BEQL || d->op == BNEL) \
                    b->o[2] = og[d->rt].a, b->o[3] = og[d->rt].b, b->alt[0] = b->alt[1] = U(d->rt), b->alt[2] = b->alt[3] = U(d->rs); \
                else b->o[2] = b->o[3] = (Org){ 0 }; \
                b->bound = 0; \
                if (tracing && keep && !depth) note(b); \
            } \
            if (t) q->npc = pc + 4 + d->imm * 4; \
            else if (likely) q->pc = q->npc, q->npc += 4; \
        } break
        case BEQ: BR(r[d->rs] == r[d->rt], 0);
        case BNE: BR(r[d->rs] != r[d->rt], 0);
        case BLEZ: BR(r[d->rs] <= 0, 0);
        case BGTZ: BR(r[d->rs] > 0, 0);
        case BLTZ: BR(r[d->rs] < 0, 0);
        case BGEZ: BR(r[d->rs] >= 0, 0);
        case BEQL: BR(r[d->rs] == r[d->rt], 1);
        case BNEL: BR(r[d->rs] != r[d->rt], 1);
        case BLEZL: BR(r[d->rs] <= 0, 1);
        case BGTZL: BR(r[d->rs] > 0, 1);
        case BLTZL: BR(r[d->rs] < 0, 1);
        case BGEZL: BR(r[d->rs] >= 0, 1);
        case BC1F: case BC1T: case BC1FL: case BC1TL: {
            int c = q->fcr >> 23 & 1, t = d->op == BC1T || d->op == BC1TL ? c : !c;
            if (S == 0 && idx < J.an) {
                Branch *b = &blog[idx];
                b->run = runno, b->taken = t, b->pc = pc, covrun[idx] |= 2 << t;
                memset(b->o, 0, sizeof b->o);
                b->o[0].o = forg, b->o[2].o = forg2, b->o[0].k = b->o[2].k = fkk, b->bound = 1;
                if (tracing) note(b);
            }
            if (S == 1 && idx < MAXINS) covrunb[idx] |= 2 << t;
            if (t) q->npc = pc + 4 + d->imm * 4;
            else if (d->op == BC1FL || d->op == BC1TL) q->pc = q->npc, q->npc += 4;
        } break;

/* p: the physical address; c: its cell; x: the word. Outside RAM the access is done by outside(). */
#define AT(W, STORE) \
            u32 a = U(d->rs) + d->imm, p = a & 0x1FFFFFFF, x = 0; \
            Cell *c = NULL; \
            int in = !(a & (W - 1)) && a >> 30 == 2 && p < RAM; \
            (void)x; (void)c
#define LOADED(W, KIND) \
            if (__builtin_expect(in, 1)) { \
                c = cell(p, KIND); \
                x = c->v[S]; \
                if (S == 0) { \
                    if (!depth) loads[nload & 63].p = p, loads[nload & 63].w = W, loads[nload++ & 63].call = ncalls; \
                    if (W == 4) recent[nrecent++ & 63] = p; \
                    lorg(c, p, W, d->rs, d->rt, depth); \
                } \
                x = W == 4 ? x : W == 2 ? x >> (16 - 8 * (p & 2)) & 0xffff : x >> (24 - 8 * (p & 3)) & 0xff; \
            } else { \
                if (!outside(S, a, W, 0, &x, pc, d->rs)) goto out; \
                NOORGS(d->rt); \
            }
#define STORED(W, VAL) \
            x = VAL; \
            nstore++; \
            if (__builtin_expect(in, 1)) { \
                u32 sh = W == 4 ? 0 : W == 2 ? 16 - 8 * (p & 2) : 24 - 8 * (p & 3), m = (W == 4 ? ~0u : (1u << 8 * W) - 1) << sh; \
                if (UNLIKELY(isfixed(p) || (p - LINK < LINKSIZE + 0x80000))) { \
                    flt.kind = X_RO, flt.pc = pc, flt.addr = a, flt.o1 = og[d->rs].a.o, flt.o2 = og[d->rs].b.o; \
                    goto out; \
                } \
                c = cell(p, W); \
                c->v[S] = (c->v[S] & ~m) | (x << sh & m); \
                if (S == 0) sorg(c, p, W, og[d->rt].a.o, og[d->rt].a.neg ? 0 : og[d->rt].a.off); \
            } else if (!outside(S, a, W, 1, &x, pc, d->rs)) goto out
        case LB: { AT(1, 0); LOADED(1, K_BYTE) r[d->rt] = (s8)x; } break;
        case LBU: { AT(1, 0); LOADED(1, K_BYTE) r[d->rt] = (u8)x; } break;
        case LH: { AT(2, 0); LOADED(2, K_HALF) r[d->rt] = (s16)x; } break;
        case LHU: { AT(2, 0); LOADED(2, K_HALF) r[d->rt] = (u16)x; } break;
        case LW: { AT(4, 0); LOADED(4, K_WORD) r[d->rt] = SX(x); } break;
        case LWU: { AT(4, 0); LOADED(4, K_WORD) r[d->rt] = x; } break;
        case SB: { AT(1, 1); STORED(1, U(d->rt)); } break;
        case SH: { AT(2, 1); STORED(2, U(d->rt)); } break;
        case SW: { AT(4, 1); STORED(4, U(d->rt)); } break;
        case LWC1: {
            u32 a = U(d->rs) + d->imm, p = a & 0x1FFFFFFF, x;
            if (!(a & 3) && a >> 30 == 2 && p < RAM) {
                Cell *c = cell(p, K_FLOAT);
                x = c->v[S];
                if (S == 0) {
                    foa[d->rt] = isfixed(p) || c->org[0] == NOORG ? 0 : c->org[0] ? c->org[0] : p | 3u << 24;
                    if (depth == 0 && !c->org[0] && nin < 32 && !isfixed(p)) inlog[nin][0] = p, inlog[nin++][1] = x;
                }
            } else if (!outside(S, a, 4, 0, &x, pc, d->rs)) goto out;
            f[d->rt] = x;
        } break;
        case SWC1: {
            nstore++;
            u32 a = U(d->rs) + d->imm, p = a & 0x1FFFFFFF, x = f[d->rt];
            if (!(a & 3) && a >> 30 == 2 && p < RAM) {
                Cell *c;
                if (isfixed(p) || p - LINK < LINKSIZE + 0x80000) {
                    flt.kind = X_RO, flt.pc = pc, flt.addr = a, flt.o1 = og[d->rs].a.o, flt.o2 = og[d->rs].b.o;
                    goto out;
                }
                c = cell(p, K_FLOAT);
                c->v[S] = x;
                if (S == 0) sorg(c, 0, 4, foa[d->rt], 0);
            } else if (!outside(S, a, 4, 1, &x, pc, d->rs)) goto out;
        } break;
        case LDC1: case LD: {
            u32 a = U(d->rs) + d->imm, p = a & 0x1FFFFFFF;
            u64 x;
            if (a & 7 || a >> 30 != 2 || p >= RAM) { u32 z; if (!outside(S, a | (a & 7 ? 1 : 0), 4, 0, &z, pc, d->rs)) goto out; x = (u64)z << 32 | z; }
            else x = (u64)cell(p, d->op == LD ? K_WORD : K_FLOAT)->v[S] << 32 | cell(p + 4, K_WORD)->v[S];
            if (d->op == LD) { r[d->rt] = (s64)x; NOORGS(d->rt); }
            else { SETD(d->rt, x); if (S == 0) foa[d->rt] = p < RAM && !isfixed(p) && C[p >> 2].org[0] == 0 ? p | 3u << 24 : 0; }
        } break;
        case SDC1: case SD: {
            nstore++;
            u32 a = U(d->rs) + d->imm, p = a & 0x1FFFFFFF;
            u32 hi = d->op == SD ? (u32)((u64)r[d->rt] >> 32) : f[d->rt | 1], lo = d->op == SD ? U(d->rt) : f[d->rt & 30];
            if (a & 7 || a >> 30 != 2 || p >= RAM || isfixed(p) || p - LINK < LINKSIZE + 0x80000) {
                flt.kind = X_ADDR, flt.pc = pc, flt.addr = a, flt.o1 = og[d->rs].a.o, flt.o2 = og[d->rs].b.o;
                goto out;
            }
            { Cell *c = cell(p, K_WORD); c->v[S] = hi; if (S == 0) sorg(c, 0, 4, 0, 0); }
            { Cell *c = cell(p + 4, K_WORD); c->v[S] = lo; if (S == 0) sorg(c, 0, 4, 0, 0); }
        } break;
        case LWL: case LWR: {
            u32 a = U(d->rs) + d->imm, p = a & 0x1FFFFFFF, b = 8 * (a & 3), x;
            if (a >> 30 != 2 || p >= RAM) { if (!outside(S, a & ~3u, 4, 0, &x, pc, d->rs)) goto out; }
            else x = cell(p, K_WORD)->v[S];
            if (d->op == LWL) r[d->rt] = SX(b ? x << b | (U(d->rt) & ((1u << b) - 1)) : x);
            else r[d->rt] = SX(b == 24 ? x : x >> (24 - b) | (U(d->rt) & ~(~0u >> (24 - b))));
            NOORGS(d->rt);
        } break;
        case SWL: case SWR: {
            nstore++;
            u32 a = U(d->rs) + d->imm, p = a & 0x1FFFFFFF, b = 8 * (a & 3), m, x;
            if (a >> 30 != 2 || p >= RAM || isfixed(p) || p - LINK < LINKSIZE + 0x80000) {
                flt.kind = X_ADDR, flt.pc = pc, flt.addr = a, flt.o1 = og[d->rs].a.o, flt.o2 = og[d->rs].b.o;
                goto out;
            }
            if (d->op == SWL) m = ~0u >> b, x = U(d->rt) >> b;
            else m = ~0u << (24 - b), x = U(d->rt) << (24 - b);
            { Cell *c = cell(p, K_WORD); c->v[S] = (c->v[S] & ~m) | (x & m); if (S == 0) sorg(c, 0, 4, 0, 0); }
        } break;

        case MFC0: r[d->rt] = d->rd == 9 ? (s64)(nhw++ * 1000) : 0; NOORGS(d->rt); break;
        case MTC0: break;
        case MFC1: r[d->rt] = SX(f[d->rd]); if (S == 0) og[d->rt] = (Orgs){ { foa[d->rd], 0, 0, 0 }, { 0 } }; break;
        case MTC1: f[d->rd] = U(d->rt); if (S == 0) foa[d->rd] = og[d->rt].a.o; break;
        case CFC1: r[d->rt] = d->rd == 31 ? SX(q->fcr) : 0; NOORGS(d->rt); break;
        case CTC1: if (d->rd == 31) q->fcr = U(d->rt); break;
#define FS asf(f[d->rd])
#define FT asf(f[d->rt])
#define DS getd(f, d->rd)
#define DT getd(f, d->rt)
#define FORG if (S == 0) foa[d->imm] = foa[d->rd] ? foa[d->rd] : foa[d->rt]
#define FORG1 if (S == 0) foa[d->imm] = foa[d->rd]
#define ARITH(o) if (d->rs == 16) f[d->imm] = fbits(FS o FT); else SETD(d->imm, dbits(DS o DT)); FORG; break
        case FADD: ARITH(+);
        case FSUB: ARITH(-);
        case FMUL: ARITH(*);
        case FDIV: ARITH(/);
        case FSQRT: if (d->rs == 16) f[d->imm] = fbits(sqrtf(FS)); else SETD(d->imm, dbits(sqrt(DS))); FORG1; break;
        case FABS: if (d->rs == 16) f[d->imm] = fbits(fabsf(FS)); else SETD(d->imm, dbits(fabs(DS))); FORG1; break;
        case FNEG: if (d->rs == 16) f[d->imm] = fbits(-FS); else SETD(d->imm, dbits(-DS)); FORG1; break;
        case FMOV: if (d->rs == 16) f[d->imm] = f[d->rd]; else { u32 h = f[d->rd | 1], l = f[d->rd & 30]; f[d->imm | 1] = h, f[d->imm & 30] = l; } FORG1; break;
        case CVTS: f[d->imm] = d->rs == 17 ? fbits((float)DS) : d->rs == 20 ? asu((float)(s32)f[d->rd]) : f[d->rd]; FORG1; break;
        case CVTD: { double v = d->rs == 16 ? (double)FS : d->rs == 20 ? (double)(s32)f[d->rd] : DS; SETD(d->imm, dbits(v)); } FORG1; break;
        case CVTW: case ROUNDW: case TRUNCW: case CEILW: case FLOORW: {
            double v = d->rs == 16 ? (double)FS : DS;
            int m = d->op == CVTW ? q->fcr & 3 : d->op == ROUNDW ? 0 : d->op == TRUNCW ? 1 : d->op == CEILW ? 2 : 3;
            v = m == 0 ? rint(v) : m == 1 ? trunc(v) : m == 2 ? ceil(v) : floor(v);
            if (!(v >= -2147483648.0 && v <= 2147483647.0)) f[d->imm] = 0x7FFFFFFF, q->fcr |= 0x10040;
            else f[d->imm] = (u32)(s32)v, q->fcr &= ~0x3F000u;
            FORG1;
        } break;
        case CMP: {
            double x = d->rs == 16 ? (double)FS : DS, y = d->rs == 16 ? (double)FT : DT;
            int un = x != x || y != y, c = (d->imm & 1 && un) || (d->imm & 2 && x == y) || (d->imm & 4 && x < y);
            q->fcr = (q->fcr & ~(1u << 23)) | (u32)c << 23;
            if (S == 0) {
                forg = foa[d->rd], forg2 = foa[d->rt];
                fkk = d->rs == 16 ? (forg ? f[d->rt] : f[d->rd]) : asu((float)(forg ? y : x));
            }
        } break;
        case NOCODE: FAULT(X_JUMP, pc);
        default: FAULT(X_BAD, 0);
        }
        r[0] = 0;
        if (S == 0) og[0] = (Orgs){ 0 };
    }
out:
    steps[S] = n;
    Q.steps += n;
    if (S == 0 && flt.kind == X_BREAK) flt.o1 = divorg, flt.o2 = 0;
    return flt.kind;
}

static __attribute__((noinline)) int runA(void) { return run(0); }
static __attribute__((noinline)) int runB(void) { return run(1); }

/* ------------------------------------------------------------------ */
static void begin(State *s) {
    u32 k;
    cur = s;
    epoch++;
    nt = 0;
    junkread = 0;
    usedalias = 0;
    memset(&R0, 0, sizeof R0);
    memset(og, 0, sizeof og);
    memset(foa, 0, sizeof foa);
    forg = forg2 = fkk = 0, jumpon = (Org){ 0 };
    for (k = 0; k < s->np; k++) {
        Patch *q = &s->patch[k];
        Cell *c = cell(q->p, 0);
        c->init = c->v[0] = c->v[1] = (c->init & ~q->mask) | q->val;
    }
    for (k = 1; k < 32; k++) R0.r[k] = (s32)((u32)mix(s->seed * 31 + k) | 1);
    for (k = 4; k < 8; k++) {
        R0.r[k] = (s32)cell(ARG + k * 4, K_WORD)->init;
        og[k].a.o = (ARG + k * 4) | 3u << 24;
    }
    for (k = 0; k < 32; k++) R0.f[k] = asu((float)(s32)(mix(s->seed * 37 + k) & 0xffff));
    for (k = 12; k < 16; k++) {
        R0.f[k] = cell(FARG + k * 4, K_FLOAT)->init;
        foa[k] = (FARG + k * 4) | 3u << 24;
    }
    R0.r[28] = SX(0x80000000);
    R0.r[29] = SX(K0(SP0));
    R0.r[31] = SX(K0(MAGIC));
}

/* the original went through a bad value: put a good one where it came from */
static int mend(State *s, u32 org, int code, int brk) {
    u32 p = org & 0xFFFFFC, w = org >> 24 & 7, sh, m, v;
    Info *i = &I[p >> 2];
    if (!org || org == NOORG || (p >= STACK && p < SP0) || (p < RAM && isfixed(p)) || (p >= HWR && p < STAND)) return 0;
    if (i->tries > 12) return 0;
    i->tries++;
    if (!i->kind) i->kind = K_WORD, known[nknown++] = p >> 2;
    if (code) {
        i->kind = K_CODE;
        return setpatch(s, p, ~0u, K0(OPAQUE + (rnd() & 3) * 16));
    }
    if (w == 3 && !(org & SCALED) && !brk && i->kind == K_PTR && i->tries > 5) return 0;        /* a good pointer: something else is wrong */
    if (w == 3 && !(org & SCALED) && !brk && i->tries < 6) {
        v = C[p >> 2].stamp == epoch ? C[p >> 2].init : 0;
        if (v >> 29 == 4 && (v & 0x1FFFFFFF) < RAM && (v & 0x1FFFFFFF) >= TEXT && !(v & 3) && i->kind == K_PTR && i->tries < 3) return 0;
        i->kind = K_PTR;
        if (!i->base) i->base = newregion();
        return setpatch(s, p, ~0u, i->base);
    }
    if (!brk) i->kind = K_INDEX;
    v = brk ? (1 + rnd() % 9) << (rnd() & 1 ? rnd() % 8 : 0) : org & SCALED ? rnd() % 4 : (rnd() % 4) * 4;
    sh = w == 3 ? 0 : w == 2 ? 16 - 8 * (org & 2) : 24 - 8 * (org & 3);
    m = (w == 3 ? ~0u : (1u << 8 * w) - 1) << sh;
    return setpatch(s, p, m, v << sh);
}

/* where does it lie, and is it a whole word that can be a pointer? */
static int plainword(u32 o) { return o && o != NOORG && !(o & SCALED) && (o >> 24 & 7) == 3; }
static int goodpointer(u32 o) {
    const Cell *c = &C[(o & 0xFFFFFC) >> 2];
    return plainword(o) && c->stamp == epoch && ispointer(c->init) && (c->init & 0x1FFFFFFF) >= TEXT;
}
/* a pointer and a word read from a file, added up: the word is an offset */
static int offset(State *s, u32 good, u32 o) {
    u32 p = o & 0xFFFFFC;
    Info *i = &I[p >> 2];
    if (!goodpointer(good) || !plainword(o) || p == (good & 0xFFFFFC)) return 0;
    if ((p >= STACK && p < SP0) || (p < RAM && isfixed(p)) || i->tries > 5) return 0;
    i->tries++;
    if (!i->kind) known[nknown++] = p >> 2;
    i->kind = K_INDEX, i->base = 0;
    return setpatch(s, p, ~0u, (rnd() % 8) * 4);
}

/* A place in memory, but an odd one: a file's offset it was reckoned from is odd. */
static int align(State *s) {
    u32 k;
    for (k = 1; k <= 64 && k <= nrecent; k++) {
        u32 p = recent[(nrecent - k) & 63];
        const Cell *c = &C[p >> 2];
        Info *i = &I[p >> 2];
        if (p >= RAM || (p >= STACK && p < SP0) || isfixed(p) || c->v[0] != c->init || !(c->init & 3) || i->tries > 12) continue;
        i->tries++;
        return setpatch(s, p, ~0u, c->init & ~3u);
    }
    return 0;
}

static u32 pickvalue(const Branch *b, u32 t, u32 curv, u32 w, int probe);

/* It goes round for ever: change something one of its last branches read. */
static u32 unspin(State *s) {
    u32 k, a, org, p, w, sh, m, v;
    for (k = 0; k < 12 && nspin; k++) {
        const Branch *b = &spin[rnd() % (nspin < 64 ? nspin : 64)];
        a = rnd() & 3;
        org = b->o[a].o, p = org & 0xFFFFFC, w = org >> 24 & 7;
        if (!org || org == NOORG || (p >= STACK && p < SP0) || (p < RAM && isfixed(p)) || (p >= HWR && p < STAND) || C[p >> 2].stamp != epoch) continue;
        sh = w == 3 ? 0 : w == 2 ? 16 - 8 * (org & 2) : 24 - 8 * (org & 3);
        m = (w == 3 ? ~0u : (1u << 8 * w) - 1) << sh;
        v = C[p >> 2].init >> sh & (m >> sh);
        v = rnd() & 1 ? ~0u : pickvalue(b, a, w == 2 ? (u32)(s32)(s16)v : v, w, rnd() & 1);
        if (setpatch(s, p, m, v << sh)) return p;
    }
    return 0;
}

static u32 tried[512], ntried;

/* run the original, mending the state until it gets through */
static int runoriginal(State *s) {
    int k, x;
    u32 last = 0, turns = 0;
    ntried = 0;
    for (k = 0; k < 200; k++) {
        u32 kind, e;
        begin(s);
        x = runA();
        Q.runs++;
        if (x == X_OK) {        /* it wrote over its own frame: no state the game is ever in */
            for (x = 16; x < 31; x++) if ((x < 24 || x > 27) && R[0].r[x] != R0.r[x]) break;
            if (x < 31) { x = 0; Q.lastfault = 104; break; }
            x = X_OK;
        }
        if (x == X_OK && last)  /* what ended the loop is worth remembering */
            for (e = 0; e < s->np; e++)
                if (s->patch[e].p == last && last < RAM && I[last >> 2].kind) I[last >> 2].hint = s->patch[e].val, I[last >> 2].hintmask = s->patch[e].mask;
        if (x == X_OK || x == X_STOP || x == X_SPIN || (x == X_LIMIT && !depth && Q.never && lastcall < steps[0] / 4 && nstore == marked)) break;     /* the last: it spins */
        kind = x;
        Q.lastfault = x, Q.lastpc = flt.pc, Q.lastaddr = flt.addr;
        if (kind == X_ADDR || kind == X_RO || kind == X_JUMP || kind == X_BREAK) {
            u32 o1 = flt.o1, o2 = flt.o2;
            int c = kind == X_JUMP, b = kind == X_BREAK;
            if (ntried + 2 < 512) tried[ntried++] = o1, tried[ntried++] = o2;
            int pass, ok = 0;
            if (kind == X_ADDR && flt.addr & 3 && flt.addr >> 30 == 2 && (flt.addr & 0x1FFFFFFF) < RAM) ok = align(s);
            if (!ok && !c && !b) ok = offset(s, o1, o2) || offset(s, o2, o1);
            for (pass = 0; pass < 3 && !ok; pass++) ok = mend(s, o1, c, b) || mend(s, o2, c, b);
            if (ok) continue;
        }
        if (kind == X_LIMIT && !Q.never && turns < 4 && spun < 60) {
            turns++, spun++;
            if ((last = unspin(s))) continue;
        }
        if (depth && kind != X_EVENTS) {        /* stand in for the callee it happened in */
            u32 f = cs[0].fno;
            if (!has(s->real, s->nreal, f) && !has(s->stand, s->nstand, f) && s->nstand < 16) {
                s->stand[s->nstand++] = f;
                fnfail[f] += kind == X_LIMIT ? 10 : 1;
                if (fnfail[f] > (fnranreal[f] ? 400 : 40)) fnstand[f] = 1;
                continue;
            }
        }
        x = 0;
        break;
    }
    while (ntried) I[(tried[--ntried] & 0xFFFFFC) >> 2].tries = 0;
    return k == 200 ? 0 : x;
}

static int compare(int xa) {
    u32 k, best = ~0u;
    int xb;
    memset(&dif, 0, sizeof dif);
    xb = runB();
    dif.alias = usedalias;
    if (dif.kind) return 1;
    if (xb != xa) {
        dif.pc = flt.pc, dif.addr = flt.addr;
        dif.kind = xb == X_OK ? D_FEWER : xb == X_STOP ? D_EXTRA : xb == X_LIMIT ? D_LONG : D_FAULT;
        dif.where = xb;
        dif.index = evi;
        if (xb == X_OK && nev) dif.ea = ev[evi < nev ? evi : nev - 1];
        return 1;
    }
    if (evi != nev) {
        dif.kind = D_FEWER, dif.index = evi, dif.ea = ev[evi];
        return 1;
    }
    if (xa == X_OK) {
        for (k = 16; k < 31; k++) {
            if (k >= 24 && k < 28) continue;
            if (R[1].r[k] != R0.r[k]) { dif.kind = D_SAVED, dif.where = k, dif.a = (u32)R0.r[k], dif.b = (u32)R[1].r[k]; return 1; }
        }
        for (k = 20; k < 32; k++)
            if (R[1].f[k] != R0.f[k]) { dif.kind = D_FSAVED, dif.where = k, dif.a = R0.f[k], dif.b = R[1].f[k]; return 1; }
        for (k = 0; k < 2; k++)
            if (!same_m((u32)R[0].r[2 + k], (u32)R[1].r[2 + k], J.ret[k])) {
                dif.kind = D_V0 + k, dif.a = (u32)R[0].r[2 + k], dif.b = (u32)R[1].r[2 + k];
                return 1;
            }
        for (k = 0; k < 2; k++)
            if ((R[0].f[k] ^ R[1].f[k]) & J.ret[2 + k]) {
                dif.kind = D_F0 + k, dif.a = R[0].f[k], dif.b = R[1].f[k];
                return 1;
            }
    }
    for (k = 0; k < nt; k++) {
        u32 p = touched[k] << 2;
        Cell *c = &C[touched[k]];
        if (c->v[0] == c->v[1] || p >= RAM || p >= best) continue;
        if (p >= STACK && p < SP0 + 16 + 4 * J.nparams) continue;
        if (same(c->v[0], c->v[1], 0)) continue;
        best = p;
    }
    if (best != ~0u) {
        Cell *c = &C[best >> 2];
        dif.kind = D_MEM, dif.where = K0(best), dif.a = c->v[0], dif.b = c->v[1], dif.addr = c->init;
        return 1;
    }
    return 0;
}

/* ---- breeding: states that went furthest towards an edge not yet run ---- */
enum { ENOUGH = 40 };         /* runs each way that make a branch well tried */
static State goal[MAXINS][3], rare[MAXINS][2];
static u8 ngoal[MAXINS], turn[MAXINS];
static struct { State s; Branch b; } dgoal[64];           /* and branches inside the callees */
static u32 ndgoal;
static Branch gbr[MAXINS][3];
static u32 live[MAXINS], nlive, seen[MAXINS], nseen;

static void learn(const State *s, int whole) {
    u32 k;
    if (ndeep) {
        k = ndgoal < 64 ? ndgoal++ : rnd() % 64;
        dgoal[k].s = *s;
        dgoal[k].b = deep;
    }
    for (k = 0; k < J.an; k++) {
        Branch *b = &blog[k];
        u32 n;
        if (whole) way[k] |= covrun[k] >> 1;
        if (whole && covrun[k] && !cov[k]) cov[k] = 1, Q.covered++;
        if (b->run != runno) continue;
        if (whole && b->taken < 2 && edge[k][b->taken] < ENOUGH) {
            if (!edge[k][b->taken]++ || rnd() & 1) rare[k][b->taken] = *s;
        }
        if (!ngoal[k]) live[nlive++] = k, seen[nseen++] = k;
        if (ngoal[k] < 3) n = ngoal[k]++;
        else if ((rnd() & 7) == 0) n = turn[k]++ % 3;
        else continue;
        goal[k][n] = *s;
        gbr[k][n] = *b;
        if (b->taken == 2 && dtext[(J.a - K0(TEXT)) / 4 + k].op == JR) gbr[k][n].bound = jumpon.k, gbr[k][n].o[0].off = jumpon.off;
    }
}

/* a value for the place a branch's operand came from. probe: right at what it
 * is compared with, or next to it */
static u32 pickvalue(const Branch *b, u32 t, u32 curv, u32 w, int probe) {
    u32 org = b->o[t].o, k = b->o[t].k, v, r = rnd();
    if (!k || (r & 7) == 0) k = b->alt[t];
    if (b->taken == 2) return b->o[0].off + (b->bound && b->bound < 1000 ? rnd() % b->bound : rnd() % 16);
    v = k;
    if (b->bound == 1) {                        /* a float compare */
        float x = asf(k);
        static const float step[8] = { 0, 1, -1, 0.5f, -0.5f, 100, -100, 0.01f };
        x += step[r & 7];
        if (I[(org & 0xFFFFFC) >> 2].kind != K_FLOAT) return (u32)(s32)(x > 2e9f ? 2e9f : x < -2e9f ? -2e9f : x);
        return r & 256 ? asu(x) : asu(-x * 2);
    }
    if (probe) {
        v += rnd() % 3 - 1;
        v = b->o[t].neg ? b->o[t].off - v : v + b->o[t].off;
    } else switch (r >> 8 & 15) {
    case 0: case 1: v = k; break;
    case 2: v = k + 1; break;
    case 3: v = k - 1; break;
    case 4: v = curv ^ k; break;
    case 5: v = 0; break;
    case 6: v = 1; break;
    case 7: v = ~0u; break;
    case 8: v = J.nconst ? J.consts[rnd() % J.nconst] + (rnd() % 3) - 1 : rnd() % 8; break;
    case 9: v = rnd() % 8; break;
    case 10: v = rnd() & 0xffff; break;
    case 11: v = -(rnd() & 0xfff); break;
    case 12: v = curv + 1 + rnd() % 4; break;
    case 13: v = curv ^ (1u << (rnd() % (w == 3 ? 32 : 8 * w))); break;
    case 14: v = rnd() & 0xfff; break;
    default: v = rnd(); break;
    }
    if (r & 0x10000 && !probe) v = b->o[t].neg ? b->o[t].off - v : v + b->o[t].off;
    if (org & SCALED && (r >> 17 & 3) == 0) v = (s32)v >> (1 + (r >> 20 & 3));
    if (org & SCALED && (r >> 17 & 3) == 1) v <<= 1 + (r >> 20 & 7);
    return v;
}

static int breed(State *s) {
    u32 k = 0, n, t, org, w, p, sh, m, v;
    int probe = !nlive || rnd() & 1;
    Branch *b;
    while (nlive) {
        t = rnd() % nlive;
        k = live[t];
        if ((edge[k][0] >= ENOUGH && edge[k][1] >= ENOUGH) || ++aimed[k] > 300) {
            live[t] = live[--nlive];
            continue;
        }
        break;
    }
    if (!nseen) return 0;
    if (!nlive) probe = 1;
    if (probe) k = seen[rnd() % nseen];
    else {
        t = edge[k][1] < edge[k][0];
        if (gbr[k][0].taken < 2 && edge[k][t] && rnd() & 3) {    /* a way seldom taken: a state that did, with other data */
            *s = rare[k][t];
            s->alt[rnd() & 3] = mix(rnd());
            s->nreal = 0;
            return 1;
        }
    }
    n = rnd() % ngoal[k];
    *s = goal[k][n];
    b = &gbr[k][n];
    if (ndgoal && rnd() % 4 == 0) {
        for (t = 0; t < 8; t++) {
            u8 *q;
            n = rnd() % ndgoal;
            q = dseen[(dgoal[n].b.pc - K0(TEXT)) >> 2];
            if (q[!dgoal[n].b.taken] < DEEP) break;
        }
        *s = dgoal[n].s;
        b = &dgoal[n].b;
        probe = rnd() & 1;
    }
    for (n = 0; n < 6; n++) {
        t = rnd() & 3;
        org = b->o[t].o;
        p = org & 0xFFFFFC, w = org >> 24 & 7;
        if (org && org != NOORG && !(p >= STACK && p < SP0) && !(p < RAM && isfixed(p))) break;
        org = 0;
    }
    if (!org || (rnd() & 15) == 0) {            /* nothing to aim at: something else it read */
        s->alt[rnd() & 3] = mix(rnd());
        if (rnd() & 1) s->mode ^= M_STAND;
        if (s->np && rnd() & 1) s->patch[rnd() % s->np] = s->patch[s->np - 1], s->np--;
        s->nstand = s->nreal = 0;
        return 1;
    }
    begin(s);
    sh = w == 3 ? 0 : w == 2 ? 16 - 8 * (org & 2) : 24 - 8 * (org & 3);
    m = (w == 3 ? ~0u : (1u << 8 * w) - 1) << sh;
    v = cell(p, w == 3 ? K_WORD : w)->init >> sh & (m >> sh);
    v = pickvalue(b, t, w == 2 ? (u32)(s32)(s16)v : v, w, probe);
    if (I[p >> 2].kind == K_PTR && w == 3 && rnd() & 3) v = rnd() & 1 ? 0 : I[p >> 2].base;
    if (!setpatch(s, p, m, v << sh)) {
        s->patch[rnd() % s->np] = s->patch[s->np - 1], s->np--;
        setpatch(s, p, m, v << sh);
    }
    if ((rnd() & 7) == 0) s->mode ^= M_STAND;
    if (probe && rnd() & 1) s->alt[rnd() & 3] = mix(rnd());
    s->nreal = 0;
    return 1;
}

static void keepinputs(Diff *d) {
    u32 k;
    for (k = 0; k < 4; k++) d->arg[k] = (u32)R0.r[4 + k];
    d->farg[0] = R0.f[12], d->farg[1] = R0.f[14];
    d->nin = nin;
    memcpy(d->in, inlog, sizeof inlog);
}
static void keepdiff(void) { Q.diff = dif; keepinputs(&Q.diff); }

static void learnb(void) {
    u32 k;
    for (k = 0; k < J.bn && k < MAXINS; k++) Q.covb[k] |= covrunb[k] & 1, Q.wayb[k] |= covrunb[k] >> 1;
}

static State real[32];          /* states to run once more with nothing stood in for that need not be */
static u32 nreal;
static u32 realfn[32];
static u8 fntried[MAXFN];

static void wantreal(const State *s) {
    u32 e;
    for (e = 0; e < nev && nreal < 32; e++) {
        u32 p = (ev[e].target & 0x1FFFFFFF) - TEXT, f;
        if (ev[e].type != E_CALL || !ev[e].stood || p >= AREA) continue;
        f = fno[p >> 2];
        if (sig[f].flags & F_UNFIT || fnranreal[f] || fntried[f] >= 30) continue;
        fntried[f]++;
        real[nreal] = *s;
        real[nreal].mode &= ~(M_STAND | M_STOP), real[nreal].nstand = 0;
        realfn[nreal++] = f;
        return;
    }
}

static void trial(State *s) {
    static State t;
    static Diff first;
    int x, hard, likely = 1;
    u32 e;
    x = runoriginal(s);
    Q.trials++;
    if (!x) { learn(s, 0); return; }
    if (s->nlate) {             /* only what agrees tells something here: no real callee need ever do that */
        if (compare(x)) { Q.latediffer++; return; }
        learn(s, 1);
        learnb();
        Q.agreed++, Q.returned += x == X_OK;
        return;
    }
    if (x == X_SPIN) {          /* the original hangs: only that the copy does so too tells something */
        if (compare(x)) return;
        learn(s, 1);
        learnb();
        Q.agreed++;
        return;
    }
    learn(s, 1);
    wantreal(s);
    if (junkread) Q.junk++;
    if (x == X_STOP) Q.stopped++;
    if (!compare(x)) { learnb(); Q.agreed++, Q.returned += x == X_OK; return; }
    /* They differ. A made-up result may be one the real callee never gives,
     * so the callees run for real one by one, the last before the difference first. */
    hard = 1;
    t = *s;
    for (e = 0; e < nev && e <= evi; e++) {
        u32 p = (ev[e].target & 0x1FFFFFFF) - TEXT;
        if (ev[e].type == E_CALL && ev[e].stood && p < AREA && !(sig[fno[p >> 2]].flags & F_UNFIT) && !plausible(fno[p >> 2], ev[e].result)) likely = 0;
    }
    first = dif;
    if (likely && s->mode & M_STAND) keepinputs(&first);
    for (;;) {
        int k, f = -1;
        Diff keep = dif;
        for (k = (int)(dif.index ? dif.index : evi) - (dif.kind == D_EVENT); k >= 0; k--)
            if ((u32)k < nev && ev[k].type == E_CALL && ev[k].stood) {
                u32 p = (ev[k].target & 0x1FFFFFFF) - TEXT;
                if (p >= AREA) continue;
                f = fno[p >> 2];
                if (f < 0 || sig[f].flags & F_UNFIT || fnstand[f] || has(t.stand, t.nstand, f) || has(t.real, t.nreal, f)) { f = -1; continue; }
                break;
            }
        if (f < 0 || t.nreal == 16) { dif = keep; break; }
        t.real[t.nreal++] = f;
        x = runoriginal(&t);
        if (!x) { hard = 0; dif = keep; dif.stood = 1; break; }
        if (!compare(x)) {
            /* They agree once it is real. That excuses the difference only when
             * the made-up result was of a kind the callee is not seen to give. */
            if (!likely) { Q.agreed++, Q.softened++; return; }
            if (!Q.differ && !Q.diff.kind) Q.diff = first, Q.diff.stood = 2;
            Q.differ++;
            return;
        }
    }
    if (hard) for (x = 0; x < (int)nev; x++) if (ev[x].type == E_CALL && ev[x].stood && ev[x].target - K0(OPAQUE) >= 0x1000) dif.stood = 1;
    if (dif.alias) {
        Q.aliasonly++;
        if (!Q.differ && !Q.diff.kind) keepdiff();
        return;
    }
    if (!Q.differ || (Q.diff.stood && !dif.stood)) keepdiff();
    Q.differ++;
}

/* ------------------------------------------------------------------ */
void eq_init(u32 next, u32 end) {
    C = calloc(0x1000000 / 4, sizeof *C);
    I = calloc(0x1000000 / 4, sizeof *I);
    touched = malloc(0x400000 * 4);
    known = malloc(0x800000 * 4);
    sig = calloc(MAXFN, sizeof *sig);
    arenanext = next & 0x1FFFFFFF, arenaend = end & 0x1FFFFFFF;     /* the frame's memory: what is free of it */
}

/* segment n as it lies in the ROM; constant: the first address nothing writes to */
void eq_segment(u32 n, const u8 *data, u32 bytes, u32 va, u32 text, u32 constant) {
    u32 k;
    seg[n].w = malloc(bytes + 4);
    seg[n].p = va & 0x1FFFFFFF, seg[n].n = bytes / 4, seg[n].text = text / 4, seg[n].constant = (constant - va) / 4;
    for (k = 0; k < bytes / 4; k++) seg[n].w[k] = (u32)data[4 * k] << 24 | data[4 * k + 1] << 16 | data[4 * k + 2] << 8 | data[4 * k + 3];
}
void eq_func(u32 n, u32 va, const Sig *s) { sig[n] = *s, fnva[n] = va; if (n >= nfn) nfn = n + 1; }
void eq_jalr(u32 va, u32 mask) { jcalls[njcalls][0] = va, jcalls[njcalls++][1] = mask; }

/* put these segments in memory and nothing else */
void eq_load(const u32 *l, u32 n) {
    u32 k, j;
    memset(what, W_NONE, sizeof what), memset(loaded, 0, sizeof loaded), memset(jmask, 0, sizeof jmask);
    for (k = 0; k < AREA / 4; k++) dtext[k] = (Dec){ NOCODE }, fno[k] = -1;
    for (j = 0; j < n; j++) {
        u32 at = (seg[l[j]].p - TEXT) / 4;
        loaded[l[j]] = 1;
        for (k = 0; k < seg[l[j]].n; k++, at++) {
            img[at] = seg[l[j]].w[k];
            segof[at] = l[j];
            what[at] = k < seg[l[j]].text ? W_TEXT : k >= seg[l[j]].constant ? W_CONST : W_DATA;
            if (what[at] == W_TEXT) dtext[at] = decode(img[at]);
        }
    }
#define HERE(a) ((a) >> 24 >= 0x80 && (a) >> 24 < 0x80 + SEGS && loaded[((a) >> 24) - 0x80])
#define AT4(a) (((a) & 0xffffff) - TEXT) / 4
    for (k = 0; k < nfn; k++) if (HERE(fnva[k])) fno[AT4(fnva[k])] = k;
    for (k = 0; k < njcalls; k++) if (HERE(jcalls[k][0])) jmask[AT4(jcalls[k][0])] = jcalls[k][1];
}
/* the address with the number of the segment that is there */
static u32 numbered(u32 a) {
    u32 p = a - K0(TEXT);
    return p < AREA && what[p >> 2] ? a + (segof[p >> 2] << 24) : a;
}

void eq_link(const u32 *w, u32 n) {
    u32 k;
    memset(linkwords, 0, sizeof linkwords);
    memcpy(linkwords, w, n * 4);
    memset(dlink, 0, sizeof dlink);
    for (k = 0; k < n && k < 0x10000; k++) dlink[k] = decode(w[k]);
}

static void finish(Result *res) {
    u32 k;
    Q.nstood = Q.nran = 0;
    memcpy(Q.cov, cov, sizeof cov);
    memcpy(Q.way, way, sizeof way);
    for (k = 0; k < MAXFN; k++)
        if (fnstood[k] && !fnranreal[k] && Q.nstood < 64) Q.stood[Q.nstood++] = fnva[k];
    for (k = 0; k < MAXFN; k++)
        if (fnranreal[k] && Q.nran < 256) Q.ran[Q.nran++] = fnva[k];
    Q.lastpc = numbered(Q.lastpc);
    *res = Q;
}

void eq_run(const Job *job, Result *res) {
    u32 k, e, heap, since = 0, last = 0;
    static State s;
    J = *job;
    J.a = REAL(J.a);
    for (k = 0; k < 4; k++) J.argbase[k] = REAL(J.argbase[k]);
    memset(&Q, 0, sizeof Q);
    while (nknown) memset(&I[known[--nknown]], 0, sizeof *I);
    memset(edge, 0, sizeof edge), memset(aimed, 0, sizeof aimed), memset(cov, 0, sizeof cov), memset(way, 0, sizeof way);
    memset(ngoal, 0, sizeof ngoal), memset(turn, 0, sizeof turn), memset(blog, 0, sizeof blog);
    memset(fnstand, 0, sizeof fnstand), memset(fnfail, 0, sizeof fnfail);
    memset(obs, 0, sizeof obs), memset(fnranreal, 0, sizeof fnranreal), memset(fnstood, 0, sizeof fnstood);
    memset(dseen, 0, sizeof dseen);
    Q.never = J.never;
    nlive = 0, nseen = 0, ndgoal = 0, nreal = 0, spun = 0, memset(fntried, 0, sizeof fntried);
    regions = 0, runno = 0;
    rng = mix(J.seed);
    heap = newregion();
    for (k = 0; k < 4; k++) {
        Info *i = &I[(ARG + (4 + k) * 4) >> 2];
        i->kind = J.argkind[k] ? J.argkind[k] : K_WORD;
        i->base = J.argbase[k];
        if (i->kind == K_PTR && !i->base) i->base = newregion();
        known[nknown++] = (ARG + (4 + k) * 4) >> 2;
    }
    for (k = 0; k < J.maxtrials && Q.steps < J.maxsteps; k++) {
        int again = nreal != 0;
        if (again) s = real[--nreal], fnstand[realfn[nreal]] = 0;
        else if (k < 24 || rnd() % 3 == 0 || !breed(&s)) {
            memset(&s, 0, sizeof s);
            s.seed = mix(J.seed + k * 0x1234567ull);
            s.mode = ((k & 3) == 3 ? M_STAND : 0) | (k % 11 == 10 ? M_ALIAS : 0);
            if (rnd() & 1) {    /* room in the frame's memory: two random words hardly ever say so */
                setpatch(&s, arenanext, ~0u, heap + (rnd() & 0xFF0));
                setpatch(&s, arenaend, ~0u, heap + 0x1000 + (rnd() & 0x1FF0));
            }
        }
        if (again) ;
        else if (Q.never) {
            s.mode = k % 16 ? s.mode | M_STOP : s.mode & ~M_STOP;       /* now and then until it spins */
            stopat = rnd() % (rnd() & 1 ? 4 : 40);
        } else if (k > 60 && k % 5 == 0) s.mode |= M_STOP, stopat = rnd() % (rnd() & 1 ? 2 : 12);
        else s.mode &= ~M_STOP;
        if (k % 32 == 31)       /* another chance for the callees given up on */
            for (e = 0; e < MAXFN; e++) if (fnstand[e] && !fnranreal[e]) fnstand[e] = 0, fnfail[e] = 20;
        trial(&s);
        if (k == 150 && Q.returned + Q.differ + Q.aliasonly == 0) Q.never = 1;
        if (Q.covered != last) last = Q.covered, since = 0; else since++;
        if (Q.differ && Q.trials >= 200) break;
        if ((Q.never ? Q.agreed : Q.returned) >= J.minuse && ((Q.covered >= J.want && !nlive) || since > 1500)) break;
        if (!Q.agreed && !Q.differ && k > 1500) break;
    }
    finish(res);
}
u32 eq_sizes(int k) { return k == 0 ? sizeof(Job) : k == 1 ? sizeof(Result) : sizeof(Sig); }

static u8 can[MAXINS + 2];     /* from where branch k can still be reached */
static void reaching(u32 k) {
    const Dec *d = &dtext[(J.a - K0(TEXT)) >> 2];
    int more = 1;
    memset(can, 0, sizeof can);
    can[k] = 1;
    while (more) {
        u32 i = J.an;
        more = 0;
        while (i--) {
            u32 t = i + 1 + d[i].imm, on = i + 2;
            int c = can[i];
            switch (d[i].op) {
            case BEQ: case BNE: case BLEZ: case BGTZ: case BLTZ: case BGEZ: case BEQL: case BNEL: case BLEZL: case BGTZL:
            case BLTZL: case BGEZL: case BC1F: case BC1T: case BC1FL: case BC1TL:
                c |= (t < J.an && can[t]) || (!(d[i].op == BEQ && !d[i].rs && !d[i].rt) && can[on]);
                break;
            case JJ: t = ((u32)d[i].imm - (J.a & 0xFFFFFFF)) >> 2; c |= t < J.an && can[t]; break;
            case JR: c |= d[i].rs != 31; break;
            default: c |= can[i + 1];
            }
            if (c && !can[i]) can[i] = 1, more = 1;
        }
    }
}

/* Look for states in which branch k goes way t, by small steps from states
 * that came to it: change what decides it, then what decides a branch on the
 * way there, and so on. Where a value was read again after a call, the call
 * can be made to have changed it. */
static int hunt(u32 k, u32 t, u64 budget) {
    static State s;
    u64 end = Q.steps + budget;
    int found = 0, x = 0, step = 99;
    reaching(k);
    while (Q.steps < end && found < 12 && Q.differ == 0) {
        const Branch *b;
        u32 e, n, a, p, w, sh, m, org = 0, v;
        if (step > 20 || rnd() % 12 == 0) {
            if (!ngoal[k]) return found;
            s = rnd() & 1 && edge[k][!t] ? rare[k][!t] : goal[k][rnd() % ngoal[k]];
            s.nlate = 0, s.nreal = 0, s.mode &= ~M_STOP;
            step = 0;
            x = runoriginal(&s);
        }
        step++;
        if (!ntrace) { step = 99; Q.steps += 100; continue; }
        for (e = ntrace - 1; e && !can[(trace[e].pc - J.a) >> 2]; e--) ;        /* where it last could have come there */
        if ((n = rnd() & 3) > 1) {
            n = n == 2 ? 8 : 40;
            e -= rnd() % (e + 1 < n ? e + 1 : n);
        }
        b = &trace[e];
        for (n = 0; n < 6; n++) {
            a = rnd() & 3;
            org = b->o[a].o, p = org & 0xFFFFFC;
            if (org && org != NOORG && !(p >= STACK && p < SP0) && !(p < RAM && isfixed(p))) break;
            org = 0;
        }
        if (b->nload && (!org || rnd() % 4 == 0)) {     /* something read since a call */
            u32 back = b->nload < 12 ? b->nload : 12, l = (b->nload - 1 - rnd() % back) & 63;
            p = loads[l].p, w = loads[l].w;
            if (nload - b->nload < 40 && loads[l].call && p < RAM && !(p >= STACK && p < SP0) && !isfixed(p)) {
                u32 i = s.nlate < 4 ? s.nlate++ : rnd() & 3;
                sh = w == 4 ? 0 : w == 2 ? 16 - 8 * (p & 2) : 24 - 8 * (p & 3);
                m = (w == 4 ? ~0u : (1u << 8 * w) - 1) << sh;
                a = rnd() & 3;
                v = rnd() & 1 ? b->alt[a] : pickvalue(b, a, 0, w == 4 ? 3 : w, 1);
                s.call[i] = loads[l].call;
                s.late[i] = (Patch){ p & ~3u, m, v << sh & m };
                goto go;
            }
        }
        if (!org) continue;
        w = org >> 24 & 7;
        sh = w == 3 ? 0 : w == 2 ? 16 - 8 * (org & 2) : 24 - 8 * (org & 3);
        m = (w == 3 ? ~0u : (1u << 8 * w) - 1) << sh;
        v = cell(p, w == 3 ? K_WORD : w)->init >> sh & (m >> sh);
        v = pickvalue(b, a, w == 2 ? (u32)(s32)(s16)v : v, w, rnd() & 3);
        if (I[p >> 2].kind == K_PTR && w == 3 && rnd() & 1) v = rnd() & 1 ? 0 : I[p >> 2].base;
        if (!setpatch(&s, p, m, v << sh & m)) s.patch[rnd() % s.np] = s.patch[s.np - 1], s.np--;
go:
        x = runoriginal(&s);
        if (x && !s.nlate && covrun[k] & 1 && (rnd() & 3) == 0) goal[k][rnd() % 3] = s, ngoal[k] = 3;       /* it may drift */
        if (x && covrun[k] & 2 << t) {
            u32 was = Q.agreed;
            trial(&s);
            found += Q.agreed > was;
            step = 99;
        }
    }
    return found;
}

/* what: pairs (branch, way) nothing has done yet, 1 on or 2 taken; after an eq_run */
void eq_hunt(const u32 *what, u32 n, u64 budget, Result *res) {
    u32 k;
    tracing = 1;
    for (k = 0; k < n; k++)
        if (!(way[what[2 * k]] & what[2 * k + 1])) hunt(what[2 * k], what[2 * k + 1] >> 1, budget);
    tracing = 0;
    finish(res);
}
