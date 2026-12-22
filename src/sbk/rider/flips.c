/* The plain tricks: one flip, one spin, and the two together, each way round.
 * Each is a state of state: the rider flies on while state_timer runs from 0 to a
 * quarter turn, and landing before it is nearly there is a fall. */
#include "sbk.h"

#define ONE 0x1000                /* 1.0 in 4.12 */
#define TURN 0x1000               /* a full turn */
#define QUARTER 0x400             /* the sine rises to 1.0 here */
#define NEARLY_ROUND 0x3D0        /* from here on the rider can land */
#define OWN_TURNING 0x2           /* flags: keep the trick's turning this frame */
#define OFF_GROUND 0x200          /* flags */
#define SWITCHED 0x400            /* flags: rides with the other foot ahead */
#define BUSY 0x800                /* flags: landing now is a fall */

extern s16 frame_counter;            /* counts frames */

Object *ObjectMakeRawWithArg();
void TrickGlintsInit(Object *o);
void RiderMotionStart(Player *p, s32 animation);
s32 RiderMotionOnce(Player *p);
s32 Sine(s16 angle);
s32 RiderLeanIntoTurn(Player *p, s32 speed, s16 steer);
void RiderLimitSpeed(Vec3i *move, Player *p);
void GrabReset(Player *p);
void GrabStep(Player *p);

/*
 * @routine 8008F568 TrickFlip
 * WHAT IT DOES: A jump with one flip.
 * HOW: A quarter sine carries the turn, fast at first and slow at the end, 0x20 a
 *   frame. Grabs work meanwhile.
 * Entry: the rider. Exit: nothing.
 */
void TrickFlip(Player *p) {
    if (p->state_step == 0) {
        RiderMotionStart(p, 4);
        p->state_step++;
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
    }
    if (p->grab_step == 0) {
        RiderMotionOnce(p);
    }
    GrabStep(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    p->trick_pitch = Sine(p->state_timer) * TURN / ONE;
    p->state_timer += 0x20;
    if (p->state_timer > QUARTER) {
        p->state_timer = QUARTER;
    }
    p->flags |= OWN_TURNING;
    if (p->state_timer < NEARLY_ROUND) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(TrickGlintsInit, 5, 2, p->number);
        }
    }
}

/*
 * @routine 8008F6C8 TrickFlipReversed
 * WHAT IT DOES: A jump with one flip the other way.
 * HOW: As TrickFlip, with the pitch negative.
 * Entry: the rider. Exit: nothing.
 */
void TrickFlipReversed(Player *p) {
    if (p->state_step == 0) {
        RiderMotionStart(p, 4);
        p->state_step++;
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
    }
    if (p->grab_step == 0) {
        RiderMotionOnce(p);
    }
    GrabStep(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    p->trick_pitch = Sine(p->state_timer) * -TURN / ONE;
    p->state_timer += 0x20;
    if (p->state_timer > QUARTER) {
        p->state_timer = QUARTER;
    }
    p->flags |= OWN_TURNING;
    if (p->state_timer < NEARLY_ROUND) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(TrickGlintsInit, 5, 2, p->number);
        }
    }
}

/*
 * @routine 8008F82C TrickSpin
 * WHAT IT DOES: A jump with one spin.
 * HOW: A quarter sine carries the turn, fast at first and slow at the end, 0x1E a
 *   frame, mirrored for a rider that rides switched. Grabs work meanwhile.
 * Entry: the rider. Exit: nothing.
 */
void TrickSpin(Player *p) {
    if (p->state_step == 0) {
        RiderMotionStart(p, 4);
        p->state_step++;
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
    }
    if (p->grab_step == 0) {
        RiderMotionOnce(p);
    }
    GrabStep(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    if (p->flags & SWITCHED) {
        p->trick_yaw = Sine(p->state_timer) * TURN / ONE;
    } else {
        p->trick_yaw = Sine(p->state_timer) * -TURN / ONE;
    }
    p->state_timer += 0x1E;
    if (p->state_timer > QUARTER) {
        p->state_timer = QUARTER;
    }
    p->flags |= OWN_TURNING;
    if (p->state_timer < NEARLY_ROUND) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(TrickGlintsInit, 5, 2, p->number);
        }
    }
}

/*
 * @routine 8008F9CC TrickSpinReversed
 * WHAT IT DOES: A jump with one spin the other way.
 * HOW: As TrickSpin, with the yaw turned about and one unit slower.
 * Entry: the rider. Exit: nothing.
 */
void TrickSpinReversed(Player *p) {
    if (p->state_step == 0) {
        RiderMotionStart(p, 4);
        p->state_step++;
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
    }
    if (p->grab_step == 0) {
        RiderMotionOnce(p);
    }
    GrabStep(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    if (p->flags & SWITCHED) {
        p->trick_yaw = Sine(p->state_timer) * -TURN / ONE;
    } else {
        p->trick_yaw = Sine(p->state_timer) * TURN / ONE;
    }
    p->state_timer += 0x1D;
    if (p->state_timer > QUARTER) {
        p->state_timer = QUARTER;
    }
    p->flags |= OWN_TURNING;
    if (p->state_timer < NEARLY_ROUND) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(TrickGlintsInit, 5, 2, p->number);
        }
    }
}

