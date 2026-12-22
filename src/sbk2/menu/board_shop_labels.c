/* The signs in the board shop: the arrows beside the row, the name and the
 * level of the board under the cursor, and the question at the end. */
#include "sbk2.h"

#define LETTERS shop_letters_sheet, shop_letters_sheet_end, 0x8A08 /* the shops' names, levels and arrows */

#define SIGNS window_marks_sheet, window_marks_sheet_end, 0x1B48
#define FULL 0xFF
#define FLASH 0xFF
#define SOLD_OUT 0x80      /* added to a board's number once it is bought */
#define BOARD_NUMBER 0x1F
#define COMMON_BOARDS 9    /* three kinds with three levels each */
#define FRAME_KIND 0x1D
#define FRAME_SPECIAL 0x2C /* the names of the special boards */
#define FRAME_LEVEL 0x24
#define FRAME_SPECIAL_BOARD 0x35
#define FRAME_QUESTION 0xD

enum { SHOP_CHOOSE = 1, SHOP_SLIDE = 2, SHOP_PICKED = 3, SHOP_ASK = 4, SHOP_OPENING = 20 };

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
    /* 0x0 */ s16 x;
    /* 0x2 */ s16 y;
    /* 0x4 */ void *sheet;
    /* 0x8 */ u16 frame;
    /* 0xA */ s16 alpha;
    /* 0xC */ u8 flip;
    /* 0xD */ u8 palette; /* another one plus 1, 0 for its own */
} Sprite; /* 0x10 */

typedef struct {
    /* 0x00 */ Sprite arrows[2];
    /* 0x20 */ u8 blink;
} Arrows;

extern u16 special_board_name_widths[]; /* how wide the names of the special boards are */
extern u16 special_board_name_shifts[]; /* and how far they are moved to the left */
extern u8 window_marks_sheet[], window_marks_sheet_end[], shop_letters_sheet[], shop_letters_sheet_end[]; /* in the cartridge */

void SheetSpriteDraw();
void SheetSpriteDrawLit();
void TaskSetStep();
void TaskSetEnd();
void DrawAdd(s32 view, s32 order, void (*draw)(), void *what);

void BoardShopArrowsDraw();
void BoardShopArrowsEnd();
void BoardShopNameDraw();
void BoardShopNameEnd();
void BoardShopLevelDraw();
void BoardShopLevelEnd();
void BoardShopQuestionDraw();
void BoardShopQuestionEnd();

/*
 * @routine 8002FA9C BoardShopArrowsStart
 * WHAT IT DOES: Makes the two arrows beside the row of boards.
 * HOW: Loads the sheet and places both.
 * Entry: the task. Exit: nothing.
 */
void BoardShopArrowsStart(Arrows *a) {
    void *sheet;
    s32 i;

    sheet = LoadPacked(LETTERS);
    TaskSetEnd(BoardShopArrowsEnd);
    for (i = 0; i < 2; i++) {
        a->arrows[i].x = i * 0x60 - 0x40;
        a->arrows[i].y = -0x18;
        a->arrows[i].frame = i;
        a->arrows[i].sheet = sheet;
        a->arrows[i].alpha = FULL;
        a->arrows[i].palette = 0;
        a->arrows[i].flip = 0;
    }
    a->blink = 0;
    TaskSetStep(BoardShopArrowsDraw);
}

/*
 * @routine 8002FB40 BoardShopArrowsDraw
 * WHAT IT DOES: Draws the arrows, which fade out and in while there is a board on that side to choose.
 * HOW: With three or more for sale both do; with two only the one on the side of the other board. The blink counts 32 frames.
 * Entry: the task. Exit: nothing.
 */
