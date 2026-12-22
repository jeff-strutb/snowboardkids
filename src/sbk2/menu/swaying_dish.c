/* The dish: it sways round while it hangs in the air. */
#include "sbk2.h"

#define SWAY_STEP 0x333
#define SWAY 0xE3
#define LIFT 0x33333

typedef struct Figure {
    /* 0x00 */ u8 pad00[0x3C];
    /* 0x3C */ s8 ended;
    /* 0x3D */ s8 action;
    /* 0x3E */ u8 pad3E[0xB2];
    /* 0xF0 */ Xform turn;      /* how it is turned in its own place */
} Figure;

typedef struct Dish {
    Figure *figure;
    s16 angle;
} Dish;

extern Xform identity_matrix; /* a turn of nothing */

void TaskSetStep();
void TaskSetEnd();
void TaskEnd();
s32 Sine(s16 angle);
s32 Cosine(s16 angle);
void TurnZX(Xform *to, u16 x, u16 z);

void DishSwayUpdate(Dish *work);
void DishSwayEnd(Dish *work);

/*
 * @routine 800081C0 DishSwayStart
 * WHAT IT DOES: Starts the dish's swaying.
 * HOW: Sets the task's routines.
 * Entry: nothing. Exit: nothing.
 */
void DishSwayStart(void) {
    TaskSetEnd(DishSwayEnd);
    TaskSetStep(DishSwayUpdate);
}

/*
 * @routine 800081EC DishSwayUpdate
 * WHAT IT DOES: Sways the dish while its action is 1.
 * HOW: An angle goes round; its cosine and sine tilt the dish about two axes, so that its edge dips in turn. Its turn is
 *   cleared first in each frame, so the lift is always one step.
 * Entry: the task's work. Exit: nothing.
 */
void DishSwayUpdate(Dish *work) {
    Xform unused;
    s32 sine;
    s32 cosine;
    s32 tilt_x;
    s32 tilt_z;

    unused = identity_matrix;
    if (work->figure->ended == 1) {
        TaskEnd();
        return;
    }
    work->figure->turn = identity_matrix;
    switch (work->figure->action) {
    case 0:
        break;
    case 1:
        work->angle += SWAY_STEP;
        sine = Sine(work->angle);
        cosine = Cosine(work->angle);
        tilt_x = -(cosine * SWAY >> 12);
        tilt_z = sine * SWAY >> 12;
        TurnZX(&work->figure->turn, tilt_x, tilt_z);
        work->figure->turn.t.y += LIFT;
        break;
    }
}

/*
 * @routine 80008308 DishSwayEnd
 * WHAT IT DOES: Nothing; called when the dish's task has ended.
 * HOW: Returns.
 * Entry: the task's work. Exit: nothing.
 */
void DishSwayEnd(Dish *work) {
}
