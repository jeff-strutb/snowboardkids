/* The posts of the lift: the one at the goal, the one at the top, and on
 * course 4 a turning piece above the first. */
#include "course_things.h"

typedef struct LiftGate {
    /* 0x00 */ Model goal;
    /* 0x3C */ Model top;
    /* 0x78 */ Model wheel;
    /* 0xB4 */ u16 wheel_turn;
} LiftGate;
TASK_FITS(LiftGate);

extern Vec3i lift_gate_offset; /* from the goal to the post */

/*
 * @routine 80046DCC LiftGateLoad
 * WHAT IT DOES: Sets up the lift's posts.
 * HOW: The first faces the goal, moved aside by a fixed step; the second is a copy of it at the top. Only course 4 has the wheel.
 * Entry: the task. Exit: nothing.
 */
void LiftGateLoad(LiftGate *o) {
    Vec3i at;
    Race *race;
    const CourseFacts *facts;
    s32 turn;

    race = SceneMemory();
    turn = GroundChainEnd(&race->ground, &at) + 0x800;
    facts = CourseFactsFind(race->course);
    o->goal.lists = CourseThirdRecord(race->course);
    o->goal.shapes = CourseLoadPlainFile(race->course);
    o->goal.pictures = CourseLoadThirdFile(race->course);
    o->goal.paint = NULL;
    turn += facts->end_turn;
    TurnY(&o->goal.at, turn);
    o->goal.at.t.y = at.y;
    PointTurn(&lift_gate_offset, &o->goal.at, &at);
    o->goal.at.t.x = facts->end_x + at.x;
    o->goal.at.t.z = facts->end_z + at.z;
    o->top = o->goal;
    o->top.lists = &CourseThirdRecord(race->course)[2];
    TurnY(&o->top.at, 0x1000);
    o->top.at.t = facts->top;
    if (race->course == 4) {
        o->wheel = o->goal;
        o->wheel.lists = &CourseThirdRecord(race->course)[9];
        o->wheel.at.t.y += 0xAB0000;
    }
    TaskSetEnd(LiftGateFree);
    TaskSetStep(LiftGateDraw);
}

/*
 * @routine 80046F44 LiftGateDraw
 * WHAT IT DOES: Draws the lift's posts in all four views.
 * HOW: On course 4 the wheel turns by 0x80 a step.
 * Entry: the task. Exit: nothing.
 */
void LiftGateDraw(LiftGate *o) {
    Race *race;
    s32 i;

    race = SceneMemory();
    for (i = 0; i < VIEWS; i++) {
        SeenModelShow(i, &o->goal);
        SeenModelShow(i, &o->top);
    }
    if (race->course == 4) {
        o->wheel_turn += TickPart(0x80);
        TurnY(&o->wheel.at, o->wheel_turn);
        for (i = 0; i < VIEWS; i++) {
            ModelShow(i, &o->wheel);
        }
    }
}

/*
 * @routine 80046FEC LiftGateFree
 * WHAT IT DOES: Gives back the model of the lift's posts.
 * HOW: Frees its two files.
 * Entry: the task. Exit: nothing.
 */
void LiftGateFree(LiftGate *o) {
    o->goal.shapes = BlockFree(o->goal.shapes);
    o->goal.pictures = BlockFree(o->goal.pictures);
}
