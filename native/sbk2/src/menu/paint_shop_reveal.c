/* The new design appears on a board in the paint shop: the old board is drawn
 * in a view that closes from above and from below, with sparks at both edges. */
#include "sbk2.h"
#include "shop.h"

#define FIX(n) ((n) * 0x10000)
#define SPARK_COUNT 20
#define FIRST_SPARK 0x10 /* eight pictures */
#define LAST_SPARK 0x17
#define WAIT 12         /* steps */

typedef struct Reveal {
    /* 0x00 */ View *view;
    /* 0x04 */ Model board;
    /* 0x40 */ Xform stand;
    /* 0x60 */ s16 top;
    /* 0x62 */ s16 bottom;
    /* 0x64 */ u8 wait;
} Reveal;
TASK_FITS(Reveal);

typedef struct Sparks {
    /* 0x0 */ Sprite *sparks;
    /* 0x4 */ u8 wait;
} Sparks;
TASK_FITS(Sparks);

/*
 * @routine 80030C70 PaintRevealStart
 * WHAT IT DOES: Makes the old board that is drawn over the new one, with a view of its own.
 * HOW: The view is a band of the picture; the scene's memory gets its edges, for the sparks.
 * Entry: the task. Exit: the shop's top and bottom.
 */
void PaintRevealStart(Reveal *r) {
    Xform camera;
    Xform tip;
    Xform lean;
    PaintShop *shop;
    u8 board;
    u8 design;

    if (!TickLast()) {
        return;
    }
    shop = SceneMemory();
    r->view = TaskGetBlock(sizeof(View));
    MenuViewFullScreen(r->view, 1, 0xB, 0);
    r->top = -0x34;
    r->bottom = 0x34;
    shop->top = r->top;
    shop->bottom = r->bottom;
    ViewSetPlace(r->view, 0, 0, -0x98, r->top, 0x97, r->bottom);
    XformOrbit(&camera, 0, 0, FIX(0x58), 0, 0, 0);
    ViewGroupSetCamera(r->view->group, &camera);
    r->stand = identity_matrix;
    lean = r->stand;
    tip = lean;
    TurnYX(&tip, 0x1000, 0x800);
    TurnZ(&lean, 0x1F00);
    XformJoin(&tip, &lean, &r->stand);
    r->stand.t.z = FIX(-8);
    board = shop->level + shop->kind * 3;
    design = saved_game->boards[board];
    r->board.at = r->stand;
    r->board.lists = BoardListsFind(board);
    r->board.shapes = BoardModelLoad(board);
    r->board.pictures = BoardPicturesLoad(board);
    r->board.paint = BoardPaintLoad(design - 1);
    TaskSetEnd(PaintRevealEnd);
    r->wait = WAIT;
    TaskSetStep(PaintRevealWait);
}

/*
 * @routine 80030E54 PaintRevealWait
 * WHAT IT DOES: Shows the old board for 12 steps.
 * HOW: Counts down, then the view begins to close.
 * Entry: the task. Exit: nothing.
 */
void PaintRevealWait(Reveal *r) {
    if (TickLast()) {
        r->wait--;
        if (r->wait == 0) {
            TaskSetStep(PaintRevealClose);
        }
    }
    ViewClearDepth(r->view);
    ModelShow(1, &r->board);
}

/*
 * @routine 80030EAC PaintRevealClose
 * WHAT IT DOES: Closes the view on the old board, so that the new one shows.
 * HOW: One line from above and one from below each step; at the middle the view goes and the task ends.
 * Entry: the task. Exit: the shop's top and bottom; its timer, 1, at the end.
 */
void PaintRevealClose(Reveal *r) {
    PaintShop *shop;

    shop = SceneMemory();
    if (TickWhole()) {
        r->top++;
        r->bottom--;
        shop->top = r->top;
        shop->bottom = r->bottom;
        ViewSetPlace(r->view, 0, 0, -0x98, r->top, 0x97, r->bottom);
        if (r->top == 0) {
            shop->timer = 1;
            ViewRemove(r->view);
            TaskEnd();
            return;
        }
    }
    ViewClearDepth(r->view);
    ModelShow(1, &r->board);
}

