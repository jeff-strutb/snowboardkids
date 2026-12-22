/* save.h: what is saved of the game, and what it carries from screen to screen. The
 * two records are taken by FrontFlowStart and stay for good. */
#ifndef SAVE_H
#define SAVE_H
#include "types.h"

#define SAVE_SLOTS 3
#define SAVE_NEW_BOARDS 9
#define SAVE_NEW_SPECIALS 3

/* a course in the saved game */
enum { SAVED_CLOSED = 0, SAVED_WON = 1, SAVED_LOST = 4, SAVED_OPEN = 5 };

/* A saved game. Its numbers are the host's here; on the cartridge's memory they lie high
 * byte first (save/eeprom.c). The checksum is the sum of the first 0x58 bytes, taken while
 * it is 0 itself, which comes to the same in either order. */
typedef struct SaveData {
    /* 0x00 */ u8 mark[8];                  /* "SNOW2EEP"; all 0: no game is being played */
    /* 0x08 */ s32 checksum;
    /* 0x0C */ s32 money;
    /* 0x10 */ u8 courses[16];              /* the story: SAVED_ above */
    /* 0x20 */ u8 battle_courses[16];       /* not 0: it may be chosen outside the story */
    /* 0x30 */ u8 boards[18];               /* the design each board has, from 1 on, 0 for one that is not owned */
    /* 0x42 */ u8 new_boards[SAVE_NEW_BOARDS];      /* the boards won, in that order, then 0 */
    /* 0x4B */ u8 new_specials[SAVE_NEW_SPECIALS];  /* the special boards won, in the same way */
    /* 0x4E */ u8 specials[3];              /* the riders 6, 7 and 8: not 0 when they may be chosen */
    /* 0x51 */ u8 scene_due;                /* the scene after the ending is still to be shown in the town */
    /* 0x52 */ u8 pad52[10];
} SaveData; /* 0x5C, of which the first 0x58 bytes are written */

/* what is played (GameInfo.mode) */
enum {
    PLAY_STORY = 0,
    PLAY_BATTLE = 1,
    PLAY_DEMO = 2,
    PLAY_FIRST_DEMO = 3,
    PLAY_NET = 0xFD,            /* a game over the network; its races are PLAY_BATTLE */
    PLAY_OPTIONS = 0xFE,        /* the title's: back from the options, whose line it marks again */
    PLAY_HIDDEN_LINE = 0xFF     /* the title's fourth line, which is never shown */
};

/* What the menus chose and the race reads. */
typedef struct GameInfo {
    /* 0x00 */ s32 money;
    /* 0x04 */ u8 mode;                     /* PLAY_ above */
    /* 0x05 */ u8 demo;                     /* which demo is next; its high bits ask for one of the first kind */
    /* 0x06 */ u8 pad06;
    /* 0x07 */ u8 course;
    /* 0x08 */ u8 players;
    /* 0x09 */ u8 riders[4];                /* one for each player, as the four that follow */
    /* 0x0D */ u8 boards[4];
    /* 0x11 */ u8 board_levels[4];          /* the design of the board */
    /* 0x15 */ u8 colors[4];                /* how the rider is dressed; 0 when the rider changes */
    /* 0x19 */ u8 laps;
    /* 0x1A */ u8 wins[4];                  /* races won in a row of them */
    /* 0x1E */ u8 slot;                     /* the saved game that is played */
    /* 0x1F */ u8 no_coins;                 /* the options */
    /* 0x20 */ u8 no_shops;
    /* 0x21 */ u8 choose_laps;
    /* 0x22 */ u8 chosen_laps;
    /* 0x23 */ u8 scene;                    /* a scene to be shown after the race, 0 for none: which board was won */
    /* 0x24 */ u8 again;                    /* the story was over and is played again: no coins, and courses give boards */
    /* 0x25 */ u8 story_over;               /* the ending was just seen: the choice of a slot is to keep it */
} GameInfo; /* 0x28 */

extern SaveData *saved_game;                /* the game being played */
extern GameInfo *session;

#endif
