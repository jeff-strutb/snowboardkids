/* The best runs the game keeps, one per course: a run's inputs are packed into
 * the save's image and unpacked from it again. The nine packed runs lie end to
 * end, each only as long as it came out.
 *
 * A run made at the console's 30 ticks a second is packed the console's way. One made at
 * 60 has twice the inputs, which that way would not fit nine times into the save. It is
 * told by a bit in its first word and packed closer (TapePack): for each tick only what
 * changed, each choice in as few bits as it is likely. */
#include "sbk.h"

#define KEPT_FRAMES 0xFD4   /* a longer run is not kept; the console's frames */
#define SHARE 0x580         /* words held free for a course's run */
#define SMALL_SHARE 0x300   /* the same for courses 8 and 9 */
#define FIRST_SMALL 7       /* the first of those two in the list of runs */
#define KEPT_RUN_BLOCK 7
#define RUN_BLOCK 0x2B

#define WINDOW 0x400        /* how far back a repeat may lie */
#define LONGEST 63          /* and how long it may be */
#define PACKED_WORDS 0x1000
#define AT_60 0x8000        /* in a packed run's first word, its size: made at 60 ticks a second */

/* A run as it is packed: the inputs of a frame lie side by side, which packs better.
 * It is written down byte by byte as it lies on the pak: how many frames there are
 * (two bytes, the high one first), the character, the board, then three bytes a
 * frame: the stick across, the stick up and down, the buttons. */
#define FLAT_FRAMES 0
#define FLAT_CHARACTER 2
#define FLAT_BOARD 3
#define FLAT_INPUTS 4
#define FLAT_BYTES (FLAT_INPUTS + KEPT_FRAMES * 3)

static u8 flat_run[FLAT_BYTES];
static u16 old_runs[SAVE_RUN_WORDS];
extern u16 packed_run[PACKED_WORDS];
extern s16 course;

/*
 * WHAT IT DOES: Finds a course's place in the list of kept runs.
 * Entry: the course. Exit: 0 to 8, or -1 for a course whose run is not kept.
 */
static s32 KeptRunOf(s32 number) {
    if (number >= 0 && number <= 6) {
        return number;
    }
    if (number == 8 || number == 9) {
        return number - 1;
    }
    return -1;
}

/* What is learnt of a run while it is packed or unpacked: for each choice between 0 and 1
 * how likely the 0 is, of LIKELY. Both ways learn the same, so they stay together. */
#define LIKELY_BITS 11
#define LIKELY (1 << LIKELY_BITS)
#define LEARN 4                     /* a sixteenth of the way to what came */

typedef struct TapeOdds {
    u16 stick_moves[2][8];          /* by whether it did in the last two ticks, and the other one */
    u16 stick_back[2][3];           /* it goes down; by the way it went last */
    u16 stick_far[2][128];          /* how far less one, bit by bit from the highest */
    u16 buttons_change[2];
    u16 buttons[128];
} TapeOdds;

/* A run going through the packer. The bits lie in a number between 0 and 1 that is known
 * ever closer: bottom and width are where it is. */
typedef struct TapeCoder {
    TapeOdds odds;
    s8 reads;                       /* 1 when it unpacks */
    u8 *out;
    const u16 *in;
    s32 at;                         /* the byte that comes next */
    s32 size;                       /* bytes there are, or are room for */
    u64 bottom;
    u32 width;
    u32 code;
} TapeCoder;

static u8 tape_bytes[PACKED_WORDS * 2];

/* The next byte of a packed run; 0 past its end. */
static u8 TapeByteRead(TapeCoder *c) {
    s32 at;

    at = c->at++;
    if (at >= c->size) {
        return 0;
    }
    return at & 1 ? c->in[at >> 1] : c->in[at >> 1] >> 8;
}

/* Writes the top byte of the number down; a carry goes into the bytes before. */
static void TapeByteWrite(TapeCoder *c) {
    s32 i;

    if (c->at <= c->size) {
        if (c->bottom >> 32) {
            for (i = c->at - 1; i >= 0 && ++c->out[i] == 0; i--) {
            }
        }
        if (c->at < c->size) {
            c->out[c->at] = c->bottom >> 24;
        }
    }
    c->at++;
    c->bottom = (c->bottom & 0xFFFFFF) << 8;
}

/*
 * WHAT IT DOES: Packs or unpacks one choice.
 * HOW: The width is shared out by how likely each is, and the likely one costs little.
 * Entry: the coder, the odds of this choice, the bit when packing. Exit: the bit.
 */
