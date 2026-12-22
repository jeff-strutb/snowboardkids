/* A model that hangs at a rider's back for a second. */
#include "sbk.h"

extern u8 back_paddle_dl[];

typedef struct BackModel {
    OBJECT_HEAD(BackModel); /* arg is the rider */
    u8 pad18[0xC];
    Xform placed;    /* 0x24 */
    Xform part;      /* 0x44: seen from the rider's body */
    Mtx *mtx;        /* 0x64 */
    s16 time;        /* 0x68: frames left */
    u8 redo;         /* 0x6A */
} BackModel;

#define THING_MODELS 10 /* in the list of loaded files */
#define THING_TEXTURES 11
#define BACK_MODEL back_paddle_dl

extern u8 race_paused;                     /* the race stands still */
extern u8 first_view_of_frame;                     /* the frame's matrices have to be made */
extern Gfx *gfx_next;                   /* where the next display-list command goes */
extern s16 loaded_blocks[];                  /* memory handles of the loaded files */
extern void *scene_draw_list_3;                  /* draw list */

void *MemoryAddress(s16 handle);
void DrawQueueAdd(void *list, void (*draw)(), void *o);
Mtx *MatrixMake(Xform *from);
void ObjectFree(void *o);
void ObjectSetUpdate(void *o, void (*update)());
void TurnY(Xform *to, s16 angle);
void XformJoin(Xform *part, Xform *body, Xform *to);

/*
 * @routine 80061B70 BackModelDraw
 * WHAT IT DOES: Draws the model.
 * HOW: One matrix a frame for all views.
 * Entry: the model. Exit: nothing.
 */
void BackModelDraw(BackModel *o) {
    s32 unused;
    Xform unused_turn;

    if (first_view_of_frame != 0) {
        o->redo = 1;
    }
    if (o->redo != 0) {
        o->redo = 0;
        o->mtx = MatrixMake(&o->placed);
    }
    if (o->mtx != NULL) {
        gDPPipeSync(gfx_next++);
        gSPSegment(gfx_next++, 2, MemoryAddress(loaded_blocks[THING_MODELS]));
        gSPSegment(gfx_next++, 3, MemoryAddress(loaded_blocks[THING_TEXTURES]));
        gSPMatrix(gfx_next++, o->mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        gSPDisplayList(gfx_next++, BACK_MODEL);
    }
}

/*
 * @routine 80061CA8 BackModelUpdate
 * WHAT IT DOES: Keeps the model at the rider's body until its time is up.
 * HOW: Places it by the eighth part of his model. Without bit 0x2000 in flags it
 *   ends at once.
 * Entry: the model. Exit: nothing.
 */
void BackModelUpdate(BackModel *o) {
    XformJoin(&o->part, &riders[o->arg].part_places[7], &o->placed);
    if (race_paused == 0) {
        o->time--;
        if (!(riders[o->arg].flags & 0x2000)) {
            o->time = 0;
        }
    }
    if (o->time == 0) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&scene_draw_list_3, BackModelDraw, o);
    }
}

/*
 * @routine 80061D90 BackModelInit
 * WHAT IT DOES: Sets the model up. Nothing is known to reach it.
 * HOW: Turned half round, 16 units up and 32 behind, for 60 frames.
 * Entry: the model. Exit: nothing.
 */
void BackModelInit(BackModel *o) {
    o->time = 60;
    TurnY(&o->part, 0x800);
    o->part.x = 0;
    o->part.y = 0x100000;
    o->part.z = -0x200000;
    ObjectSetUpdate(o, BackModelUpdate);
}
