/* What a won course opens: riders, and boards for the shop. */
#include "sbk2.h"

enum { NEW_BOARDS = 9, NEW_SPECIALS = 3 };
enum { TOLD_SPECIAL = 7 }; /* the race's result */

typedef struct {
    /* 0x00 */ u8 mark[8];
    /* 0x08 */ s32 checksum;
    /* 0x0C */ s32 money;
    /* 0x10 */ u8 courses[32];
    /* 0x30 */ u8 boards[18];
    /* 0x42 */ u8 new_boards[NEW_BOARDS];     /* in the order they were won, then 0 */
    /* 0x4B */ u8 new_specials[NEW_SPECIALS];
    /* 0x4E */ u8 specials[3];
} SaveData;

typedef struct {
    /* 0x00 */ u8 pad00[7];
    /* 0x07 */ u8 course;
    /* 0x08 */ u8 pad08[0x1B];
    /* 0x23 */ u8 prize; /* which board was won, to be told */
    /* 0x24 */ u8 gives_prize;
} GameSetup;

extern SaveData *saved_game;
extern GameSetup *session;

u8 RewardsAddBoard(u8 board);
void RewardsAddOther(u8 special);

/*
 * @routine 80038090 RewardsForCourse
 * WHAT IT DOES: Gives the player what the course he won opens.
 * HOW: Three courses open a rider each, one of them only with result 7. In a race that gives prizes nine
 *      courses open a board each, and one that is new is noted to be shown.
 * Entry: the race's result. Exit: nothing.
 */
void RewardsForCourse(s16 told) {
    if (session->course == 11) {
        saved_game->specials[0] = 1;
        RewardsAddOther(15);
    }
    if (session->course == 14) {
        saved_game->specials[1] = 1;
        RewardsAddOther(13);
    }
    if (session->course == 13) {
        if (told == TOLD_SPECIAL) {
            saved_game->specials[2] = 1;
            RewardsAddOther(14);
        }
    }
    if (session->gives_prize) {
        if (session->course == 1 && RewardsAddBoard(10)) {
            session->prize = 2;
        }
        if (session->course == 3 && RewardsAddBoard(11)) {
            session->prize = 3;
        }
        if (session->course == 9 && RewardsAddBoard(12)) {
            session->prize = 4;
        }
        if (session->course == 5 && RewardsAddBoard(14)) {
            session->prize = 6;
        }
        if (session->course == 8 && RewardsAddBoard(15)) {
            session->prize = 7;
        }
        if (session->course == 11 && RewardsAddBoard(16)) {
            session->prize = 8;
        }
        if (session->course == 0 && RewardsAddBoard(13)) {
            session->prize = 5;
        }
        if (session->course == 4 && RewardsAddBoard(9)) {
            session->prize = 1;
        }
        if (session->course == 7 && RewardsAddBoard(17)) {
            session->prize = 9;
        }
    }
}

/*
 * @routine 80038340 RewardsHasFirstBoards
 * WHAT IT DOES: Says whether the player has the first boards, all of them; nothing is known to reach it.
 * HOW: Looks for one that is missing.
 * Entry: how many boards. Exit: 1 or 0.
 */
s32 RewardsHasFirstBoards(s32 count) {
    s32 all;
    s32 i;

    all = TRUE;
    for (i = 0; i < count; i++) {
        if (saved_game->boards[i] == 0) {
            all = FALSE;
            break;
        }
    }
    return all;
}

/*
 * @routine 80038388 RewardsAddBoard
 * WHAT IT DOES: Adds a board to the ones the player has won.
 * HOW: Puts it in the first empty place, unless it is there already. When the list is full it still says
 *      the board is new.
 * Entry: the board. Exit: 1 when it was not there, else 0.
 */
u8 RewardsAddBoard(u8 board) {
    u8 added;
    s32 i;

    added = TRUE;
    for (i = 0; i < NEW_BOARDS; i++) {
        if (saved_game->new_boards[i] == 0) {
            saved_game->new_boards[i] = board;
            break;
        }
        if (saved_game->new_boards[i] == board) {
            added = FALSE;
            break;
        }
    }
    return added;
}

/*
 * @routine 800383D8 RewardsAddOther
 * WHAT IT DOES: Adds to the second list of what the player has won.
 * HOW: As RewardsAddBoard.
 * Entry: its number. Exit: nothing.
 */
void RewardsAddOther(u8 special) {
    s32 i;

    for (i = 0; i < NEW_SPECIALS; i++) {
        if (saved_game->new_specials[i] == 0) {
            saved_game->new_specials[i] = special;
            break;
        }
        if (saved_game->new_specials[i] == special) {
            break;
        }
    }
}
