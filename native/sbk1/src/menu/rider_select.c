/* The screen where the players choose their riders. */
#include "menu.h"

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

#define RIDERS 6
#define MOVED_LEFT 1
#define MOVED_RIGHT 2

extern u8 title_code_entered;          /* the code was entered: everything is open */
extern u16 rider_row[RIDERS]; /* the riders in the row's order */
extern s16 rider_voices[RIDERS]; /* what each says when chosen */
extern u8 draw_wait_length;
extern s16 screen_dark;         /* how dark the picture is, 0 to 255 */
extern u8 choice_blink;          /* ticks since the choice was made */
extern s16 pak_findings[4];      /* what each pad's pak is found to be */
extern u8 rider_menu_files_loaded;
extern Object *chosen_marks_object;
extern u16 menu_hold_frames[4];      /* how long the cross has been held, in ticks */
extern u8 menu_cancelled;          /* the player is on the way back */
RiderScreen rider_menu;
extern s8 menu_places[4];       /* each player's place in the row */
extern u8 riders_shared;          /* two players may have the same rider */
extern u8 player_count;          /* how many players */
extern s32 scene_signal;         /* the line chosen */
extern MenuTask *current_task;       /* the task being run */
extern u8 frames_free;          /* 2 once the last frame is off the screen */
extern u8 drawing_off;          /* stop drawing: the screen is to change */
extern s32 buttons_held[4];      /* the buttons held */
extern s32 buttons_pressed[4];      /* the buttons just pressed */

/*
 * @routine 80004960 RiderSelectSetup
 * WHAT IT DOES: Sets up the screen where the players choose their riders.
 * HOW: Coming from another screen, or back from the next, loads the pictures
 *   and finds the place of each player's rider in the row; straight from the
 *   Controller Paks, gives the players the first riders in turn. Then makes the
 *   screen's objects and clears its record.
 * Entry: nothing. Exit: nothing; the next tick runs RiderSelectRun.
 */
void RiderSelectSetup(void) {
    s32 i;
    s32 j;

    if (rider_menu_files_loaded == 0 || menu_cancelled == 1) {
        SongPlay(1);
        ViewsReset();
        ViewOpen(0, 160, 120, 288, 208, 320, 240, 1.3333334f);
        draw_wait_length = 0;
        choice_blink = 0;
        menu_cancelled = 0;
        current_task->fade = BLACK;
        current_task->cursor = 0;
        screen_dark = current_task->fade;
        FileLoad(FILE_MENU_WINDOWS, 33);
        FileLoad(FILE_PANEL_SPRITES, 31);
        FileLoad(FILE_BIG_LETTERS, 34);
        FileLoad(FILE_NARROW_LETTERS, 35);
        FileLoad(FILE_MESSAGE_WINDOW, 41);
        ObjectListInit(0);
        for (i = 0; i < player_count; i++) {
            for (j = 0; j < RIDERS; j++) {
                if (riders[i].chosen_character == rider_row[j]) {
                    menu_places[i] = j;
                    break;
                }
            }
        }
    } else {
        current_task->fade = 1;
        screen_dark = 1;
        for (i = 0; i < player_count; i++) {
            riders[i].chosen_character = i;
            menu_places[i] = i + 1;
        }
    }
    menu_object_a = ObjectMake(RiderBoxInit, 0, 100);
    chosen_marks_object = ObjectMake(ChosenMarksInit, 0, 100);
    board_levels_object = ObjectMake(RiderHandsInit, 0, 100);
    menu_object_b = ObjectMake(FaceRowInit, 0, 100);
    ObjectMake(RiderFactsInit, 0, 100);
    menu_object_c = ObjectMake(RiderPanelsInit, 0, 99);
    TaskSetStep(RiderSelectRun, 0);
    for (i = 0; i < player_count; i++) {
        riders[i].menu_stage = 0;
        menu_hold_frames[i] = 0;
    }
    rider_menu.box = 0;
    rider_menu.panels = 0;
    rider_menu.hands = 0;
    rider_menu.bright = 0;
    rider_menu.hand_bright = 0;
    rider_menu.answer = 0;
    rider_menu.pulse = 0;
    rider_menu.first_open = 0;
    rider_menu.last_open = 0;
    rider_menu.across = 0;
    rider_menu.down = 0;
    for (i = 0; i < 4; i++) rider_menu.mark[i] = 0;
    riders_shared = 0;
    if (title_code_entered != 0) {
        riders_shared = 1;
    }
    ObjectsRun();
}

