/* What is drawn flat on the screen where riders and boards are chosen: the
 * names and marks of the boards, their qualities as bars, letters and numbers,
 * the arrows, the entries, the pictures of the riders and the background. */
#include "sbk2.h"
#include "menu.h"

#define KINDS BOARD_QUALITIES
#define ENTRIES SELECT_ENTRIES
#define PLAYERS MENU_PLAYERS
#define BLINK 32   /* steps of a blink; the first half goes down */
#define OPAQUE 0xFF
#define DIM 0x50
#define SPECIAL_KIND 3 /* the kind of the boards that stand alone, 9 and up */
#define FIRST_SPECIAL 9
#define BOARDS_IN_KIND 3
#define BOARDS 18
#define DROP_STEPS 4   /* the window that drops is under way for so long */
#define DROP_BORDER 16 /* the border over a player's part, which it did not mind */

/* What a player is doing (RiderSelect.state). */
enum {
    CHOOSE_GO = 0,
    CHOOSE_GO_MOVED = 1,
    CHOOSE_ASKED = 2,
    CHOOSE_KIND = 3,
    CHOOSE_KIND_MOVED = 4,
    CHOOSE_KIND_TAKEN = 5,
    CHOOSE_BOARD = 6,
    CHOOSE_BOARD_MOVED = 9,
    CHOOSE_LEFT = 10,
    CHOOSE_COLOR = 15,
    CHOOSE_NEW_COLOR = 16,
    CHOOSE_COLOR_DONE = 17,
    CHOOSE_HELP_IN = 26,
    CHOOSE_HELP = 27,
    CHOOSE_HELP_OUT = 30
};

enum { TAP_A = 0x8000, TAP_LEFT = 0x200, TAP_RIGHT = 0x100 };
enum { FIRST_VIEW = 12 };       /* the first player's, who alone has the touch screen */

/* The board a player's window shows. */
#define BOARD_SHOWN(scene, player) ((scene)->board[player] + (scene)->rider[player] * BOARDS_IN_KIND)

/* Where some things in a row stand: the first one, and the way to the next. */
typedef struct RowPlace { s16 x, y, step; } RowPlace;
typedef struct Place { s16 x, y; } Place;

/* The tables of these screens as they lie on the cartridge, one behind the other. Those by players
 * begin with one player, and those of the lone boards with the first of them. */
typedef struct ChoiceTables {
    u8 qualities[BOARDS * KINDS];   /* the boards' qualities, 1 to 10, three for each */
    u8 pad36[2];
    RowPlace quality_names[PLAYERS]; /* the names of the qualities */
    Place marks[PLAYERS];           /* the players' marks */
    RowPlace bars[PLAYERS];         /* the quality bars */
    s16 bar_lengths[10];            /* how long the bar of a quality is, from 1 on */
    s16 bar_colors[KINDS];          /* the bars' colors */
    s16 pad92;
    RowPlace arrows[PLAYERS];       /* the arrows at the kind and the board */
    s16 arrow_drops[PLAYERS];       /* how much lower the ones at the board are */
    RowPlace color_arrows[PLAYERS]; /* the arrows at the color */
    Place kind_taken[PLAYERS];      /* the name of the kind that is taken */
    Place kind_choice[PLAYERS];     /* the name of the kind while it is chosen */
    s16 unused[10];
    s16 lone_name_halves[BOARDS - FIRST_SPECIAL]; /* half the width of a lone board's name */
    s16 pad112;
    Place board_taken[PLAYERS];     /* the name of the board that is taken */
    Place board_choice[PLAYERS];    /* the name of the board while it is chosen */
    Place unused2[PLAYERS];
    RowPlace numbers[PLAYERS];      /* the quality numbers */
} ChoiceTables;

/* The tasks that no other file knows. */
typedef struct QualityNames {
    Sprite names[KINDS];
} QualityNames;

typedef struct ArrowPairs {
    LitSprite arrows[PLAYERS * 2];
    u8 blink[PLAYERS];
} ArrowPairs;

typedef struct KindNames {
    LitSprite names[PLAYERS];
} KindNames;

typedef struct ItemNames {
    LitSprite names[PLAYERS];
    Sprite back;
} ItemNames;

typedef struct PlayerMarks {
    Sprite marks[PLAYERS];
} PlayerMarks;

typedef struct Background {
    TileMap map;
    const TileMapFile *file;
} Background;

TASK_FITS(QualityBars);
TASK_FITS(QualityMarks);
TASK_FITS(EntryList);
TASK_FITS(QualityNames);
TASK_FITS(ArrowPairs);
TASK_FITS(KindNames);
TASK_FITS(ItemNames);
TASK_FITS(PlayerMarks);
TASK_FITS(HelpWindow);
TASK_FITS(QualityNumbers);
TASK_FITS(Background);

extern RowPlace choice_entry_places[]; /* the entries, by players */
extern s16 choice_story_entry_place[1 + (PLAYERS + 1) * 3]; /* the entries of the game with a story, then the quality marks, by players */
extern ChoiceTables board_qualities; /* the tables, which begin with the qualities */

/* the entries' place takes the first three, and the marks' row for no players starts within it */
#define QUALITY_MARK_PLACE(players) ((const RowPlace *)&choice_story_entry_place[1 + (players) * 3])

/*
 * WHAT IT DOES: Tells how good a board is.
 * Entry: the board, 0 for its speed, 1 for its turns, 2 for its jumps. Exit: 1 to 10.
 */
s32 BoardQuality(s32 board, s32 which) {
    return board_qualities.qualities[board * KINDS + which];
}

/*
 * WHAT IT DOES: Moves a sprite to another place at once.
 * Entry: the sprite's place and where it goes; owner is what the display knows it by. Exit: nothing.
 */
static void SpritePut(const void *owner, s16 *at_x, s16 *at_y, s16 x, s16 y) {
    if (*at_x != x || *at_y != y) {
        *at_x = x;
        *at_y = y;
        DrawCut(owner);
    }
}

/*
 * @routine 8002529C QualityBarsInit
 * WHAT IT DOES: Sets up the bars that show a board's three qualities: the task's first run.
 * HOW: Puts them in a column at the place for the number of players, at half the size for one player, each with a color of its own and no width yet. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the task, with its player. Exit: nothing.
 */
void QualityBarsInit(QualityBars *w) {
    FoundPicture frame;
    const SpriteSheet *sheet;
    s16 x;
    s16 y;
    s16 step;
    s16 scale_x;
    s16 scale_y;
    s32 i;

    if (!TickLast()) {
        return;
    }
    sheet = LoadPacked(FILE_SHOP_LETTERS);
    TaskSetEnd(QualityBarsEnd);
    SheetFindPicture(sheet, 11, &frame);
    x = board_qualities.bars[session->players - 1].x;
    y = board_qualities.bars[session->players - 1].y;
    step = board_qualities.bars[session->players - 1].step;
    if (session->players == 1) {
        scale_x = 0x200;
        scale_y = 0x200;
    } else {
        scale_x = 0x400;
        scale_y = 0x400;
    }
    for (i = 0; i < KINDS; i++) {
        w->bars[i].x = x;
        w->bars[i].y = y + i * step;
        w->bars[i].frame = 11;
        w->bars[i].palette = board_qualities.bar_colors[i] + 1;
        w->bars[i].flip = 0;
        w->bars[i].scale_x = scale_x;
        w->bars[i].scale_y = scale_y;
        w->bars[i].sheet = sheet;
        w->bars[i].width = 0;
        w->bars[i].height = frame.height;
    }
    w->shown = 1;
    w->wait = 0;
    w->delay = 8;
    TaskSetStep(QualityBarsWait);
}

