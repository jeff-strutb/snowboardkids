/* What a rider does past the goal: it slides to a stop, waits for the race to
 * be over, and is glad or sad about it. */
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

/* a rider's field read with the sign it has here */
#define S8(field) (*(s8 *)&(field))
#define S16(field) (*(s16 *)&(field))
#define U16(field) (*(u16 *)&(field))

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

/* rider_state_step past the goal */
enum { STEP_SLIDE = 0, STEP_WAIT = 1, STEP_WON = 2, STEP_LOST = 3 };

enum { ANIM_RIDE = 0, ANIM_LEAN_BACK = 1, ANIM_LEAN_AHEAD = 2 };
enum { ANIM_GLAD = 0x1B, ANIM_GLAD_AGAIN = 0x1C, ANIM_GLAD_REST = 0x1D };
enum { ANIM_SAD = 0x1E, ANIM_SAD_AGAIN = 0x1F, ANIM_SAD_REST = 0x20 };
enum { TARGETS = 20, TRICKS_TO_WIN = 300 };
enum { FALL = 0x6000 };

extern s32 (*past_goal_steps[])(Player *);

void VoiceWhenFreeSeventh(Player *p);
void RiderMoveRepeat(Player *p, s32 motion);
s32 RiderMoveOnce(Player *p, s32 motion);
void RiderMovePart(Player *p, s32 motion, s32 amount);
void RiderFaceSet(Player *p, s32 face, s32 frames);
void PointTurnY(Vec3i *from, s16 angle, Vec3i *to);
s32 SquareRootLong(s64 square);
s16 DirectionOfLine(s32 x, s32 z);
void RiderMove(Player *p);
void BodyStraighten(Player *p);
void BodyStraightenInAir(Player *p);
s32 BoardFriction(Player *p, s32 ahead, s32 back, s32 across);

/*
 * @routine 820B3950 PastGoalRun
 * WHAT IT DOES: Runs a rider that is past the goal.
 * HOW: Each step has its routine.
 * Entry: the rider. Exit: true when the new step is to run in this frame too.
 */
s32 PastGoalRun(Player *p) {
    return past_goal_steps[p->rider_state_step](p);
}

/*
 * @routine 820B3980 PastGoalSlide
 * WHAT IT DOES: Lets a rider slide to a stop past the goal.
 * HOW: Strong friction on the ground, and the rider swings round to stand across the way it slides, the more the faster it is. Slow
 *   enough and on the ground, it goes on to waiting. The turning would stop for good when it comes to nothing, but the mark for that is set to 0, which it is already.
 * Entry: the rider. Exit: true when the next step is to run in this frame.
 */
s32 PastGoalSlide(Player *p) {
    Vec3i along;
    s32 speed;
    s32 change;
    s16 turn;
    s32 swing;

    speed = SquareRootLong((s64)p->speed_x * p->speed_x + (s64)p->speed_z * p->speed_z);
    if (speed < 0x8000 && !(p->rider_flags & AIRBORNE)) {
        p->rider_state_step++;
        return 1;
    }
    if (p->rider_flags & AIRBORNE) {
        p->speed_x -= p->speed_x >> 5;
        p->speed_z -= p->speed_z >> 5;
        BodyStraightenInAir(p);
    } else {
        p->board_tilt &= TURN_MASK;
        if (S16(p->board_tilt) > HALF_TURN) {
            p->board_tilt -= FULL_TURN;
        }
        change = -S16(p->board_tilt);
        if (change > 0x80) {
            change = 0x80;
        }
        if (change < -0x80) {
            change = -0x80;
        }
        p->board_tilt += change;
        change = -p->body_sway;
        if (change > 0x8000) {
            change = 0x8000;
        }
        if (change < -0x8000) {
            change = -0x8000;
        }
        p->body_sway += change;
        BoardFriction(p, 0x7000, 0x7000, 0x7000);
        PointTurnY((Vec3i *)&p->speed_x, -p->turn, &along);
        along.x >>= 8;
        if (along.x > 0x400) {
            along.x = 0x400;
        }
        if (along.x < -0x400) {
            along.x = -0x400;
        }
        along.x -= p->roll;
        if (along.x > 0x50) {
            along.x = 0x50;
        }
        if (along.x < -0x50) {
            along.x = -0x50;
        }
        p->roll += along.x;
        if (p->roll >= -7 && p->roll <= 7) {
            p->roll = 0;
        }
        if (p->rider_state_part == 0) {
            turn = DirectionOfLine(-p->speed_x, -p->speed_z) - 0x800;
            turn = (turn - p->turn) & TURN_MASK;
            if (turn > HALF_TURN) {
                turn -= FULL_TURN;
            }
            if (turn > 0x100) {
                turn = 0x100;
            }
            if (turn < -0x100) {
                turn = -0x100;
            }
            if (speed > 0x80000) {
                speed = 0x80000;
            }
            swing = turn * speed / 0x80000;
            p->turn += swing;
            if (swing == 0) {
                p->rider_state_part = 0;
            }
        }
    }
    p->speed_y -= FALL;
    RiderMove(p);
    change = p->roll;
    if (change == 0) {
        RiderMoveRepeat(p, ANIM_RIDE);
    } else if (change > 0) {
        if (change > 0x400) {
            change = 0x400;
        }
        RiderMovePart(p, ANIM_LEAN_AHEAD, change / 2);
    } else {
        change = -change;
        if (change > 0x400) {
            change = 0x400;
        }
        RiderMovePart(p, ANIM_LEAN_BACK, change / 2);
    }
    return 0;
}

