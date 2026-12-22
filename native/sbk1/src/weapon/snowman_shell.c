/* The snowman a rider is turned into: it stands round him until he is free,
 * then flies to pieces. */
#include "sbk.h"

typedef struct Shell {
    OBJECT_HEAD(Shell); /* arg is the rider */
    Xform turn;
    Mtx *mtx;
    u8 redo;
} Shell;
OBJECT_FITS(Shell);

#define SNOWMAN_MODEL snowman_dl
#define PIECES 8

extern u8 first_view_of_frame;                     /* the frame's matrices have to be made */

/*
 * @routine 80061484 SnowmanShellDraw
 * WHAT IT DOES: Draws the snowman round a rider.
 * HOW: One matrix a frame for all views.
 * Entry: the snowman. Exit: nothing.
 */
void SnowmanShellDraw(Shell *o) {
    if (first_view_of_frame != 0) {
        o->redo = 1;
    }
    if (o->redo != 0) {
        o->redo = 0;
        o->mtx = MatrixMake(&o->turn);
    }
    if (o->mtx != NULL) {
        gDPPipeSync(gfx_next++);
        gSPMatrix(gfx_next++, o->mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        gSPDisplayList(gfx_next++, SNOWMAN_MODEL);
    }
}

/*
 * @routine 800615BC SnowmanShellUpdate
 * WHAT IT DOES: Keeps the snowman round its rider; breaks it when he is free.
 * HOW: Takes the first of the rider's own turns and places at a quarter of the
 *   size. Without bit 0x400000 in flags come the sound, eight pieces of snow and
 *   the end.
 * Entry: the snowman. Exit: nothing.
 */
void SnowmanShellUpdate(Shell *o) {
    s32 i;

    o->turn = riders[o->arg].part_places[0];
    o->turn.m[0][0] /= 4;
    o->turn.m[0][1] /= 4;
    o->turn.m[0][2] /= 4;
    o->turn.m[1][0] /= 4;
    o->turn.m[1][1] /= 4;
    o->turn.m[1][2] /= 4;
    o->turn.m[2][0] /= 4;
    o->turn.m[2][1] /= 4;
    o->turn.m[2][2] /= 4;
    if (riders[o->arg].flags & 0x400000) {
        DrawQueueAdd(&scene_draw_list_3, SnowmanShellDraw, o);
    } else {
        SoundRequestOnce(0x11, &riders[o->arg].pos, 127, 50);
        for (i = 0; i < PIECES; i++) {
            PieceMakeSnow(o->turn.x, o->turn.y, o->turn.z, i);
        }
        ObjectFree((Object *)o);
    }
}

/*
 * @routine 800617C8 SnowmanShellInit
 * WHAT IT DOES: Starts the snowman round the rider in arg.
 * HOW: Goes straight on to SnowmanShellUpdate.
 * Entry: the snowman. Exit: nothing.
 */
void SnowmanShellInit(Shell *o) {
    ObjectSetUpdate(o, SnowmanShellUpdate);
}
