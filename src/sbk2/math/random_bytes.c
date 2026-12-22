/* The race's random numbers: one table of bytes with two places in it, so that
 * what only looks good does not disturb what decides the race. */
#include "sbk2.h"

extern u8 random_table[]; /* the numbers 0 to 255 in disorder */
extern s32 random_place;
extern s32 random_place_second;

/*
 * @routine 810AFF30 RandomRestart
 * WHAT IT DOES: Starts both rows of random numbers over.
 * HOW: Sets both places to the table's start.
 * Entry: nothing. Exit: nothing.
 */
void RandomRestart(void) {
    random_place = 0;
    random_place_second = 0;
}

/*
 * @routine 810AFF44 RandomNext
 * WHAT IT DOES: Draws a random number from the first row.
 * HOW: Steps to the table's next byte, round and round.
 * Entry: nothing. Exit: 0 to 255.
 */
u8 RandomNext(void) {
    random_place = (random_place + 1) & 0xFF;
    return random_table[random_place];
}

/*
 * @routine 810AFF6C RandomNextSecond
 * WHAT IT DOES: Draws a random number from the second row.
 * HOW: As RandomNext, with its own place in the table.
 * Entry: nothing. Exit: 0 to 255.
 */
u8 RandomNextSecond(void) {
    random_place_second = (random_place_second + 1) & 0xFF;
    return random_table[random_place_second];
}

/*
 * @routine 810AFF94 RandomAt
 * WHAT IT DOES: Looks a random number up without moving on.
 * HOW: Reads the table.
 * Entry: the place in the table. Exit: 0 to 255.
 */
u8 RandomAt(u8 at) {
    return random_table[at];
}
