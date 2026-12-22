/* Five things of course 6 that rise from the ground with an arm when
 * a rider comes near and strike at him. */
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

typedef struct Snatcher {
    /* 0x00 */ Model body;
    /* 0x3C */ Model arm;
    /* 0x78 */ Xform stand;     /* where it is when it is down */
    /* 0x98 */ Vec3i raised;    /* how far it has come up */
    /* 0xA4 */ s16 swing;       /* of the arm */
    /* 0xA6 */ s16 spot;
    /* 0xA8 */ s16 wait;
} Snatcher;

typedef struct SnatcherSpot {
    u16 pitch;
    u16 turn;
    Vec3i at;
} SnatcherSpot; /* 0x10 */

extern Xform unturned_place;        /* no turn, to be moved to a place */
extern SnatcherSpot snatcher_spots[];   /* two for each of the five */

void *TaskStart();
void TaskSetStep();
void TaskSetEnd();
void *CourseLoadPlainFile(s32 course);
void *CourseLoadThirdFile(s32 course);
u8 *CourseThirdRecord(s32 course);
void SeenModelShow(s32 view, Model *model);
void SoundAt(Vec3i *at, s32 sound);
void HitAskFall(Player *rider);
s32 TouchPushByBall(Vec3i *at, s32 radius, Player *rider);
void TurnX(Xform *m, u16 pitch);
void TurnXY(Xform *m, u16 pitch, u16 turn);
void XformJoin(Xform *first, Xform *then, Xform *out);
u8 RandomNext(void);
void SnatcherLurk(Snatcher *o);
void SnatcherSink(Snatcher *o);
void SnatcherStayAway(Snatcher *o);
void SnatcherEnd(Snatcher *o);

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
    o->body.parts = CourseThirdRecord(race->course) + 9 * 0x10;
    o->arm.parts = CourseThirdRecord(race->course) + 10 * 0x10;
    o->body.shapes = CourseLoadPlainFile(race->course);
    o->body.pictures = CourseLoadThirdFile(race->course);
    o->body.more_pictures = 0;
    o->arm.shapes = o->body.shapes;
    o->arm.pictures = o->body.pictures;
    o->arm.more_pictures = o->body.more_pictures;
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
    XformJoin(&unturned_place, &o->stand, &o->body.place);
    TurnX(&joint, o->swing);
    joint.t.x = 0;
    joint.t.y = 0x3B333;
    joint.t.z = 0x170000;
    XformJoin(&joint, &o->body.place, &o->arm.place);
    for (i = 0; i < 4; i++) {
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
        dx = race->riders[i].place_x - o->stand.t.x;
        dz = race->riders[i].place_z - o->stand.t.z;
        if (dx > -0x1400000 && dx < 0x1400000 && dz < 0x1400000 && dz > -0xA00000) {
            near = 1;
            break;
        }
    }
    if (near != 0) {
        if (race->paused == 0) {
            if (o->raised.y != 0x60000) {
                o->raised.y += 0x20000;
            }
            if (o->swing != -0x600) {
                o->swing -= 0x100;
            }
        }
        SnatcherDraw(o);
        if (race->paused == 0) {
            for (i = 0; i < race->rider_count; i++) {
                if (TouchPushByBall(&o->arm.place.t, 0x12A000, &race->riders[i]) != 0) {
                    if (TouchPushByBall(&o->arm.place.t, 0x1E3000, &race->riders[i]) != 0) {
                        HitAskFall(&race->riders[i]);
                        SoundAt(&o->arm.place.t, 0x2A);
                        TaskSetStep(SnatcherSink);
                    }
                }
            }
        }
    } else {
        if (race->paused == 0) {
            if (o->raised.y > 0) {
                o->raised.y -= 0x20000;
            }
            if (o->raised.y < 0) {
                o->raised.y += 0x20000;
            }
            if (o->swing != 0) {
                o->swing += 0x100;
            }
        }
        SnatcherDraw(o);
    }
}

/*
 * @routine 940BB658 SnatcherSink
 * WHAT IT DOES: A snatcher sinks into the ground after a hit.
 * HOW: Goes down by 0x8000 a frame to -0x100000, still pushing riders away, and stays away for 300 frames.
 * Entry: the task. Exit: nothing.
 */
void SnatcherSink(Snatcher *o) {
    Race *race;
    s32 i;

    race = SceneMemory();
    if (o->raised.y != -0x100000) {
        if (race->paused == 0) {
            o->raised.y -= 0x8000;
        }
    } else {
        o->wait = 300;
        TaskSetStep(SnatcherStayAway);
    }
    o->swing = 0;
    SnatcherDraw(o);
    for (i = 0; i < race->rider_count; i++) {
        TouchPushByBall(&o->arm.place.t, 0x12A000, &race->riders[i]);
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
