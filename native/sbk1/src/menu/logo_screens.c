/* The two logos shown one after the other when the game starts. */
#include "menu.h"

#define BLACK 0xFF
#define FADE_STEP 0xF
#define SHOW_FRAMES 80
#define DARK_FRAMES 20

extern u8 draw_wait_length;
extern s16 screen_dark;
extern u8 frames_free;
extern u8 drawing_off;
extern Scene *current_task;

/*
 * @routine 8000CF70 LogoOpen
 * WHAT IT DOES: Opens the first logo.
 * HOW: Sets the view, loads the logo's sheet and starts the picture, from black. Here
 *   and between the parts it waits for the end of one of the console's frames, so that
 *   the logos take exactly as long as they did.
 * Entry: nothing. Exit: the logo runs from the next frame on.
 */
void LogoOpen(void) {
    if (!TICK_LAST) {
        return;
    }
    ViewsReset();
    ViewOpen(0, 160, 120, 288, 208, 320, 240, 1.3333334f);
    draw_wait_length = 0;
    current_task->fade = BLACK;
    current_task->count = 0;
    screen_dark = current_task->fade;
    FileLoad(FILE_FIRST_LOGO, 38);
    ObjectListInit(0);
    ObjectMake(LonePictureInit, 0, 94);
    TaskSetStep(LogoFirstShow, 0);
    ObjectsRun();
}

/*
 * @routine 8000D048 LogoFirstShow
 * WHAT IT DOES: Fades the first logo in and shows it for 80 frames.
 * HOW: The count starts when the fade is through.
 * Entry: nothing. Exit: nothing.
 */
void LogoFirstShow(void) {
    if (current_task->fade != 0) {
        current_task->fade = ScreenDarkStep(current_task->fade, FADE_STEP, 0);
    } else {
        current_task->count++;
    }
    if (current_task->count >= TICKS(SHOW_FRAMES)) {
        current_task->count = 0;
        TaskSetStep(LogoFirstFadeOut, 0);
    }
    ObjectsRun();
}

/*
 * @routine 8000D0D4 LogoFirstFadeOut
 * WHAT IT DOES: Fades the first logo out and puts the second in its place.
 * HOW: When the screen is black it frees the first sheet and loads the second at
 *   the same number, so the same object goes on to draw it.
 * Entry: nothing. Exit: nothing.
 */
void LogoFirstFadeOut(void) {
    if (current_task->fade != BLACK) {
        current_task->fade = ScreenDarkStep(current_task->fade, FADE_STEP, 1);
        if (current_task->fade == BLACK) {
            DataSlotsFreeScene();
            FileLoad(FILE_SECOND_LOGO, 38);
        }
    } else if (TICK_LAST) {
        TaskSetStep(LogoPause, 0);
    }
    ObjectsRun();
}

/*
 * @routine 8000D17C LogoPause
 * WHAT IT DOES: Keeps the screen black for 20 frames between the logos.
 * HOW: Counts, then starts the second fade.
 * Entry: nothing. Exit: nothing.
 */
void LogoPause(void) {
    current_task->count++;
    if (current_task->count >= TICKS(DARK_FRAMES)) {
        current_task->fade = BLACK;
        screen_dark = current_task->fade;
        current_task->count = 0;
        TaskSetStep(LogoSecondShow, 0);
    }
    ObjectsRun();
}

/*
 * @routine 8000D1F4 LogoSecondShow
 * WHAT IT DOES: Fades the second logo in and shows it for 80 frames.
 * HOW: As LogoFirstShow.
 * Entry: nothing. Exit: nothing.
 */
void LogoSecondShow(void) {
    if (current_task->fade != 0) {
        current_task->fade = ScreenDarkStep(current_task->fade, FADE_STEP, 0);
    } else {
        current_task->count++;
    }
    if (current_task->count >= TICKS(SHOW_FRAMES)) {
        TaskSetStep(LogoSecondFadeOut, 0);
    }
    ObjectsRun();
}

/*
 * @routine 8000D280 LogoSecondFadeOut
 * WHAT IT DOES: Fades the second logo out and ends the logos.
 * HOW: When the screen is black it asks for the drawing to stop, waits until it
 *   has and frees what was loaded.
 * Entry: nothing. Exit: nothing.
 */
void LogoSecondFadeOut(void) {
    if (current_task->fade != BLACK) {
        current_task->fade = ScreenDarkStep(current_task->fade, FADE_STEP, 1);
        if (current_task->fade == BLACK) {
            drawing_off = 1;
        } else {
            ObjectsRun();
        }
    } else if (frames_free == 2 && TICK_LAST) {
        DataSlotsFreeScene();
        drawing_off = 0;
        draw_wait_length = 0;
        TaskResume(0);
        TaskEnd(4);
    }
}
