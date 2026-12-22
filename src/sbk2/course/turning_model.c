/* A model that turns round and round at one place of the shooting course. */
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
    /* 0x00 */ u8 pad00[0x5C];
    /* 0x5C */ u8 course;
} Race;

typedef struct TurningModel {
    /* 0x00 */ Body body;
    /* 0x3C */ s16 turn;
} TurningModel;

void TaskSetStep(void (*update)());
void TaskSetEnd(void (*on_end)());
void *CourseLoadPlainFile(s32 course);
void *CourseLoadThirdFile(s32 course);
u8 *CourseThirdRecord(s32 course);
void SeenModelShow(s32 view, Body *body);
void TurnY(Xform *m, u16 turn);

void TurningModelRun(TurningModel *task);
void TurningModelEnd(TurningModel *task);

/*
 * @routine 890BBA90 TurningModelSetUp
 * WHAT IT DOES: Sets up the turning model.
 * HOW: Its files are those of course 13; it stands at a fixed place.
 * Entry: the task. Exit: nothing.
 */
void TurningModelSetUp(TurningModel *task) {
    Race *race;

    race = SceneMemory();
    task->body.model = CourseThirdRecord(race->course) + 0x90;
    task->body.shapes = CourseLoadPlainFile(13);
    task->body.pictures = CourseLoadThirdFile(13);
    task->body.more_pictures = 0;
    task->body.place.t.x = 0x25990000;
    task->body.place.t.y = 0x1A2B0000;
    task->body.place.t.z = 0xF7A30000;
    TaskSetEnd(TurningModelEnd);
    TaskSetStep(TurningModelRun);
}

/*
 * @routine 890BBB14 TurningModelRun
 * WHAT IT DOES: Turns the model and draws it in the four views.
 * HOW: 0x20 a frame, a full turn in 256 frames, also while the race is paused.
 * Entry: the task. Exit: nothing.
 */
void TurningModelRun(TurningModel *task) {
    s32 i;

    task->turn -= 0x20;
    TurnY(&task->body.place, task->turn);
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &task->body);
    }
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
