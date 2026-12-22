/* The shot for course 13: it flies as the others do, but only cares for the
 * targets that stand there. */
#include "sbk2.h"

enum { SOUND_THROWN = 0x10, SOUND_ENDED = 0x43 };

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
    ShotSetPicture(shot, 110);
    TaskRunStep(TargetShotLaunch);
}

/*
 * @routine 800554BC TargetShotTryHit
 * WHAT IT DOES: Looks whether the target shot has met a target.
 * HOW: Asks the course.
 * Entry: the shot. Exit: nothing; ended is counted up on a hit.
 */
void TargetShotTryHit(Shot *shot) {
    if (TargetBoardsHitTest(&shot->picture.at, 0x80000) != 0) {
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

    race = SceneMemory();
    ShotSetOff(shot, &race->spots[SPOT_SHOT], &race->spots[SPOT_SHOT_SPEED], &race->riders[shot->owner].whole);
    SoundAt(&shot->picture.at, SOUND_THROWN);
    TaskSetStep(TargetShotFly);
    TargetShotTryHit(shot);
    if (shot->ended != 0) {
        SoundAt(&shot->picture.at, SOUND_ENDED);
        TaskEnd();
    }
    ShotShow(shot);
}

/*
 * @routine 80055650 TargetShotFly
 * WHAT IT DOES: Flies the target shot.
 * HOW: Keeps its speed at one length and lets it fall, moves it, slides it along the ground, ends it at walls and targets.
 * Entry: the shot. Exit: nothing.
 */
void TargetShotFly(Shot *shot) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        if (TickWhole()) {
            ShotTrailMake(&shot->picture.at, &shot->speed, 110);
        }
        ShotSlide(shot, 0x1D0000);
        TargetShotTryHit(shot);
    }
    if (shot->ended != 0) {
        SoundAt(&shot->picture.at, SOUND_ENDED);
        TaskEnd();
    }
    ShotShow(shot);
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
