/* The helicopter: its rotor, its nose going down for flying, and its floating
 * up and down. And one more way to move a figure that nothing uses. */
#include "sbk2.h"

#define NOSE_DOWN 0x1C7
#define ROTOR_STEP 0x2AA
#define ROTOR_HEIGHT 0x499999
#define FLOAT_SPEED 0xA3D7
#define FLOAT_PULL 0x1062

typedef struct Model {
    /* 0x00 */ Xform place;
    /* 0x20 */ void *lists;
    /* 0x24 */ void *vertices;
    /* 0x28 */ void *pictures;
    /* 0x2C */ void *palettes;
    /* 0x30 */ Mtx *mtx;
    /* 0x34 */ s32 pad34[2];
} Model;

typedef struct Figure {
    /* 0x00 */ u8 pad00[0x18];
    /* 0x18 */ Xform place;
    /* 0x38 */ u8 pad38[4];
    /* 0x3C */ s8 ended;
    /* 0x3D */ s8 action;
    /* 0x3E */ u8 pad3E[0xB2];
    /* 0xF0 */ Xform turn;      /* how it is turned in its own place */
} Figure;

typedef struct Helicopter {
    /* 0x00 */ Figure *figure;
    /* 0x04 */ Model rotor;
    /* 0x40 */ s16 spin;
    /* 0x42 */ s16 nose;        /* how far the nose is down */
    /* 0x44 */ s8 floating;
    /* 0x48 */ s32 height;
    /* 0x4C */ s32 speed;
} Helicopter;

typedef struct Mover {
    Figure *figure;
} Mover;

extern u8 rotor_lists[];  /* the rotor's display lists */
extern Xform identity_matrix; /* a turn of nothing */

void *ActorLoadLists(Figure *figure);
void *ActorLoadTextures(Figure *figure);
void ActorDrawModel(Figure *figure, Model *model);
void TaskSetStep();
void TaskSetEnd();
void TaskEnd();
void TurnX(Xform *to, u16 angle);
void TurnY(Xform *to, u16 angle);
void XformJoin(Xform *a, Xform *b, Xform *to);

void HelicopterUpdate(Helicopter *work);
void HelicopterEnd(Helicopter *work);
void FigureLeanUpdate(Mover *work);
void FigureLeanEnd(Mover *work);

/*
 * @routine 80007E40 HelicopterStart
 * WHAT IT DOES: Starts the helicopter's flight and loads its rotor.
 * HOW: The rotor's files are the figure's own.
 * Entry: the task's work. Exit: nothing.
 */
void HelicopterStart(Helicopter *work) {
    work->rotor.place = identity_matrix;
    work->rotor.vertices = ActorLoadLists(work->figure);
    work->rotor.pictures = ActorLoadTextures(work->figure);
    work->rotor.lists = rotor_lists;
    work->rotor.palettes = NULL;
    work->floating = 0;
    work->height = 0;
    work->speed = FLOAT_SPEED;
    TaskSetEnd(HelicopterEnd);
    TaskSetStep(HelicopterUpdate);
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
    s32 step;

    if (work->figure->ended == 1) {
        TaskEnd();
        return;
    }
    switch (work->figure->action) {
    case 0:
    default:
        work->nose = 0;
        break;
    case 1:
        step = (0 - work->nose) / 12;
        if (step == 0) {
            work->nose = 0;
        } else {
            work->nose += step;
        }
        break;
    case 2:
        step = (NOSE_DOWN - work->nose) / 12;
        if (step == 0) {
            work->nose = NOSE_DOWN;
        } else {
            work->nose += step;
        }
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
        work->height += work->speed;
        if (work->height > 0) {
            work->speed -= FLOAT_PULL;
        } else {
            work->speed += FLOAT_PULL;
        }
    } else {
        work->height = -work->height / 16;
    }
    TurnX(&work->figure->turn, work->nose);
    work->figure->turn.t.x = 0;
    work->figure->turn.t.y = work->height;
    work->figure->turn.t.z = 0;
    work->spin += ROTOR_STEP;
    TurnY(&spin, work->spin);
    spin.t.x = 0;
    spin.t.y = ROTOR_HEIGHT;
    spin.t.z = 0;
    XformJoin(&spin, &work->figure->turn, &turned);
    XformJoin(&turned, &work->figure->place, &work->rotor.place);
    ActorDrawModel(work->figure, &work->rotor);
}

/*
 * @routine 800080B8 HelicopterEnd
 * WHAT IT DOES: Gives back the rotor's files.
 * HOW: The vertices, then the pictures.
 * Entry: the task's work. Exit: nothing.
 */
void HelicopterEnd(Helicopter *work) {
    work->rotor.vertices = BlockFree(work->rotor.vertices);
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
void FigureLeanUpdate(Mover *work) {
    if (work->figure->ended == 1) {
        TaskEnd();
        return;
    }
    work->figure->turn = identity_matrix;
    switch (work->figure->action) {
    case 0:
        break;
    case 1:
        TurnX(&work->figure->turn, -0x31C);
        work->figure->turn.t.z += 0x66666;
        break;
    }
}

/*
 * @routine 800081B0 FigureLeanEnd
 * WHAT IT DOES: Nothing; called when the task has ended.
 * HOW: Returns.
 * Entry: the task's work. Exit: nothing.
 */
void FigureLeanEnd(Mover *work) {
}
