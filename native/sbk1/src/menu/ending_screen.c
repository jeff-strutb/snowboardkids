/* The ending: the riders' skit in front of a moving mountain, with the staff's
 * names. This file loads it, starts it and leaves it; the objects play it. */
#include "menu.h"
#include "ending.h"

#define RIDERS 5
#define BLACK 0xFF
#define FADE_STEP 0x10
#define START_WAIT 5
#define CUE_END 0x43        /* the skit's last cue */
#define END_WAIT 300
#define SONG_ENDING 10

extern u8 draw_wait_length;
extern s16 screen_dark;
extern u16 ending_unread_count;
extern u16 ending_step;          /* the cue the skit has got to */
extern u8 ending_relay_turn;           /* whose turn it is in the round */
extern u8 backdrop_speed;           /* how fast the background goes by */
extern s16 backdrop_scroll;          /* where it has got to */
extern u8 end_trail_off[5]; /* for each rider, whether its trail is to go */
extern Vec3i orbit_view_shift;        /* how far the camera stands off the axis */
extern u8 frames_free;
extern u8 drawing_off;
extern Scene *current_task;

/*
 * @routine 8000D340 EndingScreenOpen
 * WHAT IT DOES: Opens the ending.
 * HOW: Sets a wide, low view with a narrow angle and its camera, clears the
 *   skit's numbers, loads the sheets and the boards' models, and starts the two
 *   backdrops and the picture in front. The skit waits for EndingScreenStart.
 *   Opened in the tick that ends one of the console's frames, so that the next
 *   begins one (see ending.h).
 * Entry: nothing. Exit: the ending runs from the next frame on.
 */
void EndingScreenOpen(void) {
    s32 i;

    if (!TICK_LAST) {
        return;
    }
    CameraResetAll();
    cameras[0].update = OrbitViewRunShifted;
    cameras[0].nearer = 0x5D24000;
    cameras[0].pitch = 0xFC0;
    ViewsReset();
    ViewOpenWithAngle(0, 160, 56, 288, 80, 320, 240, 1.3333334f, 20, 2800);
    draw_wait_length = 0;
    orbit_view_shift.x = 0;
    orbit_view_shift.y = -0x4A0000;
    orbit_view_shift.z = 0;
    ending_unread_count = 0;
    ending_step = 0;
    ending_relay_turn = 0;
    backdrop_scroll = 0;
    backdrop_speed = 0;
    for (i = 0; i < RIDERS; i++) {
        end_trail_off[i] = 0;
    }
    FileLoad(FILE_ENDING_SPRITES, 33);
    FileLoad(FILE_BIG_LETTERS, 34);
    FileLoad(FILE_ENDING_BACKDROP, 38);
    FileLoad(FILE_ENDING_FRONT, 39);
    FileLoad(FILE_BOARD_MODELS, 12);
    FileLoad(FILE_BOARD_DESIGNS, 13);
    FigureLoadMotions();
    ObjectListInit(0);
    ObjectMake(BackdropInit, 0, 100);
    ObjectMake(FrontPictureInit, 0, 100);
    ObjectMake(SlowBackdropInit, 0, 100);
    current_task->fade = BLACK;
    screen_dark = current_task->fade;
    current_task->count = START_WAIT;
    TaskSetStep(EndingScreenStart, 0);
}

/*
 * @routine 8000D590 EndingScreenStart
 * WHAT IT DOES: Fades the ending in and starts the skit and its music.
 * HOW: Waits five frames, fades, then makes the staff's names and the five
 *   riders.
 * Entry: nothing. Exit: nothing.
 */
void EndingScreenStart(void) {
    if (current_task->count != 0) {
        current_task->count -= TICK_LAST;
    } else if (current_task->fade != 0) {
        current_task->fade = ScreenDarkStep(current_task->fade, FADE_STEP, 0);
    } else if (TICK_LAST) {
        TaskSetStep(EndingScreenRun, 0);
        ObjectMake(StaffRollInit, 0, 100);
        ObjectMake(FirstRiderInit, 0, 100);
        ObjectMake(SecondRiderInit, 0, 100);
        ObjectMake(FifthRiderInit, 0, 100);
        ObjectMake(EndThirdInit, 0, 100);
        ObjectMake(EndFourthInit, 0, 100);
        SongPlay(SONG_ENDING);
    }
    ObjectsRun();
}

/*
 * @routine 8000D690 EndingScreenRun
 * WHAT IT DOES: The ending's frame: runs the objects and the camera.
 * HOW: The skit moves itself on. 300 frames after its last cue the scene ends.
 * Entry: nothing. Exit: nothing.
 */
void EndingScreenRun(void) {
    if (ending_step == CUE_END && TICK_LAST) {
        current_task->count++;
        if (current_task->count == END_WAIT) {
            current_task->count = 0;
            TaskSetStep(EndingScreenFadeOut, 0);
        }
    }
    ObjectsRun();
    view_now = &cameras[0];
    view_now->update();
}

/*
 * @routine 8000D724 EndingScreenFadeOut
 * WHAT IT DOES: Fades the ending out and ends it.
 * HOW: When the screen is black it asks for the drawing to stop, waits until it
 *   has and frees what was loaded.
 * Entry: nothing. Exit: nothing.
 */
void EndingScreenFadeOut(void) {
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
        TaskResume(2);
        TaskEnd(4);
    }
}
