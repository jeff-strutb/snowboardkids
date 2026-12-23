/* menu.h: what the menus' files (src/menu) share: the records of the task that runs
 * a screen, and what a menu's task and its objects tell each other. sbk.h does not
 * include it.
 *
 * Where a menu's file says "a frame" for how far or how long, it means one of the
 * console's, a 30th of a second: 0x20 a frame is TickStep(0x20) in each tick, 8 frames are
 * TICKS(8). The counters themselves (phases, blinks, waits) count ticks. */
#ifndef MENU_H
#define MENU_H
#include "sbk.h"

/* A direction that is held: true once for each time it counts as pressed again, first
 * after `first` of the console's frames, then every `every`. `held` is how long it has been
 * held, in ticks (menu_hold_frames). */
#define HELD_REPEATS(held, first, every) ((held) >= TICKS(first) && ((held) - TICKS(first)) % TICKS(every) == 0)

/* ---- current_task: a file declares it as the record it uses ------------------- */

/* A screen, and the flow of the board menu and the shop. */
typedef struct Scene {
    TASK_HEAD;
    s32 fade;               /* 0 clear, 255 black */
    s32 count;              /* ticks, or the answer the cursor is on */
    s32 flow;               /* how far the menu is on its way from one part to another */
} Scene;
TASK_FITS(Scene);
typedef Scene MenuFlow;     /* the same, in the files that only follow the flow */

/* A menu that is chosen from. */
typedef struct MenuTask {
    TASK_HEAD;
    s32 fade;               /* 0 clear, 255 black */
    s32 cursor;
    s32 wait;               /* ticks */
    s32 timeout;            /* ticks */
} MenuTask;
TASK_FITS(MenuTask);

/* ---- the board menu and the shop ---------------------------------------------- */

/* What the flow and its objects tell each other, one of each a player. */
typedef struct BoardMenu {
    u8 cursor_state[4];
    u8 board_state[4];
    u8 next_state[4];
    u8 board_blink[4];      /* ticks */
    u8 next_blink[4];
    u16 board_turn[4];
    u16 next_turn[4];
    u8 level_count[4];
    u8 shop_cursor;         /* the shop's cursor (once also shop_menu_cursor_state) */
    u8 paint_state;         /* the list of colours (once also shop_color_list_state) */
    u16 shop_bright;
    u16 notice;             /* 1 not enough money, 2 out of stock; in the shop's first menu the glow's phase */
    u8 way_back;            /* 1 the cursor is on the way back, 2 on the shop's */
} BoardMenu;
extern BoardMenu board_menu;

/* Where the lists stand with one, two, or three and four players. The second of each
 * pair is for a player whose list has a fourth board. */
typedef struct BoardLayout {
    s16 pitch[2];
    s16 y[2][2];            /* for the upper and the lower half */
} BoardLayout;
extern BoardLayout board_list_layouts[3];
extern s16 board_list_places[3][2][2]; /* out and home, for the left and the right half */

/* ---- the other menus ---------------------------------------------------------- */

/* The menu where the game is chosen. */
typedef struct ModeMenu {
    u8 cursor;              /* the cursor's state */
    s16 cursor_alpha;
    s16 text_alpha;         /* 0x100 when the text is all there */
} ModeMenu;
extern ModeMenu mode_menu;

/* The menu of the courses: what its task and its parts tell each other. */
typedef struct CourseMenu {
    u8 cursor;              /* the cursor's state */
    u8 confirm;             /* the START GAME sign's */
    u8 picture;             /* the course's picture's */
    s16 cursor_alpha;
    u8 cursor_phase;        /* ticks */
    u8 confirm_phase;       /* the sign's, in ticks */
} CourseMenu;
extern CourseMenu course_menu;
extern s16 course_lists[4][11];     /* the menu's entries as courses, by how many are open; -1 ends one */
extern s16 skill_course_list[4];    /* the speed and the shot game's */
extern s16 trick_course_list[8];    /* the trick game's */

/* What the "CONTINUE?" screen tells its window. */
typedef struct ContinueOrder {
    u16 bright;             /* the cursor's */
    u8 state;
} ContinueOrder;
extern ContinueOrder continue_order;

