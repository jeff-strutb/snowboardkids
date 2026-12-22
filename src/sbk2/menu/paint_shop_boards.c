/* The board on show in the paint shop, and the one that makes room for it. */
#include "sbk2.h"

#define FIX(n) ((n) * 0x10000)
#define OUTSIDE FIX(0x60)

/* PaintShop.state, as far as the boards look at it */
enum {
    PAINT_START = 1, PAINT_NEXT_KIND = 3, PAINT_CHOOSE = 12, PAINT_NEW_DESIGN = 26, PAINT_LEAVE = 50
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
    /* 0x00 */ u8 pad00[0x30];
    /* 0x30 */ u8 boards[18]; /* the design each board has, from 1, 0 for one that is not owned */
} SaveData;

/* A board on show. The first 0x3C bytes are what the model drawer reads. */
typedef struct {
    /* 0x00 */ Xform place;
    /* 0x20 */ void *list;
    /* 0x24 */ void *points;
    /* 0x28 */ void *picture;
    /* 0x2C */ void *colors;
    /* 0x30 */ u8 pad30[0xC];
    /* 0x3C */ Xform stand;    /* where it stands, copied to place */
    /* 0x5C */ s32 slide;      /* how far it moves in a frame */
    /* 0x60 */ u8 step;
    /* 0x61 */ s8 index;       /* its place among the ones for sale */
    /* 0x62 */ s8 spot;        /* 0 to 2, from the left */
} Board;

extern SaveData *saved_game;
extern Xform identity_matrix; /* no turn, no place */

void *BoardModelLoad(s16 board);
void *BoardPicturesLoad(s16 board);
void *BoardPaintLoad(s16 design);
void *BoardListsFind(s16 board);
void ModelShow(s32 view, void *model);
void TaskSetStep();
void TaskRunStep();
void TaskSetEnd();
void TaskEnd(void);
void TurnZ(Xform *to, s16 turn);
void TurnYX(Xform *to, s32 a, s16 b);
void XformJoin(Xform *a, Xform *b, Xform *to);

void PaintShopBoardWait();
void PaintShopBoardEnter();
void PaintShopBoardStand();
void PaintShopBoardLoadNext();
void PaintShopBoardSlideIn();
void PaintShopBoardUnpaint();
void PaintShopBoardRepaint();
void PaintShopBoardLeave();
void PaintShopBoardEnd();
void PaintShopOldBoardSlide();
void PaintShopOldBoardEnd();

/*
 * @routine 80031288 PaintShopBoardStart
 * WHAT IT DOES: Makes the board on show: the first one, with the design it has.
 * HOW: Leans it back and places it outside on the right.
 * Entry: the task. Exit: nothing.
 */
void PaintShopBoardStart(Board *b) {
    Xform tip;
    Xform lean;
    u8 design;

    SceneMemory();
    b->stand = identity_matrix;
    lean = b->stand;
    tip = lean;
    TurnYX(&tip, 0x1000, 0x800);
    TurnZ(&lean, 0x1F00);
    XformJoin(&tip, &lean, &b->stand);
    b->stand.t.x = OUTSIDE;
    b->stand.t.z = FIX(-8);
    design = saved_game->boards[0];
    b->place = b->stand;
    b->list = BoardListsFind(0);
    b->points = BoardModelLoad(0);
    b->picture = BoardPicturesLoad(0);
    b->colors = BoardPaintLoad(design - 1);
    TaskSetEnd(PaintShopBoardEnd);
    TaskSetStep(PaintShopBoardWait);
}

/*
 * @routine 800313A4 PaintShopBoardWait
 * WHAT IT DOES: Waits until the shop is open.
 * HOW: Then lets the board slide in.
 * Entry: nothing. Exit: nothing.
 */
void PaintShopBoardWait(void) {
    PaintShop *shop;

    shop = SceneMemory();
    if (shop->state == PAINT_START) {
        TaskRunStep(PaintShopBoardEnter);
    }
}