/*
 * @routine 8008FB6C TrickFlipSpin
 * WHAT IT DOES: A jump with a flip and a spin together.
 * HOW: Pitch as TrickFlip and yaw as TrickSpin from one quarter sine, 0x1A a
 *   frame.
 * Entry: the rider. Exit: nothing.
 */
void TrickFlipSpin(Player *p) {
    if (p->state_step == 0) {
        RiderMotionStart(p, 4);
        p->state_step++;
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
    }
    if (p->grab_step == 0) {
        RiderMotionOnce(p);
    }
    GrabStep(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    p->trick_pitch = Sine(p->state_timer) * TURN / ONE;
    if (p->flags & SWITCHED) {
        p->trick_yaw = Sine(p->state_timer) * TURN / ONE;
    } else {
        p->trick_yaw = Sine(p->state_timer) * -TURN / ONE;
    }
    p->state_timer += 0x1A;
    if (p->state_timer > QUARTER) {
        p->state_timer = QUARTER;
    }
    p->flags |= OWN_TURNING;
    if (p->state_timer < NEARLY_ROUND) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(TrickGlintsInit, 5, 2, p->number);
        }
    }
}

/*
 * @routine 8008FD2C TrickFlipSpinReversed
 * WHAT IT DOES: A jump with a flip and a spin the other way.
 * HOW: Pitch as TrickFlip and yaw as TrickSpinReversed, 0x1A a frame.
 * Entry: the rider. Exit: nothing.
 */
void TrickFlipSpinReversed(Player *p) {
    if (p->state_step == 0) {
        RiderMotionStart(p, 4);
        p->state_step++;
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
    }
    if (p->grab_step == 0) {
        RiderMotionOnce(p);
    }
    GrabStep(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    p->trick_pitch = Sine(p->state_timer) * TURN / ONE;
    if (p->flags & SWITCHED) {
        p->trick_yaw = Sine(p->state_timer) * -TURN / ONE;
    } else {
        p->trick_yaw = Sine(p->state_timer) * TURN / ONE;
    }
    p->state_timer += 0x1A;
    if (p->state_timer > QUARTER) {
        p->state_timer = QUARTER;
    }
    p->flags |= OWN_TURNING;
    if (p->state_timer < NEARLY_ROUND) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(TrickGlintsInit, 5, 2, p->number);
        }
    }
}

/*
 * @routine 8008FEEC TrickFlipReversedSpin
 * WHAT IT DOES: A jump with a flip the other way and a spin.
 * HOW: Pitch as TrickFlipReversed and yaw as TrickSpin, 0x1A a frame.
 * Entry: the rider. Exit: nothing.
 */
void TrickFlipReversedSpin(Player *p) {
    if (p->state_step == 0) {
        RiderMotionStart(p, 4);
        p->state_step++;
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
    }
    if (p->grab_step == 0) {
        RiderMotionOnce(p);
    }
    GrabStep(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    p->trick_pitch = Sine(p->state_timer) * -TURN / ONE;
    if (p->flags & SWITCHED) {
        p->trick_yaw = Sine(p->state_timer) * TURN / ONE;
    } else {
        p->trick_yaw = Sine(p->state_timer) * -TURN / ONE;
    }
    p->state_timer += 0x1A;
    if (p->state_timer > QUARTER) {
        p->state_timer = QUARTER;
    }
    p->flags |= OWN_TURNING;
    if (p->state_timer < NEARLY_ROUND) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(TrickGlintsInit, 5, 2, p->number);
        }
    }
}

/*
 * @routine 800900B0 TrickFlipReversedSpinReversed
 * WHAT IT DOES: A jump with both a flip and a spin the other way.
 * HOW: Pitch as TrickFlipReversed and yaw as TrickSpinReversed, 0x1A a frame.
 * Entry: the rider. Exit: nothing.
 */
void TrickFlipReversedSpinReversed(Player *p) {
    if (p->state_step == 0) {
        RiderMotionStart(p, 4);
        p->state_step++;
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
    }
    if (p->grab_step == 0) {
        RiderMotionOnce(p);
    }
    GrabStep(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    p->trick_pitch = Sine(p->state_timer) * -TURN / ONE;
    if (p->flags & SWITCHED) {
        p->trick_yaw = Sine(p->state_timer) * -TURN / ONE;
    } else {
        p->trick_yaw = Sine(p->state_timer) * TURN / ONE;
    }
    p->state_timer += 0x1A;
    if (p->state_timer > QUARTER) {
        p->state_timer = QUARTER;
    }
    p->flags |= OWN_TURNING;
    if (p->state_timer < NEARLY_ROUND) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(TrickGlintsInit, 5, 2, p->number);
        }
    }
}
