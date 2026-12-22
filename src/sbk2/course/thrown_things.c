/* Things thrown onto course 4 from one place, in six directions; they
 * fly in a bow, bounce once and fall away. */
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

typedef struct Thrown {
    /* 0x00 */ Model model;
    /* 0x3C */ Vec3i speed;
    /* 0x48 */ s16 heading;
    /* 0x4A */ s16 roll;
    /* 0x4C */ s16 lane;      /* where it goes, 0 to 5 */
    /* 0x4E */ s16 step;
} Thrown;

/* throws to the left and to the right by turns */
typedef struct ThrownMaker {
    s16 left;
    s16 left_wait;
    s16 right;
    s16 right_wait;
} ThrownMaker;

extern Vec3i thrown_thing_lanes[];    /* where the lanes come down */

void *TaskStart();
void TaskSetStep();
void TaskSetEnd();
void *CourseLoadPlainFile(s32 course);
void *CourseLoadThirdFile(s32 course);
u8 *CourseThirdRecord(s32 course);
void SeenModelShow(s32 view, Model *model);
void TaskEnd(void);
void SoundAt(Vec3i *at, s32 sound);
void HitAskByBoss(Player *rider);
s32 TouchTestRider(Player *rider, Vec3i *at, s32 radius);
s32 TouchPushByBall(Vec3i *at, s32 radius, Player *rider);
void TurnXY(Xform *m, u16 pitch, u16 turn);
s16 DirectionOfLine(s32 x, s32 z);
u8 RandomNext(void);
void ThrownThingRun(Thrown *o);
void ThrownThingEnd(Thrown *o);
void ThrownThingMakerRun(ThrownMaker *o);

/*
 * @routine 920BB458 ThrownThingStart
 * WHAT IT DOES: Starts a thrown thing.
 * HOW: Chance chooses one of two models. It takes 64 frames to the end of its lane.
 * Entry: the task, its lane filled in. Exit: nothing.
 */
void ThrownThingStart(Thrown *o) {
    Race *race;
    u8 *parts;

    race = SceneMemory();
    o->model.shapes = CourseLoadPlainFile(race->course);
    o->model.pictures = CourseLoadThirdFile(race->course);
    o->model.more_pictures = 0;
    parts = CourseThirdRecord(race->course);
    o->model.parts = parts + ((RandomNext() & 1) * 0x10 + 11 * 0x10);
    o->model.place.t.x = 0x225BCB0C;
    o->model.place.t.y = thrown_thing_lanes[o->lane].y + 0x1E8000;
    o->model.place.t.z = 0xF14F9599;
    o->speed.x = (thrown_thing_lanes[o->lane].x - o->model.place.t.x) / 64;
    o->speed.z = (thrown_thing_lanes[o->lane].z - o->model.place.t.z) / 64;
    o->speed.y = 0x180000;
    o->heading = DirectionOfLine(-o->speed.x, -o->speed.z);
    o->step = 0;
    TaskSetEnd(ThrownThingEnd);
    TaskSetStep(ThrownThingRun);
}

/*
 * @routine 920BB5B0 ThrownThingRun
 * WHAT IT DOES: Moves a thrown thing and draws it.
 * HOW: In step 0 it knocks down riders it meets, until it falls quicker than 0x180000; then it bounces at 0xC0000
 *   and in step 1 only pushes riders, until it falls quicker than 0x1E0000 and ends.
 * Entry: the task. Exit: nothing.
 */
void ThrownThingRun(Thrown *o) {
    Race *race;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        switch (o->step) {
        case 0:
            o->model.place.t.x += o->speed.x;
            o->model.place.t.y += o->speed.y;
            o->model.place.t.z += o->speed.z;
            o->speed.y -= 0xC000;
            if (o->speed.y < -0x180000) {
                o->speed.y = 0xC0000;
                o->step++;
                SoundAt(&o->model.place.t, 0x28);
            }
            o->roll += 0x100;
            for (i = 0; i < race->rider_count; i++) {
                if (TouchTestRider(&race->riders[i], &o->model.place.t, 0x180000) != 0) {
                    HitAskByBoss(&race->riders[i]);
                }
            }
            break;
        case 1:
            o->model.place.t.x += o->speed.x;
            o->model.place.t.y += o->speed.y;
            o->model.place.t.z += o->speed.z;
            for (i = 0; i < race->rider_count; i++) {
                TouchPushByBall(&o->model.place.t, 0x180000, &race->riders[i]);
            }
            o->speed.y -= 0xC000;
            if (o->speed.y < -0x1E0000) {
                TaskEnd();
            }
            o->roll += 0x100;
            break;
        }
    }
    TurnXY(&o->model.place, o->roll, o->heading);
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &o->model);
    }
}

/*
 * @routine 920BB7B8 ThrownThingEnd
 * WHAT IT DOES: Gives back the memory of a thrown thing.
 * HOW: Frees the shapes and the pictures.
 * Entry: the task. Exit: nothing.
 */
void ThrownThingEnd(Thrown *o) {
    o->model.shapes = BlockFree(o->model.shapes);
    o->model.pictures = BlockFree(o->model.pictures);
}

/*
 * @routine 920BB7F0 ThrownThingMakerStart
 * WHAT IT DOES: Starts the task that throws the things.
 * HOW: The first to the right comes after 40 frames, the first to the left after 80.
 * Entry: the task. Exit: nothing.
 */
void ThrownThingMakerStart(ThrownMaker *o) {
    o->left = 0;
    o->left_wait = 80;
    o->right = 0;
    o->right_wait = 40;
    TaskSetStep(ThrownThingMakerRun);
}

/*
 * @routine 920BB828 ThrownThingMakerRun
 * WHAT IT DOES: Throws things to both sides, each every 80 frames.
 * HOW: Each side has three lanes that take turns.
 * Entry: the task. Exit: nothing.
 */
void ThrownThingMakerRun(ThrownMaker *o) {
    Race *race;
    Thrown *thing;

    race = SceneMemory();
    if (race->paused == 0) {
        if (o->left_wait == 0) {
            o->left++;
            if (o->left == 3) {
                o->left = 0;
            }
            thing = TaskStart(ThrownThingStart, 0, 0, 0x5F);
            if (thing != NULL) {
                thing->lane = o->left;
            }
            o->left_wait = 80;
        } else {
            o->left_wait--;
        }
        if (o->right_wait == 0) {
            o->right++;
            if (o->right == 3) {
                o->right = 0;
            }
            thing = TaskStart(ThrownThingStart, 0, 0, 0x5F);
            if (thing != NULL) {
                thing->lane = o->right + 3;
            }
            o->right_wait = 80;
        } else {
            o->right_wait--;
        }
    }
}
