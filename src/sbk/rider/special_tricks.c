/* The special tricks: more turns, with grabs of their own. Each is a state of
 * state that runs until the rider lands; landing while it is still busy is
 * a fall. */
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
void SecondGlintsInit(Object *o);
void RiderMotionStart(Player *p, s32 animation);
s32 RiderMotionOnce(Player *p);
s32 Sine(s16 angle);
s32 RiderLeanIntoTurn(Player *p, s32 speed, s16 steer);
void RiderLimitSpeed(Vec3i *move, Player *p);
void GrabReset(Player *p);

/*
 * @routine 80090274 TrickDoubleSpinGrabRightDown
 * WHAT IT DOES: A special trick: two spins with a grab right, then one down.
 * HOW: A quarter sine carries the turn, fast at first and slow at the end, 0x16 a
 *   frame, mirrored for a rider that rides switched. state_part counts frames and starts
 *   the grabs by itself.
 * Entry: the rider. Exit: nothing.
 */
void TrickDoubleSpinGrabRightDown(Player *p) {
    if (p->state_step == 0) {
        RiderMotionStart(p, 4);
        p->state_step++;
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
        RiderMotionStart(p, 0x15);
        p->state_part = 0;
    }
    RiderMotionOnce(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    if (p->flags & SWITCHED) {
        p->trick_yaw = Sine(p->state_timer) * -(2 * TURN) / ONE;
    } else {
        p->trick_yaw = Sine(p->state_timer) * (2 * TURN) / ONE;
    }
    p->state_timer += 0x16;
    p->state_part++;
    if (p->state_part == 8) {
        RiderMotionStart(p, 0x16);
    }
    if (p->state_part == 15) {
        RiderMotionStart(p, 0x1B);
    }
    if (p->state_part == 30) {
        RiderMotionStart(p, 0x1C);
    }
    if (p->state_timer > QUARTER) {
        p->state_timer = QUARTER;
    }
    p->flags |= OWN_TURNING;
    if (p->state_timer < NEARLY_ROUND) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(SecondGlintsInit, 5, 2, p->number);
        }
    }
}

/*
 * @routine 80090470 TrickDoubleFlip
 * WHAT IT DOES: A special trick: two flips.
 * HOW: A quarter sine carries the turn, fast at first and slow at the end, 0x14 a
 *   frame.
 * Entry: the rider. Exit: nothing.
 */
void TrickDoubleFlip(Player *p) {
    if (p->state_step == 0) {
        RiderMotionStart(p, 4);
        p->state_step++;
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
        p->state_part = 0;
    }
    RiderMotionOnce(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    p->trick_pitch = Sine(p->state_timer) * (2 * TURN) / ONE;
    p->state_timer += 0x14;
    if (p->state_timer > QUARTER) {
        p->state_timer = QUARTER;
    }
    p->flags |= OWN_TURNING;
    if (p->state_timer < NEARLY_ROUND) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(SecondGlintsInit, 5, 2, p->number);
        }
    }
}

/*
 * @routine 800905BC TrickDoubleRoll
 * WHAT IT DOES: A special trick: two rolls.
 * HOW: A quarter sine carries the turn, fast at first and slow at the end, 0x14 a
 *   frame.
 * Entry: the rider. Exit: nothing.
 */
void TrickDoubleRoll(Player *p) {
    if (p->state_step == 0) {
        RiderMotionStart(p, 4);
        p->state_step++;
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
        p->state_part = 0;
    }
    RiderMotionOnce(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    p->trick_roll = Sine(p->state_timer) * (2 * TURN) / ONE;
    p->state_timer += 0x14;
    if (p->state_timer > QUARTER) {
        p->state_timer = QUARTER;
    }
    p->flags |= OWN_TURNING;
    if (p->state_timer < NEARLY_ROUND) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(SecondGlintsInit, 5, 2, p->number);
        }
    }
}

/*
 * @routine 80090708 TrickQuadSpinLyingBack
 * WHAT IT DOES: A special trick: four spins, lying back.
 * HOW: A quarter sine carries the turn, fast at first and slow at the end, 0x14 a
 *   frame. state_part counts frames: the first eight tip the rider over by 0x80 each, and
 *   from the 35th on it comes up again by 0x40 each.
 * Entry: the rider. Exit: nothing.
 */
