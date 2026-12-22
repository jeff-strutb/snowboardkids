/* Six things on course 2 that hop to and fro between two places and
 * push riders away. */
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
    /* 0x14 */ u8 pad14[0x1C];
    /* 0x30 */ s32 ground[5];
    /* 0x44 */ u8 pad44[0x18];
    /* 0x5C */ u8 course;
    /* 0x5D */ u8 pad5D[0x1];
    /* 0x5E */ u8 rider_count;
    /* 0x5F */ u8 pad5F[0x17];
    /* 0x76 */ u8 paused;
} Race;

typedef struct Hopper {
    /* 0x00 */ Model model;
    /* 0x3C */ Vec3i at;        /* on the ground */
    /* 0x48 */ s32 height;      /* over the ground */
    /* 0x4C */ s32 rise;
    /* 0x50 */ s16 which;
    /* 0x52 */ s16 end;         /* the one it makes for, 0 or 1 */
    /* 0x54 */ s16 heading;
    /* 0x56 */ u16 cell;        /* the piece of ground it is on */
    /* 0x58 */ s16 wait;
    /* 0x5A */ s16 hops;        /* before it rests again */
} Hopper;

typedef struct HopperRoute {
    s32 cell;
    struct {
        s32 x, z;
    } ends[2];
} HopperRoute; /* 0x14 */

extern HopperRoute hopper_routes[];
extern Vec3i hopper_step_high;        /* a frame's way in high hops */
extern Vec3i hopper_step_low;        /* and in low ones */

void *TaskStart();
void TaskSetStep();
void TaskSetEnd();
void *CourseLoadPlainFile(s32 course);
void *CourseLoadThirdFile(s32 course);
u8 *CourseThirdRecord(s32 course);
void SeenModelShow(s32 view, Model *model);
void TaskRunStep();
void HitAskHardPush(Player *rider, Vec3i *at);
s32 TouchPushByBall(Vec3i *at, s32 radius, Player *rider);
u16 GroundCellFind(void *ground, u16 cell, Vec3i *at);
s32 GroundFloorHeight(void *ground, u16 cell, Vec3i *at);
void TurnY(Xform *m, u16 turn);
void PointTurnY(Vec3i *in, s16 turn, Vec3i *out);
s16 DirectionBetween(s32 x, s32 z, s32 from_x, s32 from_z);
u8 RandomNext(void);
void HopperRest(Hopper *o);
void HopperHopHigh(Hopper *o);
void HopperHopLow(Hopper *o);
void HopperEnd(Hopper *o);

/*
 * @routine 900BB2B0 HopperDraw
 * WHAT IT DOES: Draws a hopper.
 * HOW: Puts the model over its place on the ground by the height of its hop.
 * Entry: the hopper. Exit: nothing.
 */
void HopperDraw(Hopper *o) {
    s32 i;

    TurnY(&o->model.place, o->heading);
    o->model.place.t = o->at;
    o->model.place.t.y += o->height;
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &o->model);
    }
}

/*
 * @routine 900BB320 HopperPushRiders
 * WHAT IT DOES: Pushes riders away from a hopper.
 * HOW: A rider who touches it within 0xC0000 is thrown from the point halfway between them. The original's mistake:
 *   x of the hopper is taken off in all three directions, so height and z of that point are far off.
 * Entry: the hopper. Exit: nothing.
 */
void HopperPushRiders(Hopper *o) {
    Vec3i middle;
    Vec3i from;
    Race *race;
    Player *rider;
    s32 height;
    s32 i;

    race = SceneMemory();
    middle = o->at;
    height = middle.y + 0xC0000;
    middle.y = height + o->height;
    for (i = 0; i < race->rider_count; i++) {
        rider = &race->riders[i];
        if (TouchPushByBall(&middle, 0xC0000, rider) != 0) {
            from.x = (rider->place_x + rider->body_middle_x - middle.x) / 2 + middle.x;
            from.y = (rider->place_y + rider->body_middle_y - middle.x) / 2 + middle.y;
            from.z = (rider->place_z + rider->body_middle_z - middle.x) / 2 + middle.z;
            HitAskHardPush(&race->riders[i], &from);
        }
    }
}

/*
 * @routine 900BB454 HopperStart
 * WHAT IT DOES: Starts a hopper at the first end of its route.
 * HOW: The routes are in a table; it faces the second end and rests for a time of chance.
 * Entry: the task, its number filled in. Exit: nothing.
 */
void HopperStart(Hopper *o) {
    Race *race;

    race = SceneMemory();
    o->model.parts = CourseThirdRecord(race->course) + 9 * 0x10;
    o->model.shapes = CourseLoadPlainFile(race->course);
    o->model.pictures = CourseLoadThirdFile(race->course);
    o->model.more_pictures = 0;
    o->end = 1;
    o->cell = hopper_routes[o->which].cell;
    o->at.x = hopper_routes[o->which].ends[0].x;
    o->at.z = hopper_routes[o->which].ends[0].z;
    o->at.y = GroundFloorHeight(race->ground, o->cell, &o->at);
    o->heading = DirectionBetween(hopper_routes[o->which].ends[1].x, hopper_routes[o->which].ends[1].z, o->at.x, o->at.z);
    o->height = 0;
    o->rise = 0;
    o->wait = (RandomNext() >> 1) + 10;
    TaskSetEnd(HopperEnd);
    TaskRunStep(HopperRest);
}

/*
 * @routine 900BB598 HopperRest
 * WHAT IT DOES: A hopper rests, then chooses how it goes on.
 * HOW: By chance three high hops or six low ones.
 * Entry: the task. Exit: nothing.
 */
