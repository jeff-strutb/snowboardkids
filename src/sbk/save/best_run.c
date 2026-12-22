/* The best runs the game keeps, one per course: a run's inputs are packed into
 * the save's image and unpacked from it again. The nine packed runs lie end to
 * end, each only as long as it came out. */
#include "sbk.h"
#include "save.h"

#define RUN_FRAMES 0x1194
#define KEPT_FRAMES 0xFD4   /* a longer run is not kept */
#define SAVE_BYTES 0x7500
#define SAVE_WORDS (SAVE_BYTES / 2)
#define ROOM 0x3A80         /* words for all nine runs */
#define SHARE 0x580         /* words held free for a course's run */
#define SMALL_SHARE 0x300   /* the same for courses 8 and 9 */
#define SPARE_BLOCK 0x20
#define KEPT_RUN_BLOCK 7
#define RUN_BLOCK 0x2B

#define WINDOW 0x400        /* how far back a repeat may lie */
#define LONGEST 63          /* and how long it may be */
#define PACKED_WORDS 0x1000

/* A run, one array for each kind of input. */
typedef struct Run {
    s32 frame;
    s32 length;
    s8 good; /* 0 when the run did not fit */
    s8 course;
    s8 character;
    s8 board;
    s8 design;
    s8 stick_x[RUN_FRAMES]; /* 0x000D */
    s8 stick_y[RUN_FRAMES]; /* 0x11A1 */
    u8 buttons[RUN_FRAMES]; /* 0x2335 */
} Run; /* 0x34CC */

/* The same with the inputs of a frame side by side, which packs better. */
typedef struct FrameInput {
    s8 stick_x;
    s8 stick_y;
    u8 buttons;
} FrameInput;

typedef struct FlatRun {
    s16 frames;
    s8 rider;
    s8 board;
    FrameInput input[KEPT_FRAMES];
} FlatRun; /* 0x2F80 */

FlatRun flat_run;
extern u16 packed_run[PACKED_WORDS];
extern s16 loaded_blocks[];
extern s16 course;

s32 MemoryTake(u32 size);
s32 MemoryGive(s32 block);
void *MemoryAddress(s32 block);

/*
 * @routine 80040C80 BestRunPack
 * WHAT IT DOES: Packs bytes into 16-bit words by naming repeats.
 * HOW: The first word is the size. At each place tries every distance back up to
 *   WINDOW - 1 for the longest repeat, up to 63 bytes. A repeat becomes its length
 *   in the top six bits and its distance below; anything else is one byte as it
 *   is, whose top bits are 0.
 * Entry: in, size, out. Exit: how many words came out, -1 when 0x1000 are not
 *   enough.
 */
