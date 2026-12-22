/* The choice of how many laps a race of two or more has. */
#include "sbk.h"

#define MOST_LAPS 9
#define UP 0x10800   /* the cross or the stick */
#define DOWN 0x20400
#define TAKE 0x9000  /* A or START */

typedef struct CourseData {
    s16 laps;
    s16 pad02[35];
} CourseData; /* 0x48 */

/* Pictures, in the cartridge. */
extern u8 effect_sprites_file[];
extern u8 course_0_sprites_file[];
extern u8 course_1_sprites_file[];
extern u8 course_2_sprites_file[];
extern u8 course_3_sprites_file[];
extern u8 course_4_sprites_file[];
extern u8 course_5_sprites_file[];
extern u8 course_6_sprites_file[];
extern u8 course_8_sprites_file[];
extern u8 course_9_sprites_file[];
extern u8 board_designs_file[];
extern u8 option_labels_file[];
extern u8 rider_0_motions_file[];
extern u8 big_letters_file[];
extern u8 narrow_letters_file[];
extern u8 menu_background_file[];
extern u8 menu_background_file_end[];
extern u8 message_window_file[];
extern u8 message_window_file_end[];

extern CourseData course_laps[];  /* the laps a course has by itself */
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

void MenuBackgroundInit(Object *);
void FileLoadPacked(void *start, void *end, s32 block);
void DataSlotsFreeScene(void);
void LapSelectInit(Object *);
void ViewsReset(void);
void ObjectListInit(s32 mode);
void ObjectsRun(void);
Object *ObjectMake();
Object *ObjectMakeWithArg();
void SongPlay(s32 song);
void SongStop(s32 speed);
s32 SoundPlay(s16 sound, s16 priority);
void RaceInit(void);
void TaskSetStep(void (*scene)(void), s32 which);
void LapChoiceRun(void);
void LapChoiceFadeOut(void);
void LapChoiceEnd(void);

/*
 * @routine 80077DA0 LapChoiceInit
 * WHAT IT DOES: Gives the race the course's own laps and, for a battle of two
 *   or more, opens the choice of them.
 * HOW: Only when laps_choosable allows it. Loads the screen's pictures and the one
 *   of the course; the eighth course has none.
 * Entry: the course in course. Exit: nothing.
 */
void LapChoiceInit(void) {
    lap_count = course_laps[course].laps;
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
    FileLoadPacked(big_letters_file, narrow_letters_file, 41);
    FileLoadPacked(message_window_file, message_window_file_end, 42);
    FileLoadPacked(menu_background_file, menu_background_file_end, 38);
    FileLoadPacked(option_labels_file, rider_0_motions_file, 40);
    switch (*(u16 *)&course) {
    case 0:
        FileLoadPacked(course_0_sprites_file, course_1_sprites_file, 29);
        break;
    case 1:
        FileLoadPacked(course_1_sprites_file, course_2_sprites_file, 29);
        break;
    case 2:
        FileLoadPacked(course_2_sprites_file, course_3_sprites_file, 29);
        break;
    case 3:
        FileLoadPacked(course_3_sprites_file, course_4_sprites_file, 29);
        break;
    case 4:
        FileLoadPacked(course_4_sprites_file, course_5_sprites_file, 29);
        break;
    case 5:
        FileLoadPacked(course_5_sprites_file, course_6_sprites_file, 29);
        break;
    case 6:
        FileLoadPacked(course_6_sprites_file, course_8_sprites_file, 29);
        break;
    case 8:
        FileLoadPacked(course_8_sprites_file, course_9_sprites_file, 29);
        break;
    case 9:
        FileLoadPacked(course_9_sprites_file, board_designs_file, 29);
        break;
    }
    FileLoadPacked(effect_sprites_file, course_0_sprites_file, 28);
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
    screen_dark -= 16;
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
 * HOW: In steps of 16, then asks for the drawing to stop.
 * Entry: nothing. Exit: nothing.
 */
void LapChoiceFadeOut(void) {
    screen_dark += 16;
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
