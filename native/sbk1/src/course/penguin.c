/* A penguin that walks to and fro between two points of a course. */
#include "sbk.h"

typedef struct Penguin {
    OBJECT_HEAD(Penguin);
    Vec3i at;
    Vec3i from;
    Vec3i to;
    s16 node;          /* the piece of the course it is on */
    s16 turn;
    s16 phase;         /* of its waddle */
    s16 back;          /* it walks to the first point */
    s16 fresh;         /* its matrix is made for this frame */
    Mtx *mtx;
    s16 turn_limit;    /* how far it turns, how far the phase goes on */
    s16 phase_step;    /*   and how far it walks in one of the console's frames */
    s32 speed;
} Penguin;
OBJECT_FITS(Penguin);

extern u8 race_paused;        /* the race is paused */
extern u8 first_view_of_frame;        /* the first drawing of this frame */

/*
 * @routine 8006B228 PenguinDraw
 * WHAT IT DOES: Draws the penguin, waddling.
 * HOW: Once a frame, at the first view that sees it, the matrix is made: a
 *   sine of the phase swings it left and right, one of twice the phase lifts
 *   it. The model is made a quarter of its size.
 * Entry: the object. Exit: nothing.
 */
void PenguinDraw(Penguin *o) {
    s32 swing;
    s32 lift;
    Xform m;

    if (first_view_of_frame != 0) {
        o->fresh = 0;
    }
    if (ViewDrawsPoint(&o->at)) {
        if (o->fresh == 0) {
            o->fresh = 1;
            swing = Sine(o->phase);
            lift = Sine(o->phase * 2);
            swing >>= 4;
            TurnY(&m, o->turn + swing + 0x800);
            m.x = o->at.x;
            m.y = o->at.y + ((lift + 0x1000) << 2) * 4 + 0xA4000;
            m.z = o->at.z;
            XformQuarter(&m);
            o->mtx = MatrixMake(&m);
        }
        if (o->mtx != NULL) {
            gDPPipeSync(gfx_next++);
            gSPMatrix(gfx_next++, o->mtx, G_MTX_LOAD);
            gSPDisplayList(gfx_next++, penguin_dl);
        }
    }
}

/*
 * @routine 8006B3E0 PenguinWalk
 * WHAT IT DOES: Walks the penguin to its point and back.
 * HOW: Only while it is near a view. It turns toward the point, no more than
 *   its limit, goes on by its speed and stands on the ground. Within
 *   3 units of the point it makes for the other one. Each time the phase
 *   comes round, a random number of 0 to 3 may change its pace; 0 keeps it.
 * Entry: the object. Exit: nothing.
 */
void PenguinWalk(Penguin *o) {
    s16 diff;
    s32 dx;
    s32 dz;
    s16 pick;

    if (race_paused == 0 && ViewAnyNear(&o->at)) {
        if (o->back != 0) {
            diff = DirectionBetween(o->at.x, o->at.z, o->from.x, o->from.z);
        } else {
            diff = DirectionBetween(o->at.x, o->at.z, o->to.x, o->to.z);
        }
        diff = (diff - o->turn) & 0xFFF;
        if (diff > 0x800) {
            diff -= 0x1000;
        }
        if (diff > TickStep(o->turn_limit)) {
            diff = TickStep(o->turn_limit);
        }
        if (diff < -TickStep(o->turn_limit)) {
            diff = -TickStep(o->turn_limit);
        }
        o->turn += diff;
        o->at.x += Sine(o->turn) * (-TickStep(o->speed) / 0x1000);
        o->at.z += Cosine(o->turn) * (-TickStep(o->speed) / 0x1000);
        o->node = GroundCellFind(o->node, o->at.x, o->at.z);
        o->at.y = GroundHeight(o->node, o->at.x, o->at.z);
        if (o->back != 0) {
            dx = o->at.x - o->from.x;
            dz = o->at.z - o->from.z;
            if (dx < 0) {
                dx = -dx;
            }
            if (dz < 0) {
                dz = -dz;
            }
            if (dx < 0x30000 && dz < 0x30000) {
                o->back = 0;
            }
        } else {
            dx = o->at.x - o->to.x;
            dz = o->at.z - o->to.z;
            if (dx < 0) {
                dx = -dx;
            }
            if (dz < 0) {
                dz = -dz;
            }
            if (dx < 0x30000 && dz < 0x30000) {
                o->back = 1;
            }
        }
        TouchPushSlowRiders(&o->at, 0x40000, 0x50000, 0x30000, 4);
        o->phase += TickStep(o->phase_step);
        if (o->phase == 0) {
            pick = RandomDrawCourse();
            pick &= 3;
            if (pick == 1) {
                o->speed = 0x10000;
                o->phase_step = 0x80;
                o->turn_limit = 0x10;
            }
            if (pick == 2) {
                o->speed = 0x20000;
                o->phase_step = 0x100;
                o->turn_limit = 0x20;
            }
            if (pick == 3) {
                o->speed = 0x40000;
                o->phase_step = 0x200;
                o->turn_limit = 0x40;
            }
        }
    }
    DrawQueueAdd(&scene_draw_list_1, PenguinDraw, o);
}

/*
 * @routine 8006B6C8 PenguinInit
 * WHAT IT DOES: Puts the penguin on its first point, facing the second.
 * HOW: It starts at the slowest pace, on the ground.
 * Entry: the object. Exit: nothing.
 */
void PenguinInit(Penguin *o) {
    if (race_paused == 0) {
        o->turn = DirectionBetween(o->from.x, o->from.z, o->to.x, o->to.z);
        o->at = o->from;
        o->turn_limit = 0x10;
        o->speed = 0x10000;
        o->phase_step = 0x80;
        o->at.y = GroundHeight(o->node, o->at.x, o->at.z);
        ObjectSetUpdate(o, PenguinWalk);
    }
}

/*
 * @routine 8006B760 PenguinMake
 * WHAT IT DOES: Makes a penguin that walks between two points.
 * HOW: Takes an object and fills in the points and the course piece.
 * Entry: the piece of the course, x and z of both points. Exit: nothing.
 */
void PenguinMake(s16 node, s32 x0, s32 z0, s32 x1, s32 z1) {
    Penguin *o;

    o = (Penguin *)ObjectMake(PenguinInit, 0, 100);
    if (o != NULL) {
        o->from.x = x0;
        o->from.z = z0;
        o->to.x = x1;
        o->to.z = z1;
        o->node = node;
    }
}
