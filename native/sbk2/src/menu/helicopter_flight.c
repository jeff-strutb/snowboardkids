/* The helicopter: its rotor, its nose going down for flying, and its floating
 * up and down. And one more way to move a figure that nothing uses. */
#include "sbk2.h"

#define NOSE_DOWN 0x1C7
#define ROTOR_STEP 0x2AA
#define ROTOR_HEIGHT 0x499999
#define FLOAT_SPEED 0xA3D7
#define FLOAT_PULL 0x1062

typedef struct Helicopter {
    /* 0x00 */ Actor *figure;
    /* 0x04 */ Model rotor;
    /* 0x40 */ s16 spin;
    /* 0x42 */ s16 nose;        /* how far the nose is down */
    /* 0x44 */ s8 floating;
    /* 0x48 */ s32 height;
    /* 0x4C */ s32 speed;
} Helicopter;
TASK_FITS(Helicopter);

typedef struct Leaner {
    Actor *figure;
} Leaner;
TASK_FITS(Leaner);

extern ModelLists rotor_lists;  /* the rotor's display lists */

/*
 * @routine 80007E40 HelicopterStart
 * WHAT IT DOES: Starts the helicopter's flight and loads its rotor.
 * HOW: The rotor's files are the figure's own.
 * Entry: the task's work. Exit: nothing.
 */
void HelicopterStart(Helicopter *work) {
    work->rotor.at = identity_matrix;
    work->rotor.shapes = ActorLoadLists(work->figure);
    work->rotor.pictures = ActorLoadTextures(work->figure);
    work->rotor.lists = &rotor_lists;
    work->rotor.paint = NULL;
    work->floating = 0;
    work->height = 0;
    work->speed = FLOAT_SPEED;
    TaskSetEnd(HelicopterEnd);
    TaskSetStep(HelicopterUpdate);
}

/*
 * Moves the nose a twelfth of the way to an angle in each step.
 */
static void HelicopterNose(Helicopter *work, s32 goal) {
    if (TickWhole() && (goal - work->nose) / 12 == 0) {
        work->nose = goal;
    }
    work->nose += TickEase(goal - work->nose, 12);
}

/*
 * @routine 80007EC8 HelicopterUpdate
 * WHAT IT DOES: Moves the helicopter in its place and draws its rotor.
 * HOW: Action 1 lifts the nose and 2 lowers it, by a twelfth of what is left; 3 begins the floating, a swing about its
 *   height, and 4 ends it. Without floating the height is a sixteenth of what it was, the other way.
 * Entry: the task's work. Exit: nothing.
 */
void HelicopterUpdate(Helicopter *work) {
    Xform spin;
    Xform turned;

    if (work->figure->ended == 1) {
        TaskEnd();
        return;
    }
    switch (work->figure->signal) {
    case 0:
    default:
        work->nose = 0;
        break;
    case 1:
        HelicopterNose(work, 0);
        break;
    case 2:
        HelicopterNose(work, NOSE_DOWN);
        break;
    case 3:
        work->floating = 1;
        break;
    case 4:
        work->floating = 0;
        work->speed = FLOAT_SPEED;
        break;
    }
    if (work->floating != 0) {
        work->height += TickPart(work->speed);
        if (TickLast()) {
            work->speed += work->height > 0 ? -FLOAT_PULL : FLOAT_PULL;
        }
    } else if (TickWhole()) {
        work->height = -work->height / 16;
    }
    TurnX(&work->figure->tilt, work->nose);
    work->figure->tilt.t.x = 0;
    work->figure->tilt.t.y = work->height;
    work->figure->tilt.t.z = 0;
    work->spin += TickPart(ROTOR_STEP);
    TurnY(&spin, work->spin);
    spin.t.x = 0;
    spin.t.y = ROTOR_HEIGHT;
    spin.t.z = 0;
    XformJoin(&spin, &work->figure->tilt, &turned);
    XformJoin(&turned, &work->figure->at, &work->rotor.at);
    ActorDrawModel(work->figure, &work->rotor);
}

/*
 * @routine 800080B8 HelicopterEnd
 * WHAT IT DOES: Gives back the rotor's files.
 * HOW: The vertices, then the pictures.
 * Entry: the task's work. Exit: nothing.
 */
void HelicopterEnd(Helicopter *work) {
    work->rotor.shapes = BlockFree(work->rotor.shapes);
    work->rotor.pictures = BlockFree(work->rotor.pictures);
}

/*
 * @routine 800080F0 FigureLeanStart
 * WHAT IT DOES: Starts a figure's leaning and moving away. Nothing is known to reach it.
 * HOW: Sets the task's routines.
 * Entry: nothing. Exit: nothing.
 */
void FigureLeanStart(void) {
    TaskSetEnd(FigureLeanEnd);
    TaskSetStep(FigureLeanUpdate);
}

/*
 * @routine 8000811C FigureLeanUpdate
 * WHAT IT DOES: Leans a figure forward and moves it on while its action is 1.
 * HOW: Its turn is cleared first in each frame, so it does not get further than one step.
 * Entry: the task's work. Exit: nothing.
 */
void FigureLeanUpdate(Leaner *work) {
    if (work->figure->ended == 1) {
        TaskEnd();
        return;
    }
    work->figure->tilt = identity_matrix;
    switch (work->figure->signal) {
    case 0:
        break;
    case 1:
        TurnX(&work->figure->tilt, -0x31C);
        work->figure->tilt.t.z += 0x66666;
        break;
    }
}

/*
 * @routine 800081B0 FigureLeanEnd
 * WHAT IT DOES: Nothing; called when the task has ended.
 * HOW: Returns.
 * Entry: the task's work. Exit: nothing.
 */
void FigureLeanEnd(Leaner *work) {
}