/*
 * @routine 80004CC8 RiderSelectRun
 * WHAT IT DOES: Runs the choosing of riders.
 * HOW: Left and right move a player along the row, held ones repeat every
 *   other frame. A rider another player has, or one that is not open, is
 *   skipped in the direction moved; past the end the player stays where he
 *   was. With the title's code entered riders may be shared. A takes the rider
 *   and B gives him back. The object raises a player's mark to 3 when he is
 *   shown as ready; with all of them there the question of RiderSelectConfirm
 *   follows.
 * Entry: nothing. Exit: nothing; each rider's chosen_character the choice.
 */
void RiderSelectRun(void) {
    s32 i;
    s32 j;
    s32 tries;
    u8 taken;
    u8 dir = 0;
    u8 choice;
    u8 ready = 0;
    u16 low;
    u16 high;

    if (current_task->fade != 0) {
        current_task->fade = ScreenDarkStep((s16)current_task->fade, FADE_STEP, 0);
        if (current_task->fade == 0) {
            rider_menu.box = 1;
        }
    } else if (rider_menu.box < 3) {
        if (rider_menu.box == 1 && rider_menu.bright == 0x100 && ((buttons_pressed[0] & BTN_A) || (buttons_pressed[0] & BTN_START))) {
            rider_menu.box = 2;
            SoundPlay(SND_CHOOSE, VOLUME);
            for (i = 0; i < player_count; i++) {
                if (pak_findings[i] == 18 || pak_findings[i] == 5) {
                    pak_findings[i] = 19;
                }
            }
        }
    } else if (rider_menu.hands == 1) {
        low = rider_menu.first_open ? 0 : 1;
        high = rider_menu.last_open ? 6 : 5;
        for (i = 0; i < player_count; i++) {
            if (riders[i].menu_stage == 0) {
                choice = menu_places[i];
                if (!(buttons_held[i] & PRESS_RIGHT) && !(buttons_held[i] & PRESS_LEFT)) {
                    menu_hold_frames[i] = 0;
                }
                if ((buttons_pressed[i] & PRESS_LEFT) || ((buttons_held[i] & PRESS_LEFT) && HELD_REPEATS(menu_hold_frames[i], 11, 2))) {
                    if (menu_hold_frames[i] == 0) {
                        menu_hold_frames[i] = TICKS(1);
                    }
                    if (low < choice) {
                        choice--;
                        dir = MOVED_LEFT;
                    }
                }
                if ((buttons_pressed[i] & PRESS_RIGHT) || ((buttons_held[i] & PRESS_RIGHT) && HELD_REPEATS(menu_hold_frames[i], 11, 2))) {
                    if (menu_hold_frames[i] == 0) {
                        menu_hold_frames[i] = TICKS(1);
                    }
                    if (choice < high) {
                        choice++;
                        dir = MOVED_RIGHT;
                    }
                }
                if (menu_hold_frames[i]) {
                    menu_hold_frames[i]++;
                    if (menu_hold_frames[i] == 0xFFFF) {
                        menu_hold_frames[i] = TICKS(12);
                    }
                }
                if (riders_shared == 0) {
                    tries = 0;
                    do {
                        taken = 0;
                        for (j = 0; j < player_count; j++) {
                            if (j != i && choice == menu_places[j]) {
                                taken++;
                            }
                        }
                        tries++;
                        if (rider_menu.first_open == 0 && choice == 0) {
                            taken++;
                        }
                        if (rider_menu.last_open == 0 && choice == 6) {
                            taken++;
                        }
                        if (taken) {
                            if (dir == MOVED_LEFT) {
                                choice--;
                            } else {
                                choice++;
                            }
                            if (choice < low) {
                                choice = menu_places[i];
                            }
                            if (high < choice) {
                                choice = menu_places[i];
                            }
                        }
                    } while (taken && tries != 7);
                }
                if (choice != menu_places[i]) {
                    SoundPlay(SND_MOVE, VOLUME);
                }
                menu_places[i] = choice;
                riders[i].chosen_character = rider_row[menu_places[i]];
                if (((buttons_pressed[i] & BTN_A) || (buttons_pressed[i] & BTN_START)) && riders[i].menu_stage == 0) {
                    SoundPlay(rider_voices[menu_places[i]], VOLUME);
                    riders[i].menu_stage = 1;
                    rider_menu.mark[i] = 1;
                }
            }
            if ((buttons_pressed[i] & BTN_B) && riders[i].menu_stage != 0) {
                riders[i].menu_stage = 0;
                rider_menu.mark[i] = 0;
            }
            ready = riders[i].menu_stage & 1;
        }
        if (ready) {
            s32 sum;

            sum = 0;
            for (i = 0; i < player_count; i++) {
                sum += rider_menu.mark[i];
            }
            if (sum == player_count * 3) {
                rider_menu.box = 4;
                rider_menu.answer = 0;
                rider_menu.pulse = 0;
                rider_menu.hand_bright = 0x100;
                TaskSetStep(RiderSelectConfirm, 0);
            }
        }
    }
    ObjectsRun();
}

