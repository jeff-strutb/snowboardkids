/* The shot for course 13: it flies as the others do, but only cares for the
 * targets that stand there. */
#include "sbk2.h"

typedef struct Race {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *riders;
    /* 0x14 */ u8 pad14[0x1C];
    /* 0x30 */ s32 ground[5]; /* the course's ground */
    /* 0x44 */ void *shot_model;
    /* 0x48 */ Vec3i *spots;  /* places on riders and course things */
    /* 0x4C */ u8 pad4C[0x2A];
    /* 0x76 */ u8 paused;
    /* 0x77 */ u8 pad77[0xF];
    /* 0x86 */ u8 sharp_turns; /* shots that follow a rider turn faster */
} Race;

/* A shot on its way. */
typedef struct Shot {
    /* 0x00 */ void *model;
    /* 0x04 */ Vec3i at;
    /* 0x10 */ u8 picture[0x10];
    /* 0x20 */ void *sheet;
    /* 0x24 */ Vec3i speed;
    /* 0x30 */ Vec3i pull;
    /* 0x3C */ s32 pad3C;
    /* 0x40 */ u16 cell;      /* the ground cell it is over */
    /* 0x42 */ s16 owner;     /* the rider it does not hit, -1 for none */
    /* 0x44 */ s16 way;
    /* 0x46 */ s16 turn_limit;
    /* 0x48 */ s16 life;
    /* 0x4A */ s16 side;
    /* 0x4C */ s16 thrower;   /* who shouts when it hits */
    /* 0x4E */ s8 ended;
} Shot; /* 0x50 */

#define RIDER_XFORM(rider, offset) ((Xform *)((u8 *)(rider) + (offset)))

s32 TargetBoardsHitTest(Vec3i *at, s32 radius);
void SeekingShotEnd(Shot *shot);
void TargetShotSetUp(Shot *shot);
void TargetShotLaunch(Shot *shot);
void TargetShotFly(Shot *shot);

Shot *TaskStart(void (*update)(), u8 kind, u8 id, u8 priority);
void TaskSetStep(void (*update)());
void TaskRunStep(void (*update)());
void TaskSetEnd(void (*on_end)());
void TaskEnd(void);
void *EffectPicturesLoad(void);
void WorldPictureSetFrame(Shot *shot, void *sheet, u16 picture);
void WorldPictureShow();
void ShotTrailMake(Vec3i *at, Vec3i *speed, s32 picture);
void ShotSpeedSetLength(Vec3i *speed, s32 length);
void SoundAt(Vec3i *at, s32 sound);
u16 GroundCellFind(void *ground, u16 cell, Vec3i *at);
s32 GroundWallsPush(void *ground, u16 cell, Vec3i *at, s32 radius, Vec3i *push);
s32 GroundHeightGet(void *ground, u16 cell, Vec3i *at, s32 above);
void PointThroughXform(Vec3i *point, Xform *turn, Vec3i *to);

/*
 * @routine 80055418 TargetShotBegin
 * WHAT IT DOES: Begins the target shot.
 * HOW: Notes the thrower, has its pictures loaded and goes on at once.
 * Entry: the shot. Exit: nothing.
 */
void TargetShotBegin(Shot *shot) {
    shot->thrower = shot->owner;
    shot->sheet = EffectPicturesLoad();
    TaskSetEnd(SeekingShotEnd);
    TaskRunStep(TargetShotSetUp);
}

/*
 * @routine 80055460 TargetShotSetUp
 * WHAT IT DOES: Sets the target shot up once its pictures are there.
 * HOW: Takes picture 110 and clears its counts.
 * Entry: the shot. Exit: nothing.
 */
void TargetShotSetUp(Shot *shot) {
    Race *race;

    race = SceneMemory();
    WorldPictureSetFrame(shot, shot->sheet, 110);
    shot->model = race->shot_model;
    shot->ended = 0;
    shot->turn_limit = 0;
    TaskRunStep(TargetShotLaunch);
}

/*
 * @routine 800554BC TargetShotTryHit
 * WHAT IT DOES: Looks whether the target shot has met a target.
 * HOW: Asks the course.
 * Entry: the shot. Exit: nothing; ended is counted up on a hit.
 */
void TargetShotTryHit(Shot *shot) {
    if (TargetBoardsHitTest(&shot->at, 0x80000) != 0) {
        shot->ended++;
    }
}

/*
 * @routine 800554FC TargetShotLaunch
 * WHAT IT DOES: Lets the target shot go.
 * HOW: Two points that turn with its thrower's hand give its place and its way.
 * Entry: the shot. Exit: nothing.
 */
void TargetShotLaunch(Shot *shot) {
    Race *race;
    s32 i;

    race = SceneMemory();
    PointThroughXform(&race->spots[0], RIDER_XFORM(&race->riders[shot->owner], 0x950), &shot->at);
    PointThroughXform(&race->spots[1], RIDER_XFORM(&race->riders[shot->owner], 0x950), &shot->speed);
    shot->speed.x = shot->at.x - shot->speed.x;
    shot->speed.y = shot->at.y - shot->speed.y;
    shot->speed.z = shot->at.z - shot->speed.z;
    shot->cell = race->riders[shot->owner].ground_cell;
    SoundAt(&shot->at, 0x10);
    TaskSetStep(TargetShotFly);
    TargetShotTryHit(shot);
    if (shot->ended != 0) {
        SoundAt(&shot->at, 0x43);
        TaskEnd();
    }
    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, shot);
    }
}

/*
 * @routine 80055650 TargetShotFly
 * WHAT IT DOES: Flies the target shot.
 * HOW: Keeps its speed at one length and lets it fall, moves it, slides it along the ground, ends it at walls and targets.
 * Entry: the shot. Exit: nothing.
 */
void TargetShotFly(Shot *shot) {
    Vec3i push;
    Vec3i before;
    Vec3i unused_way;
    Xform unused_turn;
    Race *race;
    s32 floor;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        ShotTrailMake(&shot->at, &shot->speed, 0x6E);
        shot->speed.y -= 0x40000;
        ShotSpeedSetLength(&shot->speed, 0x1D0000);
        before = shot->at;
        shot->at.x += shot->speed.x;
        shot->at.y += shot->speed.y;
        shot->at.z += shot->speed.z;
        shot->cell = GroundCellFind(race->ground, shot->cell, &shot->at);
        GroundWallsPush(race->ground, shot->cell, &shot->at, 0x80000, &push);
        if (push.x != 0 || push.z != 0) {
            shot->at.x += push.x;
            shot->at.z += push.z;
            shot->ended++;
        }
        floor = GroundHeightGet(race->ground, shot->cell, &shot->at, 0x100000) + 0x100000;
        if (shot->at.y < floor) {
            shot->at.y = floor;
        }
        shot->speed.x = shot->at.x - before.x;
        shot->speed.y = shot->at.y - before.y;
        shot->speed.z = shot->at.z - before.z;
        TargetShotTryHit(shot);
    }
    if (shot->ended != 0) {
        SoundAt(&shot->at, 0x43);
        TaskEnd();
    }
    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, shot);
    }
}

/*
 * @routine 80055820 TargetShotThrow
 * WHAT IT DOES: Throws the target shot.
 * HOW: Makes its task from the thrower's own budget and notes him.
 * Entry: the thrower. Exit: the shot, or NULL when there is no room.
 */
Shot *TargetShotThrow(s32 owner) {
    Shot *shot;

    shot = TaskStart(TargetShotBegin, owner + 4, 0, 0x6F);
    if (shot != NULL) {
        shot->owner = owner;
    }
    return shot;
}