static s32 TapeBit(TapeCoder *c, u16 *odds, s32 bit) {
    u32 share;

    share = (c->width >> LIKELY_BITS) * *odds;
    if (c->reads) {
        bit = c->code >= share;
    }
    if (bit) {
        c->bottom += share;
        c->code -= share;
        c->width -= share;
        *odds -= *odds >> LEARN;
    } else {
        c->width = share;
        *odds += (LIKELY - *odds) >> LEARN;
    }
    while (c->width < 1 << 24) {
        c->width <<= 8;
        if (c->reads) {
            c->code = c->code << 8 | TapeByteRead(c);
        } else {
            TapeByteWrite(c);
        }
    }
    return bit;
}

/* Packs or unpacks a number of seven bits, the highest first. */
static s32 TapeNumber(TapeCoder *c, u16 *odds, s32 number) {
    s32 node;
    s32 i;

    node = 1;
    for (i = 6; i >= 0; i--) {
        node = node << 1 | TapeBit(c, &odds[node], number >> i & 1);
    }
    return node & 0x7F;
}

/*
 * WHAT IT DOES: Takes a whole run through the packer, one way or the other.
 * HOW: For every tick: whether the buttons changed, and which are held; for each way of the
 *   stick whether it moved, up or down, and how far.
 * Entry: the coder; the run, which is read when packing and written when unpacking.
 *   Exit: nothing.
 */
static void TapeRun(TapeCoder *c, Run *run) {
    s8 *stick[2];
    u16 *odds;
    s32 moved[2];
    s32 back[2];
    s32 last[2];
    s32 held;
    s32 changed;
    s32 far;
    s32 i;
    s32 way;
    s32 buttons;

    odds = (u16 *)&c->odds;
    for (i = 0; i < (s32)(sizeof(c->odds) / sizeof(u16)); i++) {
        odds[i] = LIKELY / 2;
    }
    stick[0] = run->stick_x;
    stick[1] = run->stick_y;
    moved[0] = moved[1] = back[0] = back[1] = last[0] = last[1] = 0;
    held = changed = 0;
    for (i = 0; i < run->length; i++) {
        buttons = run->buttons[i] & 0x3F;
        changed = TapeBit(c, &c->odds.buttons_change[changed], buttons != held);
        if (changed) {
            held = TapeNumber(c, c->odds.buttons, buttons);
        }
        for (way = 0; way < 2; way++) {
            far = stick[way][i] - last[way];
            if (TapeBit(c, &c->odds.stick_moves[way][(moved[way] & 3) | (moved[1 - way] & 1) << 2], far != 0)) {
                back[way] = 1 + TapeBit(c, &c->odds.stick_back[way][back[way]], far < 0);
                far = 1 + TapeNumber(c, c->odds.stick_far[way], (far < 0 ? -far : far) - 1);
                last[way] = (s8)(back[way] == 2 ? last[way] - far : last[way] + far);
                moved[way] = moved[way] << 1 | 1;
            } else {
                moved[way] <<= 1;
            }
        }
        if (c->reads) {
            run->buttons[i] = held;
            run->stick_x[i] = last[0];
            run->stick_y[i] = last[1];
        }
    }
}

/*
 * WHAT IT DOES: Packs a run made at 60 ticks a second.
 * HOW: The first word is the size it would have as bytes, as in a console's run, with
 *   AT_60 set; the second the character and the board; then the packer's bytes, two to a
 *   word.
 * Entry: the run, out. Exit: how many words came out, -1 when 0x1000 are not enough.
 */
static s32 TapePack(const Run *run, u16 *out) {
    TapeCoder c;
    s32 i;

    memset(&c, 0, sizeof(c));
    memset(tape_bytes, 0, sizeof(tape_bytes));
    c.out = tape_bytes;
    c.size = (PACKED_WORDS - 2) * 2;
    c.width = 0xFFFFFFFF;
    TapeRun(&c, (Run *)run);
    for (i = 0; i < 4; i++) {
        TapeByteWrite(&c);
    }
    if (c.at > c.size) {
        return -1;
    }
    out[0] = AT_60 | (run->length * 3 + FLAT_INPUTS);
    out[1] = run->character << 8 | (run->board & 0xFF);
    for (i = 0; i < c.at; i += 2) {
        out[2 + i / 2] = tape_bytes[i] << 8 | tape_bytes[i + 1];
    }
    return 2 + (c.at + 1) / 2;
}

