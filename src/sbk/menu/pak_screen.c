/* The screen that checks the players' Controller Paks and Rumble Paks before a
 * game. */
#include "sbk.h"
#include "save.h"

#define PRESS_UP 0x10800      /* the cross or the stick */
#define PRESS_DOWN 0x20400
#define BTN_A 0x8000
#define BTN_START 0x1000

#define SND_CHOOSE 1
#define SND_OK 0x18
#define SND_MOVE 0x19
#define VOLUME 50

#define COURSES 11
#define PLACES 5

/* what osMotorInit gives back for a pad without a Rumble Pak */
#define PFS_ERR_NOPACK 1
#define PFS_ERR_CONTRFAIL 4
#define PFS_ERR_DEVICE 11

#define TRIES 3

/* what a pad's pak is found to be: the number of the text in its window */
enum {
    PAK_LOOK = 0,
    PAK_READY = 1,
    PAK_HAS_GAME = 2,
    PAK_TO_REPAIR = 3,
    PAK_ASK_AGAIN = 4,
    PAK_GO_ON = 5,
    PAK_QUESTION = 6,
    PAK_UNREADABLE = 7,
    PAK_LOADED = 8,
    PAK_NO_FILE = 9,
    PAK_ABSENT = 10,
    PAK_NO_ROOM = 11,
    PAK_NO_NOTE = 12,
    PAK_LOAD_FAILED = 13,
    PAK_REPAIR_FAILED = 14,
    PAK_REPAIRED = 15,
    PAK_IS_RUMBLE = 16,
    PAK_LOOK_AGAIN = 17,
    PAK_DONE = 18
};

/* a question's step: which of its two answers is lit, then taken */
#define ANSWER_1 3
#define ANSWER_2 4

#define WINDOW_CLOSE 2
#define WINDOW_LEAVE 3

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

/* the question about Rumble Paks that follows */
typedef struct {
    u8 pad0[2];
    u8 state;
    u16 message;
    u16 wait;
    u8 wait_only;
    u8 choice; /* 0 the first answer, 1 the second */
} RumbleScreen;

extern u8 pak_text_question[12];    /* by finding, from the seventh: does it lead to a question */
extern s16 pak_window_places[4][2]; /* where the windows lie */
extern u8 controller_count;        /* how many controllers there are */
extern s32 rumble_errors[4];    /* the state of each pad's Rumble Pak */
extern u8 rumble_on;        /* rumble is on */
extern u8 pad_has_rumble[4];     /* the pad has a Rumble Pak */
extern u8 choice_blink;        /* frames since the choice was made */
extern s16 pak_findings[4];    /* what each pad's pak is found to be */
extern s16 menu_question_step[4];    /* each player's step through a question */
extern u8 pak_tries[4];     /* failed tries */
extern u8 pak_done[4];     /* 1 when the pad is done with */
extern u8 pak_all_done_frames;
RumbleScreen rumble_order;
extern Object *menu_object_b;
extern Object *menu_object_c;
extern Object *board_levels_object;
extern u8 extra_courses;        /* the furthest any player has come */
extern u8 rumble_pads;        /* pads with a Rumble Pak, a bit each */
extern PakScreen pak_check_menu;
extern s16 pak_window_x[4];
extern s16 pak_window_y[4];
extern u8 player_count;        /* how many players */
extern Player riders[4];
extern s32 scene_signal;       /* the line chosen */
extern s32 buttons_pressed[4];    /* the buttons just pressed */

void RumbleFind(u16 pad);
void PakCheck(u16 pad);
void PakFindGame(u16 pad);
void PakLoadGame(u16 pad);
void PakRepair(u16 pad);
void SaveNewGame(s32 pad);
void ObjectsRun(void);
Object *ObjectMake();
s32 SoundPlay(s16 sound, s16 volume);
void TaskSetStep(void (*step)(void), s32 which);

