/* The race the title shows when nobody plays: one of five recorded races, each
 * in turn, faded in and out, until its time is up or START is pressed. */
#include "sbk.h"

#define DEMOS 5
#define START_BUTTON 0x1000
#define WIDE 1.3333334f

typedef struct Task {
    u8 pad00[0x18];
    s32 time;  /* 0x18 frames left to show */
    s32 fade;  /* 0x1C what the fade grows by each frame, 0 before the end */
    s32 unread; /* set and never read */
    s32 wait;  /* 0x24 frames to wait before the race shows */
} Task;

/* One recorded race. */
typedef struct DemoRace {
    u8 course;
    u8 mode;
    u8 skill_game;
    u8 split; /* 0 shows one view, anything else four */
    u8 *inputs;
    u8 *inputs_end;
    u8 rider[4];
} DemoRace; /* 0x10 */

typedef struct View {
    u8 pad00[0xAC];
    s8 shown; /* 0xAC */
    u8 padAD[3];
} View; /* 0xB0 */

extern u8 demo_index;
extern DemoRace demo_races[DEMOS];
extern u8 draw_wait_length;
extern u8 screen_fades_white;
extern s16 screen_dark;
extern u8 rumble_on;
extern u8 menu_mode;
extern View cameras[4];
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
extern u8 skill_game;
extern u8 result_kind;
extern s32 scene_signal;
extern Task *current_task;
extern u8 frames_free;
extern u8 drawing_off;
extern s32 buttons_pressed[4];

void DemoRaceWait(void);
void DemoRaceRun(void);
void DemoRaceEnd(void);
void RandomRestart(void);
void FileLoadPacked(u8 *start, u8 *end, s32 slot);
void CourseLoadFiles(void);
void CourseLoadRiders(void);
void CourseMakeObjects(void);
void DataSlotsFreeScene(void);
void StartPromptUpdate(Object *o);
void CameraResetAll(void);
void CameraRunAll(void);
void ViewsReset(void);
void ViewOpen(s32 view, s32 x, s32 y, u16 clip_width, s32 clip_height, s32 width, s32 height, f32 aspect);
void ObjectListInit(s32 mode);
void ObjectsRunFirstHalf(s32 last);
void ObjectsRunSecondHalf(void);
Object *ObjectMake(void (*update)(Object *), u16 pool, s32 priority);
void SongStop(s32 frames);
void SoundsSilence(void);
void SongPlayForCourse(void);
void PanelInit(void);
void PanelStep(void);
void RidersSetUp(void);
void RidersStep(void);
void RidersFinishFrame(void);
void TaskEnd(s32 priority);
void TaskSetStep(void (*update)(void), s32 which);
void TaskResume(s32 id);

/*
 * @routine 8003E600 DemoRaceInit
 * WHAT IT DOES: Sets the title's next recorded race up.
 * HOW: Takes the course, the mode, the riders and the place of the recorded
 *   inputs from demo_races, loads everything a race needs, makes one view or
 *   four, and goes on to DemoRaceWait. Each rider follows recorded inputs
 *   (run_playing is 5).
 * Entry: nothing. Exit: the race's globals are set, the screen is dark.
 */
