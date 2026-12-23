/* The list of designs in the paint shop: four at a time on the right, with the
 * price of the one under the cursor. */
#include "sbk2.h"
#include "shop.h"

#define SHOWN 4
#define ROW_HEIGHT 0x28
#define DROP 0x14        /* dots a design falls or rises in a step */
#define FULL_SIZE 0x400
#define BRIGHT 0xFF
#define DIM 0x80
#define FLASH 0xFF
#define TURN_STEPS 0x1E /* half a turn of the one under the cursor */

/* PaintShop.state, as far as the list looks at it */
enum { PAINT_DESIGN = 16, PAINT_CLOSE_LIST = 17, PAINT_SCROLL = 19, PAINT_DESIGN_TAKEN = 20 };
enum { TAP_A = 0x8000, TAP_WIDTH = 0x50 };

typedef struct DesignList {
    /* 0x00 */ ScaledSprite designs[SHOWN];
    /* 0x78 */ Label price;
    /* 0x84 */ u8 count[SHOWN]; /* steps of the turn; the first one also counts the scroll */
    /* 0x88 */ char text[8];
} DesignList;
TASK_FITS(DesignList);

typedef struct DroppedDesign {
    /* 0x00 */ ScaledSprite design;
    /* 0x84 */ u8 count;
} DroppedDesign;
TASK_FITS(DroppedDesign);

extern u16 paint_prices[]; /* what each design costs */
extern s16 paint_list_rows[]; /* where each row stands */
extern s16 paint_turn_speeds[]; /* how fast the height changes in each third of the half turn */

/*
 * WHAT IT DOES: Tells how much farther up than the console's screen the window reaches.
 * HOW: The list comes from above the window and leaves there, whatever its shape.
 * Entry: nothing. Exit: whole dots, 0 for a window that is not higher than 4 by 3.
 */
static s32 WindowAbove(void) {
    f32 top;

    top = ScreenTop();
    return top < 0.0f ? (s32)(1.0f - top) : 0;
}

/*
 * WHAT IT DOES: Shows what the design under the cursor costs, beside it.
 * HOW: The line belongs to a row: when the cursor goes to another one it does not travel there.
 * Entry: the list. Exit: nothing.
 */
static void PaintListPrice(DesignList *t) {
    PaintShop *shop;
    s16 y;

    shop = SceneMemory();
    sprintf(t->text, "%5dG", paint_prices[shop->designs[shop->rows[shop->row]]]);
    y = shop->row * ROW_HEIGHT - 0x2A;
    if (t->price.y != y) {
        t->price.y = y;
        DrawCut(&t->price);
    }
    DrawAdd(8, 7, SmallLettersDraw, &t->price);
}

/*
 * @routine 8003253C PaintListStart
 * WHAT IT DOES: Makes the list of designs, above the window.
 * HOW: Loads the sheet and sets up four designs and the line for the price.
 * Entry: the task. Exit: nothing.
 */
void PaintListStart(DesignList *t) {
    PaintShop *shop;
    const SpriteSheet *sheet;
    s32 i;
    u16 frame;

    if (!TickLast()) {
        return;
    }
    shop = SceneMemory();
    sheet = LoadPacked(FILE_DESIGN_PICTURES);
    for (i = 0; i < SHOWN; i++) {
        t->designs[i].x = 0x60;
        t->designs[i].y = -0x91 - WindowAbove();
        frame = shop->designs[shop->rows[i]];
        t->designs[i].scale_x = FULL_SIZE;
        t->designs[i].scale_y = FULL_SIZE;
        t->designs[i].turn = 0;
        t->designs[i].bright = BRIGHT;
        t->designs[i].palette = 0;
        t->designs[i].flip = 0;
        t->designs[i].alpha = 0;
        t->designs[i].sheet = sheet;
        t->designs[i].frame = frame;
        t->count[i] = 0;
    }
    t->price.x = 0x58;
    t->price.y = -0x2A;
    t->price.palette = 0;
    t->price.text = t->text;
    TaskSetEnd(PaintListEnd);
    TaskSetStep(PaintListDrop);
}

/*
 * @routine 80032628 PaintListDrop
 * WHAT IT DOES: Lets the designs drop into their rows.
 * HOW: 20 dots a step, the last one as long as is left; then the shop is told by its timer.
 * Entry: the task. Exit: the shop's timer, 1, at the end.
 */
void PaintListDrop(DesignList *t) {
    PaintShop *shop;
    s32 i;
    s32 left;
    u8 moving;

    shop = SceneMemory();
    moving = 0;
    for (i = 0; i < SHOWN; i++) {
        left = paint_list_rows[i] - t->designs[i].y;
        if (left > 0) {
            if (TickWhole()) {
                t->designs[i].y += TickPart(left < DROP ? left : DROP);
            } else {
                t->designs[i].y += left < TickPart(DROP) ? left : TickPart(DROP);
            }
            moving++;
        }
        DrawAdd(8, 0, SheetSpriteDrawRow, &t->designs[i]);
    }
    if (TickLast() && moving == 0) {
        shop->timer = 1;
        TaskSetStep(PaintListChoose);
    }
}

