/* The board on show in the paint shop, and the one that makes room for it. */
#include "sbk2.h"
#include "shop.h"

#define FIX(n) ((n) * 0x10000)
#define SLIDE_STEPS 6

/* PaintShop.state, as far as the boards look at it */
enum {
    PAINT_START = 1, PAINT_NEXT_KIND = 3, PAINT_CHOOSE = 12, PAINT_NEW_DESIGN = 26, PAINT_LEAVE = 50
};

/*
 * WHAT IT DOES: Tells how far a board goes in a step on its way between the middle and a place out of sight.
 * HOW: On the console's screen a board is out of sight 0x60 from the middle. In a wider window it is as much farther
 *   as the window is wider.
 * Entry: nothing. Exit: the way of one step; SLIDE_STEPS of them lead there.
 */
static s32 OutwardStep(void) {
    f32 wide;

    wide = (ScreenRight() - ScreenLeft()) / 320.0f;
    if (wide < 1.0f) {
        wide = 1.0f;
    }
    return FIX(0x10) * wide;
}

/*
 * @routine 80031288 PaintShopBoardStart
 * WHAT IT DOES: Makes the board on show: the first one, with the design it has.
 * HOW: Leans it back and places it outside on the right.
 * Entry: the task. Exit: nothing.
 */
void PaintShopBoardStart(ShopBoard *b) {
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
    b->slide = -OutwardStep();
    b->stand.t.x = -SLIDE_STEPS * b->slide;
    b->stand.t.z = FIX(-8);
    design = saved_game->boards[0];
    b->model.at = b->stand;
    b->model.lists = BoardListsFind(0);
    b->model.shapes = BoardModelLoad(0);
    b->model.pictures = BoardPicturesLoad(0);
    b->model.paint = BoardPaintLoad(design - 1);
    TaskSetEnd(PaintShopBoardEnd);
    TaskSetStep(PaintShopBoardWait);
}

/*
 * @routine 800313A4 PaintShopBoardWait
 * WHAT IT DOES: Waits until the shop is open.
 * HOW: Then lets the board slide in.
 * Entry: nothing. Exit: nothing.
 */
void PaintShopBoardWait(void *task) {
    PaintShop *shop;

    shop = SceneMemory();
    if (TickWhole() && shop->state == PAINT_START) {
        TaskRunStep(PaintShopBoardEnter);
    }
}

/*
 * @routine 800313DC PaintShopBoardEnter
 * WHAT IT DOES: Slides the first board in.
 * HOW: Six steps to the middle; then the player may choose.
 * Entry: the task. Exit: the shop's state at the end.
 */
void PaintShopBoardEnter(ShopBoard *b) {
    PaintShop *shop;

    shop = SceneMemory();
    b->stand.t.x += TickPart(b->slide);
    b->model.at = b->stand;
    if (TickLast() && b->stand.t.x == 0) {
        shop->state = PAINT_CHOOSE;
        TaskRunStep(PaintShopBoardStand);
    }
    ModelShow(0, &b->model);
}

/*
 * @routine 80031458 PaintShopBoardStand
 * WHAT IT DOES: Shows the board and does what the shop's state asks: another board, a new design, or leaving.
 * HOW: For another board it gives its pictures back at once and is not drawn in this step.
 * Entry: the task. Exit: nothing.
 */
void PaintShopBoardStand(ShopBoard *b) {
    PaintShop *shop;

    shop = SceneMemory();
    if (TickWhole() && shop->state == PAINT_NEXT_KIND) {
        b->model.shapes = BlockFree(b->model.shapes);
        b->model.pictures = BlockFree(b->model.pictures);
        b->model.paint = BlockFree(b->model.paint);
        b->step = 0;
        TaskSetStep(PaintShopBoardLoadNext);
        return;
    }
    if (TickLast()) {
        if (shop->state == PAINT_NEW_DESIGN) {
            TaskSetStep(PaintShopBoardUnpaint);
        } else if (shop->state == PAINT_LEAVE) {
            b->slide = OutwardStep();
            TaskSetStep(PaintShopBoardLeave);
        }
    }
    ModelShow(0, &b->model);
}

/*
 * @routine 80031510 PaintShopBoardLoadNext
 * WHAT IT DOES: Loads the next board outside the picture.
 * HOW: On the side it comes from, with the design it has.
 * Entry: the task. Exit: nothing.
 */
void PaintShopBoardLoadNext(ShopBoard *b) {
    PaintShop *shop;
    u8 design;

    shop = SceneMemory();
    if (TickWhole()) {
        b->step = 1;
    }
    if (!TickLast() || b->step == 0) {
        return;     /* the step in which the last board was given back is not yet over */
    }
    b->step = 0;
    if (shop->scroll == 0) {
        b->slide = OutwardStep();
    } else {
        b->slide = -OutwardStep();
    }
    b->stand.t.x = -SLIDE_STEPS * b->slide;
    design = saved_game->boards[shop->coming];
    b->model.at = b->stand;
    b->model.lists = BoardListsFind(shop->coming);
    b->model.shapes = BoardModelLoad(shop->coming);
    b->model.pictures = BoardPicturesLoad(shop->coming);
    b->model.paint = BoardPaintLoad(design - 1);
    DrawCut(&b->model);
    TaskSetStep(PaintShopBoardSlideIn);
}

