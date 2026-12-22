/* The boards on show in the board shop: up to three stand there, and with more
 * for sale a fourth comes in at the side when the row slides. */
#include "sbk2.h"

#define FIX(n) ((n) * 0x10000)
#define BOARD_NUMBER 0x1F  /* the rest of the byte says whether it is sold */
#define SLIDE_FRAMES 4
#define TO_LEFT 1
#define TO_RIGHT 2

enum { SHOP_CHOOSE = 1, SHOP_SLIDE = 2 };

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

extern Xform identity_matrix; /* no turn, no place */

void *BoardModelLoad(s16 board);
void *BoardPicturesLoad(s16 board);
void *BoardPaintLoad(s16 design);
void *BoardListsFind(s16 board);
void ModelShow(s32 view, void *model);
void TaskSetStep();
void TaskRunStep();
void TaskSetEnd();
void TurnZ(Xform *to, s16 turn);
void TurnYX(Xform *to, s32 a, s16 b);
void XformJoin(Xform *a, Xform *b, Xform *to);

void BoardShopBoardStand();
void BoardShopBoardUnload();
void BoardShopBoardLoad();
void BoardShopBoardSlide();
void BoardShopBoardWait();
void BoardShopBoardEnd();
void BoardShopSpareWait();
void BoardShopSpareShow();
void BoardShopSpareSlide();
void BoardShopSpareRest();
void BoardShopSpareEnd();

/*
 * @routine 8002F12C BoardShopBoardStart
 * WHAT IT DOES: Makes one of the boards that stand in the shop.
 * HOW: Leans it back, gives it its place in the row (a single one stays in the middle) and loads its shape and pictures by its number.
 * Entry: the task, its index and spot set by its maker. Exit: nothing.
 */
void BoardShopBoardStart(Board *b) {
    Xform tip;
    Xform lean;
    Shop *shop;
    u16 board;

    shop = SceneMemory();
    b->stand = identity_matrix;
    lean = b->stand;
    tip = lean;
    TurnYX(&tip, 0x1000, 0x800);
    TurnZ(&lean, 0x1F00);
    XformJoin(&tip, &lean, &b->stand);
    if (shop->count != 1) {
        b->stand.t.x = FIX(0x20) - (2 - b->spot) * FIX(0x20);
    }
    board = shop->boards[b->index];
    b->place = b->stand;
    board &= BOARD_NUMBER;
    b->list = BoardListsFind(board);
    b->points = BoardModelLoad(board);
    b->picture = BoardPicturesLoad(board);
    b->colors = BoardPaintLoad(board / 3);
    b->step = 0;
    TaskSetEnd(BoardShopBoardEnd);
    TaskSetStep(BoardShopBoardStand);
}

/*
 * @routine 8002F290 BoardShopBoardStand
 * WHAT IT DOES: Shows a board and waits for the row to slide.
 * HOW: Then it takes the next spot; one that leaves the row at one side starts again beyond the other, to come back as another board.
 * Entry: the task. Exit: nothing.
 */
void BoardShopBoardStand(Board *b) {
    Xform unused;
    Shop *shop;

    shop = SceneMemory();
    if (shop->state == SHOP_SLIDE) {
        if (shop->scroll == TO_RIGHT && b->spot == 0) {
            b->spot = 2;
            b->stand.t.x = FIX(0x40);
            b->step = 1;
        } else if (shop->scroll == TO_LEFT && b->spot == 2) {
            b->stand.t.x = FIX(-0x40);
            b->spot = 0;
            b->step = 1;
        } else {
            if (shop->scroll == TO_RIGHT) {
                b->spot--;
            } else {
                b->spot++;
            }
            b->step = 0;
        }
        TaskSetStep(BoardShopBoardUnload);
    }
    ModelShow(0, b);
}

/*
 * @routine 8002F36C BoardShopBoardUnload
 * WHAT IT DOES: Gives back the pictures of a board that changes into another.
 * HOW: Frees them and does not draw the board in this frame; the others are drawn.
 * Entry: the task. Exit: nothing.
 */
void BoardShopBoardUnload(Board *b) {
    Xform unused;

    SceneMemory();
    if (b->step != 0) {
        b->points = BlockFree(b->points);
        b->picture = BlockFree(b->picture);
        b->colors = BlockFree(b->colors);
    }
    if (b->step == 0) {
        ModelShow(0, b);
    }
    TaskSetStep(BoardShopBoardLoad);
}

/*
 * @routine 8002F3E4 BoardShopBoardLoad
 * WHAT IT DOES: Loads the board that comes in at the side.
 * HOW: It is the one before or behind the cursor, going round at the ends.
 * Entry: the task. Exit: nothing.
 */
void BoardShopBoardLoad(Board *b) {
    Xform unused;
    Shop *shop;
    s8 board;

    shop = SceneMemory();
    if (b->step == 1) {
        if (shop->scroll == TO_RIGHT) {
            b->index = shop->cursor + 1;
            if (b->index == shop->count) {
                b->index = 0;
            }
        } else {
            b->index = shop->cursor - 1;
            if (b->index < 0) {
                b->index = shop->count - 1;
            }
        }
        board = shop->boards[b->index] & BOARD_NUMBER;
        b->place = b->stand;
        b->list = BoardListsFind(board);
        b->points = BoardModelLoad(board);
        b->picture = BoardPicturesLoad(board);
        b->colors = BoardPaintLoad(board / 3);
        b->step = 0;
    } else {
        ModelShow(0, b);
    }
    TaskSetStep(BoardShopBoardSlide);
}

/*
 * @routine 8002F518 BoardShopBoardSlide
 * WHAT IT DOES: Slides a board to its new spot.
 * HOW: Four steps of a quarter; then it counts itself as arrived.
 * Entry: the task. Exit: the shop's count of those that have arrived.
 */
