/* The lessons that are shown: a menu to pick one from, then a recorded run that
 * shows it, first in a small window, then full screen. The menu picks 1 to 11
 * in lesson_shown, or 12 to leave. The menu runs at 60 ticks a second, a run
 * at 30, as it was recorded, from its first frame until it has faded out. */
#include "sbk.h"

#define WIDE 1.3333334f
#define WINDOW_ASPECT 2.2857144f
#define OPEN_FRAMES 16
#define LEAVE 12

typedef struct Task {
    TASK_HEAD;
    s32 time; /* frames, or how far a view has opened or faded */
} Task;
TASK_FITS(Task);

/* A recorded run: its course. Its inputs are the file FILE_LESSON_0_INPUTS and on. */
typedef struct LessonRun {
    u8 course;
    u32 inputs;     /* where they lay in the cartridge, not used */
    u32 inputs_end;
} LessonRun;

extern LessonRun lesson_runs[LEAVE];
extern s16 lesson_lengths[16]; /* how many frames each run is shown full screen */
extern u8 draw_wait_length;
extern s16 screen_dark;
extern u8 rumble_on;
extern u8 menu_mode;
extern u8 menu_answer;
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

/*
 * @routine 8003F520 LessonMenuStart
 * WHAT IT DOES: Starts the shown lessons with the first one picked.
 * HOW: Sets lesson_shown and goes on to LessonMenuInit.
 * Entry: nothing. Exit: lesson_shown is 1.
 */
void LessonMenuStart(void) {
    lesson_shown = 1;
    TaskSetStep(LessonMenuInit, 0);
}

/*
 * @routine 8003F554 LessonMenuInit
 * WHAT IT DOES: Sets the menu of the shown lessons up.
 * HOW: Loads its pictures, empties the object list, sets the one view and the shot the
 *   camera takes, makes the two objects of the menu and starts tune 7.
 * Entry: nothing. Exit: menu_answer is 0, no choice yet; the screen is dark.
 */
void LessonMenuInit(void) {
    FileLoad(FILE_OPTION_LABELS, 0x28);
    FileLoad(FILE_BIG_LETTERS, 0x29);
    FileLoad(FILE_MESSAGE_WINDOW, 0x2A);
    FileLoad(FILE_PANEL_SPRITES, 0x1F);
    FileLoad(FILE_TITLE_SCENERY_MODEL, 8);
    FileLoad(FILE_TITLE_SCENERY_PICTURES, 9);
    menu_answer = 0;
    draw_wait_length = 0;
    screen_dark = 255;
    ViewsReset();
    views[0].fade = 0x80;
    ObjectListInit(0);
    ViewOpenFar(0, 160, 120, 288, 208, 320, 240, WIDE);
    CameraResetAll();
    CameraSetMode(0, 31);
    ObjectMakeWithArg(MenuSceneryInit, 0, 100, 0);
    ObjectMake(ItemGuideInit, 0, 100);
    TaskSetStep(LessonMenuFadeIn, 0);
    SongPlay(7);
}

/*
 * @routine 8003F6C0 LessonMenuFadeIn
 * WHAT IT DOES: Fades the menu of the shown lessons in.
 * HOW: Takes 16 off the fade in each of the console's frames; at 0 goes on to LessonMenuRun. The camera and
 *   the objects run meanwhile.
 * Entry: nothing. Exit: nothing.
 */
void LessonMenuFadeIn(void) {
    screen_dark -= TickStep(16);
    if (screen_dark <= 0) {
        screen_dark = 0;
        TaskSetStep(LessonMenuRun, 0);
    }
    CameraRunOne(0);
    ObjectsRun();
}

/*
 * @routine 8003F718 LessonMenuRun
 * WHAT IT DOES: Runs the menu of the shown lessons until a choice is made.
 * HOW: The menu's object sets menu_answer. The music fades only when the choice is to
 *   leave.
 * Entry: nothing. Exit: nothing.
 */
void LessonMenuRun(void) {
    if (menu_answer != 0) {
        if (lesson_shown == LEAVE) {
            SongStop(60);
        }
        TaskSetStep(LessonMenuFadeOut, 0);
    }
    CameraRunOne(0);
    ObjectsRun();
}

/*
 * @routine 8003F778 LessonMenuFadeOut
 * WHAT IT DOES: Fades the menu of the shown lessons out.
 * HOW: Adds 16 to the fade in each of the console's frames; once dark asks for the screen to be given up and
 *   goes on to LessonMenuEnd.
 * Entry: nothing. Exit: nothing.
 */
