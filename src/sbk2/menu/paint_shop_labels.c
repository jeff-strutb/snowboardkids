/* The signs in the paint shop: the arrows, the kind and the level of the board
 * on show, and the question at the end. */
#include "sbk2.h"

#define LETTERS shop_letters_sheet, shop_letters_sheet_end, 0x8A08 /* the shops' names, levels and arrows */
#define SIGNS window_marks_sheet, window_marks_sheet_end, 0x1B48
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

typedef struct {
    /* 0x000 */ u8 pad000[0xDA];
    /* 0x0DA */ u16 id;
    /* 0x0DC */ u8 pad0DC[0xFC];
} View; /* 0x1D8 */

/* the scene's memory */
typedef struct {
    /* 0x000 */ View views[4];
    /* 0x760 */ u8 pad760[0x1C];
    /* 0x77C */ u16 timer;
    /* 0x77E */ u16 talk;       /* what the shopkeeper has to say, 0 once said */
    /* 0x780 */ s16 top;        /* the part of the board that is still old, from the middle */
    /* 0x782 */ s16 bottom;
    /* 0x784 */ u8 rows[4];     /* the places in designs the list shows */
    /* 0x788 */ u8 designs[17];
    /* 0x799 */ u8 row;         /* the one under the cursor */
    /* 0x79A */ u8 gone;        /* the board has left the picture */
    /* 0x79B */ u8 state;
    /* 0x79C */ u8 scroll;      /* 1 when the next one comes from the right or from above */
    /* 0x79D */ s8 moving;      /* boards that have not yet arrived */
    /* 0x79E */ u8 coming;      /* the board that slides in */
    /* 0x79F */ u8 leaving;     /* the board that slides out */
    /* 0x7A0 */ u8 dropped;     /* the place of the design that leaves the list */
    /* 0x7A1 */ s8 kind;
    /* 0x7A2 */ s8 level;
    /* 0x7A3 */ u8 interrupt;   /* the shopkeeper may be cut short */
    /* 0x7A4 */ u8 words;       /* which of his words are shown, 0 for none */
} PaintShop;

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

extern u8 window_marks_sheet[], window_marks_sheet_end[], shop_letters_sheet[], shop_letters_sheet_end[]; /* in the cartridge */

void SheetSpriteDraw();
void SheetSpriteDrawLit();
void TaskSetStep();
void TaskSetEnd();
void DrawAdd(s32 view, s32 order, void (*draw)(), void *what);

void PaintShopArrowsDraw();
void PaintShopArrowsEnd();
void PaintShopKindDraw();
void PaintShopKindEnd();
void PaintShopLevelDraw();
void PaintShopLevelEnd();
void PaintShopQuestionDraw();
void PaintShopQuestionEnd();

/*
 * @routine 80031D40 PaintShopArrowsStart
 * WHAT IT DOES: Makes the two arrows beside the board on show.
 * HOW: Loads the sheet and places both.
 * Entry: the task. Exit: nothing.
 */
void PaintShopArrowsStart(Arrows *a) {
    void *sheet;
    s32 i;

    sheet = LoadPacked(LETTERS);
    TaskSetEnd(PaintShopArrowsEnd);
    for (i = 0; i < 2; i++) {
        a->arrows[i].x = i * 0x50 - 0x30;
        a->arrows[i].y = KIND_LINE;
        a->arrows[i].frame = i;
        a->arrows[i].sheet = sheet;
        a->arrows[i].alpha = FULL;
        a->arrows[i].palette = 0;
        a->arrows[i].flip = 0;
    }
    a->blink = 0;
    TaskSetStep(PaintShopArrowsDraw);
}

/*
 * @routine 80031DE4 PaintShopArrowsDraw
 * WHAT IT DOES: Draws the arrows, which fade out and in while the kind or the level is chosen.
 * HOW: They stand in the line of what is chosen. They were meant to flash once it is taken, but the test asks for two states at once and is never true.
 * Entry: the task. Exit: nothing.
 */
