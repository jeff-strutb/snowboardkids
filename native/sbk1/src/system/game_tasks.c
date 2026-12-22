/* The game's tasks: what runs once a tick. A task is one part of the
 * game that goes on (a menu, the race, the pause window), with up to three
 * routines to call each tick. Also here: the readings of the controllers as
 * the game sees them, and which game frames are drawn. */
#include "sbk.h"

#define TASKS 8
#define TASK_STEPS 3
#define PADS 4
#define STICK_MAX 45       /* the stick is cut to this either way */
#define STICK_PRESSED 26   /* past this it counts as a held button */
#define STICK_RELEASED 8   /* below this it no longer does */
#define REPEAT_DELAY 9     /* console's frames held before a button repeats */

/* The stick's four directions, above the 16 real buttons. */
#define HELD_UP 0x10000
#define HELD_DOWN 0x20000
#define HELD_RIGHT 0x40000
#define HELD_LEFT 0x80000

enum {
    TASK_RUNS,
    TASK_PAUSED,
    TASK_STARTS /* made in this frame, runs from the next one on */
};

extern s16 frame_counter;             /* the game's ticks, up to TICKS(4096); FRAMES of it is the console's 12 bits */
extern GameTask *current_task;       /* the task being run */
extern GameTask task_pool[TASKS]; /* the pool */
extern u8 task_count;              /* how many are in use */
extern GameTask task_list;        /* the list's head: its next is the first task */
extern GameTask *task_free_stack[TASKS]; /* the free ones, from task_count on */
extern u8 frames_free;              /* 2: no frame is still being drawn (always so between two) */
extern u8 drawing_off;              /* 1: nothing is drawn */
extern s32 buttons_held[PADS];       /* buttons held */
extern s32 buttons_held_before[PADS];       /* the same, one tick ago */
extern s32 buttons_pressed[PADS];       /* buttons pressed in this frame */
extern s8 pad_stick_x[PADS];        /* the stick, left and right */
extern s8 pad_stick_y[PADS];        /* the stick, up and down */
extern s32 buttons_repeating[PADS];       /* buttons pressed, held ones repeating */
extern u8 buttons_held_time[PADS];        /* how long something has been held, in ticks */
extern u8 draw_wait;              /* frames left to wait before the next is drawn */
extern u8 draw_wait_length;              /* frames to wait between two that are drawn */
extern s8 stick_curve[STICK_MAX + 1]; /* the stick's reading made even */
extern OSContPad controllers_pads[PADS]; /* the controllers' last readings */

/*
 * @routine 80098D80 TaskReset
 * WHAT IT DOES: Empties the task list and forgets the controllers' readings.
 *   Runs once, at the start.
 * HOW: Every task goes on the free stack; then all counters and readings are
 *   zeroed and the drawing lists emptied.
 * Entry: nothing. Exit: nothing.
 */
void TaskReset(void) {
    s32 i;

    task_list.next = NULL;
    task_list.priority = 0;
    for (i = 0; i < TASKS; i++) {
        task_free_stack[i] = &task_pool[i];
    }
    task_count = 0;
    frame_counter = 0;
    frames_free = 2;
    drawing_off = 0;
    for (i = 0; i < PADS; i++) {
        buttons_held[i] = 0;
        buttons_held_before[i] = 0;
        buttons_pressed[i] = 0;
        pad_stick_x[i] = 0;
        pad_stick_y[i] = 0;
    }
    DrawQueueEmpty();
    DrawListsEmpty();
}

/*
 * @routine 80098EAC TaskRunFrame
 * WHAT IT DOES: One tick of the game: takes the controllers' readings, runs
 *   every task and has the frame drawn.
 * HOW: The stick is cut to 45, made even by a table and turned into four more
 *   buttons, which come on past 26 and go off below 8. A held button repeats
 *   30 times a second once anything has been held for 9 of the console's
 *   frames; one just pressed counts in any tick. Tasks made in the last
 *   tick are let in first, then each running one has its steps called.
 * Entry: nothing. Exit: nothing; buttons_held to buttons_repeating hold the readings,
 *   current_task is the running task while its steps run.
 */
