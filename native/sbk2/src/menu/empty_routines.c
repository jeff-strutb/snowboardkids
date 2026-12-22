/* Three routines with nothing in them. */
#include "sbk2.h"

/*
 * @routine 800084D0 EmptyRoutine
 * WHAT IT DOES: Nothing. Nothing is known to reach it.
 * HOW: Returns.
 * Entry: nothing. Exit: nothing.
 */
void EmptyRoutine(void) {
}

/*
 * @routine 800084D8 EmptyResultFirst
 * WHAT IT DOES: Nothing; the scene that calls it does not look at the answer.
 * HOW: Returns 0.
 * Entry: nothing. Exit: 0.
 */
s32 EmptyResultFirst(void) {
    return 0;
}

/*
 * @routine 800084E0 EmptyResultSecond
 * WHAT IT DOES: Nothing; the scene that calls it does not look at the answer.
 * HOW: Returns 0.
 * Entry: nothing. Exit: 0.
 */
s32 EmptyResultSecond(void) {
    return 0;
}
