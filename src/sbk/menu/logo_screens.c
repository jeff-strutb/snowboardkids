/* The two logos shown one after the other when the game starts. */
#include "sbk.h"

#define BLACK 0xFF
#define FADE_STEP 0xF
#define SHOW_FRAMES 80
#define DARK_FRAMES 20

typedef struct Scene {
    u8 pad00[0x18];
    s32 fade;               /* 0x18: 0 clear, 255 black */
    s32 count;              /* 0x1C: frames */
} Scene;

extern u8 draw_wait_length;
extern s16 screen_dark;
extern u8 frames_free;
extern u8 drawing_off;
extern Scene *current_task;

/* the logos' sheets in the ROM, the second one first */
extern u8 second_logo_file[];
extern u8 first_logo_file[];
extern u8 ending_motions_file[];

void LogoFirstShow(void);
void LogoFirstFadeOut(void);
void LogoPause(void);
void LogoSecondShow(void);
void LogoSecondFadeOut(void);
s32 ScreenDarkStep(s32 fade, s16 step, u8 out);
void LonePictureInit(Object *o);
void FileLoadPacked(u8 *start, u8 *end, s32 place);
void DataSlotsFreeScene(void);
void ViewsReset(void);
void ViewOpen(s32 view, s32 x, s32 y, u16 width, s32 height, s32 full_width, s32 full_height, f32 aspect);
void ObjectListInit(s32 mode);
void ObjectsRun(void);
Object *ObjectMake(void (*update)(Object *), u16 pool, s32 priority);
void TaskEnd(s32 result);
void TaskSetStep(void (*routine)(void), s32 when);
void TaskResume(s32 slot);

/*
 * @routine 8000CF70 LogoOpen
 * WHAT IT DOES: Opens the first logo.
 * HOW: Sets the view, loads the logo's sheet and starts the picture, from black.
 * Entry: nothing. Exit: the logo runs from the next frame on.
 */
void LogoOpen(void) {
    ViewsReset();
    ViewOpen(0, 160, 120, 288, 208, 320, 240, 1.3333334f);
    draw_wait_length = 0;
    current_task->fade = BLACK;
    current_task->count = 0;
    screen_dark = current_task->fade;
    FileLoadPacked(first_logo_file, ending_motions_file, 38);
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
    if (current_task->count >= SHOW_FRAMES) {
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
            FileLoadPacked(second_logo_file, first_logo_file, 38);
        }
    } else {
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
    if (current_task->count >= DARK_FRAMES) {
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
    if (current_task->count >= SHOW_FRAMES) {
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
    } else if (frames_free == 2) {
        DataSlotsFreeScene();
        drawing_off = 0;
        draw_wait_length = 0;
        TaskResume(0);
        TaskEnd(4);
    }
}