/*
 * @routine 800253E0 QualityBarsWait
 * WHAT IT DOES: Waits a few steps before the bars grow.
 * HOW: Counts down.
 * Entry: the task. Exit: nothing.
 */
void QualityBarsWait(QualityBars *w) {
    if (TickLast() && --w->delay == 0) {
        TaskSetStep(QualityBarsGrow);
    }
}

/*
 * @routine 80025418 QualityBarsGrow
 * WHAT IT DOES: Lets the quality bars grow to the length for the board.
 * HOW: Each grows by 8 a step, by 12 from 16 on, a tick's part in each tick. The second and third start four steps after the one before. When none grows any more, or the board is changed, they follow the board at once.
 * Entry: the task. Exit: nothing.
 */
void QualityBarsGrow(QualityBars *w) {
    RiderSelect *scene;
    s32 growing;
    s32 i;

    scene = SceneMemory();
    growing = 0;
    for (i = 0; i < w->shown; i++) {
        if (TickWhole()) {
            w->growth[i] = 0;
            if (w->bars[i].width < board_qualities.bar_lengths[board_qualities.qualities[(u8)BOARD_SHOWN(scene, w->player) * KINDS + i] - 1]) {
                w->growth[i] = w->bars[i].width < 16 ? 8 : 12;
            }
        }
        if (w->growth[i] != 0) {
            w->bars[i].width += TickPart(w->growth[i]);
            growing++;
        }
    }
    if (TickLast()) {
        if (w->shown < KINDS) {
            w->wait = (w->wait + 1) & 3;
            if (w->wait == 0) {
                w->shown++;
            }
        } else if (growing == 0) {
            TaskSetStep(QualityBarsFollow);
        }
    }
    for (i = 0; i < KINDS; i++) {
        DrawAdd(w->player + 8, 0, SheetSpriteDrawPart, &w->bars[i]);
    }
    if (TickLast() && scene->state[w->player] == CHOOSE_BOARD_MOVED) {
        TaskSetStep(QualityBarsFollow);
    }
}

/*
 * @routine 800255A0 QualityBarsFollow
 * WHAT IT DOES: Draws the quality bars of the board in the window.
 * HOW: Sets the length of each from the board's qualities.
 * Entry: the task. Exit: nothing.
 */
void QualityBarsFollow(QualityBars *w) {
    RiderSelect *scene;
    s32 i;

    scene = SceneMemory();
    for (i = 0; i < KINDS; i++) {
        w->bars[i].width = board_qualities.bar_lengths[board_qualities.qualities[(u8)BOARD_SHOWN(scene, w->player) * KINDS + i] - 1];
        DrawAdd(w->player + 8, 0, SheetSpriteDrawPart, &w->bars[i]);
    }
}

/*
 * @routine 8002567C QualityBarsEnd
 * WHAT IT DOES: Gives the bars' pictures back when their task ends.
 * HOW: Frees the sheet they share.
 * Entry: the task. Exit: nothing.
 */
void QualityBarsEnd(QualityBars *w) {
    w->bars[0].sheet = BlockFree(w->bars[0].sheet);
}

/*
 * WHAT IT DOES: Gives a player the marks for a board's three qualities.
 * HOW: Two qualities share a picture, five pictures in all; there is a larger set for one player.
 * Entry: the task, the board. Exit: the marks' pictures and palettes.
 */
static void MarksShowBoard(QualityMarks *w, u8 board) {
    s32 first;
    s32 mark;
    s32 i;

    first = session->players == 1 ? 17 : 12;
    for (i = 0; i < KINDS; i++) {
        mark = (board_qualities.qualities[board * KINDS + i] - 1) / 2;
        w->marks[i].frame = first + mark;
        w->marks[i].palette = (u8)(mark + 7) % 11;
    }
}

/*
 * WHAT IT DOES: Makes all three the mark for a quality that is not known yet.
 * Entry: the task. Exit: the marks' pictures and palettes.
 */
static void MarksShowUnknown(QualityMarks *w) {
    s32 i;

    for (i = 0; i < KINDS; i++) {
        w->marks[i].frame = session->players == 1 ? 18 : 13;
        w->marks[i].palette = 8;
    }
}

/*
 * @routine 800256A8 QualityMarksInit
 * WHAT IT DOES: Sets up the marks for the three qualities of the board a player has now: the task's first run.
 * HOW: Two qualities share a picture, five pictures in all; there is a larger set for one player. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the task, with its player. Exit: nothing.
 */
void QualityMarksInit(QualityMarks *w) {
    const SpriteSheet *sheet;
    s16 x;
    s16 y;
    s16 step;
    s32 i;

    if (!TickLast()) {
        return;
    }
    sheet = LoadPacked(FILE_SHOP_LETTERS);
    TaskSetEnd(QualityMarksEnd);
    x = QUALITY_MARK_PLACE(session->players)->x;
    y = QUALITY_MARK_PLACE(session->players)->y;
    step = QUALITY_MARK_PLACE(session->players)->step;
    for (i = 0; i < KINDS; i++) {
        w->marks[i].x = x;
        w->marks[i].y = y + i * step;
        w->marks[i].sheet = sheet;
    }
    MarksShowBoard(w, session->boards[w->player]);
    TaskSetStep(QualityMarksDraw);
}

/*
 * @routine 80025824 QualityMarksDraw
 * WHAT IT DOES: Draws the marks of a board's qualities.
 * HOW: When the player goes to choose a board they all become the mark for one that is not known yet.
 * Entry: the task. Exit: nothing.
 */
void QualityMarksDraw(QualityMarks *w) {
    RiderSelect *scene;
    s32 i;

    scene = SceneMemory();
    for (i = 0; i < KINDS; i++) {
        DrawAdd(w->player + 8, 0, SheetSpriteDrawPalette, &w->marks[i]);
    }
    if (TickLast() && scene->state[w->player] == CHOOSE_KIND) {
        MarksShowUnknown(w);
        TaskSetStep(QualityMarksUnknown);
    }
}

/*
 * @routine 80025904 QualityMarksUnknown
 * WHAT IT DOES: Draws the marks while a player looks among the boards.
 * HOW: When a board is taken they show its qualities; when the player goes back they show those of the board in the window.
 * Entry: the task. Exit: nothing.
 */
void QualityMarksUnknown(QualityMarks *w) {
    RiderSelect *scene;
    s32 i;

    scene = SceneMemory();
    for (i = 0; i < KINDS; i++) {
        DrawAdd(w->player + 8, 0, SheetSpriteDrawPalette, &w->marks[i]);
    }
    if (!TickLast()) {
        return;
    }
    if (scene->state[w->player] == CHOOSE_LEFT) {
        TaskSetStep(QualityMarksTaken);
    } else if (scene->state[w->player] < CHOOSE_KIND) {
        MarksShowBoard(w, BOARD_SHOWN(scene, w->player));
        TaskSetStep(QualityMarksDraw);
    }
}

