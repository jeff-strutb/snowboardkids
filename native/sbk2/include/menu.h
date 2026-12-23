/* menu.h: the memory of the menus' scenes that more than one file uses, and the tasks that
 * one file makes and another runs. Offsets are the console's. */
#ifndef MENU_H
#define MENU_H
#include "types.h"
#include "tick.h"
#include "draw.h"
#include "save.h"
#include "actor.h"
#include "files.h"

enum { MENU_PLAYERS = 4 };

/* How bright a thing that blinks in 32 steps is in this tick: down by 8 in each step of the first
 * half, up again in the second; the first of two ticks goes half the way. bright is what it was,
 * step the blink's, 0 before it begins, when it is 0xFF. */
static inline s16 MenuBlink(s16 bright, u8 step) {
    s16 next = step < 17 ? 0xFF - step * 8 : step * 8 - 1;

    return TickLast() ? next : (bright + next) / 2;
}

/* ---- the title ------------------------------------------------------------------- */

typedef struct TitleMenu {
    /* 0x000 */ View camera;
    /* 0x1D8 */ View front;
    /* 0x3B0 */ const SpriteSheet *backdrop;
    /* 0x3B4 */ const SpriteSheet *letters;
    /* 0x3B8 */ u16 timer;
    /* 0x3BB */ u8 cursor;
    /* 0x3BC */ u8 line_count;
    /* 0x3BD */ u8 page;                    /* 0 the modes, 1 new game or saved game */
    /* 0x3BE */ u8 unk3BE;                  /* set to 0, not read */
    /* 0x3BF */ u8 code_a;                  /* how far each of the two button codes has come */
    /* 0x3C0 */ u8 code_b;
    /* 0x3C1 */ u8 music_wait;
} TitleMenu; /* 0x3C8 */

/* A rider who stands on the title, a task; title_menu.c gives who. */
typedef struct TitleRider {
    /* 0x00 */ Actor *model;
    /* 0x04 */ Xform place;
    /* 0x24 */ s32 rise;                    /* how fast he leaves the screen */
    /* 0x28 */ const u16 *step;             /* the next motion of the row he goes through */
    /* 0x2C */ u16 motion;
    /* 0x2E */ u8 row;
    /* 0x2F */ u8 who;
    /* 0x30 */ u8 unk30;
    /* 0x31 */ u8 wait;
    /* 0x32 */ u8 phase;
} TitleRider;

/* ---- the options ------------------------------------------------------------------ */

/* the menus whose lines are drawn larger where they are touched (menu_room.c) */
enum { MENU_NONE, MENU_TITLE, MENU_TITLE_FOUR, MENU_RIGHTS, MENU_QUESTION, MENU_OPTIONS, MENU_NET, MENU_PAUSE, MENU_RACE_PAUSE, MENU_ROOMS, MENU_PIECES = 5 };

enum { PAUSE_VIEW = 16 };         /* the number of the pause menu's view: nothing else has it */
enum { OPTION_ROWS = 4, OPTION_CONTROLS = 4, OPTION_ROWS_SHOWN = 5 };  /* the row of the controls is not the cartridge's */
typedef struct OptionsScene {
    /* 0x000 */ View view;
    /* 0x1D8 */ const SpriteSheet *sheet;
    /* 0x1DC */ const SpriteSheet *letters;
    /* 0x1E0 */ u16 timer;
    /* 0x1E2 */ u16 state;
    /* 0x1E4 */ u8 blink[OPTION_ROWS];
    /* 0x1E8 */ u8 glow[OPTION_ROWS];
    /* 0x1EC */ u8 row;
    u8 controls_blink;                      /* the same for the row of the controls */
    u8 controls_glow;
} OptionsScene; /* 0x1F0 */

/* ---- how many play ----------------------------------------------------------------- */

typedef struct CountScene {
    /* 0x000 */ View view;
    /* 0x1D8 */ const void *files[2];       /* the backdrop and the sheet */
    /* 0x1E0 */ u16 timer;                  /* the marks blink by it */
    /* 0x1E2 */ u16 count;                  /* one less than the players */
    /* 0x1E4 */ u8 pads;
    /* 0x1E5 */ u8 leaving;
    /* 0x1E6 */ u8 state;
} CountScene; /* 0x1E8 */

