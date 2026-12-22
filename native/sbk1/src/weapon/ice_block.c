/* The block of ice around a frozen rider: grows, throws the others back, and
 * goes to pieces when he is free. */
#include "sbk.h"

typedef struct IceBlock {
    OBJECT_HEAD(IceBlock); /* arg is the rider */
    Vec3i pos;
    Xform turn;
    Mtx *mtx;
    s16 grow;        /* 64ths added on */
    u8 redo;
} IceBlock;
OBJECT_FITS(IceBlock);

#define ICE_MODEL ice_block_dl
#define PIECES 8
#define ICE_NEW 2           /* grow as it begins */

extern u8 first_view_of_frame;                     /* the frame's matrices have to be made */
extern Xform xform_identity;                  /* no turn, no place */

/*
 * @routine 8005F6A4 IceBlockDraw
 * WHAT IT DOES: Draws the ice around a frozen rider.
 * HOW: 16 units above his middle; one matrix a frame for all views.
 * Entry: the ice. Exit: nothing.
 */
void IceBlockDraw(IceBlock *o) {
    if (first_view_of_frame != 0) {
        o->redo = 1;
    }
    if (o->redo != 0) {
        o->redo = 0;
        o->turn.x = riders[o->arg].drawn_pos.x;
        o->turn.y = riders[o->arg].drawn_pos.y + 0x100000;
        o->turn.z = riders[o->arg].drawn_pos.z;
        o->mtx = MatrixMake(&o->turn);
    }
    if (o->mtx != NULL) {
        gDPPipeSync(gfx_next++);
        gSPMatrix(gfx_next++, o->mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        gSPDisplayList(gfx_next++, ICE_MODEL);
    }
}

/*
 * @routine 8005F828 IceBlockUpdate
 * WHAT IT DOES: Keeps the ice on its rider while he is frozen, pushing the
 *   others away; then breaks it.
 * HOW: Every tick starts from no turn and scales it by grow / 64, up to 16
 *   64ths. Who stands where the ice appears is put out of it at once; at 60 half of
 *   that way is taken out of his speed, which would count it twice. flags bit 0x100000 says he is still frozen; without it come eight
 *   pieces, the sound of breaking, and the end.
 * Entry: the ice. Exit: nothing.
 */
void IceBlockUpdate(IceBlock *o) {
    s32 i;
    Vec3i was;

    o->turn = xform_identity;
    o->pos.x = riders[o->arg].drawn_pos.x;
    o->pos.y = riders[o->arg].drawn_pos.y;
    o->pos.z = riders[o->arg].drawn_pos.z;
    for (i = 0; i < 4; i++) {
        if (i != o->arg) {
            was = riders[i].pos;
            TouchPushRider(&o->pos, 0xE0000, 0xB0000, 2, i);
            if (tick_hz != 30 && o->grow == ICE_NEW) {
                riders[i].last_pos.x += (riders[i].pos.x - was.x) / 2;
                riders[i].last_pos.z += (riders[i].pos.z - was.z) / 2;
            }
        }
    }
    o->turn.m[0][0] = o->turn.m[0][0] * o->grow / 64;
    o->turn.m[0][1] = o->turn.m[0][1] * o->grow / 64;
    o->turn.m[0][2] = o->turn.m[0][2] * o->grow / 64;
    o->turn.m[1][0] = o->turn.m[1][0] * o->grow / 64;
    o->turn.m[1][1] = o->turn.m[1][1] * o->grow / 64;
    o->turn.m[1][2] = o->turn.m[1][2] * o->grow / 64;
    o->turn.m[2][0] = o->turn.m[2][0] * o->grow / 64;
    o->turn.m[2][1] = o->turn.m[2][1] * o->grow / 64;
    o->turn.m[2][2] = o->turn.m[2][2] * o->grow / 64;
    if (o->grow != 16) {
        o->grow += TickStep(2);
    }
    if (riders[o->arg].flags & 0x100000) {
        DrawQueueAdd(&scene_draw_list_7, IceBlockDraw, o);
    } else {
        for (i = 0; i < PIECES; i++) {
            PieceMakeIce(o->pos.x, o->pos.y, o->pos.z, i);
        }
        SoundRequestOnce(0x15, &riders[o->arg].pos, 127, 50);
        ObjectFree((Object *)o);
    }
}

/*
 * @routine 8005FB30 IceBlockInit
 * WHAT IT DOES: Starts the ice around the rider in arg.
 * HOW: Small, with the sound of freezing.
 * Entry: the ice. Exit: nothing.
 */
void IceBlockInit(IceBlock *o) {
    o->grow = ICE_NEW;
    SoundRequestOnce(0xF, &riders[o->arg].pos, 127, 50);
    ObjectSetUpdate(o, IceBlockUpdate);
}