void BoardShopBoardSlide(Board *b) {
    Xform unused;
    Shop *shop;
    s32 step;

    shop = SceneMemory();
    step = FIX(8);
    if (shop->scroll == TO_RIGHT) {
        step = FIX(-8);
    }
    b->stand.t.x += step;
    b->place = b->stand;
    b->step++;
    if (b->step == SLIDE_FRAMES) {
        b->step = 0;
        shop->arrived++;
        TaskSetStep(BoardShopBoardWait);
    }
    ModelShow(0, b);
}

/*
 * @routine 8002F5C8 BoardShopBoardWait
 * WHAT IT DOES: Shows a board until the player may choose again.
 * HOW: Then goes back to waiting for a slide.
 * Entry: the task. Exit: nothing.
 */
void BoardShopBoardWait(Board *b) {
    Xform unused;
    Shop *shop;

    shop = SceneMemory();
    if (shop->state == SHOP_CHOOSE) {
        TaskSetStep(BoardShopBoardStand);
    }
    ModelShow(0, b);
}

/*
 * @routine 8002F614 BoardShopBoardEnd
 * WHAT IT DOES: Gives back the board's shape and pictures.
 * HOW: Frees the three files.
 * Entry: the task. Exit: nothing.
 */
void BoardShopBoardEnd(Board *b) {
    b->points = BlockFree(b->points);
    b->picture = BlockFree(b->picture);
    b->colors = BlockFree(b->colors);
}

/*
 * @routine 8002F658 BoardShopSpareStart
 * WHAT IT DOES: Makes the board that slides out of the row, or into it, when more than three are for sale.
 * HOW: Leans it as the others; it has no shape yet.
 * Entry: the task. Exit: nothing.
 */
void BoardShopSpareStart(Board *b) {
    Xform tip;
    Xform lean;

    SceneMemory();
    b->stand = identity_matrix;
    lean = b->stand;
    tip = lean;
    TurnYX(&tip, 0x1000, 0x800);
    TurnZ(&lean, 0x1F00);
    XformJoin(&tip, &lean, &b->stand);
    b->step = 0;
    b->list = NULL;
    b->points = NULL;
    b->picture = NULL;
    b->colors = NULL;
    TaskSetEnd(BoardShopSpareEnd);
    TaskSetStep(BoardShopSpareWait);
}

/*
 * @routine 8002F72C BoardShopSpareWait
 * WHAT IT DOES: Waits for the row to slide and loads the board that is then two places from the cursor.
 * HOW: Starts at the spot on that side of the row and will move with it, going round at the ends of the list.
 * Entry: the task. Exit: nothing.
 */
void BoardShopSpareWait(Board *b) {
    Shop *shop;
    u8 board;

    shop = SceneMemory();
    if (shop->state == SHOP_SLIDE) {
        if (shop->scroll == TO_LEFT) {
            b->stand.t.x = FIX(0x20);
            b->slide = FIX(8);
            b->index = shop->cursor + 2;
            if (b->index >= shop->count) {
                b->index -= shop->count;
            }
        } else {
            b->stand.t.x = FIX(-0x20);
            b->slide = FIX(-8);
            b->index = shop->cursor - 2;
            if (b->index < 0) {
                b->index = shop->count + b->index;
            }
        }
        board = shop->boards[b->index];
        b->place = b->stand;
        board &= BOARD_NUMBER;
        b->list = BoardListsFind(board);
        b->points = BoardModelLoad(board);
        b->picture = BoardPicturesLoad(board);
        b->colors = BoardPaintLoad(board / 3);
        TaskSetStep(BoardShopSpareShow);
    }
}

/*
 * @routine 8002F860 BoardShopSpareShow
 * WHAT IT DOES: Shows the leaving board for one frame where it stands.
 * HOW: So that it sets off with the others, which load at that time.
 * Entry: the task. Exit: nothing.
 */
void BoardShopSpareShow(Board *b) {
    ModelShow(0, b);
    TaskSetStep(BoardShopSpareSlide);
}

/*
 * @routine 8002F88C BoardShopSpareSlide
 * WHAT IT DOES: Slides the leaving board out.
 * HOW: After four steps it counts itself as arrived and gives its pictures back.
 * Entry: the task. Exit: the shop's count of those that have arrived.
 */
void BoardShopSpareSlide(Board *b) {
    Shop *shop;

    shop = SceneMemory();
    b->stand.t.x += b->slide;
    b->place = b->stand;
    b->step++;
    if (b->step == SLIDE_FRAMES) {
        shop->arrived++;
        b->step = 0;
        b->points = BlockFree(b->points);
        b->picture = BlockFree(b->picture);
        b->colors = BlockFree(b->colors);
        TaskRunStep(BoardShopSpareRest);
    } else {
        ModelShow(0, b);
    }
}

/*
 * @routine 8002F948 BoardShopSpareRest
 * WHAT IT DOES: Waits until the slide is over.
 * HOW: Then waits for the next one, from this frame on.
 * Entry: nothing. Exit: nothing.
 */
void BoardShopSpareRest(void) {
    Shop *shop;

    shop = SceneMemory();
    if (shop->state != SHOP_SLIDE) {
        TaskRunStep(BoardShopSpareWait);
    }
}

/*
 * @routine 8002F980 BoardShopSpareEnd
 * WHAT IT DOES: Gives back the board's shape and pictures.
 * HOW: Frees the three files.
 * Entry: the task. Exit: nothing.
 */
void BoardShopSpareEnd(Board *b) {
    b->points = BlockFree(b->points);
    b->picture = BlockFree(b->picture);
    b->colors = BlockFree(b->colors);
}
