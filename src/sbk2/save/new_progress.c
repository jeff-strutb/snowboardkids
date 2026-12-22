/* The saved game as it is when a new one is begun. */
#include "sbk2.h"

/* what is saved */
typedef struct Progress {
    /* 0x00 */ u8 mark[8];
    /* 0x08 */ s32 checksum;
    /* 0x0C */ s32 money;
    /* 0x10 */ u8 course[16];      /* 0 closed, 1 won, 4 lost, 5 newly open */
    /* 0x20 */ u8 course_seen[16]; /* not 0: it may be chosen outside the story */
    /* 0x30 */ u8 board[18];       /* the boards owned, from 1 on, 0 for none */
    /* 0x42 */ u8 more_board[9];
    /* 0x4B */ u8 special_board[3];
    /* 0x4E */ u8 rider_open[3];
    /* 0x51 */ u8 ending_scene_due;
    /* 0x52 */ u8 cleared_rest[8];
} Progress;
extern Progress *saved_game;

/*
 * @routine 800161F4 ProgressNew
 * WHAT IT DOES: Makes a new game's progress.
 * HOW: Clears all of it, opens the first course for the story and six for the other modes, and gives the first board of each of the three kinds.
 * Entry: nothing. Exit: nothing.
 */
void ProgressNew(void) {
    s32 i;

    for (i = 0; i < 8; i++) {
        saved_game->mark[i] = 0;
    }
    saved_game->checksum = 0;
    saved_game->money = 0;
    for (i = 0; i < 16; i++) {
        saved_game->course[i] = 0;
        saved_game->course_seen[i] = 0;
    }
    saved_game->course[0] = 5;
    for (i = 0; i < 3; i++) {
        saved_game->course_seen[i] = 5;
        saved_game->course_seen[i + 4] = 5;
    }
    for (i = 0; i < 18; i++) {
        saved_game->board[i] = 0;
    }
    saved_game->board[0] = 1;
    saved_game->board[3] = 2;
    saved_game->board[6] = 3;
    for (i = 0; i < 9; i++) {
        saved_game->more_board[i] = 0;
    }
    for (i = 0; i < 3; i++) {
        saved_game->special_board[i] = 0;
    }
    saved_game->rider_open[0] = 0;
    saved_game->rider_open[1] = 0;
    saved_game->rider_open[2] = 0;
    saved_game->ending_scene_due = 0;
    for (i = 0; i < 8; i++) {
        saved_game->cleared_rest[i] = 0;
    }
}
