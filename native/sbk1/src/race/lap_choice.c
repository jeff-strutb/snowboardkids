/* The choice of how many laps a race of two or more has. */
#include "sbk.h"

#define MOST_LAPS 9
#define UP 0x10800   /* the cross or the stick */
#define DOWN 0x20400
#define TAKE 0x9000  /* A or START */

extern u8 draw_wait_length;            /* the screen is split */
extern s16 screen_dark;      /* how dark the screen is, 0 to 0xFF */
extern u8 menu_mode;            /* 0 battle, 1 skill, 2 time trial */
extern s16 course;           /* the course */
extern s16 lap_count;           /* the laps */
extern u8 player_count;            /* how many play */
extern s32 scene_signal;
extern u8 frames_free;            /* 2 when the drawing has come to a stop */
extern u8 drawing_off;            /* asks for that */
extern s32 buttons_pressed[];         /* the buttons just pressed, by controller */
extern u8 laps_choosable;            /* the laps may be chosen */

/*
 * @routine 80077DA0 LapChoiceInit
 * WHAT IT DOES: Gives the race the course's own laps and, for a battle of two
 *   or more, opens the choice of them.
 * HOW: Only when laps_choosable allows it. Loads the screen's pictures and the one
 *   of the course; the eighth course has none.
 * Entry: the course in course. Exit: nothing.
 */
void LapChoiceInit(void) {
    lap_count = course_info[course].laps;
    if (menu_mode != 0) {
        TaskSetStep(RaceInit, 0);
        return;
    }
    if (player_count == 1) {
        TaskSetStep(RaceInit, 0);
        return;
    }
    if (laps_choosable == 0) {
        TaskSetStep(RaceInit, 0);
        return;
    }
    ViewsReset();
    draw_wait_length = 0;
    FileLoad(FILE_BIG_LETTERS, 41);
    FileLoad(FILE_MESSAGE_WINDOW, 42);
    FileLoad(FILE_MENU_BACKGROUND, 38);
    FileLoad(FILE_OPTION_LABELS, 40);
    switch (course) {
    case 0:
    case 1:
    case 2:
    case 3:
    case 4:
    case 5:
    case 6:
    case 8:
    case 9:
        FileLoad(FILE_COURSE_0_SPRITES + course, 29);
        break;
    }
    FileLoad(FILE_EFFECT_SPRITES, 28);
    ObjectListInit(0);
    scene_signal = 0;
    ObjectMakeWithArg(LapSelectInit, 0, 100, 0);
    ObjectMake(MenuBackgroundInit, 0, 94);
    TaskSetStep(LapChoiceRun, 0);
    SongPlay(7);
}

/*
 * @routine 80078078 LapChoiceRun
 * WHAT IT DOES: Lets the first player choose the laps, 1 to 9.
 * HOW: Down is one more, up one less. Only once the screen is light.
 * Entry: nothing. Exit: nothing.
 */
void LapChoiceRun(void) {
    screen_dark -= TickStep(16);
    if (screen_dark < 0) {
        screen_dark = 0;
        if ((buttons_pressed[0] & DOWN) && lap_count != MOST_LAPS) {
            SoundPlay(25, 50);
            lap_count++;
        }
        if ((buttons_pressed[0] & UP) && lap_count != 1) {
            SoundPlay(25, 50);
            lap_count--;
        }
        if (buttons_pressed[0] & TAKE) {
            scene_signal = 1;
            SoundPlay(24, 50);
            SongStop(60);
            TaskSetStep(LapChoiceFadeOut, 0);
        }
    }
    ObjectsRun();
}

/*
 * @routine 80078198 LapChoiceFadeOut
 * WHAT IT DOES: Darkens the screen after the choice.
 * HOW: By 16 in each of the console's frames, then asks for the drawing to stop.
 * Entry: nothing. Exit: nothing.
 */
void LapChoiceFadeOut(void) {
    screen_dark += TickStep(16);
    if (screen_dark >= 0x100) {
        screen_dark = 0xFF;
        drawing_off = 1;
        TaskSetStep(LapChoiceEnd, 0);
    }
    ObjectsRun();
}

/*
 * @routine 800781FC LapChoiceEnd
 * WHAT IT DOES: Goes on to the race once the last picture is drawn.
 * HOW: Waits for the drawing to stop, then RaceInit.
 * Entry: nothing. Exit: nothing.
 */
void LapChoiceEnd(void) {
    if (frames_free == 2) {
        DataSlotsFreeScene();
        drawing_off = 0;
        draw_wait_length = 0;
        TaskSetStep(RaceInit, 0);
    }
}
