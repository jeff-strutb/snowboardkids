/* Which courses the story opens next. */
#include "sbk2.h"

/*
 * @routine 80015254 CourseOpenNext
 * WHAT IT DOES: Opens the courses that the races won so far have earned.
 * HOW: Finds the first closed one of twelve. The first of each group of four needs all before it won, the last of a group the one before it won,
 *      the others only that the one before has been run. Course 1 brings the three extra ones with it, and course 10 needs those too.
 *      What is open is then marked as one that may be chosen outside the story.
 * Entry: nothing. Exit: nothing.
 */
void CourseOpenNext(void) {
    u8 closed;
    s32 i;
    s32 j;

    for (i = 0; i < 12; i++) {
        if (saved_game->courses[i] == SAVED_CLOSED) {
            closed = i;
            break;
        }
    }
    if (i == 12) {
        return;
    }
    if (closed == 10) {
        for (j = 0; j < closed; j++) {
            if (saved_game->courses[j] != SAVED_WON) {
                break;
            }
        }
        if (j == closed) {
            for (j = 12; j < 15; j++) {
                if (saved_game->courses[j] != SAVED_WON) {
                    break;
                }
            }
            if (j == 15) {
                saved_game->courses[closed] = SAVED_OPEN;
            }
        }
    } else if (closed == 4 || closed == 8) {
        for (j = 0; j < closed; j++) {
            if (saved_game->courses[j] != SAVED_WON) {
                break;
            }
        }
        if (j == closed) {
            saved_game->courses[closed] = SAVED_OPEN;
        }
    } else if (closed == 3 || closed == 7 || closed == 11) {
        if (saved_game->courses[closed - 1] == SAVED_WON) {
            saved_game->courses[closed] = SAVED_OPEN;
        }
    } else if (closed == 1 || closed == 2 || closed == 5 || closed == 6 || closed == 9) {
        if (saved_game->courses[closed - 1] != SAVED_OPEN) {
            saved_game->courses[closed] = SAVED_OPEN;
            if (closed == 1) {
                for (j = 12; j < 15; j++) {
                    saved_game->courses[j] = SAVED_OPEN;
                }
            }
        }
    }
    for (i = 0; i < 15; i++) {
        if (saved_game->courses[i] != SAVED_CLOSED) {
            saved_game->battle_courses[i] = 1;
        }
    }
}
