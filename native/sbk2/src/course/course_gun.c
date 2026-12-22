/* The thing of course 6 that shoots across the track when a rider
 * comes by, and the start of all that stands on that course. */
#include "course_things.h"

typedef struct Gun {
    /* 0x00 */ Model model;
    /* 0x3C */ s16 wait;
    /* 0x3E */ s16 step;
} Gun;
TASK_FITS(Gun);

/*
 * @routine 940BB808 CourseGunLoad
 * WHAT IT DOES: Loads the gun and puts it in its place.
 * HOW: It is ready after 300 steps.
 * Entry: the task. Exit: nothing.
 */
void CourseGunLoad(Gun *o) {
    Race *race;

    race = SceneMemory();
    o->model.shapes = CourseLoadPlainFile(race->course);
    o->model.pictures = CourseLoadThirdFile(race->course);
    o->model.paint = NULL;
    TurnY(&o->model.at, 0x6C0);
    o->model.at.t.x = 0xDD196FEA;
    o->model.at.t.y = 0x0ABD4CA3;
    o->model.at.t.z = 0xE270649E;
    o->wait = 300;
    o->step = 0;
    o->model.lists = CourseThirdRecord(race->course) + 11;
    TaskSetEnd(CourseGunEnd);
    TaskSetStep(CourseGunRun);
}

/*
 * @routine 940BB8B8 CourseGunRun
 * WHAT IT DOES: Shoots when a rider comes by and draws the gun.
 * HOW: Step 0 waits, step 1 watches the pieces of ground 0x60 to 0x65, step 2 shows the model that has just shot for
 *   24 steps. Direction and speed of the shot come from chance.
 * Entry: the task. Exit: nothing.
 */
void CourseGunRun(Gun *o) {
    Race *race;
    s32 heading;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0 && TickLast()) {
        switch (o->step) {
        case 0:
            o->wait--;
            if (o->wait == 0) {
                o->step++;
            }
            break;
        case 1:
            for (i = 0; i < race->rider_count; i++) {
                if (race->riders[i].ground_cell >= 0x60 && race->riders[i].ground_cell <= 0x65) {
                    o->model.lists = CourseThirdRecord(race->course) + 12;
                    heading = (RandomNext() - 0x60) * 3 + 0x6C0;
                    CourseGunShotFire(heading, (RandomNext() << 12) + 0x100000);
                    SoundAt(&o->model.at.t, 0x23);
                    o->wait = 24;
                    o->step++;
                    break;
                }
            }
            break;
        case 2:
            o->wait--;
            if (o->wait == 0) {
                o->step = 0;
                o->model.lists = CourseThirdRecord(race->course) + 11;
                o->wait = 20;
            }
            break;
        }
    }
    SeenModelShowAll(&o->model);
}

/*
 * @routine 940BBA60 CourseGunEnd
 * WHAT IT DOES: Gives back the memory of the gun.
 * HOW: Frees the shapes and the pictures.
 * Entry: the task. Exit: nothing.
 */
void CourseGunEnd(Gun *o) {
    o->model.shapes = BlockFree(o->model.shapes);
    o->model.pictures = BlockFree(o->model.pictures);
}

/*
 * @routine 940BBA98 SnatchersAndGunMake
 * WHAT IT DOES: Makes the five snatchers and the gun of course 6.
 * HOW: Each snatcher is told the first of its two places.
 * Entry: nothing. Exit: nothing.
 */
void SnatchersAndGunMake(void) {
    Snatcher *snatcher;
    s32 i;

    for (i = 0; i < 5; i++) {
        snatcher = TaskStart(SnatcherStart, 0, 0, 0x32);
        if (snatcher != NULL) {
            snatcher->spot = i * 2;
        }
    }
    TaskStart(CourseGunLoad, 0, 0, 0xC8);
}
