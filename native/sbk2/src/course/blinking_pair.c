/* The two landings of the lift of course 8 that spins the riders: each blinks while
 * somebody is on his way there. */
#include "course_things.h"

typedef struct BlinkingPair {
    /* 0x00 */ Model first;
    /* 0x3C */ Model second;
} BlinkingPair;
TASK_FITS(BlinkingPair);

extern u16 frame_counter;   /* the steps */

/*
 * @routine 8A0BB2B0 BlinkingPairSetUp
 * WHAT IT DOES: Sets up the two models. The course setup starts it on course 8.
 * HOW: Both stand at fixed places and share the files of course 8.
 * Entry: the task. Exit: nothing.
 */
void BlinkingPairSetUp(BlinkingPair *task) {
    task->first.shapes = CourseLoadPlainFile(8);
    task->first.pictures = CourseLoadThirdFile(8);
    task->first.paint = NULL;
    TurnY(&task->first.at, 0x98A);
    task->first.at.t.x = 0x130F588E;
    task->first.at.t.y = 0x03930000;
    task->first.at.t.z = 0x0DB72F2C;
    task->second.paint = NULL;
    task->second.shapes = task->first.shapes;
    task->second.pictures = task->first.pictures;
    TurnY(&task->second.at, 0);
    task->second.at.t.x = 0;
    task->second.at.t.y = 0x30000000;
    task->second.at.t.z = 0x30458CB2;
    TaskSetEnd(BlinkingPairEnd);
    TaskSetStep(BlinkingPairRun);
}

/* The look of one of them: the first at rest, the other two by turns while it blinks. */
static const ModelLists *BlinkingLook(s32 blinks) {
    if (blinks == 0) {
        return CourseThirdRecord(8);
    }
    return CourseThirdRecord(8) + ((frame_counter & 1) ? 1 : 2);
}

/*
 * @routine 8A0BB368 BlinkingPairRun
 * WHAT IT DOES: Draws the two models in the four views.
 * HOW: A model at rest shows the first of its three looks; one that blinks changes between the other two each step.
 * Entry: the task. Exit: nothing.
 */
void BlinkingPairRun(BlinkingPair *task) {
    Race *race;
    s32 i;

    race = SceneMemory();
    task->first.lists = BlinkingLook(race->spinning_up);
    task->second.lists = BlinkingLook(race->spinning_down);
    for (i = 0; i < VIEWS; i++) {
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
