/* The things that hop across the slope of one course and push riders over. They
 * come one after another on four ways, some with high hops, some with low
 * and quick ones. */
#include "sbk2.h"

/* A model that stands somewhere, as the course's drawing takes it. */
typedef struct Body {
    /* 0x00 */ Xform place;
    /* 0x20 */ u8 *model;
    /* 0x24 */ void *shapes;    /* the model's file */
    /* 0x28 */ void *pictures;  /* its textures' file */
    /* 0x2C */ s32 more_pictures;
    /* 0x30 */ s32 matrix;      /* made when it is first drawn in a frame */
    /* 0x34 */ s32 pad34;
    /* 0x38 */ s32 pad38;
} Body; /* 0x3C */

typedef struct Race {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *riders;
    /* 0x14 */ u8 pad14[0x1C];
    /* 0x30 */ s32 ground[5];
    /* 0x44 */ u8 pad44[0x18];
    /* 0x5C */ u8 course;
    /* 0x5D */ u8 pad5D;
    /* 0x5E */ u8 rider_count;
    /* 0x5F */ u8 pad5F[0x17];
    /* 0x76 */ u8 paused;
} Race;

typedef struct { s32 x, z; } FlatPoint;

/* A way across the slope. */
typedef struct Way {
    /* 0x00 */ s32 cell;           /* the ground cell it starts on */
    /* 0x04 */ FlatPoint ends[2];
} Way; /* 0x14 */

typedef struct Roller {
    /* 0x00 */ Body body;
    /* 0x3C */ Vec3i at;       /* on the ground */
    /* 0x48 */ s32 hop;        /* how high above it */
    /* 0x4C */ s32 hop_speed;
    /* 0x50 */ s16 way;
    /* 0x52 */ s16 end;        /* the end it goes to */
    /* 0x54 */ s16 turn;
    /* 0x56 */ u16 cell;
} Roller;

typedef struct RollerMaker {
    /* 0x0 */ s16 way;
    /* 0x2 */ s16 wait;
} RollerMaker;

extern Way roller_ways[4];
extern Vec3i roller_step_high;    /* a step straight on, for the high hops */
extern Vec3i roller_step_low;    /* the faster one, for the low hops */

void *TaskStart(void (*update)(), u8 kind, u8 id, u8 priority);
void TaskSetStep(void (*update)());
void TaskSetEnd(void (*on_end)());
void TaskEnd(void);
void *CourseLoadPlainFile(s32 course);
void *CourseLoadThirdFile(s32 course);
u8 *CourseThirdRecord(s32 course);
void HitAskHardPush(Player *rider, Vec3i *at);
s32 TouchPushByBall(Vec3i *at, s32 radius, Player *rider);
u16 GroundCellFind(void *ground, u16 cell, Vec3i *at);
s32 GroundFloorHeight(void *ground, u16 cell, Vec3i *at);
void SeenModelShow(s32 view, Body *body);
void TurnY(Xform *m, u16 turn);
void PointTurnY(Vec3i *in, s16 turn, Vec3i *out);
s16 DirectionBetween(s32 x, s32 z, s32 from_x, s32 from_z);
u8 RandomNext(void);

void RollerRunHigh(Roller *roller);
void RollerRunLow(Roller *roller);
void RollerEnd(Roller *roller);
void RollerMakerRun(RollerMaker *maker);

/*
 * @routine 870BB2B0 RollerDraw
 * WHAT IT DOES: Draws a roller in the four views.
 * HOW: Its place is the ground's with the hop on top.
 * Entry: the roller. Exit: nothing.
 */
void RollerDraw(Roller *roller) {
    s32 i;

    TurnY(&roller->body.place, roller->turn);
    roller->body.place.t = roller->at;
    roller->body.place.t.y += roller->hop;
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &roller->body);
    }
}

/*
 * @routine 870BB320 RollerHitRiders
 * WHAT IT DOES: Lets a roller knock over the riders it touches.
 * HOW: Tries a ball of radius 0x1C0000 whose middle is as high. The place of the hit is meant to lie half way between the two, but all three parts are reckoned from the ball's x.
 * Entry: the roller. Exit: nothing.
 */
