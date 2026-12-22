/* The screen that asks how many play. */
#include "sbk.h"

#define PRESS_UP 0x10800      /* the cross or the stick */
#define PRESS_DOWN 0x20400
#define BTN_A 0x8000
#define BTN_START 0x1000

#define SND_CHOOSE 1
#define SND_OK 0x18
#define SND_MOVE 0x19
#define VOLUME 50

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

/* what the object that draws the screen and its task tell each other */
typedef struct {
    u8 state;
    u8 blink; /* 0x01: the window's; set and never read */
    s16 bright; /* 0x02: the window's */
    u8 panels; /* 0x04: 1 when they are there */
    s16 answer[4];   /* 0x06 */
    u8 window[4];    /* 0x0E: a player's window: 2 closing, 3 for good */
    s16 next[4];     /* 0x12: what it shows when it opens again */
} PakScreen;

/* pictures in the ROM, each from its own start to the next one's */
extern u8 panel_sprites_file[];
extern u8 opening_scene_inputs_file[];
extern u8 big_letters_file[];
extern u8 narrow_letters_file[];
extern u8 menu_windows_file[];
extern u8 menu_background_file[];
extern u8 message_window_file[];
extern u8 message_window_file_end[];

extern u8 draw_wait_length;
extern s16 screen_dark;    /* how dark the picture is, 0 to 255 */
extern u8 controller_count;     /* how many controllers there are */
extern u8 rumble_on;     /* rumble is on */
extern u8 pad_has_rumble[4];  /* the pad has a Rumble Pak */
extern u8 choice_blink;     /* frames since the choice was made */
extern u8 rider_menu_files_loaded;
extern u8 shop_menu_choice;
extern Object *menu_object_a;
extern u16 menu_hold_frames[4]; /* how long the cross has been held */
extern u8 extra_courses;     /* the furthest any player has come */
PakScreen pak_check_menu;
extern s16 course;    /* the course */
extern u8 player_count;     /* how many players */
extern Player riders[4];
extern s32 scene_signal;    /* the line chosen */
extern Task *current_task;  /* the task being run */
extern s32 buttons_held[4]; /* the buttons held */
extern s32 buttons_pressed[4]; /* the buttons just pressed */

void FileLoadPacked(u8 *start, u8 *end, s32 slot);
void ViewsReset(void);
void ViewOpen(s32 view, s32 x, s32 y, u16 clip_w, u16 clip_h, u16 width, u16 height, f32 aspect);
void ObjectListInit(s32 mode);
void ObjectsRun(void);
Object *ObjectMake();
void SongPlay(s32 song);
s32 SoundPlay(s16 sound, s16 volume);
void TaskSetStep(void (*step)(void), s32 which);

void QuestionBoxInit(Object *o);

void PlayerCountSetup(void);
void PlayerCountRun(void);
void PakScreenSetup(void);

/*
 * @routine 80003140 PlayerCountSetup
 * WHAT IT DOES: Sets up the screen that asks how many play.
 * HOW: Loads the pictures, makes the object that draws the screen and clears
 *   what the next screens keep for each player.
 * Entry: nothing. Exit: nothing; the next frame runs PlayerCountRun. The course
 *   is 9 and the players are one until chosen.
 */
void PlayerCountSetup(void) {
    s32 i;

    SongPlay(1);
    ViewsReset();
    ViewOpen(0, 160, 120, 288, 208, 320, 240, 1.3333334f);
    draw_wait_length = 0;
    current_task->fade = 0;
    current_task->cursor = 0;
    choice_blink = 0;
    rider_menu_files_loaded = 1;
    shop_menu_choice = 0;
    extra_courses = 0;
    rumble_on = 0;
    course = 9;
    scene_signal = 0;
    menu_hold_frames[0] = 0;
    player_count = 1;
    screen_dark = current_task->fade;
    FileLoadPacked(menu_windows_file, menu_background_file, 33);
    FileLoadPacked(panel_sprites_file, opening_scene_inputs_file, 31);
    FileLoadPacked(big_letters_file, narrow_letters_file, 34);
    FileLoadPacked(narrow_letters_file, menu_windows_file, 35);
    FileLoadPacked(message_window_file, message_window_file_end, 41);
    ObjectListInit(0);
    menu_object_a = ObjectMake(QuestionBoxInit, 0, 100);
    pak_check_menu.state = 0;
    pak_check_menu.blink = 0;
    pak_check_menu.bright = 0;
    pak_check_menu.panels = 0;
    for (i = 0; i < 4; i++) {
        pad_has_rumble[i] = 0;
        pak_check_menu.answer[i] = 0;
        pak_check_menu.window[i] = 0;
        pak_check_menu.next[i] = 0;
        riders[i].chosen_board = 0;
    }
    TaskSetStep(PlayerCountRun, 0);
}

/*
 * @routine 8000337C PlayerCountRun
 * WHAT IT DOES: Takes the number of players.
 * HOW: Up and down count between one and the number of controllers; held, they
 *   repeat every third frame after the ninth. The object that draws the screen
 *   moves its state on and the screen ends when that is 5.
 * Entry: nothing. Exit: nothing; player_count the number of players.
 */
void PlayerCountRun(void) {
    s32 held;
    s32 pressed;

    if (pak_check_menu.state == 1 && ((buttons_pressed[0] & BTN_A) || (buttons_pressed[0] & BTN_START))) {
        SoundPlay(SND_CHOOSE, VOLUME);
        pak_check_menu.state = 2;
        pak_check_menu.blink = 0;
    }
    if (current_task->cursor == 1) {
        if (choice_blink == 0) {
            held = buttons_held[0];
            pressed = buttons_pressed[0];
            if (!(held & PRESS_UP) && !(held & PRESS_DOWN)) {
                menu_hold_frames[0] = 0;
            }
            if ((pressed & PRESS_UP) || ((held & PRESS_UP) && menu_hold_frames[0] >= 9 && menu_hold_frames[0] % 3 == 0)) {
                if (menu_hold_frames[0] == 0) {
                    menu_hold_frames[0]++;
                }
                if (player_count != 1) {
                    player_count--;
                    SoundPlay(SND_MOVE, VOLUME);
                }
            } else if ((pressed & PRESS_DOWN) || ((held & PRESS_DOWN) && menu_hold_frames[0] >= 9 && menu_hold_frames[0] % 3 == 0)) {
                if (menu_hold_frames[0] == 0) {
                    menu_hold_frames[0]++;
                }
                if (player_count != controller_count) {
                    player_count++;
                    SoundPlay(SND_MOVE, VOLUME);
                }
            }
            if (menu_hold_frames[0] != 0) {
                menu_hold_frames[0]++;
                if (menu_hold_frames[0] == 0xFFFF) {
                    menu_hold_frames[0] = 10;
                }
            }
            if ((pressed & BTN_A) || (pressed & BTN_START)) {
                choice_blink = 1;
                SoundPlay(SND_OK, VOLUME);
            }
        } else if (choice_blink < 19) {
            choice_blink++;
        }
    }
    if (pak_check_menu.state == 5) {
        TaskSetStep(PakScreenSetup, 0);
        current_task->fade = 0;
        choice_blink = 0;
    }
    ObjectsRun();
}