void TrickQuadSpinLyingBack(Player *p) {
    if (p->state_step == 0) {
        RiderMotionStart(p, 4);
        p->state_step++;
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
        p->state_part = 0;
    }
    RiderMotionOnce(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    if (p->state_part < 8) {
        p->pitch = -p->state_part * 0x80;
    }
    if (p->state_part >= 35) {
        p->pitch = -(50 - p->state_part) * 0x40;
    }
    if (p->state_part < 50) {
        p->state_part++;
    }
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    p->trick_yaw = Sine(p->state_timer) * (4 * TURN) / ONE;
    p->state_timer += 0x14;
    if (p->state_timer > QUARTER) {
        p->state_timer = QUARTER;
    }
    p->flags |= OWN_TURNING;
    if (p->state_timer < NEARLY_ROUND) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(SecondGlintsInit, 5, 2, p->number);
        }
    }
}

/*
 * @routine 80090898 TrickPoseEarlier
 * WHAT IT DOES: A special trick: a pose held in the air, without turning.
 * HOW: Plays animation 0x28 once; landing before it has played out is a fall.
 * Entry: the rider. Exit: nothing.
 */
void TrickPoseEarlier(Player *p) {
    if (p->state_step == 0) {
        p->state_step++;
        RiderMotionStart(p, 0x28);
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
        p->state_part = 0;
    }
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    if (RiderMotionOnce(p) == 0) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(SecondGlintsInit, 5, 2, p->number);
        }
    }
}

/*
 * @routine 80090998 TrickTripleFlipOneSpin
 * WHAT IT DOES: A special trick: three flips the other way with one slow spin.
 * HOW: The pitch follows a quarter sine, 0x11 a frame. The yaw grows evenly, by 0x80
 *   a frame to one turn in state_part, mirrored for a rider that rides switched.
 * Entry: the rider. Exit: nothing.
 */
void TrickTripleFlipOneSpin(Player *p) {
    if (p->state_step == 0) {
        RiderMotionStart(p, 0x23);
        p->state_step++;
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
        p->state_part = 0;
    }
    RiderMotionOnce(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    p->trick_pitch = Sine(p->state_timer) * -(3 * TURN) / ONE;
    if (p->flags & SWITCHED) {
        p->trick_yaw = -p->state_part;
    } else {
        p->trick_yaw = p->state_part;
    }
    if (p->state_part != TURN) {
        p->state_part += 0x80;
    }
    p->state_timer += 0x11;
    if (p->state_timer > QUARTER) {
        p->state_timer = QUARTER;
    }
    p->flags |= OWN_TURNING;
    if (p->state_timer < NEARLY_ROUND) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(SecondGlintsInit, 5, 2, p->number);
        }
    }
}

/*
 * @routine 80090B30 TrickQuadSpinOneFlip
 * WHAT IT DOES: A special trick: four spins in one even flip.
 * HOW: The yaw follows a quarter sine, 0x15 a frame, mirrored for a rider that rides
 *   switched; the pitch is state_timer itself times four.
 * Entry: the rider. Exit: nothing.
 */
void TrickQuadSpinOneFlip(Player *p) {
    if (p->state_step == 0) {
        RiderMotionStart(p, 0x23);
        p->state_step++;
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
        p->state_part = 0;
    }
    RiderMotionOnce(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    p->trick_pitch = p->state_timer * 4;
    if (p->flags & SWITCHED) {
        p->trick_yaw = Sine(p->state_timer) * -(4 * TURN) / ONE;
    } else {
        p->trick_yaw = Sine(p->state_timer) * (4 * TURN) / ONE;
    }
    p->state_timer += 0x15;
    if (p->state_timer > QUARTER) {
        p->state_timer = QUARTER;
    }
    p->flags |= OWN_TURNING;
    if (p->state_timer < NEARLY_ROUND) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(SecondGlintsInit, 5, 2, p->number);
        }
    }
}

/*
 * @routine 80090CD0 TrickDoubleSpinGrabLeftUp
 * WHAT IT DOES: A special trick: two spins with a grab left, then one up.
 * HOW: As TrickDoubleSpinGrabRightDown, with the other grabs.
 * Entry: the rider. Exit: nothing.
 */