void DemoRaceInit(void) {
    s32 i;

    course = demo_races[demo_index].course;
    race_paused = 0;
    replay_on = 0;
    result_kind = 0;
    opening_scene_on = 0;
    lesson_tried = 0;
    lesson_shown = 0;
    menu_mode = demo_races[demo_index].mode;
    skill_game = demo_races[demo_index].skill_game;
    RandomRestart();
    riders[0].by_computer = 0;
    riders[1].by_computer = 0;
    riders[2].by_computer = 0;
    riders[3].by_computer = 0;
    riders[0].character = demo_races[demo_index].rider[0];
    riders[1].character = demo_races[demo_index].rider[1];
    riders[2].character = demo_races[demo_index].rider[2];
    riders[3].character = demo_races[demo_index].rider[3];
    riders[0].board = 6;
    riders[1].board = 6;
    riders[2].board = 6;
    riders[3].board = 6;
    riders[0].board_design = 1;
    riders[1].board_design = 2;
    riders[2].board_design = 3;
    riders[3].board_design = 4;
    if (menu_mode == 0) {
        riders[0].takes_part = 1;
        riders[1].takes_part = 1;
        riders[2].takes_part = 1;
        riders[3].takes_part = 1;
        rider_count = 4;
        player_count = 4;
    } else {
        riders[0].takes_part = 1;
        riders[1].takes_part = 0;
        riders[2].takes_part = 0;
        riders[3].takes_part = 0;
        rider_count = 1;
        player_count = 1;
    }
    lap_count = 2;
    lift_turn_next = 100;
    if (menu_mode == 0) {
        ObjectListInit(1);
    } else {
        ObjectListInit(2);
    }
    for (i = 0; i < 4; i++) {
        riders[i].run_recording = 0;
        riders[i].is_ghost = 0;
        riders[i].run_playing = 5;
    }
    FileLoadPacked(demo_races[demo_index].inputs, demo_races[demo_index].inputs_end, 0x2B);
    CourseLoadFiles();
    CourseLoadRiders();
    scene_signal = 0;
    CameraResetAll();
    ViewsReset();
    cameras[0].shown = 1;
    draw_wait_length = 0;
    RidersSetUp();
    if (demo_races[demo_index].split == 0) {
        player_count = 1;
    }
    PanelInit();
    if (player_count == 1) {
        ViewOpen(0, 160, 120, 288, 208, 320, 240, WIDE);
        cameras[0].shown = 1;
        draw_wait_length = 0;
    } else {
        ViewOpen(0, 87, 67, 144, 104, 160, 120, WIDE);
        ViewOpen(1, 87, 173, 144, 104, 160, 120, WIDE);
        ViewOpen(2, 233, 67, 144, 104, 160, 120, WIDE);
        ViewOpen(3, 233, 173, 144, 104, 160, 120, WIDE);
        cameras[0].shown = 1;
        cameras[1].shown = 1;
        cameras[2].shown = 1;
        cameras[3].shown = 1;
        draw_wait_length = 1;
    }
    if (menu_mode == 0) {
        player_count = 4;
    }
    CourseMakeObjects();
    TaskSetStep(DemoRaceWait, 0);
    screen_dark = 255;
    rumble_on = 0;
    current_task->time = 900;
    current_task->fade = 0;
    current_task->unread = 0;
    current_task->wait = 20;
}

/*
 * @routine 8003EA78 DemoRaceWait
 * WHAT IT DOES: Holds the recorded race back for 20 frames, then starts it with
 *   the course's music.
 * HOW: Counts the task's wait down; at 0 starts the music, makes the title's
 *   caption object and goes on to DemoRaceRun.
 * Entry: nothing. Exit: nothing.
 */
void DemoRaceWait(void) {
    current_task->wait--;
    if (current_task->wait == 0) {
        SongPlayForCourse();
        ObjectMake(StartPromptUpdate, 0, 100);
        TaskSetStep(DemoRaceRun, 0);
    }
}

/*
 * @routine 8003EAF0 DemoRaceRun
 * WHAT IT DOES: One frame of the recorded race.
 * HOW: Fades in, runs the riders, the objects and the views, and counts the
 *   time down. At 0 it fades out slowly, on START four times as fast; once dark
 *   it asks for the screen to be given up and goes on to DemoRaceEnd.
 * Entry: nothing. Exit: screen_dark is the fade, 255 dark.
 */
void DemoRaceRun(void) {
    if (current_task->fade == 0) {
        screen_dark -= 16;
        if (screen_dark < 0) {
            screen_dark = 0;
        }
    }
    RidersStep();
    ObjectsRunFirstHalf(99);
    RidersFinishFrame();
    ObjectsRunSecondHalf();
    CameraRunAll();
    PanelStep();
    if (current_task->time != 0) {
        current_task->time--;
    } else if (current_task->fade == 0) {
        current_task->fade = 4;
        SongStop(120);
    }
    if ((buttons_pressed[0] & START_BUTTON) && current_task->fade == 0) {
        current_task->fade = 16;
        SongStop(30);
    }
    if (current_task->fade != 0) {
        screen_fades_white = 1;
        screen_dark += current_task->fade;
        if (screen_dark >= 255) {
            screen_dark = 255;
            drawing_off = 1;
            TaskSetStep(DemoRaceEnd, 0);
        }
    }
}

/*
 * @routine 8003EC6C DemoRaceEnd
 * WHAT IT DOES: Ends the recorded race and picks the one for the next time.
 * HOW: Waits until frames_free is 2, steps demo_index round the five races, gives
 *   the loaded files back, wakes the task that waits for this one and ends.
 * Entry: nothing. Exit: demo_index is the next race, scene_signal is 0.
 */
void DemoRaceEnd(void) {
    if (frames_free == 2) {
        demo_index++;
        if (demo_index >= DEMOS) {
            demo_index = 0;
        }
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
