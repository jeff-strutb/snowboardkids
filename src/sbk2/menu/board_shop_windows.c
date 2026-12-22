/* The windows of the board shop: how good the board under the cursor is, the
 * sign that there is none left, and what the shopkeeper says. The list of the
 * boards for sale is made here too. */
#include "sbk2.h"

#define FRAMES shop_frames_sheet, shop_frames_sheet_end, 0x1548 /* the corners and signs of the windows */
#define SHOP_SLIDE 2
#define SHOP_OPENING 20
#define SOLD_OUT 0x80
#define FRAME_STRENGTHS 4
#define FRAME_NONE_LEFT 5

typedef struct {
    /* 0x000 */ u8 pad000[0xDA];
    /* 0x0DA */ u16 id;
    /* 0x0DC */ u8 pad0DC[0xFC];
} View; /* 0x1D8 */

/* the scene's memory, in board_shop_scene.c */
typedef struct {
    /* 0x000 */ View views[3];
    /* 0x588 */ void *files[6];
    /* 0x5A0 */ Xform turned;
    /* 0x5C0 */ u16 timer;
    /* 0x5C2 */ u16 turn;
    /* 0x5C4 */ u8 pad5C4;
    /* 0x5C5 */ u8 state;
    /* 0x5C6 */ u8 scroll;    /* 1 to the left, 2 to the right */
    /* 0x5C7 */ u8 arrived;   /* how many boards have finished sliding */
    /* 0x5C8 */ s8 cursor;
    /* 0x5C9 */ u8 count;
    /* 0x5CA */ u8 boards[12]; /* the ones for sale, 0x80 added once sold */
    /* 0x5D6 */ u8 talk;      /* what the shopkeeper has to say, 0 once said */
    /* 0x5D7 */ u8 rows_open; /* how far the window of the board's strengths is open */
    /* 0x5D8 */ u8 greeting;  /* the shopkeeper's words are shown */
} Shop; /* 0x5E0 */

typedef struct {
    /* 0x00 */ u8 pad00[0x30];
    /* 0x30 */ u8 boards[18];  /* the design each board has, 0 for one that is not owned */
    /* 0x42 */ u8 extras[9];   /* special boards the shop has besides */
} SaveData;

typedef struct {
    /* 0x0 */ s16 x;
    /* 0x2 */ s16 y;
    /* 0x4 */ void *sheet;
    /* 0x8 */ u16 frame;
    /* 0xA */ u8 palette;
} Glyph; /* 0xC */

typedef struct {
    /* 0x0 */ s16 x;
    /* 0x2 */ s16 y;
    /* 0x4 */ s16 color;
    /* 0x8 */ u8 *text;
} TextLine; /* 0xC */

typedef struct {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ u16 *text;
    /* 0x08 */ void *font;
    /* 0x0C */ s16 shade;
    /* 0x0E */ s16 alpha;
    /* 0x10 */ u8 color;
} Words;

typedef struct {
    /* 0x00 */ void *paper;
    /* 0x04 */ Glyph head;
    /* 0x10 */ TextLine lines[3];
    /* 0x34 */ s16 x;
    /* 0x36 */ s16 y;
    /* 0x38 */ u8 texts[3][3];
} Strengths;

typedef struct {
    /* 0x00 */ Glyph corners[4];
    /* 0x30 */ Words words;
} Greeting;

extern u16 board_shop_greeting[];     /* the shopkeeper's words */
extern SaveData *saved_game;
extern u8 shop_frames_sheet[], shop_frames_sheet_end[]; /* in the cartridge */

void SheetSpriteDraw();
u8 BoardFirstQuality(u8 board);
u8 BoardSecondQuality(u8 board);
u8 BoardThirdQuality(u8 board);
void LettersDrawLine();
void *LettersLoad(u8 which);
void *CourseThingsLoadFirstSmall(void);
void SmallLettersDraw();
void TaskSetStep();
void TaskSetEnd();
void WindowFrameDraw(void *paper, s16 x, s16 y, s16 columns, s16 rows, u8 unk5, u8 unk6, u8 unk7, u8 unk8, u8 unk9);
void DrawAdd(s32 view, s32 order, void (*draw)(), void *what);

