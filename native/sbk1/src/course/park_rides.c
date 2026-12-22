/* Two fairground rides beside a course: a wheel on its stand, and a disc that
 * spins and tips on a pole. */
#include "sbk.h"

typedef struct BigWheel {
    OBJECT_HEAD(BigWheel); /* arg is the place in the table */
    Vec3i pos;
    Mtx *stand_mtx;
    Mtx *wheel_mtx;
    s16 facing;
    s16 angle;
    u8 redo;
} BigWheel;
OBJECT_FITS(BigWheel);

typedef struct TippingDisc {
    OBJECT_HEAD(TippingDisc); /* arg is the place in the table */
    Vec3i pos;
    Mtx *pole_mtx;
    Mtx *disc_mtx;
    s16 facing;
    s16 angle;
    s16 pitch_wave;
    s16 roll_wave;
    u8 redo;
} TippingDisc;
OBJECT_FITS(TippingDisc);

#define STAND_MODEL big_wheel_stand_dl
#define WHEEL_MODEL big_wheel_dl
#define POLE_MODEL tipping_disc_pole_dl
#define DISC_MODEL tipping_disc_dl

extern u8 race_paused;                     /* the race stands still */
extern u8 first_view_of_frame;                     /* the frame's matrices have to be made */
extern Vec3i big_wheel_hub;                  /* the wheel's hub, seen from the stand */
extern Vec3i big_wheel_places[];                /* where wheels stand */
extern s16 big_wheel_facings[];                  /* the way they face */
extern Vec3i tipping_disc_places[];                /* where discs stand */

/*
 * @routine 80062F6C BigWheelDraw
 * WHAT IT DOES: Draws the wheel and its stand, when near the view.
 * HOW: The stand faces its way; the wheel's hub goes by the table and turns
 *   about its axle.
 * Entry: the wheel. Exit: nothing.
 */
void BigWheelDraw(BigWheel *o) {
    Xform turn;
    Vec3i hub;

    if (first_view_of_frame != 0) {
        o->redo = 1;
    }
    if (ViewDrawsPoint(&o->pos)) {
        if (o->redo != 0) {
            o->redo = 0;
            TurnY(&turn, o->facing);
            turn.x = o->pos.x;
            turn.y = o->pos.y;
            turn.z = o->pos.z;
            o->stand_mtx = MatrixMake(&turn);
            TurnPoint(&turn, &big_wheel_hub, &hub);
            turn.x += hub.x;
            turn.y += hub.y;
            turn.z += hub.z;
            TurnZY(&turn, o->facing, o->angle);
            o->wheel_mtx = MatrixMake(&turn);
        }
        if (o->wheel_mtx != NULL) {
            gDPPipeSync(gfx_next++);
            gSPMatrix(gfx_next++, o->stand_mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
            gSPDisplayList(gfx_next++, STAND_MODEL);
            gSPMatrix(gfx_next++, o->wheel_mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
            gSPDisplayList(gfx_next++, WHEEL_MODEL);
        }
    }
}

/*
 * @routine 80063164 BigWheelUpdate
 * WHAT IT DOES: Turns the wheel.
 * HOW: 512 of the console's frames for a full turn.
 * Entry: the wheel. Exit: nothing.
 */
void BigWheelUpdate(BigWheel *o) {
    if (race_paused == 0) {
        o->angle += TickStep(8);
    }
    DrawQueueAdd(&scene_draw_list_3, BigWheelDraw, o);
}

/*
 * @routine 800631B0 BigWheelInit
 * WHAT IT DOES: Puts the wheel in its place.
 * HOW: Place and facing from two tables, by arg.
 * Entry: the wheel. Exit: nothing.
 */
void BigWheelInit(BigWheel *o) {
    o->pos = big_wheel_places[o->arg];
    o->facing = big_wheel_facings[o->arg];
    ObjectSetUpdate(o, BigWheelUpdate);
}

/*
 * @routine 80063220 TippingDiscDraw
 * WHAT IT DOES: Draws the disc and its pole, when near the view.
 * HOW: The disc lies 256 units up; it spins, and tips by two sines of different
 *   speed.
 * Entry: the disc. Exit: nothing.
 */
void TippingDiscDraw(TippingDisc *o) {
    Xform turn;
    s16 pitch;
    s16 roll;

    if (first_view_of_frame != 0) {
        o->redo = 1;
    }
    if (ViewDrawsPoint(&o->pos)) {
        if (o->redo != 0) {
            o->redo = 0;
            TurnY(&turn, o->facing);
            turn.x = o->pos.x;
            turn.y = o->pos.y;
            turn.z = o->pos.z;
            o->pole_mtx = MatrixMake(&turn);
            turn.y += 0x1000000;
            pitch = Sine(o->pitch_wave) >> 5;
            roll = Sine(o->roll_wave) >> 5;
            TurnYZX(&turn, pitch, o->angle, roll);
            o->disc_mtx = MatrixMake(&turn);
        }
        if (o->disc_mtx != NULL) {
            gDPPipeSync(gfx_next++);
            gSPMatrix(gfx_next++, o->pole_mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
            gSPDisplayList(gfx_next++, POLE_MODEL);
            gSPMatrix(gfx_next++, o->disc_mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
            gSPDisplayList(gfx_next++, DISC_MODEL);
        }
    }
}

/*
 * @routine 80063410 TippingDiscUpdate
 * WHAT IT DOES: Spins and tips the disc.
 * HOW: Moves its angle and its two waves on.
 * Entry: the disc. Exit: nothing.
 */
void TippingDiscUpdate(TippingDisc *o) {
    if (race_paused == 0) {
        o->angle += TickStep(0x60);
        o->pitch_wave += TickStep(0x10);
        o->roll_wave += TickStep(4);
    }
    DrawQueueAdd(&scene_draw_list_3, TippingDiscDraw, o);
}

/*
 * @routine 80063470 TippingDiscInit
 * WHAT IT DOES: Puts the disc in its place.
 * HOW: From the table, by arg.
 * Entry: the disc. Exit: nothing.
 */
void TippingDiscInit(TippingDisc *o) {
    o->pos = tipping_disc_places[o->arg];
    ObjectSetUpdate(o, TippingDiscUpdate);
}