/*
 * WHAT IT DOES: Unpacks what TapePack made.
 * Entry: the words, how many; the run. Exit: the run, all but its course.
 */
static void TapeUnpack(const u16 *in, s32 words, Run *run) {
    TapeCoder c;
    s32 i;

    memset(&c, 0, sizeof(c));
    run->length = ((in[0] & ~AT_60) - FLAT_INPUTS) / 3;
    if (run->length < 0) {
        run->length = 0;
    }
    if (run->length > KEPT_FRAMES * 2) {
        run->length = KEPT_FRAMES * 2;
    }
    run->character = words > 1 ? in[1] >> 8 : 0;
    run->board = words > 1 ? in[1] : 0;
    c.reads = 1;
    c.in = in + 2;
    c.size = words > 2 ? (words - 2) * 2 : 0;
    c.width = 0xFFFFFFFF;
    for (i = 0; i < 4; i++) {
        c.code = c.code << 8 | TapeByteRead(&c);
    }
    TapeRun(&c, run);
}

/*
 * WHAT IT DOES: Tells at what rate the course's kept run was made, for the race that is
 *   to be set up with it.
 * Entry: nothing; the course is in course. Exit: 30 or 60; 60 when no run is kept.
 */
s32 BestRunRate(void) {
    const PackedRun *run;
    s32 kept;

    kept = KeptRunOf(course);
    if (kept < 0) {
        return 60;
    }
    run = &save_records[0].runs[kept];
    if (run->size == 0 || run->start >= SAVE_RUN_WORDS) {
        return 60;
    }
    return save_records[0].run_data[run->start] & AT_60 ? 60 : 30;
}

/*
 * @routine 80040C80 BestRunPack
 * WHAT IT DOES: Packs bytes into 16-bit words by naming repeats.
 * HOW: The first word is the size. At each place tries every distance back up to
 *   WINDOW - 1 for the longest repeat, up to 63 bytes, the nearest of those equally
 *   long. A repeat becomes its length
 *   in the top six bits and its distance below; anything else is one byte as it
 *   is, whose top bits are 0.
 * Entry: in, size, out. Exit: how many words came out, -1 when 0x1000 are not
 *   enough.
 */
s32 BestRunPack(const u8 *in, s32 size, u16 *out) {
    s32 pos;
    s32 count;
    s32 best_distance;
    s32 best_length;
    s32 distance;
    s32 from;
    s32 most;
    s32 length;

    pos = 0;
    out[0] = size;
    count = 1;
    while (1) {
        best_distance = 0;
        best_length = 0;
        most = size - pos;
        if (most > LONGEST) {
            most = LONGEST;
        }
        for (distance = 1; distance < WINDOW && best_length < most; distance++) {
            from = pos - distance;
            if (from < 0) {
                break;
            }
            if (in[pos + best_length] != in[from + best_length]) {
                continue; /* it cannot be longer */
            }
            length = 0;
            while (length < most && in[pos + length] == in[from + length]) {
                length++;
            }
            if (best_length < length) {
                best_distance = distance;
                best_length = length;
            }
        }
        if (best_length <= 0) {
            out[count] = in[pos];
            count++;
            pos++;
        } else {
            out[count] = (best_length << 10) | best_distance;
            count++;
            pos += best_length;
        }
        if (size == pos) {
            break;
        }
        if (count >= PACKED_WORDS) {
            return -1;
        }
    }
    return count;
}

/*
 * @routine 80040D94 BestRunKeep
 * WHAT IT DOES: Keeps the run just made as the course's best in the save's image.
 * HOW: Lays the run's inputs out by frame without button 0x40 and packs them; one made
 *   at 60 ticks a second is left to TapePack. Counts
 *   the room all nine runs would take, a course without a run or with a short one
 *   at its share, and gives up when it is too much. Then copies the old data
 *   aside and writes the nine runs again end to end, the new one in its
 *   course's place.
 * Entry: nothing; the run is in block RUN_BLOCK, the course in course. Exit: 0
 *   when it was kept, 1 when it is too long or there is no room.
 */
