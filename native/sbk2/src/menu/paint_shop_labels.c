/* The signs in the paint shop: the arrows, the kind and the level of the board
 * on show, and the question at the end. */
#include "sbk2.h"
#include "shop.h"

#define FULL 0xFF
#define FLASH 0xFF
#define FRAME_KIND 0x1D
#define FRAME_LEVEL 0x24
#define FRAME_QUESTION 0xD
#define KIND_LINE -0x18
#define LEVEL_LINE 8

/* PaintShop.state, as far as the signs look at it */
enum {
    PAINT_KIND = 2, PAINT_NEXT_KIND = 3, PAINT_KIND_TAKEN = 4, PAINT_LEVEL = 5, PAINT_NEXT_LEVEL = 6,
    PAINT_LEVEL_TAKEN = 7, PAINT_DESIGN = 15, PAINT_ASK = 25
};
enum { TAP_A = 0x8000, TAP_LEFT = 0x200, TAP_RIGHT = 0x100 };

/*
 * @routine 80031D40 PaintShopArrowsStart
 * WHAT IT DOES: Makes the two arrows beside the board on show.
 * HOW: Loads the sheet and places both.
 * Entry: the task. Exit: nothing.
 */
void PaintShopArrowsStart(ShopArrows *a) {
    const SpriteSheet *sheet;
    s32 i;

    if (!TickLast()) {
        return;
    }
    sheet = LoadPacked(FILE_SHOP_LETTERS);
    TaskSetEnd(PaintShopArrowsEnd);
    for (i = 0; i < 2; i++) {
        a->arrows[i].x = i * 0x50 - 0x30;
        a->arrows[i].y = KIND_LINE;
        a->arrows[i].frame = i;
        a->arrows[i].sheet = sheet;
        a->arrows[i].bright = FULL;
        a->arrows[i].palette = 0;
        a->arrows[i].flip = 0;
    }
    a->blink = 0;
    TaskSetStep(PaintShopArrowsDraw);
}

/*
 * @routine 80031DE4 PaintShopArrowsDraw
 * WHAT IT DOES: Draws the arrows, which fade out and in while the kind or the level is chosen.
 * HOW: They stand in the line of what is chosen. They were meant to flash once it is taken, but the original asked for two states at once, so they never did.
 * Entry: the task. Exit: nothing.
 */
void PaintShopArrowsDraw(ShopArrows *a) {
    PaintShop *shop;
    s32 i;
    s16 line;

    shop = SceneMemory();
    if (shop->state < PAINT_DESIGN) {
        line = KIND_LINE;
        if (shop->state >= PAINT_LEVEL || (shop->state == PAINT_NEXT_KIND && shop->moving < 0)) {
            line = LEVEL_LINE;
        }
        for (i = 0; i < 2; i++) {
            if (shop->state == PAINT_KIND || shop->state == PAINT_LEVEL) {
                a->arrows[i].bright += TickPart(a->blink < 0x10 ? -8 : 8);
            } else {
                a->blink = 0;
                a->arrows[i].bright = FULL;
            }
            if (a->arrows[i].y != line) {
                a->arrows[i].y = line;
                DrawCut(&a->arrows[i]);
            }
            DrawAdd(8, 0, SheetSpriteDrawLit, &a->arrows[i]);
        }
        if (shop->state == PAINT_KIND || shop->state == PAINT_LEVEL) {
            TapButton(8, a->arrows[0].x - 24, line - 16, 44, 48, TAP_LEFT);
            TapButton(8, a->arrows[1].x - 4, line - 16, 44, 48, TAP_RIGHT);
            TapButton(8, a->arrows[0].x + 20, -0x40, 56, 104, TAP_A);     /* the board */
        }
        if (TickLast() && shop->state != PAINT_KIND_TAKEN && shop->state != PAINT_LEVEL_TAKEN && shop->state != PAINT_NEXT_KIND) {
            a->blink = (a->blink + 1) & 0x1F;
        }
    }
}

/*
 * @routine 80031F68 PaintShopArrowsEnd
 * WHAT IT DOES: Gives back the file the arrows used.
 * HOW: Frees it.
 * Entry: the task. Exit: nothing.
 */
void PaintShopArrowsEnd(ShopArrows *a) {
    a->arrows[0].sheet = BlockFree(a->arrows[0].sheet);
}

/*
 * @routine 80031F94 PaintShopKindStart
 * WHAT IT DOES: Makes the name of the kind of board on show.
 * HOW: Loads the sheet and places it in the upper line.
 * Entry: the task. Exit: nothing.
 */
