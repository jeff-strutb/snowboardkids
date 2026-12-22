/* A penguin that walks to and fro between two points of a course. */
#include "sbk.h"

extern u8 penguin_dl[];

typedef struct Penguin {
    OBJECT_HEAD(Penguin);
    Vec3i at;          /* 0x18 */
    Vec3i from;        /* 0x24 */
    Vec3i to;          /* 0x30 */
    s16 node;          /* 0x3C: the piece of the course it is on */
    s16 turn;          /* 0x3E */
    s16 phase;         /* 0x40: of its waddle */
    s16 back;          /* 0x42: it walks to the first point */
    s16 fresh;         /* 0x44: its matrix is made for this frame */
    Mtx *mtx;          /* 0x48 */
    s16 turn_limit;    /* 0x4C: how far it turns in a frame */
    s16 phase_step;    /* 0x4E */
    s32 speed;         /* 0x50 */
} Penguin;

extern s16 loaded_blocks[];     /* handles of the loaded files */
extern u8 race_paused;        /* the race is paused */
extern Gfx *gfx_next;      /* where the display list goes on */
extern void *scene_draw_list_1;
extern u8 first_view_of_frame;        /* the first drawing of this frame */

void *MemoryAddress(s32 handle);
s32 RandomDrawCourse(void);
void DrawQueueAdd(void **list, void (*draw)(), void *o);
Mtx *MatrixMake(Xform *from);
void XformQuarter(Xform *m);
s32 ViewAnyNear(Vec3i *at);
s32 ViewDrawsPoint(Vec3i *at);
s32 DirectionBetween(s32 x0, s32 z0, s32 x1, s32 z1);
void *ObjectMake(void (*update)(), u16 pool, s32 priority);
void ObjectSetUpdate(void *o, void (*update)());
s32 GroundCellFind(s32 node, s32 x, s32 z);
s32 GroundHeight(s32 node, s32 x, s32 z);
void TouchPushSlowRiders(Vec3i *at, s32 radius, s32 height, s32 push, s32 how);
s32 Sine(s16 angle);
s32 Cosine(s16 angle);
void TurnY(Xform *m, s16 turn);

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
    s32 unused[18];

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
            gSPSegment(gfx_next++, 2, MemoryAddress(loaded_blocks[10]));
            gSPSegment(gfx_next++, 3, MemoryAddress(loaded_blocks[11]));
            gSPMatrix(gfx_next++, o->mtx, G_MTX_LOAD);
            gSPDisplayList(gfx_next++, penguin_dl);
        }
    }
}

/*
 * @routine 8006B3E0 PenguinWalk
 * WHAT IT DOES: Walks the penguin to its point and back.
 * HOW: Only while it is near a view. It turns toward the point, no more than
 *   its limit a frame, goes on by its speed and stands on the ground. Within
 *   3 units of the point it makes for the other one. Each time the phase
 *   comes round, a random number of 0 to 3 may change its pace; 0 keeps it.
 * Entry: the object. Exit: nothing.
 */
void PenguinWalk(Penguin *o) {
    s32 unused;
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
        if (diff > o->turn_limit) {
            diff = o->turn_limit;
        }
        if (diff < -o->turn_limit) {
            diff = -o->turn_limit;
        }
        o->turn += diff;
        o->at.x += Sine(o->turn) * (-o->speed / 0x1000);
        o->at.z += Cosine(o->turn) * (-o->speed / 0x1000);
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
        o->phase += o->phase_step;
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

    o = ObjectMake(PenguinInit, 0, 100);
    if (o != NULL) {
        o->from.x = x0;
        o->from.z = z0;
        o->to.x = x1;
        o->to.z = z1;
        o->node = node;
    }
}
