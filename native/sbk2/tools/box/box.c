/* box.c: the original ROM's program, run without a console: the reference the port is
 * compared with (lockstep.py, through sbk2box.py). A tool; no part of the game.
 *
 * The game's own code and the library's plain arithmetic run for real, an instruction at
 * a time, as the console's processor does them. Only its operating system and the
 * hardware behind it are modelled, at the library's entry points: threads, messages and
 * events; the retrace; the cartridge's transfers and its memory for saved games; four
 * controllers, from a script; a Rumble Pak and an empty Controller Pak in each (what the
 * port gives every player); the signal processor's tasks, done the moment they start; the
 * sound's output, which plays at its rate. Anything else that touches the hardware stops the run and names the
 * place: nothing is guessed.
 *
 * There is one clock, the retrace, and it moves on only when every thread waits: the
 * game has all the time it needs, as in the port. The same script gives the same run.
 *
 * The overlays share addresses. An instruction in one is named by its tool address, which
 * has the overlay's number in the second byte (tools/sbk2/rom.py).
 *
 * The original reads the controllers at the end of one step for the next; the port reads
 * them when it needs them. So a reading here is of the time it will be used at, READ_AHEAD
 * retraces later, and both see a script's line in the same step.
 *
 * Beside the memory lies, for each of its words, the address of the instruction that
 * last wrote there, and when, so that a difference can be laid at a routine's door. */
#include <math.h>
#include <stdarg.h>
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

#define RDRAM 0x400000u
#define KSEG 0x80000000u
#define BASE 0x80000400u
#define OVERLAYS 0x800AFF30u            /* from here on the overlays are copied in */
#define TEXT_END 0x800BCC80u            /* the last one's end */
#define SEGMENTS 22
#define RETURN 0x80000180u              /* where a thread that ends returns to: no code is there, so the run stops */
#define WORDS ((TEXT_END - BASE) / 4)
#define PADS 4
#define THREADS 12
#define READ_AHEAD 2
#define EEPROM 0x200

/* ---- the instructions, taken apart once ------------------------------------------- */
typedef struct Ins {
    u16 op;
    u8 a, b, c, d;                      /* rs, rt, rd, sa; or for the coprocessor fmt, ft, fs, fd */
    s32 imm;
} Ins;

#define OPS(X) \
    X(BAD) X(MODEL) X(FRAME_END) X(NOP) \
    X(SLL) X(SRL) X(SRA) X(SLLV) X(SRLV) X(SRAV) X(JR) X(JALR) X(BREAK) X(SYNC) X(MFHI) X(MTHI) X(MFLO) X(MTLO) \
    X(DSLLV) X(DSRLV) X(DSRAV) X(MULT) X(MULTU) X(DIV) X(DIVU) X(DMULT) X(DMULTU) X(DDIV) X(DDIVU) \
    X(ADDU) X(SUBU) X(AND) X(OR) X(XOR) X(NOR) X(SLT) X(SLTU) X(DADDU) X(DSUBU) \
    X(DSLL) X(DSRL) X(DSRA) X(DSLL32) X(DSRL32) X(DSRA32) \
    X(BLTZ) X(BGEZ) X(BLTZL) X(BGEZL) X(BLTZAL) X(BGEZAL) X(J) X(JAL) X(BEQ) X(BNE) X(BLEZ) X(BGTZ) \
    X(BEQL) X(BNEL) X(BLEZL) X(BGTZL) X(ADDIU) X(SLTI) X(SLTIU) X(ANDI) X(ORI) X(XORI) X(LUI) X(DADDIU) \
    X(LDL) X(LDR) X(LB) X(LH) X(LWL) X(LW) X(LBU) X(LHU) X(LWR) X(LWU) X(SB) X(SH) X(SWL) X(SW) X(SDL) X(SDR) X(SWR) \
    X(LWC1) X(LDC1) X(LD) X(SWC1) X(SDC1) X(SD) \
    X(MFC1) X(DMFC1) X(CFC1) X(MTC1) X(DMTC1) X(CTC1) X(BC1F) X(BC1T) X(BC1FL) X(BC1TL) \
    X(ADD_S) X(SUB_S) X(MUL_S) X(DIV_S) X(SQRT_S) X(ABS_S) X(MOV_S) X(NEG_S) X(CVT_D_S) X(TO_W_S) X(TO_L_S) X(C_S) \
    X(ADD_D) X(SUB_D) X(MUL_D) X(DIV_D) X(SQRT_D) X(ABS_D) X(MOV_D) X(NEG_D) X(CVT_S_D) X(TO_W_D) X(TO_L_D) X(C_D) \
    X(CVT_S_W) X(CVT_D_W) X(CVT_S_L) X(CVT_D_L)
enum {
#define X(n) OP_##n,
    OPS(X)
#undef X
    OP_COUNT
};

static Ins code[WORDS + 1];
u8 box_entered[SEGMENTS][WORDS + 1];     /* the routines that were called, by their segment and first word */
static u8 owner[WORDS + 1];             /* the segment whose code or data lies there */
static Ins kept;                        /* the instruction the frame's end stands on */

/* ---- the machine ------------------------------------------------------------------- */
u8 box_ram[RDRAM] __attribute__((aligned(4096)));
u32 box_writer[RDRAM / 4];              /* by whom each word was last written; 0: a transfer or the start */
u32 box_when[RDRAM];                    /* and when, for each byte: the writes of the run are counted */
static u32 writes;
static const u8 *rom;
static u32 rom_size;
static u64 r[32], hi, lo;
static u32 f[32], fcsr;
static u32 pc, npc;                     /* the next instruction and the one after it */
static u64 instructions;
static char stopped[256];
u32 box_retrace;
static u32 wanted;
static u32 frame_end_at;
static int at_frame_end;
u32 box_picture, box_picture_size, box_pictures;    /* the last display list handed over; how many so far */
void (*box_drawer)(const u8 *memory, u32 list);      /* what draws the lists, when pictures are wanted */

static void stop(const char *fmt, ...)
{
    va_list ap;
    if (stopped[0])
        return;
    va_start(ap, fmt);
    vsnprintf(stopped, sizeof stopped, fmt, ap);
    va_end(ap);
}

/* an address of the program as the tools name it */
static inline u32 tool(u32 a)
{
    return __builtin_expect(a < OVERLAYS, 1) ? a : a < TEXT_END ? a | (u32)owner[(a - BASE) >> 2] << 24 : a;
}