/* One of the numbers, a task; player_count_scene.c gives number. */
typedef struct CountNumber {
    /* 0x00 */ ScaledSprite halves[2];
    /* 0x28 */ u8 frame;
    /* 0x29 */ u8 timer;
    /* 0x2A */ u8 pointed_last;
    /* 0x2B */ u8 number;
    /* 0x2C */ u8 step;
    /* 0x2D */ u8 wait;
    s16 fall;                               /* how far it drops in a step: more in a window that is higher */
} CountNumber;

/* ---- the saved games ----------------------------------------------------------------- */

typedef struct SaveSlots {
    /* 0x000 */ View views[5];              /* the backdrop, a panel for each slot, the new game's */
    /* 0x938 */ SaveData slots[SAVE_SLOTS + 1]; /* the last: what stood in the slot that is written */
    /* 0xAA8 */ const void *files[5];
    /* 0xABC */ s16 slide;
    /* 0xABE */ s16 name_x;                 /* where the window with the words lies */
    /* 0xAC0 */ s16 name_y;
    /* 0xAC2 */ s16 name_rest;              /* where its lines stand while a question is up */
    /* 0xAC4 */ u16 timer;                  /* also the slot being read */
    /* 0xAC6 */ u16 state;
    /* 0xAC8 */ u8 slot;                    /* the one the cursor is on */
    /* 0xAC9 */ u8 saving;                  /* a game is being played already */
    /* 0xACA */ u8 written;                 /* 1 well, 2 not */
    /* 0xACB */ u8 message;
    /* 0xACC */ u8 used_count;
    /* 0xACD */ u8 tries;                   /* from 98 on what went wrong (SLOTS_ below) */
    /* 0xACE */ u8 used[SAVE_SLOTS + 1];    /* the last: of what stood in the slot that is written */
    /* 0xAD2 */ u8 target;
    /* 0xAD3 */ u8 window_size;             /* the question window's columns */
    /* 0xAD4 */ u8 window_step;             /* and its rows so far */
    /* 0xAD5 */ u8 window;                  /* which one is open */
    /* 0xAD6 */ u8 choice;                  /* the line the pointer is on */
    /* 0xAD7 */ u8 kept_slot;
    /* 0xAD8 */ u8 wait;
    u16 acted;                           /* the state this step began with: what moves in it goes on in its other tick */
    s16 shift[SAVE_SLOTS + 1];           /* how far each panel's things stand from their places, in a window wider than 4:3 */
} SaveSlots; /* 0xAE0 */

/* SaveSlots.tries, when it is not a count */
enum { SLOTS_SAVE_FAILED = 98, SLOTS_READ_FAILED = 99 };

/* SaveSlots.state */
enum {
    SLOTS_SLIDE_IN = 0,
    SLOTS_CHOOSE = 1,
    SLOTS_CHOSEN = 2,
    SLOTS_ASK = 3,
    SLOTS_NAME_START = 5,
    SLOTS_NAME_RISE = 6,
    SLOTS_NAME_WAIT = 7,
    SLOTS_NAME_SHOW = 8,
    SLOTS_NAME_TAKEN = 9,
    SLOTS_NAME_BACK = 10,
    SLOTS_NAME_AGAIN = 11,
    SLOTS_LEAVE = 12,
    SLOTS_WRITE = 20,
    SLOTS_WRITING = 21,
    SLOTS_WRITTEN = 22,
    SLOTS_GO_ON = 23,
    SLOTS_COPY = 24,
    SLOTS_READ = 40,
    SLOTS_READING = 41,
    SLOTS_WINDOW_OPEN = 50,              /* from here on a window is up */
    SLOTS_WINDOW = 51,
    SLOTS_WINDOW_CHOSEN = 52,
    SLOTS_WINDOW_NOTE = 53,
    SLOTS_NO_MEMORY = 54,                /* there is nothing to save in: the screen stays as it is */
    SLOTS_WINDOW_SHUT = 55,
    SLOTS_WINDOW_DONE = 56,
    SLOTS_CONFIRM = 60
};

/* The tasks save_slots.c makes; it gives slot, or right. */

/* The slot's number, drawn in thirteen pieces. */
typedef struct SlotLabel {
    /* 0x00 */ LitSprite pieces[13];
    /* 0xD0 */ u8 slot;
} SlotLabel;

