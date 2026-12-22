/* The scene that shows a new level has been opened, after a race that brought
 * the last first place needed for it. Without one it is passed over. */
#include "sbk.h"
#include "save.h"

typedef struct Task {
    TASK_HEAD;
    s32 timer;  /* ticks */
} Task;
TASK_FITS(Task);

extern u8 level_scene_company[][4]; /* the four who stand by, for each character */
extern u8 last_course_won;
extern u8 draw_wait_length;    /* frames to wait between two that are drawn */
extern s16 screen_dark;   /* how dark the screen is */
extern u8 menu_mode;    /* the mode: 0 battle */
extern u8 player_count;    /* how many play */
extern u8 frames_free;    /* frames that are free to be built */
extern u8 drawing_off;    /* 1: nothing is drawn */
extern Task *current_task; /* the task being run */

/*
 * @routine 8003DFD0 LevelSceneStart
 * WHAT IT DOES: Opens the next level when its first places are won, and sets up
 *   the scene that shows it.
 * HOW: Only for one player in the battle mode. Level 1 takes a first place on
 *   courses 0 to 4 and 9, level 2 on course 5, level 3 on course 6. When no
 *   level opens the task that waits is let go on and this one ends at once.
 *   Otherwise the scene's files are loaded, three views are set up, and the
 *   objects made: the rider played and the four who stand by.
 * Entry: nothing. Exit: the level, last_course_won when it is the last; the screen is
 *   dark.
 */
void LevelSceneStart(void) {
    s32 all;
    s32 i;
    s32 opened;

    opened = 0;
    if (menu_mode == 0 && player_count == 1) {
        if (save_records[0].courses_open == 2 && save_records[0].best_place[6] == 1) {
            save_records[0].courses_open = 3;
            last_course_won = 1;
            opened = 3;
        }
        if (save_records[0].courses_open == 1 && save_records[0].best_place[5] == 1) {
            opened = 2;
            save_records[0].courses_open = 2;
        }
        if (save_records[0].courses_open == 0 && save_records[0].best_place[9] == 1) {
            all = 1;
            for (i = 0; i < 5; i++) {
                if (save_records[0].best_place[i] != 1) {
                    all = 0;
                }
            }
            if (all) {
                save_records[0].courses_open = opened = 1;
            }
        }
    }
    if (opened == 0) {
        TaskResume(2);
        TaskEnd(4);
    } else {
        FigureLoadOtherMotions();
        FileLoad(FILE_SNOWFLAKE_SPRITES, 0x2A);
        FileLoad(FILE_REWARD_WORDS, 0x22);
        FileLoad(FILE_REWARD_STAND_MODEL, 8);
        FileLoad(FILE_REWARD_STAND_PICTURES, 9);
        FileLoad(FILE_COURSE_0_MODEL + 9, 0xE);
        FileLoad(FILE_COURSE_0_PICTURES + 9, 0x12);
        ObjectListInit(2);
        CameraResetAll();
        CameraForceMode(0, 0x1D);
        CameraForceMode(1, 0x1D);
        CameraForceMode(2, 0x1D);
        ViewsReset();
        ViewOpen(0, 160, 120, 288, 192, 320, 240, 1.3333334f);
        ViewOpen(1, 160, 120, 288, 192, 320, 240, 1.3333334f);
        ViewOpen(2, 160, 120, 288, 192, 320, 240, 1.3333334f);
        ViewMark(2);
        screen_dark = 0xFF;
        current_task->timer = TICKS(5);
        ObjectMakeWithArg(RewardSceneryInit, 0, 100, opened - 1);
        ObjectMake(RewardTitleInit, 0, 100);
        ObjectMakeWithArg(RewardLineInit, 0, 100, opened - 1);
        ObjectMakeWithArg(RewardFrontRiderInit, 0, 100, riders[0].character);
        RewardRowRiderMake(1, level_scene_company[riders[0].character][0]);
        RewardRowRiderMake(2, level_scene_company[riders[0].character][1]);
        RewardRowRiderMake(3, level_scene_company[riders[0].character][2]);
        RewardRowRiderMake(4, level_scene_company[riders[0].character][3]);
        TaskSetStep(LevelSceneDark, 0);
    }
}

/*
 * @routine 8003E3AC LevelSceneDark
 * WHAT IT DOES: The first frames of the scene, still dark, up to the start of
 *   its tune.
 * HOW: Counts the timer down, then sets it to 300 for the next routine. The
 *   objects are run and all three views drawn. A flake of snow is made in each of
 *   the console's frames.
 * Entry: nothing. Exit: nothing.
 */
void LevelSceneDark(void) {
    current_task->timer--;
    if (current_task->timer == 0) {
        SongPlay(4);
        current_task->timer = TICKS(300);
        TaskSetStep(LevelSceneShow, 0);
    }
    if (TICK_WHOLE) {
        ObjectMakeWithArg(MenuSnowInit, 5, 100, 0);
    }
    CameraRunOne(0);
    CameraRunOne(1);
    CameraRunOne(2);
    ObjectsRun();
}

/*
 * @routine 8003E45C LevelSceneShow
 * WHAT IT DOES: Shows the scene.
 * HOW: Brightens by 8 in each of the console's frames. After 300 frames the tune is faded out. Only two
 *   of the views are drawn.
 * Entry: nothing. Exit: screen_dark is how dark the screen is.
 */
void LevelSceneShow(void) {
    screen_dark -= TickStep(8);
    if (screen_dark < 0) {
        screen_dark = 0;
    }
    current_task->timer--;
    if (current_task->timer == 0) {
        SongStop(126);
        TaskSetStep(LevelSceneDarken, 0);
    }
    if (TICK_WHOLE) {
        ObjectMakeWithArg(MenuSnowInit, 5, 100, 0);
    }
    CameraRunOne(0);
    CameraRunOne(1);
    ObjectsRun();
}

/*
 * @routine 8003E514 LevelSceneDarken
 * WHAT IT DOES: Darkens the scene at its end.
 * HOW: By 4 in each of the console's frames; once dark, drawing is stopped. The largest darkness is
 *   then put in the task's timer, not in the darkness, which goes a point past
 *   it: a slip of the original.
 * Entry: nothing. Exit: screen_dark is how dark the screen is, drawing_off is 1
 *   at the end.
 */
void LevelSceneDarken(void) {
    screen_dark += TickStep(4);
    if (screen_dark >= 0xFF) {
        current_task->timer = 0xFF;
        drawing_off = 1;
        TaskSetStep(LevelSceneEnd, 0);
    }
    if (TICK_WHOLE) {
        ObjectMakeWithArg(MenuSnowInit, 5, 100, 0);
    }
    CameraRunOne(0);
    CameraRunOne(1);
    ObjectsRun();
}

/*
 * @routine 8003E5A8 LevelSceneEnd
 * WHAT IT DOES: Clears the scene away and goes back.
 * HOW: Waits until both frames are free, so that nothing drawn is still in use;
 *   then the task that waits is let go on and this one ends.
 * Entry: nothing. Exit: drawing is allowed again.
 */
void LevelSceneEnd(void) {
    if (frames_free == 2) {
        DataSlotsFreeScene();
        drawing_off = 0;
        draw_wait_length = 0;
        TaskResume(2);
        TaskEnd(4);
    }
}
