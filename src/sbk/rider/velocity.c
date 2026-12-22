/* A rider's speed over the snow: its limits, and the push and friction along
 * and across the board. */
#include "sbk.h"

#define ONE 0x1000                /* 1.0 in 4.12 */
#define PUSH_LIMIT 0x30000

void TurnXZ(Xform *m, s16 x, s16 z);
void TurnZX(Xform *m, s16 x, s16 z);
void TurnPoint(Xform *m, Vec3i *in, Vec3i *out);
s32 Sine(s16 angle);
s32 Cosine(s16 angle);
s32 SquareRoot(s64 square);

/*
 * @routine 8008B508 RiderLimitSpeed
 * WHAT IT DOES: Holds a speed to the rider's top speed.
 * HOW: Shortens x and z together when they are longer than speed_limit; y is left.
 * Entry: the speed, the rider. Exit: the speed, shortened.
 */
void RiderLimitSpeed(Vec3i *move, Player *p) {
    s32 speed;

    speed = SquareRoot((s64)move->x * move->x + (s64)move->z * move->z);
    if (p->speed_limit < speed) {
        move->x = (s64)move->x * p->speed_limit / speed;
        move->z = (s64)move->z * p->speed_limit / speed;
    }
}

/*
 * @routine 8008B60C RiderLimitSpeedHalf
 * WHAT IT DOES: Holds a speed to half the rider's top speed.
 * HOW: As RiderLimitSpeed, with speed_limit halved.
 * Entry: the speed, the rider. Exit: the speed, shortened.
 */
void RiderLimitSpeedHalf(Vec3i *move, Player *p) {
    s32 speed;

    speed = SquareRoot((s64)move->x * move->x + (s64)move->z * move->z);
    if (p->speed_limit / 2 < speed) {
        move->x = (s64)move->x * (p->speed_limit / 2) / speed;
        move->z = (s64)move->z * (p->speed_limit / 2) / speed;
    }
}

/*
 * @routine 8008B73C RiderPushAndFriction
 * WHAT IT DOES: One frame of push and friction on a rider's speed.
 * HOW: Turns the speed into the board's own directions, on the slope it stands
 *   on. Adds the push (up to PUSH_LIMIT) and the boost along the board, stops
 *   sinking, holds the speed to its limit, then takes the friction off, along
 *   the board and across it. A board that slides tail first with a friction of
 *   its own is held to half speed. Turns the speed back at the end. The height
 *   comes back as the speed it had: the sum adds and takes off the same value.
 * Entry: the rider, push, boost, friction across, friction going ahead, friction
 *   going back. Exit: speed, speed_along and speed_across the same along and
 *   across the board, rise_limit the ground's rise.
 */
void RiderPushAndFriction(Player *p, s32 push, s32 boost, s32 across, s32 ahead, s32 back) {
    Xform unused;
    Xform slope;
    Vec3i move;
    Vec3i along;
    s32 friction;
    s32 half;
    s32 sin;
    s32 cos;
    s32 unused_words[4];

    sin = Sine(-p->heading);
    cos = Cosine(-p->heading);
    move.x = ((s64)p->speed.x * cos + (s64)p->speed.z * sin) / ONE;
    move.z = ((s64)p->speed.x * -sin + (s64)p->speed.z * cos) / ONE;
    move.y = p->speed.y;
    TurnXZ(&slope, -p->slope_pitch, -p->slope_roll);
    TurnPoint(&slope, &move, &along);
    if (push > 0) {
        if (along.z < PUSH_LIMIT) {
            along.z += push;
        }
    } else {
        if (along.z > -PUSH_LIMIT) {
            along.z += push;
        }
    }
    along.z += boost;
    half = 0;
    if (along.y < 0) {
        along.y = 0;
    }
    if (along.z < 0) {
        friction = ahead;
    } else {
        friction = back;
        if (ahead != friction) {
            half = 1;
        }
    }
    if (half) {
        RiderLimitSpeedHalf(&along, p);
    } else {
        RiderLimitSpeed(&along, p);
    }
    if (along.z >= 0) {
        if (along.z > friction) {
            along.z -= friction;
        } else {
            along.z = 0;
        }
    } else {
        if (along.z < -friction) {
            along.z += friction;
        } else {
            along.z = 0;
        }
    }
    if (along.x >= 0) {
        if (along.x > across) {
            along.x -= across;
        } else {
            along.x = 0;
        }
    } else {
        if (along.x < -across) {
            along.x += across;
        } else {
            along.x = 0;
        }
    }
    p->speed_across = along.x;
    p->speed_along = along.z;
    TurnZX(&slope, p->slope_pitch, p->slope_roll);
    TurnPoint(&slope, &along, &move);
    p->rise_limit = move.y + 0x1000;
    move.y += p->speed.y - move.y;
    sin = Sine(p->heading);
    cos = Cosine(p->heading);
    p->speed.x = ((s64)move.x * cos + (s64)move.z * sin) / ONE;
    p->speed.z = ((s64)move.x * -sin + (s64)move.z * cos) / ONE;
    p->speed.y = move.y;
}

/*
 * @routine 8008BB20 RiderPushAndFrictionPlain
 * WHAT IT DOES: One frame of push and friction without a boost.
 * HOW: RiderPushAndFriction with a boost of 0.
 * Entry: the rider, push, friction across, friction ahead, friction back.
 * Exit: as RiderPushAndFriction.
 */
void RiderPushAndFrictionPlain(Player *p, s32 push, s32 across, s32 ahead, s32 back) {
    RiderPushAndFriction(p, push, 0, across, ahead, back);
}
