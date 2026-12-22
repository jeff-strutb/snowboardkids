/* A fan whose time is up: it comes off the board and drops away spinning. */
#include "sbk.h"

typedef struct LostFan {
    OBJECT_HEAD(LostFan);
    Vec3i blades_place; /* of the blades on the body */
    Vec3i pos;
    s32 rise;
    Xform body;
    Xform blades;
    s16 rider;       /* whose it was */
    s16 spin;
    Mtx *body_mtx;
    Mtx *blades_mtx;
    s16 unread; /* set to 1 and never read */
    s16 time;        /* ticks left */
    u8 redo;         /* the matrices have to be made again */
} LostFan;
OBJECT_FITS(LostFan);

#define BODY_MODEL fan_frame_dl
#define BLADES_MODEL fan_blades_dl

extern u8 race_paused;                     /* the race stands still */
extern u8 first_view_of_frame;                     /* the frame's matrices have to be made */

/*
 * @routine 8005F2DC LostFanDraw
 * WHAT IT DOES: Draws the lost fan.
 * HOW: Makes the body's and the blades' matrix once a frame, keeps them for the
 *   other views, then a display list each.
 * Entry: the fan. Exit: nothing.
 */
void LostFanDraw(LostFan *o) {
    if (first_view_of_frame != 0) {
        o->redo = 1;
    }
    if (o->redo != 0) {
        o->redo = 0;
        o->body_mtx = MatrixMake(&o->body);
        o->blades_mtx = MatrixMake(&o->blades);
    }
    if (o->body_mtx != NULL) {
        gDPPipeSync(gfx_next++);
        gSPMatrix(gfx_next++, o->body_mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        gSPDisplayList(gfx_next++, BODY_MODEL);
        gSPMatrix(gfx_next++, o->blades_mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        gSPDisplayList(gfx_next++, BLADES_MODEL);
    }
}

/*
 * @routine 8005F448 LostFanFall
 * WHAT IT DOES: Drops the lost fan for half a second, then is done.
 * HOW: Its rise gets half a unit less in two ticks; the blades turn on even in a
 *   pause. Not drawn while its rider's is_ghost is set.
 * Entry: the fan. Exit: nothing.
 */
void LostFanFall(LostFan *o) {
    Xform turn;

    o->spin += TickStep(0x240);
    if (race_paused == 0) {
        o->pos.y += TickStep(o->rise) - TickRest(-0x8000);
        o->rise += TickStep(-0x8000);
    }
    o->body.x = o->pos.x;
    o->body.y = o->pos.y;
    o->body.z = o->pos.z;
    TurnX(&turn, o->spin);
    turn.x = o->blades_place.x;
    turn.y = o->blades_place.y;
    turn.z = o->blades_place.z;
    XformJoin(&turn, &o->body, &o->blades);
    o->time--;
    if (o->time == 0) {
        ObjectFree((Object *)o);
    } else if (riders[o->rider].is_ghost == 0) {
        DrawQueueAdd(&scene_draw_list_2, LostFanDraw, o);
    }
}

/*
 * @routine 8005F56C LostFanInit
 * WHAT IT DOES: Sets a lost fan up and runs it for the first time.
 * HOW: Two units in two ticks upwards to begin with.
 * Entry: the fan. Exit: nothing.
 */
void LostFanInit(LostFan *o) {
    o->unread = 1;
    o->blades_place.x = 0xF0000;
    o->blades_place.y = 0x230000;
    o->blades_place.z = 0;
    o->time = TICKS(15);
    o->rise = 0x20000;
    LostFanFall(o);
    ObjectSetUpdate(o, LostFanFall);
}

/*
 * @routine 8005F5C8 LostFanMake
 * WHAT IT DOES: Makes the fan on a rider's board come off.
 * HOW: An object with the place, turn and spin the fan has on the board.
 * Entry: the rider. Exit: nothing.
 */
void LostFanMake(Player *p) {
    LostFan *o;

    o = (LostFan *)ObjectMakeRaw(LostFanInit, 0, 0x62);
    if (o != NULL) {
        o->rider = p->number;
        o->pos = p->fan.place;
        o->body = p->fan.frame;
        o->spin = p->fan.spin;
    }
}