/*
 * @routine 80005290 RiderSelectConfirm
 * WHAT IT DOES: Asks whether the riders chosen are right.
 * HOW: Waits for the window to be open. The first answer goes on; the second,
 *   or B, gives all riders back and returns to the choosing.
 * Entry: nothing. Exit: nothing.
 */
void RiderSelectConfirm(void) {
    s32 i;
    u8 old;

    if (rider_menu.bright == 0x100) {
        old = rider_menu.answer;
        if ((buttons_pressed[0] & PRESS_UP) && rider_menu.answer) {
            rider_menu.answer--;
        } else if ((buttons_pressed[0] & PRESS_DOWN) && !rider_menu.answer) {
            rider_menu.answer++;
        }
        if (old != rider_menu.answer) {
            SoundPlay(SND_MOVE, VOLUME);
        }
        if ((buttons_pressed[0] & BTN_A) || (buttons_pressed[0] & BTN_START)) {
            SoundPlay(SND_OK, VOLUME);
            if (rider_menu.answer == 0) {
                TaskSetStep(RiderSelectLeave, 0);
                rider_menu.across = 140;
                rider_menu.down = 68;
                rider_menu.panels = 3;
            } else {
                for (i = 0; i < player_count; i++) {
                    riders[i].menu_stage = 0;
                    rider_menu.mark[i] = 0;
                }
                TaskSetStep(RiderSelectRun, 0);
                rider_menu.box = 3;
                rider_menu.bright = 0;
            }
        } else if (buttons_pressed[0] & BTN_B) {
            SoundPlay(SND_OK, VOLUME);
            for (i = 0; i < player_count; i++) {
                riders[i].menu_stage = 0;
                rider_menu.mark[i] = 0;
            }
            TaskSetStep(RiderSelectRun, 0);
            rider_menu.box = 3;
            rider_menu.bright = 0;
        }
    }
    ObjectsRun();
}

/*
 * @routine 80005468 RiderSelectLeave
 * WHAT IT DOES: Leaves the choosing of riders.
 * HOW: Fades out; once the last frame is off the screen, wakes the task that
 *   set this one up and ends it.
 * Entry: nothing. Exit: nothing.
 */
void RiderSelectLeave(void) {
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
        scene_signal = 0;
        TaskResume(2);
        TaskEnd(4);
    }
}
