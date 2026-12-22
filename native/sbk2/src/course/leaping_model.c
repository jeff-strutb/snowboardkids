/* A thing of course 0 that leaps out of one of four places after rests
 * of chance. */
#include "course_things.h"

typedef struct Leaper {
    /* 0x00 */ Model model;
    /* 0x3C */ s32 rise;        /* its speed upward */
    /* 0x40 */ s32 step_x;
    /* 0x44 */ s32 step_z;
    /* 0x48 */ s32 pace;        /* over the ground */
    /* 0x4C */ s16 wait;
    /* 0x4E */ s16 heading;
} Leaper;
TASK_FITS(Leaper);

extern FloorSpot leap_starts[];  /* where the four leaps start */
extern FloorSpot leap_ends[];  /* and where they end */
extern u16 leap_rests[];        /* the rests */

/*
 * @routine 910BB814 LeapingModelLoad
 * WHAT IT DOES: Loads the leaping model.
 * HOW: The first leap comes after 60 steps.
 * Entry: the task. Exit: nothing.
 */
void LeapingModelLoad(Leaper *o) {
    Race *race;

    race = SceneMemory();
    o->model.lists = CourseThirdRecord(race->course) + 11;
    o->model.shapes = CourseLoadPlainFile(race->course);
    o->model.pictures = CourseLoadThirdFile(race->course);
    o->model.paint = NULL;
    o->wait = 60;
    TaskSetEnd(LeapingModelEnd);
    TaskSetStep(LeapingModelWait);
}

/*
 * @routine 910BB890 LeapingModelWait
 * WHAT IT DOES: Waits, then starts a leap from one of the four places.
 * HOW: A leap takes 60 steps over the ground and starts at 0x300000 upward.
 * Entry: the task. Exit: nothing.
 */
void LeapingModelWait(Leaper *o) {
    s32 which;

    if (!TickWhole()) {     /* nothing is seen of it */
        return;
    }
    if (o->wait != 0) {
        o->wait--;
    } else {
        o->model.at = identity_matrix;
        which = RandomNext() & 3;
        o->step_x = (leap_ends[which].x - leap_starts[which].x) / 60;
        o->step_z = (leap_ends[which].z - leap_starts[which].z) / 60;
        o->heading = DirectionBetween(leap_ends[which].x, leap_ends[which].z, leap_starts[which].x, leap_starts[which].z);
        o->model.at.t.x = leap_starts[which].x;
        o->model.at.t.y = 0x243D1AC3;
        o->model.at.t.z = leap_starts[which].z;
        o->pace = SquareRootLong((s64)o->step_x * o->step_x + (s64)o->step_z * o->step_z);
        o->rise = 0x300000;
        DrawCut(&o->model);
        TaskRunStep(LeapingModelLeap);
    }
}

/*
 * @routine 910BBA34 LeapingModelLeap
 * WHAT IT DOES: Leaps and draws the model.
 * HOW: Its nose follows the curve. It loses 0x19999 upward a step; the leap is over when it falls quicker than it
 *   rose.
 * Entry: the task. Exit: nothing.
 */
void LeapingModelLeap(Leaper *o) {
    TurnXY(&o->model.at, DirectionOfLine(o->rise, -o->pace), o->heading);
    o->model.at.t.x += TickPart(o->step_x);
    o->model.at.t.z += TickPart(o->step_z);
    o->model.at.t.y += TickPart(o->rise);
    if (TickLast()) {
        o->rise -= 0x19999;
        if (o->rise < -0x300000) {
            o->wait = leap_rests[RandomNext() & 7];
            TaskRunStep(LeapingModelWait);
        }
    }
    SeenModelShowAll(&o->model);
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
