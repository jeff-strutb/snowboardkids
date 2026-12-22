/* The way to the lift at the end of a lap: the rider stops where the lift takes
 * it and turns to face it. */
#include "sbk2.h"

/* what lies ready for a race; only the pushes are used here */
typedef struct RaceData {
    /* 0x000 */ u8 pad000[0xB4];
    /* 0x0B4 */ Vec3i push[4];     /* what a boost adds to the speed in a frame */
    /* 0x0E4 */ Vec3i in_front;    /* from a rider to where the stars of a blow are shown */
    /* 0x0F0 */ u8 pad0F0[0xE4];
    /* 0x1D4 */ Vec3i ground_push[2]; /* as push, on the third kind of ground */
} RaceData;

typedef struct Ground { void *parts[5]; } Ground;

/* the memory of the race's scene */
typedef struct Race {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *players;
    /* 0x14 */ u8 pad14[0x18];
    /* 0x2C */ s32 pad2C;
    /* 0x30 */ Ground ground;
    /* 0x44 */ u8 *pad44;
    /* 0x48 */ RaceData *data;
    /* 0x4C */ u8 pad4C[0xE];
    /* 0x5A */ u8 targets_hit;
    /* 0x5B */ u8 pad5B;
    /* 0x5C */ u8 course;
    /* 0x5D */ u8 view_count;
    /* 0x5E */ u8 rider_count;
    /* 0x5F */ u8 pad5F[4];
    /* 0x63 */ u8 lift;            /* counts down while a rider keeps the lift */
    /* 0x64 */ u8 order[4];        /* the riders by place */
    /* 0x68 */ u8 pad68[0xC];
    /* 0x74 */ u8 last_lap;
    /* 0x75 */ u8 pad75;
    /* 0x76 */ u8 paused;
    /* 0x77 */ u8 pad77[2];
    /* 0x79 */ u8 waiting;         /* the start signal is not out yet */
    /* 0x7A */ u8 mode;
    /* 0x7B */ u8 over;
    /* 0x7C */ u8 pad7C;
    /* 0x7D */ u8 lost;
} Race;

enum {
    MODE_RACE = 0, MODE_BOSS_7 = 1, MODE_BOSS_3 = 2, MODE_BOSS_11 = 3, MODE_COINS = 4, MODE_SHOTS = 5,
    MODE_TRICKS = 6, MODE_VERSUS = 8, MODE_LESSON = 9, MODE_DEMO = 0xA, MODE_INTRO = 0xB
};

/* rider_flags */
#define AIRBORNE 0x1
#define BACKWARDS 0x2             /* rides with the other end of the board ahead */
#define HALF_SPEED 0x10
#define NEAR_WALLS 0x20           /* the walls let it come closer for a while */
#define ON_SLOPE 0x40             /* is tilted as the ground is in this frame */
#define ON_LIFT 0x180             /* does not touch the others, nor the course */
#define TUMBLES 0x800             /* the body is turned by a flip */
#define IN_TRICK 0x1000
#define IN_FLIP 0x4000
#define IN_GRAB 0x8000
#define WAS_AIRBORNE 0x10000
#define ON_WALL 0x20000
#define AT_GOAL 0x80000
#define SPECIAL_WON 0x100000
#define FAR_BEHIND 0x1000000

#define FULL_TURN 0x2000
#define HALF_TURN 0x1000
#define TURN_MASK 0x1FFF

enum { STATE_LIFT = 3 };          /* rider_state */
enum { ANIM_RIDE = 0, ANIM_CROUCH = 3, ANIM_TURN_ROUND = 6 };
enum { FALL = 0x6000 };

/* where a course's goal or lift is */
typedef struct Place {
    s32 x, z;
    u16 heading;
} Place;

extern s32 (*lift_parts[])(Player *);
extern s32 (*lift_steps[])(Player *);

Place *CourseFactsFind(s32 course);
void RiderMoveRepeat(Player *p, s32 motion);
s32 RiderMoveOnce(Player *p, s32 motion);
s16 GroundChainEnd(Ground *ground, Vec3i *at);
void RiderMove(Player *p);
void BodyStraighten(Player *p);

