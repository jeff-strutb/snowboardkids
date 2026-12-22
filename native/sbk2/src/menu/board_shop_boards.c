/* The boards on show in the board shop: up to three stand there, and with more
 * for sale a fourth comes in at the side when the row slides. */
#include "sbk2.h"
#include "shop.h"

#define FIX(n) ((n) * 0x10000)
#define BOARD_NUMBER 0x1F  /* the rest of the byte says whether it is sold */
#define SLIDE_STEPS 4
#define TO_LEFT 1
#define TO_RIGHT 2
#define SIDE FIX(0x20)      /* how far a spot is from the next */

enum { SHOP_CHOOSE = 1, SHOP_SLIDE = 2 };

/*
 * WHAT IT DOES: Tells how far a board goes in a step on its way between a spot at the side and a place out of sight.
 * HOW: On the console's screen a board is out of sight 0x40 from the middle. In a wider window it is as much farther
 *   as the window is wider.
 * Entry: nothing. Exit: the way of one step; SLIDE_STEPS of them lead there.
 */
static s32 OutwardStep(void) {
    f32 wide;

    wide = (ScreenRight() - ScreenLeft()) / 320.0f;
    if (wide < 1.0f) {
        wide = 1.0f;
    }
    return ((s32)(FIX(0x40) * wide) - SIDE) / SLIDE_STEPS;
}

/*
 * @routine 8002F12C BoardShopBoardStart
 * WHAT IT DOES: Makes one of the boards that stand in the shop.
 * HOW: Leans it back, gives it its place in the row (a single one stays in the middle) and loads its shape and pictures by its number.
 * Entry: the task, its index and spot set by its maker. Exit: nothing.
 */
void BoardShopBoardStart(ShopBoard *b) {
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
    b->model.at = b->stand;
    board &= BOARD_NUMBER;
    b->model.lists = BoardListsFind(board);
    b->model.shapes = BoardModelLoad(board);
    b->model.pictures = BoardPicturesLoad(board);
    b->model.paint = BoardPaintLoad(board / 3);
    b->step = 0;
    TaskSetEnd(BoardShopBoardEnd);
    TaskSetStep(BoardShopBoardStand);
}

/*
 * @routine 8002F290 BoardShopBoardStand
 * WHAT IT DOES: Shows a board and waits for the row to slide.
 * HOW: Then it takes the next spot; one that leaves the row at one side starts again beyond the other, out of the window, to come back as another board.
 * Entry: the task. Exit: nothing.
 */
