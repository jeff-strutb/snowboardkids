/* The dish: it sways round while it hangs in the air. */
#include "sbk2.h"

#define SWAY_STEP 0x333 /* in a step */
#define SWAY 0xE3
#define LIFT 0x33333

typedef struct Dish {
    Actor *figure;
    s16 angle;
} Dish;
TASK_FITS(Dish);

/*
 * @routine 800081C0 DishSwayStart
 * WHAT IT DOES: Starts the dish's swaying.
 * HOW: Sets the task's routines.
 * Entry: the task's work. Exit: nothing.
 */
void DishSwayStart(Dish *work) {
    TaskSetEnd(DishSwayEnd);
    TaskSetStep(DishSwayUpdate);
}

/*
 * @routine 800081EC DishSwayUpdate
 * WHAT IT DOES: Sways the dish while it is told 1.
 * HOW: An angle goes round; its cosine and sine tilt the dish about two axes, so that its edge dips in turn. Its turn is
 *   cleared first each time, so the lift is always one step.
 * Entry: the task's work. Exit: nothing.
 */
void DishSwayUpdate(Dish *work) {
    s32 sine;
    s32 cosine;
    s32 tilt_x;
    s32 tilt_z;

    if (work->figure->ended == 1) {
        TaskEnd();
        return;
    }
    work->figure->tilt = identity_matrix;
    switch (work->figure->signal) {
    case 0:
        break;
    case 1:
        work->angle += TickPart(SWAY_STEP);
        sine = Sine(work->angle);
        cosine = Cosine(work->angle);
        tilt_x = -(cosine * SWAY >> 12);
        tilt_z = sine * SWAY >> 12;
        TurnZX(&work->figure->tilt, tilt_x, tilt_z);
        work->figure->tilt.t.y += LIFT;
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