/* A row's course marks, or its line of text. */
typedef struct SlotRow {
    /* 0x00 */ const SpriteSheet *sheet;
    /* 0x04 */ LitSprite *marks;
    /* 0x08 */ Letters line;
    /* 0x1C */ u8 slot;
    /* 0x1D */ u8 blink;
    /* 0x1E */ u8 used;
} SlotRow;

/* A row's course numbers: nine in small letters, six as pictures. */
typedef struct SlotNumbers {
    /* 0x00 */ LitSprite wide[6];
    /* 0x60 */ Label numbers[9];
    /* 0xCC */ char digits[9][4];
    /* 0xF0 */ u8 slot;
} SlotNumbers;

typedef struct SlotArrows {
    /* 0x00 */ Sprite arrows[4];
    /* 0x48 */ u8 right;                    /* on the right side, else on the left */
    /* 0x49 */ u8 wait;
} SlotArrows;

/* ---- the choice of a rider in the versus game (rider_choice.c) --------------------------- */

enum { CHOICE_RIDERS = 9 };
typedef struct RiderChoice {
    /* 0x000 */ View camera[3];
    /* 0x588 */ const void *files[2];
    /* 0x590 */ u16 quit;
    /* 0x592 */ u16 at[MENU_PLAYERS];       /* where each player's cursor is */
    /* 0x59A */ u8 state[MENU_PLAYERS];
    /* 0x59E */ u8 unk59E[MENU_PLAYERS];    /* set to 0, not read */
    /* 0x5A2 */ u8 same[MENU_PLAYERS];      /* a player's turn among those at the same rider, from 1 */
    /* 0x5A6 */ u8 was[MENU_PLAYERS];       /* the riders before the choice */
    /* 0x5AA */ s8 open[CHOICE_RIDERS];     /* -1 for those not yet earned */
    /* 0x5B3 */ u8 loading;
    /* 0x5B4 */ u8 wait[MENU_PLAYERS];
    /* 0x5B8 */ u8 said[CHOICE_RIDERS];     /* the rider has called out */
    /* 0x5C1 */ u8 blink[MENU_PLAYERS];
} RiderChoice; /* 0x5C8 */

/* A rider standing there to be chosen, a task; rider_choice.c gives character. */
typedef struct CharacterModel {
    /* 0x00 */ Actor *model;
    /* 0x04 */ Xform place;
    /* 0x24 */ u16 character;
    /* 0x26 */ s16 motion;
    /* 0x28 */ u8 kind;
    /* 0x29 */ u8 repeats;
} CharacterModel;

/* ---- the choice of a board, a colour and a rider before a race (rider_select.c) ---------- */

enum { BOARD_QUALITIES = 3, SELECT_ENTRIES = 3 };
typedef struct RiderSelect {
    /* 0x0000 */ View riders[MENU_PLAYERS];
    /* 0x0760 */ View signs[MENU_PLAYERS];
    /* 0x0EC0 */ View grounds[MENU_PLAYERS];
    /* 0x1620 */ View whole;
    /* 0x17F8 */ Xform turned[MENU_PLAYERS];    /* where a player's models stand */
    /* 0x1878 */ const void *files[2];
    /* 0x1880 */ u16 turn[MENU_PLAYERS];        /* a rider's */
    /* 0x1888 */ u16 spin[MENU_PLAYERS];        /* a board's */
    /* 0x1898 */ u16 state[MENU_PLAYERS];
    /* 0x18A0 */ u16 timer[MENU_PLAYERS];
    /* 0x18A8 */ u8 rider[MENU_PLAYERS];
    /* 0x18AC */ u8 old_rider[MENU_PLAYERS];
    /* 0x18B0 */ u8 board[MENU_PLAYERS];        /* counted within the rider's three */
    /* 0x18B4 */ u8 old_board[MENU_PLAYERS];
    /* 0x18B8 */ s8 color[MENU_PLAYERS];
    /* 0x18BC */ s8 old_color[MENU_PLAYERS];
    /* 0x18C0 */ u8 direction[MENU_PLAYERS];    /* the side the new model comes in from */
    /* 0x18C4 */ u8 arrived[MENU_PLAYERS];      /* how many of the two moving models have stopped */
    /* 0x18C8 */ u8 flash[MENU_PLAYERS];        /* how a player's window is lit: 0 fully, 1 dim, else flat */
    /* 0x18CC */ u8 entries;                    /* the menu's: colour (not alone), ready, rider */
    /* 0x18CD */ u8 has_extra;
    /* 0x18CE */ s8 pick[MENU_PLAYERS];         /* counted among the boards the player has */
    /* 0x18D2 */ u8 menu[MENU_PLAYERS];
    /* 0x18D6 */ u8 old_menu[MENU_PLAYERS];
    s16 moved_x[MENU_PLAYERS];                  /* how far the flat views' middles are moved to stay with the riders' */
    s16 moved_y[MENU_PLAYERS];
    s16 step[MENU_PLAYERS];                     /* how far a menu's wheel turns in this step */
    u8 turning;                                 /* how many of the players' menus and boards do */
    u8 board_only;                              /* opened for a board alone, from the network game's lobby: his place there, from 1 */
} RiderSelect; /* 0x18E0 */
void RiderSelectMenuPut(RiderSelect *scene, s32 entry);