static u32 scratch[2];
static u8 *astray(u32 a, u32 mask)
{
    u32 p = a & 0x1FFFFFFF;
    if ((a >> 29) == 5 && !(p & ~(RDRAM - 1) & mask))      /* the same memory past the cache */
        return box_ram + p;
    stop("access to %08X at %08X, from %08X", a, tool(pc - 4), tool((u32)r[31]));
    return (u8 *)scratch;
}
static inline u8 *at(u32 a, u32 align)
{
    u32 p = a - KSEG;
    return __builtin_expect(p & ~(RDRAM - 1) || p & (align - 1), 0) ? astray(a, ~0u) : box_ram + p;
}
static inline u32 be32(const u8 *p) { u32 v; memcpy(&v, p, 4); return __builtin_bswap32(v); }
static inline void put32(u8 *p, u32 v) { v = __builtin_bswap32(v); memcpy(p, &v, 4); }
static inline u64 be64(const u8 *p) { u64 v; memcpy(&v, p, 8); return __builtin_bswap64(v); }
static inline void put64(u8 *p, u64 v) { v = __builtin_bswap64(v); memcpy(p, &v, 8); }
static inline u16 be16(const u8 *p) { u16 v; memcpy(&v, p, 2); return __builtin_bswap16(v); }
static inline void put16(u8 *p, u16 v) { v = __builtin_bswap16(v); memcpy(p, &v, 2); }
static u32 r32(u32 a) { return be32(at(a, 4)); }
static void w32(u32 a, u32 v);
typedef u32 Stamp __attribute__((vector_size(16), aligned(4)));
static inline void stamp(u64 k, u32 n, u32 when)        /* n bytes at k: 1, 2, 4 or 8 */
{
    Stamp four = { when, when, when, when };
    if (n >= 4) {
        memcpy(&box_when[k], &four, 16);
        if (n == 8)
            memcpy(&box_when[k + 4], &four, 16);
    } else {
        box_when[k] = when;
        if (n == 2)
            box_when[k + 1] = when;
    }
}
static u8 *stretch(u32 a, u32 n)        /* n bytes at a */
{
    u32 p = a & 0x1FFFFFFF;
    if (p >= RDRAM || n > RDRAM - p) {
        stop("%u bytes at %08X, from %08X", n, a, (u32)r[31]);
        return NULL;
    }
    return box_ram + p;
}
static inline void wrote(const u8 *p)
{
    if ((u64)(p - box_ram) < RDRAM)
        box_writer[(p - box_ram) >> 2] = tool(pc - 4), stamp((u64)(p - box_ram), 4, ++writes);
}

static void w32(u32 a, u32 v) { u8 *p = at(a, 4); put32(p, v); wrote(p); }

/* ---- taking apart -------------------------------------------------------------------- */
static Ins decode(u32 w)
{
    static const u8 special[64] = {
        [0] = OP_SLL, [2] = OP_SRL, [3] = OP_SRA, [4] = OP_SLLV, [6] = OP_SRLV, [7] = OP_SRAV, [8] = OP_JR, [9] = OP_JALR,
        [13] = OP_BREAK, [15] = OP_SYNC, [16] = OP_MFHI, [17] = OP_MTHI, [18] = OP_MFLO, [19] = OP_MTLO, [20] = OP_DSLLV,
        [22] = OP_DSRLV, [23] = OP_DSRAV, [24] = OP_MULT, [25] = OP_MULTU, [26] = OP_DIV, [27] = OP_DIVU, [28] = OP_DMULT,
        [29] = OP_DMULTU, [30] = OP_DDIV, [31] = OP_DDIVU, [32] = OP_ADDU, [33] = OP_ADDU, [34] = OP_SUBU, [35] = OP_SUBU,
        [36] = OP_AND, [37] = OP_OR, [38] = OP_XOR, [39] = OP_NOR, [42] = OP_SLT, [43] = OP_SLTU, [44] = OP_DADDU,
        [45] = OP_DADDU, [46] = OP_DSUBU, [47] = OP_DSUBU, [56] = OP_DSLL, [58] = OP_DSRL, [59] = OP_DSRA, [60] = OP_DSLL32,
        [62] = OP_DSRL32, [63] = OP_DSRA32 };
    static const u8 plain[64] = {
        [2] = OP_J, [3] = OP_JAL, [4] = OP_BEQ, [5] = OP_BNE, [6] = OP_BLEZ, [7] = OP_BGTZ, [8] = OP_ADDIU, [9] = OP_ADDIU,
        [10] = OP_SLTI, [11] = OP_SLTIU, [12] = OP_ANDI, [13] = OP_ORI, [14] = OP_XORI, [15] = OP_LUI, [20] = OP_BEQL,
        [21] = OP_BNEL, [22] = OP_BLEZL, [23] = OP_BGTZL, [24] = OP_DADDIU, [25] = OP_DADDIU, [26] = OP_LDL, [27] = OP_LDR,
        [32] = OP_LB, [33] = OP_LH, [34] = OP_LWL, [35] = OP_LW, [36] = OP_LBU, [37] = OP_LHU, [38] = OP_LWR, [39] = OP_LWU,
        [40] = OP_SB, [41] = OP_SH, [42] = OP_SWL, [43] = OP_SW, [44] = OP_SDL, [45] = OP_SDR, [46] = OP_SWR, [47] = OP_NOP,
        [49] = OP_LWC1, [53] = OP_LDC1, [55] = OP_LD, [57] = OP_SWC1, [61] = OP_SDC1, [63] = OP_SD };
    Ins i = { OP_BAD, w >> 21 & 31, w >> 16 & 31, w >> 11 & 31, w >> 6 & 31, (s16)w };
    u32 op = w >> 26, fn = w & 63;
    if (w == 0) {
        i.op = OP_NOP;
    } else if (op == 0) {
        i.op = special[fn];
        if (i.op == OP_BREAK)
            i.imm = (s32)(w >> 6 & 0xFFFFF);
    } else if (op == 1) {
        static const u8 k[32] = { OP_BLTZ, OP_BGEZ, OP_BLTZL, OP_BGEZL, [16] = OP_BLTZAL, OP_BGEZAL };
        i.op = k[i.b];
        i.imm = (s32)(s16)w * 4;
    } else if (op == 17) {
        if (i.a == 0) i.op = OP_MFC1;
        else if (i.a == 1) i.op = OP_DMFC1;
        else if (i.a == 2) i.op = OP_CFC1;
        else if (i.a == 4) i.op = OP_MTC1;
        else if (i.a == 5) i.op = OP_DMTC1;
        else if (i.a == 6) i.op = OP_CTC1;
        else if (i.a == 8) {
            i.op = (u16)(OP_BC1F + (i.b & 3));
            i.imm = (s32)(s16)w * 4;
        } else if (i.a == 16 || i.a == 17) {
            u32 D = i.a == 17 ? OP_ADD_D - OP_ADD_S : 0;
            i.imm = (s32)(fn & 15);
            if (fn < 8) i.op = (u16)(OP_ADD_S + fn + D);
            else if (fn < 12) i.op = (u16)(OP_TO_L_S + D);          /* round, trunc, ceil, floor: imm 8 to 11 */
            else if (fn < 16) i.op = (u16)(OP_TO_W_S + D);
            else if (fn == 32 + (i.a == 16)) i.op = i.a == 16 ? OP_CVT_D_S : OP_CVT_S_D;
            else if (fn == 36) { i.op = (u16)(OP_TO_W_S + D); i.imm = 16; }     /* cvt: as the control register says */
            else if (fn == 37) { i.op = (u16)(OP_TO_L_S + D); i.imm = 16; }
            else if (fn >= 48) i.op = (u16)(OP_C_S + D);
        } else if (i.a == 20 || i.a == 21) {
            if (fn == 32) i.op = i.a == 20 ? OP_CVT_S_W : OP_CVT_S_L;
            else if (fn == 33) i.op = i.a == 20 ? OP_CVT_D_W : OP_CVT_D_L;
        }
    } else {
        i.op = plain[op];
        if (op == 2 || op == 3)
            i.imm = (s32)((w & 0x3FFFFFF) << 2 | KSEG);
        else if ((op >= 4 && op < 8) || (op >= 20 && op < 24))
            i.imm = (s32)(s16)w * 4;
        else if (op >= 12 && op < 15)
            i.imm = (s32)(w & 0xFFFF);
        else if (op == 15)
            i.imm = (s32)(w << 16);
    }
    return i;
}