/*
 * @routine 80025A88 QualityMarksTaken
 * WHAT IT DOES: Draws the marks for the board that has been taken, while its owner may still change it.
 * HOW: Sets them in each tick from the board in the window; back at the kinds they become the mark for one that is not known yet.
 * Entry: the task. Exit: nothing.
 */
void QualityMarksTaken(QualityMarks *w) {
    RiderSelect *scene;
    s32 i;

    scene = SceneMemory();
    MarksShowBoard(w, BOARD_SHOWN(scene, w->player));
    if (scene->state[w->player] == CHOOSE_KIND) {
        MarksShowUnknown(w);
        if (TickLast()) {
            TaskSetStep(QualityMarksUnknown);
        }
    }
    for (i = 0; i < KINDS; i++) {
        DrawAdd(w->player + 8, 0, SheetSpriteDrawPalette, &w->marks[i]);
    }
}

/*
 * @routine 80025C38 QualityMarksEnd
 * WHAT IT DOES: Gives the marks' pictures back when their task ends.
 * HOW: Frees the sheet they share.
 * Entry: the task. Exit: nothing.
 */
void QualityMarksEnd(QualityMarks *w) {
    w->marks[0].sheet = BlockFree(w->marks[0].sheet);
}

/*
 * @routine 80025C64 ChoiceEntriesInit
 * WHAT IT DOES: Sets up the entries a player goes through: the task's first run.
 * HOW: Three of them in a row at the place for the number of players; two others in the game with a story. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the task, with its player. Exit: nothing.
 */
void ChoiceEntriesInit(EntryList *w) {
    const SpriteSheet *sheet;
    s16 x;
    s16 y;
    s16 step;
    s32 first;
    s32 i;

    if (!TickLast()) {
        return;
    }
    sheet = LoadPacked(FILE_SHOP_LETTERS);
    TaskSetEnd(ChoiceEntriesEnd);
    first = 8;
    if (session->players == 1) {
        first = 5;
    }
    w->count = 3;
    if (session->mode == 0) {
        x = choice_story_entry_place[0];
        y = choice_story_entry_place[1];
        step = choice_story_entry_place[2];
        first = 6;
        w->count = 2;
    } else {
        x = choice_entry_places[session->players].x;
        y = choice_entry_places[session->players].y;
        step = choice_entry_places[session->players].step;
    }
    for (i = 0; i < w->count; i++) {
        w->entries[i].x = x + i * step;
        w->entries[i].y = y;
        w->entries[i].frame = first + i;
        w->entries[i].palette = 0;
        w->entries[i].flip = 0;
        w->entries[i].bright = OPAQUE;
        w->entries[i].sheet = sheet;
        w->blink[i] = 0;
    }
    TaskSetStep(ChoiceEntriesDraw);
}

/*
 * @routine 80025DAC ChoiceEntriesDraw
 * WHAT IT DOES: Draws the entries, with the one a player is at blinking.
 * HOW: That one fades down and up again in 32 steps while the choice is open, the others are half seen.
 * Entry: the task. Exit: nothing.
 */
void ChoiceEntriesDraw(EntryList *w) {
    RiderSelect *scene;
    const SheetPicture *picture;
    s32 i;

    scene = SceneMemory();
    for (i = 0; i < w->count; i++) {
        if (scene->menu[w->player] == i) {
            if (scene->state[w->player] == CHOOSE_GO) {
                if (TickWhole()) {
                    if (w->blink[i] == 0) {
                        w->entries[i].bright = OPAQUE;
                    }
                    w->blink[i] = (w->blink[i] + 1) & (BLINK - 1);
                }
                w->entries[i].bright = MenuBlink(w->entries[i].bright, w->blink[i]);
            } else {
                w->blink[i] = 0;
                w->entries[i].bright = OPAQUE;
            }
        } else {
            w->entries[i].bright = DIM;
            w->blink[i] = 0;
        }
        if (scene->board_only) {
            continue;       /* there is nothing but the boards */
        }
        DrawAdd(w->player + 12, 0, SheetSpriteDrawLit, &w->entries[i]);
        if (w->player == 0 && (scene->state[0] == CHOOSE_GO || scene->state[0] == CHOOSE_GO_MOVED)) {
            picture = &w->entries[i].sheet->pictures[w->entries[i].frame];
            if (TapColumn(FIRST_VIEW, w->entries[i].x, w->entries[i].y, picture->width, picture->height, i, scene->menu[0], TAP_A)) {
                RiderSelectMenuPut(scene, i);
            }
        }
    }
    if (scene->state[w->player] == CHOOSE_ASKED) {
        TaskRunStep(ChoiceEntriesFlash);
    }
    MachineTouchScreen(TOUCH_MENU, 0);          /* B leads back from everything here */
}

/*
 * @routine 80025EE4 ChoiceEntriesFlash
 * WHAT IT DOES: Draws the entries after one was taken, with that one flashing.
 * HOW: It glows every other step, by the player's timer.
 * Entry: the task. Exit: nothing.
 */
void ChoiceEntriesFlash(EntryList *w) {
    RiderSelect *scene;
    s32 taken;
    s32 i;

    scene = SceneMemory();
    taken = 0;
    for (i = 0; i < w->count; i++) {
        w->blink[i] = 0;
        if (scene->menu[w->player] == i) {
            w->entries[i].bright = OPAQUE;
            taken = i;
            if (scene->timer[w->player] & 1) {
                w->entries[i].palette = 0xFF;
            } else {
                w->entries[i].palette = 0;
            }
        } else {
            w->entries[i].bright = DIM;
        }
        DrawAdd(w->player + 12, 0, SheetSpriteDrawLit, &w->entries[i]);
    }
    if (scene->state[w->player] != CHOOSE_ASKED) {
        w->entries[taken].palette = 0;
        TaskRunStep(ChoiceEntriesDraw);
    }
}

/*
 * @routine 80025FFC ChoiceEntriesEnd
 * WHAT IT DOES: Gives the entries' pictures back when their task ends.
 * HOW: Frees the sheet they share.
 * Entry: the task. Exit: nothing.
 */
void ChoiceEntriesEnd(EntryList *w) {
    w->entries[0].sheet = BlockFree(w->entries[0].sheet);
}

/*
 * @routine 80026028 QualityNamesInit
 * WHAT IT DOES: Sets up the names of the three qualities: the task's first run.
 * HOW: Puts them in a column at the place for the number of players. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the task. Exit: nothing.
 */
void QualityNamesInit(QualityNames *w) {
    const SpriteSheet *sheet;
    s16 x;
    s16 y;
    s16 step;
    s32 i;

    if (!TickLast()) {
        return;
    }
    sheet = LoadPacked(FILE_SHOP_LETTERS);
    TaskSetEnd(QualityNamesEnd);
    x = board_qualities.quality_names[session->players - 1].x;
    y = board_qualities.quality_names[session->players - 1].y;
    step = board_qualities.quality_names[session->players - 1].step;
    for (i = 0; i < KINDS; i++) {
        w->names[i].x = x;
        w->names[i].y = y + i * step;
        w->names[i].frame = i + 2;
        w->names[i].sheet = sheet;
    }
    TaskSetStep(QualityNamesDraw);
}

