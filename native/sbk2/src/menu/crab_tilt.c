/* The crab of the town: it rocks from side to side or rolls round, as its
 * action says. */
#include "sbk2.h"

#define ROCK_START 0x44
#define ROCK_STEP 0x5B
#define ROCK_LIMIT 0xE4
#define ROLL_STEP 0x222
#define AXIS_DOWN (-0x4CCCC)    /* it turns about a point above its feet */
#define AXIS_UP 0x4CCCC

typedef struct Crab {
    /* 0x00 */ Actor *figure;
    /* 0x04 */ Vec3s angle;
    /* 0x10 */ Vec3s step;
} Crab;
TASK_FITS(Crab);

/*
 * @routine 80007380 CrabTiltStart
 * WHAT IT DOES: Starts the crab's rocking.
 * HOW: Clears its angles and their steps.
 * Entry: the task's work. Exit: nothing.
 */
void CrabTiltStart(Crab *work) {
    TaskSetEnd(CrabTiltEnd);
    work->angle.x = work->angle.y = work->angle.z = 0;
    work->step.x = work->step.y = work->step.z = 0;
    TaskSetStep(CrabTiltUpdate);
}

/*
 * Moves the crab's angles on and gives its actor the turn, about a point above its feet:
 * down by that much, turned, and up again.
 */
static void CrabTurn(Crab *work) {
    Xform turn;

    work->angle.x += TickPart(work->step.x);
    work->angle.y += TickPart(work->step.y);
    work->angle.z += TickPart(work->step.z);
    unturned_place.t.x = 0;
    unturned_place.t.y = AXIS_DOWN;
    unturned_place.t.z = 0;
    TurnXYZ(&turn, work->angle.x, work->angle.y, work->angle.z);
    turn.t.x = 0;
    turn.t.y = AXIS_UP;
    turn.t.z = 0;
    XformJoin(&unturned_place, &turn, &work->figure->tilt);
}

/*
 * @routine 800073E0 CrabTiltUpdate
 * WHAT IT DOES: Turns the crab: upright, rocking, or rolling one way or the other.
 * HOW: Action 1 rocks between two angles, 2 and 3 roll, any other stands. Its angles go on
 *   in every tick.
 * Entry: the task's work. Exit: nothing.
 */
void CrabTiltUpdate(Crab *work) {
    if (work->figure->ended == 1) {
        TaskEnd();
        return;
    }
    if (!TickWhole()) {
        CrabTurn(work);
        return;
    }
    switch (work->figure->signal) {
    case 0:
    default:
        work->angle.x = work->angle.y = work->angle.z = 0;
        work->step.x = work->step.y = work->step.z = 0;
        break;
    case 1:
        if (work->step.z > 0) {
            if (work->angle.z >= ROCK_LIMIT) {
                work->step.z = -ROCK_STEP;
            }
        } else if (work->step.z < 0) {
            if (work->angle.z <= -ROCK_LIMIT) {
                work->step.z = ROCK_STEP;
            }
        } else {
            work->step.z = ROCK_START;
        }
        break;
    case 2:
        work->step.z = ROLL_STEP;
        break;
    case 3:
        work->step.z = -ROLL_STEP;
        break;
    }
    CrabTurn(work);
}

/*
 * @routine 80007558 CrabTiltEnd
 * WHAT IT DOES: Nothing; called when the crab's task has ended.
 * HOW: Returns.
 * Entry: the task's work. Exit: nothing.
 */
void CrabTiltEnd(Crab *work) {
}
