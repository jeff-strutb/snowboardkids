/* Two bursting shots that do not seek: the one a gun of the course fires, and
 * the start of the falling shot that a boss throws at the player. */
#include "sbk2.h"

enum { SOUND_THROWN = 0x23 };

extern Vec3i course_shot_aim_points[3]; /* from where on its thrower it leaves, and from where it is aimed */

/*
 * @routine 80054568 BurstingShotTryRider
 * WHAT IT DOES: Looks whether a shot that bursts has met a rider.
 * HOW: The burst itself does him harm, so nothing is asked of him here.
 * Entry: the shot. Exit: nothing; ended is counted up on a hit.
 */
void BurstingShotTryRider(Shot *shot) {
    if (TouchBurst(&shot->picture.at, shot->owner, 0xC0000) != 0) {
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
 * WHAT IT DOES: Sets the course's shot up once its sheet is there.
 * HOW: Finds its picture and its corners. It always starts over ground cell 0x65.
 * Entry: the shot. Exit: nothing.
 */
void CourseGunShotSetUp(Shot *shot) {
    ShotSetPicture(shot, 6);
    shot->cell = 0x65;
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
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        if (TickWhole()) {
            ShotTrailMake(&shot->picture.at, &shot->speed, 6);
        }
        shot->speed.y -= TickPart(0x3000);
        if (ShotMove(shot, shot->speed.x, shot->speed.y, shot->speed.z, &push)) {
            shot->ended++;
        }
        if (ShotStayAbove(shot)) {
            shot->ended++;
        }
        BurstingShotTryRider(shot);
    }
    if (shot->ended != 0) {
        BlastBoomMakeForAll(&shot->picture.at);
        TaskEnd();
    }
    ShotShow(shot);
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
        shot->picture.at.x = 0xDD12D592;
        shot->picture.at.y = 0x0B1D4CA3;
        shot->picture.at.z = 0xE27836C1;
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
 * HOW: Asks how far the first rider is in front of or behind the thrower and takes a 26th of it, between 0x20000 and 0x300000, as how far back the second of two points stands; the way from that point to the first is the speed. The thrower's own speed is added on in every step.
 * Entry: the shot. Exit: nothing.
 */
void FallingShotLaunch(Shot *shot) {
    Race *race;
    Player *rider;
    s32 away;

    race = SceneMemory();
    rider = &race->riders[shot->owner];
    ShotSetPicture(shot, 6);
    PointSeenFrom(&race->riders[0].place, &rider->parts[5].at, &shot->speed);
    away = shot->speed.z;
    if (away < 0) {
        away = -away;
    }
    away /= 26;
    if (away < 0x20000) {
        away = 0x20000;
    }
    if (away > 0x300000) {
        away = 0x300000;
    }
    course_shot_aim_points[1].z = course_shot_aim_points[0].z - away;
    ShotSetOff(shot, &course_shot_aim_points[0], &course_shot_aim_points[1], &rider->parts[5].at);
    shot->pull = rider->speed;
    SoundAt(&shot->picture.at, SOUND_THROWN);
    TaskRunStep(ArcingShotFly);
}
