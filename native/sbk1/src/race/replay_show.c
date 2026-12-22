/* The replay after a time trial: the moments of the run, one after the other,
 * cut to the music. */
#include "sbk.h"

#define START 0x1000
#define RIDERS 4
#define DARK_COURSE 6
#define LAST_CUT 11

extern u16 replay_cuts[];     /* the frame of each cut */
extern u8 draw_wait_length;        /* the screen is split */
extern s16 screen_dark;      /* how dark the screen is, 0 to 0xFF */
extern u8 rumble_on;
extern s16 course;       /* the course */
extern s16 lap_count;       /* the laps */
extern s8 rider_count;        /* how many ride */
extern u8 race_paused;        /* the race is paused */
extern u8 replay_on;        /* this is the replay */
extern s16 lift_turn_next;
extern u8 result_kind;
extern s8 result_best;
extern s32 scene_signal;
extern RaceTask *current_task;     /* the task being run */
extern u8 drawing_off;
extern s32 buttons_pressed[];     /* the buttons just pressed, by controller */

/*
 * @routine 80077554 ReplayInit
 * WHAT IT DOES: Sets the replay up, or leaves when there is nothing to show.
 * HOW: Winds the run back, gives the race's pictures back, and sets up one
 *   rider who rides the run again in a slightly smaller view. The run is played
 *   at the rate it was recorded at, from the first half of one of the console's
 *   frames on.
 * Entry: nothing. Exit: nothing.
 */
void ReplayInit(void) {
    s32 i;
    Run *run;

    if (!TICK_LAST) {
        return;
    }
    race_paused = 0;
    replay_on = 1;
    result_kind = 0;
    run = MemoryAddress(loaded_blocks[43]);
    if (run->good == 0) {
        drawing_off = 1;
        TaskSetStep(RaceEnd, 0);
        return;
    }
    if (ReplayMomentsAny() == 0) {
        drawing_off = 1;
        TaskSetStep(RaceEnd, 0);
        return;
    }
    run->frame = 0;
    if (loaded_blocks[33] != -1) {
        loaded_blocks[33] = MemoryGive(loaded_blocks[33]);
    }
    if (loaded_blocks[34] != -1) {
        loaded_blocks[34] = MemoryGive(loaded_blocks[34]);
    }
    if (loaded_blocks[35] != -1) {
        loaded_blocks[35] = MemoryGive(loaded_blocks[35]);
    }
    if (loaded_blocks[36] != -1) {
        loaded_blocks[36] = MemoryGive(loaded_blocks[36]);
    }
    if (loaded_blocks[37] != -1) {
        loaded_blocks[37] = MemoryGive(loaded_blocks[37]);
    }
    if (loaded_blocks[38] != -1) {
        loaded_blocks[38] = MemoryGive(loaded_blocks[38]);
    }
    if (loaded_blocks[39] != -1) {
        loaded_blocks[39] = MemoryGive(loaded_blocks[39]);
    }
    if (loaded_blocks[40] != -1) {
        loaded_blocks[40] = MemoryGive(loaded_blocks[40]);
    }
    if (loaded_blocks[31] != -1) {
        loaded_blocks[31] = MemoryGive(loaded_blocks[31]);
    }
    run->frame = 0;
    riders[0].by_computer = 0;
    riders[1].by_computer = 1;
    riders[2].by_computer = 1;
    riders[3].by_computer = 1;
    riders[0].takes_part = 1;
    riders[1].takes_part = 0;
    riders[2].takes_part = 0;
    riders[3].takes_part = 0;
    rider_count = 1;
    lap_count = 1;
    lift_turn_next = 100;
    ObjectListInit(2);
    for (i = 0; i < RIDERS; i++) {
        riders[i].run_recording = 0;
        riders[i].run_playing = 0;
        riders[i].is_ghost = 0;
    }
    riders[0].run_playing = 2;
    scene_signal = 0;
    CameraResetAll();
    ViewsReset();
    if (course != DARK_COURSE) {
        ViewOpen(0, 160, 120, 256, 176, 288, 208, 1.3333334f);
    } else {
        ViewOpenNear(0, 160, 120, 256, 176, 288, 208, 1.3333334f);
    }
    FileLoad(FILE_NARROW_LETTERS, 41);
    cameras[0].shown = 1;
    draw_wait_length = 0;
    RandomRestartCourse();
    RidersSetUp();
    PanelInit();
    CourseMakeObjects();
    screen_dark = 0xFF;
    SongPlay(0);
    current_task->frames = 0;
    current_task->stage = 0;
    ObjectMake(BlinkingMarkUpdate, 6, 100);
    if (result_best == -1) {
        ObjectMake(GhostNoticeUpdate, 6, 100);
    }
    TaskSetStep(ReplayRun, 0);
}

/*
 * @routine 8007797C ReplayRun
 * WHAT IT DOES: Runs the replay: at each cut the next moment, until the last or
 *   START.
 * HOW: The cuts' frames are in a table, made for the song. It is dark up to the
 *   first frame, and stands still while the race is paused.
 * Entry: nothing. Exit: nothing.
 */
void ReplayRun(void) {
    if (current_task->frames == TICKS(replay_cuts[current_task->stage])) {
        if (ReplayMomentsNext() != 0) {
            if (current_task->stage != LAST_CUT) {
                current_task->stage++;
                riders[0].run_playing = 2;
                riders[0].run_recording = 0;
                views[0].fade = 0;
            } else {
                SongStop(72);
                TaskSetStep(ReplayFadeOut, 0);
            }
        } else {
            SongStop(72);
            TaskSetStep(ReplayFadeOut, 0);
        }
    }
    if (current_task->frames == TICKS(1)) {
        screen_dark = 0;
    }
    if (race_paused == 0) {
        current_task->frames++;
    }
    ReplayFrame();
    if (buttons_pressed[0] & START) {
        SongStop(72);
        TaskSetStep(ReplayFadeOut, 0);
    }
}

/*
 * @routine 80077AD4 ReplayFadeOut
 * WHAT IT DOES: Darkens the screen at the end of the replay.
 * HOW: By 7 in each of the console's frames, then on to RaceEnd.
 * Entry: nothing. Exit: nothing.
 */
void ReplayFadeOut(void) {
    ReplayFrame();
    rumble_on = 0;
    screen_dark += TickStep(7);
    if (screen_dark >= 0xFF) {
        screen_dark = 0xFF;
        TaskSetStep(RaceEnd, 0);
    }
}
