/* The posts of the lift: the one at the goal, the one at the top, and on
 * course 4 a turning piece above the first. */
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

/* a course's fixed places */
typedef struct CoursePlace {
    /* 0x00 */ s32 lift_x;
    /* 0x04 */ s32 lift_z;
    /* 0x08 */ u16 lift_turn;
    /* 0x0C */ Vec3i top;    /* where the lift arrives */
} CoursePlace;

typedef struct Race {
    /* 0x00 */ u8 pad00[0x30];
    /* 0x30 */ u8 ground[0x14];    /* what the ground routines work on */
    /* 0x44 */ u8 pad44[0x18];
    /* 0x5C */ u8 course;
} Race;

typedef struct LiftGate {
    /* 0x00 */ Model goal;
    /* 0x3C */ Model top;
    /* 0x78 */ Model wheel;
    /* 0xB4 */ u16 wheel_turn;
} LiftGate;

extern Vec3i lift_gate_offset; /* from the goal to the post */

void TaskSetStep();
void TaskSetEnd();
CoursePlace *CourseFactsFind(s32 course);
void *CourseLoadPlainFile(s32 course);
void *CourseLoadThirdFile(s32 course);
ModelParts *CourseThirdRecord(s32 course);
s32 GroundChainEnd(void *ground, Vec3i *at);
void ModelShow();
void SeenModelShow();
void TurnY(void *m, u16 turn);
void PointTurn(void *v, void *m, void *to);
void LiftGateDraw(LiftGate *o);
void LiftGateFree(LiftGate *o);

/*
 * @routine 80046DCC LiftGateLoad
 * WHAT IT DOES: Sets up the lift's posts.
 * HOW: The first faces the goal, moved aside by a fixed step; the second is a copy of it at the top. Only course 4 has the wheel.
 * Entry: the task. Exit: nothing.
 */
void LiftGateLoad(LiftGate *o) {
    Vec3i at;
    Race *race;
    CoursePlace *place;
    s32 turn;

    race = SceneMemory();
    turn = GroundChainEnd(race->ground, &at) + 0x800;
    place = CourseFactsFind(race->course);
    o->goal.parts = CourseThirdRecord(race->course);
    o->goal.shapes = CourseLoadPlainFile(race->course);
    o->goal.pictures = CourseLoadThirdFile(race->course);
    o->goal.more_pictures = 0;
    turn += place->lift_turn;
    TurnY(&o->goal.at, turn);
    o->goal.at.t.y = at.y;
    PointTurn(&lift_gate_offset, &o->goal.at, &at);
    o->goal.at.t.x = place->lift_x + at.x;
    o->goal.at.t.z = place->lift_z + at.z;
    o->top = o->goal;
    o->top.parts = &CourseThirdRecord(race->course)[2];
    TurnY(&o->top.at, 0x1000);
    o->top.at.t.x = place->top.x;
    o->top.at.t.y = place->top.y;
    o->top.at.t.z = place->top.z;
    if (race->course == 4) {
        o->wheel = o->goal;
        o->wheel.parts = &CourseThirdRecord(race->course)[9];
        o->wheel.at.t.y += 0xAB0000;
    }
    TaskSetEnd(LiftGateFree);
    TaskSetStep(LiftGateDraw);
}

/*
 * @routine 80046F44 LiftGateDraw
 * WHAT IT DOES: Draws the lift's posts in all four views.
 * HOW: On course 4 the wheel turns by 0x80 a frame.
 * Entry: the task. Exit: nothing.
 */
void LiftGateDraw(LiftGate *o) {
    Race *race;
    s32 i;

    race = SceneMemory();
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &o->goal);
        SeenModelShow(i, &o->top);
    }
    if (race->course == 4) {
        o->wheel_turn += 0x80;
        TurnY(&o->wheel.at, o->wheel_turn);
        for (i = 0; i < 4; i++) {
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
