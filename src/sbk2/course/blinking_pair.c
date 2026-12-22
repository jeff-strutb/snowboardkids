/* Two models of one course whose picture blinks while the race says so. */
#include "sbk2.h"

/* A model that stands somewhere, as the course's drawing takes it. */
typedef struct Body {
    /* 0x00 */ Xform place;
    /* 0x20 */ u8 *model;
    /* 0x24 */ void *shapes;    /* the model's file */
    /* 0x28 */ void *pictures;  /* its textures' file */
    /* 0x2C */ s32 more_pictures;
    /* 0x30 */ s32 matrix;      /* made when it is first drawn in a frame */
    /* 0x34 */ s32 pad34;
    /* 0x38 */ s32 pad38;
} Body; /* 0x3C */

typedef struct Race {
    /* 0x00 */ u8 pad00[0x80];
    /* 0x80 */ u8 blinks[2];   /* one for each of the two */
} Race;

typedef struct BlinkingPair {
    /* 0x00 */ Body first;
    /* 0x3C */ Body second;
} BlinkingPair;

extern s32 frame_made;      /* the frames counted */

void TaskSetStep(void (*update)());
void TaskSetEnd(void (*on_end)());
void *CourseLoadPlainFile(s32 course);
void *CourseLoadThirdFile(s32 course);
u8 *CourseThirdRecord(s32 course);
void SeenModelShow(s32 view, Body *body);
void TurnY(Xform *m, u16 turn);

void BlinkingPairRun(BlinkingPair *task);
void BlinkingPairEnd(BlinkingPair *task);

/*
 * @routine 8A0BB2B0 BlinkingPairSetUp
 * WHAT IT DOES: Sets up the two models. Nothing is known to call it.
 * HOW: Both stand at fixed places and share the files of course 8.
 * Entry: the task. Exit: nothing.
 */
void BlinkingPairSetUp(BlinkingPair *task) {
    task->first.shapes = CourseLoadPlainFile(8);
    task->first.pictures = CourseLoadThirdFile(8);
    task->first.more_pictures = 0;
    TurnY(&task->first.place, 0x98A);
    task->first.place.t.x = 0x130F588E;
    task->first.place.t.y = 0x03930000;
    task->first.place.t.z = 0x0DB72F2C;
    task->second.more_pictures = 0;
    task->second.shapes = task->first.shapes;
    task->second.pictures = task->first.pictures;
    TurnY(&task->second.place, 0);
    task->second.place.t.x = 0;
    task->second.place.t.y = 0x30000000;
    task->second.place.t.z = 0x30458CB2;
    TaskSetEnd(BlinkingPairEnd);
    TaskSetStep(BlinkingPairRun);
}

/*
 * @routine 8A0BB368 BlinkingPairRun
 * WHAT IT DOES: Draws the two models in the four views.
 * HOW: A model at rest shows the first of its three looks; one that blinks changes between the other two each frame.
 * Entry: the task. Exit: nothing.
 */
void BlinkingPairRun(BlinkingPair *task) {
    Race *race;
    s32 i;

    race = SceneMemory();
    if (race->blinks[0] != 0) {
        if (frame_made & 1) {
            task->first.model = CourseThirdRecord(8) + 0x10;
        } else {
            task->first.model = CourseThirdRecord(8) + 0x20;
        }
    } else {
        task->first.model = CourseThirdRecord(8);
    }
    if (race->blinks[1] != 0) {
        if (frame_made & 1) {
            task->second.model = CourseThirdRecord(8) + 0x10;
        } else {
            task->second.model = CourseThirdRecord(8) + 0x20;
        }
    } else {
        task->second.model = CourseThirdRecord(8);
    }
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &task->first);
        SeenModelShow(i, &task->second);
    }
}

/*
 * @routine 8A0BB45C BlinkingPairEnd
 * WHAT IT DOES: Ends the two models.
 * HOW: Gives the model's two files back.
 * Entry: the task. Exit: nothing.
 */
void BlinkingPairEnd(BlinkingPair *task) {
    task->first.shapes = BlockFree(task->first.shapes);
    task->first.pictures = BlockFree(task->first.pictures);
}
