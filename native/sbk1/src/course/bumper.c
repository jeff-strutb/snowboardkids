/* A thing that stands spinning on a course, throws back whoever touches it and
 * swells while it does. */
#include "sbk.h"

typedef struct Bumper {
    OBJECT_HEAD(Bumper); /* arg is the place in the table */
    Vec3i pos;
    s16 size;        /* 0x1000 is full */
    Mtx *mtx;
    s16 angle;
    s16 spin;        /* added to angle in one of the console's frames */
    u8 redo;
} Bumper;
OBJECT_FITS(Bumper);

#define BUMPER_MODEL bumper_dl
#define TOUCHED 0x200000          /* how near a rider touches it */
#define THROWN 0x2C0000           /* how far out it moves him then */
#define NORMAL_SIZE 0x1000

extern u8 race_paused;                     /* the race stands still */
extern u8 first_view_of_frame;                     /* the frame's matrices have to be made */
extern Vec3i bumper_places[];                /* where they stand */

/*
 * @routine 80062AF0 BumperDraw
 * WHAT IT DOES: Draws the bumper, when it is near the view.
 * HOW: Its turn with the two level axes scaled, so that it swells sideways only.
 * Entry: the bumper. Exit: nothing.
 */
void BumperDraw(Bumper *o) {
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
            gSPMatrix(gfx_next++, o->mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
            gSPDisplayList(gfx_next++, BUMPER_MODEL);
        }
    }
}

/*
 * WHAT IT DOES: Throws a rider off a bumper who has touched it.
 * HOW: He is moved out from where he touched it, at TOUCHED, to THROWN, and RiderStep
 *   takes his speed from that way, twice a tick's at 60. That is right for as deep as he
 *   came in, which half ticks make half as much, but the way from TOUCHED to THROWN is the
 *   same at either rate: half of it goes into last_pos, so that it counts once.
 * Entry: the bumper, the rider's number. Exit: his place and last_pos.
 */
static void BumperThrow(Bumper *o, s16 rider) {
    Player *p;
    s32 x;
    s32 z;
    s32 way;

    p = &riders[rider];
    x = p->pos.x;
    z = p->pos.z;
    TouchPushRiderOnly(&o->pos, THROWN, 0xF0000, rider);
    if (tick_hz != 30) {
        x = p->pos.x - x;
        z = p->pos.z - z;
        way = SquareRoot((s64)x * x + (s64)z * z);
        if (way != 0) {
            p->last_pos.x += (s64)x * ((THROWN - TOUCHED) / 2) / way;
            p->last_pos.z += (s64)z * ((THROWN - TOUCHED) / 2) / way;
        }
    }
}

/*
 * @routine 80062D34 BumperUpdate
 * WHAT IT DOES: Spins the bumper and bumps the riders.
 * HOW: Only when near a view. A rider within 32 units, 15 high, makes it swell to
 *   half as much again, sounds, and is thrown out to 44. It shrinks back over
 *   a quarter of a second.
 * Entry: the bumper. Exit: nothing.
 */
void BumperUpdate(Bumper *o) {
    if (race_paused == 0 && ViewAnyNear(&o->pos)) {
        o->angle += TickStep(o->spin);
        if (TouchTestRider(&o->pos, TOUCHED, 0xF0000, 0)) {
            o->size = 0x1800;
            SoundRequestOnce(0x67, &o->pos, 127, 50);
            BumperThrow(o, 0);
        }
        if (TouchTestRider(&o->pos, TOUCHED, 0xF0000, 1)) {
            o->size = 0x1800;
            SoundRequestOnce(0x67, &o->pos, 127, 50);
            BumperThrow(o, 1);
        }
        if (TouchTestRider(&o->pos, TOUCHED, 0xF0000, 2)) {
            o->size = 0x1800;
            SoundRequestOnce(0x67, &o->pos, 127, 50);
            BumperThrow(o, 2);
        }
        if (TouchTestRider(&o->pos, TOUCHED, 0xF0000, 3)) {
            o->size = 0x1800;
            SoundRequestOnce(0x67, &o->pos, 127, 50);
            BumperThrow(o, 3);
        }
        if (o->size != NORMAL_SIZE) {
            o->size -= TickStep(0x100);
        }
    }
    DrawQueueAdd(&scene_draw_list_3, BumperDraw, o);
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
