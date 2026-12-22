/* The screen that asks "CONTINUE?" with its two answers. */
#include "sbk.h"

#define BUTTON_A 0x8000
#define BUTTON_START 0x1000
#define BUTTON_UP 0x10800
#define BUTTON_DOWN 0x20400

#define BLACK 0xFF
#define FADE_STEP 0x24
#define FULL_BRIGHT 0x100

#define SOUND_PICK 0x18
#define SOUND_MOVE 0x19
#define VOLUME 0x32

/* what the window is told to do */
enum { WINDOW_STILL, WINDOW_ASKING, WINDOW_ANSWERED, WINDOW_CLOSED };

typedef struct Scene {
    u8 pad00[0x18];
    s32 fade;               /* 0x18: 0 clear, 255 black */
    s32 choice;             /* 0x1C: 0 the upper answer, 1 the lower */
} Scene;

extern u8 draw_wait_length;
extern s16 screen_dark;
extern struct {
    u16 bright;
    u8 state;
} continue_order;               /* the window's cursor and what it is to do */
extern u8 frames_free;
extern u8 drawing_off;
extern s32 scene_signal;      /* the screen's result */
extern Scene *current_task;
extern s32 buttons_pressed[4];   /* the buttons just pressed */

extern u8 big_letters_file[];
extern u8 narrow_letters_file[];
extern u8 menu_windows_file[];
extern u8 menu_background_file[];
extern u8 message_window_file[];
extern u8 message_window_file_end[];

void ContinueScreenRun(void);
void ContinueScreenFadeOut(void);
s32 ScreenDarkStep(s16 fade, s16 step, u8 out);
void ContinueWindowInit(Object *o);
void FileLoadPacked(u8 *start, u8 *end, s32 place);
void DataSlotsFreeScene(void);
void ViewsReset(void);
void ViewOpen(s32 view, s32 x, s32 y, u16 width, s32 height, s32 full_width, s32 full_height, f32 aspect);
void ObjectListInit(s32 mode);
void ObjectsRun(void);
Object *ObjectMake(void (*update)(Object *), u16 pool, s32 priority);
void SongPlay(s32 song);
s32 SoundPlay(s16 sound, s16 volume);
void TaskEnd(s32 result);
void TaskSetStep(void (*routine)(void), s32 when);
void TaskResume(s32 slot);

/*
 * @routine 8000C280 ContinueScreenOpen
 * WHAT IT DOES: Opens the screen that asks whether to continue.
 * HOW: Sets the view, loads the letters and the window's pieces and starts the
 *   window, which stays still until the screen has faded in.
 * Entry: nothing. Exit: the screen runs from the next frame on.
 */
void ContinueScreenOpen(void) {
    SongPlay(3);
    ViewsReset();
    ViewOpen(0, 160, 120, 288, 208, 320, 240, 1.3333334f);
    draw_wait_length = 0;
    current_task->fade = BLACK;
    current_task->choice = 0;
    scene_signal = 0;
    continue_order.state = WINDOW_STILL;
    continue_order.bright = FULL_BRIGHT;
    FileLoadPacked(big_letters_file, narrow_letters_file, 34);
    FileLoadPacked(narrow_letters_file, menu_windows_file, 35);
    FileLoadPacked(menu_windows_file, menu_background_file, 36);
    FileLoadPacked(message_window_file, message_window_file_end, 41);
    ObjectListInit(0);
    ObjectMake(ContinueWindowInit, 0, 100);
    screen_dark = current_task->fade;
    TaskSetStep(ContinueScreenRun, 0);
    ObjectsRun();
}

/*
 * @routine 8000C3C8 ContinueScreenRun
 * WHAT IT DOES: The question's frame: fades in, moves between the two answers,
 *   and takes one.
 * HOW: Up and down move, A or start answers. B does nothing here.
 * Entry: nothing. Exit: scene_signal is the answer, 0 or 1.
 */
void ContinueScreenRun(void) {
    s32 old;

    if (current_task->fade != 0) {
        current_task->fade = ScreenDarkStep(current_task->fade, FADE_STEP, 0);
        if (current_task->fade == 0) {
            continue_order.state = WINDOW_ASKING;
        }
    } else {
        old = current_task->choice;
        if ((buttons_pressed[0] & BUTTON_UP) && current_task->choice != 0) {
            current_task->choice--;
        } else if ((buttons_pressed[0] & BUTTON_DOWN) && current_task->choice != 1) {
            current_task->choice++;
        }
        if (old != current_task->choice) {
            SoundPlay(SOUND_MOVE, VOLUME);
        }
        if ((buttons_pressed[0] & BUTTON_A) || (buttons_pressed[0] & BUTTON_START)) {
            SoundPlay(SOUND_PICK, VOLUME);
            scene_signal = current_task->choice;
            continue_order.state = WINDOW_ANSWERED;
            continue_order.bright = FULL_BRIGHT;
            TaskSetStep(ContinueScreenFadeOut, 0);
        }
    }
    ObjectsRun();
}

/*
 * @routine 8000C52C ContinueScreenFadeOut
 * WHAT IT DOES: Fades the question out and ends the screen.
 * HOW: When the screen is black it closes the window and asks for the drawing
 *   to stop, waits until it has and frees what was loaded.
 * Entry: nothing. Exit: nothing.
 */
void ContinueScreenFadeOut(void) {
    if (current_task->fade != BLACK) {
        current_task->fade = ScreenDarkStep(current_task->fade, FADE_STEP, 1);
        if (current_task->fade == BLACK) {
            drawing_off = 1;
            continue_order.state = WINDOW_CLOSED;
        } else {
            ObjectsRun();
        }
    } else if (frames_free == 2) {
        DataSlotsFreeScene();
        drawing_off = 0;
        draw_wait_length = 0;
        TaskResume(2);
        TaskEnd(4);
    }
}