void TrickDoubleSpinGrabLeftUp(Player *p) {
    if (p->state_step == 0) {
        RiderMotionStart(p, 4);
        p->state_step++;
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
        RiderMotionStart(p, 0x17);
        p->state_part = 0;
    }
    RiderMotionOnce(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    if (p->flags & SWITCHED) {
        p->trick_yaw = Sine(p->state_timer) * -(2 * TURN) / ONE;
    } else {
        p->trick_yaw = Sine(p->state_timer) * (2 * TURN) / ONE;
    }
    p->state_timer += 0x16;
    p->state_part++;
    if (p->state_part == 8) {
        RiderMotionStart(p, 0x18);
    }
    if (p->state_part == 15) {
        RiderMotionStart(p, 0x19);
    }
    if (p->state_part == 30) {
        RiderMotionStart(p, 0x1A);
    }
    if (p->state_timer > QUARTER) {
        p->state_timer = QUARTER;
    }
    p->flags |= OWN_TURNING;
    if (p->state_timer < NEARLY_ROUND) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(SecondGlintsInit, 5, 2, p->number);
        }
    }
}

/*
 * @routine 80090ECC TrickDoubleFlipSwingOut
 * WHAT IT DOES: A special trick: two flips while the board swings out and back.
 * HOW: The pitch follows a quarter sine to two turns, 0x14 a frame. The yaw follows
 *   the same value to one turn and then back to nothing, mirrored for a rider that
 *   rides switched.
 * Entry: the rider. Exit: nothing.
 */
void TrickDoubleFlipSwingOut(Player *p) {
    if (p->state_step == 0) {
        RiderMotionStart(p, 4);
        p->state_step++;
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
    }
    RiderMotionOnce(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    p->state_part = Sine(p->state_timer) * (2 * TURN) / ONE;
    if (p->state_part > TURN) {
        p->trick_yaw = 2 * TURN - p->state_part;
    } else {
        p->trick_yaw = p->state_part;
    }
    if (p->flags & SWITCHED) {
        p->trick_yaw = -p->trick_yaw;
    }
    p->trick_pitch = Sine(p->state_timer) * (2 * TURN) / ONE;
    p->state_timer += 0x14;
    if (p->state_timer > QUARTER) {
        p->state_timer = QUARTER;
    }
    p->flags |= OWN_TURNING;
    if (p->state_timer < NEARLY_ROUND) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(SecondGlintsInit, 5, 2, p->number);
        }
    }
}

/*
 * @routine 8009107C TrickFiveSpinsGrabDown
 * WHAT IT DOES: A special trick: five spins with a long grab down.
 * HOW: A quarter sine carries the turn, fast at first and slow at the end, 0x12 a
 *   frame, mirrored for a rider that rides switched. state_part counts frames and lets go
 *   after 40.
 * Entry: the rider. Exit: nothing.
 */
void TrickFiveSpinsGrabDown(Player *p) {
    if (p->state_step == 0) {
        RiderMotionStart(p, 4);
        p->state_step++;
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
        RiderMotionStart(p, 0x1B);
        p->state_part = 0;
    }
    RiderMotionOnce(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    if (p->flags & SWITCHED) {
        p->trick_yaw = Sine(p->state_timer) * -(5 * TURN) / ONE;
    } else {
        p->trick_yaw = Sine(p->state_timer) * (5 * TURN) / ONE;
    }
    p->state_timer += 0x12;
    p->state_part++;
    if (p->state_part == 40) {
        RiderMotionStart(p, 0x1C);
    }
    if (p->state_timer > QUARTER) {
        p->state_timer = QUARTER;
    }
    p->flags |= OWN_TURNING;
    if (p->state_timer < NEARLY_ROUND) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(SecondGlintsInit, 5, 2, p->number);
        }
    }
}

/*
 * @routine 80091250 TrickDoubleRollGrabRight
 * WHAT IT DOES: A special trick: two rolls with a long grab right.
 * HOW: A quarter sine carries the turn, fast at first and slow at the end, 0x16 a
 *   frame, mirrored for a rider that rides switched. state_part counts frames and lets go
 *   after 30.
 * Entry: the rider. Exit: nothing.
 */
void TrickDoubleRollGrabRight(Player *p) {
    if (p->state_step == 0) {
        p->state_step++;
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
        RiderMotionStart(p, 0x15);
        p->state_part = 0;
    }
    RiderMotionOnce(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    if (p->flags & SWITCHED) {
        p->trick_roll = Sine(p->state_timer) * -(2 * TURN) / ONE;
    } else {
        p->trick_roll = Sine(p->state_timer) * (2 * TURN) / ONE;
    }
    p->state_timer += 0x16;
    p->state_part++;
    if (p->state_part == 30) {
        RiderMotionStart(p, 0x16);
    }
    if (p->state_timer > QUARTER) {
        p->state_timer = QUARTER;
    }
    p->flags |= OWN_TURNING;
    if (p->state_timer < NEARLY_ROUND) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(SecondGlintsInit, 5, 2, p->number);
        }
    }
}

