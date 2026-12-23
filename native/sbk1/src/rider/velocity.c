/* A rider's speed over the snow: its limits, the push and friction along and
 * across the board, and the way it takes him in a tick. */
#include "sbk.h"

#define ONE 0x1000                /* 1.0 in 4.12 */
#define PUSH_LIMIT 0x30000
#define RISE 0x1000               /* speed upward he may have over the slope's */

/*
 * WHAT IT DOES: Shortens a speed's x and z together when they are longer than the limit.
 * Entry: the speed, the limit. Exit: the speed.
 */
static void SpeedHold(Vec3i *move, s32 limit) {
    s32 speed;

    speed = SquareRoot((s64)move->x * move->x + (s64)move->z * move->z);
    if (limit < speed) {
        move->x = (s64)move->x * limit / speed;
        move->z = (s64)move->z * limit / speed;
    }
}

/*
 * @routine 8008B508 RiderLimitSpeed
 * WHAT IT DOES: Holds a speed to the rider's top speed.
 * HOW: Shortens x and z together when they are longer than speed_limit; y is left.
 * Entry: the speed, the rider. Exit: the speed, shortened.
 */
void RiderLimitSpeed(Vec3i *move, Player *p) {
    SpeedHold(move, p->speed_limit);
}

/*
 * @routine 8008B60C RiderLimitSpeedHalf
 * WHAT IT DOES: Holds a speed to half the rider's top speed.
 * HOW: As RiderLimitSpeed, with speed_limit halved.
 * Entry: the speed, the rider. Exit: the speed, shortened.
 */
void RiderLimitSpeedHalf(Vec3i *move, Player *p) {
    SpeedHold(move, p->speed_limit / 2);
}

/*
 * WHAT IT DOES: Moves a rider on by his speed for a tick, after gravity was taken off it.
 * HOW: At 60 ticks what half ticks would miss of the console's fall is made up for, and
 *   last_pos goes with it, so that it does not come back as speed.
 * Entry: the rider; pull, what gravity takes off speed.y in a 30th of a second, 0 on
 *   the ground, which gives him his height. Exit: his place.
 */
void RiderMove(Player *p, s32 pull) {
    s32 rest;

    rest = TickRest(-pull);
    p->pos.x += TickStep(p->speed.x);
    p->pos.y += TickStep(p->speed.y) + rest;
    p->pos.z += TickStep(p->speed.z);
    p->last_pos.y += rest;
}

/*
 * WHAT IT DOES: Moves a rider on by his speed on the snow, for a tick.
 * HOW: Over the height his legs hold him at he falls freely, and does so as in RiderMove;
 *   under it the snow and his legs give him his height.
 * Entry: the rider. Exit: his place.
 */
void RiderMoveOnSnow(Player *p) {
    RiderMove(p, p->height_over_board > p->stance_height ? p->gravity : 0);
}

/*
 * WHAT IT DOES: A tick of flying: gravity, the top speed, and the way he comes.
 * Entry: the rider. Exit: his speed and place; rise_limit keeps the speed upwards.
 */
void RiderFly(Player *p) {
    p->speed.y -= TickStep(p->air_gravity);
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->fell = 1;
    RiderMove(p, p->air_gravity);
}

/*
 * WHAT IT DOES: Tells how much of a rider's speed.y a tick at 60 turns into speed down the
 *   slope.
 * HOW: In each frame the console turns all of what he sinks into the snow into speed along
 *   it, and leaves speed.y as it is. What he had against the slope before this tick, sinking
 *   or rising, is counted twice as often at 60, so it counts half; what gravity added in
 *   this tick counts whole, and three quarters when he was sinking already, which makes two
 *   ticks come out as one frame. All counts in the first tick after a flight, so that the
 *   whole fall gives as much as the console's; without a flight, when the snow has just
 *   stopped him at the bottom.
 * Entry: the rider, the turn into the board's directions on the slope, his speed over the
 *   ground with the board turned ahead. Exit: speed.y as it is to be taken.
 */
static s32 SinkingOfTick(Player *p, Xform *slope, Vec3i *move) {
    Vec3i along;
    Vec3i before;
    s32 fresh;
    s32 spared;

    before = *move;
    before.y += TickStep(p->gravity);
    TurnPoint(slope, &before, &along);
    spared = along.y;
    TurnPoint(slope, move, &along);
    fresh = along.y - spared;
    if (spared >= 0) {
        p->fell = 0;
    } else if (p->fell == 1) {
        p->fell = 2;
        return move->y;
    } else if (p->fell == 0 && p->height_over_board <= LEGS_LIFT(p)) {
        return move->y;
    }
    if (spared <= fresh / 2) {
        spared = spared / 2 + fresh / 4;
    } else {
        spared /= 2;
    }
    if (along.y - spared >= 0) {
        return move->y;
    }
    return move->y - (s64)spared * ONE / slope->m[1][1];
}

/*
 * WHAT IT DOES: The work of RiderPushAndFriction and RiderPushToSpring.
 * Entry: as they; whole, 1 for all of a console's frame, 0 for a tick at 60. Exit: as they.
 */
