/* The file with the words of the ending's song: when each line comes and how
 * its letters are timed. */
#include "sbk2.h"

/*
 * @routine 850B0DC0 SongWordsCount
 * WHAT IT DOES: Tells how many lines the song has.
 * HOW: The file says it.
 * Entry: the file. Exit: how many.
 */
s32 SongWordsCount(const SongWordsFile *words) {
    return words->count;
}

/*
 * @routine 850B0DD0 SongWordsFrame
 * WHAT IT DOES: Tells at which frame a line of the song comes.
 * HOW: Reads it from the line's entry.
 * Entry: the file, the line. Exit: the frame, or -1 when there is no such line.
 */
s16 SongWordsFrame(const SongWordsFile *words, s32 line) {
    if (line >= SongWordsCount(words)) {
        return -1;
    }
    return words->lines[line].frame;
}

/*
 * @routine 850B0E24 SongWordsTimes
 * WHAT IT DOES: Finds how long each letter of a line of the song takes.
 * HOW: The line's entry points at them.
 * Entry: the file, the line. Exit: the times, or NULL when there is no such line or it has none.
 */
const u8 *SongWordsTimes(const SongWordsFile *words, s32 line) {
    if (line >= SongWordsCount(words)) {
        return NULL;
    }
    return words->lines[line].times;
}

/*
 * @routine 850B0E80 SongWordsLength
 * WHAT IT DOES: Tells how many times a line of the song has.
 * HOW: Reads it from the line's entry.
 * Entry: the file, the line. Exit: how many, or -1 when there is no such line.
 */
s16 SongWordsLength(const SongWordsFile *words, s32 line) {
    if (line >= SongWordsCount(words)) {
        return -1;
    }
    return words->lines[line].length;
}