/*
 * @routine 80091400 TrickTripleSpinGrabRight
 * WHAT IT DOES: A special trick: three spins with a long grab right.
 * HOW: A quarter sine carries the turn, fast at first and slow at the end, 0x15 a
 *   frame, mirrored for a rider that rides switched. state_part counts frames and lets go
 *   after 30.
 * Entry: the rider. Exit: nothing.
 */
void TrickTripleSpinGrabRight(Player *p) {
    if (p->state_step == 0) {
        p->state_step++;
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
        RiderMotionStart(p, 0x15);
        p->state_part = 0;
    }
    RiderMotionOnce(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    if (p->flags & SWITCHED) {
        p->trick_yaw = Sine(p->state_timer) * -(3 * TURN) / ONE;
    } else {
        p->trick_yaw = Sine(p->state_timer) * (3 * TURN) / ONE;
    }
    p->state_timer += 0x15;
    p->state_part++;
    if (p->state_part == 30) {
        RiderMotionStart(p, 0x16);
    }
    if (p->state_timer > QUARTER) {
        p->state_timer = QUARTER;
    }
    p->flags |= OWN_TURNING;
    if (p->state_timer < NEARLY_ROUND) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(SecondGlintsInit, 5, 2, p->number);
        }
    }
}

/*
 * @routine 800915C0 TrickDoubleSpinGrabUpRight
 * WHAT IT DOES: A special trick: two spins with a grab up, then one right.
 * HOW: As TrickDoubleSpinGrabRightDown, with the other grabs.
 * Entry: the rider. Exit: nothing.
 */
void TrickDoubleSpinGrabUpRight(Player *p) {
    if (p->state_step == 0) {
        RiderMotionStart(p, 4);
        p->state_step++;
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
        RiderMotionStart(p, 0x19);
        p->state_part = 0;
    }
    RiderMotionOnce(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    if (p->flags & SWITCHED) {
        p->trick_yaw = Sine(p->state_timer) * -(2 * TURN) / ONE;
    } else {
        p->trick_yaw = Sine(p->state_timer) * (2 * TURN) / ONE;
    }
    p->state_timer += 0x16;
    p->state_part++;
    if (p->state_part == 8) {
        RiderMotionStart(p, 0x1A);
    }
    if (p->state_part == 15) {
        RiderMotionStart(p, 0x15);
    }
    if (p->state_part == 30) {
        RiderMotionStart(p, 0x16);
    }
    if (p->state_timer > QUARTER) {
        p->state_timer = QUARTER;
    }
    p->flags |= OWN_TURNING;
    if (p->state_timer < NEARLY_ROUND) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(SecondGlintsInit, 5, 2, p->number);
        }
    }
}

/*
 * @routine 800917BC TrickTripleRollOneSpin
 * WHAT IT DOES: A special trick: three rolls in one even spin, with a long grab
 *   right.
 * HOW: The roll follows a quarter sine, 0x16 a frame, mirrored for a rider that rides
 *   switched. state_part counts 45 frames: it lets go after 30 and shares one spin out
 *   over all of them.
 * Entry: the rider. Exit: nothing.
 */
void TrickTripleRollOneSpin(Player *p) {
    if (p->state_step == 0) {
        p->state_step++;
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
        RiderMotionStart(p, 0x15);
        p->state_part = 0;
    }
    RiderMotionOnce(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    if (p->flags & SWITCHED) {
        p->trick_roll = Sine(p->state_timer) * (3 * TURN) / ONE;
    } else {
        p->trick_roll = Sine(p->state_timer) * -(3 * TURN) / ONE;
    }
    p->state_timer += 0x16;
    if (p->state_part < 45) {
        p->state_part++;
    }
    if (p->state_part == 30) {
        RiderMotionStart(p, 0x16);
    }
    p->trick_yaw = p->state_part * TURN / 45;
    if (p->state_timer > QUARTER) {
        p->state_timer = QUARTER;
    }
    p->flags |= OWN_TURNING;
    if (p->state_timer < NEARLY_ROUND) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(SecondGlintsInit, 5, 2, p->number);
        }
    }
}