void PaintShopKindStart(LitSprite *s) {
    const SpriteSheet *sheet;

    SceneMemory();
    sheet = LoadPacked(FILE_SHOP_LETTERS);
    TaskSetEnd(PaintShopKindEnd);
    s->x = -0x1C;
    s->y = KIND_LINE;
    s->frame = FRAME_KIND;
    s->bright = FULL;
    s->flip = 0;
    s->palette = 0;
    s->sheet = sheet;
    TaskSetStep(PaintShopKindDraw);
}

/*
 * @routine 80032020 PaintShopKindDraw
 * WHAT IT DOES: Draws the kind of the board on show, unless the boards slide.
 * HOW: Once the kind is taken it flashes in every other step.
 * Entry: the task. Exit: nothing.
 */
void PaintShopKindDraw(LitSprite *s) {
    PaintShop *shop;

    shop = SceneMemory();
    if (shop->state < PAINT_DESIGN) {
        if (shop->state != PAINT_NEXT_KIND) {
            s->frame = shop->kind + FRAME_KIND;
            if (shop->state == PAINT_KIND_TAKEN) {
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
 * @routine 800320B8 PaintShopKindEnd
 * WHAT IT DOES: Gives back the file the kind used.
 * HOW: Frees it.
 * Entry: the task. Exit: nothing.
 */
void PaintShopKindEnd(LitSprite *s) {
    s->sheet = BlockFree(s->sheet);
}

/*
 * @routine 800320E4 PaintShopLevelStart
 * WHAT IT DOES: Makes the level of the board on show.
 * HOW: Loads the sheet and places it in the lower line.
 * Entry: the task. Exit: nothing.
 */
void PaintShopLevelStart(LitSprite *s) {
    const SpriteSheet *sheet;

    SceneMemory();
    sheet = LoadPacked(FILE_SHOP_LETTERS);
    TaskSetEnd(PaintShopLevelEnd);
    s->x = -8;
    s->y = LEVEL_LINE;
    s->frame = FRAME_LEVEL;
    s->bright = FULL;
    s->flip = 0;
    s->palette = 0;
    s->sheet = sheet;
    TaskSetStep(PaintShopLevelDraw);
}

/*
 * @routine 80032170 PaintShopLevelDraw
 * WHAT IT DOES: Draws the level of the board on show, once the kind is chosen and unless the level changes.
 * HOW: Once the level is taken it flashes in every other step.
 * Entry: the task. Exit: nothing.
 */
void PaintShopLevelDraw(LitSprite *s) {
    PaintShop *shop;

    shop = SceneMemory();
    if (shop->state < PAINT_DESIGN) {
        if (shop->state >= PAINT_LEVEL && shop->state != PAINT_NEXT_LEVEL) {
            s->frame = shop->level + FRAME_LEVEL;
            if (shop->state == PAINT_LEVEL_TAKEN) {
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
 * @routine 80032218 PaintShopLevelEnd
 * WHAT IT DOES: Gives back the file the level used.
 * HOW: Frees it.
 * Entry: the task. Exit: nothing.
 */
void PaintShopLevelEnd(LitSprite *s) {
    s->sheet = BlockFree(s->sheet);
}

/*
 * @routine 80032244 PaintShopQuestionStart
 * WHAT IT DOES: Makes the sign that asks whether to buy the design.
 * HOW: Loads its sheet and places it.
 * Entry: the task. Exit: nothing.
 */
void PaintShopQuestionStart(Sprite *s) {
    const SpriteSheet *sheet;

    sheet = LoadPacked(FILE_WINDOW_MARKS);
    TaskSetEnd(PaintShopQuestionEnd);
    s->x = -0x2C;
    s->y = -0x14;
    s->frame = FRAME_QUESTION;
    s->sheet = sheet;
    TaskSetStep(PaintShopQuestionDraw);
}

/*
 * @routine 800322BC PaintShopQuestionDraw
 * WHAT IT DOES: Draws the sign that asks whether to buy the design, while the shop asks.
 * HOW: Looks at the shop's state.
 * Entry: the task. Exit: nothing.
 */
void PaintShopQuestionDraw(Sprite *s) {
    PaintShop *shop;

    shop = SceneMemory();
    if (shop->state == PAINT_ASK) {
        DrawAdd(8, 7, SheetSpriteDraw, s);
        TapButton(8, s->x, s->y, 88, 40, TAP_A);
    }
}

/*
 * @routine 80032304 PaintShopQuestionEnd
 * WHAT IT DOES: Gives back the file the sign used.
 * HOW: Frees it.
 * Entry: the task. Exit: nothing.
 */
void PaintShopQuestionEnd(Sprite *s) {
    s->sheet = BlockFree(s->sheet);
}
