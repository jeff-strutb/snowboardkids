/* The hurt rider: what each kind of blow does to him, one routine for each, from
 * the first step till he is on his board again. */
#include "ride.h"

/* rider_state_kind while a rider is hurt */
enum {
    HURT_SHOVED = 0, HURT_SHOVED_BACK = 1, HURT_THROWN = 2, HURT_LYING = 3, HURT_GETS_UP = 4, HURT_SLIDES = 5, HURT_LOST_BALANCE = 6,
    HURT_THROWN_FAR = 7, HURT_LYING_LONG = 8, HURT_OFF_COURSE = 9, HURT_OFF_COURSE_LIES = 0xA, HURT_PUT_BACK = 0xB, HURT_SET_DOWN = 0xC,
    HURT_GETS_UP_LATE = 0xD, HURT_PARACHUTE = 0xE, HURT_HELD = 0xF, HURT_DROPS = 0x10, HURT_WRAPPED = 0x11, HURT_SLIDES_ON = 0x12,
    HURT_BLOWN_AWAY = 0x13, HURT_BLOWN_SLIDES = 0x14, HURT_CARRIED_UP = 0x15, HURT_FLATTENED = 0x16
};

enum { GROUND_NO_FALL = 1 };      /* ground_kind: the kind of ground where a rider does not fall */
enum { FACE_HURT = 3 };
enum { BLOW_PULL = 0x9000, PARACHUTE_PULL = 0x8000, PARACHUTE_SINK = 0x800 };
enum { SQUASH_KEPT = 1, SQUASH_NEW = 2 };   /* rider_state_step of a flattened rider: a size began before, or in this step */

enum {
    ANIM_RIDE = 0, ANIM_SHOVED_BACK = 7, ANIM_SHOVED = 8, ANIM_THROWN = 9, ANIM_LIES = 0xA, ANIM_GETS_UP = 0xB, ANIM_SLIDES = 0xC,
    ANIM_THROWN_FAR = 0xE, ANIM_LIES_LONG = 0xF, ANIM_GETS_UP_LATE = 0x10, ANIM_CALLS = 0x11, ANIM_WAITS = 0x12
};
enum { SOUND_BLOW = 0xD, SOUND_FALL = 0x25, SOUND_FLATTENED = 0x34 };

/* a flattened rider's size, and for how many steps */
typedef struct Squash {
    s16 time;
    u16 size;
} Squash;

extern s32 (*hurt_parts[])(Player *);
extern Vec3i slide_least;           /* the slowest slide, along the board */
extern Vec3i put_back_place;        /* where on a piece of the course a rider is put back */
extern Squash flat_sizes[];

/* The stars of a blow and its sound; way is where they are shown from him. */
static void BlowShow(Player *p, s16 way, s32 height) {
    Vec3i stars;
    Race *race;

    race = SceneMemory();
    PointTurnY(&race->spots[SPOT_STARS], way, &stars);
    stars.x += p->place.x;
    stars.z += p->place.z;
    stars.y = p->place.y + height;
    SoundAt(&p->place, SOUND_BLOW);
    ShotEndPuffMake(&stars);
}

/* The air's share of the way on. */
static void AirDrag(Player *p, s32 shift) {
    p->speed.x -= StepLoss(p->speed.x, shift);
    p->speed.z -= StepLoss(p->speed.z, shift);
}

/* Turns him back to the way the course goes. */
static void TurnToCourse(Player *p) {
    p->turn += StepTurnTo(CourseWayAt(p), p->turn, 0x100);
}

/* Turns him the way he slides. */
static void TurnToSlide(Player *p) {
    p->turn = DirectionOfLine(-p->speed.x, -p->speed.z);
    if (p->rider_flags & BACKWARDS) {
        p->turn += HALF_TURN;
    }
}

/* Counts a step of a time that his struggling shortens. */
static void StruggleCount(Player *p) {
    p->state_wait -= RiderStruggle(p);
    if (p->state_wait < 0) {
        p->state_wait = 0;
    }
}

/* The body and the speed of one who lies: on the ground he is braked hard, with a sound and a splash each time he comes down;
 * in the air his time starts again. */
static void LieMove(Player *p) {
    p->speed.y -= TickPart(FALL);
    if (p->rider_flags & AIRBORNE) {
        if (TickWhole()) {
            p->pose = NEW_POSE;
        }
        p->state_wait = 10;
        p->rider_state_part = 0;
        AirDrag(p, 5);
    } else {
        if (p->rider_state_part == 0 && TickWhole()) {
            p->rider_state_part++;
            RumbleStart(p, 0);
            SoundAt(&p->place, SOUND_FALL);
            RiderRingMakeGround(p, p->ground_tint & 0xF);
        }
        BoardFriction(p, 0x8000, 0x8000, 0x8000);
    }
    BodyStraighten(p);
    RiderMove(p);
}