void BoardShopArrowsDraw(Arrows *a) {
    Shop *shop;
    s32 i;

    shop = SceneMemory();
    if (shop->state != 0 && shop->state < SHOP_ASK) {
        if (shop->state == SHOP_CHOOSE) {
            a->blink++;
            if (shop->count >= 3) {
                if (a->blink < 0x11) {
                    a->arrows[0].alpha -= 8;
                    a->arrows[1].alpha -= 8;
                } else {
                    a->arrows[0].alpha += 8;
                    a->arrows[1].alpha += 8;
                }
            } else if (shop->count == 2) {
                if (a->blink < 0x11) {
                    if (shop->cursor == 1) {
                        a->arrows[0].alpha -= 8;
                        a->arrows[1].alpha = FULL;
                    } else {
                        a->arrows[0].alpha = FULL;
                        a->arrows[1].alpha -= 8;
                    }
                } else {
                    if (shop->cursor == 1) {
                        a->arrows[0].alpha += 8;
                        a->arrows[1].alpha = FULL;
                    } else {
                        a->arrows[0].alpha = FULL;
                        a->arrows[1].alpha += 8;
                    }
                }
            } else {
                a->blink = 0;
                a->arrows[0].alpha = FULL;
                a->arrows[1].alpha = FULL;
            }
        } else {
            a->blink = 0;
            a->arrows[0].alpha = FULL;
            a->arrows[1].alpha = FULL;
        }
        a->blink &= 0x1F;
        for (i = 0; i < 2; i++) {
            DrawAdd(8, 0, SheetSpriteDrawLit, &a->arrows[i]);
        }
    }
}

/*
 * @routine 8002FCA8 BoardShopArrowsEnd
 * WHAT IT DOES: Gives back the file the arrows used.
 * HOW: Frees it.
 * Entry: the task. Exit: nothing.
 */
void BoardShopArrowsEnd(Arrows *a) {
    a->arrows[0].sheet = BlockFree(a->arrows[0].sheet);
}

/*
 * @routine 8002FCD4 BoardShopNameStart
 * WHAT IT DOES: Makes the name of the board under the cursor.
 * HOW: The common boards share one name for each kind; the special ones have their own, set in the middle by their width.
 * Entry: the task. Exit: nothing.
 */
void BoardShopNameStart(Sprite *s) {
    Shop *shop;
    void *sheet;
    s16 width;
    u8 board;

    shop = SceneMemory();
    sheet = LoadPacked(LETTERS);
    TaskSetEnd(BoardShopNameEnd);
    s->y = -0x18;
    board = shop->boards[shop->cursor];
    if (board < COMMON_BOARDS) {
        s->x = -0x30;
        s->frame = shop->boards[shop->cursor] / 3 + FRAME_KIND;
    } else {
        width = special_board_name_widths[board - COMMON_BOARDS] + 0x18;
        s->x = (0x120 - width) / 2 - special_board_name_shifts[board - COMMON_BOARDS] - 0x96;
        s->frame = board + (FRAME_SPECIAL - COMMON_BOARDS);
    }
    s->alpha = FULL;
    s->flip = 0;
    s->palette = 0;
    s->sheet = sheet;
    TaskSetStep(BoardShopNameDraw);
}

/*
 * @routine 8002FDFC BoardShopNameDraw
 * WHAT IT DOES: Draws the name of the board under the cursor, unless it is sold or the row slides.
 * HOW: Places it as BoardShopNameStart does; once the board is picked the name flashes in every other frame.
 * Entry: the task. Exit: nothing.
 */
void BoardShopNameDraw(Sprite *s) {
    Shop *shop;
    s16 width;
    u8 board;

    shop = SceneMemory();
    board = shop->boards[shop->cursor];
    if (board < SOLD_OUT) {
        if (shop->state != 0 && shop->state != SHOP_SLIDE) {
            board &= BOARD_NUMBER;
            if (board < COMMON_BOARDS) {
                s->x = -0x30;
                s->frame = board / 3 + FRAME_KIND;
            } else {
                width = special_board_name_widths[board - COMMON_BOARDS] + 0x18;
                s->x = (0x120 - width) / 2 - special_board_name_shifts[board - COMMON_BOARDS] - 0x96;
                s->frame = board + (FRAME_SPECIAL - COMMON_BOARDS);
            }
            if (shop->state == SHOP_PICKED) {
                if (shop->timer & 1) {
                    s->palette = FLASH;
                } else {
                    s->palette = 0;
                }
            }
            DrawAdd(8, 0, SheetSpriteDrawLit, s);
        }
    }
}

/*
 * @routine 8002FF28 BoardShopNameEnd
 * WHAT IT DOES: Gives back the file the name used.
 * HOW: Frees it.
 * Entry: the task. Exit: nothing.
 */
void BoardShopNameEnd(Sprite *s) {
    s->sheet = BlockFree(s->sheet);
}

