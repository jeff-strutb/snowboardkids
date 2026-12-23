/* Five things of course 6 that rise from the ground with an arm when
 * a rider comes near and strike at him. */
#include "course_things.h"

typedef struct SnatcherSpot {
    u16 pitch;
    u16 turn;
    Vec3i at;
} SnatcherSpot; /* 0x10 */

extern SnatcherSpot snatcher_spots[];   /* two for each of the five */

/*
 * @routine 940BB2B0 SnatcherStart
 * WHAT IT DOES: Loads a snatcher and puts it in one of its two places.
 * HOW: Chance chooses the place.
 * Entry: the task, the first of its places filled in. Exit: nothing.
 */
void SnatcherStart(Snatcher *o) {
    Race *race;

    race = SceneMemory();
    o->spot += RandomNext() & 1;
    o->body.lists = CourseThirdRecord(race->course) + 9;
    o->arm.lists = CourseThirdRecord(race->course) + 10;
    o->body.shapes = CourseLoadPlainFile(race->course);
    o->body.pictures = CourseLoadThirdFile(race->course);
    o->body.paint = NULL;
    o->arm.shapes = o->body.shapes;
    o->arm.pictures = o->body.pictures;
    o->arm.paint = NULL;
    o->raised.x = 0;
    o->raised.y = 0;
    o->raised.z = 0;
    o->stand.t = snatcher_spots[o->spot].at;
    TurnXY(&o->stand, snatcher_spots[o->spot].pitch, snatcher_spots[o->spot].turn);
    o->swing = 0;
    TaskSetEnd(SnatcherEnd);
    TaskSetStep(SnatcherLurk);
}

/*
 * @routine 940BB3B8 SnatcherDraw
 * WHAT IT DOES: Draws a snatcher.
 * HOW: The body is moved up along its own axes; the arm hangs on it, turned by its swing.
 * Entry: the snatcher. Exit: nothing.
 */
void SnatcherDraw(Snatcher *o) {
    Xform joint;
    s32 i;

    unturned_place.t = o->raised;
    XformJoin(&unturned_place, &o->stand, &o->body.at);
    TurnX(&joint, o->swing);
    joint.t.x = 0;
    joint.t.y = 0x3B333;
    joint.t.z = 0x170000;
    XformJoin(&joint, &o->body.at, &o->arm.at);
    for (i = 0; i < VIEWS; i++) {
        SeenModelShow(i, &o->body);
        SeenModelShow(i, &o->arm);
    }
}

/*
 * @routine 940BB468 SnatcherLurk
 * WHAT IT DOES: A snatcher waits, rises when a rider is near and strikes.
 * HOW: Near means within 0x1400000 in x and from 0xA00000 before to 0x1400000 behind in z. While one is near it
 *   comes up to 0x60000 and swings the arm to -0x600; else it goes back down. A rider the arm touches at both of its
 *   sizes is hit and the snatcher sinks away.
 * Entry: the task. Exit: nothing.
 */
void SnatcherLurk(Snatcher *o) {
    Race *race;
    s32 near;
    s32 dx;
    s32 dz;
    s32 i;

    race = SceneMemory();
    near = 0;
    for (i = 0; i < race->rider_count; i++) {
        dx = race->riders[i].place.x - o->stand.t.x;
        dz = race->riders[i].place.z - o->stand.t.z;
        if (dx > -0x1400000 && dx < 0x1400000 && dz < 0x1400000 && dz > -0xA00000) {
            near = 1;
            break;
        }
    }
    if (near != 0) {
        if (race->paused == 0) {
            if (o->raised.y != 0x60000) {
                o->raised.y += TickPart(0x20000);
            }
            if (o->swing != -0x600) {
                o->swing -= TickPart(0x100);
            }
        }
        SnatcherDraw(o);
        if (race->paused == 0) {
            for (i = 0; i < race->rider_count; i++) {
                if (TouchPushByBall(&o->arm.at.t, 0x12A000, &race->riders[i]) != 0) {
                    if (TouchThrowByBall(&o->arm.at.t, 0x1E3000, &race->riders[i]) != 0) {
                        HitAskFall(&race->riders[i]);
                        SoundAt(&o->arm.at.t, 0x2A);
                        TaskSetStep(SnatcherSink);
                    }
                }
            }
        }
    } else {
        if (race->paused == 0) {
            if (o->raised.y > 0) {
                o->raised.y -= TickPart(0x20000);
            }
            if (o->raised.y < 0) {
                o->raised.y += TickPart(0x20000);
            }
            if (o->swing != 0) {
                o->swing += TickPart(0x100);
            }
        }
        SnatcherDraw(o);
    }
}

/*
 * @routine 940BB658 SnatcherSink
 * WHAT IT DOES: A snatcher sinks into the ground after a hit.
 * HOW: Goes down by 0x8000 a step to -0x100000, still pushing riders away, and stays away for 300 steps.
 * Entry: the task. Exit: nothing.
 */
void SnatcherSink(Snatcher *o) {
    Race *race;
    s32 i;

    race = SceneMemory();
    if (o->raised.y != -0x100000) {
        if (race->paused == 0) {
            o->raised.y -= TickPart(0x8000);
        }
    } else if (TickLast()) {
        o->wait = 300;
        TaskSetStep(SnatcherStayAway);
    }
    o->swing = 0;
    SnatcherDraw(o);
    for (i = 0; i < race->rider_count; i++) {
        TouchPushByBall(&o->arm.at.t, 0x12A000, &race->riders[i]);
    }
}

/*
 * @routine 940BB71C SnatcherStayAway
 * WHAT IT DOES: A snatcher stays away, then comes back in one of its two places.
 * HOW: Chance chooses the place.
 * Entry: the task. Exit: nothing.
 */
void SnatcherStayAway(Snatcher *o) {
    Race *race;

    if (!TickLast()) {      /* nothing is seen of it */
        return;
    }
    race = SceneMemory();
    if (race->paused == 0) {
        o->wait--;
    }
    if (o->wait == 0) {
        o->spot = (RandomNext() & 1) + (o->spot & 0xFE);
        o->stand.t = snatcher_spots[o->spot].at;
        TurnXY(&o->stand, snatcher_spots[o->spot].pitch, snatcher_spots[o->spot].turn);
        TaskSetStep(SnatcherLurk);
    }
}

/*
 * @routine 940BB7D0 SnatcherEnd
 * WHAT IT DOES: Gives back the memory of a snatcher.
 * HOW: Frees the shapes and the pictures.
 * Entry: the task. Exit: nothing.
 */
void SnatcherEnd(Snatcher *o) {
    o->body.shapes = BlockFree(o->body.shapes);
    o->body.pictures = BlockFree(o->body.pictures);
}
