/* The screen that asks how many play. */
#include "menu.h"

#define PRESS_UP 0x10800      /* the cross or the stick */
#define PRESS_DOWN 0x20400
#define BTN_A 0x8000
#define BTN_START 0x1000

#define SND_CHOOSE 1
#define SND_OK 0x18
#define SND_MOVE 0x19
#define VOLUME 50

#define ANSWERED 5              /* the window's state when it is known how many play */

extern u8 draw_wait_length;
extern s16 screen_dark;    /* how dark the picture is, 0 to 255 */
extern u8 controller_count;     /* how many controllers there are */
extern u8 rumble_on;     /* rumble is on */
extern u8 pad_has_rumble[4];  /* the pad has a Rumble Pak */
extern u8 choice_blink;     /* ticks since the choice was made */
extern u8 rider_menu_files_loaded;
extern u8 shop_menu_choice;
extern u16 menu_hold_frames[4]; /* how long the cross has been held, in ticks */
extern u8 extra_courses;     /* the furthest any player has come */
PakCheckMenu pak_check_menu;
extern s16 course;    /* the course */
extern u8 player_count;     /* how many players */
extern s32 scene_signal;    /* the line chosen */
extern MenuTask *current_task;  /* the task being run */
extern s32 buttons_held[4]; /* the buttons held */
extern s32 buttons_pressed[4]; /* the buttons just pressed */

/*
 * @routine 80003140 PlayerCountSetup
 * WHAT IT DOES: Sets up the screen that asks how many play.
 * HOW: Loads the pictures, makes the object that draws the screen and clears
 *   what the next screens keep for each player. On a telephone or a tablet it does not ask:
 *   one plays, and the check of his Controller Pak follows at once.
 * Entry: nothing. Exit: nothing; the next tick runs PlayerCountRun. The course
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
    FileLoad(FILE_MENU_WINDOWS, 33);
    FileLoad(FILE_PANEL_SPRITES, 31);
    FileLoad(FILE_BIG_LETTERS, 34);
    FileLoad(FILE_NARROW_LETTERS, 35);
    FileLoad(FILE_MESSAGE_WINDOW, 41);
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
    if (MachineOnePlayer()) {
        /* the window as it is once one has been chosen */
        pak_check_menu.state = ANSWERED;
        pak_check_menu.bright = 0x100;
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
            if ((pressed & PRESS_UP) || ((held & PRESS_UP) && HELD_REPEATS(menu_hold_frames[0], 9, 3))) {
                if (menu_hold_frames[0] == 0) {
                    menu_hold_frames[0] = TICKS(1);
                }
                if (player_count != 1) {
                    player_count--;
                    SoundPlay(SND_MOVE, VOLUME);
                }
            } else if ((pressed & PRESS_DOWN) || ((held & PRESS_DOWN) && HELD_REPEATS(menu_hold_frames[0], 9, 3))) {
                if (menu_hold_frames[0] == 0) {
                    menu_hold_frames[0] = TICKS(1);
                }
                if (player_count != controller_count) {
                    player_count++;
                    SoundPlay(SND_MOVE, VOLUME);
                }
            }
            if (menu_hold_frames[0] != 0) {
                menu_hold_frames[0]++;
                if (menu_hold_frames[0] == 0xFFFF) {
                    menu_hold_frames[0] = TICKS(10);
                }
            }
            if ((pressed & BTN_A) || (pressed & BTN_START)) {
                choice_blink = TICKS(1);
                SoundPlay(SND_OK, VOLUME);
            }
        } else if (choice_blink < TICKS(19)) {
            choice_blink++;
        }
    }
    if (pak_check_menu.state == ANSWERED) {
        TaskSetStep(PakScreenSetup, 0);
        current_task->fade = 0;
        choice_blink = 0;
    }
    ObjectsRun();
}