/*
 * @routine 820B65C8 LiftRun
 * WHAT IT DOES: Runs a rider that takes the lift.
 * HOW: Each part of it has its routine.
 * Entry: the rider. Exit: true when the new step is to run in this frame too.
 */
s32 LiftRun(Player *p) {
    return lift_parts[p->rider_state_kind](p);
}

/*
 * @routine 820B65F8 LiftTakeRider
 * WHAT IT DOES: Gives a rider over to the lift.
 * HOW: Sets the state for it and starts its parts over.
 * Entry: the rider. Exit: nothing.
 */
void LiftTakeRider(Player *p) {
    p->rider_state = STATE_LIFT;
    p->rider_state_kind = 0;
    p->rider_state_step = 0;
    p->rider_state_part = 0;
}

/*
 * @routine 820B6610 LiftApproachRun
 * WHAT IT DOES: Takes a rider to the place where the lift takes it.
 * HOW: Each step has its routine.
 * Entry: the rider. Exit: true when the new step is to run in this frame too.
 */
s32 LiftApproachRun(Player *p) {
    return lift_steps[p->rider_state_step](p);
}

/*
 * @routine 820B6640 LiftApproachBegin
 * WHAT IT DOES: Begins the way to the lift.
 * HOW: Ten frames; nothing touches the rider from now on. One that goes backwards turns round on its board meanwhile.
 * Entry: the rider. Exit: 1, go on at once.
 */
s32 LiftApproachBegin(Player *p) {
    p->state_wait = 10;
    p->rider_flags |= ON_LIFT;
    if (p->rider_flags & BACKWARDS) {
        p->rider_state_part = 1;
        p->rider_flags &= ~BACKWARDS;
    }
    p->rider_state_step++;
    return 1;
}

/*
 * @routine 820B6688 LiftApproach
 * WHAT IT DOES: Brings a rider to the lift.
 * HOW: A quarter of what is left of the way in each frame, and the turn shared out so that it is done with the last.
 * Entry: the rider. Exit: 0.
 */
s32 LiftApproach(Player *p) {
    Vec3i at;
    Race *race;
    Place *lift;
    s16 turn;

    race = SceneMemory();
    lift = CourseFactsFind(race->course);
    turn = lift->heading + GroundChainEnd(&race->ground, &at) + HALF_TURN;
    turn = (turn - p->turn) & TURN_MASK;
    if (turn > HALF_TURN) {
        turn -= FULL_TURN;
    }
    p->turn += turn / p->state_wait;
    p->speed_x = 0;
    p->speed_z = 0;
    p->speed_y -= FALL;
    p->place_x += (lift->x - p->place_x) >> 2;
    p->place_z += (lift->z - p->place_z) >> 2;
    RiderMove(p);
    BodyStraighten(p);
    p->state_wait--;
    if (p->rider_state_part != 0) {
        if (RiderMoveOnce(p, ANIM_TURN_ROUND)) {
            p->rider_state_part = 0;
        }
    } else {
        RiderMoveRepeat(p, ANIM_RIDE);
    }
    if (p->state_wait == 0) {
        p->rider_state_step++;
    }
    return 0;
}

/*
 * @routine 820B67E4 LiftCrouch
 * WHAT IT DOES: Lets a rider crouch in front of the lift.
 * HOW: It still comes closer until the motion is over.
 * Entry: the rider. Exit: 0.
 */
s32 LiftCrouch(Player *p) {
    Race *race;
    Place *lift;

    race = SceneMemory();
    lift = CourseFactsFind(race->course);
    p->speed_x = 0;
    p->speed_z = 0;
    p->speed_y -= FALL;
    p->place_x += (lift->x - p->place_x) >> 2;
    p->place_z += (lift->z - p->place_z) >> 2;
    RiderMove(p);
    BodyStraighten(p);
    if (RiderMoveOnce(p, ANIM_CROUCH)) {
        p->rider_state_part = 0;
        p->rider_state_step++;
    }
    return 0;
}