/*
 * @routine 800919A4 TrickTripleFlip
 * WHAT IT DOES: A special trick: three flips the other way.
 * HOW: A quarter sine carries the turn, fast at first and slow at the end, 0x12 a
 *   frame.
 * Entry: the rider. Exit: nothing.
 */
void TrickTripleFlip(Player *p) {
    if (p->state_step == 0) {
        RiderMotionStart(p, 4);
        p->state_step++;
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
    }
    RiderMotionOnce(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    p->trick_pitch = Sine(p->state_timer) * -(3 * TURN) / ONE;
    p->state_timer += 0x12;
    if (p->state_timer > QUARTER) {
        p->state_timer = QUARTER;
    }
    p->flags |= OWN_TURNING;
    if (p->state_timer < NEARLY_ROUND) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(SecondGlintsInit, 5, 2, p->number);
        }
    }
}

/*
 * @routine 80091AF8 TrickDoubleRollAsideGrabRight
 * WHAT IT DOES: A special trick: two rolls, the board turned a quarter aside, with a
 *   grab right.
 * HOW: The roll follows a quarter sine, 0x16 a frame; state_turn swings the yaw to a
 *   quarter turn after frame 9 and back after frame 30. All of it is mirrored for a
 *   rider that rides switched.
 * Entry: the rider. Exit: nothing.
 */
void TrickDoubleRollAsideGrabRight(Player *p) {
    if (p->state_step == 0) {
        p->state_step++;
        RiderMotionStart(p, 0x23);
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
        p->state_part = 0;
        p->state_turn = 0;
    }
    RiderMotionOnce(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    if (p->flags & SWITCHED) {
        p->trick_roll = Sine(p->state_timer) * -(2 * TURN) / ONE;
    } else {
        p->trick_roll = Sine(p->state_timer) * (2 * TURN) / ONE;
    }
    p->state_timer += 0x16;
    p->state_part++;
    if (p->state_part == 12) {
        RiderMotionStart(p, 0x15);
    }
    if (p->state_part == 30) {
        RiderMotionStart(p, 0x16);
    }
    if (p->state_part >= 9 && p->state_part < 20) {
        if (p->state_turn != -0x400) {
            p->state_turn -= 0x80;
        }
    }
    if (p->state_part > 30 && p->state_turn != 0) {
        p->state_turn += 0x80;
    }
    if (p->flags & SWITCHED) {
        p->trick_yaw = -p->state_turn;
    } else {
        p->trick_yaw = p->state_turn;
    }
    if (p->state_timer > QUARTER) {
        p->state_timer = QUARTER;
    }
    p->flags |= OWN_TURNING;
    if (p->state_timer < NEARLY_ROUND) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(SecondGlintsInit, 5, 2, p->number);
        }
    }
}

/*
 * @routine 80091D40 TrickDoubleSpinGrabUpLeft
 * WHAT IT DOES: A special trick: two spins with a grab up, then one left.
 * HOW: As TrickDoubleSpinGrabRightDown, with the other grabs.
 * Entry: the rider. Exit: nothing.
 */
void TrickDoubleSpinGrabUpLeft(Player *p) {
    if (p->state_step == 0) {
        RiderMotionStart(p, 4);
        p->state_step++;
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
        RiderMotionStart(p, 0x19);
        p->state_part = 0;
    }
    RiderMotionOnce(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    if (p->flags & SWITCHED) {
        p->trick_yaw = Sine(p->state_timer) * -(2 * TURN) / ONE;
    } else {
        p->trick_yaw = Sine(p->state_timer) * (2 * TURN) / ONE;
    }
    p->state_timer += 0x16;
    p->state_part++;
    if (p->state_part == 8) {
        RiderMotionStart(p, 0x1A);
    }
    if (p->state_part == 15) {
        RiderMotionStart(p, 0x17);
    }
    if (p->state_part == 30) {
        RiderMotionStart(p, 0x18);
    }
    if (p->state_timer > QUARTER) {
        p->state_timer = QUARTER;
    }
    p->flags |= OWN_TURNING;
    if (p->state_timer < NEARLY_ROUND) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(SecondGlintsInit, 5, 2, p->number);
        }
    }
}

