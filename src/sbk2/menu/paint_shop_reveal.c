/* The new design appears on a board in the paint shop: the old board is drawn
 * in a view that closes from above and from below, with sparks at both edges. */
#include "sbk2.h"

#define FIX(n) ((n) * 0x10000)
#define SPARKS designs_sheet, designs_sheet_end, 0x9488
#define SPARK_COUNT 20
#define FIRST_SPARK 0x10 /* eight frames */
#define LAST_SPARK 0x17
#define WAIT 12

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

typedef struct {
    /* 0x0 */ s16 x;
    /* 0x2 */ s16 y;
    /* 0x4 */ void *sheet;
    /* 0x8 */ u16 frame;
    /* 0xA */ u8 palette;
} Glyph; /* 0xC */

typedef struct {
    /* 0x00 */ Xform place;
    /* 0x20 */ void *list;
    /* 0x24 */ void *points;
    /* 0x28 */ void *picture;
    /* 0x2C */ void *colors;
    /* 0x30 */ u8 pad30[0xC];
} Model; /* 0x3C */

typedef struct {
    /* 0x00 */ View *view;
    /* 0x04 */ Model board;
    /* 0x40 */ Xform stand;
    /* 0x60 */ s16 top;
    /* 0x62 */ s16 bottom;
    /* 0x64 */ u8 wait;
} Reveal;

typedef struct {
    /* 0x0 */ Glyph *sparks;
    /* 0x4 */ u8 wait;
} Sparks;

extern SaveData *saved_game;
extern Xform identity_matrix; /* no turn, no place */
extern u8 designs_sheet[], designs_sheet_end[]; /* in the cartridge */

void SheetSpriteDraw();
void MenuViewFullScreen(void *view, s32 unk1, s32 unk2, u8 unk3);
void *BoardModelLoad(s16 board);
void *BoardPicturesLoad(s16 board);
void *BoardPaintLoad(s16 design);
void *BoardListsFind(s16 board);
void ModelShow(s32 view, void *model);
void TaskSetStep();
void TaskSetEnd();
void TaskEnd(void);
void TurnZ(Xform *to, s16 turn);
void TurnYX(Xform *to, s32 a, s16 b);
void XformJoin(Xform *a, Xform *b, Xform *to);
void XformOrbit(Xform *to, s32 x, s32 y, s32 z, s32 unk4, s32 unk5, s32 unk6);
void ViewSetPlace(void *view, s32 x, s32 y, s32 left, s32 top, s32 right, s32 bottom);
void ViewGroupSetCamera(u16 view, Xform *camera);
void ViewClearDepth(void *view);
void ViewRemove(void *view);
void DrawAdd(s32 view, s32 order, void (*draw)(), void *what);
u8 RandomNextSecond(void);

void PaintRevealWait();
void PaintRevealClose();
void PaintRevealEnd();
void PaintSparksWait();
void PaintSparksUpdate();
void PaintSparksEnd();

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

    shop = SceneMemory();
    r->view = TaskGetBlock(sizeof(View));
    MenuViewFullScreen(r->view, 1, 0xB, 0);
    r->top = -0x34;
    r->bottom = 0x34;
    shop->top = r->top;
    shop->bottom = r->bottom;
    ViewSetPlace(r->view, 0, 0, -0x98, r->top, 0x97, r->bottom);
    XformOrbit(&camera, 0, 0, FIX(0x58), 0, 0, 0);
    ViewGroupSetCamera(r->view->id, &camera);
    r->stand = identity_matrix;
    lean = r->stand;
    tip = lean;
    TurnYX(&tip, 0x1000, 0x800);
    TurnZ(&lean, 0x1F00);
    XformJoin(&tip, &lean, &r->stand);
    r->stand.t.z = FIX(-8);
    board = shop->level + shop->kind * 3;
    design = saved_game->boards[board];
    r->board.place = r->stand;
    r->board.list = BoardListsFind(board);
    r->board.points = BoardModelLoad(board);
    r->board.picture = BoardPicturesLoad(board);
    r->board.colors = BoardPaintLoad(design - 1);
    TaskSetEnd(PaintRevealEnd);
    r->wait = WAIT;
    TaskSetStep(PaintRevealWait);
}