void PakPanelsInit(Object *o);
void PakRanksInit(Object *o);
void PakWindowsInit(Object *o);
void PakAnswersInit(Object *o);
void RumbleWindowInit(Object *o);

void PakScreenSetup(void);
void PakScreenRun(void);
void PakScreenEmpty(void);
void RumbleScreenRun(void);
void RiderSelectSetup(void);

/*
 * @routine 800035F8 PakScreenSetup
 * WHAT IT DOES: Begins the check of the players' Controller Paks.
 * HOW: Clears each pad's findings, gives all four players a new game to start
 *   from and sets the four windows' places.
 * Entry: nothing. Exit: nothing; the next frame runs PakScreenRun.
 */
void PakScreenSetup(void) {
    s32 i;

    for (i = 0; i < 4; i++) {
        pak_findings[i] = 0;
        menu_question_step[i] = 0;
        pak_tries[i] = 0;
        pak_done[i] = 0;
    }
    pak_all_done_frames = 0;
    for (i = 0; i < controller_count; i++) {
        riders[i].menu_stage = 0;
    }
    for (i = 0; i < 4; i++) {
        SaveNewGame(i);
    }
    menu_object_b = NULL;
    menu_object_c = NULL;
    board_levels_object = NULL;
    choice_blink = 0;
    scene_signal = 0;
    rumble_on = 0;
    for (i = 0; i < 4; i++) {
        pak_window_x[i] = pak_window_places[i][0];
        pak_window_y[i] = pak_window_places[i][1];
    }
    TaskSetStep(PakScreenRun, 0);
    ObjectsRun();
}

/*
 * @routine 80003798 PakScreenRun
 * WHAT IT DOES: Checks every player's Controller Pak: loads the game on it, or
 *   talks the player through what is wrong with it.
 * HOW: Each frame takes every pad that is not done with one step on by what
 *   its pak was found to be. The first pass works without windows; when all
 *   pads are done once the windows are made, and from then on a finding goes
 *   to the player's window, which closes and opens with the new text. A
 *   question has two answers, lit by up and down. 15 frames after every player
 *   is through the question about Rumble Paks follows.
 * Entry: nothing. Exit: nothing; save_records the players' games, extra_courses the
 *   highest rank among them.
 */