/* What a rider of the ending holds: a flat picture that goes with a part of the body. */
typedef struct HeldItem {
    s32 x;                  /* its place from that part */
    s32 y;
    s32 z;
    u8 part;                /* the part of the body */
    u8 rider;               /* who has it */
} HeldItem;
extern HeldItem ending_held_item;

/* ---- the skill menu ----------------------------------------------------------- */

/* The cursor's glow and what it is doing, which the menu sets at a pick. */
typedef struct SkillCursor {
    s16 bright;
    u8 state;
} SkillCursor;
extern SkillCursor skill_menu_cursor_brightness;

/* ---- how many play, and the check of the Controller Paks ----------------------- */

/* The window that asks how many play and serves the check after it (player_lines.c). */
typedef struct QuestionBox {
    OBJECT_HEAD(QuestionBox);
    s16 x;
    s16 y;
    s16 bright;
    u8 state;
    u8 blink;
    struct PlayerLine *lines;   /* the first of them */
} QuestionBox;
OBJECT_FITS(QuestionBox);

/* What these screens and their objects tell each other. */
typedef struct PakCheckMenu {
    u8 state;               /* the window's */
    u8 blink;               /* set and never read */
    s16 bright;             /* the window's */
    u8 panels;              /* 1 when they are there */
    s16 answer[4];
    u8 window[4];           /* a player's window: 2 closing, 3 for good */
    s16 next[4];            /* what it shows when it opens again */
} PakCheckMenu;
extern PakCheckMenu pak_check_menu;

/* What the screen and its window about the Rumble Paks tell each other. */
typedef struct RumbleOrder {
    u8 state;
    u16 message;
    u16 wait;               /* ticks */
    u8 wait_only;
    u8 choice;              /* 0 the first answer, 1 the second */
} RumbleOrder;
extern RumbleOrder rumble_order;

/* ---- the choice of riders ------------------------------------------------------ */

/* What the screen's objects and its task tell each other. */
typedef struct RiderScreen {
    u8 box;                 /* the window's state */
    u8 panels;              /* the panels' state */
    u8 hands;               /* 1 when they are shown */
    u8 mark[4];             /* a player's: 3 when he is shown as ready */
    s16 bright;             /* the window's, 0x100 when it is open */
    s16 hand_bright;
    u8 answer;
    u8 pulse;
    u8 first_open;          /* the row's first place, the hidden rider's, may be taken */
    u8 last_open;           /* and one past its last */
    u16 across;             /* how far the panels go on their way out */
    u16 down;
} RiderScreen;
extern RiderScreen rider_menu;

/* ---- the Controller Pak: its notes, and saving ---------------------------------- */

/* Where the player is on the screen of the notes, for its objects. The question
 * "ARE YOU SURE?" reads its answer here too when the save screen asks it. */
typedef struct PakScreen {
    u8 job;                 /* the button chosen at the top */
    u8 note;                /* the note under the cursor */
    u8 reply;               /* the button chosen at the bottom, or the answer */
    u8 part;                /* PICK_JOB and on; 3 while the question is asked */
    u8 row;                 /* the cursor's row in the list */
    u8 scrolled;            /* the last move moved the list, not the cursor */
    u8 notice;              /* the state of the window "COULD NOT ERASE THE NOTE." */
} PakScreen;
extern PakScreen pak_screen;

/* What the save screen and the words in its window tell each other. */
typedef struct SaveTalk {
    u8 state;
    s16 bright;
    u16 next;               /* what to say when these have faded out */
    u16 answer;             /* what the pick asks to say next */
} SaveTalk;
extern SaveTalk save_window_words_state;

/* a menu's own objects: each menu keeps others in them, and casts them to their record */
extern Object *menu_object_a;
extern Object *menu_object_b;
extern Object *menu_object_c;
extern Object *board_levels_object;

/* ---- play over the network (net_menu.c, net_lobby.c) --------------------------- */

/* what the lobby leaves in scene_signal */
enum { NET_GOES_OUT, NET_GOES_TO_RACE, NET_GOES_TO_COURSES, NET_GOES_TO_BOARDS };

extern u8 net_board_choice;     /* 1 while the board menu is open for the lobby: every board is there */

#define NET_BOARD 1             /* what everyone has at first, the balanced one */

/* palettes of the big and of the narrow letters */
#define NET_COLOUR_HEADING 0
#define NET_COLOUR_ON 5
#define NET_COLOUR_OFF 5

#endif
