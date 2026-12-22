/* The way to the title from anywhere, which the pause menu has: whatever goes on, a menu, a
 * race, a demo or a lesson, is dropped between two ticks and the title begins anew. */
#include "sbk.h"

extern GameTask task_list;
extern u8 drawing_off;
extern u8 draw_wait_length;
extern u8 rumble_on;
extern u8 race_paused;
extern u8 replay_on;
extern u8 opening_scene_on;
extern u8 lesson_tried;
extern u8 lesson_shown;
extern u8 menu_answer;
extern s32 scene_signal;
extern s16 screen_dark;

#define TITLE 3                 /* its task */

/*
 * WHAT IT DOES: Whether the title screen is what is on.
 * HOW: Its task is the only one, and at one of the title's own steps: the menus behind it are
 *   steps of the same task.
 * Entry: nothing. Exit: 1 at the title.
 */
s32 AtTitle(void) {
    const GameTask *task = task_list.next;

    return task != NULL && task->next == NULL && task->id == TITLE &&
           (task->step[0] == TitleSetup || task->step[0] == TitleRun || task->step[0] == TitleLeave || task->step[0] == TitleAgain);
}

/*
 * WHAT IT DOES: Begins the title once the game steps at its own rate again.
 * HOW: What was dropped may have run at a recording's 30; the title counts its ticks when it is
 *   set up. Nothing is drawn meanwhile.
 * Entry: nothing. Exit: nothing.
 */
void TitleAgain(void) {
    TickSet(60);
    if (tick_hz == tick_most) {
        drawing_off = 0;
        TitleSetup();
    }
}

/*
 * WHAT IT DOES: Drops all that goes on and has the title begin with the next tick.
 * HOW: As the race and the menus leave themselves, all at once: the tasks, the files' places,
 *   the views, the sounds and the motors, and what says that a race, a replay, a demo or a
 *   lesson is on. A game over the network is left. Not to be called by a task.
 * Entry: nothing. Exit: nothing.
 */
void ReturnToTitle(void) {
    s32 i;

    while (task_list.next != NULL) {
        TaskEnd(task_list.next->id);
    }
    NetRaceDrop();
    race_paused = 0;
    replay_on = 0;
    opening_scene_on = 0;
    lesson_tried = 0;
    lesson_shown = 0;
    menu_answer = 0;
    scene_signal = 0;
    rumble_on = 0;
    draw_wait_length = 0;
    screen_dark = 0xFF;
    drawing_off = 1;
    ObjectListInit(0);
    ViewsReset();
    DataSlotsFreeScene();
    SoundsSilence();
    SongStop(0);
    for (i = 0; i < 4; i++) {
        RumbleFind(i);
    }
    TaskStart(TITLE, TitleAgain, 100);
}
