/* A snowman beside the course that sways from side to side, bobs, and throws
 * at the riders. */
#include "sbk.h"

typedef struct Thrower {
    OBJECT_HEAD(Thrower);
    Vec3i pos;
    s16 node;        /* the piece of ground it stands on */
    s16 facing;
    s16 angle;
    s16 sway;        /* added to angle in one of the console's frames */
    s16 bob;         /* where it is in going up and down */
    Mtx *mtx;
    s16 wait;        /* ticks until the next shot */
    u8 redo;
} Thrower;
OBJECT_FITS(Thrower);

#define SNOWMAN_MODEL snowman_dl
#define SWAY_LIMIT 0x140

extern u8 race_paused;                     /* the race stands still */
extern u8 first_view_of_frame;                     /* the frame's matrices have to be made */

/*
 * @routine 800617EC SwayingSnowmanDraw
 * WHAT IT DOES: Draws the snowman, when it is near the view.
 * HOW: Looks back over its angle, a quarter of the model's size, bobbing 2
 *   units about a place 3 units up.
 * Entry: the snowman. Exit: nothing.
 */
void SwayingSnowmanDraw(Thrower *o) {
    s32 rise;
    Xform turn;

    if (first_view_of_frame != 0) {
        o->redo = 1;
    }
    if (ViewDrawsPoint(&o->pos)) {
        if (o->redo != 0) {
            o->redo = 0;
            rise = Sine(o->bob);
            TurnY(&turn, o->angle + 0x800);
            turn.x = o->pos.x;
            turn.y = o->pos.y + ((rise + 0x1000) << 5) + 0x10000;
            turn.z = o->pos.z;
            XformQuarter(&turn);
            o->mtx = MatrixMake(&turn);
        }
        if (o->mtx != NULL) {
            gDPPipeSync(gfx_next++);
            gSPMatrix(gfx_next++, o->mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
            gSPDisplayList(gfx_next++, SNOWMAN_MODEL);
        }
    }
}

/*
 * @routine 80061984 SwayingSnowmanUpdate
 * WHAT IT DOES: Sways and bobs the snowman; near a view it is solid and throws
 *   every 16 of the console's frames.
 * HOW: The shot leaves from 56 units up, the way it looks. The sway turns round
 *   0x140 to either side of where it faces, or rather a step of the console's
 *   past that: a shorter step must not turn sooner.
 * Entry: the snowman. Exit: nothing.
 */
void SwayingSnowmanUpdate(Thrower *o) {
    if (race_paused == 0) {
        if (ViewAnyNear(&o->pos)) {
            TouchPushRiders(&o->pos, 0x1A0000, 0x600000, 2);
            if (o->wait == 0) {
                SoundRequestOnce(0xD, &o->pos, 127, 49);
                SnowballThrow(o->pos.x, o->pos.y + 0x700000, o->pos.z, o->node, o->angle);
                o->wait = TICKS(16) - 1;
            } else {
                o->wait--;
            }
        }
        o->angle += TickStep(o->sway);
        if (o->angle > o->facing + SWAY_LIMIT + 8 - TickStep(8)) {
            o->sway = -8;
        }
        if (o->angle < o->facing - SWAY_LIMIT - 8 + TickStep(8)) {
            o->sway = 8;
        }
        o->bob += TickStep(0x40);
    }
    DrawQueueAdd(&scene_draw_list_1, SwayingSnowmanDraw, o);
}

/*
 * @routine 80061A98 SwayingSnowmanInit
 * WHAT IT DOES: Stands the snowman on the ground.
 * HOW: Asks the ground for its height. The first angle is taken from the sway,
 *   not from the way it faces: a slip of the original.
 * Entry: the snowman. Exit: nothing.
 */
void SwayingSnowmanInit(Thrower *o) {
    o->wait = TICKS(16) - 1;
    o->pos.y = GroundHeight(o->node, o->pos.x, o->pos.z);
    o->sway = 8;
    o->angle = o->sway;
    ObjectSetUpdate(o, SwayingSnowmanUpdate);
}

/*
 * @routine 80061AF4 SwayingSnowmanMake
 * WHAT IT DOES: Makes a throwing snowman.
 * HOW: Priority 0x64. It faces against the angle given.
 * Entry: the piece of ground, where on it, the angle. Exit: nothing.
 */
void SwayingSnowmanMake(s16 node, s32 x, s32 z, s16 facing) {
    Thrower *o;

    o = (Thrower *)ObjectMake(SwayingSnowmanInit, 0, 0x64);
    if (o != NULL) {
        o->pos.x = x;
        o->pos.z = z;
        o->facing = (facing + 0x800) & 0xFFF;
        o->node = node;
    }
}
