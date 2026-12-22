/* The gate at the goal, which each rider sees in his own view: it changes for his last lap. */
#include "sbk2.h"

typedef struct GoalGate {
    /* 0x00 */ Model gate;
    /* 0x3C */ s32 rider;
    /* 0x40 */ s32 to_change; /* 1 until the last lap has begun */
} GoalGate;
TASK_FITS(GoalGate);

/*
 * @routine 800457E0 GoalGateLoad
 * WHAT IT DOES: Sets up the goal gate for one rider.
 * HOW: The ground routines tell where the goal is and which way it faces.
 * Entry: the task, its rider filled in. Exit: nothing.
 */
void GoalGateLoad(GoalGate *o) {
    Race *race;

    race = SceneMemory();
    TurnY(&o->gate.at, GroundChainEnd(&race->ground, &o->gate.at.t));
    o->gate.lists = &CourseThirdRecord(race->course)[3];
    o->gate.shapes = CourseLoadPlainFile(race->course);
    o->gate.pictures = CourseLoadThirdFile(race->course);
    o->gate.paint = NULL;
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
 * HOW: Once, when his lap number reaches the race's last, it takes the other model.
 * Entry: the task. Exit: nothing.
 */
void GoalGateDraw(GoalGate *o) {
    Race *race;

    race = SceneMemory();
    if (o->to_change != 0 && race->riders[o->rider].lap == race->last_lap) {
        o->to_change--;
        o->gate.lists = &CourseThirdRecord(race->course)[4];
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
