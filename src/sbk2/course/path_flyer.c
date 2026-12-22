/* A thing that flies along course 10 on one of three paths, over and
 * over, and knocks down the riders it meets. */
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

typedef struct PathPoint {
    /* 0x0 */ u8 last;
    /* 0x4 */ Vec3i at;
} PathPoint; /* 0x10 */

typedef struct Flyer {
    /* 0x00 */ Model model;
    /* 0x3C */ Xform flight;      /* where it goes, without its rolling */
    /* 0x5C */ PathPoint *path;
    /* 0x60 */ s32 pad60;
    /* 0x64 */ s16 pitch;
    /* 0x66 */ s16 heading;
    /* 0x68 */ s16 roll;
    /* 0x6A */ s16 point;         /* the one it makes for */
    /* 0x6C */ s16 cleared_at_start;
} Flyer;

typedef struct FlyerMaker {
    s16 wait;
    s16 path;
} FlyerMaker;

extern PathPoint flyer_path_first[];
extern PathPoint flyer_path_second[];
extern PathPoint flyer_path_third[];
extern Vec3i flyer_step;          /* its way in one frame */

void *TaskStart();
void TaskSetStep();
void TaskSetEnd();
void *CourseLoadPlainFile(s32 course);
void *CourseLoadThirdFile(s32 course);
u8 *CourseThirdRecord(s32 course);
void SeenModelShow(s32 view, Model *model);
void TaskEnd(void);
s32 TouchTestRider(Player *rider, Vec3i *at, s32 radius);
void HitAskByBoss(Player *rider);
void TurnY(Xform *m, u16 turn);
void TurnXY(Xform *m, u16 pitch, u16 turn);
void PointTurn(Vec3i *in, Xform *m, Vec3i *out);
void PointSeenFrom(Vec3i *in, Xform *m, Vec3i *out);
s32 LengthFlat(s32 x, s32 z);
s32 LengthOfLine(s32 x, s32 y, s32 z);
s16 DirectionOfLine(s32 x, s32 z);
s16 DirectionBetween(s32 x, s32 z, s32 from_x, s32 from_z);
void PathFlyerFly(Flyer *o);
void PathFlyerEnd(Flyer *o);
void PathFlyerMakerRun(FlyerMaker *o);

/*
 * @routine 8D0BB2B0 PathFlyerStart
 * WHAT IT DOES: Starts a flyer at the first point of its path.
 * HOW: Loads the model and turns it to the second point.
 * Entry: the task, its path filled in. Exit: nothing.
 */
void PathFlyerStart(Flyer *o) {
    Race *race;

    race = SceneMemory();
    o->model.parts = CourseThirdRecord(race->course) + 9 * 0x10;
    o->model.shapes = CourseLoadPlainFile(race->course);
    o->model.pictures = CourseLoadThirdFile(race->course);
    o->model.more_pictures = 0;
    o->point = 0;
    o->cleared_at_start = 0;
    o->flight.t = o->path[o->point].at;
    o->point++;
    o->pitch = 0;
    o->heading = DirectionBetween(o->path[o->point].at.x, o->path[o->point].at.z, o->flight.t.x, o->flight.t.z) & 0x1FFF;
    TurnY(&o->model.place, o->heading);
    TurnXY(&o->flight, o->pitch, o->heading);
    TaskSetEnd(PathFlyerEnd);
    TaskSetStep(PathFlyerFly);
}

/*
 * @routine 8D0BB3A0 PathFlyerFly
 * WHAT IT DOES: Flies along the path and knocks down the riders it meets.
 * HOW: Turns by at most 0x40 a frame in each direction to the next point and goes on to the one after it when it is
 *   within 0x60000. It is drawn 0x280000 above its path, rolling as it goes. It ends at the last point.
 * Entry: the task. Exit: nothing.
 */
void PathFlyerFly(Flyer *o) {
    Xform unused_turns[3];
    Vec3i step;
    Vec3i own;
    Vec3i unused_place;
    Race *race;
    s32 i;
    s16 turn;

    race = SceneMemory();
    if (race->paused == 0) {
        PointSeenFrom(&o->path[o->point].at, &o->flight, &own);
        turn = DirectionOfLine(-own.x, -own.z) & 0x1FFF;
        if (turn >= 0x1000) {
            turn |= 0xE000;
        }
        if (turn > 0x40) {
            turn = 0x40;
        }
        if (turn < -0x40) {
            turn = -0x40;
        }
        o->heading = (o->heading + turn) & 0x1FFF;
        turn = DirectionOfLine(own.y, -LengthFlat(own.x, own.z)) & 0x1FFF;
        if (turn >= 0x1000) {
            turn |= 0xE000;
        }
        if (turn > 0x40) {
            turn = 0x40;
        }
        if (turn < -0x40) {
            turn = -0x40;
        }
        o->pitch = (o->pitch + turn) & 0x1FFF;
        o->roll += 0x100;
        TurnXY(&o->model.place, o->roll, o->heading);
        TurnXY(&o->flight, o->pitch, o->heading);
        PointTurn(&flyer_step, &o->flight, &step);
        o->flight.t.x += step.x;
        o->flight.t.y += step.y;
        o->flight.t.z += step.z;
        if (LengthOfLine(o->flight.t.x - o->path[o->point].at.x, o->flight.t.y - o->path[o->point].at.y, o->flight.t.z - o->path[o->point].at.z) <= 0x60000) {
            if (o->path[o->point].last != 0) {
                TaskEnd();
                return;
            }
            o->point++;
        }
    }
    o->model.place.t = o->flight.t;
    o->model.place.t.y += 0x280000;
    if (race->paused == 0) {
        for (i = 0; i < race->rider_count; i++) {
            if (TouchTestRider(&race->riders[i], &o->model.place.t, 0x280000) != 0) {
                HitAskByBoss(&race->riders[i]);
            }
        }
    }
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &o->model);
    }
}

/*
 * @routine 8D0BB650 PathFlyerEnd
 * WHAT IT DOES: Gives back the memory of a flyer.
 * HOW: Frees the shapes and the pictures.
 * Entry: the task. Exit: nothing.
 */
void PathFlyerEnd(Flyer *o) {
    o->model.shapes = BlockFree(o->model.shapes);
    o->model.pictures = BlockFree(o->model.pictures);
}

/*
 * @routine 8D0BB688 PathFlyerMakerStart
 * WHAT IT DOES: Starts the task that makes the flyers.
 * HOW: The first comes after 120 frames, on the first path.
 * Entry: the task. Exit: nothing.
 */
void PathFlyerMakerStart(FlyerMaker *o) {
    o->wait = 120;
    o->path = 0;
    TaskSetStep(PathFlyerMakerRun);
}

/*
 * @routine 8D0BB6B4 PathFlyerMakerRun
 * WHAT IT DOES: Makes a flyer every 120 frames.
 * HOW: The three paths take turns.
 * Entry: the task. Exit: nothing.
 */
void PathFlyerMakerRun(FlyerMaker *o) {
    Race *race;
    Flyer *flyer;

    race = SceneMemory();
    if (race->paused == 0) {
        if (o->wait == 0) {
            flyer = TaskStart(PathFlyerStart, 0, 0, 0xD3);
            if (flyer != NULL) {
                switch (o->path) {
                case 0:
                    flyer->path = flyer_path_first;
                    break;
                case 1:
                    flyer->path = flyer_path_second;
                    break;
                case 2:
                    flyer->path = flyer_path_third;
                    break;
                }
                o->path++;
                if (o->path >= 3) {
                    o->path = 0;
                }
            }
            o->wait = 120;
        } else {
            o->wait--;
        }
    }
}
