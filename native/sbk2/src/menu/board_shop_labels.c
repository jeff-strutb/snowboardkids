/* The signs in the board shop: the arrows beside the row, the name and the
 * level of the board under the cursor, and the question at the end. */
#include "sbk2.h"
#include "shop.h"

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
enum { TAP_A = 0x8000, TAP_LEFT = 0x200, TAP_RIGHT = 0x100 };

extern u16 special_board_name_widths[]; /* how wide the names of the special boards are */
extern u16 special_board_name_shifts[]; /* and how far they are moved to the left */

/*
 * @routine 8002FA9C BoardShopArrowsStart
 * WHAT IT DOES: Makes the two arrows beside the row of boards.
 * HOW: Loads the sheet and places both.
 * Entry: the task. Exit: nothing.
 */
void BoardShopArrowsStart(ShopArrows *a) {
    const SpriteSheet *sheet;
    s32 i;

    sheet = LoadPacked(FILE_SHOP_LETTERS);
    TaskSetEnd(BoardShopArrowsEnd);
    for (i = 0; i < 2; i++) {
        a->arrows[i].x = i * 0x60 - 0x40;
        a->arrows[i].y = -0x18;
        a->arrows[i].frame = i;
        a->arrows[i].sheet = sheet;
        a->arrows[i].bright = FULL;
        a->arrows[i].palette = 0;
        a->arrows[i].flip = 0;
    }
    a->blink = 0;
    TaskSetStep(BoardShopArrowsDraw);
}

/*
 * @routine 8002FB40 BoardShopArrowsDraw
 * WHAT IT DOES: Draws the arrows, which fade out and in while there is a board on that side to choose.
 * HOW: With three or more for sale both do; with two only the one on the side of the other board. The blink counts 32 steps, the light changes in every tick.
 * Entry: the task. Exit: nothing.
 */
void BoardShopArrowsDraw(ShopArrows *a) {
    Shop *shop;
    s32 change;
    s32 i;

    shop = SceneMemory();
    if (shop->state != 0 && shop->state < SHOP_ASK) {
        if (shop->state == SHOP_CHOOSE && shop->count >= 2) {
            if (TickWhole()) {
                a->blink++;
            }
            change = TickPart(a->blink < 0x11 ? -8 : 8);
            for (i = 0; i < 2; i++) {
                if (shop->count >= 3 || i != shop->cursor) {
                    a->arrows[i].bright += change;
                } else {
                    a->arrows[i].bright = FULL;
                }
            }
        } else {
            a->blink = 0;
            a->arrows[0].bright = FULL;
            a->arrows[1].bright = FULL;
        }
        if (TickLast()) {
            a->blink &= 0x1F;
        }
        for (i = 0; i < 2; i++) {
            DrawAdd(8, 0, SheetSpriteDrawLit, &a->arrows[i]);
        }
        if (shop->state == SHOP_CHOOSE) {       /* an arrow and the board beyond it */
            if (shop->count >= 3 || shop->cursor != 0) {
                TapButton(8, -112, -0x40, 64, 112, TAP_LEFT);
            }
            if (shop->count >= 3 || shop->cursor == 0) {
                TapButton(8, 32, -0x40, 82, 112, TAP_RIGHT);
            }
        }
    }
}

/*
 * @routine 8002FCA8 BoardShopArrowsEnd
 * WHAT IT DOES: Gives back the file the arrows used.
 * HOW: Frees it.
 * Entry: the task. Exit: nothing.
 */
void BoardShopArrowsEnd(ShopArrows *a) {
    a->arrows[0].sheet = BlockFree(a->arrows[0].sheet);
}

/*
 * @routine 8002FCD4 BoardShopNameStart
 * WHAT IT DOES: Makes the name of the board under the cursor.
 * HOW: The common boards share one name for each kind; the special ones have their own, set in the middle by their width.
 * Entry: the task. Exit: nothing.
 */
void BoardShopNameStart(LitSprite *s) {
    Shop *shop;
    const SpriteSheet *sheet;
    s16 width;
    u8 board;

    shop = SceneMemory();
    sheet = LoadPacked(FILE_SHOP_LETTERS);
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
    s->bright = FULL;
    s->flip = 0;
    s->palette = 0;
    s->sheet = sheet;
    TaskSetStep(BoardShopNameDraw);
}

/*
 * @routine 8002FDFC BoardShopNameDraw
 * WHAT IT DOES: Draws the name of the board under the cursor, unless it is sold or the row slides.
 * HOW: Places it as BoardShopNameStart does; once the board is picked the name flashes in every other step.
 * Entry: the task. Exit: nothing.
 */
void BoardShopNameDraw(LitSprite *s) {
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
void BoardShopNameEnd(LitSprite *s) {
    s->sheet = BlockFree(s->sheet);
}

/*
 * @routine 8002FF54 BoardShopLevelStart
 * WHAT IT DOES: Makes the level of the board under the cursor.
 * HOW: Level 1 to 3 stands right of the kind; the special boards have one word instead, right of their name.
 * Entry: the task. Exit: nothing.
 */
void BoardShopLevelStart(LitSprite *s) {
    Shop *shop;
    const SpriteSheet *sheet;
    s16 width;

    shop = SceneMemory();
    sheet = LoadPacked(FILE_SHOP_LETTERS);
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
    s->bright = FULL;
    s->flip = 0;
    s->palette = 0;
    s->sheet = sheet;
    TaskSetStep(BoardShopLevelDraw);
}

/*
 * @routine 8003006C BoardShopLevelDraw
 * WHAT IT DOES: Draws the level of the board under the cursor, unless it is sold or the row slides.
 * HOW: Places it as BoardShopLevelStart does; once the board is picked it flashes in every other step.
 * Entry: the task. Exit: nothing.
 */
void BoardShopLevelDraw(LitSprite *s) {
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
void BoardShopLevelEnd(LitSprite *s) {
    s->sheet = BlockFree(s->sheet);
}

/*
 * @routine 800301C0 BoardShopQuestionStart
 * WHAT IT DOES: Makes the sign that asks whether to buy the board.
 * HOW: Loads its sheet and places it.
 * Entry: the task. Exit: nothing.
 */
void BoardShopQuestionStart(Sprite *s) {
    const SpriteSheet *sheet;

    sheet = LoadPacked(FILE_WINDOW_MARKS);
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
 * HOW: Looks at the shop's state. It is there whatever is for sale, so it also names the board that can be tapped.
 * Entry: the task. Exit: nothing.
 */
void BoardShopQuestionDraw(Sprite *s) {
    Shop *shop;

    shop = SceneMemory();
    if (shop->state == SHOP_CHOOSE) {
        TapButton(8, -46, -0x40, 76, 0x90, TAP_A);      /* the board in the middle and what is written about it */
    }
    if (shop->state == SHOP_ASK) {
        DrawAdd(8, 7, SheetSpriteDraw, s);
        TapButton(8, s->x, s->y, 88, 40, TAP_A);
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