/*
 * @routine 800315C0 PaintShopBoardSlideIn
 * WHAT IT DOES: Slides the next board to the middle.
 * HOW: Six steps; then it counts itself off the ones that move.
 * Entry: the task. Exit: the shop's count of moving boards.
 */
void PaintShopBoardSlideIn(ShopBoard *b) {
    PaintShop *shop;

    shop = SceneMemory();
    b->stand.t.x += TickPart(b->slide);
    b->model.at = b->stand;
    if (TickLast() && b->stand.t.x == 0) {
        shop->moving--;
        TaskSetStep(PaintShopBoardStand);
    }
    ModelShow(0, &b->model);
}

/*
 * @routine 8003165C PaintShopBoardUnpaint
 * WHAT IT DOES: Gives the board's pictures back, for its new design.
 * HOW: Frees them; the new ones are loaded in the next step.
 * Entry: the task. Exit: nothing.
 */
void PaintShopBoardUnpaint(ShopBoard *b) {
    if (!TickLast()) {
        return;
    }
    b->model.shapes = BlockFree(b->model.shapes);
    b->model.pictures = BlockFree(b->model.pictures);
    b->model.paint = BlockFree(b->model.paint);
    TaskSetStep(PaintShopBoardRepaint);
}

/*
 * @routine 800316AC PaintShopBoardRepaint
 * WHAT IT DOES: Loads the board again with the design under the cursor.
 * HOW: The list's row gives the design.
 * Entry: the task. Exit: nothing.
 */
void PaintShopBoardRepaint(ShopBoard *b) {
    PaintShop *shop;
    u8 board;
    u8 design;

    shop = SceneMemory();
    if (!TickLast()) {
        return;
    }
    design = shop->row;
    design = shop->designs[shop->rows[design]];
    board = shop->level + shop->kind * 3;
    b->model.at = b->stand;
    b->model.lists = BoardListsFind(board);
    b->model.shapes = BoardModelLoad(board);
    b->model.pictures = BoardPicturesLoad(board);
    b->model.paint = BoardPaintLoad(design);
    TaskSetStep(PaintShopBoardStand);
}

/*
 * @routine 80031758 PaintShopBoardLeave
 * WHAT IT DOES: Slides the board out when the player leaves the shop.
 * HOW: Six steps to the right; then it tells the shop and ends.
 * Entry: the task. Exit: the shop's mark that it is gone.
 */
void PaintShopBoardLeave(ShopBoard *b) {
    PaintShop *shop;

    shop = SceneMemory();
    b->stand.t.x += TickPart(b->slide);
    b->model.at = b->stand;
    if (TickLast() && b->stand.t.x == SLIDE_STEPS * b->slide) {
        shop->gone = 1;
        TaskEnd();
    } else {
        ModelShow(0, &b->model);
    }
}

/*
 * @routine 800317D4 PaintShopBoardEnd
 * WHAT IT DOES: Gives back the board's shape and pictures.
 * HOW: Frees the three files.
 * Entry: the task. Exit: nothing.
 */
void PaintShopBoardEnd(ShopBoard *b) {
    b->model.shapes = BlockFree(b->model.shapes);
    b->model.pictures = BlockFree(b->model.pictures);
    b->model.paint = BlockFree(b->model.paint);
}

/*
 * @routine 80031818 PaintShopOldBoardStart
 * WHAT IT DOES: Makes the board that slides out while the next one comes in.
 * HOW: Stands in the middle as the board on show did.
 * Entry: the task. Exit: nothing.
 */
void PaintShopOldBoardStart(ShopBoard *b) {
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
    b->slide = shop->scroll == 1 ? -OutwardStep() : OutwardStep();
    b->model.at = b->stand;
    board = shop->leaving;
    design = saved_game->boards[board];
    b->model.lists = BoardListsFind(board);
    b->model.shapes = BoardModelLoad(board);
    b->model.pictures = BoardPicturesLoad(board);
    b->model.paint = BoardPaintLoad(design - 1);
    TaskSetEnd(PaintShopOldBoardEnd);
    TaskRunStep(PaintShopOldBoardSlide);
}

/*
 * @routine 80031944 PaintShopOldBoardSlide
 * WHAT IT DOES: Slides the leaving board out.
 * HOW: Six steps to the side the next one does not come from; then the task ends.
 * Entry: the task. Exit: nothing.
 */
void PaintShopOldBoardSlide(ShopBoard *b) {
    b->stand.t.x += TickPart(b->slide);
    b->model.at = b->stand;
    ModelShow(0, &b->model);
    if (TickLast() && b->stand.t.x == SLIDE_STEPS * b->slide) {
        TaskEnd();
    }
}

/*
 * @routine 800319C8 PaintShopOldBoardEnd
 * WHAT IT DOES: Gives back the board's shape and pictures.
 * HOW: Frees the three files.
 * Entry: the task. Exit: nothing.
 */
void PaintShopOldBoardEnd(ShopBoard *b) {
    b->model.shapes = BlockFree(b->model.shapes);
    b->model.pictures = BlockFree(b->model.pictures);
    b->model.paint = BlockFree(b->model.paint);
}