/*
 * @routine 800260EC QualityNamesDraw
 * WHAT IT DOES: Draws the names of the qualities in every player's window.
 * HOW: The same three in each window's view.
 * Entry: the task. Exit: nothing.
 */
void QualityNamesDraw(QualityNames *w) {
    s32 player;
    s32 i;

    for (player = 0; player < session->players; player++) {
        for (i = 0; i < KINDS; i++) {
            DrawAdd(player + 8, 7, SheetSpriteDraw, &w->names[i]);
        }
    }
}

/*
 * @routine 80026190 QualityNamesEnd
 * WHAT IT DOES: Gives the names' pictures back when their task ends.
 * HOW: Frees the sheet they share.
 * Entry: the task. Exit: nothing.
 */
void QualityNamesEnd(QualityNames *w) {
    w->names[0].sheet = BlockFree(w->names[0].sheet);
}

/*
 * @routine 800261BC BoardArrowsInit
 * WHAT IT DOES: Sets up the arrows with which kinds and boards are changed: the task's first run.
 * HOW: Two for each player, at the places for the number of players. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the task. Exit: nothing.
 */
void BoardArrowsInit(ArrowPairs *w) {
    const SpriteSheet *sheet;
    s16 x;
    s16 y;
    s16 step;
    s32 player;
    s32 side;

    if (!TickLast()) {
        return;
    }
    SceneMemory();
    sheet = LoadPacked(FILE_SHOP_LETTERS);
    TaskSetEnd(BoardArrowsEnd);
    x = board_qualities.arrows[session->players - 1].x;
    y = board_qualities.arrows[session->players - 1].y;
    step = board_qualities.arrows[session->players - 1].step;
    for (player = 0; player < session->players; player++) {
        for (side = 0; side < 2; side++) {
            w->arrows[player * 2 + side].x = x + side * step;
            w->arrows[player * 2 + side].y = y;
            w->arrows[player * 2 + side].frame = side;
            w->arrows[player * 2 + side].sheet = sheet;
            w->arrows[player * 2 + side].bright = OPAQUE;
            w->arrows[player * 2 + side].palette = 0;
            w->arrows[player * 2 + side].flip = 0;
        }
        w->blink[player] = 0;
    }
    TaskSetStep(BoardArrowsDraw);
}

/*
 * WHAT IT DOES: Leaves a player's two arrows lit, their blink not begun.
 * Entry: the arrows' task, the player. Exit: nothing.
 */
static void ArrowsRest(ArrowPairs *w, s32 player) {
    w->blink[player] = 0;
    w->arrows[player * 2].bright = OPAQUE;
    w->arrows[player * 2 + 1].bright = OPAQUE;
}

/*
 * WHAT IT DOES: Takes the blink of a player's two arrows on.
 * Entry: the arrows' task, the player. Exit: nothing.
 */
static void ArrowsBlink(ArrowPairs *w, s32 player) {
    if (TickWhole()) {
        w->blink[player] = (w->blink[player] + 1) & (BLINK - 1);
    }
    w->arrows[player * 2].bright = MenuBlink(w->arrows[player * 2].bright, w->blink[player]);
    w->arrows[player * 2 + 1].bright = w->arrows[player * 2].bright;
}

/*
 * WHAT IT DOES: Names the first player's two arrows and what stands between them, which A takes.
 * Entry: the left arrow, the right one behind it. Exit: nothing.
 */
static void ArrowsTap(const LitSprite *arrows) {
    TapButton(FIRST_VIEW, arrows[0].x - 24, arrows[0].y - 16, 44, 48, TAP_LEFT);
    TapButton(FIRST_VIEW, arrows[1].x - 4, arrows[1].y - 16, 44, 48, TAP_RIGHT);
    TapButton(FIRST_VIEW, arrows[0].x + 20, arrows[0].y - 48, arrows[1].x - arrows[0].x - 24, 96, TAP_A);
}

/*
 * @routine 800262D4 BoardArrowsDraw
 * WHAT IT DOES: Draws the arrows of the players who are choosing a kind or a board.
 * HOW: They blink in 32 steps, and stand lower for the board than for the kind. They stay lit during a move, and also when the kind holds one board only. That last mark is not set back between players, so it holds for the ones after too.
 * Entry: the task. Exit: nothing.
 */
void BoardArrowsDraw(ArrowPairs *w) {
    RiderSelect *scene;
    LitSprite *arrow;
    u8 many;
    s16 y;
    s32 player;
    s32 side;

    scene = SceneMemory();
    many = 1;
    for (player = 0; player < session->players; player++) {
        if (scene->state[player] >= CHOOSE_KIND && scene->state[player] <= CHOOSE_LEFT) {
            y = board_qualities.arrows[session->players - 1].y;
            if (scene->state[player] >= CHOOSE_BOARD) {
                y += board_qualities.arrow_drops[session->players - 1];
                if (RiderBoardsCount(scene->rider[player]) == 1) {
                    many = 0;
                }
            }
            if (scene->state[player] == CHOOSE_KIND_MOVED || scene->state[player] == CHOOSE_BOARD_MOVED || !many) {
                ArrowsRest(w, player);
            } else {
                ArrowsBlink(w, player);
            }
            for (side = 0; side < 2; side++) {
                arrow = &w->arrows[player * 2 + side];
                SpritePut(arrow, &arrow->x, &arrow->y, arrow->x, y);
                DrawAdd(player + 12, 0, SheetSpriteDrawLit, arrow);
            }
            if (player == 0 && (scene->state[0] == CHOOSE_KIND || scene->state[0] == CHOOSE_LEFT)) {
                ArrowsTap(w->arrows);
            }
        } else {
            ArrowsRest(w, player);
        }
    }
}

/*
 * @routine 80026538 BoardArrowsEnd
 * WHAT IT DOES: Gives the arrows' pictures back when their task ends.
 * HOW: Frees the sheet they share.
 * Entry: the task. Exit: nothing.
 */
void BoardArrowsEnd(ArrowPairs *w) {
    w->arrows[0].sheet = BlockFree(w->arrows[0].sheet);
}

/*
 * @routine 80026564 ColorArrowsInit
 * WHAT IT DOES: Sets up the arrows with which a rider's color is changed: the task's first run.
 * HOW: Two for each player, at the places for the number of players. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the task. Exit: nothing.
 */
void ColorArrowsInit(ArrowPairs *w) {
    const SpriteSheet *sheet;
    s16 x;
    s16 y;
    s16 step;
    s32 player;
    s32 side;

    if (!TickLast()) {
        return;
    }
    SceneMemory();
    sheet = LoadPacked(FILE_SHOP_LETTERS);
    TaskSetEnd(ColorArrowsEnd);
    x = board_qualities.color_arrows[session->players - 1].x;
    y = board_qualities.color_arrows[session->players - 1].y;
    step = board_qualities.color_arrows[session->players - 1].step;
    for (player = 0; player < session->players; player++) {
        w->blink[player] = 0;
        for (side = 0; side < 2; side++) {
            w->arrows[player * 2 + side].x = x + side * step;
            w->arrows[player * 2 + side].y = y;
            w->arrows[player * 2 + side].frame = side;
            w->arrows[player * 2 + side].sheet = sheet;
            w->arrows[player * 2 + side].bright = OPAQUE;
            w->arrows[player * 2 + side].palette = 0;
            w->arrows[player * 2 + side].flip = 0;
        }
    }
    TaskSetStep(ColorArrowsDraw);
}

