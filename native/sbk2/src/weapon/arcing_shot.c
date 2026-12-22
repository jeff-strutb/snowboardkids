/* A shot that is thrown up and falls, carried on by the speed its thrower had.
 * It bursts on the ground, on a wall and on a rider. Course 11's own code
 * throws it. Its first routines stand with the shot before it. */
#include "sbk2.h"

/*
 * @routine 80054AE4 ArcingShotFly
 * WHAT IT DOES: Flies the falling shot and bursts it where it lands.
 * HOW: Leaves a trail, takes 0x8000 off its climb, moves it by speed and pull, then tries walls, ground and riders. Anything it meets counts in ended, and the burst is made then.
 * Entry: the shot. Exit: nothing.
 */
void ArcingShotFly(Shot *shot) {
    Vec3i push;
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        if (TickWhole()) {
            ShotTrailMake(&shot->picture.at, &shot->speed, 6);
        }
        shot->speed.y -= TickPart(0x8000);
        if (ShotMove(shot, shot->speed.x + shot->pull.x, shot->speed.y + shot->pull.y, shot->speed.z + shot->pull.z,
                     &push)) {
            shot->ended++;
        }
        if (ShotStayAbove(shot)) {
            shot->ended++;
        }
        BurstingShotTryRider(shot);
    }
    if (shot->ended != 0) {
        BlastBoomMakeForOwner(&shot->picture.at, shot->owner);
        TaskEnd();
    }
    ShotShow(shot);
}

/*
 * @routine 80054C8C ArcingShotThrow
 * WHAT IT DOES: Throws the falling shot.
 * HOW: Makes its task and notes the thrower.
 * Entry: the thrower. Exit: the shot, or NULL when there is no room.
 */
Shot *ArcingShotThrow(s32 owner) {
    Shot *shot;

    shot = TaskStart(FallingShotInit, 0, 0, 0x6F);
    if (shot != NULL) {
        shot->owner = owner;
    }
    return shot;
}
