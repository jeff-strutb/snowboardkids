/* The list of designs in the paint shop: four at a time on the right, with the
 * price of the one under the cursor. */
#include "sbk2.h"

#define DESIGNS designs_sheet, designs_sheet_end, 0x9488
#define SHOWN 4
#define ROW_HEIGHT 0x28
#define FULL_SIZE 0x400
#define BRIGHT 0xFF
#define DIM 0x80
#define FLASH 0xFF
#define TURN_FRAMES 0x1E /* half a turn of the one under the cursor */
#define ABS(x) __builtin_abs(x)

/* PaintShop.state, as far as the list looks at it */
enum { PAINT_DESIGN = 16, PAINT_CLOSE_LIST = 17, PAINT_SCROLL = 19, PAINT_DESIGN_TAKEN = 20 };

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
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ void *sheet;
    /* 0x08 */ u16 frame;
    /* 0x0A */ u16 height;
    /* 0x0C */ u16 width;
    /* 0x0E */ s16 turn;
    /* 0x10 */ s16 shade;
    /* 0x12 */ u8 flip;
    /* 0x13 */ u8 palette;  /* another one plus 1, 0 for its own */
    /* 0x14 */ u8 mirrored;
} Design; /* 0x18 */

typedef struct {
    /* 0x0 */ s16 x;
    /* 0x2 */ s16 y;
    /* 0x4 */ s16 color;
    /* 0x8 */ u8 *text;
} TextLine; /* 0xC */

typedef struct {
    /* 0x00 */ Design designs[SHOWN];
    /* 0x60 */ u8 pad60[0x18];
    /* 0x78 */ TextLine price;
    /* 0x84 */ u8 count[SHOWN]; /* frames of the turn; the first one also counts the scroll */
    /* 0x88 */ u8 text[8];
} DesignList;

typedef struct {
    /* 0x00 */ Design design;
    /* 0x18 */ u8 pad18[0x6C];
    /* 0x84 */ u8 count;
} DroppedDesign;

extern u16 paint_prices[]; /* what each design costs */
extern s16 paint_list_rows[]; /* where each row stands */
extern s16 paint_turn_speeds[]; /* how fast the width changes in each third of the half turn */
extern u8 designs_sheet[], designs_sheet_end[]; /* in the cartridge */

void SheetSpriteDrawRow();
void SmallLettersDraw();
void TaskSetStep();
void TaskSetEnd();
void TaskEnd(void);
void DrawAdd(s32 view, s32 order, void (*draw)(), void *what);

void PaintListDrop();
void PaintListChoose();
void PaintListTaken();
void PaintListScrollStart();
void PaintListScroll();
void PaintListClose();
void PaintListEnd();
void PaintListLeaverShow();
void PaintListLeaverMove();
void PaintListLeaverEnd();

/*
 * @routine 8003253C PaintListStart
 * WHAT IT DOES: Makes the list of designs, above the picture.
 * HOW: Loads the sheet and sets up four designs and the line for the price.
 * Entry: the task. Exit: nothing.
 */
void PaintListStart(DesignList *t) {
    PaintShop *shop;
    void *sheet;
    s32 i;
    u16 frame;

    shop = SceneMemory();
    sheet = LoadPacked(DESIGNS);
    for (i = 0; i < SHOWN; i++) {
        t->designs[i].x = 0x60;
        t->designs[i].y = -0x91;
        frame = shop->designs[shop->rows[i]];
        t->designs[i].height = FULL_SIZE;
        t->designs[i].width = FULL_SIZE;
        t->designs[i].turn = 0;
        t->designs[i].shade = BRIGHT;
        t->designs[i].palette = 0;
        t->designs[i].flip = 0;
        t->designs[i].mirrored = 0;
        t->designs[i].sheet = sheet;
        t->designs[i].frame = frame;
        t->count[i] = 0;
    }
    t->price.x = 0x58;
    t->price.y = -0x2A;
    t->price.color = 0;
    t->price.text = t->text;
    TaskSetEnd(PaintListEnd);
    TaskSetStep(PaintListDrop);
}

/*
 * @routine 80032628 PaintListDrop
 * WHAT IT DOES: Lets the designs drop into their rows.
 * HOW: 20 dots a frame, the last step as long as is left; then the shop is told by its timer.
 * Entry: the task. Exit: the shop's timer, 1, at the end.
 */
void PaintListDrop(DesignList *t) {
    PaintShop *shop;
    s32 i;
    s16 dist;
    u8 moving;

    shop = SceneMemory();
    moving = 0;
    for (i = 0; i < SHOWN; i++) {
        if (t->designs[i].y < paint_list_rows[i]) {
            dist = ABS(paint_list_rows[i] - t->designs[i].y);
            if (dist >= 0x14) {
                t->designs[i].y += 0x14;
            } else {
                t->designs[i].y += dist;
            }
            moving++;
        }
        DrawAdd(8, 0, SheetSpriteDrawRow, &t->designs[i]);
    }
    if (moving == 0) {
        shop->timer = 1;
        TaskSetStep(PaintListChoose);
    }
}

/*
 * @routine 80032708 PaintListChoose
 * WHAT IT DOES: Shows the list while the player chooses; the design under the cursor turns round.
 * HOW: The turn is a width that shrinks and grows and a mirrored half. Then the shop's state says whether the list closes, scrolls, or a design is taken.
 * Entry: the task. Exit: nothing.
 */
