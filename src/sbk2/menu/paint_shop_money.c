/* The player's money, as the paint shop shows it. */
#include "sbk2.h"

#define DIGITS number_letters_file, number_letters_file_end, 0x508
#define MONEY_SIGN coin_file, coin_file_end, 0x388
#define CHEAPEST 100 /* the lowest price in the shops */

enum { RED = 1, WHITE = 2 }; /* the digits' palettes */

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

extern Game *session;
extern u8 coin_file[], coin_file_end[], number_letters_file[], number_letters_file_end[]; /* in the cartridge */

void SheetSpriteDrawPalette();
void TaskSetStep();
void TaskSetEnd();
void DrawAdd(s32 view, s32 order, void (*draw)(), void *what);

void PaintShopMoneyDraw();
void PaintShopMoneyEnd();

/*
 * @routine 80032330 PaintShopMoneyStart
 * WHAT IT DOES: Makes the player's money in the paint shop: seven digits and the sign before them.
 * HOW: Loads both sheets and places them in the lower right.
 * Entry: the task. Exit: nothing.
 */
void PaintShopMoneyStart(Money *t) {
    void *digits;
    void *sign;
    s32 i;

    digits = LoadPacked(DIGITS);
    sign = LoadPacked(MONEY_SIGN);
    TaskSetEnd(PaintShopMoneyEnd);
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
    TaskSetStep(PaintShopMoneyDraw);
}

/*
 * @routine 800323FC PaintShopMoneyDraw
 * WHAT IT DOES: Draws the player's money, in red when nothing in the shops can be had for it.
 * HOW: Writes the number and draws a digit for each character that is not a space.
 * Entry: the task. Exit: nothing.
 */
void PaintShopMoneyDraw(Money *t) {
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
            DrawAdd(9, 7, SheetSpriteDrawPalette, &t->digits[i]);
        }
    }
    DrawAdd(9, 7, SheetSpriteDrawPalette, &t->sign);
}

/*
 * @routine 80032504 PaintShopMoneyEnd
 * WHAT IT DOES: Gives back the two sheets of the money.
 * HOW: Frees them.
 * Entry: the task. Exit: nothing.
 */
void PaintShopMoneyEnd(Money *t) {
    t->digits[0].sheet = BlockFree(t->digits[0].sheet);
    t->sign.sheet = BlockFree(t->sign.sheet);
}