void RollerHitRiders(Roller *roller) {
    Race *race;
    Vec3i middle;
    Vec3i hit;
    Player *rider;
    s32 i;

    race = SceneMemory();
    middle = roller->at;
    middle.y += roller->hop + 0x1C0000;
    for (i = 0; i < race->rider_count; i++) {
        rider = &race->riders[i];
        if (TouchPushByBall(&middle, 0x1C0000, rider) != 0) {
            hit.x = (rider->place_x + rider->body_middle_x - middle.x) / 2 + middle.x;
            hit.y = (rider->place_y + rider->body_middle_y - middle.x) / 2 + middle.y;
            hit.z = (rider->place_z + rider->body_middle_z - middle.x) / 2 + middle.z;
            HitAskHardPush(&race->riders[i], &hit);
        }
    }
}

/*
 * @routine 870BB454 RollerSetUp
 * WHAT IT DOES: Sets up a roller at the start of its way.
 * HOW: Seven of ten hop high, the others low and fast.
 * Entry: the roller, its way set. Exit: nothing.
 */
void RollerSetUp(Roller *roller) {
    Race *race;

    race = SceneMemory();
    roller->body.model = CourseThirdRecord(race->course) + 0x90;
    roller->body.shapes = CourseLoadPlainFile(race->course);
    roller->body.pictures = CourseLoadThirdFile(race->course);
    roller->body.more_pictures = 0;
    roller->end = 1;
    roller->cell = roller_ways[roller->way].cell;
    roller->at.x = roller_ways[roller->way].ends[0].x;
    roller->at.z = roller_ways[roller->way].ends[0].z;
    roller->at.y = GroundFloorHeight(race->ground, roller->cell, &roller->at);
    roller->turn = DirectionBetween(roller_ways[roller->way].ends[1].x, roller_ways[roller->way].ends[1].z, roller->at.x, roller->at.z);
    roller->hop = 0;
    roller->hop_speed = 0;
    TaskSetEnd(RollerEnd);
    if (RandomNext() < 0xB3) {
        roller->hop = 0;
        roller->hop_speed = 0x40000;
        TaskSetStep(RollerRunHigh);
    } else {
        roller->hop = 0;
        roller->hop_speed = 0x18000;
        TaskSetStep(RollerRunLow);
    }
}

/*
 * @routine 870BB5BC RollerRunHigh
 * WHAT IT DOES: Rolls a roller with high hops across the course.
 * HOW: Turns at most 0x80 a frame to the end of its way, steps along the way it looks, and follows the ground with a hop on top that starts anew when it is down. It ends within 16 units of the end on x and on z; the distance on z is stored in the step's y by mistake, so z is judged by the step's own z, which is always small.
 * Entry: the task. Exit: nothing.
 */
void RollerRunHigh(Roller *roller) {
    Race *race;
    Vec3i step;
    s16 turn;

    race = SceneMemory();
    if (race->paused == 0) {
        turn = DirectionBetween(roller_ways[roller->way].ends[roller->end].x, roller_ways[roller->way].ends[roller->end].z, roller->at.x, roller->at.z);
        turn = (turn - roller->turn) & 0x1FFF;
        if (turn > 0x1000) {
            turn |= 0xE000;
        }
        if (turn > 0x80) {
            turn = 0x80;
        }
        if (turn < -0x80) {
            turn = -0x80;
        }
        roller->turn += turn;
        PointTurnY(&roller_step_high, roller->turn, &step);
        roller->at.x += step.x;
        roller->at.z += step.z;
        roller->cell = GroundCellFind(race->ground, roller->cell, &roller->at);
        roller->at.y = GroundFloorHeight(race->ground, roller->cell, &roller->at);
        roller->hop += roller->hop_speed;
        roller->hop_speed -= 0x8000;
        if (roller->hop == 0) {
            roller->hop_speed = 0x40000;
        }
        step.x = roller_ways[roller->way].ends[roller->end].x - roller->at.x;
        step.y = roller_ways[roller->way].ends[roller->end].z - roller->at.z;
        if (step.x > -0x100000 && step.x < 0x100000 && step.z > -0x100000 && step.z < 0x100000) {
            TaskEnd();
        }
        RollerHitRiders(roller);
    }
    RollerDraw(roller);
}