static void PushAndFriction(Player *p, s32 push, s32 boost, s32 across, s32 ahead, s32 back, s32 whole) {
    Xform slope;
    Xform back_turn;
    Vec3i move;
    Vec3i along;
    Vec3i rounded;            /* the speed turned there and back, no more */
    s32 lost_x;               /* half of what that loses */
    s32 lost_z;
    s32 friction;
    s32 half;
    s32 limit;
    s32 rise;
    s32 sin;
    s32 cos;

    sin = Sine(-p->heading);
    cos = Cosine(-p->heading);
    move.x = ((s64)p->speed.x * cos + (s64)p->speed.z * sin) / ONE;
    move.z = ((s64)p->speed.x * -sin + (s64)p->speed.z * cos) / ONE;
    move.y = p->speed.y;
    TurnXZ(&slope, -p->slope_pitch, -p->slope_roll);
    if (!whole) {
        move.y = SinkingOfTick(p, &slope, &move);
    }
    TurnPoint(&slope, &move, &along);
    if (!whole) {
        TurnZX(&back_turn, p->slope_pitch, p->slope_roll);
        TurnPoint(&back_turn, &along, &rounded);
        lost_x = (p->speed.x - ((s64)rounded.x * cos - (s64)rounded.z * sin) / ONE) / 2;
        lost_z = (p->speed.z - ((s64)rounded.x * sin + (s64)rounded.z * cos) / ONE) / 2;
    }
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
    limit = half ? p->speed_limit / 2 : p->speed_limit;
    if (!whole) {
        limit -= friction - TickStep(friction);
        if (limit < 0) {
            limit = 0;
        }
        friction = TickStep(friction);
        across = TickStep(across);
    }
    SpeedHold(&along, limit);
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
    p->rise_limit = move.y + RISE;
    if (!whole && along.y > 0) {
        rise = (s64)along.y * slope.m[1][1] / ONE;
        p->rise_limit += (rise > RISE - TickStep(RISE) ? rise - (RISE - TickStep(RISE)) : 0) - rise;
    }
    move.y += p->speed.y - move.y;
    sin = Sine(p->heading);
    cos = Cosine(p->heading);
    p->speed.x = ((s64)move.x * cos + (s64)move.z * sin) / ONE;
    p->speed.z = ((s64)move.x * -sin + (s64)move.z * cos) / ONE;
    if (!whole && (along.x != 0 || along.z != 0)) {
        p->speed.x += lost_x;
        p->speed.z += lost_z;
    }
    p->speed.y = move.y;
}

/*
 * @routine 8008B73C RiderPushAndFriction
 * WHAT IT DOES: A tick of push and friction on a rider's speed.
 * HOW: Turns the speed into the board's own directions, on the slope it stands
 *   on. Adds the push (up to PUSH_LIMIT) and the boost along the board, stops
 *   sinking, holds the speed to its limit, then takes the friction off, along
 *   the board and across it. A board that slides tail first with a friction of
 *   its own is held to half speed. Turns the speed back at the end. The height
 *   comes back as the speed it had: the sum adds and takes off the same value.
 *   At top speed the console rides at the limit less a frame's friction. A half tick takes
 *   half of it off, so there the limit is lower by the other half.
 *   The turns lose about a 4096th of the speed to rounding each time: half of that is given
 *   back at 60, but not to one whom the friction has stopped: he would never come to rest, and
 *   past the goal he would wait for that for ever.
 *   He may come out faster than the slope rises by RISE, or by RISE a frame more than he does.
 * Entry: the rider; push and boost, as much as this tick adds: a thrust that comes once
 *   whole, one that goes on through TickStep; friction across, going ahead and
 *   going back, for a 30th of a second. Exit: speed, speed_along and speed_across the same along and
 *   across the board, rise_limit the ground's rise.
 */
void RiderPushAndFriction(Player *p, s32 push, s32 boost, s32 across, s32 ahead, s32 back) {
    PushAndFriction(p, push, boost, across, ahead, back, tick_hz == 30);
}

/*
 * WHAT IT DOES: Push and friction as a rider springs off, for the whole of a console's
 *   frame, which the spring is.
 * Entry: as RiderPushAndFriction. Exit: the same.
 */
void RiderPushToSpring(Player *p, s32 push, s32 boost, s32 across, s32 ahead, s32 back) {
    PushAndFriction(p, push, boost, across, ahead, back, 1);
}

/*
 * @routine 8008BB20 RiderPushAndFrictionPlain
 * WHAT IT DOES: A tick of push and friction without a boost.
 * HOW: RiderPushAndFriction with a boost of 0.
 * Entry: the rider, push, friction across, friction ahead, friction back.
 * Exit: as RiderPushAndFriction.
 */
void RiderPushAndFrictionPlain(Player *p, s32 push, s32 across, s32 ahead, s32 back) {
    RiderPushAndFriction(p, push, 0, across, ahead, back);
}