/* ---- threads --------------------------------------------------------------------------- */
enum { STOPPED, RUNS, WAITS };
typedef struct Thread {
    u32 record, priority, state, waits, room;   /* the queue it waits for; room 1: for room in it */
    u64 r[32], hi, lo;
    u32 f[32], fcsr, pc;
} Thread;
static Thread threads[THREADS];
static int nthreads, cur = -1;

enum { VALID = 8, FIRST = 12, COUNT = 16, MSG = 20 };       /* OSMesgQueue */

static Thread *thread_of(u32 record)
{
    int i;
    for (i = 0; i < nthreads; i++)
        if (threads[i].record == record)
            return &threads[i];
    stop("no thread at %08X", record);
    return &threads[0];
}

static int best(void)
{
    int i, b = -1;
    for (i = 0; i < nthreads; i++)
        if (threads[i].state == RUNS && (b < 0 || threads[i].priority > threads[b].priority))
            b = i;
    return b;
}

static void wake(u32 q, u32 room)
{
    int i;
    for (i = 0; i < nthreads; i++)
        if (threads[i].state == WAITS && threads[i].waits == q && threads[i].room == room)
            threads[i].state = RUNS;
}

static int send(u32 q, u32 msg)
{
    u32 valid = r32(q + VALID), count = r32(q + COUNT);
    if (valid >= count)
        return 0;
    w32(r32(q + MSG) + 4 * ((r32(q + FIRST) + valid) % count), msg);
    w32(q + VALID, valid + 1);
    wake(q, 0);
    return 1;
}

static struct { u32 queue, msg; } events[16], retraces;

static void event(int n)
{
    if (events[n].queue)
        send(events[n].queue, events[n].msg);
}

static int retrace(void)
{
    box_retrace++;
    if (wanted && box_retrace >= wanted) {
        stop("frames");
        return 0;
    }
    if (retraces.queue)
        send(retraces.queue, retraces.msg);
    return 1;
}

/* on to the best thread that can run; the one that runs goes on at from later */
static void change(u32 from)
{
    Thread *t;
    int b;
    if (cur >= 0) {
        t = &threads[cur];
        memcpy(t->r, r, sizeof r);
        memcpy(t->f, f, sizeof f);
        t->hi = hi, t->lo = lo, t->fcsr = fcsr, t->pc = from;
    }
    while ((b = best()) < 0 || threads[b].priority == 0)
        if (!retrace())
            return;
    cur = b;
    t = &threads[b];
    memcpy(r, t->r, sizeof r);
    memcpy(f, t->f, sizeof f);
    hi = t->hi, lo = t->lo, fcsr = t->fcsr;
    pc = t->pc;
    npc = pc + 4;
}

#define SX(v) ((u64)(s64)(s32)(v))
static void ret(void) { pc = (u32)r[31]; npc = pc + 4; }
static void ret_v(u32 v) { r[2] = SX(v); ret(); }
static u32 arg(int i) { return i < 4 ? (u32)r[4 + i] : r32((u32)r[29] + 4 * i); }

/* after something may have woken a thread */
static void give_way(void)
{
    int b = best();
    if (b >= 0 && threads[b].priority > threads[cur].priority)
        change((u32)r[31]);
    else
        ret();
}

/* ---- the library's models ------------------------------------------------------------- */
static void m_nop(void) { ret(); }
static void m_zero(void) { ret_v(0); }

static void osCreateThread(void)
{
    Thread *t;
    if (nthreads == THREADS) {
        stop("too many threads");
        return;
    }
    t = &threads[nthreads++];
    memset(t, 0, sizeof *t);
    t->record = arg(0);
    t->pc = arg(2);
    t->r[4] = SX(arg(3));
    t->r[29] = SX(arg(4));
    t->r[31] = SX(RETURN);
    t->priority = arg(5);
    t->fcsr = 0x01000800;               /* small numbers become 0 */
    ret();
}

static void osStartThread(void)
{
    thread_of(arg(0))->state = RUNS;
    if (cur < 0)                        /* from the boot code, which is never gone back to */
        change(0);
    else
        give_way();
}

static void osSetThreadPri(void)
{
    (arg(0) ? thread_of(arg(0)) : &threads[cur])->priority = arg(1);
    if (threads[cur].priority == 0)     /* the first thread, which from here on only spins */
        change((u32)r[31]);
    else
        give_way();
}

static void osCreateMesgQueue(void)
{
    u32 q = arg(0);
    w32(q, 0), w32(q + 4, 0), w32(q + VALID, 0), w32(q + FIRST, 0);
    w32(q + COUNT, arg(2)), w32(q + MSG, arg(1));
    ret();
}

static void osSendMesg(void)
{
    if (send(arg(0), arg(1))) {
        r[2] = 0;
        give_way();
    } else if (!arg(2)) {
        ret_v(~0u);
    } else {
        threads[cur].state = WAITS, threads[cur].waits = arg(0), threads[cur].room = 1;
        change(pc);                     /* and the call again */
    }
}

static void osRecvMesg(void)
{
    u32 q = arg(0), valid = r32(q + VALID), first, count;
    if (valid) {
        first = r32(q + FIRST), count = r32(q + COUNT);
        if (arg(1))
            w32(arg(1), r32(r32(q + MSG) + 4 * first));
        w32(q + VALID, valid - 1);
        w32(q + FIRST, (first + 1) % count);
        wake(q, 1);
        r[2] = 0;
        give_way();
    } else if (arg(2)) {
        threads[cur].state = WAITS, threads[cur].waits = q, threads[cur].room = 0;
        change(pc);
    } else {
        ret_v(~0u);
    }
}

static void osSetEventMesg(void) { events[arg(0) & 15].queue = arg(1); events[arg(0) & 15].msg = arg(2); ret(); }
static void osViSetEvent(void)
{
    if (arg(2) != 1)
        stop("a message every %u retraces", arg(2));
    retraces.queue = arg(0), retraces.msg = arg(1);
    ret();
}

static struct { u32 rom, end, at; } segments[SEGMENTS];
static Ins decode(u32 w);

