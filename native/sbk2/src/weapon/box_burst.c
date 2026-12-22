/* The burst an item box makes when a rider touches it: eight shapes, one a step. */
#include "sbk2.h"

#define BURST_STEPS 8
#define BURST_CORNERS 24        /* of each step */
#define FIRST_CORNER 44

typedef struct BoxBurst {
    /* 0x00 */ const SpriteSheet *pictures;
    /* 0x04 */ FoundPicture image;
    /* 0x10 */ Xform at;
    /* 0x30 */ Mtx *mtx;
    /* 0x34 */ Vtx *corners;
    /* 0x38 */ s32 step;
    /* 0x3C */ s32 kind;      /* the box's: 0 shots, 1 items */
} BoxBurst;

extern Gfx box_burst_list[];    /* draws the burst from the corners it is given */

/*
 * @routine 800492C0 BoxBurstLoad
 * WHAT IT DOES: Loads the burst's pictures.
 * HOW: They come from the file of the weapons' pictures.
 * Entry: the task. Exit: nothing.
 */
void BoxBurstLoad(BoxBurst *o) {
    o->pictures = EffectPicturesLoad();
    TaskSetEnd(BoxBurstFree);
    TaskRunStep(BoxBurstBegin);
}

/*
 * @routine 80049300 BoxBurstBegin
 * WHAT IT DOES: Finds the burst's picture.
 * HOW: Number 0x33 for a box of shots, 0x34 for one of items.
 * Entry: the task. Exit: nothing.
 */
void BoxBurstBegin(BoxBurst *o) {
    SheetFindPicture(o->pictures, o->kind == 0 ? 0x33 : 0x34, &o->image);
    o->step = 0;
    TaskRunStep(BoxBurstRun);
}

/*
 * @routine 8004934C BoxBurstRun
 * WHAT IT DOES: Shows the burst's eight steps.
 * HOW: Each step has corners of its own.
 * Entry: the task. Exit: nothing.
 */
void BoxBurstRun(BoxBurst *o) {
    Race *race;
    s32 i;

    race = SceneMemory();
    if (o->step == BURST_STEPS) {
        TaskEnd();
        return;
    }
    o->corners = &race->corners[FIRST_CORNER + o->step * BURST_CORNERS];
    o->mtx = NULL;
    for (i = 0; i < 4; i++) {
        DrawAdd(i, 1, BoxBurstDraw, o);
    }
    if (race->paused == 0 && TickLast()) {
        o->step++;
    }
}

/*
 * @routine 80049404 BoxBurstFree
 * WHAT IT DOES: Gives back the burst's pictures.
 * HOW: Frees the file.
 * Entry: the task. Exit: nothing.
 */
void BoxBurstFree(BoxBurst *o) {
    o->pictures = BlockFree(o->pictures);
}

/*
 * @routine 80049430 BoxBurstDraw
 * WHAT IT DOES: Draws the burst in one view.
 * HOW: Loads its picture; the matrix is made by the first view and used by the others. Without room for one nothing is drawn.
 * Entry: the task. Exit: nothing.
 */
void BoxBurstDraw(BoxBurst *o) {
    gDPPipeSync(draw_list_end++);
    gDPSetTextureLUT(draw_list_end++, G_TT_RGBA16);
    drawn_last = -1;
    gDPLoadTextureBlock_4b(draw_list_end++, o->image.image, G_IM_FMT_CI, o->image.width, o->image.height, 0, G_TX_WRAP, G_TX_WRAP, 0, 0, 0, 0);
    gDPLoadTLUT_pal16(draw_list_end++, 0, o->image.palette);
    if (o->mtx == NULL) {
        o->mtx = PictureAlloc(sizeof(Mtx));
        if (o->mtx == NULL) {
            return;
        }
        MatrixFromXformSmall(&o->at, o->mtx);
    }
    gDPPipeSync(draw_list_end++);
    gDPSetTexturePersp(draw_list_end++, G_TP_PERSP);
    gxVertices(draw_list_end++, o->corners);
    gSPMatrixOf(draw_list_end++, o->mtx, G_MTX_LOAD, o, 0);
    gSPDisplayList(draw_list_end++, box_burst_list);
}

/*
 * @routine 80049794 BoxBurstMake
 * WHAT IT DOES: Makes a burst where a box stands.
 * HOW: Makes its task with the box's turn and place.
 * Entry: the box's turn and place, its kind. Exit: nothing.
 */
void BoxBurstMake(Xform *at, s32 kind) {
    BoxBurst *o;

    o = TaskStart(BoxBurstLoad, 0, 0, 0xEB);
    if (o != NULL) {
        o->at = *at;
        o->kind = kind;
    }
}
