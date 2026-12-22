/* The screen where the game is chosen. */
#include "sbk.h"

#define PRESS_UP 0x10800      /* the cross or the stick */
#define PRESS_DOWN 0x20400
#define PRESS_RIGHT 0x40100
#define PRESS_LEFT 0x80200
#define BTN_A 0x8000
#define BTN_B 0x4000
#define BTN_START 0x1000

#define SND_CHOOSE 1
#define SND_OK 0x18
#define SND_MOVE 0x19
#define VOLUME 50

#define BLACK 255
#define FADE_STEP 36

#define SND_NO 0x46
#define GAMES 5

/* one of the game's tasks: a screen that runs once a frame, and what a menu
 * keeps while it is up */
typedef struct Task {
    struct Task *prev;
    struct Task *next;
    void (*step[3])(void);
    u8 priority;
    u8 id;
    u16 state;
    s32 fade;     /* 0 clear, 255 black */
    s32 cursor;
    s32 wait;
    s32 timeout;
} Task;

/* what the screen's objects and its task tell each other */
typedef struct {
    u8 cursor; /* the cursor's state */
    s16 cursor_alpha;
    s16 text_alpha; /* 0x100 when the text is all there */
} GameScreen;

/* pictures in the ROM, each from its own start to the next one's */
extern u8 panel_sprites_file[];
extern u8 opening_scene_inputs_file[];
extern u8 big_letters_file[];
extern u8 narrow_letters_file[];
extern u8 menu_windows_file[];
extern u8 menu_background_file[];
extern u8 menu_background_file_end[];
extern u8 main_menu_sprites_file[];
extern u8 main_menu_sprites_file_end[];

extern u8 draw_wait_length;
extern s16 screen_dark;    /* how dark the picture is, 0 to 255 */
extern u8 choice_blink;     /* frames since the choice was made */
extern u8 menu_mode;     /* the game chosen */
extern u8 game_menu_unread_mark;
extern u8 skill_course_menu;
extern Object *menu_object_a;
extern u16 menu_hold_frames[4]; /* how long the cross has been held */
extern u8 menu_cancelled;     /* the player is on the way back */
extern GameScreen mode_menu;
extern Player riders[4];
extern s32 scene_signal;    /* the line chosen */
extern Task *current_task;  /* the task being run */
extern u8 frames_free;     /* 2 once the last frame is off the screen */
extern u8 drawing_off;     /* stop drawing: the screen is to change */
extern s32 buttons_held[4]; /* the buttons held */
extern s32 buttons_pressed[4]; /* the buttons just pressed */

s32 ScreenDarkStep(s32 level, s16 step, u8 darker);
void FileLoadPacked(u8 *start, u8 *end, s32 slot);
void DataSlotsFreeScene(void);
void ViewsReset(void);
void ViewOpen(s32 view, s32 x, s32 y, u16 clip_w, u16 clip_h, u16 width, u16 height, f32 aspect);
void ObjectListInit(s32 mode);
void ObjectsRun(void);
Object *ObjectMake();
void SongPlay(s32 song);
void SongStop(s32 frames);
s32 SoundPlay(s16 sound, s16 volume);
void TaskEnd(s32 id);
void TaskSetStep(void (*step)(void), s32 which);
void TaskResume(s32 id);

void MenuBackgroundInit(Object *o);
void ModeNamesInit(Object *o);

void GameSelectReturn(void);
void GameSelectSetup(void);
void GameSelectRun(void);
void GameSelectNext(void);
void GameSelectLeave(void);
void CourseSelectFromGame(void);

/*
 * @routine 80005540 GameSelectReturn
 * WHAT IT DOES: Goes back from the courses to the choosing of the game, the
 *   pictures still being loaded.
 * HOW: Sets the screen's record as GameSelectSetup does, with one step of the
 *   fade left.
 * Entry: nothing. Exit: nothing; the next frame runs GameSelectRun.
 */
void GameSelectReturn(void) {
    current_task->fade = 1;
    SongPlay(1);
    choice_blink = 0;
    riders[0].menu_stage = 0;
    menu_object_a = NULL;
    current_task->cursor = 0;
    scene_signal = 0;
    menu_cancelled = 0;
    skill_course_menu = 0;
    menu_hold_frames[0] = 0;
    screen_dark = current_task->fade;
    TaskSetStep(GameSelectRun, 0);
    mode_menu.cursor = 0;
    mode_menu.cursor_alpha = 0;
    ObjectsRun();
}

/*
 * @routine 800055EC GameSelectSetup
 * WHAT IT DOES: Sets up the screen where the game is chosen.
 * HOW: Loads the pictures the coming screens share, makes the backdrop's object
 *   and starts black.
 * Entry: nothing. Exit: nothing; the next frame runs GameSelectRun.
 */
void GameSelectSetup(void) {
    SongPlay(1);
    game_menu_unread_mark = 0;
    skill_course_menu = 0;
    ViewsReset();
    ViewOpen(0, 160, 120, 288, 208, 320, 240, 1.3333334f);
    draw_wait_length = 0;
    current_task->fade = BLACK;
    FileLoadPacked(main_menu_sprites_file, main_menu_sprites_file_end, 33);
    FileLoadPacked(big_letters_file, narrow_letters_file, 34);
    FileLoadPacked(narrow_letters_file, menu_windows_file, 35);
    FileLoadPacked(menu_background_file, menu_background_file_end, 38);
    FileLoadPacked(panel_sprites_file, opening_scene_inputs_file, 31);
    FileLoadPacked(menu_windows_file, menu_background_file, 36);
    ObjectListInit(0);
    ObjectMake(MenuBackgroundInit, 0, 94);
    choice_blink = 0;
    riders[0].menu_stage = 0;
    menu_object_a = NULL;
    current_task->cursor = 0;
    menu_cancelled = 0;
    menu_hold_frames[0] = 0;
    screen_dark = current_task->fade;
    TaskSetStep(GameSelectRun, 0);
    mode_menu.cursor = 0;
    mode_menu.cursor_alpha = 0;
    ObjectsRun();
}