/*
 * @routine 870BB7D4 RollerRunLow
 * WHAT IT DOES: Rolls a roller with low hops, twice as fast, across the course.
 * HOW: Turns at most 0x80 a frame to the end of its way, steps along the way it looks, and follows the ground with a hop on top that starts anew when it is down. It ends within 16 units of the end on x and on z; the distance on z is stored in the step's y by mistake, so z is judged by the step's own z, which is always small.
 * Entry: the task. Exit: nothing.
 */
void RollerRunLow(Roller *roller) {
    Race *race;
    Vec3i step;
    s16 turn;

    race = SceneMemory();
    if (race->paused == 0) {
        turn = DirectionBetween(roller_ways[roller->way].ends[roller->end].x, roller_ways[roller->way].ends[roller->end].z, roller->at.x, roller->at.z);
        turn = (turn - roller->turn) & 0x1FFF;
        if (turn > 0x1000) {
            turn |= 0xE000;
        }
        if (turn > 0x80) {
            turn = 0x80;
        }
        if (turn < -0x80) {
            turn = -0x80;
        }
        roller->turn += turn;
        PointTurnY(&roller_step_low, roller->turn, &step);
        roller->at.x += step.x;
        roller->at.z += step.z;
        roller->cell = GroundCellFind(race->ground, roller->cell, &roller->at);
        roller->at.y = GroundFloorHeight(race->ground, roller->cell, &roller->at);
        roller->hop += roller->hop_speed;
        roller->hop_speed -= 0x8000;
        if (roller->hop == 0) {
            roller->hop_speed = 0x18000;
        }
        step.x = roller_ways[roller->way].ends[roller->end].x - roller->at.x;
        step.y = roller_ways[roller->way].ends[roller->end].z - roller->at.z;
        if (step.x > -0x100000 && step.x < 0x100000 && step.z > -0x100000 && step.z < 0x100000) {
            TaskEnd();
        }
        RollerHitRiders(roller);
    }
    RollerDraw(roller);
}

/*
 * @routine 870BB9F0 RollerEnd
 * WHAT IT DOES: Ends a roller.
 * HOW: Gives the model's two files back.
 * Entry: the task. Exit: nothing.
 */
void RollerEnd(Roller *roller) {
    roller->body.shapes = BlockFree(roller->body.shapes);
    roller->body.pictures = BlockFree(roller->body.pictures);
}

/*
 * @routine 870BBA28 RollerMakerSetUp
 * WHAT IT DOES: Sets up the task that sends the rollers.
 * HOW: The first comes on the first way after 20 frames.
 * Entry: the task. Exit: nothing.
 */
void RollerMakerSetUp(RollerMaker *maker) {
    maker->way = 0;
    maker->wait = 20;
    TaskSetStep(RollerMakerRun);
}

/*
 * @routine 870BBA54 RollerMakerRun
 * WHAT IT DOES: Sends the rollers, one after another.
 * HOW: The four ways take turns, 20 to 35 frames apart.
 * Entry: the task. Exit: nothing.
 */
void RollerMakerRun(RollerMaker *maker) {
    Race *race;
    Roller *roller;

    race = SceneMemory();
    if (race->paused == 0) {
        if (maker->wait == 0) {
            roller = TaskStart(RollerSetUp, 0, 0, 0x32);
            if (roller != NULL) {
                roller->way = maker->way;
            }
            maker->way++;
            if (maker->way == 4) {
                maker->way = 0;
            }
            maker->wait = (RandomNext() & 0xF) + 20;
        } else {
            maker->wait--;
        }
    }
}
