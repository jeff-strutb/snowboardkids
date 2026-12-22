/* Asking the saved game what the player has reached. */
#include "sbk2.h"

enum { COURSE_LAST = 11, SPECIALS_OPEN = 6 };

/*
 * @routine 80037FE0 ProgressCourseWon
 * WHAT IT DOES: Says whether a course was won.
 * HOW: The saved game keeps a number for each.
 * Entry: the course. Exit: 1 or 0.
 */
u8 ProgressCourseWon(u8 course) {
    return saved_game->courses[course] == SAVED_WON;
}

/*
 * @routine 80038000 ProgressRiderOpen
 * WHAT IT DOES: Says whether a rider may be chosen.
 * HOW: The first six always may; the saved game keeps the other three.
 * Entry: the rider. Exit: not 0 when he may.
 */
u8 ProgressRiderOpen(u8 index) {
    if (index < SPECIALS_OPEN) {
        return 1;
    }
    if (index == 6) {
        return saved_game->specials[0];
    }
    if (index == 7) {
        return saved_game->specials[1];
    }
    return saved_game->specials[2];
}

/*
 * @routine 80038058 ProgressBoardOwned
 * WHAT IT DOES: Says whether the player has a board.
 * HOW: The saved game keeps a number for each.
 * Entry: the board. Exit: not 0 when he has.
 */
u8 ProgressBoardOwned(u8 board) {
    return saved_game->boards[board];
}

/*
 * @routine 80038070 ProgressStoryOver
 * WHAT IT DOES: Says whether the story is over.
 * HOW: It is when its last course was won.
 * Entry: nothing. Exit: 1 or 0.
 */
u8 ProgressStoryOver(void) {
    return saved_game->courses[COURSE_LAST] == SAVED_WON;
}
