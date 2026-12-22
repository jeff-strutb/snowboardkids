/* The player's money and the price of the board under the cursor, in the board
 * shop. */
#include "sbk2.h"
#include "shop.h"

#define CHEAPEST 100 /* the lowest price in the shops */

enum { RED = 1, WHITE = 2 }; /* the digits' palettes */

#define SHOP_OPENING 20
#define SOLD_OUT 0x80
#define BOARD_NUMBER 0x1F

typedef struct Price {
    /* 0x00 */ Sprite digits[6];
    /* 0x60 */ char text[8];
} Price;
TASK_FITS(Price);

extern s32 board_prices[]; /* what each board costs */

/*
 * @routine 800302AC BoardShopMoneyStart
 * WHAT IT DOES: Makes the player's money in the board shop: seven digits and the sign before them.
 * HOW: Loads both sheets and places them in the lower right.
 * Entry: the task. Exit: nothing.
 */
void BoardShopMoneyStart(ShopMoney *t) {
    const SpriteSheet *digits;
    const SpriteSheet *sign;
    s32 i;

    digits = LoadPacked(FILE_NUMBER_LETTERS);
    sign = LoadPacked(FILE_COIN_PICTURE);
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
void BoardShopMoneyDraw(ShopMoney *t) {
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
void BoardShopMoneyEnd(ShopMoney *t) {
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
    const SpriteSheet *sheet;
    s32 i;

    sheet = LoadPacked(FILE_NUMBER_LETTERS);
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
