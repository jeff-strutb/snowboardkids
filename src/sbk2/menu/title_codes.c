/* The two button codes of the title and what they open in the saved game. */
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
typedef struct Camera {
    /* 0x00 */ s32 pad00;
    /* 0x04 */ u8 pad04[0xD6];
    /* 0xDA */ u16 id;
    /* 0xDC */ u8 padDC[0xFC];
} Camera; /* 0x1D8 */
/* the title menu's own memory */
typedef struct TitleMenu {
    /* 0x000 */ Camera camera;
    /* 0x1D8 */ Camera front;
    /* 0x3B0 */ void *backdrop;
    /* 0x3B4 */ void *letters;
    /* 0x3B8 */ u16 timer;
    /* 0x3BA */ u8 pad3BA;
    /* 0x3BB */ u8 cursor;
    /* 0x3BC */ u8 line_count;
    /* 0x3BD */ u8 page;          /* 0 the modes, 1 new game or saved game */
    /* 0x3BE */ u8 pad3BE;
    /* 0x3BF */ u8 code_a;        /* how far each of the two button codes has come */
    /* 0x3C0 */ u8 code_b;
    /* 0x3C1 */ u8 music_wait;
    /* 0x3C2 */ u8 pad3C2[6];
} TitleMenu; /* 0x3C8 */

extern s32 pads_held[]; /* the buttons newly pressed */

enum { CODE_WRONG = 0xFF, CODE_DONE = 0xF0 };

/* buttons, as the pad gives them, and the stick */
enum {
    L_TRIG = 0x20, R_TRIG = 0x10, Z_TRIG = 0x2000, START = 0x1000, B_BUTTON = 0x4000, A_BUTTON = 0x8000,
    CROSS_UP = 0x800, CROSS_DOWN = 0x400, C_UP = 8,
    STICK_UP = 0x10000, STICK_RIGHT = 0x40000, STICK_LEFT = 0x80000
};

void ProgressOpenAll(void);
void ProgressOpenMost(void);
void SoundOnceFullLowEcho();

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
 * HOW: As TitleCodeShorter with ten steps: Z, B, C up, cross down, stick left, stick right, cross up, R, Z, A. The last lines set the wrong mark where it is set already.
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
    if (menu->code_b == CODE_WRONG) {
        menu->code_b = CODE_WRONG;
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
        saved_game->course[i] = 1;
        saved_game->course_seen[i] = 1;
    }
    for (i = 0; i < 9; i++) {
        saved_game->board[i] = i + 1;
        saved_game->board[9 + i] = i + 17;
        saved_game->more_board[i] = i + 9;
    }
    saved_game->special_board[0] = 13;
    saved_game->special_board[1] = 14;
    saved_game->special_board[2] = 15;
    saved_game->rider_open[0] = 1;
    saved_game->rider_open[1] = 1;
    saved_game->rider_open[2] = 1;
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
        saved_game->course[i] = 1;
        saved_game->course_seen[i] = 1;
    }
    saved_game->rider_open[0] = 1;
    saved_game->rider_open[1] = 1;
    saved_game->rider_open[2] = 0;
    for (i = 0; i < 9; i++) {
        saved_game->board[i] = i + 1;
    }
    saved_game->special_board[0] = 13;
    saved_game->special_board[1] = 15;
}
