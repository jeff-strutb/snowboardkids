/* The gate at the goal, which each rider sees in his own view: it changes for his last lap. */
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
    /* 0x14 */ u8 pad14[0x1C];
    /* 0x30 */ u8 ground[0x14];    /* what the ground routines work on */
    /* 0x44 */ u8 pad44[0x18];
    /* 0x5C */ u8 course;
    /* 0x5D */ u8 pad5D[0x3];
    /* 0x60 */ u8 gates_to_start; /* goal gates that are not ready yet */
    /* 0x61 */ u8 pad61[0x13];
    /* 0x74 */ u8 laps;
} Race;

typedef struct GoalGate {
    /* 0x00 */ Model gate;
    /* 0x3C */ s32 rider;
    /* 0x40 */ s32 to_change; /* 1 until the last lap has begun */
} GoalGate;

void *TaskStart();
void TaskSetStep();
void TaskRunStep();
void TaskSetEnd();
void *CourseLoadPlainFile(s32 course);
void *CourseLoadThirdFile(s32 course);
ModelParts *CourseThirdRecord(s32 course);
s32 GroundChainEnd(void *ground, Vec3i *at);
void ModelShow();
void TurnY(void *m, u16 turn);
void GoalGateReady(GoalGate *o);
void GoalGateDraw(GoalGate *o);
void GoalGateFree(GoalGate *o);

/*
 * @routine 800457E0 GoalGateLoad
 * WHAT IT DOES: Sets up the goal gate for one rider.
 * HOW: The ground routines tell where the goal is and which way it faces.
 * Entry: the task, its rider filled in. Exit: nothing.
 */
void GoalGateLoad(GoalGate *o) {
    Race *race;

    race = SceneMemory();
    TurnY(&o->gate.at, GroundChainEnd(race->ground, &o->gate.at.t));
    o->gate.parts = &CourseThirdRecord(race->course)[3];
    o->gate.shapes = CourseLoadPlainFile(race->course);
    o->gate.pictures = CourseLoadThirdFile(race->course);
    o->gate.more_pictures = 0;
    o->to_change = 1;
    TaskSetEnd(GoalGateFree);
    TaskSetStep(GoalGateReady);
}

/*
 * @routine 80045878 GoalGateReady
 * WHAT IT DOES: Tells the race that this gate is loaded.
 * HOW: Takes one off the count of gates it waits for.
 * Entry: the task. Exit: the race's count.
 */
void GoalGateReady(GoalGate *o) {
    Race *race;

    race = SceneMemory();
    race->gates_to_start--;
    TaskRunStep(GoalGateDraw);
}

/*
 * @routine 800458AC GoalGateDraw
 * WHAT IT DOES: Draws the goal gate in its rider's view.
 * HOW: Once, when his lap number reaches the race's laps, it takes the other model.
 * Entry: the task. Exit: nothing.
 */
void GoalGateDraw(GoalGate *o) {
    Race *race;

    race = SceneMemory();
    if (o->to_change != 0 && race->riders[o->rider].lap == race->laps) {
        o->to_change--;
        o->gate.parts = &CourseThirdRecord(race->course)[4];
    }
    ModelShow(o->rider, &o->gate);
}

/*
 * @routine 8004592C GoalGateFree
 * WHAT IT DOES: Gives back the goal gate's model.
 * HOW: Frees its two files.
 * Entry: the task. Exit: nothing.
 */
void GoalGateFree(GoalGate *o) {
    o->gate.shapes = BlockFree(o->gate.shapes);
    o->gate.pictures = BlockFree(o->gate.pictures);
}

/*
 * @routine 80045964 GoalGateMake
 * WHAT IT DOES: Puts up the goal gate for one rider.
 * HOW: Makes its task.
 * Entry: the rider's number. Exit: nothing.
 */
void GoalGateMake(s32 rider) {
    GoalGate *o;

    o = TaskStart(GoalGateLoad, 0, 0, 0xD3);
    if (o != NULL) {
        o->rider = rider;
    }
}