void TaskRunFrame(void) {
    s32 pad;

    frame_counter = (frame_counter + 1) % TICKS(4096);
    DrawQueueEmpty();
    DrawListsEmpty();
    SoundRequestsClear();
    for (pad = 0; pad < PADS; pad++) {
        buttons_held_before[pad] = buttons_held[pad];
        buttons_held[pad] &= 0xFFFF0000;
        buttons_held[pad] |= controllers_pads[pad].button;
        if (controllers_pads[pad].stick_x > STICK_MAX) {
            controllers_pads[pad].stick_x = STICK_MAX;
        }
        if (controllers_pads[pad].stick_x < -STICK_MAX) {
            controllers_pads[pad].stick_x = -STICK_MAX;
        }
        if (controllers_pads[pad].stick_y > STICK_MAX) {
            controllers_pads[pad].stick_y = STICK_MAX;
        }
        if (controllers_pads[pad].stick_y < -STICK_MAX) {
            controllers_pads[pad].stick_y = -STICK_MAX;
        }
        if (controllers_pads[pad].stick_x >= 0) {
            pad_stick_x[pad] = stick_curve[controllers_pads[pad].stick_x];
        } else {
            pad_stick_x[pad] = -stick_curve[-controllers_pads[pad].stick_x];
        }
        if (controllers_pads[pad].stick_y >= 0) {
            pad_stick_y[pad] = stick_curve[controllers_pads[pad].stick_y];
        } else {
            pad_stick_y[pad] = -stick_curve[-controllers_pads[pad].stick_y];
        }
        if (pad_stick_x[pad] > STICK_PRESSED) {
            buttons_held[pad] |= HELD_RIGHT;
        }
        if (pad_stick_x[pad] < -STICK_PRESSED) {
            buttons_held[pad] |= HELD_LEFT;
        }
        if (pad_stick_y[pad] > STICK_PRESSED) {
            buttons_held[pad] |= HELD_UP;
        }
        if (pad_stick_y[pad] < -STICK_PRESSED) {
            buttons_held[pad] |= HELD_DOWN;
        }
        if (pad_stick_x[pad] < STICK_RELEASED) {
            buttons_held[pad] &= ~HELD_RIGHT;
        }
        if (pad_stick_x[pad] > -STICK_RELEASED) {
            buttons_held[pad] &= ~HELD_LEFT;
        }
        if (pad_stick_y[pad] < STICK_RELEASED) {
            buttons_held[pad] &= ~HELD_UP;
        }
        if (pad_stick_y[pad] > -STICK_RELEASED) {
            buttons_held[pad] &= ~HELD_DOWN;
        }
        buttons_pressed[pad] = buttons_held[pad] & ~buttons_held_before[pad];
        if (buttons_held[pad] == 0) {
            buttons_held_time[pad] = 0;
            buttons_repeating[pad] = buttons_held[pad];
        } else if (buttons_held_time[pad] >= TICKS(REPEAT_DELAY)) {
            buttons_repeating[pad] = TICK_WHOLE ? buttons_held[pad] : buttons_pressed[pad];
        } else {
            buttons_held_time[pad]++;
            buttons_repeating[pad] = buttons_pressed[pad];
        }
    }
    for (current_task = task_list.next; current_task != NULL; current_task = current_task->next) {
        if (current_task->state == TASK_STARTS) {
            current_task->state = TASK_RUNS;
        }
    }
    current_task = task_list.next;
    while (current_task != NULL) {
        if (current_task->state == TASK_RUNS) {
            if (current_task->step[0] != NULL) {
                current_task->step[0]();
            }
            if (current_task->step[1] != NULL) {
                current_task->step[1]();
            }
            if (current_task->step[2] != NULL) {
                current_task->step[2]();
            }
        }
        current_task = current_task->next;
    }
    TaskDrawFrame();
    SoundRequestsPlay();
}

/*
 * @routine 80099288 TaskDrawFrame
 * WHAT IT DOES: Has the frame drawn, if it is time.
 * HOW: Builds nothing while draw_wait counts down or drawing_off is set.
 *   FrameBuild has drawn the frame when it returns, so none is ever waited for.
 *   The wait is the console's, which could draw a divided screen only every
 *   other frame: it is kept with SBK_TICK=30 alone, else every tick is drawn.
 * Entry: nothing. Exit: nothing.
 */
void TaskDrawFrame(void) {
    if (draw_wait == 0 || tick_most == 60) {
        draw_wait = 0;
        if (drawing_off == 0) {
            FrameBuild();
            draw_wait = draw_wait_length;
        }
    } else {
        draw_wait--;
    }
}