/*
 * @routine 80091F3C TrickTripleRollAsideGrabRight
 * WHAT IT DOES: A special trick: three rolls, the board turned a quarter aside, with
 *   a grab right.
 * HOW: As TrickDoubleRollAsideGrabRight, with roll and yaw turned about, one roll more, and 0x14 a
 *   frame.
 * Entry: the rider. Exit: nothing.
 */
void TrickTripleRollAsideGrabRight(Player *p) {
    if (p->state_step == 0) {
        p->state_step++;
        RiderMotionStart(p, 0x23);
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
        p->state_part = 0;
        p->state_turn = 0;
    }
    RiderMotionOnce(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    if (p->flags & SWITCHED) {
        p->trick_roll = Sine(p->state_timer) * (3 * TURN) / ONE;
    } else {
        p->trick_roll = Sine(p->state_timer) * -(3 * TURN) / ONE;
    }
    p->state_timer += 0x14;
    p->state_part++;
    if (p->state_part == 12) {
        RiderMotionStart(p, 0x15);
    }
    if (p->state_part == 30) {
        RiderMotionStart(p, 0x16);
    }
    if (p->state_part >= 9 && p->state_part < 20) {
        if (p->state_turn != 0x400) {
            p->state_turn += 0x80;
        }
    }
    if (p->state_part > 30 && p->state_turn != 0) {
        p->state_turn -= 0x80;
    }
    if (p->flags & SWITCHED) {
        p->trick_yaw = -p->state_turn;
    } else {
        p->trick_yaw = p->state_turn;
    }
    if (p->state_timer > QUARTER) {
        p->state_timer = QUARTER;
    }
    p->flags |= OWN_TURNING;
    if (p->state_timer < NEARLY_ROUND) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(SecondGlintsInit, 5, 2, p->number);
        }
    }
}

/*
 * @routine 80092194 TrickTripleSpinGrabDown
 * WHAT IT DOES: A special trick: three spins with a long grab down.
 * HOW: A quarter sine carries the turn, fast at first and slow at the end, 0x16 a
 *   frame, mirrored for a rider that rides switched. state_part counts frames and lets go
 *   after 30.
 * Entry: the rider. Exit: nothing.
 */
void TrickTripleSpinGrabDown(Player *p) {
    if (p->state_step == 0) {
        RiderMotionStart(p, 4);
        p->state_step++;
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
        RiderMotionStart(p, 0x1B);
        p->state_part = 0;
    }
    RiderMotionOnce(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    if (p->flags & SWITCHED) {
        p->trick_yaw = Sine(p->state_timer) * -(3 * TURN) / ONE;
    } else {
        p->trick_yaw = Sine(p->state_timer) * (3 * TURN) / ONE;
    }
    p->state_timer += 0x16;
    p->state_part++;
    if (p->state_part == 30) {
        RiderMotionStart(p, 0x1C);
    }
    if (p->state_timer > QUARTER) {
        p->state_timer = QUARTER;
    }
    p->flags |= OWN_TURNING;
    if (p->state_timer < NEARLY_ROUND) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(SecondGlintsInit, 5, 2, p->number);
        }
    }
}

/*
 * @routine 80092368 TrickPoseTucked
 * WHAT IT DOES: A special trick: a pose held in the air, without turning.
 * HOW: Plays animation 0x23 once; landing before it has played out is a fall.
 * Entry: the rider. Exit: nothing.
 */
void TrickPoseTucked(Player *p) {
    if (p->state_step == 0) {
        p->state_step++;
        RiderMotionStart(p, 0x23);
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
        p->state_part = 0;
    }
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    if (RiderMotionOnce(p) == 0) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(SecondGlintsInit, 5, 2, p->number);
        }
    }
}

/*
 * @routine 80092468 TrickSpinAndHalfGrabUpDown
 * WHAT IT DOES: A special trick: one spin and a half with a grab up, then one down.
 * HOW: As TrickDoubleSpinGrabRightDown, with the other grabs and less turning, so the rider ends
 *   facing back.
 * Entry: the rider. Exit: nothing.
 */