/*
 * @routine 80032708 PaintListChoose
 * WHAT IT DOES: Shows the list while the player chooses; the design under the cursor turns round.
 * HOW: The turn is a height that shrinks and grows, with the sheet's other row for the back. Then the shop's state says whether the list closes, scrolls, or a design is taken.
 * Entry: the task. Exit: nothing.
 */
void PaintListChoose(DesignList *t) {
    PaintShop *shop;
    s32 i;

    shop = SceneMemory();
    for (i = 0; i < SHOWN; i++) {
        if (shop->row == i) {
            t->designs[i].bright = BRIGHT;
            if (shop->timer >= 5) {
                if (t->count[i] < TURN_STEPS) {
                    t->designs[i].scale_y += TickPart(paint_turn_speeds[t->count[i] / 10]);
                } else {
                    t->designs[i].scale_y += TickPart(-paint_turn_speeds[2 - (t->count[i] - TURN_STEPS) / 10]);
                }
                if (TickLast()) {
                    t->count[i]++;
                    if (t->count[i] == TURN_STEPS * 2) {
                        t->count[i] = 0;
                        t->designs[i].scale_y = FULL_SIZE;
                    } else if (t->count[i] == TURN_STEPS) {
                        t->designs[i].alpha = (t->designs[i].alpha + 1) & 1;
                    }
                }
            }
        } else {
            t->designs[i].bright = DIM;
            t->count[i] = 0;
            t->designs[i].alpha = 0;
            t->designs[i].scale_y = FULL_SIZE;
        }
        DrawAdd(8, 0, SheetSpriteDrawRow, &t->designs[i]);
        if (shop->state == PAINT_DESIGN) {
            if (TapRow(8, t->designs[i].x - TAP_WIDTH / 2, paint_list_rows[i] - ROW_HEIGHT / 2, TAP_WIDTH, ROW_HEIGHT, i, shop->row, TAP_A)) {
                if (shop->row != i) {
                    shop->row = i;
                    shop->timer = 0;
                }
            }
        }
    }
    if (shop->state == PAINT_CLOSE_LIST) {
        if (TickLast()) {
            for (i = 0; i < SHOWN; i++) {
                t->designs[i].bright = DIM;
                t->designs[i].scale_y = FULL_SIZE;
                t->designs[i].alpha = 0;
                t->designs[i].frame = shop->designs[shop->rows[i]];
            }
            t->count[0] = 1;
            TaskSetStep(PaintListClose);
        }
    } else if (shop->state == PAINT_SCROLL) {
        if (TickLast()) {
            for (i = 0; i < SHOWN; i++) {
                t->designs[i].scale_y = FULL_SIZE;
            }
            TaskSetStep(PaintListScrollStart);
        }
    } else {
        PaintListPrice(t);
        if (TickLast() && shop->state == PAINT_DESIGN_TAKEN) {
            TaskSetStep(PaintListTaken);
        }
    }
}

/*
 * @routine 800329A8 PaintListTaken
 * WHAT IT DOES: Shows the list while the player buys the design under the cursor.
 * HOW: It stands still and flashes at first; when the shop goes back to the list the choosing goes on.
 * Entry: the task. Exit: nothing.
 */
void PaintListTaken(DesignList *t) {
    PaintShop *shop;
    s32 i;

    shop = SceneMemory();
    for (i = 0; i < SHOWN; i++) {
        t->designs[i].scale_y = FULL_SIZE;
        t->count[i] = 0;
        if (shop->row == i) {
            t->designs[i].bright = BRIGHT;
            t->designs[i].palette = 0;
            if (shop->state == PAINT_DESIGN_TAKEN) {
                if (shop->timer & 1) {
                    t->designs[i].palette = FLASH;
                } else {
                    t->designs[i].palette = 0;
                }
            }
        } else {
            t->designs[i].bright = DIM;
        }
        DrawAdd(8, 0, SheetSpriteDrawRow, &t->designs[i]);
    }
    PaintListPrice(t);
    if (TickLast() && shop->state < PAINT_DESIGN_TAKEN) {
        TaskSetStep(PaintListChoose);
    }
}

/*
 * @routine 80032B0C PaintListScrollStart
 * WHAT IT DOES: Sets the list up for a scroll by one row.
 * HOW: The designs already are the new ones, a row above or below their places.
 * Entry: the task. Exit: nothing.
 */
void PaintListScrollStart(DesignList *t) {
    PaintShop *shop;
    s32 start;
    s32 i;

    shop = SceneMemory();
    if (shop->scroll == 1) {
        start = -0x11;
    } else {
        start = -0x61;
    }
    for (i = 0; i < SHOWN; i++) {
        t->designs[i].y = start + i * ROW_HEIGHT;
        t->designs[i].frame = shop->designs[shop->rows[i]];
        t->count[i] = 0;
        if (TickWhole()) {
            DrawCut(&t->designs[i]);    /* it is the picture of another one now */
        }
        DrawAdd(8, 0, SheetSpriteDrawRow, &t->designs[i]);
    }
    if (TickLast()) {
        TaskSetStep(PaintListScroll);
    }
}

