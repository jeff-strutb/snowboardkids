/* A task that leans an actor to a side as its signal says. No kind of actor is
 * known to use it. */
#include "sbk2.h"

enum { LEAN = 0x2000 };

typedef struct View {
    u8 pad00[0x16];
    /* 0x16 */ u16 number;
} View;

typedef struct Actor {
    u8 pad000[0xC];
    /* 0x00C */ s16 kind;
    u8 pad00E[2];
    /* 0x010 */ View *view;
    u8 pad014[4];
    /* 0x018 */ Xform at;
    u8 pad038[4];
    /* 0x03C */ s8 ended;
    /* 0x03D */ s8 signal;    /* what this task is told to do */
    /* 0x03E */ s8 times;
    /* 0x03F */ s8 shown;
    /* 0x040 */ s32 pad40;
    /* 0x044 */ s32 lift;
    u8 pad048[0x40];
    /* 0x088 */ s8 visible;
    u8 pad089[0x67];
    /* 0x0F0 */ Xform tilt;
} Actor;

/* the task */
typedef struct Leaning {
    /* 0x00 */ Actor *actor;
    /* 0x04 */ s16 turn;
    /* 0x06 */ s16 pitch;
    /* 0x08 */ s16 turn_goal;
    /* 0x0A */ s16 pitch_goal;
} Leaning;

extern Xform unturned_place;  /* no turn, its place is set before each use */

void TaskSetStep();
void TaskSetEnd();
void TaskEnd(void);
void TurnYX(Xform *to, u16 pitch, u16 turn);
void XformJoin(Xform *a, Xform *b, Xform *to);

void ActorLeanUpdate();
void ActorLeanEnd();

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
 * HOW: Signals 1 to 4 are the four sides, 0 is upright. Goes an eighth of the way in each frame and turns around a point 16 units up. The original's slip stays: when that eighth comes to 0 it is set upright again instead of being left at the goal.
 * Entry: the task. Exit: nothing.
 */
void ActorLeanUpdate(Leaning *t) {
    Xform lean;
    s32 turn_step;
    s32 pitch_step;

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
    turn_step = (t->turn_goal - t->turn) / 8;
    pitch_step = (t->pitch_goal - t->pitch) / 8;
    t->turn += turn_step;
    t->pitch += pitch_step;
    if (turn_step == 0) {
        t->turn = t->turn_goal = 0;
    }
    if (pitch_step == 0) {
        t->pitch = t->pitch_goal = 0;
    }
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
