/* Which courses the story opens next. */
#include "sbk2.h"

/* what is saved */
typedef struct Progress {
    /* 0x00 */ u8 pad00[8];
    /* 0x08 */ s32 pad08;
    /* 0x0C */ s32 pad0C;
    /* 0x10 */ u8 course[16];      /* 0 closed, 1 won, 4 lost, 5 newly open */
    /* 0x20 */ u8 course_seen[16]; /* not 0: it may be chosen outside the story */
    /* 0x30 */ u8 board[18];       /* the boards owned, from 1 on, 0 for none */
    /* 0x42 */ u8 more_board[9];
    /* 0x4B */ u8 special_board[3];
    /* 0x4E */ u8 rider_open[3];
    /* 0x51 */ u8 pad51;
    /* 0x52 */ u8 pad52[8];
} Progress;
extern Progress *saved_game;

/* what Progress.course holds */
enum { COURSE_CLOSED = 0, COURSE_WON = 1, COURSE_LOST = 4, COURSE_OPEN = 5 };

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
        if (saved_game->course[i] == COURSE_CLOSED) {
            closed = i;
            break;
        }
    }
    if (i == 12) {
        return;
    }
    if (closed == 10) {
        for (j = 0; j < closed; j++) {
            if (saved_game->course[j] != COURSE_WON) {
                break;
            }
        }
        if (j == closed) {
            for (j = 12; j < 15; j++) {
                if (saved_game->course[j] != COURSE_WON) {
                    break;
                }
            }
            if (j == 15) {
                saved_game->course[closed] = COURSE_OPEN;
            }
        }
    } else if (closed == 4 || closed == 8) {
        for (j = 0; j < closed; j++) {
            if (saved_game->course[j] != COURSE_WON) {
                break;
            }
        }
        if (j == closed) {
            saved_game->course[closed] = COURSE_OPEN;
        }
    } else if (closed == 3 || closed == 7 || closed == 11) {
        if (saved_game->course[closed - 1] == COURSE_WON) {
            saved_game->course[closed] = COURSE_OPEN;
        }
    } else if (closed == 1 || closed == 2 || closed == 5 || closed == 6 || closed == 9) {
        if (saved_game->course[closed - 1] != COURSE_OPEN) {
            saved_game->course[closed] = COURSE_OPEN;
            if (closed == 1) {
                for (j = 12; j < 15; j++) {
                    saved_game->course[j] = COURSE_OPEN;
                }
            }
        }
    }
    for (i = 0; i < 15; i++) {
        if (saved_game->course[i] != COURSE_CLOSED) {
            saved_game->course_seen[i] = 1;
        }
    }
}