/* a piece of the cartridge comes into memory; an overlay's is program */
static int copy(u32 from, u32 to, u32 n)
{
    u32 i, a, k;
    u8 *p = stretch(to, n);
    if (!p)
        return 0;
    for (i = 0; i < n; i++)
        p[i] = from + i < rom_size ? rom[from + i] : 0;
    writes++;
    for (i = 0; i < n; i++)
        box_writer[(p - box_ram + i) >> 2] = 0, box_when[p - box_ram + i] = writes;
    for (k = 1; k < SEGMENTS; k++)
        if (from >= segments[k].rom && from < segments[k].end && to == segments[k].at + (from - segments[k].rom))
            for (i = 0; i + 4 <= n; i += 4) {
                a = (to + i - BASE) >> 2;
                code[a] = decode(be32(p + i));
                owner[a] = (u8)k;
            }
    return 1;
}
static void osPiStartDma(void)          /* (request, priority, direction, from, to, size, queue) */
{
    u32 q = arg(6);
    if (arg(2))
        stop("a write to the cartridge");
    if (!copy(arg(3), arg(4), arg(5)))
        return;
    w32(arg(0) + 4, q);
    send(q, arg(0));
    r[2] = 0;
    give_way();
}
static void osEPiStartDma(void)         /* (device, request, direction): the queue at 4, then to, from, size */
{
    u32 m = arg(1);
    if (arg(2))
        stop("a write to the cartridge");
    if (!copy(r32(m + 12), r32(m + 8), r32(m + 16)))
        return;
    send(r32(m + 4), m);
    r[2] = 0;
    give_way();
}

/* the cartridge's memory for saved games, 64 blocks of 8 bytes */
u8 box_eeprom[EEPROM];
static void osEepromProbe(void) { ret_v(1); }
static void eeprom(u32 n, int in)
{
    u32 at = (arg(1) & 0xFF) * 8;
    u8 *p = stretch(arg(2), n);
    if (!p)
        return;
    if (at + n > EEPROM) {
        ret_v(~0u);
        return;
    }
    if (in)
        memcpy(box_eeprom + at, p, n);
    else
        memcpy(p, box_eeprom + at, n);
    ret_v(0);
}
static void osEepromLongRead(void) { eeprom(arg(3), 0); }
static void osEepromLongWrite(void) { eeprom(arg(3), 1); }
static void osEepromRead(void) { eeprom(8, 0); }
static void osEepromWrite(void) { eeprom(8, 1); }

/* the picture, the signal processor, the sound's output */
static u32 shown;
static void osViSwapBuffer(void) { shown = arg(0); ret(); }
static void osViGetFramebuffer(void) { ret_v(shown); }
static void osSpTaskStartGo(void)
{
    u32 t = arg(0);
    if (r32(t) == 1) {
        box_picture = r32(t + 0x30), box_picture_size = r32(t + 0x34), box_pictures++;
        if (box_drawer)
            box_drawer(box_ram, box_picture);
        event(4);
        event(9);
    } else {
        event(4);
    }
    give_way();
}

#define AI_CLOCK 48681812
static u32 ai_rate = 22050;
static u64 ai_queued, ai_first;         /* bytes handed over so far; where the piece after the one that plays begins */
static u64 ai_began;                    /* the byte that is played at retrace 0, going by the rate */
static u64 ai_played(void)
{
    u64 t = ai_began + (u64)box_retrace * ai_rate / 60 * 4;
    if (t > ai_queued) {                /* it ran dry */
        ai_began += ai_queued - t;
        t = ai_queued;
    }
    return t;
}
static void osAiSetFrequency(void) { ai_rate = AI_CLOCK / (u32)(AI_CLOCK / (float)arg(0) + .5f); ret_v(ai_rate); }
static void osAiSetNextBuffer(void)
{
    u64 t = ai_played();
    if (t >= ai_first)
        ai_first = t == ai_queued ? ai_queued + arg(1) : ai_queued;
    ai_queued += arg(1);
    ret_v(0);
}
static void osAiGetLength(void)
{
    u64 t = ai_played();
    ret_v((u32)((t < ai_first ? ai_first : ai_queued) - t));
}

/* the controllers */
typedef struct Line { u32 retrace; u16 buttons; s8 x, y; u8 out; } Line;
static Line *lines[PADS];
static int nlines[PADS], pads;
static const Line *now(u32 pad)
{
    static const Line none;
    int i = 0, n = nlines[pad];             /* the first i are not later than now, those from n on are */
    while (i < n) {
        int m = (i + n) / 2;
        if (lines[pad][m].retrace > box_retrace + READ_AHEAD)
            n = m;
        else
            i = m + 1;
    }
    return i ? &lines[pad][i - 1] : &none;
}
static int there(u32 pad) { return pad < PADS && (int)pad < pads && !now(pad)->out; }

static void osContInit(void)
{
    u32 i;
    u8 *bits = stretch(arg(1), 1), *status = stretch(arg(2), 16);
    *bits = 0;
    memset(status, 0, 16);
    for (i = 0; i < PADS; i++) {
        if (there(i))
            *bits |= (u8)(1 << i), status[4 * i] = 5;
        else
            status[4 * i + 3] = 8;
    }
    ret_v(0);
}
static void osContStartReadData(void) { event(5); r[2] = 0; give_way(); }
static void osContGetReadData(void)
{
    u32 i;
    u8 *p = stretch(arg(0), 24);
    memset(p, 0, 24);
    for (i = 0; i < PADS; i++, p += 6) {
        const Line *l = now(i);
        if (there(i))
            put16(p, l->buttons), p[2] = (u8)l->x, p[3] = (u8)l->y;
        else
            p[4] = 8;
    }
    ret();
}
static void osMotorInit(void) { ret_v(there(arg(2)) ? 0 : 1); }

/* The Controller Paks: 16 notes in 123 pages. An OSPfs is the library's own business but
 * for its channel, at 8. */
#define PAGES 123
typedef struct Note { u8 used, name[16], ext[4]; u16 company; u32 game, size; u8 *data; } Note;
static Note paks[PADS][16];

