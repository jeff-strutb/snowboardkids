/* What a rider does past the goal: it slides to a stop, waits for the race to
 * be over, and is glad or sad about it. */
#include "ride.h"

/* rider_state_step past the goal */
enum { STEP_SLIDE = 0, STEP_WAIT = 1, STEP_WON = 2, STEP_LOST = 3 };

enum { ANIM_RIDE = 0, ANIM_LEAN_BACK = 1, ANIM_LEAN_AHEAD = 2 };
enum { ANIM_GLAD = 0x1B, ANIM_GLAD_AGAIN = 0x1C, ANIM_GLAD_REST = 0x1D };
enum { ANIM_SAD = 0x1E, ANIM_SAD_AGAIN = 0x1F, ANIM_SAD_REST = 0x20 };
enum { TARGETS = 20, TRICKS_TO_WIN = 300 };

extern s32 (*past_goal_steps[])(Player *);

/* Stands where he is. */
static void StandStill(Player *p) {
    p->speed.x = 0;
    p->speed.z = 0;
    p->speed.y -= TickPart(FALL);
    BodyStraighten(p);
    RiderMove(p);
}

/* His ball grows to a limit, since he stands up. */
static void BallGrow(Player *p) {
    if (p->ball_radius < 0xE0000) {
        p->ball_radius += TickPart(0x8000);
    }
}

/* Rests between two motions, 20 steps. */
static void RestCount(Player *p) {
    if (!TickLast()) {
        return;
    }
    if (p->state_wait != 0) {
        p->state_wait--;
    } else {
        p->rider_state_part++;
    }
}

/*
 * @routine 820B3950 PastGoalRun
 * WHAT IT DOES: Runs a rider that is past the goal.
 * HOW: Each step has its routine.
 * Entry: the rider. Exit: true when the new step is to run in this step too.
 */
s32 PastGoalRun(Player *p) {
    return past_goal_steps[p->rider_state_step](p);
}

/*
 * @routine 820B3980 PastGoalSlide
 * WHAT IT DOES: Lets a rider slide to a stop past the goal.
 * HOW: Strong friction on the ground, and the rider swings round to stand across the way it slides, the more the faster it is. Slow
 *   enough and on the ground, it goes on to waiting.
 * Entry: the rider. Exit: true when the next step is to run in this step.
 */
s32 PastGoalSlide(Player *p) {
    Vec3i along;
    s32 speed;
    s32 lean;
    s16 turn;

    speed = SquareRootLong((s64)p->speed.x * p->speed.x + (s64)p->speed.z * p->speed.z);
    if (TickWhole() && speed < 0x8000 && !(p->rider_flags & AIRBORNE)) {
        p->rider_state_step++;
        return 1;
    }
    if (p->rider_flags & AIRBORNE) {
        p->speed.x -= StepLoss(p->speed.x, 5);
        p->speed.z -= StepLoss(p->speed.z, 5);
        BodyStraightenInAir(p);
    } else {
        p->board_tilt = TurnShort(p->board_tilt);
        p->board_tilt += StepToward(-(s16)p->board_tilt, 0x80, 0x80);
        p->slope.t.x += StepToward(-p->slope.t.x, 0x8000, 0x8000);
        BoardFriction(p, 0x7000, 0x7000, 0x7000);
        PointTurnY(&p->speed, -p->turn, &along);
        along.x >>= 8;
        if (along.x > 0x400) {
            along.x = 0x400;
        }
        if (along.x < -0x400) {
            along.x = -0x400;
        }
        p->roll += StepToward(along.x - p->roll, 0x50, 0x50);
        if (p->roll >= -7 && p->roll <= 7) {
            p->roll = 0;
        }
        turn = DirectionOfLine(-p->speed.x, -p->speed.z) - 0x800;
        turn = TurnShort(turn - p->turn);
        if (turn > 0x100) {
            turn = 0x100;
        }
        if (turn < -0x100) {
            turn = -0x100;
        }
        if (speed > 0x80000) {
            speed = 0x80000;
        }
        p->turn += TickPart(turn * speed / 0x80000);
    }
    p->speed.y -= TickPart(FALL);
    RiderMove(p);
    lean = p->roll;
    if (lean == 0) {
        RiderMoveRepeat(p, ANIM_RIDE);
    } else if (lean > 0) {
        if (lean > 0x400) {
            lean = 0x400;
        }
        RiderMovePart(p, ANIM_LEAN_AHEAD, lean / 2);
    } else {
        lean = -lean;
        if (lean > 0x400) {
            lean = 0x400;
        }
        RiderMovePart(p, ANIM_LEAN_BACK, lean / 2);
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
    StandStill(p);
    RiderMoveRepeat(p, ANIM_RIDE);
    if (TickLast() && race->over != 0) {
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
            if (race->riders[1].rider_flags & KNOCKED_OUT) {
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
 * HOW: One motion and a cheer, then a rest of 20 steps and another motion, over and over. The body's size grows meanwhile, up to a limit,
 *   since it stands up.
 * Entry: the rider. Exit: 0.
 */
s32 PastGoalGlad(Player *p) {
    StandStill(p);
    BallGrow(p);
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
        RestCount(p);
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
 * HOW: One motion, then a rest of 20 steps and another motion, over and over. Its size grows as in PastGoalGlad, and it is tilted as the ground is.
 * Entry: the rider. Exit: 0.
 */
s32 PastGoalSad(Player *p) {
    p->rider_flags |= NEAR_WALLS | ON_SLOPE;
    StandStill(p);
    BallGrow(p);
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
        RestCount(p);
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
