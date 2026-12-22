/* A model that hangs at a rider's back for two seconds. */
#include "sbk.h"

typedef struct BackModel {
    OBJECT_HEAD(BackModel); /* arg is the rider */
    Xform placed;
    Xform part;      /* seen from the rider's body */
    Mtx *mtx;
    s16 time;        /* ticks left */
    u8 redo;         /* its matrix must be made again */
} BackModel;
OBJECT_FITS(BackModel);

extern u8 race_paused;                     /* the race stands still */
extern u8 first_view_of_frame;                     /* the frame's matrices have to be made */

/*
 * @routine 80061B70 BackModelDraw
 * WHAT IT DOES: Draws the model.
 * HOW: One matrix a frame for all views.
 * Entry: the model. Exit: nothing.
 */
void BackModelDraw(BackModel *o) {
    if (first_view_of_frame != 0) {
        o->redo = 1;
    }
    if (o->redo != 0) {
        o->redo = 0;
        o->mtx = MatrixMake(&o->placed);
    }
    if (o->mtx != NULL) {
        gDPPipeSync(gfx_next++);
        gSPMatrix(gfx_next++, o->mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        gSPDisplayList(gfx_next++, back_paddle_dl);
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
        ObjectFree((Object *)o);
    } else {
        DrawQueueAdd(&scene_draw_list_3, BackModelDraw, o);
    }
}

/*
 * @routine 80061D90 BackModelInit
 * WHAT IT DOES: Sets the model up. Nothing is known to reach it.
 * HOW: Turned half round, 16 units up and 32 behind, for two seconds.
 * Entry: the model. Exit: nothing.
 */
void BackModelInit(BackModel *o) {
    o->time = TICKS(60);
    TurnY(&o->part, 0x800);
    o->part.x = 0;
    o->part.y = 0x100000;
    o->part.z = -0x200000;
    ObjectSetUpdate(o, BackModelUpdate);
}
