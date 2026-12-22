/* The saved game as it is when a new one is begun. */
#include "sbk2.h"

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
        saved_game->courses[i] = 0;
        saved_game->battle_courses[i] = 0;
    }
    saved_game->courses[0] = SAVED_OPEN;
    for (i = 0; i < 3; i++) {
        saved_game->battle_courses[i] = SAVED_OPEN;
        saved_game->battle_courses[i + 4] = SAVED_OPEN;
    }
    for (i = 0; i < 18; i++) {
        saved_game->boards[i] = 0;
    }
    saved_game->boards[0] = 1;
    saved_game->boards[3] = 2;
    saved_game->boards[6] = 3;
    for (i = 0; i < SAVE_NEW_BOARDS; i++) {
        saved_game->new_boards[i] = 0;
    }
    for (i = 0; i < SAVE_NEW_SPECIALS; i++) {
        saved_game->new_specials[i] = 0;
    }
    saved_game->specials[0] = 0;
    saved_game->specials[1] = 0;
    saved_game->specials[2] = 0;
    saved_game->scene_due = 0;
    for (i = 0; i < 8; i++) {
        saved_game->pad52[i] = 0;
    }
}