/*
 * @routine 80032BCC PaintListScroll
 * WHAT IT DOES: Scrolls the list by one row.
 * HOW: Four steps of 10 dots; then the player may choose again.
 * Entry: the task. Exit: the shop's state at the end.
 */
void PaintListScroll(DesignList *t) {
    PaintShop *shop;
    s32 i;

    shop = SceneMemory();
    for (i = 0; i < SHOWN; i++) {
        if (TickLast()) {
            t->count[i]++;
        }
        if (shop->scroll == 1) {
            t->designs[i].y += TickPart(-ROW_HEIGHT / 4);
        } else {
            t->designs[i].y += TickPart(ROW_HEIGHT / 4);
        }
        DrawAdd(8, 0, SheetSpriteDrawRow, &t->designs[i]);
    }
    if (t->count[0] == 4) {
        shop->state = PAINT_DESIGN;
        for (i = 0; i < SHOWN; i++) {
            t->count[i] = 0;
        }
        TaskSetStep(PaintListChoose);
    }
}

/*
 * @routine 80032CB4 PaintListClose
 * WHAT IT DOES: Closes the list: the designs go up and out of the window, taking one another along.
 * HOW: The lowest starts; when it has come up to the next one that moves too. The task ends when the first is outside.
 * Entry: the task. Exit: the shop's timer, 1, at the end.
 */
void PaintListClose(DesignList *t) {
    PaintShop *shop;
    s32 i;

    shop = SceneMemory();
    for (i = 0; i < SHOWN; i++) {
        if (i >= SHOWN - t->count[0]) {
            t->designs[i].y += TickPart(-DROP);
            if (TickLast() && i != 0 && t->count[0] < SHOWN) {
                if (t->designs[SHOWN - t->count[0]].y == t->designs[SHOWN - 1 - t->count[0]].y) {
                    t->count[0]++;
                }
            }
        }
        DrawAdd(8, 0, SheetSpriteDrawRow, &t->designs[i]);
    }
    if (TickLast() && t->designs[0].y < -0x88 - WindowAbove()) {
        shop->timer = 1;
        TaskEnd();
    }
}

/*
 * @routine 80032DBC PaintListEnd
 * WHAT IT DOES: Gives back the file the list used.
 * HOW: Frees it.
 * Entry: the task. Exit: nothing.
 */
void PaintListEnd(DesignList *t) {
    t->designs[0].sheet = BlockFree(t->designs[0].sheet);
}

/*
 * @routine 80032DE8 PaintListLeaverStart
 * WHAT IT DOES: Makes the design that leaves the list when it scrolls.
 * HOW: Starts in the first or the last row, by the way the list goes.
 * Entry: the task. Exit: nothing.
 */
void PaintListLeaverStart(DroppedDesign *t) {
    PaintShop *shop;
    const SpriteSheet *sheet;
    u16 frame;

    if (!TickLast()) {
        return;
    }
    shop = SceneMemory();
    sheet = LoadPacked(FILE_DESIGN_PICTURES);
    t->design.x = 0x60;
    frame = shop->designs[shop->dropped];
    t->design.scale_x = FULL_SIZE;
    t->design.scale_y = FULL_SIZE;
    t->design.turn = 0;
    t->design.bright = DIM;
    t->design.palette = 0;
    t->design.flip = 0;
    t->design.alpha = 0;
    t->design.sheet = sheet;
    t->count = 0;
    t->design.frame = frame;
    if (shop->scroll == 1) {
        t->design.y = -0x39;
    } else {
        t->design.y = 0x3F;
    }
    TaskSetEnd(PaintListLeaverEnd);
    TaskSetStep(PaintListLeaverShow);
}

/*
 * @routine 80032EA4 PaintListLeaverShow
 * WHAT IT DOES: Shows the leaving design for one step where it was.
 * HOW: So that it goes together with the list.
 * Entry: the task. Exit: nothing.
 */
void PaintListLeaverShow(DroppedDesign *t) {
    DrawAdd(8, 0, SheetSpriteDrawRow, &t->design);
    if (TickLast()) {
        TaskSetStep(PaintListLeaverMove);
    }
}

/*
 * @routine 80032EDC PaintListLeaverMove
 * WHAT IT DOES: Moves the leaving design out.
 * HOW: Four steps of 20 dots, twice as fast as the list; then the task ends.
 * Entry: the task. Exit: nothing.
 */
void PaintListLeaverMove(DroppedDesign *t) {
    PaintShop *shop;

    shop = SceneMemory();
    if (TickLast()) {
        t->count++;
    }
    if (shop->scroll == 1) {
        t->design.y += TickPart(-DROP);
    } else {
        t->design.y += TickPart(DROP);
    }
    DrawAdd(8, 0, SheetSpriteDrawRow, &t->design);
    if (t->count == 4) {
        TaskEnd();
    }
}

/*
 * @routine 80032F64 PaintListLeaverEnd
 * WHAT IT DOES: Gives back the file the leaving design used.
 * HOW: Frees it.
 * Entry: the task. Exit: nothing.
 */
void PaintListLeaverEnd(DroppedDesign *t) {
    t->design.sheet = BlockFree(t->design.sheet);
}