/* The tasks rider_select.c makes; it gives player. */
typedef struct ShownRider {
    /* 0x00 */ Actor *model;
    /* 0x04 */ Xform place;
    /* 0x24 */ s32 start_x;                 /* where its slide begins, or ends for one that leaves */
    /* 0x28 */ u8 player;
    s32 step;                               /* how far it slides in a step */
    u16 turn;                               /* the player's turn it was last drawn with */
    u8 jumps;                               /* it is about to stand elsewhere at once */
} ShownRider;

typedef struct ShownBoard {
    /* 0x00 */ Model part;
    /* 0x3C */ Xform tilt;
    /* 0x5C */ Xform place;
    /* 0x7C */ Xform stage;
    /* 0x9C */ s32 start_x;                 /* where its slide begins, or ends for one that leaves */
    /* 0xA0 */ u8 shade;
    /* 0xA1 */ u8 player;
    /* 0xA2 */ u8 board;
    s32 step;                               /* how far it slides in a step */
    u16 turn;                               /* the player's turn it was last drawn with */
    u16 angle;                              /* and its own */
} ShownBoard;

typedef struct QualityMarks {
    /* 0x00 */ Sprite marks[BOARD_QUALITIES];
    /* 0x24 */ u8 player;
} QualityMarks;

typedef struct QualityBars {
    /* 0x00 */ PartSprite bars[4];
    /* 0x50 */ u8 shown;
    /* 0x51 */ u8 wait;
    /* 0x52 */ u8 player;
    /* 0x53 */ u8 delay;
    u8 growth[BOARD_QUALITIES];             /* how much longer each gets in this step */
} QualityBars;

typedef struct QualityNumbers {
    /* 0x00 */ Sprite digits[BOARD_QUALITIES * 2];  /* for one player */
    /* 0x48 */ Label lines[BOARD_QUALITIES];        /* for more */
    /* 0x6C */ char text[BOARD_QUALITIES][3];
    /* 0x75 */ u8 player;
} QualityNumbers;

typedef struct EntryList {
    /* 0x00 */ LitSprite entries[SELECT_ENTRIES];
    /* 0x30 */ u8 blink[SELECT_ENTRIES];
    /* 0x33 */ u8 count;
    /* 0x34 */ u8 player;
} EntryList;

typedef struct HelpWindow {
    /* 0x00 */ Sprite parts[3];
    /* 0x24 */ u8 player;
    s16 higher;                             /* how much higher it waits in a window that is higher */
} HelpWindow;

/* ---- the choice of a course ------------------------------------------------------------- */

typedef struct CourseSelect {
    /* 0x000 */ View views[6];              /* the room, the signs, the course, its sky, the page, the text */
    /* 0xB10 */ const void *files[5];
    /* 0xB24 */ s32 load_started;
    /* 0xB28 */ u16 timer;
    /* 0xB2A */ u16 unkB2A;                 /* set to 0, not read */
    /* 0xB2C */ s8 cursor;
    /* 0xB2D */ u8 leaving;
    /* 0xB2E */ u8 shown;                   /* how far the course under the cursor is on its way */
    /* 0xB2F */ u8 state;
    /* 0xB30 */ u8 course;
    /* 0xB31 */ u8 old_course;
    /* 0xB32 */ u8 direction;
    /* 0xB33 */ u8 courses[16];
    /* 0xB43 */ u8 count;
    /* 0xB44 */ u8 loading;
    /* 0xB45 */ u8 single;                  /* only the course already chosen, with its page */
    /* 0xB46 */ u8 laps;
    /* 0xB47 */ u8 pose;                    /* what the rider on the page shall do */
} CourseSelect; /* 0xB48 */