void HopperRest(Hopper *o) {
    Race *race;

    race = SceneMemory();
    if (o->wait == 0) {
        if (RandomNext() & 1) {
            o->height = 0;
            o->rise = 0x30000;
            o->hops = 3;
            TaskSetStep(HopperHopHigh);
        } else {
            o->height = 0;
            o->rise = 0x20000;
            o->hops = 6;
            TaskSetStep(HopperHopLow);
        }
    }
    if (race->paused == 0) {
        o->wait--;
        HopperPushRiders(o);
    }
    HopperDraw(o);
}

/*
 * @routine 900BB63C HopperHopHigh
 * WHAT IT DOES: A hopper goes high hops of its three towards the end it makes for.
 * HOW: Turns by at most 0x80 a frame. A hop starts at 0x30000 upward and loses 0x8000 a frame; after the last it
 *   rests for a time of chance. Near the end it makes for the other one. The original's mistake: the way left along z
 *   is put in y and what is tested as z is still the step of this frame, so only x counts.
 * Entry: the task. Exit: nothing.
 */
void HopperHopHigh(Hopper *o) {
    Vec3i way;
    Race *race;
    s16 turn;

    race = SceneMemory();
    if (race->paused == 0) {
        turn = DirectionBetween(hopper_routes[o->which].ends[o->end].x, hopper_routes[o->which].ends[o->end].z, o->at.x, o->at.z);
        turn = (turn - o->heading) & 0x1FFF;
        if (turn > 0x1000) {
            turn |= 0xE000;
        }
        if (turn > 0x80) {
            turn = 0x80;
        }
        if (turn < -0x80) {
            turn = -0x80;
        }
        o->heading += turn;
        PointTurnY(&hopper_step_high, o->heading, &way);
        o->at.x += way.x;
        o->at.z += way.z;
        o->cell = GroundCellFind(race->ground, o->cell, &o->at);
        o->at.y = GroundFloorHeight(race->ground, o->cell, &o->at);
        o->height += o->rise;
        o->rise -= 0x8000;
        if (o->height == 0) {
            o->hops--;
            if (o->hops == 0) {
                o->wait = (RandomNext() >> 1) + 10;
                TaskSetStep(HopperRest);
            } else {
                o->rise = 0x30000;
            }
        }
        way.x = hopper_routes[o->which].ends[o->end].x - o->at.x;
        way.y = hopper_routes[o->which].ends[o->end].z - o->at.z;
        if (way.x > -0x100000 && way.x < 0x100000 && way.z > -0x100000 && way.z < 0x100000) {
            o->end = (o->end + 1) & 1;
        }
        HopperPushRiders(o);
    }
    HopperDraw(o);
}

/*
 * @routine 900BB89C HopperHopLow
 * WHAT IT DOES: A hopper goes low hops of its six towards the end it makes for.
 * HOW: Turns by at most 0x80 a frame. A hop starts at 0x20000 upward and loses 0x8000 a frame; after the last it
 *   rests for a time of chance. Near the end it makes for the other one. The original's mistake: the way left along z
 *   is put in y and what is tested as z is still the step of this frame, so only x counts.
 * Entry: the task. Exit: nothing.
 */
void HopperHopLow(Hopper *o) {
    Vec3i way;
    Race *race;
    s16 turn;

    race = SceneMemory();
    if (race->paused == 0) {
        turn = DirectionBetween(hopper_routes[o->which].ends[o->end].x, hopper_routes[o->which].ends[o->end].z, o->at.x, o->at.z);
        turn = (turn - o->heading) & 0x1FFF;
        if (turn > 0x1000) {
            turn |= 0xE000;
        }
        if (turn > 0x80) {
            turn = 0x80;
        }
        if (turn < -0x80) {
            turn = -0x80;
        }
        o->heading += turn;
        PointTurnY(&hopper_step_low, o->heading, &way);
        o->at.x += way.x;
        o->at.z += way.z;
        o->cell = GroundCellFind(race->ground, o->cell, &o->at);
        o->at.y = GroundFloorHeight(race->ground, o->cell, &o->at);
        o->height += o->rise;
        o->rise -= 0x8000;
        if (o->height == 0) {
            o->hops--;
            if (o->hops == 0) {
                o->wait = (RandomNext() >> 1) + 10;
                TaskSetStep(HopperRest);
            } else {
                o->rise = 0x20000;
            }
        }
        way.x = hopper_routes[o->which].ends[o->end].x - o->at.x;
        way.y = hopper_routes[o->which].ends[o->end].z - o->at.z;
        if (way.x > -0x100000 && way.x < 0x100000 && way.z > -0x100000 && way.z < 0x100000) {
            o->end = (o->end + 1) & 1;
        }
        HopperPushRiders(o);
    }
    HopperDraw(o);
}

/*
 * @routine 900BBAFC HopperEnd
 * WHAT IT DOES: Gives back the memory of a hopper.
 * HOW: Frees the shapes and the pictures.
 * Entry: the task. Exit: nothing.
 */
void HopperEnd(Hopper *o) {
    o->model.shapes = BlockFree(o->model.shapes);
    o->model.pictures = BlockFree(o->model.pictures);
}

/*
 * @routine 900BBB34 HoppersMake
 * WHAT IT DOES: Makes the six hoppers.
 * HOW: Each is told its number.
 * Entry: nothing. Exit: nothing.
 */
void HoppersMake(void) {
    Hopper *hopper;
    s32 i;

    for (i = 0; i < 6; i++) {
        hopper = TaskStart(HopperStart, 0, 0, 0x32);
        if (hopper != NULL) {
            hopper->which = i;
        }
    }
}
