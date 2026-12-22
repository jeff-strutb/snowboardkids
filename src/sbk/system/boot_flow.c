/* What the game shows once it has started: the first screens, or with START held
 * nothing before the title. Each routine is what the main task does until it
 * is given another. */
#include "sbk.h"

#define START 0x1000

typedef struct Task {
    /* 0x00 */ u8 pad00[0x18];
    /* 0x18 */ s32 frames;
    /* 0x1C */ s32 step;
    /* 0x20 */ s32 hold;
} Task;

extern u8 small_letters_file[];     /* pictures, in the cartridge */
extern u8 shot_sprites_file[];
extern Task *current_task;    /* the task being run */
extern s32 buttons_held[];    /* the buttons held, by controller */

void RumbleFind(u16 controller);
void TitleToDemo(void);
void PakNotesOpen(void);
void LogoOpen(void);
void FileLoadPacked(void *start, void *end, s32 block);
void ObjectListInit(s32 mode);
void TaskSetStep(void (*scene)(void), s32 which);
void TaskStart(s32 group, void (*scene)(void), s32 priority);
void TaskPause(s32 group);
void TaskEnd(s32 group);
void BootFlowWait(void);
void BootFlowChoose(void);
void BootFlowExtraScreen(void);
void BootFlowFirstScreen(void);
void BootFlowToTitle(void);

/*
 * @routine 80072C30 BootFlowInit
 * WHAT IT DOES: Begins the game: loads the first pictures and empties the
 *   object list.
 * HOW: Then waits ten frames in BootFlowWait.
 * Entry: nothing. Exit: nothing.
 */
void BootFlowInit(void) {
    FileLoadPacked(small_letters_file, shot_sprites_file, 6);
    ObjectListInit(0);
    current_task->frames = 10;
    TaskSetStep(BootFlowWait, 0);
}

/*
 * @routine 80072C88 BootFlowWait
 * WHAT IT DOES: Waits, then stops the motors of all four controllers.
 * HOW: Counts the task's frames down.
 * Entry: nothing. Exit: nothing.
 */
void BootFlowWait(void) {
    current_task->frames--;
    if (current_task->frames == 0) {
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