/* ---- a place's name over black ------------------------------------------------------------ */

typedef struct NamedPlace {
    /* 0x000 */ View view;
    /* 0x1D8 */ u16 timer;
} NamedPlace; /* 0x1E0 */

/* ---- the credits ---------------------------------------------------------------------------- */

enum { CREDITS_PICTURES = 6, STAFF_PIECES = 18, STAFF_LINES = 8 };

/* how far a pair of pictures can be seen, and what is added in each step */
typedef struct CreditsFade {
    s32 level;
    s32 change;
} CreditsFade;

/* The memory of the credits: the scene's own, the song's words, the staff roll and the
 * pictures of the end. */
typedef struct Credits {
    /* 0x000 */ s8 started;
    /* 0x002 */ s16 frame;
    /* 0x008 */ View views[5];              /* the roll, its words, the song's line, what of it is sung, the walkers */
    /* 0x940 */ Label text;                 /* set, not drawn */
    /* 0x94C */ char text_buffer[0x10];

    /* the song's words (credits_song.c) */
    /* 0x95C */ const SongWordsFile *words;
    /* 0x960 */ const SpriteSheet *font;    /* the staff roll writes with it too */
    /* 0x964 */ const MessageFile *song_texts;
    /* 0x968 */ const MessageFile *staff_texts;
    /* 0x96C */ Letters below;
    /* 0x980 */ Letters above;
    /* 0x994 */ s32 fade;
    /* 0x998 */ s32 step;                   /* how far the edge goes in a step */
    /* 0x99C */ s32 edge;
    /* 0x9A0 */ s16 line;
    /* 0x9A4 */ s16 timer;
    /* 0x9A6 */ s16 entry;                  /* of the song's file */
    /* 0x9A8 */ s16 width;
    /* 0x9AC */ s16 next_frame;             /* when the next entry begins */
    /* 0x9AE */ s16 time_left;              /* for this letter */
    /* 0x9B0 */ s16 position;
    /* 0x9B2 */ s16 letters;
    /* 0x9B4 */ s16 hold;

    /* the staff roll (staff_roll.c) */
    /* 0x9B8 */ const SpriteSheet *pictures[CREDITS_PICTURES];
    /* 0x9D0 */ ScaledSprite picture[STAFF_PIECES];
    /* 0xB80 */ ScaledSprite glow[STAFF_PIECES];
    /* 0xD30 */ s32 picture_fade;
    /* 0xD34 */ s32 picture_speed;
    /* 0xD38 */ s16 cue_frame;
    /* 0xD3A */ s16 picture_shown;
    /* 0xD3C */ PaletteTint tinted[CREDITS_PICTURES];
    /* 0xD84 */ s32 glow_fade;
    /* 0xD88 */ s32 glow_speed;
    /* 0xD8C */ s16 cue;
    /* 0xD8E */ s8 picture_waits;
    /* 0xD8F */ s8 page_waits;
    /* 0xD90 */ const u16 *lines[STAFF_LINES];
    /* 0xDB0 */ s16 line_x[STAFF_LINES];
    /* 0xDC0 */ s16 line_y[STAFF_LINES];
    /* 0xDE0 */ s16 page;
    /* 0xDE4 */ s32 text_fade;
    /* 0xDE8 */ s32 text_speed;

    /* the pictures of the end (credits_end.c) */
    /* 0xDEC */ const SpriteSheet *sheet;
    /* 0xDF0 */ CreditsFade first;
    /* 0xDF8 */ CreditsFade second;
    /* 0xE00 */ LitSprite sprites[4];       /* two for each pair, one under the other */

    /* those who walk past (credits.c) */
    /* 0xE40 */ s16 next_walker;
    /* 0xE42 */ s16 clothing;
    /* 0xE44 */ LightSource lights[3];
    /* 0xE5C */ u8 ambient[4];
    /* 0xE60 */ s16 next_at;                /* the frame the next one walks in */
} Credits; /* 0xE68 */

#endif