/* The brake of a slide, a light one. Some slides throw up snow. */
static void SlideBrake(Player *p, s32 snow) {
    if (p->rider_flags & AIRBORNE) {
        AirDrag(p, 5);
    } else {
        BoardFriction(p, 0x100, 0x100, 0x100);
        if (snow && TickWhole()) {
            RiderPuffMakeGround(p, p->ground_tint & 0xF);
        }
    }
}

/*
 * @routine 820B468C HurtRun
 * WHAT IT DOES: Runs a hurt rider.
 * HOW: Each kind of blow, and each stage after it, has its routine.
 * Entry: the rider. Exit: true when the new step is to run in this step too.
 */
s32 HurtRun(Player *p) {
    return hurt_parts[p->rider_state_kind](p);
}

/*
 * @routine 820B46BC HurtByTrick
 * WHAT IT DOES: Makes a rider fall that has landed in the middle of a trick.
 * HOW: Puts it straight into the slide that a blow would lead to, with a cry, and ends the trick.
 * Entry: the rider. Exit: nothing.
 */
void HurtByTrick(Player *p) {
    p->rider_state = STATE_HURT;
    p->rider_state_kind = HURT_SLIDES;
    p->rider_state_step = 0;
    p->rider_state_part = 0;
    p->helper_time = 0;
    p->long_helper_time = 0;
    p->unseen_time = 0;
    p->rider_flags &= ~(IN_TRICK | IN_FLIP | IN_GRAB);
    VoiceOneOfTwo(p);
}

/*
 * @routine 820B470C HurtShoved
 * WHAT IT DOES: Shoves a rider.
 * HOW: The first step takes the speed of the blow, with stars where it came from. Then the rider slows down fast while it turns back to the
 *   way the course goes. When the motion is over it rides on with half its speed limit.
 * Entry: the rider. Exit: 0.
 */
