/* A thing that swings and sounds in one place of course 4 and pushes
 * riders with its lower end. */
#include "course_things.h"

typedef struct Bell {
    /* 0x00 */ Model model;
    /* 0x3C */ s16 angle;     /* how far it is in its swing */
    /* 0x40 */ Vec3i end;     /* the lower end, seen from where it hangs */
} Bell;
TASK_FITS(Bell);

/*
 * @routine 920BB2B0 SwingingBellLoad
 * WHAT IT DOES: Loads the swinging thing and hangs it in its place.
 * HOW: Its lower end is 0x1960000 below. The course setup starts it on course 4.
 * Entry: the task. Exit: nothing.
 */
void SwingingBellLoad(Bell *o) {
    Race *race;

    race = SceneMemory();
    o->model.lists = CourseThirdRecord(race->course) + 10;
    o->model.shapes = CourseLoadPlainFile(race->course);
    o->model.pictures = CourseLoadThirdFile(race->course);
    o->model.paint = NULL;
    o->model.at.t.x = 0x03E90000;
    o->model.at.t.y = 0x1D500000;
    o->model.at.t.z = 0xF8460000;
    o->angle = 0;
    o->end.z = 0;
    o->end.x = 0;
    o->end.y = 0xFE6A0000;
    TaskSetEnd(SwingingBellEnd);
    TaskSetStep(SwingingBellRun);
}

/*
 * @routine 920BB350 SwingingBellRun
 * WHAT IT DOES: Swings, pushes riders with the lower end and draws it.
 * HOW: It swings by a sixteenth of a sine; it sounds each time it goes through the middle.
 * Entry: the task. Exit: nothing.
 */
void SwingingBellRun(Bell *o) {
    Vec3i end;
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        o->angle += TickPart(0x40);
    }
    TurnZY(&o->model.at, Sine(o->angle) >> 4, 0xF800);
    PointThroughXform(&o->end, &o->model.at, &end);
    TouchPushByBar(&end, 0x500000, 0x100000, -0x800);
    if (race->paused == 0) {
        if ((o->angle & 0xFFF) == 0) {
            SoundAt(&end, 0x27);
        }
    }
    SeenModelShowAll(&o->model);
}

/*
 * @routine 920BB420 SwingingBellEnd
 * WHAT IT DOES: Gives back the memory of the swinging thing.
 * HOW: Frees the shapes and the pictures.
 * Entry: the task. Exit: nothing.
 */
void SwingingBellEnd(Bell *o) {
    o->model.shapes = BlockFree(o->model.shapes);
    o->model.pictures = BlockFree(o->model.pictures);
}
