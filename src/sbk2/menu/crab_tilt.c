/* The crab of the town: it rocks from side to side or rolls round, as its
 * action says. */
#include "sbk2.h"

#define ROCK_START 0x44
#define ROCK_STEP 0x5B
#define ROCK_LIMIT 0xE4
#define ROLL_STEP 0x222
#define AXIS_DOWN (-0x4CCCC)    /* it turns about a point above its feet */
#define AXIS_UP 0x4CCCC

typedef struct Figure {
    /* 0x00 */ u8 pad00[0x3C];
    /* 0x3C */ s8 ended;
    /* 0x3D */ s8 action;
    /* 0x3E */ u8 pad3E[0xB2];
    /* 0xF0 */ Xform turn;      /* how it is turned in its own place */
} Figure;

typedef struct Crab {
    /* 0x00 */ Figure *figure;
    /* 0x04 */ Vec3s angle;
    /* 0x0A */ Vec3s cleared_angle;     /* cleared, then not used */
    /* 0x10 */ Vec3s step;
} Crab;

extern Xform unturned_place; /* a turn of nothing whose place is set as needed */

void TaskSetStep();
void TaskSetEnd();
void TaskEnd();
void TurnXYZ(Xform *to, u16 x, u16 y, u16 z);
void XformJoin(Xform *a, Xform *b, Xform *to);

void CrabTiltUpdate(Crab *work);
void CrabTiltEnd(Crab *work);

/*
 * @routine 80007380 CrabTiltStart
 * WHAT IT DOES: Starts the crab's rocking.
 * HOW: Clears its angles and their steps.
 * Entry: the task's work. Exit: nothing.
 */
void CrabTiltStart(Crab *work) {
    TaskSetEnd(CrabTiltEnd);
    work->angle.x = work->angle.y = work->angle.z = 0;
    work->cleared_angle.x = work->cleared_angle.y = work->cleared_angle.z = 0;
    work->step.x = work->step.y = work->step.z = 0;
    TaskSetStep(CrabTiltUpdate);
}

/*
 * @routine 800073E0 CrabTiltUpdate
 * WHAT IT DOES: Turns the crab: upright, rocking, or rolling one way or the other.
 * HOW: Action 1 rocks between two angles, 2 and 3 roll, any other stands. The turn is made about a point above
 *   its feet: down by that much, turned, and up again.
 * Entry: the task's work. Exit: nothing.
 */
void CrabTiltUpdate(Crab *work) {
    Xform turn;

    if (work->figure->ended == 1) {
        TaskEnd();
        return;
    }
    switch (work->figure->action) {
    case 0:
    default:
        work->angle.x = work->angle.y = work->angle.z = 0;
        work->cleared_angle.x = work->cleared_angle.y = work->cleared_angle.z = 0;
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
    work->angle.x += work->step.x;
    work->angle.y += work->step.y;
    work->angle.z += work->step.z;
    unturned_place.t.x = 0;
    unturned_place.t.y = AXIS_DOWN;
    unturned_place.t.z = 0;
    TurnXYZ(&turn, work->angle.x, work->angle.y, work->angle.z);
    turn.t.x = 0;
    turn.t.y = AXIS_UP;
    turn.t.z = 0;
    XformJoin(&unturned_place, &turn, &work->figure->turn);
}

/*
 * @routine 80007558 CrabTiltEnd
 * WHAT IT DOES: Nothing; called when the crab's task has ended.
 * HOW: Returns.
 * Entry: the task's work. Exit: nothing.
 */
void CrabTiltEnd(Crab *work) {
}
