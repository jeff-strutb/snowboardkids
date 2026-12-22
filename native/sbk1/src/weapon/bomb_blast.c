/* The blast of a bomb: a ball that grows, fades, and throws whoever it
 * touches. */
#include "sbk.h"

typedef struct Blast {
    OBJECT_HEAD(Blast); /* arg is what the riders it hits are told */
    Xform turn;
    Vec3i pos;
    Mtx *mtx;
    s16 angle;
    s16 alpha;
    s16 grow;        /* 64ths */
    u8 redo;
} Blast;
OBJECT_FITS(Blast);

#define BLAST_MODEL bomb_blast_dl

extern u8 race_paused;                     /* the race stands still */
extern u8 first_view_of_frame;                     /* the frame's matrices have to be made */

/*
 * @routine 80061DE8 BombBlastDraw
 * WHAT IT DOES: Draws the blast.
 * HOW: The model takes its alpha from the primitive colour.
 * Entry: the blast. Exit: nothing.
 */
void BombBlastDraw(Blast *o) {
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
        gDPSetPrimColor(gfx_next++, 0, 0, 255, 255, 255, o->alpha);
        gSPDisplayList(gfx_next++, BLAST_MODEL);
    }
}

/*
 * @routine 80061F38 BombBlastUpdate
 * WHAT IT DOES: Grows the blast, hits the riders in it, fades it and ends it.
 * HOW: Four 64ths bigger in two ticks up to 52; above 32 it fades. While its alpha
 *   is above 0x70 each rider within 72 units times its size is hit, mark 0x80,
 *   and hit_by gets arg.
 * Entry: the blast. Exit: hit_by of the riders hit.
 */
void BombBlastUpdate(Blast *o) {
    s32 radius;

    if (race_paused == 0) {
        o->angle += TickStep(0x100);
        TurnY(&o->turn, o->angle);
        o->turn.m[0][0] = o->turn.m[0][0] * o->grow / 64;
        o->turn.m[0][1] = o->turn.m[0][1] * o->grow / 64;
        o->turn.m[0][2] = o->turn.m[0][2] * o->grow / 64;
        o->turn.m[1][0] = o->turn.m[1][0] * o->grow / 64;
        o->turn.m[1][1] = o->turn.m[1][1] * o->grow / 64;
        o->turn.m[1][2] = o->turn.m[1][2] * o->grow / 64;
        o->turn.m[2][0] = o->turn.m[2][0] * o->grow / 64;
        o->turn.m[2][1] = o->turn.m[2][1] * o->grow / 64;
        o->turn.m[2][2] = o->turn.m[2][2] * o->grow / 64;
        if (o->grow != 52) {
            o->grow += TickStep(4);
        }
        if (o->grow > 32) {
            o->alpha -= TickStep(16);
        }
        if (o->alpha > 0x70) {
            radius = (o->grow * 0x480000) / 64;
            if (TouchBallRider(&o->pos, radius, 0x80, 0)) {
                riders[0].hit_by = o->arg;
            }
            if (TouchBallRider(&o->pos, radius, 0x80, 1)) {
                riders[1].hit_by = o->arg;
            }
            if (TouchBallRider(&o->pos, radius, 0x80, 2)) {
                riders[2].hit_by = o->arg;
            }
            if (TouchBallRider(&o->pos, radius, 0x80, 3)) {
                riders[3].hit_by = o->arg;
            }
        }
    }
    if (o->alpha <= 0) {
        ObjectFree((Object *)o);
    } else {
        DrawQueueAdd(&scene_draw_list_7, BombBlastDraw, o);
    }
}

/*
 * @routine 800621DC BombBlastInit
 * WHAT IT DOES: Sets a blast up, with its sound.
 * HOW: Small and not see-through yet. It has no size at all until its first step
 *   has made its turn, which a pause may put off.
 * Entry: the blast. Exit: nothing.
 */
void BombBlastInit(Blast *o) {
    o->grow = 4;
    o->alpha = 255;
    o->angle = 0;
    memset(&o->turn, 0, sizeof(o->turn));
    o->turn.x = o->pos.x;
    o->turn.y = o->pos.y;
    o->turn.z = o->pos.z;
    SoundRequestOnce(0x13, &o->pos, 127, 50);
    ObjectSetUpdate(o, BombBlastUpdate);
}

/*
 * @routine 8006224C BombBlastMake
 * WHAT IT DOES: Makes a blast.
 * HOW: Priority 3, behind nearly everything.
 * Entry: where, and what goes into hit_by of the riders it hits. Exit: nothing.
 */
void BombBlastMake(s32 x, s32 y, s32 z, s32 from) {
    Blast *o;

    o = (Blast *)ObjectMakeRawWithArg(BombBlastInit, 0, 3, from);
    if (o != NULL) {
        o->pos.x = x;
        o->pos.y = y;
        o->pos.z = z;
    }
}