static void osPfsInitPak(void) { w32(arg(1) + 8, arg(2)); ret_v(there(arg(2)) ? 0 : 1); }
static Note *pak(void)                  /* the notes of the pak a call is about; NULL, and the call is over, for none */
{
    u32 n = r32(arg(0) + 8);
    if (there(n))
        return paks[n];
    ret_v(1);
    return NULL;
}
static void pak_there(void) { if (pak()) ret_v(0); }
static int note(const Note *n)          /* the one arguments 1 to 4 name, or -1 */
{
    int i;
    for (i = 0; i < 16; i++)
        if (n[i].used && n[i].company == (u16)arg(1) && n[i].game == arg(2) && !memcmp(n[i].name, stretch(arg(3), 16), 16)
            && !memcmp(n[i].ext, stretch(arg(4), 4), 4))
            return i;
    return -1;
}
static u32 pages_free(const Note *n)
{
    u32 i, k = PAGES;
    for (i = 0; i < 16; i++)
        if (n[i].used)
            k -= n[i].size / 256;
    return k;
}
static void osPfsFindFile(void)
{
    Note *n = pak();
    int i;
    if (!n)
        return;
    if ((i = note(n)) < 0) {
        ret_v(5);
        return;
    }
    w32(arg(5), (u32)i);
    ret_v(0);
}
static void osPfsAllocateFile(void)
{
    Note *n = pak();
    u32 size = (arg(5) + 255) & ~255u, i;
    if (!n)
        return;
    for (i = 0; i < 16 && n[i].used; i++)
        ;
    if (note(n) >= 0) { ret_v(9); return; }
    if (size / 256 > pages_free(n)) { ret_v(7); return; }
    if (i == 16) { ret_v(8); return; }
    n[i].used = 1, n[i].company = (u16)arg(1), n[i].game = arg(2), n[i].size = size;
    memcpy(n[i].name, stretch(arg(3), 16), 16);
    memcpy(n[i].ext, stretch(arg(4), 4), 4);
    n[i].data = calloc(1, size + 1);
    w32(arg(6), i);
    ret_v(0);
}
static void osPfsDeleteFile(void)
{
    Note *n = pak();
    int i;
    if (!n)
        return;
    if ((i = note(n)) < 0) {
        ret_v(5);
        return;
    }
    free(n[i].data);
    memset(&n[i], 0, sizeof n[i]);
    ret_v(0);
}
static void osPfsReadWriteFile(void)
{
    Note *n = pak();
    u32 i = arg(1), from = arg(3), size = arg(4);
    u8 *p;
    if (!n)
        return;
    if (i >= 16 || !n[i].used || from + size > n[i].size) {
        ret_v(5);
        return;
    }
    if (!(p = stretch(arg(5), size)))
        return;
    if (arg(2) & 0xFF)
        memcpy(n[i].data + from, p, size);
    else
        memcpy(p, n[i].data + from, size);
    ret_v(0);
}
static void osPfsNumFiles(void)
{
    Note *n = pak();
    u32 i, k = 0;
    if (!n)
        return;
    for (i = 0; i < 16; i++)
        k += n[i].used;
    w32(arg(1), 16);
    w32(arg(2), k);
    ret_v(0);
}
static void osPfsFreeBlocks(void)
{
    Note *n = pak();
    if (!n)
        return;
    w32(arg(1), 256 * pages_free(n));
    ret_v(0);
}
static void osPfsFileState(void)
{
    Note *n = pak();
    u32 i = arg(1), to = arg(2);
    if (!n)
        return;
    if (i >= 16 || !n[i].used) {
        ret_v(5);
        return;
    }
    w32(to, n[i].size);
    w32(to + 4, n[i].game);
    put16(stretch(to + 8, 2), n[i].company);
    memcpy(stretch(to + 10, 4), n[i].ext, 4);
    memcpy(stretch(to + 14, 16), n[i].name, 16);
    ret_v(0);
}

static const struct Model { const char *name; void (*f)(void); } models[] = {
    { "osInitialize", m_nop }, { "osCreateThread", osCreateThread }, { "osStartThread", osStartThread },
    { "osSetThreadPri", osSetThreadPri }, { "osCreateMesgQueue", osCreateMesgQueue },
    { "osSendMesg", osSendMesg }, { "osRecvMesg", osRecvMesg }, { "osSetEventMesg", osSetEventMesg },
    { "osSetIntMask", m_zero }, { "osCreatePiManager", m_nop }, { "osPiStartDma", osPiStartDma },
    { "osInvalDCache", m_nop }, { "osWritebackDCache", m_nop }, { "osWritebackDCacheAll", m_nop },
    { "osCreateViManager", m_nop }, { "osViSetMode", m_nop }, { "osViBlack", m_nop }, { "osViSetSpecialFeatures", m_nop },
    { "osViSetEvent", osViSetEvent }, { "osViSwapBuffer", osViSwapBuffer },
    { "osViGetCurrentFramebuffer", osViGetFramebuffer }, { "osViGetNextFramebuffer", osViGetFramebuffer },
    { "osContInit", osContInit }, { "osContStartReadData", osContStartReadData }, { "osContGetReadData", osContGetReadData },
    { "osMotorInit", osMotorInit }, { "__osMotorAccess", m_zero },
    { "osSpTaskLoad", m_nop }, { "osSpTaskStartGo", osSpTaskStartGo }, { "osSpTaskYield", m_nop },
    { "osSpTaskYielded", m_zero },
    { "osCartRomInit", m_zero }, { "osDriveRomInit", m_zero }, { "osEPiStartDma", osEPiStartDma }, { "osInvalICache", m_nop },
    { "osEepromProbe", osEepromProbe }, { "osEepromRead", osEepromRead }, { "osEepromWrite", osEepromWrite },
    { "osEepromLongRead", osEepromLongRead }, { "osEepromLongWrite", osEepromLongWrite },
    { "osAiSetFrequency", osAiSetFrequency }, { "osAiSetNextBuffer", osAiSetNextBuffer }, { "osAiGetLength", osAiGetLength },
    { "osPfsInitPak", osPfsInitPak }, { "osPfsChecker", pak_there },
    { "osPfsFindFile", osPfsFindFile }, { "osPfsAllocateFile", osPfsAllocateFile }, { "osPfsDeleteFile", osPfsDeleteFile },
    { "osPfsReadWriteFile", osPfsReadWriteFile }, { "osPfsNumFiles", osPfsNumFiles }, { "osPfsFreeBlocks", osPfsFreeBlocks },
    { "osPfsFileState", osPfsFileState } };
#define MODELS (int)(sizeof models / sizeof models[0])
u64 box_calls[MODELS];
int box_models(void) { return MODELS; }
const char *box_model_name(int i) { return models[i].name; }

/* ---- the coprocessor --------------------------------------------------------------------- */
#if defined __aarch64__
static u64 fp_small_off(void)           /* small numbers are 0, as the console has it; gives what was set */
{
    u64 v;
    __asm__ volatile("mrs %0, fpcr" : "=r"(v));
    __asm__ volatile("msr fpcr, %0" : : "r"(v | 1u << 24));
    return v;
}
static void fp_back(u64 v) { __asm__ volatile("msr fpcr, %0" : : "r"(v)); }
u32 box_float_flags(void) { u64 v; __asm__ volatile("mrs %0, fpsr" : "=r"(v)); return (u32)v; }
#else
#include <xmmintrin.h>
static u64 fp_small_off(void) { u32 v = _mm_getcsr(); _mm_setcsr(v | 0x8040); return v; }
static void fp_back(u64 v) { _mm_setcsr((u32)v); }
u32 box_float_flags(void) { return _mm_getcsr() & 63; }
#endif

static inline float fs(int n) { float v; memcpy(&v, &f[n], 4); return v; }
static inline void sfs(int n, float v) { memcpy(&f[n], &v, 4); }
static inline double fd(int n) { u64 b = (u64)f[n | 1] << 32 | f[n & 30]; double v; memcpy(&v, &b, 8); return v; }
static inline u64 fl(int n) { return (u64)f[n | 1] << 32 | f[n & 30]; }
static inline void sfl(int n, u64 b) { f[n | 1] = (u32)(b >> 32); f[n & 30] = (u32)b; }
static inline void sfd(int n, double v) { u64 b; memcpy(&b, &v, 8); sfl(n, b); }

