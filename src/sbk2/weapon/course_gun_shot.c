/* Two bursting shots that do not seek: the one a gun of the course fires, and
 * the start of the falling shot that a boss throws at the player. */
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
} Race;

/* A shot on its way. */
typedef struct Shot {
    /* 0x00 */ void *model;
    /* 0x04 */ Vec3i at;
    /* 0x10 */ u8 picture[0x10];
    /* 0x20 */ void *sheet;
    /* 0x24 */ Vec3i speed;
    /* 0x30 */ Vec3i pull;
    /* 0x3C */ s32 length;    /* how long its speed is kept */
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

#define SHOT_WIDTH 0x80000   /* against walls */
#define SHOT_HEIGHT 0x100000 /* it never comes nearer to the ground */

extern Vec3i course_shot_aim_points[3]; /* from where on its thrower it leaves, and from where it is aimed */

void BlastBoomMakeForAll(Vec3i *at);
void SeekingShotEnd(Shot *shot);
void ArcingShotFly(Shot *shot);
Player *TouchBurst(Vec3i *at, s32 owner, s32 radius);
void PointSeenFrom(Vec3i *point, Xform *turn, Vec3i *to);
Shot *TaskStart(void (*update)(), u8 kind, u8 id, u8 priority);
void TaskSetStep();
void TaskRunStep();
void TaskSetEnd();
void TaskEnd(void);
void *EffectPicturesLoad(void);
void WorldPictureSetFrame();
void WorldPictureShow();
void ShotTrailMake(Vec3i *at, Vec3i *speed, s32 picture);
void SoundAt(Vec3i *at, s32 sound);
u16 GroundCellFind(void *ground, u16 cell, Vec3i *at);
s32 GroundWallsPush(void *ground, u16 cell, Vec3i *at, s32 radius, Vec3i *push);
s32 GroundHeightGet(void *ground, u16 cell, Vec3i *at, s32 above);
void PointTurnY(Vec3i *from, s16 angle, Vec3i *to);
void PointThroughXform(Vec3i *point, Xform *turn, Vec3i *to);

void CourseGunShotSetUp(Shot *shot);
void CourseGunShotFly(Shot *shot);
void FallingShotLaunch(Shot *shot);

/*
 * @routine 80054568 BurstingShotTryRider
 * WHAT IT DOES: Looks whether a shot that bursts has met a rider.
 * HOW: The burst itself does him harm, so nothing is asked of him here.
 * Entry: the shot. Exit: nothing; ended is counted up on a hit.
 */
void BurstingShotTryRider(Shot *shot) {
    SceneMemory();
    if (TouchBurst(&shot->at, shot->owner, 0xC0000) != NULL) {
        shot->ended++;
    }
}

/*
 * @routine 800545B0 CourseGunShotInit
 * WHAT IT DOES: Starts the course's shot.
 * HOW: Notes who threw it, which is nobody, and loads the sheet.
 * Entry: the shot, its place, speed and owner already set. Exit: nothing.
 */
void CourseGunShotInit(Shot *shot) {
    shot->thrower = shot->owner;
    shot->sheet = EffectPicturesLoad();
    TaskSetEnd(SeekingShotEnd);
    TaskRunStep(CourseGunShotSetUp);
}

/*
 * @routine 800545F8 CourseGunShotSetUp
 * WHAT IT DOES: Sets the course's shot up a frame after it was made.
 * HOW: Finds its picture and its corners. It always starts over ground cell 0x65.
 * Entry: the shot. Exit: nothing.
 */
void CourseGunShotSetUp(Shot *shot) {
    Vec3i unused;
    Race *race;

    race = SceneMemory();
    WorldPictureSetFrame(shot, shot->sheet, 6);
    shot->model = race->shot_model;
    shot->cell = 0x65;
    shot->ended = 0;
    TaskRunStep(CourseGunShotFly);
}

/*
 * @routine 80054658 CourseGunShotFly
 * WHAT IT DOES: Flies the course's shot and bursts it where it lands.
 * HOW: Leaves a trail, takes 0x3000 off its climb and moves it, then tries walls, ground and riders. Anything it meets counts in ended, and the burst is made then.
 * Entry: the shot. Exit: nothing.
 */
void CourseGunShotFly(Shot *shot) {
    Vec3i push;
    Vec3i unused1;
    Vec3i unused2;
    Vec3i unused3;
    Vec3i unused4;
    Race *race;
    s32 floor;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        ShotTrailMake(&shot->at, &shot->speed, 6);
        shot->speed.y -= 0x3000;
        shot->at.x += shot->speed.x;
        shot->at.y += shot->speed.y;
        shot->at.z += shot->speed.z;
        shot->cell = GroundCellFind(race->ground, shot->cell, &shot->at);
        GroundWallsPush(race->ground, shot->cell, &shot->at, SHOT_WIDTH, &push);
        if (push.x != 0 || push.z != 0) {
            shot->at.x += push.x;
            shot->at.z += push.z;
            shot->ended++;
        }
        floor = GroundHeightGet(race->ground, shot->cell, &shot->at, SHOT_HEIGHT) + SHOT_HEIGHT;
        if (shot->at.y < floor) {
            shot->at.y = floor;
            shot->ended++;
        }
        BurstingShotTryRider(shot);
    }
    if (shot->ended != 0) {
        BlastBoomMakeForAll(&shot->at);
        TaskEnd();
    }
    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, shot);
    }
}