void BoardShopStrengthsDraw();
void BoardShopStrengthsEnd();
void BoardShopSoldDraw();
void BoardShopSoldEnd();
void BoardShopGreetingDraw();
void BoardShopGreetingEnd();

/*
 * @routine 80030694 BoardShopStrengthsStart
 * WHAT IT DOES: Makes the window that tells how good the board under the cursor is.
 * HOW: Loads its paper and its heading and places three lines for numbers.
 * Entry: the task. Exit: nothing.
 */
void BoardShopStrengthsStart(Strengths *w) {
    void *sheet;
    s32 i;

    SceneMemory();
    w->paper = CourseThingsLoadFirstSmall();
    sheet = LoadPacked(FRAMES);
    TaskSetEnd(BoardShopStrengthsEnd);
    w->x = -0x24;
    w->y = 0;
    w->head.x = -0x24;
    w->head.y = 0x1C;
    w->head.sheet = sheet;
    w->head.frame = FRAME_STRENGTHS;
    for (i = 0; i < 3; i++) {
        w->lines[i].x = 0xC;
        w->lines[i].y = i * 8 + 0x1C;
        w->lines[i].text = w->texts[i];
        w->lines[i].color = 0;
    }
    TaskSetStep(BoardShopStrengthsDraw);
}

/*
 * @routine 80030764 BoardShopStrengthsDraw
 * WHAT IT DOES: Draws the window with the three strengths of the board under the cursor.
 * HOW: The paper opens row by row as the shop counts; the heading and the numbers are left out for a board that is sold, the numbers also while the row slides.
 * Entry: the task. Exit: nothing.
 */
void BoardShopStrengthsDraw(Strengths *w) {
    u8 unused;
    s32 i;
    u32 board;
    Shop *shop;

    shop = SceneMemory();
    w->y = 0x30 - shop->rows_open * 8;
    WindowFrameDraw(w->paper, w->x, w->y, 4, shop->rows_open, 0, 0x20, 0xB0, 8, 0);
    if (shop->state != SHOP_OPENING) {
        board = shop->boards[shop->cursor];
        if (board < SOLD_OUT) {
            DrawAdd(8, 1, SheetSpriteDraw, &w->head);
        }
        if (shop->state != SHOP_SLIDE) {
            if (board < SOLD_OUT) {
                sprintf(w->texts[0], "%2d", BoardFirstQuality(board));
                sprintf(w->texts[1], "%2d", BoardSecondQuality(board));
                sprintf(w->texts[2], "%2d", BoardThirdQuality(board));
                i = 0;
                do {
                    DrawAdd(8, 1, SmallLettersDraw, &w->lines[i]);
                    i++;
                } while (3 > i);
            }
        }
    }
}

/*
 * @routine 800308C4 BoardShopStrengthsEnd
 * WHAT IT DOES: Gives back the paper and the sheet of the window.
 * HOW: Frees them.
 * Entry: the task. Exit: nothing.
 */
void BoardShopStrengthsEnd(Strengths *w) {
    w->paper = BlockFree(w->paper);
    w->head.sheet = BlockFree(w->head.sheet);
}

/*
 * @routine 800308FC BoardShopSoldStart
 * WHAT IT DOES: Makes the sign that a board is sold.
 * HOW: Loads its sheet and places it in the middle.
 * Entry: the task. Exit: nothing.
 */
void BoardShopSoldStart(Glyph *s) {
    void *sheet;

    sheet = LoadPacked(FRAMES);
    TaskSetEnd(BoardShopSoldEnd);
    s->x = -0x2C;
    s->y = -0x18;
    s->sheet = sheet;
    s->frame = FRAME_NONE_LEFT;
    TaskSetStep(BoardShopSoldDraw);
}