void PakScreenRun(void) {
    s32 i;
    s32 unused1;
    s32 ready;
    s16 done;
    s32 n;            /* what the player is at; later a counter */
    Object *text;
    Object *dialog;
    s32 unused2;

    ready = 0;
    done = 0;
    text = menu_object_b;
    dialog = board_levels_object;
    if (pak_check_menu.panels == 1 && pak_check_menu.state == 5) {
        pak_check_menu.state = 6;
    }
    if (text == NULL || pak_check_menu.panels != 0) {
        if (pak_check_menu.state >= 6 && pak_check_menu.state < 8) {
            if (pak_check_menu.state == 6) {
                if ((buttons_pressed[0] & BTN_A) || (buttons_pressed[0] & BTN_START)) {
                    SoundPlay(SND_CHOOSE, VOLUME);
                    pak_check_menu.state = 7;
                    pak_check_menu.bright = 255;
                    pak_check_menu.blink = 0;
                }
            }
        } else {
            ready = 1;
            done = 1;
            for (i = 0; i < player_count; i++) {
                if (pak_done[i] != 1) {
                    if (dialog == NULL || pak_check_menu.window[i] == 0) {
                        if (menu_question_step[i] != 0) {
                            n = PAK_QUESTION;
                        } else {
                            n = pak_findings[i];
                        }
                        switch (n) {
                        case PAK_LOOK:
                            pad_has_rumble[i] = 0;
                            RumbleFind(i);
                            if (rumble_errors[i] != PFS_ERR_NOPACK && rumble_errors[i] != PFS_ERR_DEVICE && rumble_errors[i] != PFS_ERR_CONTRFAIL) {
                                pad_has_rumble[i] = 1;
                            } else {
                                pad_has_rumble[i] = 0;
                            }
                            PakCheck(i);
                            break;
                        case PAK_READY:
                            PakFindGame(i);
                            break;
                        case PAK_HAS_GAME:
                            PakLoadGame(i);
                            if (pak_tries[i] == 0) {
                                riders[i].money = save_records[i].money;
                                riders[i].coins = 0;
                                pak_findings[i] = PAK_LOADED;
                                menu_question_step[i] = 1;
                            } else if (pak_tries[i] == TRIES) {
                                if (dialog != NULL) {
                                    pak_check_menu.window[i] = WINDOW_CLOSE;
                                    pak_check_menu.next[i] = PAK_LOAD_FAILED;
                                } else {
                                    pak_findings[i] = PAK_LOAD_FAILED;
                                }
                                pak_tries[i] = 0;
                            }
                            break;
                        case PAK_TO_REPAIR:
                            PakRepair(i);
                            if (pak_tries[i] == 0) {
                                if (dialog != NULL) {
                                    pak_check_menu.window[i] = WINDOW_CLOSE;
                                    pak_check_menu.next[i] = PAK_REPAIRED;
                                } else {
                                    pak_findings[i] = PAK_REPAIRED;
                                }
                            } else if (pak_tries[i] == TRIES) {
                                if (dialog != NULL) {
                                    pak_check_menu.window[i] = WINDOW_CLOSE;
                                    pak_check_menu.next[i] = PAK_REPAIR_FAILED;
                                } else {
                                    pak_findings[i] = PAK_REPAIR_FAILED;
                                }
                                pak_tries[i] = 0;
                            }
                            break;
                        case PAK_ASK_AGAIN:
                            if ((buttons_pressed[i] & BTN_A) || (buttons_pressed[i] & BTN_START)) {
                                SoundPlay(SND_CHOOSE, VOLUME);
                                if (dialog != NULL) {
                                    pak_check_menu.window[i] = WINDOW_CLOSE;
                                    pak_check_menu.next[i] = PAK_LOOK;
                                } else {
                                    pak_findings[i] = PAK_LOOK;
                                }
                            }
                            break;
                        case PAK_GO_ON:
                            if (riders[i].menu_stage == 0) {
                                riders[i].menu_stage = 1;
                            }
                            break;
                        case PAK_QUESTION:
                            if (menu_question_step[i] == ANSWER_1 || menu_question_step[i] == ANSWER_2) {
                                if ((buttons_pressed[i] & PRESS_UP) && menu_question_step[i] != ANSWER_1) {
                                    menu_question_step[i]--;
                                    SoundPlay(SND_MOVE, VOLUME);
                                }
                                if ((buttons_pressed[i] & PRESS_DOWN) && menu_question_step[i] != ANSWER_2) {
                                    menu_question_step[i]++;
                                    SoundPlay(SND_MOVE, VOLUME);
                                }
                                if ((buttons_pressed[i] & BTN_A) || (buttons_pressed[i] & BTN_START)) {
                                    SoundPlay(SND_CHOOSE, VOLUME);
                                    if (menu_question_step[i] == ANSWER_2) {
                                        if (pak_findings[i] == PAK_LOADED) {
                                            SaveNewGame(i);
                                            riders[i].money = save_records[i].money;
                                            pak_check_menu.answer[i] = PAK_GO_ON;
                                        } else if (pak_findings[i] == PAK_UNREADABLE) {
                                            pak_check_menu.answer[i] = PAK_TO_REPAIR;
                                        } else {
                                            pak_check_menu.answer[i] = PAK_ASK_AGAIN;
                                        }
                                    } else if (pak_findings[i] == PAK_LOADED) {
                                        pak_check_menu.answer[i] = PAK_DONE;
                                    } else if (pak_findings[i] == PAK_UNREADABLE) {
                                        pak_check_menu.answer[i] = PAK_ASK_AGAIN;
                                    } else {
                                        pak_check_menu.answer[i] = PAK_GO_ON;
                                        SaveNewGame(i);
                                        riders[i].money = save_records[i].money;
                                    }
                                    menu_question_step[i] += 2;
                                }
                            }
                            break;
                        case PAK_UNREADABLE:
                        case PAK_LOADED:
                        case PAK_NO_FILE:
                        case PAK_ABSENT:
                        case PAK_NO_ROOM:
                        case PAK_NO_NOTE:
                        case PAK_LOAD_FAILED:
                        case PAK_IS_RUMBLE:
                            if ((buttons_pressed[i] & BTN_A) || (buttons_pressed[i] & BTN_START)) {
                                SoundPlay(SND_CHOOSE, VOLUME);
                                menu_question_step[i] = pak_text_question[pak_findings[i] - PAK_UNREADABLE];
                            }
                            break;
                        case PAK_REPAIR_FAILED:
                        case PAK_REPAIRED:
                            if ((buttons_pressed[i] & BTN_A) || (buttons_pressed[i] & BTN_START)) {
                                SoundPlay(SND_CHOOSE, VOLUME);
                                if (pak_findings[i] == PAK_REPAIR_FAILED) {
                                    if (dialog != NULL) {
                                        pak_check_menu.window[i] = WINDOW_CLOSE;
                                        pak_check_menu.next[i] = PAK_LOOK_AGAIN;
                                    } else {
                                        pak_findings[i] = PAK_UNREADABLE;
                                    }
                                } else {
                                    if (dialog != NULL) {
                                        pak_check_menu.window[i] = WINDOW_CLOSE;
                                        pak_check_menu.next[i] = PAK_LOOK;
                                    } else {
                                        pak_findings[i] = PAK_LOOK;
                                    }
                                }
                            }
                            break;
                        case PAK_LOOK_AGAIN:
                            if ((buttons_pressed[i] & BTN_A) || (buttons_pressed[i] & BTN_START)) {
                                SoundPlay(SND_CHOOSE, VOLUME);
                                pak_check_menu.window[i] = WINDOW_CLOSE;
                                pak_check_menu.next[i] = PAK_LOOK;
                            }
                            break;
                        case PAK_DONE:
                            if (riders[i].menu_stage == 0) {
                                riders[i].menu_stage = 1;
                            }
                            break;
                        }
                    }
                    ready &= riders[i].menu_stage;
                }
                done &= pak_done[i];
            }
        }
    }
    if (done != 0 && text == NULL) {
        pak_all_done_frames++;
        if (pak_all_done_frames >= 5) {
            pak_all_done_frames = 0;
            board_levels_object = ObjectMake(PakWindowsInit, 0, 99);
            ObjectMake(PakRanksInit, 0, 99);
            menu_object_b = ObjectMake(PakPanelsInit, 0, 99);
            menu_object_c = ObjectMake(PakAnswersInit, 0, 99);
            for (n = 0; n < player_count; n++) {
                pak_done[n]++;
            }
        }
    }
    if (ready != 0) {
        choice_blink++;
        if (choice_blink == 15) {
            TaskSetStep(RumbleScreenRun, 0);
            ObjectMake(RumbleWindowInit, 0, 100);
            rumble_order.state = 6;
            rumble_order.wait_only = 0;
            rumble_order.message = 2;
            for (i = 0; i < player_count; i++) {
                pak_check_menu.window[i] = WINDOW_LEAVE;
                if (extra_courses < save_records[i].courses_open) {
                    extra_courses = save_records[i].courses_open;
                }
            }
        }
    }
    ObjectsRun();
}

