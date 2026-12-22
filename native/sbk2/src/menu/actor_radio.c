/* The radio among the actors, which rocks to its music. */
#include "sbk2.h"

typedef struct Rock {
    s32 up;
    u16 angle;
    u16 unk6;
} Rock;

/* the task */
typedef struct Radio {
    /* 0x00 */ Actor *actor;
    /* 0x04 */ Xform tilt;
    /* 0x24 */ s16 wait;
    /* 0x28 */ s16 step;
} Radio;
TASK_FITS(Radio);

extern Rock radio_rock_steps[];
extern s32 radio_rock_step_count;     /* how many steps there are */

/*
 * @routine 80006AB0 RadioRockStart
 * WHAT IT DOES: Starts the radio's own task.
 * HOW: It stands straight at the first step.
 * Entry: the task. Exit: nothing.
 */
void RadioRockStart(Radio *t) {
    t->tilt = identity_matrix;
    t->wait = 0;
    t->step = 0;
    TaskSetEnd(RadioRockEnd);
    TaskSetStep(RadioRockUpdate);
}

/*
 * @routine 80006B04 RadioRockUpdate
 * WHAT IT DOES: Rocks the radio from side to side while its signal is 1, until its actor ends.
 * HOW: Every four steps it takes the next step of a table: how far up, and how it leans.
 * Entry: the task. Exit: nothing.
 */
void RadioRockUpdate(Radio *t) {
    if (t->actor->ended == 1) {
        TaskEnd();
        return;
    }
    switch (t->actor->signal) {
    case 0:
    default:
        t->tilt = identity_matrix;
        break;
    case 1:
        if (!TickWhole()) {
            break;
        }
        if (t->wait == 0) {
            t->tilt = identity_matrix;
            TurnZ(&t->tilt, radio_rock_steps[t->step].angle);
            t->tilt.t.y = radio_rock_steps[t->step].up;
            t->step = (t->step + 1) % radio_rock_step_count;
            t->wait = 4;
        }
        t->wait--;
        break;
    }
    t->actor->tilt = t->tilt;
}

/*
 * @routine 80006C3C RadioRockEnd
 * WHAT IT DOES: Ends the radio's own task.
 * HOW: Has nothing to give back.
 * Entry: the task. Exit: nothing.
 */
void RadioRockEnd(Radio *t) {
}