void TrickSpinAndHalfGrabUpDown(Player *p) {
    if (p->state_step == 0) {
        RiderMotionStart(p, 4);
        p->state_step++;
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
        RiderMotionStart(p, 0x19);
        p->state_part = 0;
    }
    RiderMotionOnce(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    if (p->flags & SWITCHED) {
        p->trick_yaw = Sine(p->state_timer) * -(TURN * 3 / 2) / ONE;
    } else {
        p->trick_yaw = Sine(p->state_timer) * (TURN * 3 / 2) / ONE;
    }
    p->state_timer += 0x16;
    p->state_part++;
    if (p->state_part == 8) {
        RiderMotionStart(p, 0x1A);
    }
    if (p->state_part == 15) {
        RiderMotionStart(p, 0x1B);
    }
    if (p->state_part == 30) {
        RiderMotionStart(p, 0x1C);
    }
    if (p->state_timer > QUARTER) {
        p->state_timer = QUARTER;
    }
    p->flags |= OWN_TURNING;
    if (p->state_timer < NEARLY_ROUND) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(SecondGlintsInit, 5, 2, p->number);
        }
    }
}

/*
 * @routine 80092674 TrickPoseLater
 * WHAT IT DOES: A special trick: a pose held in the air, without turning.
 * HOW: Plays animation 0x28 once; landing before it has played out is a fall. The
 *   same code as TrickPoseEarlier, for another trick number.
 * Entry: the rider. Exit: nothing.
 */
void TrickPoseLater(Player *p) {
    if (p->state_step == 0) {
        p->state_step++;
        RiderMotionStart(p, 0x28);
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
        p->state_part = 0;
    }
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    if (RiderMotionOnce(p) == 0) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(SecondGlintsInit, 5, 2, p->number);
        }
    }
}

/*
 * @routine 80092774 TrickFlipThenDoubleSpin
 * WHAT IT DOES: A special trick: a quick flip, then two spins with a flip back.
 * HOW: state_part is the part. The first flips once, 0x33 a frame. The second spins on a
 *   quarter sine, 0x20 a frame, mirrored for a rider that rides switched, while state_turn
 *   turns the pitch back evenly by 0x80 a frame.
 * Entry: the rider. Exit: nothing.
 */
void TrickFlipThenDoubleSpin(Player *p) {
    if (p->state_step == 0) {
        RiderMotionStart(p, 4);
        p->state_step++;
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
        p->state_part = 0;
    }
    RiderMotionOnce(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    switch (p->state_part) {
    case 0:
        p->trick_pitch = Sine(p->state_timer) * TURN / ONE;
        p->state_timer += 0x33;
        if (p->state_timer > QUARTER) {
            p->state_part++;
            p->state_timer = 0;
            p->state_turn = 0;
        }
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(SecondGlintsInit, 5, 2, p->number);
        }
        break;
    case 1:
        if (p->flags & SWITCHED) {
            p->trick_yaw = Sine(p->state_timer) * -(2 * TURN) / ONE;
        } else {
            p->trick_yaw = Sine(p->state_timer) * (2 * TURN) / ONE;
        }
        p->trick_pitch = -p->state_turn;
        p->state_timer += 0x20;
        if (p->state_timer > QUARTER) {
            p->state_timer = QUARTER;
        }
        if (p->state_turn != TURN) {
            p->state_turn += 0x80;
        }
        if (p->state_timer < NEARLY_ROUND) {
            p->flags |= BUSY;
            if (p->is_ghost == 0 && (frame_counter & 1)) {
                ObjectMakeRawWithArg(SecondGlintsInit, 5, 2, p->number);
            }
        }
        break;
    }
    p->flags |= OWN_TURNING;
}

/*
 * @routine 800929E4 TrickDoubleSpin
 * WHAT IT DOES: A special trick: two spins.
 * HOW: A quarter sine carries the turn, fast at first and slow at the end, 0x16 a
 *   frame, mirrored for a rider that rides switched.
 * Entry: the rider. Exit: nothing.
 */
void TrickDoubleSpin(Player *p) {
    if (p->state_step == 0) {
        RiderMotionStart(p, 4);
        p->state_step++;
        p->flags |= OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
    }
    RiderMotionOnce(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    if (p->flags & SWITCHED) {
        p->trick_yaw = Sine(p->state_timer) * -(2 * TURN) / ONE;
    } else {
        p->trick_yaw = Sine(p->state_timer) * (2 * TURN) / ONE;
    }
    p->state_timer += 0x16;
    if (p->state_timer > QUARTER) {
        p->state_timer = QUARTER;
    }
    p->flags |= OWN_TURNING;
    if (p->state_timer < NEARLY_ROUND) {
        p->flags |= BUSY;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(SecondGlintsInit, 5, 2, p->number);
        }
    }
}