/*
 * @routine 820B3CBC PastGoalWait
 * WHAT IT DOES: Lets a rider wait past the goal for the race to be over.
 * HOW: Then what counts is what the mode asks for: the first place, the boss beaten, not to have lost, all the targets, or enough points.
 * Entry: the rider. Exit: 0.
 */
s32 PastGoalWait(Player *p) {
    Race *race;
    s32 won;

    won = 0;
    race = SceneMemory();
    p->speed_x = 0;
    p->speed_z = 0;
    p->speed_y -= FALL;
    BodyStraighten(p);
    RiderMove(p);
    RiderMoveRepeat(p, ANIM_RIDE);
    if (race->over != 0) {
        switch (race->mode) {
        case MODE_RACE:
        case MODE_BOSS_7:
        case MODE_VERSUS:
        case MODE_LESSON:
            if (p->rank == 0) {
                won = 1;
            }
            break;
        case MODE_BOSS_3:
        case MODE_BOSS_11:
            if (race->players[1].rider_flags & SPECIAL_WON) {
                won = 1;
            }
            break;
        case MODE_COINS:
            if (race->lost == 0) {
                won = 1;
            }
            break;
        case MODE_SHOTS:
            if (race->lost == 0 && race->targets_hit == TARGETS) {
                won = 1;
            }
            break;
        case MODE_TRICKS:
            if (race->lost == 0 && p->points >= TRICKS_TO_WIN) {
                won = 1;
            }
            break;
        }
        if (won != 0) {
            p->rider_state_step = STEP_WON;
        } else {
            p->rider_state_step = STEP_LOST;
        }
        p->rider_state_part = 0;
    }
    return 0;
}

/*
 * @routine 820B3DF0 PastGoalGlad
 * WHAT IT DOES: Shows that a rider is glad to have won.
 * HOW: One motion and a cheer, then a rest of 20 frames and another motion, over and over. The body's size grows meanwhile, up to a limit,
 *   since it stands up.
 * Entry: the rider. Exit: 0.
 */
s32 PastGoalGlad(Player *p) {
    p->speed_x = 0;
    p->speed_z = 0;
    p->speed_y -= FALL;
    BodyStraighten(p);
    RiderMove(p);
    if (p->ball_radius < 0xE0000) {
        p->ball_radius += 0x8000;
    }
    switch (p->rider_state_part) {
    case 0:
        if (RiderMoveOnce(p, ANIM_GLAD)) {
            p->rider_state_part++;
            VoiceWhenFreeSeventh(p);
        }
        break;
    case 1:
        if (RiderMoveOnce(p, ANIM_GLAD_REST)) {
            p->state_wait = 20;
            p->rider_state_part++;
        }
        break;
    case 2:
        if (p->state_wait != 0) {
            p->state_wait--;
        } else {
            p->rider_state_part++;
        }
        break;
    case 3:
        if (RiderMoveOnce(p, ANIM_GLAD_AGAIN)) {
            p->rider_state_part++;
        }
        break;
    case 4:
        if (RiderMoveOnce(p, ANIM_GLAD_REST)) {
            p->rider_state_part = 2;
            p->state_wait = 20;
        }
        break;
    }
    RiderFaceSet(p, 1, 0);
    return 0;
}

/*
 * @routine 820B3F2C PastGoalSad
 * WHAT IT DOES: Shows that a rider is sad to have lost.
 * HOW: One motion, then a rest of 20 frames and another motion, over and over. Its size grows as in PastGoalGlad, and it is tilted as the ground is.
 * Entry: the rider. Exit: 0.
 */
s32 PastGoalSad(Player *p) {
    p->rider_flags |= NEAR_WALLS | ON_SLOPE;
    p->speed_x = 0;
    p->speed_z = 0;
    p->speed_y -= FALL;
    BodyStraighten(p);
    RiderMove(p);
    if (p->ball_radius < 0xE0000) {
        p->ball_radius += 0x8000;
    }
    switch (p->rider_state_part) {
    case 0:
        if (RiderMoveOnce(p, ANIM_SAD)) {
            p->rider_state_part++;
        }
        break;
    case 1:
        if (RiderMoveOnce(p, ANIM_SAD_REST)) {
            p->state_wait = 20;
            p->rider_state_part++;
        }
        break;
    case 2:
        if (p->state_wait != 0) {
            p->state_wait--;
        } else {
            p->rider_state_part++;
        }
        break;
    case 3:
        if (RiderMoveOnce(p, ANIM_SAD_AGAIN)) {
            p->rider_state_part++;
        }
        break;
    case 4:
        if (RiderMoveOnce(p, ANIM_SAD_REST)) {
            p->rider_state_part = 2;
            p->state_wait = 20;
        }
        break;
    }
    RiderFaceSet(p, 4, 0);
    return 0;
}
