/* A snowman beside the course that sways from side to side, bobs, and throws
 * at the riders. */
#include "sbk.h"

extern u8 snowman_dl[];

typedef struct Thrower {
    OBJECT_HEAD(Thrower);
    Vec3i pos;       /* 0x18 */
    s16 node;        /* 0x24: the piece of ground it stands on */
    s16 facing;      /* 0x26 */
    s16 angle;       /* 0x28 */
    s16 sway;        /* 0x2A: added to angle */
    s16 bob;         /* 0x2C: where it is in going up and down */
    s16 pad2E;
    Mtx *mtx;        /* 0x30 */
    s16 wait;        /* 0x34: frames until the next shot */
    u8 redo;         /* 0x36 */
} Thrower;

#define THING_MODELS 10 /* in the list of loaded files */
#define THING_TEXTURES 11
#define SNOWMAN_MODEL snowman_dl
#define SWAY_LIMIT 0x140

extern u8 race_paused;                     /* the race stands still */
extern u8 first_view_of_frame;                     /* the frame's matrices have to be made */
extern Gfx *gfx_next;                   /* where the next display-list command goes */
extern s16 loaded_blocks[];                  /* memory handles of the loaded files */
extern void *scene_draw_list_1;                  /* draw list */

void *MemoryAddress(s16 handle);
void DrawQueueAdd(void *list, void (*draw)(), void *o);
Mtx *MatrixMake(Xform *from);
void XformQuarter(Xform *x);
s32 ViewAnyNear(Vec3i *pos);
s32 ViewDrawsPoint(Vec3i *pos);
void SnowballThrow(s32 x, s32 y, s32 z, s16 node, s16 angle);
void *ObjectMake(void (*update)(), u16 pool, s32 priority);
void ObjectSetUpdate(void *o, void (*update)());
void SoundRequestOnce(s16 sound, void *pos, s16 volume, s16 pitch);
s32 GroundHeight(s32 node, s32 x, s32 z);
void TouchPushRiders(Vec3i *pos, s32 radius, s32 height, s32 kind);
s32 Sine(s16 angle);
void TurnY(Xform *to, s16 angle);

/*
 * @routine 800617EC SwayingSnowmanDraw
 * WHAT IT DOES: Draws the snowman, when it is near the view.
 * HOW: Looks back over its angle, a quarter of the model's size, bobbing 2
 *   units about a place 3 units up.
 * Entry: the snowman. Exit: nothing.
 */
void SwayingSnowmanDraw(Thrower *o) {
    s32 unused;
    s32 rise;
    Xform turn;
    Xform unused_turns[2];
    s32 unused_words[2];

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
            gSPSegment(gfx_next++, 2, MemoryAddress(loaded_blocks[THING_MODELS]));
            gSPSegment(gfx_next++, 3, MemoryAddress(loaded_blocks[THING_TEXTURES]));
            gSPMatrix(gfx_next++, o->mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
            gSPDisplayList(gfx_next++, SNOWMAN_MODEL);
        }
    }
}

/*
 * @routine 80061984 SwayingSnowmanUpdate
 * WHAT IT DOES: Sways and bobs the snowman; near a view it is solid and throws
 *   every 16 frames.
 * HOW: The shot leaves from 56 units up, the way it looks. The sway turns round
 *   0x140 to either side of where it faces.
 * Entry: the snowman. Exit: nothing.
 */
void SwayingSnowmanUpdate(Thrower *o) {
    s32 unused[6];

    if (race_paused == 0) {
        if (ViewAnyNear(&o->pos)) {
            TouchPushRiders(&o->pos, 0x1A0000, 0x600000, 2);
            if (o->wait == 0) {
                SoundRequestOnce(0xD, &o->pos, 127, 49);
                SnowballThrow(o->pos.x, o->pos.y + 0x700000, o->pos.z, o->node, o->angle);
                o->wait = 15;
            } else {
                o->wait--;
            }
        }
        o->angle += o->sway;
        if (o->angle > o->facing + SWAY_LIMIT) {
            o->sway = -8;
        }
        if (o->angle < o->facing - SWAY_LIMIT) {
            o->sway = 8;
        }
        o->bob += 0x40;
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
    o->wait = 15;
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

    o = ObjectMake(SwayingSnowmanInit, 0, 0x64);
    if (o != NULL) {
        o->pos.x = x;
        o->pos.z = z;
        o->facing = (facing + 0x800) & 0xFFF;
        o->node = node;
    }
}
