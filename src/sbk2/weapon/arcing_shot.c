/* A shot that is thrown up and falls: a pull is added to its speed on every
 * frame. It bursts on the ground, on a wall and on a rider. Course 11's own code
 * throws it. Its first routines stand with the shot before it. */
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

void BlastBoomMakeForOwner(Vec3i *at, s32 owner);
void BurstingShotTryRider(Shot *shot);
void FallingShotInit(Shot *shot);

Shot *TaskStart(void (*update)(), u8 kind, u8 id, u8 priority);
void TaskEnd(void);
void WorldPictureShow();
void ShotTrailMake(Vec3i *at, Vec3i *speed, s32 picture);
u16 GroundCellFind(void *ground, u16 cell, Vec3i *at);
s32 GroundWallsPush(void *ground, u16 cell, Vec3i *at, s32 radius, Vec3i *push);
s32 GroundHeightGet(void *ground, u16 cell, Vec3i *at, s32 above);

/*
 * @routine 80054AE4 ArcingShotFly
 * WHAT IT DOES: Flies the falling shot and bursts it where it lands.
 * HOW: Leaves a trail, takes 0x8000 off its climb, moves it by speed and pull, then tries walls, ground and riders. Anything it meets counts in ended, and the burst is made then.
 * Entry: the shot. Exit: nothing.
 */
void ArcingShotFly(Shot *shot) {
    Vec3i push;
    Vec3i unused_place;
    Vec3i unused_way;
    Xform unused_turn;
    Race *race;
    s32 floor;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        ShotTrailMake(&shot->at, &shot->speed, 6);
        shot->speed.y -= 0x8000;
        shot->at.x += shot->speed.x + shot->pull.x;
        shot->at.y += shot->speed.y + shot->pull.y;
        shot->at.z += shot->speed.z + shot->pull.z;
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
            shot->ended++;
        }
        BurstingShotTryRider(shot);
    }
    if (shot->ended != 0) {
        BlastBoomMakeForOwner(&shot->at, shot->owner);
        TaskEnd();
    }
    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, shot);
    }
}

/*
 * @routine 80054C8C ArcingShotThrow
 * WHAT IT DOES: Throws the falling shot.
 * HOW: Makes its task and notes the thrower.
 * Entry: the thrower. Exit: the shot, or NULL when there is no room.
 */
Shot *ArcingShotThrow(s32 owner) {
    Shot *shot;
    Vec3i unused;

    shot = TaskStart(FallingShotInit, 0, 0, 0x6F);
    if (shot != NULL) {
        shot->owner = owner;
    }
    return shot;
}
