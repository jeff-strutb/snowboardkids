/* A model that turns round in one place of course 12. */
#include "course_things.h"

typedef struct Wheel {
    /* 0x00 */ Model model;
    /* 0x3C */ s16 turn;
} Wheel;
TASK_FITS(Wheel);

/*
 * @routine 8E0BB2B0 WheelModelLoad
 * WHAT IT DOES: Loads the turning model and puts it in its place.
 * HOW: Its drawings follow the nine of the course itself. The course setup starts it when the course is number 12.
 * Entry: the task. Exit: nothing.
 */
void WheelModelLoad(Wheel *o) {
    Race *race;

    race = SceneMemory();
    o->model.lists = CourseThirdRecord(race->course) + 9;
    o->model.shapes = CourseLoadPlainFile(12);
    o->model.pictures = CourseLoadThirdFile(12);
    o->model.paint = NULL;
    o->model.at.t.x = 0x25990000;
    o->model.at.t.y = 0x1A2B0000;
    o->model.at.t.z = 0xF7A30000;
    TaskSetEnd(WheelModelEnd);
    TaskSetStep(WheelModelRun);
}

/*
 * @routine 8E0BB334 WheelModelRun
 * WHAT IT DOES: Turns the model and draws it.
 * HOW: A full turn takes 256 steps, also while the race is paused.
 * Entry: the task. Exit: nothing.
 */
void WheelModelRun(Wheel *o) {
    o->turn -= TickPart(0x20);
    TurnY(&o->model.at, o->turn);
    SeenModelShowAll(&o->model);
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
