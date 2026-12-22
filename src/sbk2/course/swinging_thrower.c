/* The model of course 9 that turns to and fro over the track and
 * throws things at the riders. */
#include "sbk2.h"

/* a list of drawings for a model: solid, cut out, see-through */
typedef struct ModelParts {
    s32 pad00;
    Gfx *solid;
    Gfx *cut_out;
    Gfx *clear;
} ModelParts; /* 0x10 */

/* one piece of a model, as the drawing routines take it */
typedef struct Model {
    /* 0x00 */ Xform at;
    /* 0x20 */ ModelParts *parts;
    /* 0x24 */ void *shapes;
    /* 0x28 */ void *pictures;
    /* 0x2C */ s32 more_pictures;
    /* 0x30 */ Mtx *mtx;
    /* 0x34 */ u8 pad34[8];
} Model; /* 0x3C */

typedef struct Race {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *riders;
    /* 0x14 */ u8 pad14[0x4A];
    /* 0x5E */ u8 rider_count;
    /* 0x5F */ u8 pad5F[0x17];
    /* 0x76 */ u8 paused;
} Race;

typedef struct Thrower {
    /* 0x00 */ Model model;
    /* 0x3C */ Vec3i home;
    /* 0x48 */ s16 step;
    /* 0x4A */ s16 turn;
    /* 0x4C */ s16 bob;     /* an angle: how far it is in its rise and fall */
    /* 0x4E */ s16 rest;
    /* 0x50 */ s16 wait;    /* until the next throw */
} Thrower;

void TaskSetStep();
void TaskSetEnd();
u8 RandomNext(void);
void *CourseLoadPlainFile(s32 course);
void *CourseLoadThirdFile(s32 course);
ModelParts *CourseThirdRecord(s32 course);
void CourseShotFire(s32 kind, s16 turn, Vec3i *at);
s32 TouchPushByBall(Vec3i *at, s32 radius, Player *rider);
void SeenModelShow(s32 view, Model *model);
s32 Sine(s32 angle);
void TurnY(void *turn, u16 angle);
void SwingingThrowerRun(Thrower *o);
void SwingingThrowerEnd(Thrower *o);

/*
 * @routine 8B0BB8E8 SwingingThrowerLoad
 * WHAT IT DOES: Loads the swinging model and puts it in its place.
 * HOW: Its directions are counted from 0x2A0; it starts at one end of its swing.
 * Entry: the task. Exit: nothing.
 */
void SwingingThrowerLoad(Thrower *o) {
    o->model.shapes = CourseLoadPlainFile(9);
    o->model.pictures = CourseLoadThirdFile(9);
    o->model.more_pictures = 0;
    o->model.parts = &CourseThirdRecord(9)[9];
    o->home.x = 0xFD71ABE1;
    o->home.y = 0x1E37049C;
    o->home.z = 0xF61F3676;
    o->bob = 0;
    o->step = 0;
    o->turn = 0x400;
    o->rest = 15;
    o->wait = 30;
    TurnY(o, o->turn + 0x2A0);
    TaskSetEnd(SwingingThrowerEnd);
    TaskSetStep(SwingingThrowerRun);
}

/*
 * @routine 8B0BB9A4 SwingingThrowerRun
 * WHAT IT DOES: Swings the model from side to side, keeps riders off it and throws when one comes near.
 * HOW: It rests 15 frames at each end. It throws two things at a time, only when a rider is on the
 *   pieces of ground 0x38 to 0x3C; the time to the next throw comes from chance and stands still during rests.
 * Entry: the task. Exit: nothing.
 */
void SwingingThrowerRun(Thrower *o) {
    Race *race;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        switch (o->step) {
        case 0:
            o->rest--;
            if (o->rest != 0) {
                break;
            }
            o->step++;
        case 1:
            o->wait--;
            o->turn -= 0x10;
            if (o->turn != -0x400) {
                break;
            }
            o->step++;
            o->rest = 15;
        case 2:
            o->rest--;
            if (o->rest != 0) {
                break;
            }
            o->step++;
        case 3:
            o->wait--;
            o->turn += 0x10;
            if (o->turn != 0x400) {
                break;
            }
            o->step = 0;
            o->rest = 15;
            break;
        }
        o->bob += 0x40;
        for (i = 0; i < race->rider_count; i++) {
            TouchPushByBall(&o->model.at.t, 0x200000, &race->riders[i]);
        }
        TurnY(o, o->turn + 0x2A0);
        if (o->wait == 0) {
            o->wait = (RandomNext() & 0xF) + 0xF;
            for (i = 0; i < race->rider_count; i++) {
                if (race->riders[i].ground_cell >= 0x38 && race->riders[i].ground_cell <= 0x3C) {
                    break;
                }
            }
            if (i < race->rider_count) {
                CourseShotFire(0, o->turn + 0x2A0, &o->model.at.t);
                CourseShotFire(1, o->turn + 0x2A0, &o->model.at.t);
            }
        }
    }
    o->model.at.t = o->home;
    o->model.at.t.y += Sine(o->bob) * 448;
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &o->model);
    }
}

/*
 * @routine 8B0BBC2C SwingingThrowerEnd
 * WHAT IT DOES: Gives back the memory of the swinging model.
 * HOW: Frees its shapes and its pictures.
 * Entry: the task. Exit: nothing.
 */
void SwingingThrowerEnd(Thrower *o) {
    o->model.shapes = BlockFree(o->model.shapes);
    o->model.pictures = BlockFree(o->model.pictures);
}
