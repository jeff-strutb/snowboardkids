/* The ending: the riders' skit in front of a moving mountain, with the staff's
 * names. This file loads it, starts it and leaves it; the objects play it. */
#include "sbk.h"

#define RIDERS 5
#define BLACK 0xFF
#define FADE_STEP 0x10
#define START_WAIT 5
#define CUE_END 0x43        /* the skit's last cue */
#define END_WAIT 300
#define SONG_ENDING 10

typedef struct Scene {
    u8 pad00[0x18];
    s32 fade;               /* 0x18: 0 clear, 255 black */
    s32 count;              /* 0x1C: frames */
} Scene;

/* what a view is seen from; only what is used here */
typedef struct View {
    /* 0x00 */ u8 pad00[4];
    /* 0x04 */ s16 pitch;
    /* 0x06 */ u8 pad06[0x1E];
    /* 0x24 */ s32 nearer;
    /* 0x28 */ s32 raise;
    /* 0x2C */ void (*update)(void);
    /* 0x30 */ u8 pad30[0x80];
} View; /* 0xB0 */

extern u8 draw_wait_length;
extern s16 screen_dark;
extern View *view_now;        /* the view being worked on */
extern u16 ending_unread_count;
extern u16 ending_step;          /* the cue the skit has got to */
extern u8 ending_relay_turn;           /* whose turn it is in the round */
extern u8 backdrop_speed;           /* how fast the background goes by */
extern s16 backdrop_scroll;          /* where it has got to */
extern u8 end_trail_off[RIDERS]; /* for each rider, whether its trail is to go */
extern Vec3i orbit_view_shift;        /* how far the camera stands off the axis */
extern View cameras[4];
extern s16 loaded_blocks[];        /* the loaded files, by number */
extern u8 frames_free;
extern u8 drawing_off;
extern Scene *current_task;

extern u8 board_models_file[];
extern u8 rider_0_model_file[];
extern u8 board_designs_file[];
extern u8 option_labels_file[];
extern u8 big_letters_file[];
extern u8 narrow_letters_file[];
extern u8 ending_sprites_file[];
extern u8 ending_backdrop_file[];
extern u8 ending_front_file[];
extern u8 message_window_file[];

void EndingScreenStart(void);
void EndingScreenRun(void);
void EndingScreenFadeOut(void);
s32 ScreenDarkStep(s16 fade, s16 step, u8 out);
void FirstRiderInit(Object *o);
void SecondRiderInit(Object *o);
void FifthRiderInit(Object *o);
void EndThirdInit(Object *o);
void EndFourthInit(Object *o);
void StaffRollInit(Object *o);
void BackdropInit(Object *o);
void SlowBackdropInit(Object *o);
void FrontPictureInit(Object *o);
void OrbitViewRunShifted(void);
void FigureLoadMotions(void);
s32 MemoryTake(s32 size);
void *MemoryAddress(s32 file);
void FileLoadPacked(u8 *start, u8 *end, s32 place);
void DataSlotsFreeScene(void);
void CameraResetAll(void);
void ViewsReset(void);
void ViewOpenWithAngle(s32 view, s32 x, s32 y, u16 width, s32 height, s32 full_width, s32 full_height, f32 aspect, s32 angle, s32 far);
void ObjectListInit(s32 mode);
void ObjectsRun(void);
Object *ObjectMake(void (*update)(Object *), u16 pool, s32 priority);
void SongPlay(s32 song);
void TaskEnd(s32 result);
void TaskSetStep(void (*routine)(void), s32 when);
void TaskResume(s32 slot);
void CartRead(u8 *from, void *to, s32 size);

/*
 * @routine 8000D340 EndingScreenOpen
 * WHAT IT DOES: Opens the ending.
 * HOW: Sets a wide, low view with a narrow angle and its camera, clears the
 *   skit's numbers, loads the sheets and the boards' models, and starts the two
 *   backdrops and the picture in front. The skit waits for EndingScreenStart.
 * Entry: nothing. Exit: the ending runs from the next frame on.
 */
void EndingScreenOpen(void) {
    s32 i;
    s32 unused3;
    u32 size;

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
    FileLoadPacked(ending_sprites_file, ending_backdrop_file, 33);
    FileLoadPacked(big_letters_file, narrow_letters_file, 34);
    FileLoadPacked(ending_backdrop_file, ending_front_file, 38);
    FileLoadPacked(ending_front_file, message_window_file, 39);
    size = rider_0_model_file - board_models_file;
    loaded_blocks[12] = MemoryTake(size);
    CartRead(board_models_file, MemoryAddress(loaded_blocks[12]), size);
    FileLoadPacked(board_designs_file, option_labels_file, 13);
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
        current_task->count--;
    } else if (current_task->fade != 0) {
        current_task->fade = ScreenDarkStep(current_task->fade, FADE_STEP, 0);
    } else {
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
    if (ending_step == CUE_END) {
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
    } else if (frames_free == 2) {
        DataSlotsFreeScene();
        drawing_off = 0;
        draw_wait_length = 0;
        TaskResume(2);
        TaskEnd(4);
    }
}
