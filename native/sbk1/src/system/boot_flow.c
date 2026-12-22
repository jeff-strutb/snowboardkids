/* What the game shows once it has started: the first screens, or with START held
 * the notes on the Controller Pak before them. Each routine is what the main
 * task does until it is given another. */
#include "sbk.h"

#define START 0x1000

/* The task that begins the game. */
typedef struct BootTask {
    TASK_HEAD;
    s32 ticks;
} BootTask;
TASK_FITS(BootTask);

extern BootTask *current_task;    /* the task being run */
extern s32 buttons_held[4];       /* the buttons held, by controller */

/*
 * @routine 80072C30 BootFlowInit
 * WHAT IT DOES: Begins the game: loads the first pictures and empties the
 *   object list.
 * HOW: Then waits ten of the console's frames in BootFlowWait.
 * Entry: nothing. Exit: nothing.
 */
void BootFlowInit(void) {
    FileLoad(FILE_SMALL_LETTERS, 6);
    ObjectListInit(0);
    current_task->ticks = TICKS(10);
    TaskSetStep(BootFlowWait, 0);
}

/*
 * @routine 80072C88 BootFlowWait
 * WHAT IT DOES: Waits, then stops the motors of all four controllers.
 * HOW: Counts the task's ticks down.
 * Entry: nothing. Exit: nothing.
 */
void BootFlowWait(void) {
    current_task->ticks--;
    if (current_task->ticks == 0) {
        RumbleFind(0);
        RumbleFind(1);
        RumbleFind(2);
        RumbleFind(3);
        TaskSetStep(BootFlowChoose, 0);
    }
}

/*
 * @routine 80072D04 BootFlowChoose
 * WHAT IT DOES: Goes the longer way when START is held on the first controller.
 * HOW: That way shows one screen more, PakNotesOpen.
 * Entry: nothing. Exit: nothing.
 */
void BootFlowChoose(void) {
    if (buttons_held[0] & START) {
        TaskSetStep(BootFlowExtraScreen, 0);
    } else {
        TaskSetStep(BootFlowFirstScreen, 0);
    }
}

/*
 * @routine 80072D54 BootFlowExtraScreen
 * WHAT IT DOES: Shows the screen that comes only with START held.
 * HOW: Sets where to go on, starts the screen as a task and waits for it.
 * Entry: nothing. Exit: nothing.
 */
void BootFlowExtraScreen(void) {
    TaskSetStep(BootFlowFirstScreen, 0);
    TaskStart(4, PakNotesOpen, 100);
    TaskPause(0);
}

/*
 * @routine 80072D98 BootFlowFirstScreen
 * WHAT IT DOES: Shows the first screen.
 * HOW: Sets where to go on, starts the screen as a task and waits for it.
 * Entry: nothing. Exit: nothing.
 */
void BootFlowFirstScreen(void) {
    TaskSetStep(BootFlowToTitle, 0);
    TaskStart(4, LogoOpen, 100);
    TaskPause(0);
}

/*
 * @routine 80072DDC BootFlowToTitle
 * WHAT IT DOES: Gives the game over to the title and ends itself.
 * HOW: Starts the title as a task and ends its own group.
 * Entry: nothing. Exit: nothing.
 */
void BootFlowToTitle(void) {
    TaskStart(3, TitleToDemo, 100);
    TaskEnd(0);
}