/* a number to a whole one: how, 8 to 15 as the instruction has it, or 16: as the control register says */
static double whole(double v, int how)
{
    switch (how == 16 ? (int)(fcsr & 3) : how & 3) {
    case 0: return rint(v);             /* (to the nearest, the even one of two) */
    case 1: return trunc(v);
    case 2: return ceil(v);
    }
    return floor(v);
}
static void to_word(int d, double v, int how)
{
    v = whole(v, how);
    fcsr &= ~0x3F000u;
    if (!(v >= -2147483648.0 && v <= 2147483647.0)) {
        if (fcsr & 0x800)
            stop("a number out of range made whole at %08X", tool(pc - 4));
        fcsr |= 0x10040;
        f[d] = 0x7FFFFFFF;
    } else {
        f[d] = (u32)(s32)v;
    }
}
static void to_long(int d, double v, int how)
{
    v = whole(v, how);
    if (!(v >= -9223372036854775808.0 && v < 9223372036854775808.0)) {
        stop("a number out of range made whole at %08X", tool(pc - 4));
        return;
    }
    sfl(d, (u64)(s64)v);
}
static inline void compare(double x, double y, int how)
{
    int u = x != x || y != y;
    int is = (u && how & 1) || (!u && x == y && how & 2) || (!u && x < y && how & 4);
    fcsr = is ? fcsr | 0x800000 : fcsr & ~0x800000u;
}

/* ---- the run ------------------------------------------------------------------------------- */
static void run(void)
{
    static const void *const go[OP_COUNT] = {
#define X(n) &&L_##n,
        OPS(X)
#undef X
    };
    const Ins *i;
    u32 a, here = 0;
    u8 *p;
    u64 v, n = 0;
    u32 w = writes;                     /* (the models write little: they count on their own) */
#define NEXT do { \
        here = pc; \
        a = (here - BASE) >> 2; \
        if (__builtin_expect(a >= WORDS, 0)) goto lost; \
        i = &code[a]; pc = npc; npc += 4; n++; \
        goto *go[i->op]; } while (0)
/* inside an instruction pc is the next one, the slot's behind a jump; pc - 4 names the instruction only
   outside a slot, so what needs its own address sets pc to here + 4 and puts it back */
#define RS r[i->a]
#define RT r[i->b]
#define RD r[i->c]
#define SET(x, val) do { (x) = (val); r[0] = 0; } while (0)
#define ADDR ((u32)RS + (u32)i->imm)
#define FAULTED if (__builtin_expect(stopped[0] != 0, 0)) goto out
#define MARK(q, n) do { u64 k_ = (u64)((q) - box_ram); if (k_ < RDRAM) box_writer[k_ >> 2] = tool(here), stamp(k_, n, ++w); } while (0)
#define ENTERED do { u32 k_ = (npc - BASE) >> 2; if (k_ < WORDS) box_entered[owner[k_]][k_] = 1; } while (0)
#define JUMP(c, to) if (c) npc = (to); NEXT
#define LIKELY(c, to) if (c) npc = (to); else { pc = npc; npc += 4; } NEXT
#define REL (here + 4 + (u32)i->imm)
    NEXT;
L_BAD: stop("an instruction that is not known at %08X, from %08X", tool(here), tool((u32)r[31])); goto out;
lost: stop("no code at %08X, from %08X", here, tool((u32)r[31])); goto out;
L_MODEL:
    pc = here;
    box_calls[i->imm]++;
    writes = w;
    models[i->imm].f();
    w = writes;
    FAULTED;
    NEXT;
L_FRAME_END:
    if (!at_frame_end) {                /* the caller looks at the memory, and comes back here */
        at_frame_end = 1;
        pc = here;
        npc = here + 4;
        n--;
        goto out;
    }
    at_frame_end = 0;
    i = &kept;
    goto *go[i->op];
L_NOP: L_SYNC: NEXT;
L_SLL: SET(RD, SX((u32)RT << i->d)); NEXT;
L_SRL: SET(RD, SX((u32)RT >> i->d)); NEXT;
L_SRA: SET(RD, SX((s32)RT >> i->d)); NEXT;
L_SLLV: SET(RD, SX((u32)RT << (RS & 31))); NEXT;
L_SRLV: SET(RD, SX((u32)RT >> (RS & 31))); NEXT;
L_SRAV: SET(RD, SX((s32)RT >> (RS & 31))); NEXT;
L_JR: npc = (u32)RS; NEXT;
L_JALR: npc = (u32)RS; ENTERED; SET(RD, SX(here + 8)); NEXT;
L_BREAK: stop("break %d at %08X, from %08X", i->imm, tool(here), tool((u32)r[31])); goto out;
L_MFHI: SET(RD, hi); NEXT;
L_MTHI: hi = RS; NEXT;
L_MFLO: SET(RD, lo); NEXT;
L_MTLO: lo = RS; NEXT;
L_DSLLV: SET(RD, RT << (RS & 63)); NEXT;
L_DSRLV: SET(RD, RT >> (RS & 63)); NEXT;
L_DSRAV: SET(RD, (u64)((s64)RT >> (RS & 63))); NEXT;
L_MULT: v = (u64)((s64)(s32)RS * (s32)RT); lo = SX(v); hi = SX(v >> 32); NEXT;
L_MULTU: v = (u64)(u32)RS * (u32)RT; lo = SX(v); hi = SX(v >> 32); NEXT;
L_DIV:
    if ((s32)RT == 0) { lo = SX((s32)RS < 0 ? 1 : -1); hi = SX(RS); }
    else { s64 q = (s64)(s32)RS / (s32)RT; hi = SX((s64)(s32)RS % (s32)RT); lo = SX(q); }
    NEXT;
L_DIVU:
    if ((u32)RT == 0) { lo = ~0ull; hi = SX(RS); }
    else { u32 q = (u32)RS / (u32)RT; hi = SX((u32)RS % (u32)RT); lo = SX(q); }
    NEXT;
L_DMULT: { __int128 q = (__int128)(s64)RS * (s64)RT; lo = (u64)q; hi = (u64)(q >> 64); } NEXT;
L_DMULTU: { unsigned __int128 q = (unsigned __int128)RS * RT; lo = (u64)q; hi = (u64)(q >> 64); } NEXT;
L_DDIV:
    if (!RT || (RT == ~0ull && RS == 1ull << 63)) { stop("a division at %08X", tool(here)); goto out; }
    { s64 q = (s64)RS / (s64)RT; hi = (u64)((s64)RS % (s64)RT); lo = (u64)q; }
    NEXT;
L_DDIVU:
    if (!RT) { stop("a division at %08X", tool(here)); goto out; }
    { u64 q = RS / RT; hi = RS % RT; lo = q; }
    NEXT;