void PaintShopArrowsDraw(Arrows *a) {
    PaintShop *shop;
    s32 i;

    shop = SceneMemory();
    if (shop->state < PAINT_DESIGN) {
        for (i = 0; i < 2; i++) {
            if (shop->state == PAINT_KIND || shop->state == PAINT_LEVEL) {
                if (a->blink < 0x10) {
                    a->arrows[i].alpha -= 8;
                } else {
                    a->arrows[i].alpha += 8;
                }
            } else {
                a->blink = 0;
                a->arrows[i].alpha = FULL;
                if (shop->state == PAINT_KIND_TAKEN && shop->state == PAINT_LEVEL_TAKEN) {
                    if (shop->timer & 1) {
                        a->arrows[i].palette = FLASH;
                    } else {
                        a->arrows[i].palette = 0;
                    }
                }
            }
            if (shop->state >= PAINT_LEVEL) {
                a->arrows[i].y = LEVEL_LINE;
            } else {
                a->arrows[i].y = KIND_LINE;
            }
            if (shop->state == PAINT_NEXT_KIND && shop->moving < 0) {
                a->arrows[i].y = LEVEL_LINE;
            }
            DrawAdd(8, 0, SheetSpriteDrawLit, &a->arrows[i]);
        }
        if (shop->state != PAINT_KIND_TAKEN && shop->state != PAINT_LEVEL_TAKEN && shop->state != PAINT_NEXT_KIND) {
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
void PaintShopArrowsEnd(Arrows *a) {
    a->arrows[0].sheet = BlockFree(a->arrows[0].sheet);
}

/*
 * @routine 80031F94 PaintShopKindStart
 * WHAT IT DOES: Makes the name of the kind of board on show.
 * HOW: Loads the sheet and places it in the upper line.
 * Entry: the task. Exit: nothing.
 */
void PaintShopKindStart(Sprite *s) {
    void *sheet;

    SceneMemory();
    sheet = LoadPacked(LETTERS);
    TaskSetEnd(PaintShopKindEnd);
    s->x = -0x1C;
    s->y = KIND_LINE;
    s->frame = FRAME_KIND;
    s->alpha = FULL;
    s->flip = 0;
    s->palette = 0;
    s->sheet = sheet;
    TaskSetStep(PaintShopKindDraw);
}

/*
 * @routine 80032020 PaintShopKindDraw
 * WHAT IT DOES: Draws the kind of the board on show, unless the boards slide.
 * HOW: Once the kind is taken it flashes in every other frame.
 * Entry: the task. Exit: nothing.
 */
void PaintShopKindDraw(Sprite *s) {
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
void PaintShopKindEnd(Sprite *s) {
    s->sheet = BlockFree(s->sheet);
}

/*
 * @routine 800320E4 PaintShopLevelStart
 * WHAT IT DOES: Makes the level of the board on show.
 * HOW: Loads the sheet and places it in the lower line.
 * Entry: the task. Exit: nothing.
 */
void PaintShopLevelStart(Sprite *s) {
    void *sheet;

    SceneMemory();
    sheet = LoadPacked(LETTERS);
    TaskSetEnd(PaintShopLevelEnd);
    s->x = -8;
    s->y = LEVEL_LINE;
    s->frame = FRAME_LEVEL;
    s->alpha = FULL;
    s->flip = 0;
    s->palette = 0;
    s->sheet = sheet;
    TaskSetStep(PaintShopLevelDraw);
}

/*
 * @routine 80032170 PaintShopLevelDraw
 * WHAT IT DOES: Draws the level of the board on show, once the kind is chosen and unless the level changes.
 * HOW: Once the level is taken it flashes in every other frame.
 * Entry: the task. Exit: nothing.
 */
void PaintShopLevelDraw(Sprite *s) {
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
void PaintShopLevelEnd(Sprite *s) {
    s->sheet = BlockFree(s->sheet);
}

/*
 * @routine 80032244 PaintShopQuestionStart
 * WHAT IT DOES: Makes the sign that asks whether to buy the design.
 * HOW: Loads its sheet and places it.
 * Entry: the task. Exit: nothing.
 */
void PaintShopQuestionStart(Sprite *s) {
    void *sheet;

    sheet = LoadPacked(SIGNS);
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