/*
 * @routine 8000415C PakScreenEmpty
 * WHAT IT DOES: Nothing. Nothing is known to reach it.
 * HOW: Returns.
 * Entry: nothing. Exit: nothing.
 */
void PakScreenEmpty(void) {
}

/*
 * @routine 80004164 RumbleScreenRun
 * WHAT IT DOES: Has the players put their Rumble Paks in, and looks which pads
 *   have one.
 * HOW: Walks through the messages of the object RumbleWindowInit: looks at the
 *   pads, tells what it found and, when some pad had none, asks whether to
 *   look again. Ends in state 5, which the object sets.
 * Entry: nothing. Exit: nothing; rumble_pads and pad_has_rumble the pads with a
 *   Rumble Pak.
 */
void RumbleScreenRun(void) {
    s32 i;
    s32 count;

    switch (rumble_order.state) {
    case 0:
    case 4:
    case 5:
        break;
    case 1:
        if ((buttons_pressed[0] & BTN_A) || (buttons_pressed[0] & BTN_START)) {
            SoundPlay(SND_CHOOSE, VOLUME);
            rumble_order.state = 2;
            rumble_order.message = 1;
        }
        break;
    case 2:
        rumble_pads = 0;
        for (i = 0; i < player_count; i++) {
            RumbleFind(i);
            if (rumble_errors[i] != PFS_ERR_NOPACK && rumble_errors[i] != PFS_ERR_DEVICE && rumble_errors[i] != PFS_ERR_CONTRFAIL) {
                pad_has_rumble[i] = 1;
                rumble_pads |= 1 << i;
            } else {
                pad_has_rumble[i] = 0;
            }
        }
        rumble_order.state = 7;
        rumble_order.wait = 17;
        break;
    case 3:
        if ((buttons_pressed[0] & BTN_A) || (buttons_pressed[0] & BTN_START)) {
            SoundPlay(SND_CHOOSE, VOLUME);
            rumble_order.state = 4;
        }
        break;
    case 6:
        count = 0;
        rumble_pads = 0;
        for (i = 0; i < player_count; i++) {
            RumbleFind(i);
            if (rumble_errors[i] != PFS_ERR_NOPACK && rumble_errors[i] != PFS_ERR_DEVICE && rumble_errors[i] != PFS_ERR_CONTRFAIL) {
                rumble_pads |= 1 << i;
                pad_has_rumble[i] = 1;
                count++;
            } else {
                pad_has_rumble[i] = 0;
            }
        }
        if (count == player_count) {
            rumble_order.wait_only = 1;
            rumble_order.message = 2;
        } else {
            rumble_order.wait_only = 0;
            rumble_order.message = 0;
        }
        rumble_order.state = 0;
        break;
    case 7:
        rumble_order.wait--;
        if (rumble_order.wait == 0) {
            rumble_order.state = 8;
            rumble_order.message = 2;
        }
        break;
    case 8:
        if ((buttons_pressed[0] & BTN_A) || (buttons_pressed[0] & BTN_START)) {
            SoundPlay(SND_CHOOSE, VOLUME);
            rumble_order.state = 9;
            rumble_order.message = 3;
            rumble_order.choice = 1;
        }
        break;
    case 9:
        if ((buttons_pressed[0] & PRESS_UP) && rumble_order.choice != 0) {
            rumble_order.choice--;
            SoundPlay(SND_MOVE, VOLUME);
        } else if ((buttons_pressed[0] & PRESS_DOWN) && rumble_order.choice != 1) {
            rumble_order.choice++;
            SoundPlay(SND_MOVE, VOLUME);
        }
        if ((buttons_pressed[0] & BTN_A) || (buttons_pressed[0] & BTN_START)) {
            SoundPlay(SND_CHOOSE, VOLUME);
            if (rumble_order.choice == 1) {
                rumble_order.state = 1;
                rumble_order.message = 0;
            } else {
                count = 0;
                for (i = 0; i < player_count; i++) {
                    if (pad_has_rumble[i] == 1) {
                        count++;
                    }
                }
                if (count > 0) {
                    rumble_order.state = 3;
                    rumble_order.message = 2;
                } else {
                    rumble_order.state = 4;
                }
            }
        }
        break;
    }
    if (rumble_order.state == 5) {
        TaskSetStep(RiderSelectSetup, 0);
    }
    ObjectsRun();
}