/*
 * @routine 8002667C ColorArrowsDraw
 * WHAT IT DOES: Draws the arrows of the players who are choosing a color.
 * HOW: They blink in 32 steps and stay lit while the rider changes.
 * Entry: the task. Exit: nothing.
 */
void ColorArrowsDraw(ArrowPairs *w) {
    RiderSelect *scene;
    s32 player;

    scene = SceneMemory();
    for (player = 0; player < session->players; player++) {
        if (scene->state[player] >= CHOOSE_COLOR && scene->state[player] <= CHOOSE_COLOR_DONE) {
            if (scene->state[player] == CHOOSE_NEW_COLOR) {
                ArrowsRest(w, player);
            } else {
                ArrowsBlink(w, player);
            }
            DrawAdd(player + 12, 0, SheetSpriteDrawLit, &w->arrows[player * 2]);
            DrawAdd(player + 12, 0, SheetSpriteDrawLit, &w->arrows[player * 2 + 1]);
            if (player == 0 && scene->state[0] == CHOOSE_COLOR) {
                ArrowsTap(w->arrows);
            }
        } else {
            ArrowsRest(w, player);
        }
    }
}

/*
 * @routine 80026834 ColorArrowsEnd
 * WHAT IT DOES: Gives the arrows' pictures back when their task ends.
 * HOW: Frees the sheet they share.
 * Entry: the task. Exit: nothing.
 */
void ColorArrowsEnd(ArrowPairs *w) {
    w->arrows[0].sheet = BlockFree(w->arrows[0].sheet);
}

/*
 * @routine 80026860 BoardKindNamesInit
 * WHAT IT DOES: Sets up the name of the kind of board each player has: the task's first run.
 * HOW: A board that stands alone has a picture of its own name instead, set by its width. The place moved for one player's lone board stays moved for the players after. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the task. Exit: nothing.
 */
void BoardKindNamesInit(KindNames *w) {
    RiderSelect *scene;
    const SpriteSheet *sheet;
    s16 x;
    s16 y;
    s32 frame;
    s32 i;

    if (!TickLast()) {
        return;
    }
    scene = SceneMemory();
    sheet = LoadPacked(FILE_SHOP_LETTERS);
    TaskSetEnd(BoardKindNamesEnd);
    x = board_qualities.kind_taken[session->players - 1].x;
    y = board_qualities.kind_taken[session->players - 1].y;
    for (i = 0; i < session->players; i++) {
        if (scene->rider[i] == SPECIAL_KIND) {
            if (session->players == 1) {
                x += 24;
                frame = session->boards[i] + 48;
            } else {
                x = board_qualities.board_taken[session->players - 1].x - board_qualities.lone_name_halves[session->boards[i] - FIRST_SPECIAL];
                frame = session->boards[i] + 35;
            }
            w->names[i].frame = frame;
        } else {
            frame = 29;
            if (session->players == 1) {
                frame = 54;
            }
            w->names[i].frame = scene->rider[i] + frame;
        }
        w->names[i].palette = 0;
        w->names[i].flip = 0;
        w->names[i].x = x;
        w->names[i].y = y;
        w->names[i].bright = OPAQUE;
        w->names[i].sheet = sheet;
    }
    TaskSetStep(BoardKindNamesDraw);
}

/*
 * @routine 800269C8 BoardKindNamesDraw
 * WHAT IT DOES: Draws the name of each player's kind of board.
 * HOW: While a kind is chosen the name in the window's middle, before and after it the taken one; none during a move. It flashes every other step once the kind is taken.
 * Entry: the task. Exit: nothing.
 */
void BoardKindNamesDraw(KindNames *w) {
    RiderSelect *scene;
    s16 x;
    s16 y;
    u8 board;
    s16 frame;
    s32 i;

    scene = SceneMemory();
    for (i = 0; i < session->players; i++) {
        if (scene->state[i] != CHOOSE_KIND_MOVED) {
            if (!(scene->state[i] >= CHOOSE_KIND && scene->state[i] <= CHOOSE_LEFT)) {
                x = board_qualities.kind_taken[session->players - 1].x;
                board = session->boards[i];
                y = board_qualities.kind_taken[session->players - 1].y;
                if (board >= FIRST_SPECIAL) {
                    if (session->players == 1) {
                        frame = board + 48;
                        x += 24;
                    } else {
                        x = board_qualities.board_taken[session->players - 1].x - board_qualities.lone_name_halves[board - FIRST_SPECIAL];
                        frame = board + 35;
                    }
                    w->names[i].frame = frame;
                } else {
                    frame = 29;
                    if (session->players == 1) {
                        frame = 54;
                    }
                    w->names[i].frame = frame + scene->rider[i];
                }
            } else {
                x = board_qualities.kind_choice[session->players - 1].x;
                y = board_qualities.kind_choice[session->players - 1].y;
                w->names[i].frame = scene->rider[i] + 29;
            }
            SpritePut(&w->names[i], &w->names[i].x, &w->names[i].y, x, y);
            if (scene->state[i] == CHOOSE_KIND_TAKEN || scene->state[i] == CHOOSE_BOARD) {
                if (scene->timer[i] & 1) {
                    w->names[i].palette = 0xFF;
                } else {
                    w->names[i].palette = 0;
                }
            } else {
                w->names[i].palette = 0;
            }
            DrawAdd(i + 12, 0, SheetSpriteDrawLit, &w->names[i]);
        }
    }
}

/*
 * @routine 80026BAC BoardKindNamesEnd
 * WHAT IT DOES: Gives the kinds' pictures back when their task ends.
 * HOW: Frees the sheet they share.
 * Entry: the task. Exit: nothing.
 */
void BoardKindNamesEnd(KindNames *w) {
    w->names[0].sheet = BlockFree(w->names[0].sheet);
}

/*
 * @routine 80026BD8 BoardNamesInit
 * WHAT IT DOES: Sets up the name of the board each player has: the task's first run.
 * HOW: One picture stands for all the boards that stand alone. For one player there is a plate behind the name too. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the task. Exit: nothing.
 */
void BoardNamesInit(ItemNames *w) {
    RiderSelect *scene;
    const SpriteSheet *sheet;
    s16 x;
    s16 y;
    s32 frame;
    s32 i;

    if (!TickLast()) {
        return;
    }
    scene = SceneMemory();
    sheet = LoadPacked(FILE_SHOP_LETTERS);
    TaskSetEnd(BoardNamesEnd);
    x = board_qualities.board_taken[session->players - 1].x;
    y = board_qualities.board_taken[session->players - 1].y;
    for (i = 0; i < session->players; i++) {
        if (session->boards[i] >= FIRST_SPECIAL) {
            frame = 53;
        } else {
            frame = 36;
            if (session->players == 1) {
                frame = 67;
            }
            frame += scene->board[i];
        }
        w->names[i].palette = 0;
        w->names[i].flip = 0;
        w->names[i].x = x;
        w->names[i].y = y;
        w->names[i].bright = OPAQUE;
        w->names[i].frame = frame;
        w->names[i].sheet = sheet;
    }
    if (session->players == 1) {
        w->back.x = 56;
        w->back.y = -88;
        w->back.sheet = sheet;
        w->back.frame = 66;
        if (session->boards[0] >= FIRST_SPECIAL) {
            w->back.x = 80;
        }
    }
    TaskSetStep(BoardNamesDraw);
}

