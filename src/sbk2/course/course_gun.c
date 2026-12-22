/* The thing of course 6 that shoots across the track when a rider
 * comes by, and the start of all that stands on that course. */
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
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *riders;
    /* 0x14 */ u8 pad14[0x48];
    /* 0x5C */ u8 course;
    /* 0x5D */ u8 pad5D[0x1];
    /* 0x5E */ u8 rider_count;
    /* 0x5F */ u8 pad5F[0x17];
    /* 0x76 */ u8 paused;
} Race;

typedef struct Gun {
    /* 0x00 */ Model model;
    /* 0x3C */ s16 wait;
    /* 0x3E */ s16 step;
} Gun;

/* one of the five things with an arm; the rest of its record is its own */
typedef struct Snatcher {
    /* 0x00 */ u8 pad00[0xA6];
    /* 0xA6 */ s16 spot;
} Snatcher;

void *TaskStart();
void TaskSetStep();
void TaskSetEnd();
void *CourseLoadPlainFile(s32 course);
void *CourseLoadThirdFile(s32 course);
u8 *CourseThirdRecord(s32 course);
void SeenModelShow(s32 view, Model *model);
void CourseGunShotFire(s32 heading, s32 speed);
void SoundAt(Vec3i *at, s32 sound);
void TurnY(Xform *m, u16 turn);
u8 RandomNext(void);
void SnatcherStart(Snatcher *o);
void CourseGunRun(Gun *o);
void CourseGunEnd(Gun *o);

/*
 * @routine 940BB808 CourseGunLoad
 * WHAT IT DOES: Loads the gun and puts it in its place.
 * HOW: It is ready after 300 frames.
 * Entry: the task. Exit: nothing.
 */
void CourseGunLoad(Gun *o) {
    Race *race;

    race = SceneMemory();
    o->model.shapes = CourseLoadPlainFile(race->course);
    o->model.pictures = CourseLoadThirdFile(race->course);
    o->model.more_pictures = 0;
    TurnY(&o->model.place, 0x6C0);
    o->model.place.t.x = 0xDD196FEA;
    o->model.place.t.y = 0x0ABD4CA3;
    o->model.place.t.z = 0xE270649E;
    o->wait = 300;
    o->step = 0;
    o->model.parts = CourseThirdRecord(race->course) + 11 * 0x10;
    TaskSetEnd(CourseGunEnd);
    TaskSetStep(CourseGunRun);
}

/*
 * @routine 940BB8B8 CourseGunRun
 * WHAT IT DOES: Shoots when a rider comes by and draws the gun.
 * HOW: Step 0 waits, step 1 watches the pieces of ground 0x60 to 0x65, step 2 shows the model that has just shot for
 *   24 frames. Direction and speed of the shot come from chance.
 * Entry: the task. Exit: nothing.
 */
void CourseGunRun(Gun *o) {
    Race *race;
    s32 heading;
    s32 i;

    race = SceneMemory();
    switch (o->step) {
    case 0:
        if (race->paused == 0) {
            o->wait--;
            if (o->wait == 0) {
                o->step++;
            }
        }
        break;
    case 1:
        if (race->paused == 0) {
            for (i = 0; i < race->rider_count; i++) {
                if (race->riders[i].ground_cell >= 0x60 && race->riders[i].ground_cell <= 0x65) {
                    o->model.parts = CourseThirdRecord(race->course) + 12 * 0x10;
                    heading = (RandomNext() - 0x60) * 3 + 0x6C0;
                    CourseGunShotFire(heading, (RandomNext() << 12) + 0x100000);
                    SoundAt(&o->model.place.t, 0x23);
                    o->wait = 24;
                    o->step++;
                    break;
                }
            }
        }
        break;
    case 2:
        if (race->paused == 0) {
            o->wait--;
            if (o->wait == 0) {
                o->step = 0;
                o->model.parts = CourseThirdRecord(race->course) + 11 * 0x10;
                o->wait = 20;
            }
        }
        break;
    }
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &o->model);
    }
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

    snatcher = TaskStart(SnatcherStart, 0, 0, 0x32);
    if (snatcher != NULL) {
        snatcher->spot = 0;
    }
    snatcher = TaskStart(SnatcherStart, 0, 0, 0x32);
    if (snatcher != NULL) {
        snatcher->spot = 2;
    }
    snatcher = TaskStart(SnatcherStart, 0, 0, 0x32);
    if (snatcher != NULL) {
        snatcher->spot = 4;
    }
    snatcher = TaskStart(SnatcherStart, 0, 0, 0x32);
    if (snatcher != NULL) {
        snatcher->spot = 6;
    }
    snatcher = TaskStart(SnatcherStart, 0, 0, 0x32);
    if (snatcher != NULL) {
        snatcher->spot = 8;
    }
    TaskStart(CourseGunLoad, 0, 0, 0xC8);
}