/*
 * @routine 80005788 GameSelectRun
 * WHAT IT DOES: Takes the choice of the game, one of five.
 * HOW: Up and down move, held ones repeat every third frame after the tenth.
 *   START chooses at once, A only when all five are drawn, which the objects
 *   tell by scene_signal. The fourth game is refused to the sixth rider with a
 *   buzz. B goes back. Seven frames after a choice the objects are told to
 *   leave, and when they are gone GameSelectNext is next.
 * Entry: nothing. Exit: nothing; menu_mode the game, menu_cancelled 1 on the way
 *   back.
 */
void GameSelectRun(void) {
    u8 old;

    if (current_task->fade) {
        current_task->fade = ScreenDarkStep((s16)current_task->fade, FADE_STEP, 0);
        if (current_task->fade == 0) {
            ObjectMake(ModeNamesInit, 0, 99);
        }
    } else {
        if (mode_menu.text_alpha == 0x100 && riders[0].menu_stage == 0) {
            if (choice_blink == 0) {
                if (mode_menu.cursor == 1) {
                    old = menu_mode;
                    if (!(buttons_held[0] & PRESS_UP) && !(buttons_held[0] & PRESS_DOWN)) {
                        menu_hold_frames[0] = 0;
                    }
                    if ((buttons_pressed[0] & PRESS_UP) || ((buttons_held[0] & PRESS_UP) && menu_hold_frames[0] >= 11 && menu_hold_frames[0] % 3 == 0)) {
                        if (menu_hold_frames[0] == 0) {
                            menu_hold_frames[0]++;
                        }
                        if (menu_mode > 0) {
                            menu_mode--;
                        }
                    } else if ((buttons_pressed[0] & PRESS_DOWN) || ((buttons_held[0] & PRESS_DOWN) && menu_hold_frames[0] >= 11 && menu_hold_frames[0] % 3 == 0)) {
                        if (menu_hold_frames[0] == 0) {
                            menu_hold_frames[0]++;
                        }
                        if (menu_mode < GAMES - 1) {
                            menu_mode++;
                        }
                    }
                    if (menu_hold_frames[0]) {
                        menu_hold_frames[0]++;
                        if (menu_hold_frames[0] == 0xFFFF) {
                            menu_hold_frames[0] = 12;
                        }
                    }
                    if (old != menu_mode) {
                        SoundPlay(SND_MOVE, VOLUME);
                    }
                    if ((buttons_pressed[0] & BTN_START) || ((buttons_pressed[0] & BTN_A) && scene_signal == GAMES)) {
                        if (menu_mode == 3 && riders[0].chosen_character == 5) {
                            SoundPlay(SND_NO, VOLUME);
                        } else {
                            SoundPlay(SND_OK, VOLUME);
                            choice_blink = 1;
                            mode_menu.cursor = 2;
                            mode_menu.cursor_alpha = 0x100;
                            menu_cancelled = 0;
                        }
                    }
                }
            } else {
                choice_blink++;
            }
        }
        if ((buttons_pressed[0] & BTN_B) && scene_signal == GAMES && choice_blink == 0) {
            SoundPlay(SND_CHOOSE, VOLUME);
            choice_blink = 1;
            mode_menu.cursor = 2;
            mode_menu.cursor_alpha = 0x100;
            menu_cancelled = 1;
        }
        if (choice_blink == 7) {
            riders[0].menu_stage = 1;
            choice_blink++;
        }
        if (riders[0].menu_stage == 2) {
            TaskSetStep(GameSelectNext, 0);
            if (menu_cancelled == 0) {
                SongStop(4);
            }
        }
    }
    scene_signal = 0;
    ObjectsRun();
}

/*
 * @routine 80005B14 GameSelectNext
 * WHAT IT DOES: Goes on from the choosing of the game.
 * HOW: The first and third game go straight to the courses, the others and the
 *   way back fade out first.
 * Entry: nothing. Exit: nothing.
 */
void GameSelectNext(void) {
    if ((menu_mode == 0 || menu_mode == 2) && menu_cancelled == 0) {
        TaskSetStep(CourseSelectFromGame, 0);
        scene_signal = 0;
    } else {
        TaskSetStep(GameSelectLeave, 0);
    }
    ObjectsRun();
}

/*
 * @routine 80005B80 GameSelectLeave
 * WHAT IT DOES: Leaves the choosing of the game.
 * HOW: Fades out; once the last frame is off the screen, wakes the task that
 *   set this one up and ends it.
 * Entry: nothing. Exit: nothing; scene_signal is 1 on the way back.
 */
void GameSelectLeave(void) {
    if (current_task->fade != BLACK) {
        current_task->fade = ScreenDarkStep((s16)current_task->fade, FADE_STEP, 1);
        if (current_task->fade == BLACK) {
            drawing_off = 1;
        } else {
            ObjectsRun();
        }
    } else if (frames_free == 2) {
        DataSlotsFreeScene();
        drawing_off = 0;
        draw_wait_length = 0;
        if (menu_cancelled == 1) {
            scene_signal = 1;
        } else {
            scene_signal = 0;
        }
        TaskResume(2);
        TaskEnd(4);
    }
}
