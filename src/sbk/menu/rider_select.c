/* The screen where the players choose their riders. */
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

#define RIDERS 6
#define MOVED_LEFT 1
#define MOVED_RIGHT 2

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
    u8 box; /* the window's state */
    u8 panels; /* the panels' state */
    u8 hands; /* 1 when they are shown */
    u8 mark[4]; /* 0x03: a player's: 3 when he is shown as ready */
    s16 bright; /* 0x08: the window's, 0x100 when it is open */
    s16 hand_bright;
    u8 answer;
    u8 pulse;
    u8 first_open;   /* the row's first place may be taken */
    u8 last_open;    /* and one past its last */
    s16 across; /* 0x10: how far the panels go on their way out */
    s16 down;
} RiderScreen;

/* pictures in the ROM, each from its own start to the next one's */
extern u8 panel_sprites_file[];
extern u8 opening_scene_inputs_file[];
extern u8 big_letters_file[];
extern u8 narrow_letters_file[];
extern u8 menu_windows_file[];
extern u8 menu_background_file[];
extern u8 message_window_file[];
extern u8 message_window_file_end[];

extern u8 title_code_entered;          /* the code was entered: everything is open */
extern u16 rider_row[RIDERS]; /* the riders in the row's order */
extern s16 rider_voices[RIDERS]; /* what each says when chosen */
extern u8 draw_wait_length;
extern s16 screen_dark;         /* how dark the picture is, 0 to 255 */
extern u8 choice_blink;          /* frames since the choice was made */
extern s16 pak_findings[4];      /* what each pad's pak is found to be */
extern u8 rider_menu_files_loaded;
extern Object *menu_object_a;
extern Object *menu_object_b;
extern Object *menu_object_c;
extern Object *board_levels_object;
extern Object *chosen_marks_object;
extern u16 menu_hold_frames[4];      /* how long the cross has been held */
extern u8 menu_cancelled;          /* the player is on the way back */
RiderScreen rider_menu;
extern s8 menu_places[4];       /* each player's place in the row */
extern u8 riders_shared;          /* two players may have the same rider */
extern u8 player_count;          /* how many players */
extern Player riders[4];
extern s32 scene_signal;         /* the line chosen */
extern Task *current_task;       /* the task being run */
extern u8 frames_free;          /* 2 once the last frame is off the screen */
extern u8 drawing_off;          /* stop drawing: the screen is to change */
extern s32 buttons_held[4];      /* the buttons held */
extern s32 buttons_pressed[4];      /* the buttons just pressed */

s32 ScreenDarkStep(s32 level, s16 step, u8 darker);
void FileLoadPacked(u8 *start, u8 *end, s32 slot);
void DataSlotsFreeScene(void);
void ViewsReset(void);
void ViewOpen(s32 view, s32 x, s32 y, u16 clip_w, u16 clip_h, u16 width, u16 height, f32 aspect);
void ObjectListInit(s32 mode);
void ObjectsRun(void);
Object *ObjectMake();
void SongPlay(s32 song);
s32 SoundPlay(s16 sound, s16 volume);
void TaskEnd(s32 id);
void TaskSetStep(void (*step)(void), s32 which);
void TaskResume(s32 id);

void RiderBoxInit(Object *o);
void RiderPanelsInit(Object *o);
void FaceRowInit(Object *o);
void RiderHandsInit(Object *o);
void RiderFactsInit(Object *o);
void ChosenMarksInit(Object *o);

void RiderSelectSetup(void);
void RiderSelectRun(void);
void RiderSelectConfirm(void);
void RiderSelectLeave(void);

/*
 * @routine 80004960 RiderSelectSetup
 * WHAT IT DOES: Sets up the screen where the players choose their riders.
 * HOW: Coming from another screen, or back from the next, loads the pictures
 *   and finds the place of each player's rider in the row; straight from the
 *   Controller Paks, gives the players the first riders in turn. Then makes the
 *   screen's objects and clears its record.
 * Entry: nothing. Exit: nothing; the next frame runs RiderSelectRun.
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
        FileLoadPacked(menu_windows_file, menu_background_file, 33);
        FileLoadPacked(panel_sprites_file, opening_scene_inputs_file, 31);
        FileLoadPacked(big_letters_file, narrow_letters_file, 34);
        FileLoadPacked(narrow_letters_file, menu_windows_file, 35);
        FileLoadPacked(message_window_file, message_window_file_end, 41);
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
 *   follows. The flag that says the last player is ready is left unset when
 *   there are no players.
 * Entry: nothing. Exit: nothing; each rider's chosen_character the choice.
 */
void RiderSelectRun(void) {
    s32 i;
    s32 j;
    s32 tries;
    s32 unused[4];
    u8 taken;
    u8 dir;
    u8 choice;
    u8 ready;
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
                if ((buttons_pressed[i] & PRESS_LEFT) || ((buttons_held[i] & PRESS_LEFT) && menu_hold_frames[i] >= 11 && (menu_hold_frames[i] & 1))) {
                    if (menu_hold_frames[i] == 0) {
                        menu_hold_frames[i]++;
                    }
                    if (low < choice) {
                        choice--;
                        dir = MOVED_LEFT;
                    }
                }
                if ((buttons_pressed[i] & PRESS_RIGHT) || ((buttons_held[i] & PRESS_RIGHT) && menu_hold_frames[i] >= 11 && (menu_hold_frames[i] & 1))) {
                    if (menu_hold_frames[i] == 0) {
                        menu_hold_frames[i]++;
                    }
                    if (choice < high) {
                        choice++;
                        dir = MOVED_RIGHT;
                    }
                }
                if (menu_hold_frames[i]) {
                    menu_hold_frames[i]++;
                    if (menu_hold_frames[i] == 0xFFFF) {
                        menu_hold_frames[i] = 12;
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
