/* A thing that stands spinning on a course, throws back whoever touches it and
 * swells while it does. */
#include "sbk.h"

extern u8 bumper_dl[];

typedef struct Bumper {
    OBJECT_HEAD(Bumper); /* arg is the place in the table */
    Vec3i pos;       /* 0x18 */
    s16 size;        /* 0x24: 0x1000 is full */
    s16 pad26;
    Mtx *mtx;        /* 0x28 */
    s16 angle;       /* 0x2C */
    s16 spin;        /* 0x2E: added to angle */
    u8 redo;         /* 0x30 */
} Bumper;

#define SCENERY_MODELS 8 /* in the list of loaded files */
#define SCENERY_TEXTURES 9
#define BUMPER_MODEL bumper_dl
#define NORMAL_SIZE 0x1000

extern u8 race_paused;                     /* the race stands still */
extern u8 first_view_of_frame;                     /* the frame's matrices have to be made */
extern Gfx *gfx_next;                   /* where the next display-list command goes */
extern s16 loaded_blocks[];                  /* memory handles of the loaded files */
extern void *scene_draw_list_3;                  /* draw list */
extern Vec3i bumper_places[];                /* where they stand */

void *MemoryAddress(s16 handle);
s32 RandomDrawCourse(void);
void DrawQueueAdd(void *list, void (*draw)(), void *o);
Mtx *MatrixMake(Xform *from);
s32 ViewAnyNear(Vec3i *pos);
s32 ViewDrawsPoint(Vec3i *pos);
void ObjectSetUpdate(void *o, void (*update)());
void SoundRequestOnce(s16 sound, void *pos, s16 volume, s16 pitch);
void TouchPushRiderOnly(Vec3i *pos, s32 radius, s32 height, s16 rider);
s32 TouchTestRider(Vec3i *pos, s32 radius, s32 height, s16 rider);
void TurnY(Xform *to, s16 angle);

/*
 * @routine 80062AF0 BumperDraw
 * WHAT IT DOES: Draws the bumper, when it is near the view.
 * HOW: Its turn with the two level axes scaled, so that it swells sideways only.
 * Entry: the bumper. Exit: nothing.
 */
void BumperDraw(Bumper *o) {
    s32 unused;
    Xform turn;

    if (first_view_of_frame != 0) {
        o->redo = 1;
    }
    if (ViewDrawsPoint(&o->pos)) {
        if (o->redo != 0) {
            o->redo = 0;
            TurnY(&turn, o->angle);
            turn.m[0][0] = turn.m[0][0] * o->size / 0x1000;
            turn.m[1][0] = turn.m[1][0] * o->size / 0x1000;
            turn.m[2][0] = turn.m[2][0] * o->size / 0x1000;
            turn.m[0][2] = turn.m[0][2] * o->size / 0x1000;
            turn.m[1][2] = turn.m[1][2] * o->size / 0x1000;
            turn.m[2][2] = turn.m[2][2] * o->size / 0x1000;
            turn.x = o->pos.x;
            turn.y = o->pos.y;
            turn.z = o->pos.z;
            o->mtx = MatrixMake(&turn);
        }
        if (o->mtx != NULL) {
            gDPPipeSync(gfx_next++);
            gSPSegment(gfx_next++, 2, MemoryAddress(loaded_blocks[SCENERY_MODELS]));
            gSPSegment(gfx_next++, 3, MemoryAddress(loaded_blocks[SCENERY_TEXTURES]));
            gSPMatrix(gfx_next++, o->mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
            gSPDisplayList(gfx_next++, BUMPER_MODEL);
        }
    }
}

/*
 * @routine 80062D34 BumperUpdate
 * WHAT IT DOES: Spins the bumper and bumps the riders.
 * HOW: Only when near a view. A rider within 32 units, 15 high, makes it swell to
 *   half as much again, sounds, and is thrown out to 44. It shrinks back over
 *   eight frames.
 * Entry: the bumper. Exit: nothing.
 */
void BumperUpdate(Object *arg) {
    Bumper *o = (Bumper *)arg;

    if (race_paused == 0 && ViewAnyNear(&o->pos)) {
        o->angle += o->spin;
        if (TouchTestRider(&o->pos, 0x200000, 0xF0000, 0)) {
            o->size = 0x1800;
            SoundRequestOnce(0x67, &o->pos, 127, 50);
            TouchPushRiderOnly(&o->pos, 0x2C0000, 0xF0000, 0);
        }
        if (TouchTestRider(&o->pos, 0x200000, 0xF0000, 1)) {
            o->size = 0x1800;
            SoundRequestOnce(0x67, &o->pos, 127, 50);
            TouchPushRiderOnly(&o->pos, 0x2C0000, 0xF0000, 1);
        }
        if (TouchTestRider(&o->pos, 0x200000, 0xF0000, 2)) {
            o->size = 0x1800;
            SoundRequestOnce(0x67, &o->pos, 127, 50);
            TouchPushRiderOnly(&o->pos, 0x2C0000, 0xF0000, 2);
        }
        if (TouchTestRider(&o->pos, 0x200000, 0xF0000, 3)) {
            o->size = 0x1800;
            SoundRequestOnce(0x67, &o->pos, 127, 50);
            TouchPushRiderOnly(&o->pos, 0x2C0000, 0xF0000, 3);
        }
        if (o->size != NORMAL_SIZE) {
            o->size -= 0x100;
        }
    }
    DrawQueueAdd(&scene_draw_list_3, BumperDraw, arg);
}

/*
 * @routine 80062ED4 BumperInit
 * WHAT IT DOES: Puts a bumper in its place.
 * HOW: Any angle, spinning one way or the other by chance; the place by arg.
 * Entry: the bumper. Exit: nothing.
 */
void BumperInit(Bumper *o) {
    o->angle = RandomDrawCourse() << 4;
    if (RandomDrawCourse() & 1) {
        o->spin = 0x40;
    } else {
        o->spin = -0x40;
    }
    o->size = NORMAL_SIZE;
    o->pos = bumper_places[o->arg];
    ObjectSetUpdate(o, BumperUpdate);
}