/*
 * @routine 80030E54 PaintRevealWait
 * WHAT IT DOES: Shows the old board for 12 frames.
 * HOW: Counts down, then the view begins to close.
 * Entry: the task. Exit: nothing.
 */
void PaintRevealWait(Reveal *r) {
    r->wait--;
    if (r->wait == 0) {
        TaskSetStep(PaintRevealClose);
    }
    ViewClearDepth(r->view);
    ModelShow(1, &r->board);
}

/*
 * @routine 80030EAC PaintRevealClose
 * WHAT IT DOES: Closes the view on the old board, so that the new one shows.
 * HOW: One line from above and one from below each frame; at the middle the view goes and the task ends.
 * Entry: the task. Exit: the shop's top and bottom; its timer, 1, at the end.
 */
void PaintRevealClose(Reveal *r) {
    PaintShop *shop;

    shop = SceneMemory();
    r->top++;
    r->bottom--;
    shop->top = r->top;
    shop->bottom = r->bottom;
    ViewSetPlace(r->view, 0, 0, -0x98, r->top, 0x97, r->bottom);
    if (r->top == 0) {
        shop->timer = 1;
        ViewRemove(r->view);
        TaskEnd();
    } else {
        ViewClearDepth(r->view);
        ModelShow(1, &r->board);
    }
}

/*
 * @routine 80030F6C PaintRevealEnd
 * WHAT IT DOES: Gives back the old board and its view.
 * HOW: Frees the four pieces.
 * Entry: the task. Exit: nothing.
 */
void PaintRevealEnd(Reveal *r) {
    r->view = BlockFree(r->view);
    r->board.points = BlockFree(r->board.points);
    r->board.picture = BlockFree(r->board.picture);
    r->board.colors = BlockFree(r->board.colors);
}

/*
 * @routine 80030FBC PaintSparksStart
 * WHAT IT DOES: Makes twenty sparks, ten along each edge of the view that closes.
 * HOW: Six dots apart, at a random height near the edge and with a random picture.
 * Entry: the task. Exit: nothing.
 */
void PaintSparksStart(Sparks *t) {
    PaintShop *shop;
    void *sheet;
    s32 i;
    s32 jump;

    shop = SceneMemory();
    sheet = LoadPacked(SPARKS);
    t->sparks = TaskGetBlock(SPARK_COUNT * sizeof(Glyph));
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
 * HOW: Counts 12 frames down.
 * Entry: the task. Exit: nothing.
 */
void PaintSparksWait(Sparks *t) {
    t->wait--;
    if (t->wait == 0) {
        TaskSetStep(PaintSparksUpdate);
    }
}

/*
 * @routine 80031138 PaintSparksUpdate
 * WHAT IT DOES: Makes the sparks jump along the edges of the view until it has closed.
 * HOW: A new random height each frame, a new picture every fourth.
 * Entry: the task. Exit: nothing.
 */
void PaintSparksUpdate(Sparks *t) {
    PaintShop *shop;
    s32 i;
    s32 jump;

    shop = SceneMemory();
    t->wait = (t->wait + 1) & 3;
    for (i = 0; i < SPARK_COUNT; i++) {
        if (i < SPARK_COUNT / 2) {
            jump = RandomNextSecond();
            t->sparks[i].y = shop->top - 10 + (jump & 7);
        } else {
            jump = RandomNextSecond();
            t->sparks[i].y = shop->bottom - 10 + (jump & 7);
        }
        if (t->wait == 0) {
            t->sparks[i].frame++;
            if (t->sparks[i].frame > LAST_SPARK) {
                t->sparks[i].frame = FIRST_SPARK;
            }
        }
        DrawAdd(8, 0, SheetSpriteDraw, &t->sparks[i]);
    }
    if (shop->top == 0) {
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