/*
 * @routine 800547E0 CourseGunShotFire
 * WHAT IT DOES: Fires a shot from a gun of the course.
 * HOW: It starts at one fixed place, turned and as fast as asked. It has no owner, so it hits everyone.
 * Entry: the way, the speed. Exit: nothing.
 */
void CourseGunShotFire(s32 way, s32 speed) {
    Vec3i ahead;
    Shot *shot;

    shot = TaskStart(CourseGunShotInit, 0, 0, 0x6F);
    if (shot != NULL) {
        ahead.x = 0;
        ahead.y = 0;
        ahead.z = speed;
        PointTurnY(&ahead, way, &shot->speed);
        shot->at.x = 0xDD12D592;
        shot->at.y = 0x0B1D4CA3;
        shot->at.z = 0xE27836C1;
        shot->owner = -1;
    }
}

/*
 * @routine 80054880 FallingShotInit
 * WHAT IT DOES: Starts the falling shot.
 * HOW: Notes who threw it and loads the sheet.
 * Entry: the shot, its owner already set. Exit: nothing.
 */
void FallingShotInit(Shot *shot) {
    shot->thrower = shot->owner;
    shot->sheet = EffectPicturesLoad();
    TaskSetEnd(SeekingShotEnd);
    TaskRunStep(FallingShotLaunch);
}

/*
 * @routine 800548C8 FallingShotLaunch
 * WHAT IT DOES: Aims the falling shot at the player and lets it go.
 * HOW: Asks how far the first rider is in front of or behind the thrower and takes a 26th of it, between 0x20000 and 0x300000, as how far back the second of two points stands; the way from that point to the first is the speed. The thrower's own speed is added on every frame.
 * Entry: the shot. Exit: nothing.
 */
void FallingShotLaunch(Shot *shot) {
    Vec3i unused;
    Race *race;

    race = SceneMemory();
    shot->cell = race->riders[shot->owner].ground_cell;
    WorldPictureSetFrame(shot, shot->sheet, 6);
    shot->model = race->shot_model;
    shot->ended = 0;
    PointThroughXform(&course_shot_aim_points[0], RIDER_XFORM(&race->riders[shot->owner], 0x164), &shot->at);
    PointSeenFrom((Vec3i *)&race->riders[0].place_x, RIDER_XFORM(&race->riders[shot->owner], 0x164), &shot->speed);
    if (shot->speed.z < 0) {
        shot->speed.z = -shot->speed.z;
    }
    shot->speed.z /= 26;
    if (shot->speed.z < 0x20000) {
        shot->speed.z = 0x20000;
    }
    if (shot->speed.z > 0x300000) {
        shot->speed.z = 0x300000;
    }
    course_shot_aim_points[1].z = course_shot_aim_points[0].z - shot->speed.z;
    PointThroughXform(&course_shot_aim_points[1], RIDER_XFORM(&race->riders[shot->owner], 0x164), &shot->speed);
    shot->speed.x = shot->at.x - shot->speed.x;
    shot->speed.y = shot->at.y - shot->speed.y;
    shot->speed.z = shot->at.z - shot->speed.z;
    shot->pull = *(Vec3i *)&race->riders[shot->owner].speed_x;
    SoundAt(&shot->at, 0x23);
    TaskRunStep(ArcingShotFly);
}
