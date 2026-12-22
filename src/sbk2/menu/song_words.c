/* The file with the words of the ending's song: when each line comes and how
 * its letters are timed. */
#include "sbk2.h"

/* A line of the song. Places are counted from the start of the file. */
typedef struct SongLine {
    /* 0x0 */ s16 frame;
    /* 0x2 */ s16 length;
    /* 0x4 */ s32 times;   /* -1: none */
} SongLine;

typedef struct SongWords {
    /* 0x0 */ s32 lines;
    /* 0x4 */ s32 count;
} SongWords;

/*
 * @routine 850B0DC0 SongWordsCount
 * WHAT IT DOES: Tells how many lines the song has.
 * HOW: Reads the number the file's second word points to.
 * Entry: the file. Exit: how many.
 */
s32 SongWordsCount(SongWords *words) {
    return *(s32 *)(words->count + (s32)words);
}

/*
 * @routine 850B0DD0 SongWordsFrame
 * WHAT IT DOES: Tells at which frame a line of the song comes.
 * HOW: Reads it from the line's entry.
 * Entry: the file, the line. Exit: the frame, or -1 when there is no such line.
 */
s16 SongWordsFrame(SongWords *words, s32 line) {
    SongLine *entry;
    s32 frame;

    if (line >= SongWordsCount(words)) {
        frame = -1;
    } else {
        entry = (SongLine *)(words->lines + (s32)words) + line;
        frame = entry->frame;
    }
    return frame;
}

/*
 * @routine 850B0E24 SongWordsTimes
 * WHAT IT DOES: Finds how long each letter of a line of the song takes.
 * HOW: Turns the place in the line's entry into an address.
 * Entry: the file, the line. Exit: the times, or NULL when there is no such line or it has none.
 */
u8 *SongWordsTimes(SongWords *words, s32 line) {
    SongLine *entry;
    s32 times;

    if (line < SongWordsCount(words)) {
        entry = (SongLine *)(words->lines + (s32)words) + line;
        times = entry->times;
        if (times != -1) {
            return (u8 *)(times + (s32)words);
        }
    }
    return NULL;
}

/*
 * @routine 850B0E80 SongWordsLength
 * WHAT IT DOES: Tells how many times a line of the song has.
 * HOW: Reads it from the line's entry.
 * Entry: the file, the line. Exit: how many, or -1 when there is no such line.
 */
s16 SongWordsLength(SongWords *words, s32 line) {
    SongLine *entry;
    s32 length;

    if (line >= SongWordsCount(words)) {
        length = -1;
    } else {
        entry = (SongLine *)(words->lines + (s32)words) + line;
        length = entry->length;
    }
    return length;
}
