/* The two button codes of the title and what they open in the saved game. */
#include "sbk2.h"
#include "menu.h"

extern s32 pads_held[]; /* the buttons that are down */

enum { CODE_WRONG = 0xFF, CODE_DONE = 0xF0 };

/* buttons, as the pad gives them, and the stick */
enum {
    L_TRIG = 0x20, R_TRIG = 0x10, Z_TRIG = 0x2000, START = 0x1000, B_BUTTON = 0x4000, A_BUTTON = 0x8000,
    CROSS_UP = 0x800, CROSS_DOWN = 0x400, C_UP = 8,
    STICK_UP = 0x10000, STICK_RIGHT = 0x40000, STICK_LEFT = 0x80000
};

/*
 * @routine 80015CA4 TitleCodeShorter
 * WHAT IT DOES: Follows the code that opens every course and most boards.
 * HOW: One step for each right button, in order: R, cross down, L, stick up, START. A wrong one ends it until the title is made again.
 * Entry: nothing. Exit: nothing.
 */
void TitleCodeShorter(void) {
    TitleMenu *menu = SceneMemory();

    switch (menu->code_a) {
    case 0:
        if (pads_held[0] == R_TRIG) {
            menu->code_a++;
        }
        break;
    case 1:
        if (pads_held[0] != R_TRIG && pads_held[0] != 0) {
            if (pads_held[0] == CROSS_DOWN) {
                menu->code_a++;
            } else {
                menu->code_a = CODE_WRONG;
            }
        }
        break;
    case 2:
        if (pads_held[0] != CROSS_DOWN && pads_held[0] != 0) {
            if (pads_held[0] == L_TRIG) {
                menu->code_a++;
            } else {
                menu->code_a = CODE_WRONG;
            }
        }
        break;
    case 3:
        if (pads_held[0] != L_TRIG && pads_held[0] != 0) {
            if (pads_held[0] == STICK_UP) {
                menu->code_a++;
            } else {
                menu->code_a = CODE_WRONG;
            }
        }
        break;
    case 4:
        if (pads_held[0] != STICK_UP && pads_held[0] != 0) {
            if (pads_held[0] == START) {
                ProgressOpenMost();
                SoundOnceFullLowEcho(0xDC);
                SoundOnceFullLowEcho(0xDC);
                menu->code_a = CODE_DONE;
            } else {
                menu->code_a = CODE_WRONG;
            }
        }
        break;
    }
}

/*
 * @routine 80015DF4 TitleCodeLonger
 * WHAT IT DOES: Follows the code that opens everything.
 * HOW: As TitleCodeShorter with ten steps: Z, B, C up, cross down, stick left, stick right, cross up, R, Z, A.
 * Entry: nothing. Exit: nothing.
 */
void TitleCodeLonger(void) {
    TitleMenu *menu = SceneMemory();

    switch (menu->code_b) {
    case 0:
        if (pads_held[0] == Z_TRIG) {
            menu->code_b++;
        }
        break;
    case 1:
        if (pads_held[0] != Z_TRIG && pads_held[0] != 0) {
            if (pads_held[0] == B_BUTTON) {
                menu->code_b++;
            } else {
                menu->code_b = CODE_WRONG;
            }
        }
        break;
    case 2:
        if (pads_held[0] != B_BUTTON && pads_held[0] != 0) {
            if (pads_held[0] == C_UP) {
                menu->code_b++;
            } else {
                menu->code_b = CODE_WRONG;
            }
        }
        break;
    case 3:
        if (pads_held[0] != C_UP && pads_held[0] != 0) {
            if (pads_held[0] == CROSS_DOWN) {
                menu->code_b++;
            } else {
                menu->code_b = CODE_WRONG;
            }
        }
        break;
    case 4:
        if (pads_held[0] != CROSS_DOWN && pads_held[0] != 0) {
            if (pads_held[0] == STICK_LEFT) {
                menu->code_b++;
            } else {
                menu->code_b = CODE_WRONG;
            }
        }
        break;
    case 5:
        if (pads_held[0] != STICK_LEFT && pads_held[0] != 0) {
            if (pads_held[0] == STICK_RIGHT) {
                menu->code_b++;
            } else {
                menu->code_b = CODE_WRONG;
            }
        }
        break;
    case 6:
        if (pads_held[0] != STICK_RIGHT && pads_held[0] != 0) {
            if (pads_held[0] == CROSS_UP) {
                menu->code_b++;
            } else {
                menu->code_b = CODE_WRONG;
            }
        }
        break;
    case 7:
        if (pads_held[0] != CROSS_UP && pads_held[0] != 0) {
            if (pads_held[0] == R_TRIG) {
                menu->code_b++;
            } else {
                menu->code_b = CODE_WRONG;
            }
        }
        break;
    case 8:
        if (pads_held[0] != R_TRIG && pads_held[0] != 0) {
            if (pads_held[0] == Z_TRIG) {
                menu->code_b++;
            } else {
                menu->code_b = CODE_WRONG;
            }
        }
        break;
    case 9:
        if (pads_held[0] != Z_TRIG && pads_held[0] != 0) {
            if (pads_held[0] == A_BUTTON) {
                ProgressOpenAll();
                SoundOnceFullLowEcho(0x110);
                SoundOnceFullLowEcho(0x110);
                SoundOnceFullLowEcho(0x110);
                SoundOnceFullLowEcho(0x110);
                menu->code_b = CODE_DONE;
            } else {
                menu->code_b = CODE_WRONG;
            }
        }
        break;
    }
}

/*
 * @routine 80016070 ProgressOpenAll
 * WHAT IT DOES: Opens everything in the saved game: all courses, boards and riders.
 * HOW: Marks every course as won and seen and writes in all board numbers.
 * Entry: nothing. Exit: nothing.
 */
void ProgressOpenAll(void) {
    s32 i;

    for (i = 0; i < 16; i++) {
        saved_game->courses[i] = SAVED_WON;
        saved_game->battle_courses[i] = 1;
    }
    for (i = 0; i < 9; i++) {
        saved_game->boards[i] = i + 1;
        saved_game->boards[9 + i] = i + 17;
        saved_game->new_boards[i] = i + 9;
    }
    saved_game->new_specials[0] = 13;
    saved_game->new_specials[1] = 14;
    saved_game->new_specials[2] = 15;
    saved_game->specials[0] = 1;
    saved_game->specials[1] = 1;
    saved_game->specials[2] = 1;
}

/*
 * @routine 80016150 ProgressOpenMost
 * WHAT IT DOES: Opens all courses, two of the hidden riders and part of the boards in the saved game.
 * HOW: As ProgressOpenAll with less.
 * Entry: nothing. Exit: nothing.
 */
void ProgressOpenMost(void) {
    s32 i;

    for (i = 0; i < 16; i++) {
        saved_game->courses[i] = SAVED_WON;
        saved_game->battle_courses[i] = 1;
    }
    saved_game->specials[0] = 1;
    saved_game->specials[1] = 1;
    saved_game->specials[2] = 0;
    for (i = 0; i < 9; i++) {
        saved_game->boards[i] = i + 1;
    }
    saved_game->new_specials[0] = 13;
    saved_game->new_specials[1] = 15;
}
