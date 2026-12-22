/* A model that turns round and round at one place of the shooting course. */
#include "course_things.h"

typedef struct TurningModel {
    /* 0x00 */ Model body;
    /* 0x3C */ s16 turn;
} TurningModel;
TASK_FITS(TurningModel);

/*
 * @routine 890BBA90 TurningModelSetUp
 * WHAT IT DOES: Sets up the turning model.
 * HOW: Its files are those of course 13; it stands at a fixed place.
 * Entry: the task. Exit: nothing.
 */
void TurningModelSetUp(TurningModel *task) {
    Race *race;

    race = SceneMemory();
    task->body.lists = CourseThirdRecord(race->course) + 9;
    task->body.shapes = CourseLoadPlainFile(13);
    task->body.pictures = CourseLoadThirdFile(13);
    task->body.paint = NULL;
    task->body.at.t.x = 0x25990000;
    task->body.at.t.y = 0x1A2B0000;
    task->body.at.t.z = 0xF7A30000;
    TaskSetEnd(TurningModelEnd);
    TaskSetStep(TurningModelRun);
}

/*
 * @routine 890BBB14 TurningModelRun
 * WHAT IT DOES: Turns the model and draws it in the four views.
 * HOW: 0x20 a step, a full turn in 256 steps, also while the race is paused.
 * Entry: the task. Exit: nothing.
 */
void TurningModelRun(TurningModel *task) {
    task->turn -= TickPart(0x20);
    TurnY(&task->body.at, task->turn);
    SeenModelShowAll(&task->body);
}

/*
 * @routine 890BBB70 TurningModelEnd
 * WHAT IT DOES: Ends the turning model.
 * HOW: Gives the model's two files back.
 * Entry: the task. Exit: nothing.
 */
void TurningModelEnd(TurningModel *task) {
    task->body.shapes = BlockFree(task->body.shapes);
    task->body.pictures = BlockFree(task->body.pictures);
}