void LessonMenuFadeOut(void) {
    screen_dark += TickStep(16);
    if (screen_dark >= 255) {
        screen_dark = 255;
        drawing_off = 1;
        TaskSetStep(LessonMenuEnd, 0);
    }
    CameraRunOne(0);
    ObjectsRun();
}

/*
 * @routine 8003F7E4 LessonMenuEnd
 * WHAT IT DOES: Leaves the menu of the shown lessons, for the run picked or for good.
 * HOW: Waits until frames_free is 2 and gives the loaded files back. A lesson goes on to
 *   LessonShowInit; LEAVE wakes the task that waits for this one and ends.
 * Entry: nothing. Exit: nothing.
 */
void LessonMenuEnd(void) {
    if (frames_free == 2) {
        DataSlotsFreeScene();
        drawing_off = 0;
        draw_wait_length = 0;
        if (lesson_shown != LEAVE) {
            TaskSetStep(LessonShowInit, 0);
        } else {
            scene_signal = 0;
            TaskResume(3);
            TaskEnd(4);
        }
    }
}

/*
 * @routine 8003F864 LessonShowInit
 * WHAT IT DOES: Sets the picked lesson's recorded run up in a small window, its text
 *   under it.
 * HOW: A race of four riders on recorded inputs (run_playing is 5), its course and inputs from
 *   lesson_runs. The display is made for one view, player_count being 1 only for that call.
 *   Nothing is set up before the game steps 30 times a second: until then it is run again.
 * Entry: nothing. Exit: the race's globals are set, scene_signal is 1, the screen is dark.
 */
void LessonShowInit(void) {
    s32 i;

    TickSet(30);
    if (tick_hz != 30) {
        return;
    }
    course = lesson_runs[lesson_shown].course;
    race_paused = 0;
    replay_on = 0;
    result_kind = 0;
    opening_scene_on = 0;
    lesson_tried = 0;
    menu_mode = 0;
    skill_game = 0;
    RandomRestart();
    riders[0].by_computer = 0;
    riders[1].by_computer = 0;
    riders[2].by_computer = 0;
    riders[3].by_computer = 0;
    riders[0].character = 0;
    riders[1].character = 1;
    riders[2].character = 2;
    riders[3].character = 3;
    riders[0].board = 0;
    riders[1].board = 0;
    riders[2].board = 0;
    riders[3].board = 0;
    riders[0].board_design = 3;
    riders[1].board_design = 5;
    riders[2].board_design = 6;
    riders[3].board_design = 7;
    riders[0].rider_number = 0;
    riders[1].rider_number = 1;
    riders[2].rider_number = 2;
    riders[3].rider_number = 3;
    player_count = 4;
    riders[0].takes_part = 1;
    riders[1].takes_part = 1;
    riders[2].takes_part = 1;
    riders[3].takes_part = 1;
    rider_count = 4;
    lap_count = 5;
    lift_turn_next = 100;
    ObjectListInit(1);
    for (i = 0; i < 4; i++) {
        riders[i].run_recording = 0;
        riders[i].is_ghost = 0;
        riders[i].run_playing = 5;
    }
    FileLoad(FILE_LESSON_0_INPUTS + lesson_shown, 0x2B);
    CourseLoadFiles();
    CourseLoadRiders();
    CameraResetAll();
    ViewsReset();
    draw_wait_length = 0;
    RidersSetUp();
    player_count = 1;
    PanelInit();
    player_count = 4;
    ViewOpen(0, 160, 80, 264, 120, 320, 140, WINDOW_ASPECT);
    cameras[0].shown = 1;
    draw_wait_length = 0;
    CourseMakeObjects();
    screen_dark = 255;
    rumble_on = 0;
    scene_signal = 1;
    FileLoad(FILE_BIG_LETTERS, 0x29);
    FileLoad(FILE_MESSAGE_WINDOW, 0x2A);
    menu_answer = 0;
    ObjectMake(ItemPageInit, 0, 100);
    ObjectMake(CornerMarksInit, 0, 100);
    TaskSetStep(LessonShowFadeIn, 0);
    SongPlay(7);
}

/*
 * @routine 8003FB70 LessonShowFadeIn
 * WHAT IT DOES: Fades the lesson's window in.
 * HOW: Takes 16 off the fade each frame, goes on to LessonShowText when it falls below 0.
 *   The race runs meanwhile.
 * Entry: nothing. Exit: nothing.
 */