/*
 * @routine 80030974 BoardShopSoldDraw
 * WHAT IT DOES: Draws the sign when the board under the cursor is sold or the shop has none at all.
 * HOW: Looks at the board's number and at the count.
 * Entry: the task. Exit: nothing.
 */
void BoardShopSoldDraw(Glyph *s) {
    Shop *shop;

    shop = SceneMemory();
    if (shop->boards[shop->cursor] >= SOLD_OUT || shop->count == 0) {
        DrawAdd(8, 1, SheetSpriteDraw, s);
    }
}

/*
 * @routine 800309D4 BoardShopSoldEnd
 * WHAT IT DOES: Gives back the file the sign used.
 * HOW: Frees it.
 * Entry: the task. Exit: nothing.
 */
void BoardShopSoldEnd(Glyph *s) {
    s->sheet = BlockFree(s->sheet);
}

/*
 * @routine 80030A00 BoardShopGreetingStart
 * WHAT IT DOES: Makes the window with the shopkeeper's words.
 * HOW: Four pieces of a frame and the text over them.
 * Entry: the task. Exit: nothing.
 */
void BoardShopGreetingStart(Greeting *w) {
    void *sheet;
    void *font;
    s32 i;

    sheet = LoadPacked(FRAMES);
    font = LettersLoad(1);
    TaskSetEnd(BoardShopGreetingEnd);
    for (i = 0; i < 4; i++) {
        w->corners[i].x = (i & 1) * 0x80 - 0x80;
        w->corners[i].y = i / 2 * 0x10 - 0x66;
        w->corners[i].sheet = sheet;
        w->corners[i].frame = i;
    }
    w->words.x = -0x68;
    w->words.y = -0x60;
    w->words.text = board_shop_greeting;
    w->words.shade = 0xFF;
    w->words.alpha = 0xFF;
    w->words.font = font;
    w->words.color = 5;
    TaskSetStep(BoardShopGreetingDraw);
}

/*
 * @routine 80030AEC BoardShopGreetingDraw
 * WHAT IT DOES: Draws the window with the shopkeeper's words while he greets the player.
 * HOW: Asks for the text once with each of the four pieces, so it is drawn four times.
 * Entry: the task. Exit: nothing.
 */
void BoardShopGreetingDraw(Greeting *w) {
    Shop *shop;
    s32 i;

    shop = SceneMemory();
    if (shop->greeting != 0) {
        for (i = 0; i < 4; i++) {
            DrawAdd(8, 0, SheetSpriteDraw, &w->corners[i]);
            DrawAdd(8, 1, LettersDrawLine, &w->words);
        }
    }
}

/*
 * @routine 80030B70 BoardShopGreetingEnd
 * WHAT IT DOES: Gives back the frame and the font of the shopkeeper's window.
 * HOW: Frees them.
 * Entry: the task. Exit: nothing.
 */
void BoardShopGreetingEnd(Greeting *w) {
    w->corners[0].sheet = BlockFree(w->corners[0].sheet);
    w->words.font = BlockFree(w->words.font);
}

/*
 * @routine 80030BA8 BoardShopListBoards
 * WHAT IT DOES: Lists the boards that are for sale.
 * HOW: Of each kind the lowest level the player does not own, then the special boards the shop has got and he has not.
 * Entry: the list, room for 12. Exit: how many there are.
 */
u8 BoardShopListBoards(u8 *boards) {
    s32 count;
    s32 i;
    s32 level;
    u8 extra;

    count = 0;
    for (i = 0; i < 12; i++) {
        boards[i] = 0;
    }
    for (i = 0; i < 3; i++) {
        for (level = 0; level < 3; level++) {
            if (saved_game->boards[i * 3 + level] == 0) {
                boards[count] = i * 3 + level;
                count++;
                break;
            }
        }
    }
    for (i = 0; i < 9; i++) {
        extra = saved_game->extras[i];
        if (extra != 0 && saved_game->boards[extra] == 0) {
            boards[count] = extra;
            count++;
        }
    }
    return count;
}