s32 BestRunKeep(void) {
    SaveGame *save;
    const Run *run;
    const u16 *from;
    u8 *input;
    s32 kept;
    s32 share;
    s32 total;
    s32 packed;
    s32 to;
    s32 i;
    s32 j;

    save = &save_records[0];
    run = MemoryAddress(loaded_blocks[RUN_BLOCK]);
    if (run->length > KEPT_FRAMES * run->hz / 30) {
        return 1;
    }
    if (run->hz == 30) {
        flat_run[FLAT_FRAMES] = run->length >> 8;
        flat_run[FLAT_FRAMES + 1] = run->length;
        flat_run[FLAT_CHARACTER] = run->character;
        flat_run[FLAT_BOARD] = run->board;
        input = &flat_run[FLAT_INPUTS];
        for (i = 0; i < run->length; i++) {
            *input++ = run->stick_x[i];
            *input++ = run->stick_y[i];
            *input++ = run->buttons[i] & ~0x40;
        }
        packed = BestRunPack(flat_run, run->length * 3 + FLAT_INPUTS, packed_run);
    } else {
        packed = TapePack(run, packed_run);
    }
    if (packed < 0) {
        return 1;
    }
    kept = KeptRunOf(course);
    total = 0;
    for (i = 0; i < SAVE_RUNS; i++) {
        if (i != kept) {
            share = i >= FIRST_SMALL ? SMALL_SHARE : SHARE;
            total += save->runs[i].size > share ? save->runs[i].size : share;
        }
    }
    if (packed > SHARE) {
        total += packed;
    } else if (kept >= FIRST_SMALL) {
        total += SMALL_SHARE;
    } else {
        total += SHARE;
    }
    if (total > SAVE_RUN_WORDS) {
        return 1;
    }
    memcpy(old_runs, save->run_data, sizeof(old_runs));
    to = 0;
    for (i = 0; i < SAVE_RUNS; i++) {
        if (i == kept) {
            from = packed_run;
            save->runs[i].size = packed;
        } else {
            from = &old_runs[save->runs[i].start];
        }
        if (save->runs[i].size != 0) {
            save->runs[i].start = to;
            for (j = 0; j < save->runs[i].size; j++) {
                save->run_data[to] = from[j];
                to++;
            }
        }
    }
    return 0;
}

/*
 * @routine 80041A20 BestRunUnpack
 * WHAT IT DOES: Unpacks the course's kept run for the rider that repeats it.
 * HOW: Finds the packed run by the course; a course without one of its own takes the
 *   first word of data. Undoes BestRunPack into flat_run, then spreads the frames into
 *   the arrays of the run in block KEPT_RUN_BLOCK. What does not fit into flat_run, or
 *   goes past the save's data, is no run of the game's and is left off. A run made at 60
 *   ticks a second goes to TapeUnpack.
 * Entry: nothing; the course is in course. Exit: that block holds the run.
 */
void BestRunUnpack(void) {
    const u16 *in;
    const u16 *end;
    const u8 *input;
    Run *run;
    s32 kept;
    s32 pos;
    s32 size;
    s32 n; /* the bytes of a repeat, then the frame */
    s32 distance;

    pos = 0;
    kept = KeptRunOf(course);
    in = save_records[0].run_data;
    end = in + SAVE_RUN_WORDS;
    if (kept >= 0 && save_records[0].runs[kept].start < SAVE_RUN_WORDS) {
        in += save_records[0].runs[kept].start;
    }
    run = MemoryAddress(loaded_blocks[KEPT_RUN_BLOCK]);
    run->frame = 0;
    run->good = 1;
    run->course = course;
    run->design = 0;
    if (kept >= 0 && (*in & AT_60)) {
        size = save_records[0].runs[kept].size;
        if (size > end - in) {
            size = end - in;
        }
        run->hz = 60;
        TapeUnpack(in, size, run);
        return;
    }
    run->hz = 30;
    size = *in;
    in++;
    if (size > FLAT_BYTES) {
        size = FLAT_BYTES;
    }
    while (pos < size && in < end) {
        n = *in >> 10;
        if (n == 0) {
            flat_run[pos] = *in;
            pos++;
        } else {
            distance = *in & 0x3FF;
            while (n > 0 && pos < FLAT_BYTES) {
                flat_run[pos] = distance <= pos ? flat_run[pos - distance] : 0;
                pos++;
                n--;
            }
        }
        in++;
    }
    run->length = flat_run[FLAT_FRAMES] << 8 | flat_run[FLAT_FRAMES + 1];
    if (run->length > KEPT_FRAMES) {
        run->length = KEPT_FRAMES;
    }
    run->character = flat_run[FLAT_CHARACTER];
    run->board = flat_run[FLAT_BOARD];
    input = &flat_run[FLAT_INPUTS];
    for (n = 0; n < run->length; n++) {
        run->stick_x[n] = *input++;
        run->stick_y[n] = *input++;
        run->buttons[n] = *input++;
    }
}