void PaintListChoose(DesignList *t) {
    PaintShop *shop;
    s32 i;
    s16 change;

    shop = SceneMemory();
    for (i = 0; i < SHOWN; i++) {
        if (shop->row == i) {
            t->designs[i].shade = BRIGHT;
            if (shop->timer >= 5) {
                if (t->count[i] < TURN_FRAMES) {
                    change = paint_turn_speeds[t->count[i] / 10];
                    t->designs[i].width += change;
                } else {
                    change = paint_turn_speeds[2 - (t->count[i] - TURN_FRAMES) / 10];
                    t->designs[i].width -= change;
                }
                t->count[i]++;
                if (t->count[i] == TURN_FRAMES * 2) {
                    t->count[i] = 0;
                    t->designs[i].width = FULL_SIZE;
                } else if (t->count[i] == TURN_FRAMES) {
                    t->designs[i].mirrored = (t->designs[i].mirrored + 1) & 1;
                }
            }
        } else {
            t->designs[i].shade = DIM;
            t->count[i] = 0;
            t->designs[i].mirrored = 0;
            t->designs[i].width = FULL_SIZE;
        }
        DrawAdd(8, 0, SheetSpriteDrawRow, &t->designs[i]);
    }
    if (shop->state == PAINT_CLOSE_LIST) {
        for (i = 0; i < SHOWN; i++) {
            t->designs[i].shade = DIM;
            t->designs[i].width = FULL_SIZE;
            t->designs[i].mirrored = 0;
            t->designs[i].frame = shop->designs[shop->rows[i]];
        }
        t->count[0] = 1;
        TaskSetStep(PaintListClose);
    } else if (shop->state == PAINT_SCROLL) {
        for (i = 0; i < SHOWN; i++) {
            t->designs[i].width = FULL_SIZE;
        }
        TaskSetStep(PaintListScrollStart);
    } else {
        sprintf(t->text, "%5dG", paint_prices[shop->designs[shop->rows[shop->row]]]);
        t->price.y = shop->row * ROW_HEIGHT - 0x2A;
        DrawAdd(8, 7, SmallLettersDraw, &t->price);
        if (shop->state == PAINT_DESIGN_TAKEN) {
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
        t->designs[i].width = FULL_SIZE;
        t->count[i] = 0;
        if (shop->row == i) {
            t->designs[i].shade = BRIGHT;
            t->designs[i].palette = 0;
            if (shop->state == PAINT_DESIGN_TAKEN) {
                if (shop->timer & 1) {
                    t->designs[i].palette = FLASH;
                } else {
                    t->designs[i].palette = 0;
                }
            }
        } else {
            t->designs[i].shade = DIM;
        }
        DrawAdd(8, 0, SheetSpriteDrawRow, &t->designs[i]);
    }
    sprintf(t->text, "%5dG", paint_prices[shop->designs[shop->rows[shop->row]]]);
    t->price.y = shop->row * ROW_HEIGHT - 0x2A;
    DrawAdd(8, 7, SmallLettersDraw, &t->price);
    if (shop->state < PAINT_DESIGN_TAKEN) {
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
        DrawAdd(8, 0, SheetSpriteDrawRow, &t->designs[i]);
    }
    TaskSetStep(PaintListScroll);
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
        t->count[i]++;
        if (shop->scroll == 1) {
            t->designs[i].y -= ROW_HEIGHT / 4;
        } else {
            t->designs[i].y += ROW_HEIGHT / 4;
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
 * WHAT IT DOES: Closes the list: the designs go up and out of the picture, taking one another along.
 * HOW: The lowest starts; when it has come up to the next one that moves too. The task ends when the first is outside.
 * Entry: the task. Exit: the shop's timer, 1, at the end.
 */
void PaintListClose(DesignList *t) {
    PaintShop *shop;
    s32 i;

    shop = SceneMemory();
    for (i = 0; i < SHOWN; i++) {
        if (i >= SHOWN - t->count[0]) {
            t->designs[i].y -= 0x14;
            if (i != 0) {
                if (t->designs[SHOWN - t->count[0]].y == t->designs[SHOWN - 1 - t->count[0]].y) {
                    t->count[0]++;
                }
            }
        }
        DrawAdd(8, 0, SheetSpriteDrawRow, &t->designs[i]);
    }
    if (t->designs[0].y < -0x88) {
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
    void *sheet;
    u16 frame;

    shop = SceneMemory();
    sheet = LoadPacked(DESIGNS);
    t->design.x = 0x60;
    frame = shop->designs[shop->dropped];
    t->design.height = FULL_SIZE;
    t->design.width = FULL_SIZE;
    t->design.turn = 0;
    t->design.shade = DIM;
    t->design.palette = 0;
    t->design.flip = 0;
    t->design.mirrored = 0;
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
 * WHAT IT DOES: Shows the leaving design for one frame where it was.
 * HOW: So that it goes together with the list.
 * Entry: the task. Exit: nothing.
 */
void PaintListLeaverShow(DroppedDesign *t) {
    DrawAdd(8, 0, SheetSpriteDrawRow, &t->design);
    TaskSetStep(PaintListLeaverMove);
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
    t->count++;
    if (shop->scroll == 1) {
        t->design.y -= 0x14;
    } else {
        t->design.y += 0x14;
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