s32 HurtShoved(Player *p) {
    if (TickWhole() && p->rider_state_step == 0) {
        p->pose = NEW_POSE;
        p->hurt_flags = 0;
        p->speed.x = p->asked_push.x;
        p->speed.z = p->asked_push.z;
        p->rider_state_step++;
        BlowShow(p, DirectionOfLine(-p->asked_push.x, -p->asked_push.z), 0x100000);
    }
    TurnToCourse(p);
    StepFly(p, 4, FALL);
    BodyStraightenInAir(p);
    RiderMove(p);
    if (RiderMoveOnce(p, ANIM_SHOVED)) {
        p->top_speed /= 2;
        RiderRideOn(p);
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B48AC HurtShovedBack
 * WHAT IT DOES: Shoves a rider the other way.
 * HOW: As HurtShoved, with its own motion.
 * Entry: the rider. Exit: 0.
 */
s32 HurtShovedBack(Player *p) {
    if (TickWhole() && p->rider_state_step == 0) {
        p->pose = NEW_POSE;
        p->hurt_flags = 0;
        p->speed.x = p->asked_push.x;
        p->speed.z = p->asked_push.z;
        p->rider_state_step++;
        BlowShow(p, DirectionOfLine(-p->asked_push.x, -p->asked_push.z), 0x100000);
    }
    TurnToCourse(p);
    StepFly(p, 4, FALL);
    BodyStraightenInAir(p);
    RiderMove(p);
    if (RiderMoveOnce(p, ANIM_SHOVED_BACK)) {
        p->top_speed /= 2;
        RiderRideOn(p);
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B4A4C HurtThrown
 * WHAT IT DOES: Throws a rider through the air.
 * HOW: It keeps most of its speed and falls. On the ground again after the motion it lies there.
 * Entry: the rider. Exit: 0.
 */
s32 HurtThrown(Player *p) {
    p->hurt_flags = HURT_DOWN;
    p->rider_flags |= NEAR_WALLS;
    StepFly(p, 6, FALL);
    BodyStraighten(p);
    RiderMove(p);
    if (RiderMoveOnce(p, ANIM_THROWN) && !(p->rider_flags & AIRBORNE)) {
        RiderSetPart(p, HURT_LYING);
    }
    p->rider_flags |= WAS_AIRBORNE;
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B4B08 HurtLie
 * WHAT IT DOES: Lets a thrown rider lie.
 * HOW: It hits the ground with a sound and a splash, once more each time it has left it, and is braked hard. After its steps, and slow
 *   enough, it gets up.
 * Entry: the rider. Exit: 0.
 */
s32 HurtLie(Player *p) {
    if (p->rider_state_step == 0) {
        p->state_wait = 20;
        p->rider_state_step++;
    }
    p->hurt_flags = HURT_DOWN;
    p->rider_flags |= NEAR_WALLS | ON_SLOPE;
    LieMove(p);
    if (RiderMoveOnce(p, ANIM_LIES) && !(p->rider_flags & AIRBORNE)) {
        if (p->state_wait == 0) {
            if (SquareRootLong((s64)p->speed.x * p->speed.x + (s64)p->speed.z * p->speed.z) < 0x20000) {
                p->hurt_flags = 0;
                RiderSetPart(p, HURT_GETS_UP);
            }
        } else {
            p->state_wait--;
        }
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B4CB8 HurtGetUp
 * WHAT IT DOES: Lets a rider get up.
 * HOW: On the spot, turning back to the way the course goes. For fifteen steps it still lies as the ground does. After the motion it rides on.
 * Entry: the rider. Exit: 0.
 */
s32 HurtGetUp(Player *p) {
    if (p->rider_state_step == 0) {
        p->hurt_flags = 0;
        p->state_wait = 15;
        p->rider_state_step++;
        if (p->speed.y > 0) {
            p->speed.y = 0;
        }
    }
    if (p->state_wait != 0) {
        p->state_wait -= TickLast();
        p->rider_flags |= ON_SLOPE;
    }
    TurnToCourse(p);
    p->speed.x = 0;
    p->speed.z = 0;
    p->speed.y -= TickPart(FALL);
    BodyStraighten(p);
    RiderMove(p);
    if (RiderMoveOnce(p, ANIM_GETS_UP)) {
        RiderRideOn(p);
    }
    return 0;
}

/*
 * @routine 820B4DB8 HurtSlide
 * WHAT IT DOES: Slides a fallen rider down the course.
 * HOW: With little friction and the face the way it slides, and never quite to a stop. A moved stick or a pressed button shortens the thirty
 *   steps. Then it is thrown once more before it lies.
 * Entry: the rider. Exit: 0.
 */
s32 HurtSlide(Player *p) {
    if (p->rider_state_step == 0) {
        p->state_wait = 30;
        p->rider_state_step++;
    }
    p->hurt_flags = HURT_DOWN | HURT_SLIDING;
    p->rider_flags |= NEAR_WALLS | ON_SLOPE;
    p->speed.y -= TickPart(FALL);
    SlideBrake(p, 1);
    if (LengthOfLine(p->speed.x, p->speed.y, p->speed.z) < 0x10000) {
        if (p->rider_flags & BACKWARDS) {
            PointTurnY(&slide_least, p->turn + HALF_TURN, &p->speed);
        } else {
            PointTurnY(&slide_least, p->turn, &p->speed);
        }
    }
    TurnToSlide(p);
    BodyStraighten(p);
    RiderMove(p);
    RiderMoveRepeat(p, ANIM_SLIDES);
    if (TickLast()) {
        if (p->state_wait == 0) {
            RiderSetPart(p, HURT_THROWN);
        } else {
            StruggleCount(p);
        }
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B4F5C HurtLoseBalance
 * WHAT IT DOES: Lets a rider that has lost its balance slide until it falls.
 * HOW: After ten steps on the ground it slides as a fallen one; on one kind of ground it never falls. The count is meant to start at 0 in the
 *   first step, but the test is the wrong way round: what is left of the count from before is used, and the start is put off for good.
 * Entry: the rider. Exit: 0.
 */
s32 HurtLoseBalance(Player *p) {
    if (TickWhole() && p->rider_state_step != 0) {
        p->state_wait = 0;
        p->rider_state_step++;
    }
    p->hurt_flags = HURT_DOWN | HURT_SLIDING | HURT_NO_BALANCE;
    p->rider_flags |= NEAR_WALLS | ON_SLOPE;
    if (TickWhole() && p->speed.y > 0) {       /* once a step: on a rise the snow lifts him again in each tick */
        p->speed.y = 0;
    }
    p->speed.y -= TickPart(FALL);
    SlideBrake(p, 1);
    TurnToSlide(p);
    BodyStraighten(p);
    RiderMove(p);
    RiderMoveRepeat(p, ANIM_SLIDES);
    if (p->ground_kind == GROUND_NO_FALL) {
        p->state_wait = 0;
    } else if (TickLast() && !(p->rider_flags & AIRBORNE)) {
        p->state_wait++;
        if (p->state_wait > 10) {
            RiderSetPart(p, HURT_SLIDES);
        }
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B50C0 HurtThrownFar
 * WHAT IT DOES: Throws a rider far.
 * HOW: The blow gives the direction as well as the speed. Stars and a sound in the first step, then as HurtThrown, but it lies longer after it.
 * Entry: the rider. Exit: 0.
 */
s32 HurtThrownFar(Player *p) {
    if (TickWhole() && p->rider_state_step == 0) {
        p->rider_state_step++;
        p->turn = p->asked_way;
        PointTurnY(&p->asked_push, p->turn, &p->speed);
        if (p->rider_flags & BACKWARDS) {
            p->turn += HALF_TURN;
        }
        BlowShow(p, p->turn, 0x140000);
    }
    p->hurt_flags = HURT_DOWN;
    p->rider_flags |= NEAR_WALLS;
    StepFly(p, 6, FALL);
    BodyStraighten(p);
    RiderMove(p);
    if (RiderMoveOnce(p, ANIM_THROWN_FAR) && !(p->rider_flags & AIRBORNE)) {
        RiderSetPart(p, HURT_LYING_LONG);
    }
    p->rider_flags |= WAS_AIRBORNE;
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B5234 HurtLieLong
 * WHAT IT DOES: Lets a rider lie that was thrown far.
 * HOW: As HurtLie, but it gets up when its steps are over, however fast it still is.
 * Entry: the rider. Exit: 0.
 */
s32 HurtLieLong(Player *p) {
    if (p->rider_state_step == 0) {
        p->speed.y = 0;
        p->state_wait = 20;
        p->rider_state_step++;
    }
    p->hurt_flags = HURT_DOWN;
    p->rider_flags |= NEAR_WALLS | ON_SLOPE;
    LieMove(p);
    if (RiderMoveOnce(p, ANIM_LIES_LONG) && !(p->rider_flags & AIRBORNE)) {
        if (p->state_wait == 0) {
            p->hurt_flags = 0;
            RiderSetPart(p, HURT_GETS_UP_LATE);
        } else {
            p->state_wait--;
        }
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B5394 HurtOffCourse
 * WHAT IT DOES: Stops a rider that has left the course.
 * HOW: Half its speed goes in each step, and the friction is high. After the motion it lies.
 * Entry: the rider. Exit: 0.
 */
s32 HurtOffCourse(Player *p) {
    if (p->rider_state_step == 0) {
        p->rider_state_step++;
        SoundAt(&p->place, SOUND_BLOW);
    }
    p->hurt_flags = HURT_IS_OFF_COURSE;
    p->rider_flags |= NEAR_WALLS;
    if (TickWhole() && p->speed.y > 0) {       /* once a step: on a rise the snow lifts him again in each tick */
        p->speed.y = 0;
    }
    p->speed.x = StepHalve(p->speed.x);
    p->speed.z = StepHalve(p->speed.z);
    p->speed.y -= TickPart(FALL);
    BoardFriction(p, 0x8000, 0x8000, 0x8000);
    BodyStraighten(p);
    RiderMove(p);
    if (RiderMoveOnce(p, ANIM_THROWN_FAR)) {
        RiderSetPart(p, HURT_OFF_COURSE_LIES);
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B5478 HurtOffCourseLie
 * WHAT IT DOES: Lets a rider lie that has left the course.
 * HOW: Its steps begin when the motion is over; then it is put back.
 * Entry: the rider. Exit: 0.
 */
s32 HurtOffCourseLie(Player *p) {
    if (p->rider_state_step == 0) {
        p->speed.y = 0;
        p->state_wait = 20;
        p->rider_state_step++;
        if (!(p->rider_flags & AIRBORNE)) {
            SoundAt(&p->place, SOUND_FALL);
            RiderRingMakeGround(p, p->ground_tint & 0xF);
        }
    }
    p->hurt_flags = HURT_IS_OFF_COURSE;
    p->rider_flags |= NEAR_WALLS | ON_SLOPE;
    if (TickWhole() && p->speed.y > 0) {       /* once a step: on a rise the snow lifts him again in each tick */
        p->speed.y = 0;
    }
    p->speed.x = StepHalve(p->speed.x);
    p->speed.z = StepHalve(p->speed.z);
    p->speed.y -= TickPart(FALL);
    BoardFriction(p, 0x8000, 0x8000, 0x8000);
    BodyStraighten(p);
    RiderMove(p);
    if (RiderMoveOnce(p, ANIM_LIES_LONG) && !(p->rider_flags & AIRBORNE)) {
        if (p->state_wait == 0) {
            RiderSetPart(p, HURT_PUT_BACK);
        } else {
            p->state_wait--;
        }
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B55B4 HurtPutBack
 * WHAT IT DOES: Puts a rider back on the course.
 * HOW: First it calls for help. Its picture then goes dark for sixteen steps and comes back when the rider hangs above the middle of the
 *   piece of the course it was beside. Pieces where nobody may be put are passed over, one after the other.
 * Entry: the rider. Exit: 0.
 */
s32 HurtPutBack(Player *p) {
    Vec3i corner;
    Vec3i side;
    Vec3i off;
    Vec3i turned;
    u8 kind;
    u8 way;
    Race *race;
    s16 angle;

    p->hurt_flags = HURT_IS_OFF_COURSE;
    p->rider_flags |= NEAR_WALLS | ON_SLOPE;
    p->speed.x = 0;
    p->speed.z = 0;
    p->speed.y -= TickPart(FALL);
    BodyStraighten(p);
    RiderMove(p);
    if (p->rider_state_step == 0) {
        if (RiderMoveOnce(p, ANIM_CALLS)) {
            p->state_wait = 32;
            p->rider_state_step++;
            OverheadSignMake(p);
        }
    } else {
        RiderMoveRepeat(p, ANIM_WAITS);
        if (TickLast()) {
            p->state_wait--;
            if (p->state_wait == 16) {
                ViewFadeById(p->rider_number, 0xFF, 16);
            }
            if (p->state_wait == 0) {
                race = SceneMemory();
                angle = GroundCellEnds(&race->ground, p->ground_cell, &corner, &side);
                off.x = p->place.x - corner.x;
                off.y = p->place.y - corner.y;
                off.z = p->place.z - corner.z;
                PointTurnY(&off, -angle, &turned);
                turned.x = 0;
                PointTurnY(&turned, angle, &off);
                p->place.x = off.x + corner.x;
                p->place.z = off.z + corner.z;
                p->ground_cell = GroundCellFind(&race->ground, p->ground_cell, &p->place);
                GroundFloorKind(&race->ground, p->ground_cell, &p->place, &kind, &way);
                while (GroundKindGroup(kind) != 0) {
                    p->ground_cell = GroundCellNext(&race->ground, p->ground_cell);
                    angle = GroundCellEnds(&race->ground, p->ground_cell, &corner, &side);
                    PointTurnY(&put_back_place, angle, &off);
                    p->place.x = corner.x + off.x;
                    p->place.z = corner.z + off.z;
                    GroundFloorKind(&race->ground, p->ground_cell, &p->place, &kind, &way);
                }
                p->hurt_flags = HURT_IS_OFF_COURSE;
                p->rider_flags &= ~BACKWARDS;
                p->place.y = GroundFloorHeight(&race->ground, p->ground_cell, &p->place) + 0x600000;
                p->last_place = p->place;
                DrawCutRange(p, sizeof(Player));
                p->turn = angle + HALF_TURN;
                p->camera_reset = 1;
                p->pitch_angle = 0;
                p->board_tilt = 0;
                p->roll = 0;
                p->state_wait = 30;
                ViewFadeById(p->rider_number, 0, 16);
                RiderSetPart(p, HURT_SET_DOWN);
            }
        }
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B58B8 HurtSetDown
 * WHAT IT DOES: Sets a rider down that is put back on the course.
 * HOW: It sinks evenly for its steps, then rides on.
 * Entry: the rider. Exit: 1 when it rides on, else 0.
 */
s32 HurtSetDown(Player *p) {
    if (TickWhole()) {
        p->state_wait--;
        if (p->state_wait == 0) {
            p->hurt_flags = 0;
            RiderRideOn(p);
            return 1;
        }
    }
    p->hurt_flags = HURT_IS_OFF_COURSE;
    p->place.y -= TickPart(0x10000);
    BodyStraighten(p);
    RiderMoveRepeat(p, ANIM_RIDE);
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B5938 HurtGetUpLate
 * WHAT IT DOES: Lets a rider get up that was thrown far.
 * HOW: As HurtGetUp, with its own motion, which starts without a passage.
 * Entry: the rider. Exit: 0.
 */
s32 HurtGetUpLate(Player *p) {
    if (p->rider_state_step == 0) {
        p->hurt_flags = 0;
        p->state_wait = 15;
        p->rider_state_step++;
        if (p->speed.y > 0) {
            p->speed.y = 0;
        }
        p->pose = NEW_POSE;
    }
    if (p->state_wait != 0) {
        p->state_wait -= TickLast();
        p->rider_flags |= ON_SLOPE;
    }
    TurnToCourse(p);
    p->speed.x = 0;
    p->speed.z = 0;
    p->speed.y -= TickPart(FALL);
    BodyStraighten(p);
    RiderMove(p);
    if (RiderMoveOnce(p, ANIM_GETS_UP_LATE)) {
        RiderRideOn(p);
    }
    return 0;
}

/*
 * @routine 820B5A40 HurtParachute
 * WHAT IT DOES: Lets a rider float down on a parachute.
 * HOW: Up at first, and the parachute opens at the top. From there it sinks slowly, a little faster when its player moves the stick or presses
 *   something, and turns round and round. On the ground, after five steps, it gets up.
 * Entry: the rider. Exit: 0.
 */
s32 HurtParachute(Player *p) {
    if (TickWhole()) {
        if (p->rider_state_step == 0) {
            p->rider_state_step++;
            p->speed.y = 0xA0000 - FallLead(PARACHUTE_PULL);
            p->hurt_flags = HURT_ON_PARACHUTE;
            p->state_wait = 5;
            p->pose = NEW_POSE;
            p->rider_flags |= NEAR_WALLS;
            p->sinks = 0;
        }
        if (p->speed.y > 0) {
            if (p->sinks) {
                p->speed.y += FallLead(PARACHUTE_SINK) - FallLead(PARACHUTE_PULL);
                p->sinks = 0;
            }
        } else {
            if (!p->sinks) {
                p->speed.y += FallLead(PARACHUTE_PULL) - FallLead(PARACHUTE_SINK);
                p->sinks = 1;
            }
            if (p->rider_state_step == 1 && LyingModelMake(p) != NULL) {
                p->rider_state_step++;
            }
        }
    }
    if (!p->sinks) {
        p->speed.y -= TickPart(PARACHUTE_PULL);
    } else {
        p->speed.y -= TickPart(PARACHUTE_SINK);
        if (TickLast() && RiderStruggle(p) != 1) {
            p->speed.y += 0x100;
        }
    }
    AirDrag(p, 6);
    BodyStraightenInAir(p);
    p->turn += TickPart(0x40);
    RiderMoveFreely(p);
    RiderMoveOnce(p, ANIM_THROWN);
    if (TickLast()) {
        if (p->state_wait != 0) {
            p->state_wait--;
        }
        if (p->state_wait == 0 && !(p->rider_flags & AIRBORNE)) {
            RiderSetPart(p, HURT_GETS_UP);
        }
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B5B90 HurtHeld
 * WHAT IT DOES: Holds a rider fast on the spot.
 * HOW: Something is put round it. It drops out after thirty steps, sooner when its player moves the stick or presses something, and at once
 *   when what holds it has gone.
 * Entry: the rider. Exit: 0.
 */
s32 HurtHeld(Player *p) {
    if (TickWhole()) {
        if (p->rider_state_step == 0) {
            p->rider_state_step++;
            if (p->speed.y > 0) {
                p->speed.y = 0;
            }
            p->hurt_flags = HURT_IS_HELD;
            p->state_wait = 30;
            p->pose = NEW_POSE;
            p->rider_flags |= NEAR_WALLS;
            p->shell_touched &= ~SHELL_BROKEN;
            RiderMoveOnce(p, ANIM_THROWN_FAR);
        }
        if (p->rider_state_step == 1) {
            EnclosingModelMake(p);
            p->rider_state_step++;
        }
    }
    p->speed.x = 0;
    p->speed.z = 0;
    p->speed.y -= TickPart(FALL);
    BodyStraighten(p);
    RiderMoveFreely(p);
    if (TickLast()) {
        if (p->shell_touched & SHELL_BROKEN) {
            p->state_wait = 0;
        }
        if (p->state_wait == 0) {
            RumbleStart(p, 4);
            RiderSetPart(p, HURT_DROPS);
        } else {
            StruggleCount(p);
        }
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B5CB8 HurtDrop
 * WHAT IT DOES: Drops a rider that was held or carried up.
 * HOW: As HurtThrownFar after its first step, but the ground has no say in the speed.
 * Entry: the rider. Exit: 0.
 */
s32 HurtDrop(Player *p) {
    p->hurt_flags = HURT_DOWN;
    p->rider_flags |= NEAR_WALLS;
    StepFly(p, 6, FALL);
    BodyStraighten(p);
    RiderMoveFreely(p);
    if (RiderMoveOnce(p, ANIM_THROWN_FAR) && !(p->rider_flags & AIRBORNE)) {
        RiderSetPart(p, HURT_LYING_LONG);
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B5D68 HurtWrapped
 * WHAT IT DOES: Lets a rider go on with something wrapped round it.
 * HOW: It slides down the course as usual but cannot steer. It is free after 120 steps, sooner when its player moves the stick or presses something.
 * Entry: the rider. Exit: 0.
 */
s32 HurtWrapped(Player *p) {
    if (TickWhole()) {
        if (p->rider_state_step == 0) {
            p->state_wait = 120;
            p->rider_state_step++;
        }
        if (p->rider_state_step == 1 && HeldModelMake(p) != NULL) {
            p->rider_state_step++;
        }
    }
    p->hurt_flags = HURT_IS_WRAPPED;
    p->speed.y -= TickPart(p->gravity);
    BodyStraighten(p);
    if (p->rider_flags & AIRBORNE) {
        AirDrag(p, 7);
    } else {
        BoardFriction(p, 0x200, 0x200, p->friction_across);
    }
    RiderMove(p);
    RiderMoveOnce(p, ANIM_RIDE);
    if (TickLast()) {
        if (p->state_wait == 0) {
            p->hurt_flags = 0;
            RumbleStart(p, 4);
            RiderRideOn(p);
        } else {
            StruggleCount(p);
        }
    }
    return 0;
}

/*
 * @routine 820B5E90 HurtSlideOn
 * WHAT IT DOES: Slides a rider down the course that something has made fall.
 * HOW: As HurtSlide, without the snow it throws up, and it may come to a stop.
 * Entry: the rider. Exit: 0.
 */
s32 HurtSlideOn(Player *p) {
    if (p->rider_state_step == 0) {
        p->state_wait = 30;
        p->rider_state_step++;
    }
    p->hurt_flags = HURT_PUSHED | HURT_SLIDING;
    p->rider_flags |= NEAR_WALLS | ON_SLOPE;
    p->speed.y -= TickPart(FALL);
    SlideBrake(p, 0);
    TurnToSlide(p);
    BodyStraighten(p);
    RiderMove(p);
    RiderMoveRepeat(p, ANIM_SLIDES);
    if (TickLast()) {
        if (p->state_wait == 0) {
            RiderSetPart(p, HURT_THROWN);
        } else {
            StruggleCount(p);
        }
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B5FC4 HurtBlownAway
 * WHAT IT DOES: Blows a rider away.
 * HOW: The speed is the blow's, but no more than a limit, and high up. Bits of something fly off in about every second step. On the ground
 *   after the motion it slides on.
 * Entry: the rider. Exit: 0.
 */
s32 HurtBlownAway(Player *p) {
    s32 speed;

    if (p->rider_state_step == 0) {
        p->rider_state_step++;
        p->speed.x = p->asked_push.x;
        p->speed.z = p->asked_push.z;
        speed = SquareRootLong((s64)p->speed.x * p->speed.x + (s64)p->speed.z * p->speed.z);
        if (speed > 0x60000) {
            p->speed.x = (s64)p->speed.x * 0x60000 / speed;
            p->speed.z = (s64)p->speed.z * 0x60000 / speed;
        }
        p->speed.y = 0x90000 - FallLead(BLOW_PULL);
        p->pose = NEW_POSE;
    }
    p->hurt_flags = HURT_BLOWN;
    p->rider_flags |= NEAR_WALLS;
    StepFly(p, 6, BLOW_PULL);
    BodyStraighten(p);
    RiderMoveFreely(p);
    if (RiderMoveOnce(p, ANIM_THROWN) && !(p->rider_flags & AIRBORNE)) {
        RiderSetPart(p, HURT_BLOWN_SLIDES);
    }
    if (TickLast() && (RandomNext() & 1)) {
        RiderPuffMakeStar(p);
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B6194 HurtBlownSlide
 * WHAT IT DOES: Slides a rider down the course that was blown away.
 * HOW: As HurtSlideOn, and the bits still fly.
 * Entry: the rider. Exit: 0.
 */
s32 HurtBlownSlide(Player *p) {
    if (p->rider_state_step == 0) {
        p->state_wait = 30;
        p->rider_state_step++;
    }
    p->hurt_flags = HURT_BLOWN | HURT_SLIDING;
    p->rider_flags |= NEAR_WALLS | ON_SLOPE;
    p->speed.y -= TickPart(FALL);
    SlideBrake(p, 0);
    TurnToSlide(p);
    BodyStraighten(p);
    RiderMove(p);
    RiderMoveRepeat(p, ANIM_SLIDES);
    if (TickLast()) {
        if (p->state_wait == 0) {
            RiderSetPart(p, HURT_THROWN);
        } else {
            StruggleCount(p);
        }
    }
    if (TickLast() && (RandomNext() & 1)) {
        RiderPuffMakeStar(p);
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B62E4 HurtCarriedUp
 * WHAT IT DOES: Carries a rider up into the air.
 * HOW: Something takes hold of it, and it rises faster and faster, turning. Fast enough, it is let go and drops, and loses one of its two
 *   items: either one when it has both.
 * Entry: the rider. Exit: 0.
 */
s32 HurtCarriedUp(Player *p) {
    if (TickWhole()) {
        if (p->rider_state_step == 0) {
            p->rider_state_step++;
            p->state_wait = 0x8000;
            p->pose = NEW_POSE;
            RiderMoveOnce(p, ANIM_THROWN_FAR);
        }
        if (p->rider_state_step == 1 && WhirlingModelMake(p) != NULL) {
            p->rider_state_step++;
        }
    }
    p->hurt_flags = HURT_CARRIED;
    p->rider_flags |= NEAR_WALLS;
    p->speed.x = 0;
    p->speed.y = p->state_wait;
    p->speed.z = 0;
    if (TickLast()) {
        p->state_wait += 0x8000;
    }
    BodyStraightenInAir(p);
    p->turn += TickPart(0x200);
    RiderMoveFreely(p);
    if (TickLast() && p->state_wait >= 0x80000) {
        if (p->item != 0 && p->weapon != 0) {
            if (RandomNext() & 1) {
                if (DroppedItemMake(&p->place, p->ground_cell, &p->speed, 0, p->weapon)) {
                    p->weapon = 0;
                    p->weapon_shots = 0;
                }
            } else {
                if (DroppedItemMake(&p->place, p->ground_cell, &p->speed, 1, p->item)) {
                    p->item = 0;
                }
            }
        } else if (p->weapon != 0) {
            if (DroppedItemMake(&p->place, p->ground_cell, &p->speed, 0, p->weapon)) {
                p->weapon = 0;
                p->weapon_shots = 0;
            }
        } else if (p->item != 0) {
            if (DroppedItemMake(&p->place, p->ground_cell, &p->speed, 1, p->item)) {
                p->item = 0;
            }
        }
        RiderSetPart(p, HURT_DROPS);
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B6488 HurtFlattened
 * WHAT IT DOES: Flattens a rider.
 * HOW: A row of sizes, each with its steps, says how flat it is; a time of -1 ends it, and the rider gets up. Moving the stick or pressing
 *   something shortens each.
 * Entry: the rider. Exit: 0.
 */
s32 HurtFlattened(Player *p) {
    if (TickWhole()) {
        if (p->rider_state_step == 0) {
            p->rider_state_step = SQUASH_KEPT;
            p->state_wait = 0;
            p->speed.y = 0;
            p->pose = NEW_POSE;
            RiderMoveOnce(p, ANIM_GETS_UP);
            SoundAt(&p->place, SOUND_FLATTENED);
            if (!(p->rider_flags & AIRBORNE)) {
                RiderRingMakeGround(p, p->ground_tint & 0xF);
            }
        }
        if (p->state_wait == 0) {
            p->state_wait = flat_sizes[p->rider_state_part].time;
            p->squash_height = flat_sizes[p->rider_state_part].size;
            p->rider_state_part++;
            p->rider_state_step = SQUASH_NEW;
        }
    }
    p->hurt_flags = HURT_FLAT;
    p->rider_flags |= ON_SLOPE;
    p->speed.x = 0;
    p->speed.z = 0;
    p->speed.y -= TickPart(FALL);
    BodyStraighten(p);
    RiderMoveFreely(p);
    if (TickLast()) {
        if (p->rider_state_step == SQUASH_NEW) {
            p->rider_state_step = SQUASH_KEPT;
        } else {
            StruggleCount(p);
        }
        if (p->state_wait == -1) {
            p->hurt_flags = 0;
            RiderSetPart(p, HURT_GETS_UP);
        }
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}