s32 BestRunPack(u8 *in, s32 size, u16 *out) {
    s32 pos;
    s32 count;
    s32 left;
    s32 best_distance;
    s32 best_length;
    s32 distance;
    s32 from;
    s32 most;
    s32 length;
    s32 i;

    pos = 0;
    out[0] = size;
    count = 1;
    left = size;
    best_distance = 0;
    best_length = 0;
    while (1) {
        most = left;
        if (most >= LONGEST + 1) {
            most = LONGEST;
        }
        for (distance = 1; distance < WINDOW; distance++) {
            from = pos - distance;
            if (from < 0) {
                break;
            }
            length = 0;
            for (i = 0; i < most; i++) {
                if (in[pos + i] != in[from + i]) {
                    break;
                }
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
        left = size - pos;
        best_distance = 0;
        best_length = 0;
    }
    return count;
}

/*
 * @routine 80040D94 BestRunKeep
 * WHAT IT DOES: Keeps the run just made as the course's best in the save's image.
 * HOW: Lays the run's inputs out by frame without button 0x40 and packs them. Counts
 *   the room all nine runs would take, a course without a run or with a short one
 *   at its share, and gives up when it is too much. Then copies the old data
 *   aside and writes the nine runs again end to end, the new one in its
 *   course's place. The copy takes all of run_data.
 * Entry: nothing; the run is in block RUN_BLOCK, the course in course. Exit: 0
 *   when it was kept, 1 when it is too long or there is no room.
 */
s32 BestRunKeep(void) {
    Run *run;
    u16 *old;
    s32 i;
    s32 to;
    s32 from;
    s32 total;
    s32 packed;

    run = MemoryAddress(loaded_blocks[RUN_BLOCK]);
    if (run->length > KEPT_FRAMES) {
        return 1;
    }
    flat_run.frames = run->length;
    flat_run.rider = run->character;
    flat_run.board = run->board;
    for (i = 0; i < run->length; i++) {
        flat_run.input[i].stick_x = run->stick_x[i];
        flat_run.input[i].stick_y = run->stick_y[i];
        flat_run.input[i].buttons = run->buttons[i];
        flat_run.input[i].buttons &= ~0x40;
    }
    packed = BestRunPack((u8 *)&flat_run, run->length * 3 + 4, packed_run);
    if (packed < 0) {
        return 1;
    }
    total = 0;
    if (course != 0) {
        if (save_records[0].runs[0].size) {
            if (save_records[0].runs[0].size > SHARE) {
                total = save_records[0].runs[0].size;
            } else {
                total = SHARE;
            }
        } else {
            total = SHARE;
        }
    }
    if (course != 1) {
        if (save_records[0].runs[1].size) {
            if (save_records[0].runs[1].size > SHARE) {
                total += save_records[0].runs[1].size;
            } else {
                total += SHARE;
            }
        } else {
            total += SHARE;
        }
    }
    if (course != 2) {
        if (save_records[0].runs[2].size) {
            if (save_records[0].runs[2].size > SHARE) {
                total += save_records[0].runs[2].size;
            } else {
                total += SHARE;
            }
        } else {
            total += SHARE;
        }
    }
    if (course != 3) {
        if (save_records[0].runs[3].size) {
            if (save_records[0].runs[3].size > SHARE) {
                total += save_records[0].runs[3].size;
            } else {
                total += SHARE;
            }
        } else {
            total += SHARE;
        }
    }
    if (course != 4) {
        if (save_records[0].runs[4].size) {
            if (save_records[0].runs[4].size > SHARE) {
                total += save_records[0].runs[4].size;
            } else {
                total += SHARE;
            }
        } else {
            total += SHARE;
        }
    }
    if (course != 5) {
        if (save_records[0].runs[5].size) {
            if (save_records[0].runs[5].size > SHARE) {
                total += save_records[0].runs[5].size;
            } else {
                total += SHARE;
            }
        } else {
            total += SHARE;
        }
    }
    if (course != 6) {
        if (save_records[0].runs[6].size) {
            if (save_records[0].runs[6].size > SHARE) {
                total += save_records[0].runs[6].size;
            } else {
                total += SHARE;
            }
        } else {
            total += SHARE;
        }
    }
    if (course != 8) {
        if (save_records[0].runs[7].size) {
            if (save_records[0].runs[7].size > SMALL_SHARE) {
                total += save_records[0].runs[7].size;
            } else {
                total += SMALL_SHARE;
            }
        } else {
            total += SMALL_SHARE;
        }
    }
    if (course != 9) {
        if (save_records[0].runs[8].size) {
            if (save_records[0].runs[8].size > SMALL_SHARE) {
                total += save_records[0].runs[8].size;
            } else {
                total += SMALL_SHARE;
            }
        } else {
            total += SMALL_SHARE;
        }
    }
    if (packed > SHARE) {
        total += packed;
    } else if (course == 9 || course == 8) {
        total += SMALL_SHARE;
    } else {
        total += SHARE;
    }
    if (total > ROOM) {
        return 1;
    }
    loaded_blocks[SPARE_BLOCK] = MemoryTake(SAVE_BYTES);
    old = MemoryAddress(loaded_blocks[SPARE_BLOCK]);
    for (i = 0; i < SAVE_WORDS; i++) {
        old[i] = save_records[0].run_data[i];
    }
    to = 0;
    if (course != 0) {
        if (save_records[0].runs[0].size) {
            from = save_records[0].runs[0].start;
            save_records[0].runs[0].start = to;
            for (i = 0; i < save_records[0].runs[0].size; i++) {
                save_records[0].run_data[to] = old[from];
                from++;
                to++;
            }
        }
    } else {
        save_records[0].runs[0].start = to;
        save_records[0].runs[0].size = packed;
        for (i = 0; i < packed; i++) {
            save_records[0].run_data[to] = packed_run[i];
            to++;
        }
    }
    if (course != 1) {
        if (save_records[0].runs[1].size) {
            from = save_records[0].runs[1].start;
            save_records[0].runs[1].start = to;
            for (i = 0; i < save_records[0].runs[1].size; i++) {
                save_records[0].run_data[to] = old[from];
                from++;
                to++;
            }
        }
    } else {
        save_records[0].runs[1].start = to;
        save_records[0].runs[1].size = packed;
        for (i = 0; i < packed; i++) {
            save_records[0].run_data[to] = packed_run[i];
            to++;
        }
    }
    if (course != 2) {
        if (save_records[0].runs[2].size) {
            from = save_records[0].runs[2].start;
            save_records[0].runs[2].start = to;
            for (i = 0; i < save_records[0].runs[2].size; i++) {
                save_records[0].run_data[to] = old[from];
                from++;
                to++;
            }
        }
    } else {
        save_records[0].runs[2].start = to;
        save_records[0].runs[2].size = packed;
        for (i = 0; i < packed; i++) {
            save_records[0].run_data[to] = packed_run[i];
            to++;
        }
    }
    if (course != 3) {
        if (save_records[0].runs[3].size) {
            from = save_records[0].runs[3].start;
            save_records[0].runs[3].start = to;
            for (i = 0; i < save_records[0].runs[3].size; i++) {
                save_records[0].run_data[to] = old[from];
                from++;
                to++;
            }
        }
    } else {
        save_records[0].runs[3].start = to;
        save_records[0].runs[3].size = packed;
        for (i = 0; i < packed; i++) {
            save_records[0].run_data[to] = packed_run[i];
            to++;
        }
    }
    if (course != 4) {
        if (save_records[0].runs[4].size) {
            from = save_records[0].runs[4].start;
            save_records[0].runs[4].start = to;
            for (i = 0; i < save_records[0].runs[4].size; i++) {
                save_records[0].run_data[to] = old[from];
                from++;
                to++;
            }
        }
    } else {
        save_records[0].runs[4].start = to;
        save_records[0].runs[4].size = packed;
        for (i = 0; i < packed; i++) {
            save_records[0].run_data[to] = packed_run[i];
            to++;
        }
    }
    if (course != 5) {
        if (save_records[0].runs[5].size) {
            from = save_records[0].runs[5].start;
            save_records[0].runs[5].start = to;
            for (i = 0; i < save_records[0].runs[5].size; i++) {
                save_records[0].run_data[to] = old[from];
                from++;
                to++;
            }
        }
    } else {
        save_records[0].runs[5].start = to;
        save_records[0].runs[5].size = packed;
        for (i = 0; i < packed; i++) {
            save_records[0].run_data[to] = packed_run[i];
            to++;
        }
    }
    if (course != 6) {
        if (save_records[0].runs[6].size) {
            from = save_records[0].runs[6].start;
            save_records[0].runs[6].start = to;
            for (i = 0; i < save_records[0].runs[6].size; i++) {
                save_records[0].run_data[to] = old[from];
                from++;
                to++;
            }
        }
    } else {
        save_records[0].runs[6].start = to;
        save_records[0].runs[6].size = packed;
        for (i = 0; i < packed; i++) {
            save_records[0].run_data[to] = packed_run[i];
            to++;
        }
    }
    if (course != 8) {
        if (save_records[0].runs[7].size) {
            from = save_records[0].runs[7].start;
            save_records[0].runs[7].start = to;
            for (i = 0; i < save_records[0].runs[7].size; i++) {
                save_records[0].run_data[to] = old[from];
                from++;
                to++;
            }
        }
    } else {
        save_records[0].runs[7].start = to;
        save_records[0].runs[7].size = packed;
        for (i = 0; i < packed; i++) {
            save_records[0].run_data[to] = packed_run[i];
            to++;
        }
    }
    if (course != 9) {
        if (save_records[0].runs[8].size) {
            from = save_records[0].runs[8].start;
            save_records[0].runs[8].start = to;
            for (i = 0; i < save_records[0].runs[8].size; i++) {
                save_records[0].run_data[to] = old[from];
                from++;
                to++;
            }
        }
    } else {
        save_records[0].runs[8].start = to;
        save_records[0].runs[8].size = packed;
        for (i = 0; i < packed; i++) {
            save_records[0].run_data[to] = packed_run[i];
            to++;
        }
    }
    MemoryGive(loaded_blocks[SPARE_BLOCK]);
    return 0;
}

/*
 * @routine 80041A20 BestRunUnpack
 * WHAT IT DOES: Unpacks the course's kept run for the rider that repeats it.
 * HOW: Finds the packed run by the course; a course without one of its own takes the
 *   first word of data. Undoes BestRunPack into flat_run, then spreads the frames into
 *   the arrays of the run in block KEPT_RUN_BLOCK.
 * Entry: nothing; the course is in course. Exit: that block holds the run.
 */
void BestRunUnpack(void) {
    u16 *in;
    Run *run;
    s32 pos;
    s32 size;
    s32 n; /* the bytes of a repeat, then the frame */
    s32 from;
    s32 i;

    pos = 0;
    in = save_records[0].run_data;
    switch (course) {
    case 0:
        in += save_records[0].runs[0].start;
        break;
    case 1:
        in += save_records[0].runs[1].start;
        break;
    case 2:
        in += save_records[0].runs[2].start;
        break;
    case 3:
        in += save_records[0].runs[3].start;
        break;
    case 4:
        in += save_records[0].runs[4].start;
        break;
    case 5:
        in += save_records[0].runs[5].start;
        break;
    case 6:
        in += save_records[0].runs[6].start;
        break;
    case 8:
        in += save_records[0].runs[7].start;
        break;
    case 9:
        in += save_records[0].runs[8].start;
        break;
    }
    size = *in;
    in++;
    while (1) {
        if (pos >= size) {
            break;
        }
        n = (*in >> 10) & 0x3F;
        if (n == 0) {
            ((u8 *)&flat_run)[pos] = *in & 0xFF;
            pos++;
        } else {
            from = *in & 0x3FF;
            from = pos - from;
            for (i = 0; i < n; i++) {
                ((u8 *)&flat_run)[pos] = *(from + i + (u8 *)&flat_run);
                pos++;
            }
        }
        in++;
    }
    run = MemoryAddress(loaded_blocks[KEPT_RUN_BLOCK]);
    run->frame = 0;
    run->length = flat_run.frames;
    run->good = 1;
    run->course = course;
    run->character = flat_run.rider;
    run->board = flat_run.board;
    run->design = 0;
    for (n = 0; n < run->length; n++) {
        run->stick_x[n] = flat_run.input[n].stick_x;
        run->stick_y[n] = flat_run.input[n].stick_y;
        run->buttons[n] = flat_run.input[n].buttons;
    }
}
