/* A thing that swings and sounds in one place of course 4 and pushes
 * riders with its lower end. */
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
    /* 0x5D */ u8 pad5D[0x19];
    /* 0x76 */ u8 paused;
} Race;

typedef struct Bell {
    /* 0x00 */ Model model;
    /* 0x3C */ s16 angle;     /* how far it is in its swing */
    /* 0x40 */ Vec3i end;     /* the lower end, seen from where it hangs */
} Bell;

void TaskSetStep();
void TaskSetEnd();
void *CourseLoadPlainFile(s32 course);
void *CourseLoadThirdFile(s32 course);
u8 *CourseThirdRecord(s32 course);
void SeenModelShow(s32 view, Model *model);
void SoundAt(Vec3i *at, s32 sound);
void TouchPushByBar(Vec3i *at, s32 radius, s32 height, s32 way);
s32 Sine(s32 angle);
void TurnZY(Xform *m, u16 pitch, u16 turn);
void PointThroughXform(Vec3i *in, Xform *m, Vec3i *out);
void SwingingBellRun(Bell *o);
void SwingingBellEnd(Bell *o);

/*
 * @routine 920BB2B0 SwingingBellLoad
 * WHAT IT DOES: Loads the swinging thing and hangs it in its place.
 * HOW: Its lower end is 0x1960000 below. The course setup starts it on course 4.
 * Entry: the task. Exit: nothing.
 */
void SwingingBellLoad(Bell *o) {
    Vec3i unused;
    Race *race;

    race = SceneMemory();
    o->model.parts = CourseThirdRecord(race->course) + 10 * 0x10;
    o->model.shapes = CourseLoadPlainFile(race->course);
    o->model.pictures = CourseLoadThirdFile(race->course);
    o->model.more_pictures = 0;
    o->model.place.t.x = 0x03E90000;
    o->model.place.t.y = 0x1D500000;
    o->model.place.t.z = 0xF8460000;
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
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        o->angle += 0x40;
    }
    TurnZY(&o->model.place, Sine(o->angle) >> 4, 0xF800);
    PointThroughXform(&o->end, &o->model.place, &end);
    TouchPushByBar(&end, 0x500000, 0x100000, -0x800);
    if (race->paused == 0) {
        if ((o->angle & 0xFFF) == 0) {
            SoundAt(&end, 0x27);
        }
    }
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &o->model);
    }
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