L_ADDU: SET(RD, SX((u32)RS + (u32)RT)); NEXT;
L_SUBU: SET(RD, SX((u32)RS - (u32)RT)); NEXT;
L_AND: SET(RD, RS & RT); NEXT;
L_OR: SET(RD, RS | RT); NEXT;
L_XOR: SET(RD, RS ^ RT); NEXT;
L_NOR: SET(RD, ~(RS | RT)); NEXT;
L_SLT: SET(RD, (s64)RS < (s64)RT); NEXT;
L_SLTU: SET(RD, RS < RT); NEXT;
L_DADDU: SET(RD, RS + RT); NEXT;
L_DSUBU: SET(RD, RS - RT); NEXT;
L_DSLL: SET(RD, RT << i->d); NEXT;
L_DSRL: SET(RD, RT >> i->d); NEXT;
L_DSRA: SET(RD, (u64)((s64)RT >> i->d)); NEXT;
L_DSLL32: SET(RD, RT << (i->d + 32)); NEXT;
L_DSRL32: SET(RD, RT >> (i->d + 32)); NEXT;
L_DSRA32: SET(RD, (u64)((s64)RT >> (i->d + 32))); NEXT;
L_BLTZ: JUMP((s64)RS < 0, REL);
L_BGEZ: JUMP((s64)RS >= 0, REL);
L_BLTZL: LIKELY((s64)RS < 0, REL);
L_BGEZL: LIKELY((s64)RS >= 0, REL);
L_BLTZAL: { s64 x = (s64)RS; r[31] = SX(here + 8); JUMP(x < 0, REL); }
L_BGEZAL: { s64 x = (s64)RS; r[31] = SX(here + 8); JUMP(x >= 0, REL); }
L_J: npc = (u32)i->imm; NEXT;
L_JAL: npc = (u32)i->imm; ENTERED; r[31] = SX(here + 8); NEXT;
L_BEQ: JUMP(RS == RT, REL);
L_BNE: JUMP(RS != RT, REL);
L_BLEZ: JUMP((s64)RS <= 0, REL);
L_BGTZ: JUMP((s64)RS > 0, REL);
L_BEQL: LIKELY(RS == RT, REL);
L_BNEL: LIKELY(RS != RT, REL);
L_BLEZL: LIKELY((s64)RS <= 0, REL);
L_BGTZL: LIKELY((s64)RS > 0, REL);
L_ADDIU: SET(RT, SX((u32)RS + (u32)i->imm)); NEXT;
L_SLTI: SET(RT, (s64)RS < (s64)i->imm); NEXT;
L_SLTIU: SET(RT, RS < SX(i->imm)); NEXT;
L_ANDI: SET(RT, RS & (u32)i->imm); NEXT;
L_ORI: SET(RT, RS | (u32)i->imm); NEXT;
L_XORI: SET(RT, RS ^ (u32)i->imm); NEXT;
L_LUI: SET(RT, SX(i->imm)); NEXT;
L_DADDIU: SET(RT, RS + (u64)(s64)i->imm); NEXT;
#define SEE(align) pc = here + 4; p = at(ADDR, align); pc = npc - 4; FAULTED
/* (npc is still pc + 4 in a load or store, unless it stands in a slot; then at() names the wrong place, no more) */
#undef SEE
#define SEE(align) p = at(ADDR, align); if (__builtin_expect(stopped[0] != 0, 0)) goto out
L_LB: SEE(1); SET(RT, (u64)(s64)(s8)*p); NEXT;
L_LBU: SEE(1); SET(RT, *p); NEXT;
L_LH: SEE(2); SET(RT, (u64)(s64)(s16)be16(p)); NEXT;
L_LHU: SEE(2); SET(RT, be16(p)); NEXT;
L_LW: SEE(4); SET(RT, SX(be32(p))); NEXT;
L_LWU: SEE(4); SET(RT, be32(p)); NEXT;
L_LD: SEE(8); SET(RT, be64(p)); NEXT;
L_LWL: { u32 k = ADDR & 3; p = at(ADDR & ~3u, 4); FAULTED;
        SET(RT, SX(be32(p) << 8 * k | ((u32)RT & (u32)((1ull << 8 * k) - 1)))); } NEXT;
L_LWR: { u32 k = 3 - (ADDR & 3); p = at(ADDR & ~3u, 4); FAULTED;
        SET(RT, SX(be32(p) >> 8 * k | ((u32)RT & ~(0xFFFFFFFFu >> 8 * k)))); } NEXT;
L_LDL: { u32 k = ADDR & 7; p = at(ADDR & ~7u, 8); FAULTED;
        SET(RT, be64(p) << 8 * k | (RT & ((1ull << 8 * k) - 1))); } NEXT;
L_LDR: { u32 k = 7 - (ADDR & 7); p = at(ADDR & ~7u, 8); FAULTED;
        SET(RT, be64(p) >> 8 * k | (RT & ~(~0ull >> 8 * k))); } NEXT;
L_SB: SEE(1); *p = (u8)RT; MARK(p, 1); NEXT;
L_SH: SEE(2); put16(p, (u16)RT); MARK(p, 2); NEXT;
L_SW: SEE(4); put32(p, (u32)RT); MARK(p, 4); NEXT;
L_SD: SEE(8); put64(p, RT); MARK(p, 8); MARK(p + 4, 4); NEXT;
L_SWL: { u32 k = ADDR & 3; p = at(ADDR & ~3u, 4); FAULTED;
        put32(p, (u32)RT >> 8 * k | (be32(p) & ~(0xFFFFFFFFu >> 8 * k))); MARK(p, 4); } NEXT;
L_SWR: { u32 k = 3 - (ADDR & 3); p = at(ADDR & ~3u, 4); FAULTED;
        put32(p, (u32)RT << 8 * k | (be32(p) & (u32)((1ull << 8 * k) - 1))); MARK(p, 4); } NEXT;
L_SDL: { u32 k = ADDR & 7; p = at(ADDR & ~7u, 8); FAULTED;
        put64(p, RT >> 8 * k | (be64(p) & ~(~0ull >> 8 * k))); MARK(p, 8); MARK(p + 4, 4); } NEXT;
L_SDR: { u32 k = 7 - (ADDR & 7); p = at(ADDR & ~7u, 8); FAULTED;
        put64(p, RT << 8 * k | (be64(p) & ((1ull << 8 * k) - 1))); MARK(p, 8); MARK(p + 4, 4); } NEXT;