/*
 * @routine 80026D34 BoardNamesDraw
 * WHAT IT DOES: Draws the name of each player's board, where there is one to show.
 * HOW: While a board is chosen the name in the window's middle, else the taken one, which has the plate behind it when it stands at the screen's top. It flashes every other step once the board is taken.
 * Entry: the task. Exit: nothing.
 */
void BoardNamesDraw(ItemNames *w) {
    RiderSelect *scene;
    s16 x;
    s16 y;
    s16 frame;
    s32 i;

    scene = SceneMemory();
    for (i = 0; i < session->players; i++) {
        if (scene->state[i] < CHOOSE_KIND || scene->state[i] == CHOOSE_LEFT || scene->state[i] == CHOOSE_BOARD
            || scene->state[i] > CHOOSE_LEFT) {
            if (!(scene->state[i] >= CHOOSE_KIND && scene->state[i] <= CHOOSE_LEFT)) {
                x = board_qualities.board_taken[session->players - 1].x;
                y = board_qualities.board_taken[session->players - 1].y;
                if (session->players == 1) {
                    frame = scene->board[i] + 67;
                } else {
                    if (session->boards[i] < FIRST_SPECIAL) {
                        frame = scene->board[i] + 36;
                    } else {
                        frame = 53;
                    }
                }
            } else {
                x = board_qualities.board_choice[session->players - 1].x;
                y = board_qualities.board_choice[session->players - 1].y;
                if (scene->rider[i] == SPECIAL_KIND) {
                    frame = scene->board[i] + 44;
                    x = board_qualities.kind_choice[session->players - 1].x;
                } else {
                    frame = scene->board[i] + 36;
                }
            }
            SpritePut(&w->names[i], &w->names[i].x, &w->names[i].y, x, y);
            w->names[i].frame = frame;
            if (scene->state[i] == CHOOSE_BOARD) {
                if (scene->timer[i] & 1) {
                    w->names[i].palette = 0xFF;
                } else {
                    w->names[i].palette = 0;
                }
            } else {
                w->names[i].palette = 0;
            }
            if (y == -88) {
                if (session->boards[i] < FIRST_SPECIAL) {
                    DrawAdd(i + 12, 0, SheetSpriteDrawLit, &w->names[i]);
                    w->back.x = 56;
                    DrawAdd(i + 12, 0, SheetSpriteDraw, &w->back);
                } else {
                    w->back.x = 80;
                    DrawAdd(i + 12, 0, SheetSpriteDraw, &w->back);
                }
            } else {
                DrawAdd(i + 12, 0, SheetSpriteDrawLit, &w->names[i]);
            }
        }
    }
}

/*
 * @routine 80026FC8 BoardNamesEnd
 * WHAT IT DOES: Gives the names' pictures back when their task ends.
 * HOW: Frees the sheet they share.
 * Entry: the task. Exit: nothing.
 */
void BoardNamesEnd(ItemNames *w) {
    w->names[0].sheet = BlockFree(w->names[0].sheet);
}

/*
 * @routine 80026FF4 WindowMarksInit
 * WHAT IT DOES: Sets up the marks that tell the players' windows apart: the task's first run.
 * HOW: One for each player, all at the same place in their windows; a smaller set for three and four players. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the task. Exit: nothing.
 */
void WindowMarksInit(PlayerMarks *w) {
    const SpriteSheet *sheet;
    s16 x;
    s16 y;
    s32 first;
    s32 i;

    if (!TickLast()) {
        return;
    }
    sheet = LoadPacked(FILE_WINDOW_MARKS);
    TaskSetEnd(WindowMarksEnd);
    first = 0;
    if (session->players >= 3) {
        first = 8;
    }
    x = board_qualities.marks[session->players - 1].x;
    y = board_qualities.marks[session->players - 1].y;
    for (i = 0; i < session->players; i++) {
        w->marks[i].x = x;
        w->marks[i].y = y;
        w->marks[i].frame = first + i;
        w->marks[i].sheet = sheet;
    }
    if (((RiderSelect *)SceneMemory())->board_only) {
        w->marks[0].frame = ((RiderSelect *)SceneMemory())->board_only - 1;
    }
    TaskSetStep(WindowMarksDraw);
}

/*
 * @routine 800270B8 WindowMarksDraw
 * WHAT IT DOES: Draws each player's mark in the player's window.
 * HOW: One in each view.
 * Entry: the task. Exit: nothing.
 */
void WindowMarksDraw(PlayerMarks *w) {
    s32 i;

    for (i = 0; i < session->players; i++) {
        DrawAdd(i + 12, 0, SheetSpriteDraw, &w->marks[i]);
    }
}

/*
 * @routine 8002712C WindowMarksEnd
 * WHAT IT DOES: Gives the marks' pictures back when their task ends.
 * HOW: Frees the sheet they share.
 * Entry: the task. Exit: nothing.
 */
void WindowMarksEnd(PlayerMarks *w) {
    w->marks[0].sheet = BlockFree(w->marks[0].sheet);
}

/*
 * @routine 80027158 BoardKindPictureInit
 * WHAT IT DOES: Sets up a picture for the first player's kind of board: the task's first run. Nothing is known to reach it.
 * HOW: Loads the sheet and takes the picture by the kind. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the task. Exit: nothing.
 */
void BoardKindPictureInit(Sprite *w) {
    RiderSelect *scene;
    const SpriteSheet *sheet;

    if (!TickLast()) {
        return;
    }
    scene = SceneMemory();
    sheet = LoadPacked(FILE_SHOP_LETTERS);
    TaskSetEnd(BoardKindPictureEnd);
    w->x = -32;
    w->y = 8;
    w->frame = scene->rider[0] + 22;
    w->sheet = sheet;
    TaskSetStep(BoardKindPictureDraw);
}

/*
 * @routine 800271E4 BoardKindPictureDraw
 * WHAT IT DOES: Draws the picture of the kind while the first player chooses one.
 * HOW: Follows the kind.
 * Entry: the task. Exit: nothing.
 */
void BoardKindPictureDraw(Sprite *w) {
    RiderSelect *scene;

    scene = SceneMemory();
    if (scene->state[0] == CHOOSE_KIND) {
        w->frame = scene->rider[0] + 22;
        DrawAdd(12, 0, SheetSpriteDraw, w);
    }
}

/*
 * @routine 8002723C BoardKindPictureEnd
 * WHAT IT DOES: Gives the picture of the kind back when its task ends.
 * HOW: Frees the sheet.
 * Entry: the task. Exit: nothing.
 */
void BoardKindPictureEnd(Sprite *w) {
    w->sheet = BlockFree(w->sheet);
}

/*
 * @routine 80027268 DropWindowInit
 * WHAT IT DOES: Sets up the window that comes down over a player's own: the task's first run.
 * HOW: It is made of three parts for two players and of two for others. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the task, with its player. Exit: nothing.
 */
