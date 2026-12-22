/* The burst an item box makes when a rider touches it: eight shapes, one a frame. */
#include "sbk2.h"

typedef struct Image {
    void *image;
    void *palette;
    u16 width;
    u16 height;
} Image; /* 0xC */

typedef struct Race {
    /* 0x00 */ u8 pad00[0x44];
    /* 0x44 */ Vtx *corners;       /* the corners of all flat pictures, four each */
    /* 0x48 */ u8 pad48[0x2E];
    /* 0x76 */ u8 paused;
} Race;

typedef struct BoxBurst {
    /* 0x00 */ void *pictures;
    /* 0x04 */ Image image;
    /* 0x10 */ Xform at;
    /* 0x30 */ Mtx *mtx;
    /* 0x34 */ Vtx *corners;  /* 24 for each step */
    /* 0x38 */ s32 step;
    /* 0x3C */ s32 kind;      /* the box's: 0 shots, 1 items */
} BoxBurst;

#define G_TT_RGBA16         (2 << G_MDSFT_TEXTLUT)

extern Gfx box_burst_list[];     /* draws the burst from the corners in segment 2 */
extern Gfx *draw_list_end;      /* where the display list goes on */
extern s16 drawn_last;       /* the last picture loaded */

void *TaskStart();
void TaskSetStep();
void TaskRunStep();
void TaskSetEnd();
void TaskEnd(void);
void *EffectPicturesLoad(void);
void SheetFindPicture(void *bank, u16 index, Image *found);
void MatrixFromXformSmall(Xform *from, Mtx *to);
void *PictureAlloc(s32 size);
void DrawAdd(u16 view, s32 list, void (*draw)(), void *o);
void BoxBurstBegin(BoxBurst *o);
void BoxBurstRun(BoxBurst *o);
void BoxBurstFree(BoxBurst *o);
void BoxBurstDraw(BoxBurst *o);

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
    if (o->step == 8) {
        TaskEnd();
    } else {
        o->corners = &race->corners[o->step * 24 + 44];
        o->mtx = NULL;
        for (i = 0; i < 4; i++) {
            DrawAdd(i, 1, BoxBurstDraw, o);
        }
        if (race->paused == 0) {
            o->step++;
        }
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
    Image unused;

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
    gSPSegment(draw_list_end++, 2, o->corners);
    gSPMatrix(draw_list_end++, o->mtx, G_MTX_LOAD);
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
