/* A thing of course 0 that leaps out of one of four places after rests
 * of chance. */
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

typedef struct Leaper {
    /* 0x00 */ Model model;
    /* 0x3C */ s32 rise;        /* its speed upward */
    /* 0x40 */ s32 step_x;
    /* 0x44 */ s32 step_z;
    /* 0x48 */ s32 pace;        /* over the ground */
    /* 0x4C */ s16 wait;
    /* 0x4E */ s16 heading;
} Leaper;

typedef struct FloorSpot {
    s32 x, z;
} FloorSpot;

extern Xform identity_matrix;        /* no turn, no move */
extern FloorSpot leap_starts[];  /* where the four leaps start */
extern FloorSpot leap_ends[];  /* and where they end */
extern u16 leap_rests[];        /* the rests */

void TaskSetStep();
void TaskSetEnd();
void *CourseLoadPlainFile(s32 course);
void *CourseLoadThirdFile(s32 course);
u8 *CourseThirdRecord(s32 course);
void SeenModelShow(s32 view, Model *model);
void TaskRunStep();
void TurnXY(Xform *m, u16 pitch, u16 turn);
s32 SquareRootLong(s64 square);
s16 DirectionOfLine(s32 x, s32 z);
s16 DirectionBetween(s32 x, s32 z, s32 from_x, s32 from_z);
u8 RandomNext(void);
void LeapingModelWait(Leaper *o);
void LeapingModelLeap(Leaper *o);
void LeapingModelEnd(Leaper *o);

/*
 * @routine 910BB814 LeapingModelLoad
 * WHAT IT DOES: Loads the leaping model.
 * HOW: The first leap comes after 60 frames.
 * Entry: the task. Exit: nothing.
 */
void LeapingModelLoad(Leaper *o) {
    Race *race;

    race = SceneMemory();
    o->model.parts = CourseThirdRecord(race->course) + 11 * 0x10;
    o->model.shapes = CourseLoadPlainFile(race->course);
    o->model.pictures = CourseLoadThirdFile(race->course);
    o->model.more_pictures = 0;
    o->wait = 60;
    TaskSetEnd(LeapingModelEnd);
    TaskSetStep(LeapingModelWait);
}

/*
 * @routine 910BB890 LeapingModelWait
 * WHAT IT DOES: Waits, then starts a leap from one of the four places.
 * HOW: A leap takes 60 frames over the ground and starts at 0x300000 upward.
 * Entry: the task. Exit: nothing.
 */
void LeapingModelWait(Leaper *o) {
    s32 which;

    if (o->wait != 0) {
        o->wait--;
    } else {
        o->model.place = identity_matrix;
        which = RandomNext() & 3;
        o->step_x = (leap_ends[which].x - leap_starts[which].x) / 60;
        o->step_z = (leap_ends[which].z - leap_starts[which].z) / 60;
        o->heading = DirectionBetween(leap_ends[which].x, leap_ends[which].z, leap_starts[which].x, leap_starts[which].z);
        o->model.place.t.x = leap_starts[which].x;
        o->model.place.t.y = 0x243D1AC3;
        o->model.place.t.z = leap_starts[which].z;
        o->pace = SquareRootLong((s64)o->step_x * o->step_x + (s64)o->step_z * o->step_z);
        o->rise = 0x300000;
        TaskRunStep(LeapingModelLeap);
    }
}

/*
 * @routine 910BBA34 LeapingModelLeap
 * WHAT IT DOES: Leaps and draws the model.
 * HOW: Its nose follows the curve. It loses 0x19999 upward a frame; the leap is over when it falls quicker than it
 *   rose.
 * Entry: the task. Exit: nothing.
 */
void LeapingModelLeap(Leaper *o) {
    s32 i;

    TurnXY(&o->model.place, DirectionOfLine(o->rise, -o->pace), o->heading);
    o->model.place.t.x += o->step_x;
    o->model.place.t.z += o->step_z;
    o->model.place.t.y += o->rise;
    o->rise -= 0x19999;
    if (o->rise < -0x300000) {
        o->wait = leap_rests[RandomNext() & 7];
        TaskRunStep(LeapingModelWait);
    }
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &o->model);
    }
}

/*
 * @routine 910BBB18 LeapingModelEnd
 * WHAT IT DOES: Gives back the memory of the leaping model.
 * HOW: Frees the shapes and the pictures.
 * Entry: the task. Exit: nothing.
 */
void LeapingModelEnd(Leaper *o) {
    o->model.shapes = BlockFree(o->model.shapes);
    o->model.pictures = BlockFree(o->model.pictures);
}
