/* The replay after a time trial: the moments of the run, one after the other,
 * cut to the music. */
#include "sbk.h"

#define START 0x1000
#define RIDERS 4
#define DARK_COURSE 6
#define LAST_CUT 11

typedef struct Task {
    /* 0x00 */ u8 pad00[0x18];
    /* 0x18 */ s32 frames;
    /* 0x1C */ s32 step;
    /* 0x20 */ s32 hold;
} Task;

typedef struct Camera {
    /* 0x00 */ u8 pad00[0xAC];
    /* 0xAC */ s8 shown;
    /* 0xAD */ u8 padAD[3];
} Camera; /* 0xB0 */

typedef struct View {
    /* 0x00 */ u8 pad00[8];
    /* 0x08 */ s16 fade; /* how black it is, 0 to 255 */
    /* 0x0A */ u8 pad0A[0xA6];
} View; /* 0xB0 */

#define RUN_FRAMES 0x1194 /* 2 minutes 30 seconds */

/* A run as it is recorded, frame by frame. */
typedef struct Run {
    /* 0x00 */ s32 frame;
    /* 0x04 */ s32 length;
    /* 0x08 */ s8 good; /* 0 when the run did not fit */
    /* 0x09 */ s8 course;
    /* 0x0A */ s8 character;
    /* 0x0B */ s8 board;
    /* 0x0C */ s8 design;
    /* 0x000D */ s8 stick_x[RUN_FRAMES];
    /* 0x11A1 */ s8 stick_y[RUN_FRAMES];
    /* 0x2335 */ u8 buttons[RUN_FRAMES];
} Run; /* 0x34CC */

extern u8 narrow_letters_file[];      /* pictures, in the cartridge */
extern u8 menu_windows_file[];
extern u16 replay_cuts[];     /* the frame of each cut */
extern u8 draw_wait_length;        /* the screen is split */
extern s16 screen_dark;      /* how dark the screen is, 0 to 0xFF */
extern u8 rumble_on;
extern s16 loaded_blocks[];     /* the memory blocks things were loaded to */
extern Camera cameras[4];
extern View views[4];
extern s16 course;       /* the course */
extern s16 lap_count;       /* the laps */
extern s8 rider_count;        /* how many ride */
extern u8 race_paused;        /* the race is paused */
extern u8 replay_on;        /* this is the replay */
extern s16 lift_turn_next;
extern u8 result_kind;
extern s8 result_best;
extern s32 scene_signal;
extern Task *current_task;     /* the task being run */
extern u8 drawing_off;
extern s32 buttons_pressed[];     /* the buttons just pressed, by controller */

void MemoryNothing(void);
s32 MemoryGive(s32 block);
void *MemoryAddress(s16 block);
void RandomRestartCourse(void);
void FileLoadPacked(void *start, void *end, s32 block);
void CourseMakeObjects(void);
void GhostNoticeUpdate(Object *);
void BlinkingMarkUpdate(Object *);
void CameraResetAll(void);
void ViewsReset(void);
void ViewOpen(s32 number, s32 x, s32 y, u16 width, u16 height, u16 port_width, u16 port_height, f32 aspect);
void ViewOpenNear(s32 number, s32 x, s32 y, u16 width, u16 height, u16 port_width, u16 port_height, f32 aspect);
void ObjectListInit(s32 mode);
Object *ObjectMake();
void SongPlay(s32 song);
void SongStop(s32 speed);
s32 ReplayMomentsNext(void);
s32 ReplayMomentsAny(void);
void ReplayFrame(void);
void PanelInit(void);
void RidersSetUp(void);
void TaskSetStep(void (*scene)(void), s32 which);
void RaceEnd(void);
void ReplayRun(void);
void ReplayFadeOut(void);

/*
 * @routine 80077554 ReplayInit
 * WHAT IT DOES: Sets the replay up, or leaves when there is nothing to show.
 * HOW: Winds the run back, gives the race's pictures back, and sets up one
 *   rider who rides the run again in a slightly smaller view.
 * Entry: nothing. Exit: nothing.
 */
void ReplayInit(void) {
    s32 i;
    s32 unused[4];
    Run *run;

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
    FileLoadPacked(narrow_letters_file, menu_windows_file, 41);
    cameras[0].shown = 1;
    draw_wait_length = 0;
    RandomRestartCourse();
    RidersSetUp();
    PanelInit();
    CourseMakeObjects();
    screen_dark = 0xFF;
    MemoryNothing();
    SongPlay(0);
    current_task->frames = 0;
    current_task->step = 0;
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
    s32 unused;
    if (current_task->frames == replay_cuts[current_task->step]) {
        if (ReplayMomentsNext() != 0) {
            if (current_task->step != LAST_CUT) {
                current_task->step++;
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
    if (current_task->frames == 1) {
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
 * HOW: In steps of 7, then on to RaceEnd.
 * Entry: nothing. Exit: nothing.
 */
void ReplayFadeOut(void) {
    ReplayFrame();
    rumble_on = 0;
    screen_dark += 7;
    if (screen_dark >= 0xFF) {
        screen_dark = 0xFF;
        TaskSetStep(RaceEnd, 0);
    }
}
