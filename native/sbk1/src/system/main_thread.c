/* The run of the game: what is set up when it starts, and then a tick on every
 * retrace (on every other one at the console's 30) until the window is closed. */
#include <stdlib.h>
#include "sbk.h"

s32 tick_hz = 60;
s32 tick_half = 0;
static s32 tick_next = 60;      /* what tick_hz is to be from the next tick on */
s32 tick_most = 60;             /* the rate the game runs at unless a recording needs 30 */

extern s16 frame_counter;       /* counts ticks; TICKS(4096) of them, then from 0 */
extern u8 laps_choosable;
extern u8 course_boxes_off;
extern u8 course_coins_off;
extern u8 rumble_on;
extern u8 rumble_pads;

/*
 * @routine 80099790 MainSetUp
 * WHAT IT DOES: Sets everything up for the game: memory, drawing, controllers,
 *   sound; and starts the first task.
 * Entry: nothing. Exit: nothing.
 */
void MainSetUp(void) {
    MemoryInit();
    DataSlotsClear();
    TaskReset();
    FrameSetUp();
    ControllersInit();
    ViewsReset();
    SoundInit();
    TaskStart(0, BootFlowInit, 100);
    laps_choosable = 0;
    course_boxes_off = 0;
    course_coins_off = 0;
    rumble_on = 0;
    rumble_pads = 0;
}

/*
 * WHAT IT DOES: Sets how often the game steps, from the next tick on.
 * HOW: 30 for what was recorded at 30 frames a second (a demo, a lesson, the
 *   opening, a run from a console's pak): its inputs lead to the same race
 *   only in the console's own steps. 60 for all else. With SBK_TICK=30 it is
 *   always 30.
 * Entry: 30 or 60. Exit: nothing.
 */
void TickSet(s32 hz) {
    tick_next = hz < tick_most ? hz : tick_most;
}

/*
 * @routine 800998E4 GameRun
 * WHAT IT DOES: The game's thread: a tick on every retrace, until the window
 *   is closed.
 * HOW: The tick runs the tasks, which draw the frame, then the sound, and
 *   reads the controllers for the next. The motors run once for each of the
 *   console's frames, which is what their patterns count. At 30 ticks a second
 *   every other retrace is let go by. While the controls page is open none is run, nor in a
 *   network race before all the controllers for it have come. A change of the rate waits for the end of
 *   one of the console's frames. At the end the sound is faded out and the
 *   motors are stopped. What was saved is in its file already.
 * Entry: nothing. Exit: nothing; the run is over.
 */
void GameRun(void) {
    const char *rate;
    s32 skip;

    rate = getenv("SBK_TICK");
    if (rate != NULL && atoi(rate) == 30) {
        tick_most = tick_next = tick_hz = 30;
    }
    MainSetUp();
    skip = 0;
    while (1) {
        MachineRetraceWait();
        if (MachineRunEnds()) {
            break;
        }
        if (skip != 0) {
            skip = 0;
            continue;
        }
        if (ControlsPageRun()) {
            /* the game stands still under the page; its music goes on */
            SoundUpdate();
            ControllersRead();
            continue;
        }
        if (!NetRaceTick()) {
            /* the others' controllers for this tick are not there yet */
            SoundUpdate();
            ControllersRead();
            continue;
        }
        TaskRunFrame();
        MachineStateLog();
        SoundUpdate();
        if (TICK_WHOLE) {
            RumbleRun(0);
            RumbleRun(1);
            RumbleRun(2);
            RumbleRun(3);
        }
        ControllersRead();
        if (tick_hz == 30) {
            skip = 1;
        } else {
            tick_half ^= 1;
        }
        if (tick_half == 0 && tick_hz != tick_next) {
            /* the counter counts ticks: it goes on from the same moment */
            frame_counter = tick_next == 30 ? frame_counter / 2 : frame_counter * 2;
            tick_hz = tick_next;
        }
    }
    SoundFadeAll();
    RumbleFind(0);
    RumbleFind(1);
    RumbleFind(2);
    RumbleFind(3);
}
