/* The shot a thing on course 9 fires, two at a time, one from each side. It
 * belongs to no rider. */
#include "sbk2.h"

enum { SPOT_LEFT = 44, SPOT_RIGHT = 45, SPOT_SPEED = 46 };
enum { SOUND_FIRED = 0x10, SOUND_ENDED = 0xD };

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
    ShotSetPicture(shot, 4);
    TaskRunStep(CourseShotLaunch);
}

/*
 * @routine 80055900 CourseShotTryHit
 * WHAT IT DOES: Looks whether the course's shot has met a rider.
 * HOW: One whose flag 0x1000 is set stops nothing; any other gets state 0x35 asked for him.
 * Entry: the shot. Exit: nothing; ended is counted up on a hit.
 */
void CourseShotTryHit(Shot *shot) {
    Player *hit;

    hit = TouchFindHit(&shot->picture.at, shot->owner, 0x80000);
    if (hit != NULL && !(hit->rider_flags & 0x1000)) {
        HitAskByCommonShot(hit);
        shot->ended++;
    }
}

/*
 * @routine 80055964 CourseShotLaunch
 * WHAT IT DOES: Lets the course's shot go.
 * HOW: Turns one of two offsets, by its side, and its speed to the way it was given. It starts over ground cell 60 and lives 45 steps.
 * Entry: the shot. Exit: nothing.
 */
void CourseShotLaunch(Shot *shot) {
    Vec3i offset;
    Race *race;

    race = SceneMemory();
    PointTurnY(&race->spots[shot->side == 0 ? SPOT_LEFT : SPOT_RIGHT], shot->way, &offset);
    PointTurnY(&race->spots[SPOT_SPEED], shot->way, &shot->speed);
    shot->picture.at.x += offset.x;
    shot->picture.at.y += offset.y;
    shot->picture.at.z += offset.z;
    shot->cell = 60;
    shot->life = 45;
    SoundAt(&shot->picture.at, SOUND_FIRED);
    TaskSetStep(CourseShotFly);
    CourseShotTryHit(shot);
    ShotEndIfDone(shot, SOUND_ENDED);
    ShotShow(shot);
}

/*
 * @routine 80055A84 CourseShotFly
 * WHAT IT DOES: Flies the course's shot.
 * HOW: Keeps its speed at one length and lets it fall, moves it, slides it along the ground, ends it at walls, riders and when its time is up.
 * Entry: the shot. Exit: nothing.
 */
void CourseShotFly(Shot *shot) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        if (TickWhole()) {
            ShotTrailMake(&shot->picture.at, &shot->speed, 4);
        }
        ShotSlide(shot, 0x190000);
        ShotAge(shot);
        CourseShotTryHit(shot);
    }
    ShotEndIfDone(shot, SOUND_ENDED);
    ShotShow(shot);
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
        shot->picture.at = *from;
    }
    return shot;
}