L_LWC1: SEE(4); f[i->b] = be32(p); NEXT;
L_SWC1: SEE(4); put32(p, f[i->b]); MARK(p, 4); NEXT;
L_LDC1: SEE(8); sfl(i->b, be64(p)); NEXT;
L_SDC1: SEE(8); put64(p, fl(i->b)); MARK(p, 8); MARK(p + 4, 4); NEXT;
L_MFC1: SET(RT, SX(f[i->c])); NEXT;
L_DMFC1: SET(RT, fl(i->c)); NEXT;
L_CFC1: SET(RT, i->c == 31 ? SX(fcsr) : 0xB00); NEXT;
L_MTC1: f[i->c] = (u32)RT; NEXT;
L_DMTC1: sfl(i->c, RT); NEXT;
L_CTC1: if (i->c == 31) fcsr = (u32)RT; NEXT;
L_BC1F: JUMP(!(fcsr & 0x800000), REL);
L_BC1T: JUMP(fcsr & 0x800000, REL);
L_BC1FL: LIKELY(!(fcsr & 0x800000), REL);
L_BC1TL: LIKELY(fcsr & 0x800000, REL);
#define FT i->b
#define FS i->c
#define FD i->d
L_ADD_S: sfs(FD, fs(FS) + fs(FT)); NEXT;
L_SUB_S: sfs(FD, fs(FS) - fs(FT)); NEXT;
L_MUL_S: sfs(FD, fs(FS) * fs(FT)); NEXT;
L_DIV_S: sfs(FD, fs(FS) / fs(FT)); NEXT;
L_SQRT_S: sfs(FD, sqrtf(fs(FS))); NEXT;
L_ABS_S: f[FD] = f[FS] & 0x7FFFFFFF; NEXT;
L_MOV_S: f[FD] = f[FS]; NEXT;
L_NEG_S: f[FD] = f[FS] ^ 0x80000000; NEXT;
L_CVT_D_S: sfd(FD, fs(FS)); NEXT;
L_TO_W_S: to_word(FD, fs(FS), i->imm); FAULTED; NEXT;
L_TO_L_S: to_long(FD, fs(FS), i->imm); FAULTED; NEXT;
L_C_S: compare(fs(FS), fs(FT), i->imm); NEXT;
L_ADD_D: sfd(FD, fd(FS) + fd(FT)); NEXT;
L_SUB_D: sfd(FD, fd(FS) - fd(FT)); NEXT;
L_MUL_D: sfd(FD, fd(FS) * fd(FT)); NEXT;
L_DIV_D: sfd(FD, fd(FS) / fd(FT)); NEXT;
L_SQRT_D: sfd(FD, sqrt(fd(FS))); NEXT;
L_ABS_D: sfl(FD, fl(FS) & ~(1ull << 63)); NEXT;
L_MOV_D: sfl(FD, fl(FS)); NEXT;
L_NEG_D: sfl(FD, fl(FS) ^ 1ull << 63); NEXT;
L_CVT_S_D: sfs(FD, (float)fd(FS)); NEXT;
L_TO_W_D: to_word(FD, fd(FS), i->imm); FAULTED; NEXT;
L_TO_L_D: to_long(FD, fd(FS), i->imm); FAULTED; NEXT;
L_C_D: compare(fd(FS), fd(FT), i->imm); NEXT;
L_CVT_S_W: sfs(FD, (float)(s32)f[FS]); NEXT;
L_CVT_D_W: sfd(FD, (s32)f[FS]); NEXT;
L_CVT_S_L: sfs(FD, (float)(s64)fl(FS)); NEXT;
L_CVT_D_L: sfd(FD, (double)(s64)fl(FS)); NEXT;
out:
    writes = w;
    instructions += n;
}

/* ---- what sbkbox.py calls ------------------------------------------------------------------ */
/* a piece of the program: where it is on the cartridge and in memory */
void box_segment(int i, u32 from, u32 end, u32 at) { segments[i].rom = from, segments[i].end = end, segments[i].at = at; }
/* the cartridge; where the game's thread goes on after PictureBuild */
void box_start(const u8 *cart, u32 size, u32 image, u32 frame_end)
{
    u32 i;
    rom = cart, rom_size = size;
    memcpy(box_ram + (BASE & 0x1FFFFFFF), cart + 0x1000, image);
    put32(box_ram + 0x300, 1);          /* NTSC */
    put32(box_ram + 0x318, RDRAM);
    for (i = 0; i < image / 4; i++)
        code[i] = decode(be32(box_ram + (BASE & 0x1FFFFFFF) + 4 * i));
    frame_end_at = frame_end;
    kept = code[(frame_end - BASE) >> 2];
    code[(frame_end - BASE) >> 2].op = OP_FRAME_END;
    r[29] = SX(0x803FFFF0);
    fcsr = 0x01000800;
    pc = BASE;
    npc = pc + 4;
}
void box_model(int i, u32 address) { code[(address - BASE) >> 2] = (Ins){ .op = OP_MODEL, .imm = i }; }
void box_pads(int n) { pads = n; }
void box_line(int pad, u32 retrace_, int buttons, int x, int y, int out)
{
    lines[pad] = realloc(lines[pad], (size_t)(nlines[pad] + 1) * sizeof(Line));
    lines[pad][nlines[pad]++] = (Line){ retrace_, (u16)buttons, (s8)x, (s8)y, (u8)out };
}
/* to the end of the next game frame: NULL, or why the run is over */
const char *box_frame(u32 frames)
{
    u64 was = fp_small_off();
    wanted = frames;
    if (!stopped[0])
        run();
    fp_back(was);
    return stopped[0] ? stopped : NULL;
}
/* the segment whose code or data lies at an address */
int box_owner(u32 a) { return a >= BASE && a < TEXT_END ? owner[(a - BASE) >> 2] : 0; }
u64 box_instructions(void) { return instructions; }
/* call a routine of the game by itself, on the memory as it is: for trying one out. The
 * run cannot be gone on with after it. */
u32 box_call(u32 routine, u32 a0, u32 a1, u32 a2, u32 a3)
{
    u64 was = fp_small_off();
    r[4] = SX(a0), r[5] = SX(a1), r[6] = SX(a2), r[7] = SX(a3);
    r[31] = SX(frame_end_at);
    r[29] = SX(0x803FFF00);
    at_frame_end = 0;
    pc = routine;
    npc = pc + 4;
    run();
    fp_back(was);
    return (u32)r[2];
}
/* ask a routine of the game something, on the memory as it is: what it wrote is copied to
 * out (n bytes from address from), then all is put back as it was */
u32 box_ask(u32 routine, u32 a0, u32 a1, u32 a2, u32 a3, const u32 *more, int count, u32 from, u8 *out, u32 n)
{
    static u8 ram[RDRAM];
    u64 regs[32], h = hi, l = lo;
    u32 fregs[32], fc = fcsr, p = pc, np = npc, value;
    int end = at_frame_end, i;
    memcpy(ram, box_ram, sizeof ram);
    memcpy(regs, r, sizeof r);
    memcpy(fregs, f, sizeof f);
    for (i = 0; i < count; i++)             /* the arguments past the fourth */
        put32(at(0x803FFF10 + 4 * (u32)i, 4), more[i]);
    value = box_call(routine, a0, a1, a2, a3);
    memcpy(out, at(from, 1), n);
    memcpy(box_ram, ram, sizeof ram);
    memcpy(r, regs, sizeof r);
    memcpy(f, fregs, sizeof f);
    hi = h, lo = l, fcsr = fc, pc = p, npc = np, at_frame_end = end;
    return value;
}
