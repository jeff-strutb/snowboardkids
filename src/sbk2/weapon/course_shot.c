/* The shot a thing on course 9 fires, two at a time, one from each side. It
 * belongs to no rider. */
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

enum { SPOT_LEFT = 44, SPOT_RIGHT = 45, SPOT_SPEED = 46 };

void HitAskByCommonShot(Player *p);
void SeekingShotEnd(Shot *shot);
void CourseShotSetUp(Shot *shot);
void CourseShotLaunch(Shot *shot);
void CourseShotFly(Shot *shot);

Shot *TaskStart(void (*update)(), u8 kind, u8 id, u8 priority);
void TaskSetStep(void (*update)());
void TaskRunStep(void (*update)());
void TaskSetEnd(void (*on_end)());
void TaskEnd(void);
void *EffectPicturesLoad(void);
void WorldPictureSetFrame(Shot *shot, void *sheet, u16 picture);
void WorldPictureShow();
void ShotTrailMake(Vec3i *at, Vec3i *speed, s32 picture);
void ShotEndPuffMake(Vec3i *at);
void ShotSpeedSetLength(Vec3i *speed, s32 length);
void SoundAt(Vec3i *at, s32 sound);
u16 GroundCellFind(void *ground, u16 cell, Vec3i *at);
s32 GroundWallsPush(void *ground, u16 cell, Vec3i *at, s32 radius, Vec3i *push);
s32 GroundHeightGet(void *ground, u16 cell, Vec3i *at, s32 above);
Player *TouchFindHit(Vec3i *at, s32 rider, s32 radius);
void PointTurnY(Vec3i *from, s16 angle, Vec3i *to);

/*
 * @routine 80055864 CourseShotBegin
 * WHAT IT DOES: Begins the course's shot.
 * HOW: Has its pictures loaded and goes on at once.
 * Entry: the shot. Exit: nothing.
 */
void CourseShotBegin(Shot *shot) {
    shot->sheet = EffectPicturesLoad();
    TaskSetEnd(SeekingShotEnd);
    TaskRunStep(CourseShotSetUp);
}

/*
 * @routine 800558A4 CourseShotSetUp
 * WHAT IT DOES: Sets the course's shot up once its pictures are there.
 * HOW: Takes picture 4 and clears its counts.
 * Entry: the shot. Exit: nothing.
 */
void CourseShotSetUp(Shot *shot) {
    Race *race;

    race = SceneMemory();
    WorldPictureSetFrame(shot, shot->sheet, 4);
    shot->model = race->shot_model;
    shot->ended = 0;
    shot->turn_limit = 0;
    TaskRunStep(CourseShotLaunch);
}

/*
 * @routine 80055900 CourseShotTryHit
 * WHAT IT DOES: Looks whether the course's shot has met a rider.
 * HOW: One whose flag 0x1000 is set stops nothing; any other gets state 0x35 asked for him.
 * Entry: the shot. Exit: nothing; ended is counted up on a hit.
 */
void CourseShotTryHit(Shot *shot) {
    Race *race;
    Player *hit;

    race = SceneMemory();
    hit = TouchFindHit(&shot->at, shot->owner, 0x80000);
    if (hit != NULL && !(hit->rider_flags & 0x1000)) {
        HitAskByCommonShot(hit);
        shot->ended++;
    }
}

/*
 * @routine 80055964 CourseShotLaunch
 * WHAT IT DOES: Lets the course's shot go.
 * HOW: Turns one of two offsets, by its side, and its speed to the way it was given. It starts over ground cell 60 and lives 45 frames.
 * Entry: the shot. Exit: nothing.
 */
void CourseShotLaunch(Shot *shot) {
    Vec3i offset;
    Race *race;
    s32 i;

    race = SceneMemory();
    if (shot->side == 0) {
        PointTurnY(&race->spots[SPOT_LEFT], shot->way, &offset);
    } else {
        PointTurnY(&race->spots[SPOT_RIGHT], shot->way, &offset);
    }
    PointTurnY(&race->spots[SPOT_SPEED], shot->way, &shot->speed);
    shot->at.x += offset.x;
    shot->at.y += offset.y;
    shot->at.z += offset.z;
    shot->cell = 60;
    shot->life = 45;
    SoundAt(&shot->at, 0x10);
    TaskSetStep(CourseShotFly);
    CourseShotTryHit(shot);
    if (shot->ended != 0) {
        ShotEndPuffMake(&shot->at);
        SoundAt(&shot->at, 0xD);
        TaskEnd();
    }
    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, shot);
    }
}

/*
 * @routine 80055A84 CourseShotFly
 * WHAT IT DOES: Flies the course's shot.
 * HOW: Keeps its speed at one length and lets it fall, moves it, slides it along the ground, ends it at walls, riders and when its time is up.
 * Entry: the shot. Exit: nothing.
 */
void CourseShotFly(Shot *shot) {
    Vec3i push;
    Vec3i before;
    Vec3i unused_way;
    Xform unused_turn;
    Race *race;
    s32 floor;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        ShotTrailMake(&shot->at, &shot->speed, 4);
        shot->speed.y -= 0x40000;
        ShotSpeedSetLength(&shot->speed, 0x190000);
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
        shot->life--;
        if (shot->life == 0) {
            shot->ended++;
        }
        floor = GroundHeightGet(race->ground, shot->cell, &shot->at, 0x100000) + 0x100000;
        if (shot->at.y < floor) {
            shot->at.y = floor;
        }
        shot->speed.x = shot->at.x - before.x;
        shot->speed.y = shot->at.y - before.y;
        shot->speed.z = shot->at.z - before.z;
        CourseShotTryHit(shot);
    }
    if (shot->ended != 0) {
        ShotEndPuffMake(&shot->at);
        SoundAt(&shot->at, 0xD);
        TaskEnd();
    }
    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, shot);
    }
}

/*
 * @routine 80055C80 CourseShotFire
 * WHAT IT DOES: Fires the course's shot.
 * HOW: Makes its task, with no owner, and gives it its side, its way and its start.
 * Entry: the side, 0 or 1; the way; from where. Exit: the shot, or NULL when there is no room.
 */
Shot *CourseShotFire(s32 side, u16 way, Vec3i *from) {
    Shot *shot;

    shot = TaskStart(CourseShotBegin, 0, 0, 0x6F);
    if (shot != NULL) {
        shot->owner = -1;
        shot->side = side;
        shot->way = way;
        shot->at = *from;
    }
    return shot;
}
