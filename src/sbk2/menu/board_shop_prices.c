/* The player's money and the price of the board under the cursor, in the board
 * shop. */
#include "sbk2.h"

#define DIGITS number_letters_file, number_letters_file_end, 0x508
#define MONEY_SIGN coin_file, coin_file_end, 0x388
#define CHEAPEST 100 /* the lowest price in the shops */

enum { RED = 1, WHITE = 2 }; /* the digits' palettes */

#define SHOP_OPENING 20
#define SOLD_OUT 0x80
#define BOARD_NUMBER 0x1F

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
    /* 0x00 */ s32 money;
} Game;

typedef struct {
    /* 0x0 */ s16 x;
    /* 0x2 */ s16 y;
    /* 0x4 */ void *sheet;
    /* 0x8 */ u16 frame;
    /* 0xA */ u8 palette;
} Glyph; /* 0xC */

typedef struct {
    /* 0x00 */ Glyph digits[7];
    /* 0x54 */ Glyph sign;
    /* 0x60 */ u8 text[8];
} Money;

typedef struct {
    /* 0x00 */ Glyph digits[6];
    /* 0x48 */ u8 pad48[0x18];
    /* 0x60 */ u8 text[8];
} Price;

extern s32 board_prices[]; /* what each board costs */
extern Game *session;
extern u8 coin_file[], coin_file_end[], number_letters_file[], number_letters_file_end[]; /* in the cartridge */

void SheetSpriteDrawPalette();
void TaskSetStep();
void TaskSetEnd();
void DrawAdd(s32 view, s32 order, void (*draw)(), void *what);

void BoardShopMoneyDraw();
void BoardShopMoneyEnd();
void BoardShopPriceDraw();
void BoardShopPriceEnd();

/*
 * @routine 800302AC BoardShopMoneyStart
 * WHAT IT DOES: Makes the player's money in the board shop: seven digits and the sign before them.
 * HOW: Loads both sheets and places them in the lower right.
 * Entry: the task. Exit: nothing.
 */
void BoardShopMoneyStart(Money *t) {
    void *digits;
    void *sign;
    s32 i;

    digits = LoadPacked(DIGITS);
    sign = LoadPacked(MONEY_SIGN);
    TaskSetEnd(BoardShopMoneyEnd);
    for (i = 0; i < 7; i++) {
        t->digits[i].x = i * 8 + 0x48;
        t->digits[i].y = 0x58;
        t->digits[i].sheet = digits;
    }
    t->sign.x = 0x38;
    t->sign.y = 0x58;
    t->sign.frame = 0;
    t->sign.palette = 0;
    t->sign.sheet = sign;
    TaskSetStep(BoardShopMoneyDraw);
}

/*
 * @routine 80030378 BoardShopMoneyDraw
 * WHAT IT DOES: Draws the player's money, in red when nothing in the shops can be had for it.
 * HOW: Writes the number and draws a digit for each character that is not a space.
 * Entry: the task. Exit: nothing.
 */
void BoardShopMoneyDraw(Money *t) {
    s32 i;

    if (session->money < CHEAPEST) {
        for (i = 0; i < 7; i++) {
            t->digits[i].palette = RED;
        }
    } else {
        for (i = 0; i < 7; i++) {
            t->digits[i].palette = WHITE;
        }
    }
    sprintf(t->text, "%7d", session->money);
    for (i = 0; i < 7; i++) {
        if (t->text[i] != ' ') {
            t->digits[i].frame = t->text[i] - '0';
            DrawAdd(8, 0, SheetSpriteDrawPalette, &t->digits[i]);
        }
    }
    DrawAdd(8, 0, SheetSpriteDrawPalette, &t->sign);
}

/*
 * @routine 80030480 BoardShopMoneyEnd
 * WHAT IT DOES: Gives back the two sheets of the money.
 * HOW: Frees them.
 * Entry: the task. Exit: nothing.
 */
void BoardShopMoneyEnd(Money *t) {
    t->digits[0].sheet = BlockFree(t->digits[0].sheet);
    t->sign.sheet = BlockFree(t->sign.sheet);
}

/*
 * @routine 800304B8 BoardShopPriceStart
 * WHAT IT DOES: Makes the price of the board under the cursor: six digits.
 * HOW: Loads the sheet and places them.
 * Entry: the task. Exit: nothing.
 */
void BoardShopPriceStart(Price *t) {
    void *sheet;
    s32 i;

    sheet = LoadPacked(DIGITS);
    TaskSetEnd(BoardShopPriceEnd);
    for (i = 0; i < 6; i++) {
        t->digits[i].x = i * 8 - 0x1C;
        t->digits[i].y = 0x38;
        t->digits[i].sheet = sheet;
    }
    TaskSetStep(BoardShopPriceDraw);
}

/*
 * @routine 80030540 BoardShopPriceDraw
 * WHAT IT DOES: Draws the price of the board under the cursor, in red when the player cannot pay it.
 * HOW: Not while the shop opens and not for a board that is sold; draws a digit for each character that is not a space.
 * Entry: the task. Exit: nothing.
 */
void BoardShopPriceDraw(Price *t) {
    Shop *shop;
    s32 price;
    s32 i;
    u8 board;

    shop = SceneMemory();
    if (shop->state != SHOP_OPENING) {
        board = shop->boards[shop->cursor];
        if (board < SOLD_OUT) {
            price = board_prices[board & BOARD_NUMBER];
            if (session->money < price) {
                for (i = 0; i < 6; i++) {
                    t->digits[i].palette = RED;
                }
            } else {
                for (i = 0; i < 6; i++) {
                    t->digits[i].palette = WHITE;
                }
            }
            sprintf(t->text, "%6d", price);
            for (i = 0; i < 6; i++) {
                if (t->text[i] != ' ') {
                    t->digits[i].frame = t->text[i] - '0';
                    DrawAdd(8, 0, SheetSpriteDrawPalette, &t->digits[i]);
                }
            }
        }
    }
}

/*
 * @routine 80030668 BoardShopPriceEnd
 * WHAT IT DOES: Gives back the file the price used.
 * HOW: Frees it.
 * Entry: the task. Exit: nothing.
 */
void BoardShopPriceEnd(Price *t) {
    t->digits[0].sheet = BlockFree(t->digits[0].sheet);
}
