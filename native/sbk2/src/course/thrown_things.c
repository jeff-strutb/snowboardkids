/* Things thrown onto course 4 from one place, in six directions; they
 * fly in a bow, bounce once and fall away. */
#include "course_things.h"

typedef struct Thrown {
    /* 0x00 */ Model model;
    /* 0x3C */ Vec3i speed;
    /* 0x48 */ s16 heading;
    /* 0x4A */ s16 roll;
    /* 0x4C */ s16 lane;      /* where it goes, 0 to 5 */
    /* 0x4E */ s16 step;
} Thrown;
TASK_FITS(Thrown);

/* throws to the left and to the right by turns */
typedef struct ThrownMaker {
    s16 left;
    s16 left_wait;
    s16 right;
    s16 right_wait;
} ThrownMaker;
TASK_FITS(ThrownMaker);

extern Vec3i thrown_thing_lanes[];    /* where the lanes come down */

/*
 * @routine 920BB458 ThrownThingStart
 * WHAT IT DOES: Starts a thrown thing.
 * HOW: Chance chooses one of two models. It takes 64 steps to the end of its lane.
 * Entry: the task, its lane filled in. Exit: nothing.
 */
void ThrownThingStart(Thrown *o) {
    Race *race;

    race = SceneMemory();
    o->model.shapes = CourseLoadPlainFile(race->course);
    o->model.pictures = CourseLoadThirdFile(race->course);
    o->model.paint = NULL;
    o->model.lists = CourseThirdRecord(race->course) + 11 + (RandomNext() & 1);
    o->model.at.t.x = 0x225BCB0C;
    o->model.at.t.y = thrown_thing_lanes[o->lane].y + 0x1E8000;
    o->model.at.t.z = 0xF14F9599;
    o->speed.x = (thrown_thing_lanes[o->lane].x - o->model.at.t.x) / 64;
    o->speed.z = (thrown_thing_lanes[o->lane].z - o->model.at.t.z) / 64;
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
            PlaceMove(&o->model.at.t, &o->speed);
            if (TickLast()) {
                o->speed.y -= 0xC000;
                if (o->speed.y < -0x180000) {
                    o->speed.y = 0xC0000;
                    o->step++;
                    SoundAt(&o->model.at.t, 0x28);
                }
            }
            for (i = 0; i < race->rider_count; i++) {
                if (TouchTestRider(&race->riders[i], &o->model.at.t, 0x180000) != 0) {
                    HitAskByBoss(&race->riders[i]);
                }
            }
            break;
        case 1:
            PlaceMove(&o->model.at.t, &o->speed);
            for (i = 0; i < race->rider_count; i++) {
                TouchPushByBall(&o->model.at.t, 0x180000, &race->riders[i]);
            }
            if (TickLast()) {
                o->speed.y -= 0xC000;
                if (o->speed.y < -0x1E0000) {
                    TaskEnd();
                }
            }
            break;
        }
        o->roll += TickPart(0x100);
    }
    TurnXY(&o->model.at, o->roll, o->heading);
    SeenModelShowAll(&o->model);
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
 * HOW: The first to the right comes after 40 steps, the first to the left after 80.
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
 * WHAT IT DOES: Throws things to both sides, each every 80 steps.
 * HOW: Each side has three lanes that take turns.
 * Entry: the task. Exit: nothing.
 */
void ThrownThingMakerRun(ThrownMaker *o) {
    Race *race;
    Thrown *thing;

    race = SceneMemory();
    if (race->paused == 0 && TickLast()) {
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