/*
 * @routine 80099384 TaskAdd
 * WHAT IT DOES: Takes a free task and puts it on the list.
 * HOW: Cleared, then linked in after the last task of its
 *   priority or higher.
 * Entry: its priority, which the caller has still to write into it.
 *   Exit: the task, or NULL when all eight are in use.
 */
GameTask *TaskAdd(s32 priority) {
    GameTask *task;
    GameTask *at;

    if (task_count >= TASKS) {
        return NULL;
    }
    task = task_free_stack[task_count];
    memset(task, 0, sizeof(GameTask));
    task_count++;
    at = &task_list;
    while (at->next != NULL) {
        if (at->next->priority < priority) {
            break;
        }
        at = at->next;
    }
    task->prev = at;
    task->next = at->next;
    if (at->next != NULL) {
        at->next->prev = task;
    }
    at->next = task;
    return task;
}

/*
 * @routine 80099464 TaskRemove
 * WHAT IT DOES: Takes every task with an id off the list.
 * HOW: Unlinks each and pushes it on the free stack. Its own links stay, so
 *   the walk goes on from it.
 * Entry: the id. Exit: nothing.
 */
void TaskRemove(s32 id) {
    GameTask *task;

    for (task = task_list.next; task != NULL; task = task->next) {
        if (id == task->id) {
            task->prev->next = task->next;
            if (task->next != NULL) {
                task->next->prev = task->prev;
            }
            task_count--;
            task_free_stack[task_count] = task;
        }
    }
}

/*
 * @routine 800994F4 TaskStart
 * WHAT IT DOES: Starts a task; it runs from the next tick on.
 * HOW: Does nothing when all eight are in use.
 * Entry: its id, its first step, its priority. Exit: nothing.
 */
void TaskStart(s32 id, void (*step)(void), s32 priority) {
    GameTask *task;

    task = TaskAdd(priority);
    if (task != NULL) {
        task->id = id;
        task->step[0] = step;
        task->priority = priority;
        task->state = TASK_STARTS;
    }
}

/*
 * @routine 8009954C TaskEnd
 * WHAT IT DOES: Ends every task with an id.
 * HOW: Passes it on to TaskRemove.
 * Entry: the id. Exit: nothing.
 */
void TaskEnd(s32 id) {
    TaskRemove(id);
}

/*
 * @routine 8009956C TaskSetStep
 * WHAT IT DOES: Sets one of the running task's three steps.
 * HOW: Any other number is ignored.
 * Entry: the routine; which step, 0 to 2. Exit: nothing.
 */
void TaskSetStep(void (*step)(void), s32 which) {
    switch (which) {
    case 0:
        current_task->step[0] = step;
        break;
    case 1:
        current_task->step[1] = step;
        break;
    case 2:
        current_task->step[2] = step;
        break;
    }
}

/*
 * @routine 800995C0 TaskClearStep
 * WHAT IT DOES: Takes away one of the running task's three steps. Nothing is
 *   known to reach it.
 * HOW: Any other number is ignored.
 * Entry: which step, 0 to 2. Exit: nothing.
 */
void TaskClearStep(s32 which) {
    switch (which) {
    case 0:
        current_task->step[0] = NULL;
        break;
    case 1:
        current_task->step[1] = NULL;
        break;
    case 2:
        current_task->step[2] = NULL;
        break;
    }
}

/*
 * @routine 80099614 TaskPause
 * WHAT IT DOES: Pauses a task.
 * HOW: Only the first one with the id.
 * Entry: the id. Exit: nothing.
 */
void TaskPause(s32 id) {
    GameTask *task;

    for (task = task_list.next; task != NULL; task = task->next) {
        if (id == task->id) {
            task->state = TASK_PAUSED;
            return;
        }
    }
}

/*
 * @routine 80099658 TaskResume
 * WHAT IT DOES: Lets a paused task go on, from the next tick.
 * HOW: Only the first one with the id.
 * Entry: the id. Exit: nothing.
 */
void TaskResume(s32 id) {
    GameTask *task;

    for (task = task_list.next; task != NULL; task = task->next) {
        if (id == task->id) {
            task->state = TASK_STARTS;
            return;
        }
    }
}