/*
 * @routine 80030F6C PaintRevealEnd
 * WHAT IT DOES: Gives back the old board and its view.
 * HOW: Frees the four pieces.
 * Entry: the task. Exit: nothing.
 */
void PaintRevealEnd(Reveal *r) {
    r->view = BlockFree(r->view);
    r->board.shapes = BlockFree(r->board.shapes);
    r->board.pictures = BlockFree(r->board.pictures);
    r->board.paint = BlockFree(r->board.paint);
}

/*
 * @routine 80030FBC PaintSparksStart
 * WHAT IT DOES: Makes twenty sparks, ten along each edge of the view that closes.
 * HOW: Six dots apart, at a random height near the edge and with a random picture.
 * Entry: the task. Exit: nothing.
 */
void PaintSparksStart(Sparks *t) {
    PaintShop *shop;
    const SpriteSheet *sheet;
    s32 i;
    s32 jump;

    if (!TickLast()) {
        return;
    }
    shop = SceneMemory();
    sheet = LoadPacked(FILE_DESIGN_PICTURES);
    t->sparks = TaskGetBlock(SPARK_COUNT * sizeof(Sprite));
    TaskSetEnd(PaintSparksEnd);
    for (i = 0; i < SPARK_COUNT; i++) {
        if (i < SPARK_COUNT / 2) {
            t->sparks[i].x = i * 6 - 0x24;
            jump = RandomNextSecond();
            t->sparks[i].y = shop->top - 10 + (jump & 7);
        } else {
            t->sparks[i].x = (i - SPARK_COUNT / 2) * 6 - 0x24;
            jump = RandomNextSecond();
            t->sparks[i].y = shop->bottom - 10 + (jump & 7);
        }
        t->sparks[i].sheet = sheet;
        t->sparks[i].frame = (RandomNextSecond() & 7) | FIRST_SPARK;
    }
    t->wait = WAIT;
    TaskSetStep(PaintSparksWait);
}

/*
 * @routine 80031100 PaintSparksWait
 * WHAT IT DOES: Waits as long as the old board does.
 * HOW: Counts 12 steps down.
 * Entry: the task. Exit: nothing.
 */
void PaintSparksWait(Sparks *t) {
    if (!TickLast()) {
        return;
    }
    t->wait--;
    if (t->wait == 0) {
        TaskSetStep(PaintSparksUpdate);
    }
}

/*
 * @routine 80031138 PaintSparksUpdate
 * WHAT IT DOES: Makes the sparks jump along the edges of the view until it has closed.
 * HOW: A new random height each step, a new picture every fourth.
 * Entry: the task. Exit: nothing.
 */
void PaintSparksUpdate(Sparks *t) {
    PaintShop *shop;
    s32 i;
    s32 edge;

    shop = SceneMemory();
    if (TickWhole()) {
        t->wait = (t->wait + 1) & 3;
        for (i = 0; i < SPARK_COUNT; i++) {
            edge = i < SPARK_COUNT / 2 ? shop->top : shop->bottom;
            t->sparks[i].y = edge - 10 + (RandomNextSecond() & 7);
            DrawCut(&t->sparks[i]);     /* they jump, they do not travel */
            if (t->wait == 0) {
                t->sparks[i].frame++;
                if (t->sparks[i].frame > LAST_SPARK) {
                    t->sparks[i].frame = FIRST_SPARK;
                }
            }
        }
    }
    for (i = 0; i < SPARK_COUNT; i++) {
        DrawAdd(8, 0, SheetSpriteDraw, &t->sparks[i]);
    }
    if (TickLast() && shop->top == 0) {
        TaskEnd();
    }
}

/*
 * @routine 80031248 PaintSparksEnd
 * WHAT IT DOES: Gives back the sparks and their sheet.
 * HOW: Frees the sheet, which the first one names, then the sparks.
 * Entry: the task. Exit: nothing.
 */
void PaintSparksEnd(Sparks *t) {
    t->sparks->sheet = BlockFree(t->sparks->sheet);
    t->sparks = BlockFree(t->sparks);
}
