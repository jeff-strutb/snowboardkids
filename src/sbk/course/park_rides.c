/* Two fairground rides beside a course: a wheel on its stand, and a disc that
 * spins and tips on a pole. */
#include "sbk.h"

extern u8 big_wheel_dl[];
extern u8 big_wheel_stand_dl[];
extern u8 tipping_disc_dl[];
extern u8 tipping_disc_pole_dl[];

typedef struct BigWheel {
    OBJECT_HEAD(BigWheel); /* arg is the place in the table */
    Vec3i pos;       /* 0x18 */
    Mtx *stand_mtx;  /* 0x24 */
    Mtx *wheel_mtx;  /* 0x28 */
    s16 facing;      /* 0x2C */
    s16 angle;       /* 0x2E */
    u8 redo;         /* 0x30 */
} BigWheel;

typedef struct TippingDisc {
    OBJECT_HEAD(TippingDisc); /* arg is the place in the table */
    Vec3i pos;       /* 0x18 */
    Mtx *pole_mtx;   /* 0x24 */
    Mtx *disc_mtx;   /* 0x28 */
    s16 facing;      /* 0x2C */
    s16 angle;       /* 0x2E */
    s16 pitch_wave;  /* 0x30 */
    s16 roll_wave;   /* 0x32 */
    u8 redo;         /* 0x34 */
} TippingDisc;

#define SCENERY_MODELS 8 /* in the list of loaded files */
#define SCENERY_TEXTURES 9
#define STAND_MODEL big_wheel_stand_dl
#define WHEEL_MODEL big_wheel_dl
#define POLE_MODEL tipping_disc_pole_dl
#define DISC_MODEL tipping_disc_dl

extern u8 race_paused;                     /* the race stands still */
extern u8 first_view_of_frame;                     /* the frame's matrices have to be made */
extern Gfx *gfx_next;                   /* where the next display-list command goes */
extern s16 loaded_blocks[];                  /* memory handles of the loaded files */
extern void *scene_draw_list_3;                  /* draw list */
extern Vec3i big_wheel_hub;                  /* the wheel's hub, seen from the stand */
extern Vec3i big_wheel_places[];                /* where wheels stand */
extern s16 big_wheel_facings[];                  /* the way they face */
extern Vec3i tipping_disc_places[];                /* where discs stand */

void *MemoryAddress(s16 handle);
void DrawQueueAdd(void *list, void (*draw)(), void *o);
Mtx *MatrixMake(Xform *from);
s32 ViewDrawsPoint(Vec3i *pos);
void ObjectSetUpdate(void *o, void (*update)());
s32 Sine(s16 angle);
void TurnY(Xform *to, s16 angle);
void TurnZY(Xform *to, s16 yaw, s16 roll);
void TurnYZX(Xform *to, s16 pitch, s16 yaw, s16 roll);
void TurnPoint(Xform *by, Vec3i *from, Vec3i *to);

/*
 * @routine 80062F6C BigWheelDraw
 * WHAT IT DOES: Draws the wheel and its stand, when near the view.
 * HOW: The stand faces its way; the wheel's hub goes by the table and turns
 *   about its axle.
 * Entry: the wheel. Exit: nothing.
 */
void BigWheelDraw(BigWheel *o) {
    s32 unused;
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
            gSPSegment(gfx_next++, 2, MemoryAddress(loaded_blocks[SCENERY_MODELS]));
            gSPSegment(gfx_next++, 3, MemoryAddress(loaded_blocks[SCENERY_TEXTURES]));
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
 * HOW: 512 frames for a full turn.
 * Entry: the wheel. Exit: nothing.
 */
void BigWheelUpdate(BigWheel *o) {
    if (race_paused == 0) {
        o->angle += 8;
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
    s32 unused;
    Xform turn;
    Vec3i unused_hub;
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
            gSPSegment(gfx_next++, 2, MemoryAddress(loaded_blocks[SCENERY_MODELS]));
            gSPSegment(gfx_next++, 3, MemoryAddress(loaded_blocks[SCENERY_TEXTURES]));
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
        o->angle += 0x60;
        o->pitch_wave += 0x10;
        o->roll_wave += 4;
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
