/* ride.h: what the files of src/rider share about a rider beside his record: the bits of
 * his flags, the names of his states, and how a step's changes are shared out over its
 * ticks (build-notes/rider.md). */
#ifndef RIDE_H
#define RIDE_H
#include "sbk2.h"

/* Player.rider_flags */
enum {
    AIRBORNE = 0x1,
    BACKWARDS = 0x2,            /* rides with the other end of the board ahead */
    MIRROR_ON = 0x4,            /* and his bones already do */
    MODELS_MIRRORED = 0x8,
    AT_WALL = 0x10,             /* the course has pushed him: half the top speed */
    NEAR_WALLS = 0x20,          /* the walls let him come closer for a while */
    ON_SLOPE = 0x40,            /* he is to lean as the ground does, once */
    NOT_PUSHED = 0x80,          /* others and things do not push him away */
    KEPT_IN_CELL = 0x100,       /* neither walls nor another cell of the ground */
    KEPT_IN_PLACE = 0x200,      /* and he is not laid on the ground */
    ON_LIFT = NOT_PUSHED | KEPT_IN_CELL,
    TUMBLES = 0x800,            /* his body is turned by Player.flip */
    IN_TRICK = 0x1000,          /* to land now is to fall */
    NO_SPRAY = 0x2000,
    IN_FLIP = 0x4000,
    IN_GRAB = 0x8000,
    WAS_AIRBORNE = 0x10000,     /* before he moved */
    ON_WALL = 0x20000,          /* on a slab, which gives slab_pitch and slab_turn */
    STRIKES = 0x40000,          /* a boss whose arms throw riders */
    AT_GOAL = 0x80000,
    KNOCKED_OUT = 0x100000,     /* a boss that is beaten */
    STRETCHED = 0x800000,       /* drawn by stretch_width and stretch_height */
    FAR_BEHIND = 0x1000000
};

/* Player.hurt_flags: what he is just going through */
enum {
    HURT_DOWN = 0x1, HURT_SLIDING = 0x2, HURT_NO_BALANCE = 0x4, HURT_IS_OFF_COURSE = 0x8, HURT_FLAT = 0x10,
    HURT_ON_PARACHUTE = 0x20, HURT_IS_HELD = 0x40, HURT_IS_WRAPPED = 0x80, HURT_PUSHED = 0x100, HURT_BLOWN = 0x200,
    HURT_CARRIED = 0x400
};

/* Player.shell_touched: what the one who holds or carries him tells him */
enum { SHELL_BROKEN = 0x1, CARRY_AT_TOP = 0x2, CARRY_LETS_GO = 0x4, CARRY_FADE = 0x8 };

/* Player.rider_state */
enum { STATE_START = 0, STATE_RIDE = 1, STATE_HURT = 2, STATE_LIFT = 3 };

/* Player.rider_state_kind while he rides */
enum {
    RIDE_ON_SNOW = 0, RIDE_IN_AIR = 1, RIDE_TURN_ROUND = 2, RIDE_LAND = 3, RIDE_JUMP = 4, RIDE_AT_START = 5,
    RIDE_ON_WALL = 6, RIDE_PAST_GOAL = 7
};

/* Player.hit_kind: the blows; a greater one takes the place of a lesser */
enum {
    BLOW_NONE = 0, BLOW_SHOVED = 1, BLOW_SHOVED_BACK = 2, BLOW_THROWN = 3, BLOW_THROWN_FAR = 4, BLOW_KNOCKED_OVER = 0x31,
    BLOW_FALL = 0x32, BLOW_SLIDE = 0x33, BLOW_PARACHUTE = 0x34, BLOW_HELD = 0x35, BLOW_CARRIED_UP = 0x36, BLOW_WRAPPED = 0x3C,
    BLOW_BLOWN_AWAY = 0x3D, BLOW_FLATTENED = 0x3E, BLOW_LOST_BALANCE = 0x50, BLOW_OFF_COURSE = 0x64
};

/* Player.buttons_held, buttons_pressed */
enum { BUTTON_A = 0x8000, BUTTON_B = 0x4000, BUTTON_UP = 0x8, BUTTON_DOWN = 0x4, BUTTON_LEFT = 0x2, BUTTON_RIGHT = 0x1 };
enum { STICK_FULL = 7 };

/* directions */
enum { FULL_TURN = 0x2000, HALF_TURN = 0x1000, TURN_MASK = 0x1FFF };

enum { NEW_POSE = -1 };         /* Player.pose: the next motion starts anew, even if it is the same */
enum { FALL = 0x6000 };         /* the pull on one who does not ride freely */

/* ---- a step in ticks ------------------------------------------------------------- */

/* This tick's part of a way that goes at most so far down or up in a step. What is
 * left within the limit is gone at once, so a step ends where the console's did. */
static inline s32 StepToward(s32 left, s32 down, s32 up) {
    down = TickPart(down);
    up = TickPart(up);
    if (left > up) {
        left = up;
    }
    if (left < -down) {
        left = -down;
    }
    return left;
}

/* What a speed loses in this tick when a step takes speed >> shift from it. */
static inline s32 StepLoss(s32 speed, s32 shift) {
    return tick_rate == 1 ? speed >> shift : TickEase(speed, 1 << shift);
}

/* What is left of a speed of which a step takes one half. */
static inline s32 StepHalve(s32 speed) {
    return tick_rate == 1 ? speed / 2 : speed - TickEase(speed, 2);
}

/* The speed with which he goes in this tick so far that a step goes half the way that is left. */
static inline s32 StepHalfWay(s32 left) {
    return tick_rate == 1 ? left - (left >> 1) : TickEase(left, 2) * tick_rate;
}

/* A pull is added to the speed in each tick before moving, so that two ticks fall a quarter
 * of it less than one step did. Who throws somebody up takes that from the first speed:
 * then the flight is the console's at the end of each step. */
static inline s32 FallLead(s32 pull) {
    return tick_rate == 1 ? 0 : pull / 4;
}

/* The speeds of a flight through the air: a part of the way on is lost, the way up falls. */
static inline void StepFly(Player *p, s32 shift, s32 pull) {
    p->speed.x -= StepLoss(p->speed.x, shift);
    p->speed.z -= StepLoss(p->speed.z, shift);
    p->speed.y -= TickPart(pull);
}

/* This tick's part of a turn to a direction, at most so far in a step. */
static inline s32 StepTurnTo(s32 to, u16 from, s32 most) {
    s32 turn;

    turn = (to - from) & TURN_MASK;
    if (turn > HALF_TURN) {
        turn -= FULL_TURN;
    }
    return StepToward(turn, most, most);
}

/* An angle as it is kept, 0 to 0x1FFF or beyond, as -0xFFF to 0x1000. */
static inline s16 TurnShort(s16 angle) {
    angle &= TURN_MASK;
    if (angle > HALF_TURN) {
        angle -= FULL_TURN;
    }
    return angle;
}

#endif