/*
 * @routine 800313DC PaintShopBoardEnter
 * WHAT IT DOES: Slides the first board in.
 * HOW: Six steps to the middle; then the player may choose.
 * Entry: the task. Exit: the shop's state at the end.
 */
void PaintShopBoardEnter(Board *b) {
    PaintShop *shop;

    shop = SceneMemory();
    b->stand.t.x += FIX(-0x10);
    b->place = b->stand;
    if (b->stand.t.x == 0) {
        shop->state = PAINT_CHOOSE;
        TaskRunStep(PaintShopBoardStand);
    }
    ModelShow(0, b);
}

/*
 * @routine 80031458 PaintShopBoardStand
 * WHAT IT DOES: Shows the board and does what the shop's state asks: another board, a new design, or leaving.
 * HOW: For another board it gives its pictures back at once and is not drawn in this frame.
 * Entry: the task. Exit: nothing.
 */
void PaintShopBoardStand(Board *b) {
    PaintShop *shop;

    shop = SceneMemory();
    if (shop->state == PAINT_NEXT_KIND || shop->state == PAINT_NEW_DESIGN) {
        if (shop->state == PAINT_NEXT_KIND) {
            b->points = BlockFree(b->points);
            b->picture = BlockFree(b->picture);
            b->colors = BlockFree(b->colors);
            TaskSetStep(PaintShopBoardLoadNext);
            return;
        }
        TaskSetStep(PaintShopBoardUnpaint);
    } else if (shop->state == PAINT_LEAVE) {
        TaskSetStep(PaintShopBoardLeave);
    }
    ModelShow(0, b);
}

/*
 * @routine 80031510 PaintShopBoardLoadNext
 * WHAT IT DOES: Loads the next board outside the picture.
 * HOW: On the side it comes from, with the design it has.
 * Entry: the task. Exit: nothing.
 */
void PaintShopBoardLoadNext(Board *b) {
    PaintShop *shop;
    u8 design;

    shop = SceneMemory();
    if (shop->scroll == 0) {
        b->stand.t.x = -OUTSIDE;
    } else {
        b->stand.t.x = OUTSIDE;
    }
    design = saved_game->boards[shop->coming];
    b->place = b->stand;
    b->list = BoardListsFind(shop->coming);
    b->points = BoardModelLoad(shop->coming);
    b->picture = BoardPicturesLoad(shop->coming);
    b->colors = BoardPaintLoad(design - 1);
    TaskSetStep(PaintShopBoardSlideIn);
}

/*
 * @routine 800315C0 PaintShopBoardSlideIn
 * WHAT IT DOES: Slides the next board to the middle.
 * HOW: Six steps; then it counts itself off the ones that move.
 * Entry: the task. Exit: the shop's count of moving boards.
 */
void PaintShopBoardSlideIn(Board *b) {
    PaintShop *shop;
    s32 step;

    shop = SceneMemory();
    step = FIX(0x10);
    if (shop->scroll == 1) {
        step = FIX(-0x10);
    }
    b->stand.t.x += step;
    b->place = b->stand;
    if (b->stand.t.x == 0) {
        shop->moving--;
        TaskSetStep(PaintShopBoardStand);
    }
    ModelShow(0, b);
}

/*
 * @routine 8003165C PaintShopBoardUnpaint
 * WHAT IT DOES: Gives the board's pictures back, for its new design.
 * HOW: Frees them; the new ones are loaded in the next frame.
 * Entry: the task. Exit: nothing.
 */
void PaintShopBoardUnpaint(Board *b) {
    b->points = BlockFree(b->points);
    b->picture = BlockFree(b->picture);
    b->colors = BlockFree(b->colors);
    TaskSetStep(PaintShopBoardRepaint);
}

/*
 * @routine 800316AC PaintShopBoardRepaint
 * WHAT IT DOES: Loads the board again with the design under the cursor.
 * HOW: The list's row gives the design.
 * Entry: the task. Exit: nothing.
 */