void DropWindowInit(HelpWindow *w) {
    const SpriteSheet *sheet;
    s32 count;
    s32 i;

    if (!TickLast()) {
        return;
    }
    sheet = LoadPacked(FILE_SHOP_LETTERS);
    if (session->players == 2) {
        count = 3;
    } else {
        count = 2;
    }
    for (i = 0; i < count; i++) {
        w->parts[i].sheet = sheet;
    }
    TaskSetEnd(DropWindowEnd);
    TaskSetStep(DropWindowWait);
}

/*
 * WHAT IT DOES: Finds how much higher the window waits than on the console's screen.
 * HOW: As much as the player's part of the window reaches further up from its middle, in whole steps of its way.
 * Entry: the task. Exit: the task's higher.
 */
static void DropWindowFindTop(HelpWindow *w) {
    RiderSelect *scene;
    const View *view;
    s32 more;

    scene = SceneMemory();
    view = &scene->grounds[w->player];
    more = view->center_y - view->clip_top + view->top + scene->moved_y[w->player] - DROP_BORDER;
    if (more < 0) {
        more = 0;
    }
    w->higher = (more + DROP_STEPS - 1) / DROP_STEPS * DROP_STEPS;
}

/*
 * @routine 800272FC DropWindowWait
 * WHAT IT DOES: Waits until the window is called for.
 * HOW: Watches the player's state.
 * Entry: the task. Exit: nothing.
 */
void DropWindowWait(HelpWindow *w) {
    RiderSelect *scene;

    scene = SceneMemory();
    if (TickLast() && scene->state[w->player] == CHOOSE_HELP_IN) {
        TaskRunStep(DropWindowPlace);
    }
}

/*
 * @routine 80027348 DropWindowPlace
 * WHAT IT DOES: Puts the parts of the window above the player's own.
 * HOW: One below the other for two players, side by side for others.
 * Entry: the task. Exit: nothing.
 */
void DropWindowPlace(HelpWindow *w) {
    s16 x;
    s16 y;
    s16 step_x;
    s16 step_y;
    s32 first;
    u8 count;
    s32 i;

    if (session->players == 2) {
        x = -88;
        y = -100;
        step_x = 0;
        step_y = 16;
        first = 39;
        count = 3;
    } else {
        x = -56;
        y = -92;
        step_x = 56;
        step_y = 0;
        first = 42;
        count = 2;
    }
    DropWindowFindTop(w);
    for (i = 0; i < count; i++) {
        w->parts[i].x = x + i * step_x;
        w->parts[i].y = y - w->higher + i * step_y;
        w->parts[i].frame = first + i;
        w->parts[i].palette = 12;
        DrawCut(&w->parts[i]);
    }
    TaskSetStep(DropWindowComeDown);
}

/*
 * @routine 80027400 DropWindowComeDown
 * WHAT IT DOES: Lets the window come down and holds it there.
 * HOW: Moves the parts while the player's state says so, and moves the state on when they are in place. When the player is through with it, it goes up again.
 * Entry: the task. Exit: nothing.
 */
void DropWindowComeDown(HelpWindow *w) {
    RiderSelect *scene;
    s16 end;
    s32 speed;
    u8 count;
    s32 i;

    scene = SceneMemory();
    if (session->players == 2) {
        end = -20;
        speed = 20 + w->higher / DROP_STEPS;
        count = 3;
    } else {
        end = -16;
        speed = 19 + w->higher / DROP_STEPS;
        count = 2;
    }
    if (scene->state[w->player] != CHOOSE_HELP_IN) {
        speed = 0;
    }
    for (i = 0; i < count; i++) {
        w->parts[i].y += TickPart(speed);
        DrawAdd(w->player + 12, 0, SheetSpriteDrawPalette, &w->parts[i]);
    }
    if (scene->state[w->player] == CHOOSE_HELP_IN) {
        if (w->parts[0].y == end) {
            scene->state[w->player] = CHOOSE_HELP;
        }
    } else if (TickLast() && scene->state[w->player] == CHOOSE_HELP_OUT) {
        DropWindowFindTop(w);
        TaskSetStep(DropWindowGoUp);
    }
}

/*
 * @routine 80027544 DropWindowGoUp
 * WHAT IT DOES: Lets the window go up again.
 * HOW: Moves the parts until they are out of sight, then opens the player's choice.
 * Entry: the task. Exit: nothing.
 */
void DropWindowGoUp(HelpWindow *w) {
    RiderSelect *scene;
    s16 end;
    s32 speed;
    u8 count;
    s32 i;

    scene = SceneMemory();
    if (session->players == 2) {
        end = -100;
        count = 3;
        speed = -20 - w->higher / DROP_STEPS;
    } else {
        end = -92;
        count = 2;
        speed = -19 - w->higher / DROP_STEPS;
    }
    for (i = 0; i < count; i++) {
        w->parts[i].y += TickPart(speed);
        DrawAdd(w->player + 12, 0, SheetSpriteDrawPalette, &w->parts[i]);
    }
    if (w->parts[0].y == end - w->higher) {
        scene->state[w->player] = CHOOSE_GO;
        TaskSetStep(DropWindowWait);
    }
}

/*
 * @routine 8002764C DropWindowEnd
 * WHAT IT DOES: Gives the window's pictures back when its task ends.
 * HOW: Frees the sheet its parts share.
 * Entry: the task. Exit: nothing.
 */
void DropWindowEnd(HelpWindow *w) {
    w->parts[0].sheet = BlockFree(w->parts[0].sheet);
}

/*
 * @routine 80027678 QualityNumbersInit
 * WHAT IT DOES: Sets up the numbers for a board's three qualities: the task's first run.
 * HOW: Two pictures of digits each for one player, a line of text each for more. The first digit holds the sheet in either case, for its giving back. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the task, with its player. Exit: nothing.
 */
void QualityNumbersInit(QualityNumbers *w) {
    const SpriteSheet *sheet;
    s16 step;
    s32 i;

    if (!TickLast()) {
        return;
    }
    sheet = LettersLoad(0);
    TaskSetEnd(QualityNumbersEnd);
    step = board_qualities.numbers[session->players - 1].step;
    w->digits[0].sheet = sheet;
    for (i = 0; i < KINDS; i++) {
        if (session->players == 1) {
            w->digits[i * 2].x = board_qualities.numbers[session->players - 1].x;
            w->digits[i * 2 + 1].x = board_qualities.numbers[session->players - 1].x + 8;
            w->digits[i * 2].y = board_qualities.numbers[session->players - 1].y + i * step;
            w->digits[i * 2 + 1].y = board_qualities.numbers[session->players - 1].y + i * step;
            w->digits[i * 2].sheet = sheet;
            w->digits[i * 2 + 1].sheet = sheet;
        } else {
            w->lines[i].x = board_qualities.numbers[session->players - 1].x;
            w->lines[i].y = board_qualities.numbers[session->players - 1].y + i * step;
            w->lines[i].palette = 0;
        }
    }
    TaskSetStep(QualityNumbersDraw);
}

/*
 * @routine 800277F4 QualityNumbersDraw
 * WHAT IT DOES: Draws the numbers for the qualities of the board in the window; none while a kind is being chosen.
 * HOW: Writes each as two places, then draws the digits one by one or the text as a line.
 * Entry: the task. Exit: nothing.
 */