void BoardShopBoardStand(ShopBoard *b) {
    Shop *shop;

    shop = SceneMemory();
    if (TickLast() && shop->state == SHOP_SLIDE) {
        b->slide = shop->scroll == TO_RIGHT ? -FIX(8) : FIX(8);
        if (shop->scroll == TO_RIGHT && b->spot == 0) {
            b->slide = -OutwardStep();
            b->spot = 2;
            b->stand.t.x = SIDE - SLIDE_STEPS * b->slide;
            b->step = 1;
        } else if (shop->scroll == TO_LEFT && b->spot == 2) {
            b->slide = OutwardStep();
            b->stand.t.x = -SIDE - SLIDE_STEPS * b->slide;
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
    ModelShow(0, &b->model);
}

/*
 * @routine 8002F36C BoardShopBoardUnload
 * WHAT IT DOES: Gives back the pictures of a board that changes into another.
 * HOW: Frees them and does not draw the board from then on; the others are drawn.
 * Entry: the task. Exit: nothing.
 */
void BoardShopBoardUnload(ShopBoard *b) {
    if (b->step == 0) {
        ModelShow(0, &b->model);
    }
    if (!TickLast()) {
        return;
    }
    if (b->step != 0) {
        b->model.shapes = BlockFree(b->model.shapes);
        b->model.pictures = BlockFree(b->model.pictures);
        b->model.paint = BlockFree(b->model.paint);
    }
    TaskSetStep(BoardShopBoardLoad);
}

/*
 * @routine 8002F3E4 BoardShopBoardLoad
 * WHAT IT DOES: Loads the board that comes in at the side.
 * HOW: It is the one before or behind the cursor, going round at the ends.
 * Entry: the task. Exit: nothing.
 */
void BoardShopBoardLoad(ShopBoard *b) {
    Shop *shop;
    s8 board;

    shop = SceneMemory();
    if (b->step == 0) {
        ModelShow(0, &b->model);
    }
    if (!TickLast()) {
        return;
    }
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
        b->model.at = b->stand;
        b->model.lists = BoardListsFind(board);
        b->model.shapes = BoardModelLoad(board);
        b->model.pictures = BoardPicturesLoad(board);
        b->model.paint = BoardPaintLoad(board / 3);
        b->step = 0;
        DrawCut(&b->model);
    }
    TaskSetStep(BoardShopBoardSlide);
}

/*
 * @routine 8002F518 BoardShopBoardSlide
 * WHAT IT DOES: Slides a board to its new spot.
 * HOW: Four steps of a quarter each; then it counts itself as arrived.
 * Entry: the task. Exit: the shop's count of those that have arrived.
 */
void BoardShopBoardSlide(ShopBoard *b) {
    Shop *shop;

    shop = SceneMemory();
    b->stand.t.x += TickPart(b->slide);
    b->model.at = b->stand;
    if (TickLast()) {
        b->step++;
        if (b->step == SLIDE_STEPS) {
            b->step = 0;
            shop->arrived++;
            TaskSetStep(BoardShopBoardWait);
        }
    }
    ModelShow(0, &b->model);
}

/*
 * @routine 8002F5C8 BoardShopBoardWait
 * WHAT IT DOES: Shows a board until the player may choose again.
 * HOW: Then goes back to waiting for a slide.
 * Entry: the task. Exit: nothing.
 */
void BoardShopBoardWait(ShopBoard *b) {
    Shop *shop;

    shop = SceneMemory();
    if (TickLast() && shop->state == SHOP_CHOOSE) {
        TaskSetStep(BoardShopBoardStand);
    }
    ModelShow(0, &b->model);
}

/*
 * @routine 8002F614 BoardShopBoardEnd
 * WHAT IT DOES: Gives back the board's shape and pictures.
 * HOW: Frees the three files.
 * Entry: the task. Exit: nothing.
 */
void BoardShopBoardEnd(ShopBoard *b) {
    b->model.shapes = BlockFree(b->model.shapes);
    b->model.pictures = BlockFree(b->model.pictures);
    b->model.paint = BlockFree(b->model.paint);
}

/*
 * @routine 8002F658 BoardShopSpareStart
 * WHAT IT DOES: Makes the board that slides out of the row, or into it, when more than three are for sale.
 * HOW: Leans it as the others; it has no shape yet.
 * Entry: the task. Exit: nothing.
 */
void BoardShopSpareStart(ShopBoard *b) {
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
    b->model.lists = NULL;
    b->model.shapes = NULL;
    b->model.pictures = NULL;
    b->model.paint = NULL;
    TaskSetEnd(BoardShopSpareEnd);
    TaskSetStep(BoardShopSpareWait);
}

/*
 * @routine 8002F72C BoardShopSpareWait
 * WHAT IT DOES: Waits for the row to slide and loads the board that is then two places from the cursor.
 * HOW: Starts at the spot on that side of the row and will move with it, going round at the ends of the list.
 * Entry: the task. Exit: nothing.
 */
void BoardShopSpareWait(ShopBoard *b) {
    Shop *shop;
    u8 board;

    shop = SceneMemory();
    if (TickLast() && shop->state == SHOP_SLIDE) {
        if (shop->scroll == TO_LEFT) {
            b->stand.t.x = SIDE;
            b->slide = OutwardStep();
            b->index = shop->cursor + 2;
            if (b->index >= shop->count) {
                b->index -= shop->count;
            }
        } else {
            b->stand.t.x = -SIDE;
            b->slide = -OutwardStep();
            b->index = shop->cursor - 2;
            if (b->index < 0) {
                b->index = shop->count + b->index;
            }
        }
        board = shop->boards[b->index];
        b->model.at = b->stand;
        board &= BOARD_NUMBER;
        b->model.lists = BoardListsFind(board);
        b->model.shapes = BoardModelLoad(board);
        b->model.pictures = BoardPicturesLoad(board);
        b->model.paint = BoardPaintLoad(board / 3);
        DrawCut(&b->model);
        TaskSetStep(BoardShopSpareShow);
    }
}

/*
 * @routine 8002F860 BoardShopSpareShow
 * WHAT IT DOES: Shows the leaving board for one step where it stands.
 * HOW: So that it sets off with the others, which load at that time.
 * Entry: the task. Exit: nothing.
 */
void BoardShopSpareShow(ShopBoard *b) {
    ModelShow(0, &b->model);
    if (TickLast()) {
        TaskSetStep(BoardShopSpareSlide);
    }
}

/*
 * @routine 8002F88C BoardShopSpareSlide
 * WHAT IT DOES: Slides the leaving board out.
 * HOW: After four steps it counts itself as arrived and gives its pictures back.
 * Entry: the task. Exit: the shop's count of those that have arrived.
 */
void BoardShopSpareSlide(ShopBoard *b) {
    Shop *shop;

    shop = SceneMemory();
    b->stand.t.x += TickPart(b->slide);
    b->model.at = b->stand;
    if (TickLast()) {
        b->step++;
    }
    if (b->step == SLIDE_STEPS) {
        shop->arrived++;
        b->step = 0;
        b->model.shapes = BlockFree(b->model.shapes);
        b->model.pictures = BlockFree(b->model.pictures);
        b->model.paint = BlockFree(b->model.paint);
        TaskRunStep(BoardShopSpareRest);
    } else {
        ModelShow(0, &b->model);
    }
}

/*
 * @routine 8002F948 BoardShopSpareRest
 * WHAT IT DOES: Waits until the slide is over.
 * HOW: Then waits for the next one, from this tick on.
 * Entry: nothing. Exit: nothing.
 */
void BoardShopSpareRest(void *task) {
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
void BoardShopSpareEnd(ShopBoard *b) {
    b->model.shapes = BlockFree(b->model.shapes);
    b->model.pictures = BlockFree(b->model.pictures);
    b->model.paint = BlockFree(b->model.paint);
}
