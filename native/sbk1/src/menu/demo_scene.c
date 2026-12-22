/* The staged opening race: four riders on the first course, put back at set
 * frames into states kept for it, seen by one camera shot after another. It
 * runs at 30 ticks a second, as it was recorded, from its first frame to its last. */
#include "sbk.h"

#define START_BUTTON 0x1000
#define WIDE 1.3333334f
#define SNAPSHOTS 16
#define OPEN_HEIGHT 0xB0

typedef struct Task {
    TASK_HEAD;
    s32 time;     /* frames left to show */
    s32 frame;    /* frames shown */
    s32 snapshot; /* the next state to put the riders into */
    s32 shot;     /* the next camera shot; before the scene, frames to wait */
} Task;
TASK_FITS(Task);

extern s16 scene_snapshot_frames[SNAPSHOTS];         /* the frame each state is due at */
extern s16 scene_shot_frames[22];                /* the frame each shot is due at */
extern u8 scene_shots[24];                 /* the shots */
extern Player scene_snapshots[4][SNAPSHOTS];   /* the states */
extern u8 draw_wait_length;
extern u8 screen_fades_white;
extern s16 screen_dark;
extern u8 rumble_on;
extern u8 menu_mode;
extern u8 scene_view_height;
extern u8 scene_fade_step;
extern s16 course;
extern s16 lap_count;
extern s8 rider_count;
extern u8 player_count;
extern u8 race_paused;
extern u8 replay_on;
extern u8 opening_scene_on;
extern u8 lesson_tried;
extern u8 lesson_shown;
extern s16 lift_turn_next;
extern u8 result_kind;
extern s32 scene_signal;
extern Task *current_task;
extern u8 frames_free;
extern u8 drawing_off;
extern s32 buttons_pressed[4];

/*
 * @routine 8003ED00 DemoSceneInit
 * WHAT IT DOES: Sets the opening scene up.
 * HOW: Course 0 with riders 0 to 3 on recorded inputs, one view, everything a
 *   race needs loaded; then DemoSceneWait. Nothing is set up before the game
 *   steps 30 times a second: until then it is run again.
 * Entry: nothing. Exit: the race's globals are set, the screen is dark.
 */
void DemoSceneInit(void) {
    s32 i;

    TickSet(30);
    if (tick_hz != 30) {
        return;
    }
    course = 0;
    race_paused = 0;
    replay_on = 0;
    result_kind = 0;
    opening_scene_on = 1;
    player_count = 4;
    menu_mode = 0;
    lesson_tried = 0;
    lesson_shown = 0;
    riders[0].by_computer = 0;
    riders[1].by_computer = 0;
    riders[2].by_computer = 0;
    riders[3].by_computer = 0;
    riders[0].character = 0;
    riders[1].character = 1;
    riders[2].character = 2;
    riders[3].character = 3;
    riders[0].board = 6;
    riders[1].board = 6;
    riders[2].board = 6;
    riders[3].board = 6;
    riders[0].board_design = 1;
    riders[1].board_design = 2;
    riders[2].board_design = 3;
    riders[3].board_design = 4;
    riders[0].takes_part = 1;
    riders[1].takes_part = 1;
    riders[2].takes_part = 1;
    riders[3].takes_part = 1;
    rider_count = 4;
    lap_count = 2;
    lift_turn_next = 100;
    ObjectListInit(1);
    for (i = 0; i < 4; i++) {
        riders[i].run_recording = 0;
        riders[i].is_ghost = 0;
        riders[i].run_playing = 5;
    }
    if (riders[0].run_playing == 5) {
        FileLoad(FILE_OPENING_SCENE_INPUTS, 0x2B);
    }
    CourseLoadFiles();
    CourseLoadRiders();
    scene_signal = 0;
    CameraResetAll();
    ViewsReset();
    ViewOpen(0, 160, 120, 288, OPEN_HEIGHT, 320, 240, WIDE);
    cameras[0].shown = 1;
    draw_wait_length = 0;
    RidersSetUp();
    PanelInit();
    CourseMakeObjects();
    TaskSetStep(DemoSceneWait, 0);
    screen_dark = 255;
    rumble_on = 0;
    current_task->time = 1185;
    current_task->frame = 0;
    current_task->snapshot = 0;
    current_task->shot = 20;
    scene_fade_step = 0;
    scene_view_height = 0;
}