void PaintShopBoardRepaint(Board *b) {
    PaintShop *shop;
    u8 board;
    u8 design;

    shop = SceneMemory();
    design = shop->row;
    design = shop->designs[shop->rows[design]];
    board = shop->level + shop->kind * 3;
    b->place = b->stand;
    b->list = BoardListsFind(board);
    b->points = BoardModelLoad(board);
    b->picture = BoardPicturesLoad(board);
    b->colors = BoardPaintLoad(design);
    TaskSetStep(PaintShopBoardStand);
}

/*
 * @routine 80031758 PaintShopBoardLeave
 * WHAT IT DOES: Slides the board out when the player leaves the shop.
 * HOW: Six steps to the right; then it tells the shop and ends.
 * Entry: the task. Exit: the shop's mark that it is gone.
 */
void PaintShopBoardLeave(Board *b) {
    PaintShop *shop;

    shop = SceneMemory();
    b->stand.t.x += FIX(0x10);
    b->place = b->stand;
    if (b->stand.t.x == OUTSIDE) {
        shop->gone = 1;
        TaskEnd();
    } else {
        ModelShow(0, b);
    }
}

/*
 * @routine 800317D4 PaintShopBoardEnd
 * WHAT IT DOES: Gives back the board's shape and pictures.
 * HOW: Frees the three files.
 * Entry: the task. Exit: nothing.
 */
void PaintShopBoardEnd(Board *b) {
    b->points = BlockFree(b->points);
    b->picture = BlockFree(b->picture);
    b->colors = BlockFree(b->colors);
}

/*
 * @routine 80031818 PaintShopOldBoardStart
 * WHAT IT DOES: Makes the board that slides out while the next one comes in.
 * HOW: Stands in the middle as the board on show did.
 * Entry: the task. Exit: nothing.
 */
void PaintShopOldBoardStart(Board *b) {
    Xform tip;
    Xform lean;
    PaintShop *shop;
    u8 board;
    u8 design;

    shop = SceneMemory();
    b->stand = identity_matrix;
    lean = b->stand;
    tip = lean;
    TurnYX(&tip, 0x1000, 0x800);
    TurnZ(&lean, 0x1F00);
    XformJoin(&tip, &lean, &b->stand);
    b->stand.t.z = FIX(-8);
    b->place = b->stand;
    board = shop->leaving;
    design = saved_game->boards[board];
    b->list = BoardListsFind(board);
    b->points = BoardModelLoad(board);
    b->picture = BoardPicturesLoad(board);
    b->colors = BoardPaintLoad(design - 1);
    TaskSetEnd(PaintShopOldBoardEnd);
    TaskRunStep(PaintShopOldBoardSlide);
}

/*
 * @routine 80031944 PaintShopOldBoardSlide
 * WHAT IT DOES: Slides the leaving board out.
 * HOW: Six steps to the side the next one does not come from; then the task ends.
 * Entry: the task. Exit: nothing.
 */
void PaintShopOldBoardSlide(Board *b) {
    Xform unused;
    PaintShop *shop;
    s32 step;
    s32 end;

    shop = SceneMemory();
    step = FIX(0x10);
    end = OUTSIDE;
    if (shop->scroll == 1) {
        step = FIX(-0x10);
        end = -OUTSIDE;
    }
    b->stand.t.x += step;
    b->place = b->stand;
    ModelShow(0, b);
    if (b->stand.t.x == end) {
        TaskEnd();
    }
}

/*
 * @routine 800319C8 PaintShopOldBoardEnd
 * WHAT IT DOES: Gives back the board's shape and pictures.
 * HOW: Frees the three files.
 * Entry: the task. Exit: nothing.
 */
void PaintShopOldBoardEnd(Board *b) {
    b->points = BlockFree(b->points);
    b->picture = BlockFree(b->picture);
    b->colors = BlockFree(b->colors);
}