void LessonShowFadeIn(void) {
    screen_dark -= 16;
    if (screen_dark < 0) {
        screen_dark = 0;
        TaskSetStep(LessonShowText, 0);
    }
    RidersStep();
    ObjectsRunFirstHalf(99);
    RidersFinishFrame();
    ObjectsRunSecondHalf();
    CameraRunAll();
    views[0].fade = 0x80;
}

/*
 * @routine 8003FBE8 LessonShowText
 * WHAT IT DOES: Runs the lesson in its window until its text has been read.
 * HOW: The text's object sets menu_answer; then the music fades and LessonShowOpen opens
 *   the window.
 * Entry: nothing. Exit: nothing.
 */
void LessonShowText(void) {
    RidersStep();
    ObjectsRunFirstHalf(99);
    RidersFinishFrame();
    ObjectsRunSecondHalf();
    CameraRunAll();
    if (menu_answer != 0) {
        current_task->time = 0;
        SongStop(32);
        TaskSetStep(LessonShowOpen, 0);
    }
    views[0].fade = 0x80;
}

/*
 * @routine 8003FC60 LessonShowOpen
 * WHAT IT DOES: Opens the lesson's window to the full screen in 16 frames.
 * HOW: Moves the view's middle, size and aspect in a straight line from the window's to
 *   the screen's; at the end sets the screen's own, starts tune 15 and goes on to
 *   LessonShowRun.
 * Entry: nothing. Exit: nothing.
 */
void LessonShowOpen(void) {
    s16 clip_width;
    s16 y;
    s16 clip_height;
    s16 height;
    f32 aspect;

    current_task->time++;
    clip_width = current_task->time * 24 / OPEN_FRAMES + 264;
    y = current_task->time * 40 / OPEN_FRAMES + 80;
    clip_height = current_task->time * 88 / OPEN_FRAMES + 120;
    height = current_task->time * 100 / OPEN_FRAMES + 140;
    aspect = current_task->time * -0.9523809523809523 / OPEN_FRAMES + 2.2857142857142856;
    ViewOpen(0, 160, y, clip_width, clip_height, 320, height, aspect);
    if (current_task->time == OPEN_FRAMES) {
        SongPlay(15);
        ViewOpen(0, 160, 120, 288, 208, 320, 240, WIDE);
        current_task->time = 0;
        TaskSetStep(LessonShowRun, 0);
    }
    RidersStep();
    ObjectsRunFirstHalf(99);
    RidersFinishFrame();
    ObjectsRunSecondHalf();
    CameraRunAll();
}

/*
 * @routine 8003FE54 LessonShowRun
 * WHAT IT DOES: Shows the lesson's run full screen for its time.
 * HOW: Counts frames up to the lesson's number in lesson_lengths, then fades the music and
 *   goes on to LessonShowFadeOut.
 * Entry: nothing. Exit: scene_signal is 0.
 */
void LessonShowRun(void) {
    scene_signal = 0;
    RidersStep();
    ObjectsRunFirstHalf(99);
    RidersFinishFrame();
    ObjectsRunSecondHalf();
    CameraRunAll();
    PanelStep();
    current_task->time++;
    if (current_task->time == lesson_lengths[lesson_shown]) {
        TaskSetStep(LessonShowFadeOut, 0);
        SongStop(64);
    }
}

/*
 * @routine 8003FEF4 LessonShowFadeOut
 * WHAT IT DOES: Fades the lesson's run out while it goes on.
 * HOW: Adds 16 to the fade each frame; from 255 on asks for the screen to be given up
 *   and goes on to LessonShowEnd. The fade is left above 255.
 * Entry: nothing. Exit: nothing.
 */
void LessonShowFadeOut(void) {
    RidersStep();
    ObjectsRunFirstHalf(99);
    RidersFinishFrame();
    ObjectsRunSecondHalf();
    CameraRunAll();
    PanelStep();
    screen_dark += 16;
    if (screen_dark >= 255) {
        drawing_off = 1;
        TickSet(60);
        TaskSetStep(LessonShowEnd, 0);
    }
}

/*
 * @routine 8003FF78 LessonShowEnd
 * WHAT IT DOES: Goes from a lesson's run back to the menu.
 * HOW: Waits until frames_free is 2, gives the loaded files back and sets the menu up
 *   again.
 * Entry: nothing. Exit: nothing.
 */
void LessonShowEnd(void) {
    if (frames_free == 2) {
        SoundsSilence();
        DataSlotsFreeScene();
        drawing_off = 0;
        draw_wait_length = 0;
        TaskSetStep(LessonMenuInit, 0);
    }
}