void QualityNumbersDraw(QualityNumbers *w) {
    RiderSelect *scene;
    s32 board;
    s32 first;
    s32 i;
    s32 place;

    scene = SceneMemory();
    first = scene->rider[w->player] * BOARDS_IN_KIND;
    board = scene->board[w->player] + first;
    if (scene->state[w->player] != CHOOSE_KIND && scene->state[w->player] != CHOOSE_KIND_MOVED) {
        for (i = 0; i < KINDS; i++) {
            sprintf(w->text[i], "%2d", board_qualities.qualities[board * KINDS + i]);
            if (session->players == 1) {
                for (place = 0; place < 2; place++) {
                    if (w->text[i][place] != ' ') {
                        w->digits[i * 2 + place].frame = w->text[i][place] - '0';
                        DrawAdd(w->player + 8, 7, SheetSpriteDraw, &w->digits[i * 2 + place]);
                    }
                }
            } else {
                w->lines[i].text = w->text[i];
                DrawAdd(w->player + 8, 7, SmallLettersDraw, &w->lines[i]);
            }
        }
    }
}

/*
 * @routine 800279A8 QualityNumbersEnd
 * WHAT IT DOES: Gives the digits' pictures back when their task ends.
 * HOW: Frees the sheet they share.
 * Entry: the task. Exit: nothing.
 */
void QualityNumbersEnd(QualityNumbers *w) {
    w->digits[0].sheet = BlockFree(w->digits[0].sheet);
}

/*
 * @routine 800279D4 ChoiceBackgroundInit
 * WHAT IT DOES: Loads the background of the screen: the task's first run.
 * HOW: Holds its file. It is seen later, so this is done in the last tick of a step.
 * Entry: the task. Exit: nothing.
 */
void ChoiceBackgroundInit(Background *w) {
    if (!TickLast()) {
        return;
    }
    w->file = LoadPacked(FILE_CHOICE_BACKGROUND);
    TaskSetEnd(ChoiceBackgroundEnd);
    TaskSetStep(ChoiceBackgroundSetUp);
}

/*
 * @routine 80027A28 ChoiceBackgroundSetUp
 * WHAT IT DOES: Sets the background up once its file is there.
 * HOW: Has its record filled in from the file.
 * Entry: the task. Exit: nothing.
 */
void ChoiceBackgroundSetUp(Background *w) {
    if (!TickLast()) {
        return;
    }
    TileMapInit(&w->map, w->file);
    TaskSetStep(ChoiceBackgroundSlide);
}

/*
 * @routine 80027A50 ChoiceBackgroundSlide
 * WHAT IT DOES: Draws the background, sliding, over the whole window.
 * HOW: Moves it one to the right and down each step, round in 1024.
 * Entry: the task. Exit: nothing.
 */
void ChoiceBackgroundSlide(Background *w) {
    w->map.x = (w->map.x + TickPart(1)) & 0x3FF;
    w->map.y = (w->map.y + TickPart(1)) & 0x3FF;
    DrawAdd(7, 0, BackdropPatternDraw, &w->map);
}

/*
 * @routine 80027AAC ChoiceBackgroundEnd
 * WHAT IT DOES: Gives the background's file back when its task ends.
 * HOW: Frees it.
 * Entry: the task. Exit: nothing.
 */
void ChoiceBackgroundEnd(Background *w) {
    w->file = BlockFree(w->file);
}

/*
 * @routine 80027AD8 MiddlePictureInit
 * WHAT IT DOES: Sets up a picture in the middle of the screen, three quarters of the size and half seen: the task's first run. Nothing is known to reach it.
 * HOW: Loads the sheet and sets the picture's record. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the task. Exit: nothing.
 */
void MiddlePictureInit(ScaledSprite *w) {
    const SpriteSheet *sheet;

    if (!TickLast()) {
        return;
    }
    sheet = LoadPacked(FILE_SHOP_LETTERS);
    TaskSetEnd(MiddlePictureEnd);
    w->x = 0;
    w->y = 0;
    w->frame = 6;
    w->scale_x = 0x300;
    w->scale_y = 0x300;
    w->turn = 0;
    w->bright = OPAQUE;
    w->flip = 0;
    w->palette = 0;
    w->alpha = 0x80;
    w->sheet = sheet;
    TaskSetStep(MiddlePictureDraw);
}

/*
 * @routine 80027B70 MiddlePictureDraw
 * WHAT IT DOES: Draws the picture in the middle of the screen.
 * HOW: Hands its record to the drawing.
 * Entry: the task. Exit: nothing.
 */
void MiddlePictureDraw(ScaledSprite *w) {
    DrawAdd(12, 7, SheetSpriteDrawScaledFaded, w);
}

/*
 * @routine 80027B9C MiddlePictureEnd
 * WHAT IT DOES: Gives the picture in the middle back when its task ends.
 * HOW: Frees the sheet.
 * Entry: the task. Exit: nothing.
 */
void MiddlePictureEnd(ScaledSprite *w) {
    w->sheet = BlockFree(w->sheet);
}

/*
 * @routine 80027BC8 ChoiceBoardSetLight
 * WHAT IT DOES: Sets the light on a player's board to that of the player's window.
 * HOW: Dim for 1; for 0 bright with a shaded side; bright all over for any other.
 * Entry: the board's task, the player. Exit: nothing.
 */
void ChoiceBoardSetLight(ShownBoard *w, u8 player) {
    RiderSelect *scene;

    scene = SceneMemory();
    if (scene->flash[player] == 1) {
        w->part.light[0] = DIM;
        w->part.light[1] = DIM;
        w->part.light[2] = DIM;
        w->part.shade[0] = DIM;
        w->part.shade[1] = DIM;
        w->part.shade[2] = DIM;
    } else if (scene->flash[player] == 0) {
        w->part.light[0] = 0xFF;
        w->part.light[1] = 0xFF;
        w->part.light[2] = 0xFF;
        w->part.shade[0] = 0x80;
        w->part.shade[1] = 0x80;
        w->part.shade[2] = 0x80;
    } else {
        w->part.light[0] = 0xFF;
        w->part.light[1] = 0xFF;
        w->part.light[2] = 0xFF;
        w->part.shade[0] = 0xFF;
        w->part.shade[1] = 0xFF;
        w->part.shade[2] = 0xFF;
    }
}

/*
 * @routine 80027C44 BoardFirstQuality
 * WHAT IT DOES: Tells a board's first quality.
 * HOW: Reads it from the table of three for each board.
 * Entry: the board. Exit: 1 to 10.
 */
u8 BoardFirstQuality(u8 board) {
    return board_qualities.qualities[board * KINDS];
}

/*
 * @routine 80027C60 BoardSecondQuality
 * WHAT IT DOES: Tells a board's second quality.
 * HOW: Reads it from the table of three for each board.
 * Entry: the board. Exit: 1 to 10.
 */
u8 BoardSecondQuality(u8 board) {
    return board_qualities.qualities[board * KINDS + 1];
}

/*
 * @routine 80027C7C BoardThirdQuality
 * WHAT IT DOES: Tells a board's third quality.
 * HOW: Reads it from the table of three for each board.
 * Entry: the board. Exit: 1 to 10.
 */
u8 BoardThirdQuality(u8 board) {
    return board_qualities.qualities[board * KINDS + 2];
}
