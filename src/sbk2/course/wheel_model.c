/* A model that turns round in one place of course 12. */
#include "sbk2.h"

/* A model that stands somewhere, as the drawing routines take it. */
typedef struct Model {
    /* 0x00 */ Xform place;
    /* 0x20 */ u8 *parts;       /* its lists of drawings, 0x10 bytes for each model */
    /* 0x24 */ void *shapes;
    /* 0x28 */ void *pictures;
    /* 0x2C */ s32 more_pictures;
    /* 0x30 */ s32 matrix;
    /* 0x34 */ s32 pad34;
    /* 0x38 */ s32 pad38;
} Model; /* 0x3C */

typedef struct Race {
    /* 0x00 */ u8 pad00[0x5C];
    /* 0x5C */ u8 course;
} Race;

typedef struct Wheel {
    /* 0x00 */ Model model;
    /* 0x3C */ s16 turn;
} Wheel;

void TaskSetStep();
void TaskSetEnd();
void *CourseLoadPlainFile(s32 course);
void *CourseLoadThirdFile(s32 course);
u8 *CourseThirdRecord(s32 course);
void SeenModelShow(s32 view, Model *model);
void TurnY(Xform *m, u16 turn);
void WheelModelRun(Wheel *o);
void WheelModelEnd(Wheel *o);

/*
 * @routine 8E0BB2B0 WheelModelLoad
 * WHAT IT DOES: Loads the turning model and puts it in its place.
 * HOW: Its drawings follow the nine of the course itself. The course setup starts it when the course is number 12.
 * Entry: the task. Exit: nothing.
 */
void WheelModelLoad(Wheel *o) {
    Race *race;

    race = SceneMemory();
    o->model.parts = CourseThirdRecord(race->course) + 9 * 0x10;
    o->model.shapes = CourseLoadPlainFile(12);
    o->model.pictures = CourseLoadThirdFile(12);
    o->model.more_pictures = 0;
    o->model.place.t.x = 0x25990000;
    o->model.place.t.y = 0x1A2B0000;
    o->model.place.t.z = 0xF7A30000;
    TaskSetEnd(WheelModelEnd);
    TaskSetStep(WheelModelRun);
}

/*
 * @routine 8E0BB334 WheelModelRun
 * WHAT IT DOES: Turns the model and draws it.
 * HOW: A full turn takes 256 frames, also while the race is paused.
 * Entry: the task. Exit: nothing.
 */
void WheelModelRun(Wheel *o) {
    s32 i;

    o->turn -= 0x20;
    TurnY(&o->model.place, o->turn);
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &o->model);
    }
}

/*
 * @routine 8E0BB390 WheelModelEnd
 * WHAT IT DOES: Gives back the memory of the turning model.
 * HOW: Frees the shapes and the pictures.
 * Entry: the task. Exit: nothing.
 */
void WheelModelEnd(Wheel *o) {
    o->model.shapes = BlockFree(o->model.shapes);
    o->model.pictures = BlockFree(o->model.pictures);
}