/*
 * @routine 8002FF54 BoardShopLevelStart
 * WHAT IT DOES: Makes the level of the board under the cursor.
 * HOW: Level 1 to 3 stands right of the kind; the special boards have one word instead, right of their name.
 * Entry: the task. Exit: nothing.
 */
void BoardShopLevelStart(Sprite *s) {
    Shop *shop;
    void *sheet;
    s16 width;

    shop = SceneMemory();
    sheet = LoadPacked(LETTERS);
    TaskSetEnd(BoardShopLevelEnd);
    s->y = -0x18;
    if (shop->boards[shop->cursor] < COMMON_BOARDS) {
        s->frame = shop->boards[shop->cursor] % 3 + FRAME_LEVEL;
        s->x = 0x12;
    } else {
        width = special_board_name_widths[shop->boards[shop->cursor] - COMMON_BOARDS] + 0x18;
        s->x = special_board_name_widths[shop->boards[shop->cursor] - COMMON_BOARDS] + (0x120 - width) / 2 - 0x96;
        s->frame = FRAME_SPECIAL_BOARD;
    }
    s->alpha = FULL;
    s->flip = 0;
    s->palette = 0;
    s->sheet = sheet;
    TaskSetStep(BoardShopLevelDraw);
}

/*
 * @routine 8003006C BoardShopLevelDraw
 * WHAT IT DOES: Draws the level of the board under the cursor, unless it is sold or the row slides.
 * HOW: Places it as BoardShopLevelStart does; once the board is picked it flashes in every other frame.
 * Entry: the task. Exit: nothing.
 */
void BoardShopLevelDraw(Sprite *s) {
    Shop *shop;
    s16 width;
    u8 board;

    shop = SceneMemory();
    board = shop->boards[shop->cursor];
    if (board < SOLD_OUT) {
        if (shop->state != 0 && shop->state != SHOP_SLIDE) {
            if (board < COMMON_BOARDS) {
                s->x = 0x12;
                s->frame = (board & BOARD_NUMBER) % 3 + FRAME_LEVEL;
            } else {
                width = special_board_name_widths[board - COMMON_BOARDS] + 0x18;
                s->x = special_board_name_widths[board - COMMON_BOARDS] + (0x120 - width) / 2 - 0x96;
                s->frame = FRAME_SPECIAL_BOARD;
            }
            if (shop->state == SHOP_PICKED) {
                if (shop->timer & 1) {
                    s->palette = FLASH;
                } else {
                    s->palette = 0;
                }
            }
            DrawAdd(8, 0, SheetSpriteDrawLit, s);
        }
    }
}

/*
 * @routine 80030194 BoardShopLevelEnd
 * WHAT IT DOES: Gives back the file the level used.
 * HOW: Frees it.
 * Entry: the task. Exit: nothing.
 */
void BoardShopLevelEnd(Sprite *s) {
    s->sheet = BlockFree(s->sheet);
}

/*
 * @routine 800301C0 BoardShopQuestionStart
 * WHAT IT DOES: Makes the sign that asks whether to buy the board.
 * HOW: Loads its sheet and places it.
 * Entry: the task. Exit: nothing.
 */
void BoardShopQuestionStart(Sprite *s) {
    void *sheet;

    sheet = LoadPacked(SIGNS);
    TaskSetEnd(BoardShopQuestionEnd);
    s->x = -0x2C;
    s->y = -0x14;
    s->frame = FRAME_QUESTION;
    s->sheet = sheet;
    TaskSetStep(BoardShopQuestionDraw);
}

/*
 * @routine 80030238 BoardShopQuestionDraw
 * WHAT IT DOES: Draws the sign that asks whether to buy the board, while the shop asks.
 * HOW: Looks at the shop's state.
 * Entry: the task. Exit: nothing.
 */
void BoardShopQuestionDraw(Sprite *s) {
    Shop *shop;

    shop = SceneMemory();
    if (shop->state == SHOP_ASK) {
        DrawAdd(8, 7, SheetSpriteDraw, s);
    }
}

/*
 * @routine 80030280 BoardShopQuestionEnd
 * WHAT IT DOES: Gives back the file the sign used.
 * HOW: Frees it.
 * Entry: the task. Exit: nothing.
 */
void BoardShopQuestionEnd(Sprite *s) {
    s->sheet = BlockFree(s->sheet);
}
