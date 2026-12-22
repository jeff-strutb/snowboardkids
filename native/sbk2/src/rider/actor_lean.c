/* A task that leans an actor to a side as its signal says. No kind of actor is
 * known to use it. */
#include "sbk2.h"

enum { LEAN = 0x2000 };

/* the task */
typedef struct Leaning {
    /* 0x00 */ Actor *actor;
    /* 0x04 */ s16 turn;
    /* 0x06 */ s16 pitch;
    /* 0x08 */ s16 turn_goal;
    /* 0x0A */ s16 pitch_goal;
} Leaning;
TASK_FITS(Leaning);

/*
 * @routine 80006010 ActorLeanStart
 * WHAT IT DOES: Starts a task that leans an actor. Nothing is known to reach it.
 * HOW: Starts upright.
 * Entry: the task. Exit: nothing.
 */
void ActorLeanStart(Leaning *t) {
    TaskSetEnd(ActorLeanEnd);
    t->turn = t->pitch = t->turn_goal = t->pitch_goal = 0;
    TaskSetStep(ActorLeanUpdate);
}

/*
 * @routine 8000605C ActorLeanUpdate
 * WHAT IT DOES: Leans an actor to where its signal says, until the actor ends.
 * HOW: Signals 1 to 4 are the four sides, 0 is upright. Goes an eighth of the way in each step and turns around a point 16 units up. The original's slip stays: when that eighth comes to 0 it is set upright again instead of being left at the goal.
 * Entry: the task. Exit: nothing.
 */
void ActorLeanUpdate(Leaning *t) {
    Xform lean;

    if (t->actor->ended == 1) {
        TaskEnd();
        return;
    }
    switch (t->actor->signal) {
    case 0:
    default:
        t->turn = t->pitch = t->turn_goal = t->pitch_goal = 0;
        break;
    case 1:
        t->turn_goal = LEAN;
        break;
    case 2:
        t->turn_goal = -LEAN;
        break;
    case 3:
        t->pitch_goal = LEAN;
        break;
    case 4:
        t->pitch_goal = -LEAN;
        break;
    }
    if (TickWhole() && (t->turn_goal - t->turn) / 8 == 0) {
        t->turn = t->turn_goal = 0;
    }
    if (TickWhole() && (t->pitch_goal - t->pitch) / 8 == 0) {
        t->pitch = t->pitch_goal = 0;
    }
    t->turn += TickEase(t->turn_goal - t->turn, 8);
    t->pitch += TickEase(t->pitch_goal - t->pitch, 8);
    unturned_place.t.x = 0;
    unturned_place.t.y = -0x100000;
    unturned_place.t.z = 0;
    TurnYX(&lean, t->pitch, t->turn);
    lean.t.x = 0;
    lean.t.y = 0x100000;
    lean.t.z = 0;
    XformJoin(&unturned_place, &lean, &t->actor->tilt);
}

/*
 * @routine 800061C0 ActorLeanEnd
 * WHAT IT DOES: Ends such a task.
 * HOW: Has nothing to give back.
 * Entry: the task. Exit: nothing.
 */
void ActorLeanEnd(Leaning *t) {
}