/*
 * @routine 8003EF7C DemoSceneWait
 * WHAT IT DOES: Waits 20 frames, then starts the opening scene and its music.
 * HOW: Counts the task's last word down, which leaves it at 0 for the shots;
 *   closes the view to no height, clears the fade and starts tune 0.
 * Entry: nothing. Exit: nothing.
 */
void DemoSceneWait(void) {
    current_task->shot--;
    if (current_task->shot == 0) {
        ViewOpen(0, 160, 120, 288, 0, 320, 240, WIDE);
        screen_dark = 0;
        SongPlay(0);
        TaskSetStep(DemoSceneRun, 0);
    }
}

/*
 * @routine 8003F00C DemoSceneRun
 * WHAT IT DOES: One frame of the opening scene.
 * HOW: Opens the view by 16 lines a frame up to OPEN_HEIGHT. When a frame of
 *   scene_snapshot_frames comes, copies the four riders' whole records in, so
 *   the scene never drifts; when one of scene_shot_frames comes, cuts to the next shot
 *   and holds the riders for that frame. Fades out on START or for the last 64
 *   frames; once dark it goes on to DemoSceneEnd.
 * Entry: nothing. Exit: screen_dark is the fade, 255 dark.
 */
void DemoSceneRun(void) {
    s32 i;
    s32 held;

    held = race_paused;
    ViewOpen(0, 160, 120, 288, scene_view_height, 320, 240, WIDE);
    if (scene_view_height != OPEN_HEIGHT) {
        scene_view_height += 16;
        if (scene_view_height == OPEN_HEIGHT) {
            ObjectMake(StartPromptUpdate, 0, 100);
        }
    }
    if (current_task->snapshot < SNAPSHOTS && current_task->frame == scene_snapshot_frames[current_task->snapshot]) {
        for (i = 0; i < 4; i++) {
            riders[i] = scene_snapshots[i][current_task->snapshot];
            /* the states count bytes of the file of animations, the game halfwords */
            riders[i].motion_start /= 2;
            riders[i].motion_at /= 2;
        }
        current_task->snapshot++;
    }
    if (current_task->frame == scene_shot_frames[current_task->shot]) {
        CameraSetMode(0, scene_shots[current_task->shot]);
        current_task->shot++;
        race_paused = 1;
    }
    RidersStep();
    ObjectsRunFirstHalf(99);
    RidersFinishFrame();
    ObjectsRunSecondHalf();
    race_paused = held;
    CameraRunAll();
    current_task->frame++;
    if (current_task->time != 0) {
        current_task->time--;
    }
    if (buttons_pressed[0] & START_BUTTON) {
        if (scene_fade_step == 0) {
            scene_fade_step = 16;
        }
        SongStop(32);
    }
    if (current_task->time <= 64) {
        if (scene_fade_step == 0) {
            scene_fade_step = 4;
        }
        SongStop(130);
    }
    if (scene_fade_step != 0) {
        screen_fades_white = 1;
        screen_dark += scene_fade_step;
    }
    if (screen_dark >= 255) {
        screen_dark = 255;
        drawing_off = 1;
        TickSet(60);
        TaskSetStep(DemoSceneEnd, 0);
    }
}

/*
 * @routine 8003F4B4 DemoSceneEnd
 * WHAT IT DOES: Ends the opening scene.
 * HOW: Waits until frames_free is 2, gives the loaded files back, wakes the task
 *   that waits for this one and ends.
 * Entry: nothing. Exit: scene_signal is 0.
 */
void DemoSceneEnd(void) {
    if (frames_free == 2) {
        rumble_on = 0;
        replay_on = 0;
        DataSlotsFreeScene();
        drawing_off = 0;
        draw_wait_length = 0;
        SoundsSilence();
        scene_signal = 0;
        TaskResume(3);
        TaskEnd(4);
    }
}
