/* The screen that saves the game on the Controller Pak: a talk in windows,
 * each answer leading to the next, then the question what to do now. */
#include "menu.h"
#include "save.h"

#define BUTTON_A 0x8000
#define BUTTON_B 0x4000
#define BUTTON_START 0x1000
#define BUTTON_UP 0x10800
#define BUTTON_DOWN 0x20400

#define BLACK 0xFF
#define FADE_STEP 0x24
#define FADE_OUT_STEP 0x20
#define LEAVE_FRAMES 0x23

#define SOUND_ANSWER 1
#define SOUND_PICK 0x18
#define SOUND_MOVE 0x19
#define VOLUME 0x32

/* what the talk is doing with its window */
enum { WINDOW_OPENING, WINDOW_OPEN, WINDOW_2, WINDOW_CHANGING };

/* what the Pak answered to the last job */
#define PAK_FINE 0
#define PAK_FULL 3

#define MONEY riders[0].money /* the first rider's, in G */

extern Scene *current_task;
extern s32 scene_signal;          /* the screen's result */
extern u8 pak_text_question[24];        /* the first 12 are pak_screen.c's */
#define TEXT_LEADS_TO(finding) pak_text_question[(finding) + 5]     /* the step each text leads to, from finding 7 on */
extern u8 draw_wait_length;
extern s16 screen_dark;
extern s32 rumble_errors[4];        /* what kind of trouble each Pak is in */
extern u8 pad_has_rumble[4];        /* 1 when the Pak can be used as it is */
extern u8 choice_blink;           /* ticks since the talk ended */
extern s16 pak_findings[4];       /* the text of the talk */
extern s16 menu_question_step[4];       /* the step of the talk, 0 while the text decides */
extern u8 pak_tries[4];             /* the Pak's answer */
extern u8 frames_free;
extern u8 drawing_off;
extern s32 buttons_pressed[4];       /* the buttons just pressed */

/*
 * @routine 80008D60 PakSaveOpen
 * WHAT IT DOES: Opens the screen that saves the game on the Controller Pak.
 * HOW: Sets the view, puts the first rider's money in the save, loads the
 *   sheets and starts the backdrop and the talk's window.
 * Entry: nothing. Exit: the screen runs from the next tick on.
 */
void PakSaveOpen(void) {
    ViewsReset();
    ViewOpen(0, 160, 120, 288, 208, 320, 240, 1.3333334f);
    draw_wait_length = 0;
    pak_findings[0] = 0;
    menu_question_step[0] = 0;
    pak_tries[0] = 0;
    riders[0].menu_stage = 0;
    choice_blink = 0;
    current_task->fade = BLACK;
    menu_object_a = NULL;
    menu_object_b = NULL;
    menu_object_c = NULL;
    board_levels_object = NULL;
    screen_dark = current_task->fade;
    save_records[0].money = MONEY;
    FileLoad(FILE_MENU_WINDOWS, 33);
    FileLoad(FILE_MENU_WINDOWS, 36);
    FileLoad(FILE_BIG_LETTERS, 34);
    FileLoad(FILE_NARROW_LETTERS, 35);
    FileLoad(FILE_MESSAGE_WINDOW, 41);
    ObjectListInit(0);
    menu_object_a = ObjectMake(SaveWindowCardInit, 0, 97);
    board_levels_object = ObjectMake(SaveWindowChoicesInit, 0, 96);
    save_window_words_state.state = WINDOW_OPENING;
    save_window_words_state.bright = 0;
    save_window_words_state.next = 0;
    save_window_words_state.answer = 0;
    pak_screen.part = 0;
    pak_screen.reply = 0;
    TaskSetStep(PakSaveRun, 0);
}

/*
 * @routine 80008F2C PakSaveRun
 * WHAT IT DOES: The save screen's frame: runs the talk about the Pak and does
 *   the jobs it asks for.
 * HOW: The text shown is the talk's step, unless menu_question_step holds a question.
 *   Steps 0 to 3 look for the Pak, write to it and read what came of it; the
 *   others wait for a button and lead to the next text, at once or by asking
 *   the open window to change. A yes or no question answers with the text that
 *   its question leads to. When the last window is done it counts 35 frames and
 *   leaves. After the fade in it asks its question first (PakSaveAsk).
 * Entry: nothing. Exit: nothing.
 */
void PakSaveRun(void) {
    s32 step;
    s32 done;
    Object *window;

    done = FALSE;
    window = menu_object_c;
    if (current_task->fade != 0) {
        current_task->fade = ScreenDarkStep(current_task->fade, FADE_STEP, 0);
        if (current_task->fade == 0) {
            pak_screen.part = 3;
            pak_screen.reply = 1;
            ObjectMake(EraseSureInit, 0, 100);
            TaskSetStep(PakSaveAsk, 0);
        }
    } else if (choice_blink == 0) {
        if (save_window_words_state.state == WINDOW_OPEN) {
            if (menu_question_step[0] != 0) {
                step = 6;
            } else {
                step = pak_findings[0];
            }
            switch (step) {
            case 0:
                pad_has_rumble[0] = 0;
                RumbleFind(0);
                if (rumble_errors[0] != 1 && rumble_errors[0] != 11 && rumble_errors[0] != 4) {
                    pad_has_rumble[0] = 1;
                } else {
                    pad_has_rumble[0] = 0;
                }
                PakCheck(0);
                if (pak_findings[0] == 16) {
                    pak_findings[0] = 17;
                }
                break;
            case 1:
                PakFindGame(0);
                if (pak_findings[0] == 9 || pak_findings[0] == 2) {
                    pak_findings[0] = 8;
                    menu_question_step[0] = 1;
                }
                break;
            case 2:
                if (save_window_words_state.state != WINDOW_CHANGING) {
                    PakSaveGame(0);
                    if (pak_tries[0] == PAK_FINE) {
                        save_window_words_state.next = 5;
                        save_window_words_state.state = WINDOW_CHANGING;
                        save_window_words_state.bright = 0x100;
                    } else if (pak_tries[0] == PAK_FULL) {
                        if (window != NULL) {
                            save_window_words_state.state = WINDOW_CHANGING;
                            save_window_words_state.next = 13;
                            save_window_words_state.bright = 0x100;
                        } else {
                            pak_findings[0] = 13;
                        }
                        pak_tries[0] = PAK_FINE;
                    }
                }
                break;
            case 3:
                PakRepair(0);
                if (pak_tries[0] == PAK_FINE) {
                    if (window != NULL) {
                        save_window_words_state.state = WINDOW_CHANGING;
                        save_window_words_state.next = 16;
                    } else {
                        pak_findings[0] = 16;
                    }
                } else if (pak_tries[0] == PAK_FULL) {
                    if (window != NULL) {
                        save_window_words_state.state = WINDOW_CHANGING;
                        save_window_words_state.next = 14;
                    } else {
                        pak_findings[0] = 14;
                    }
                    pak_tries[0] = PAK_FINE;
                }
                break;
            case 4:
                if ((buttons_pressed[0] & BUTTON_A) || (buttons_pressed[0] & BUTTON_START)) {
                    SoundPlay(SOUND_ANSWER, VOLUME);
                    if (window != NULL) {
                        save_window_words_state.state = WINDOW_OPEN;
                        save_window_words_state.bright = 0x100;
                        pak_findings[0] = 0;
                    } else {
                        pak_findings[0] = 0;
                    }
                }
                break;
            case 5:
                if (riders[0].menu_stage == 0) {
                    riders[0].menu_stage = 1;
                }
                break;
            case 6:
                if (menu_question_step[0] == 3 || menu_question_step[0] == 4) {
                    if (buttons_pressed[0] & BUTTON_UP) {
                        if (menu_question_step[0] != 3) {
                            menu_question_step[0]--;
                            SoundPlay(SOUND_MOVE, VOLUME);
                        }
                    }
                    if (buttons_pressed[0] & BUTTON_DOWN) {
                        if (menu_question_step[0] != 4) {
                            menu_question_step[0]++;
                            SoundPlay(SOUND_MOVE, VOLUME);
                        }
                    }
                    if ((buttons_pressed[0] & BUTTON_A) || (buttons_pressed[0] & BUTTON_START)) {
                        SoundPlay(SOUND_ANSWER, VOLUME);
                        if (menu_question_step[0] == 4) {
                            if (pak_findings[0] == 8) {
                                save_window_words_state.answer = 15;
                            } else if (pak_findings[0] == 7) {
                                save_window_words_state.answer = 3;
                            } else if (pak_findings[0] == 15) {
                                save_window_words_state.answer = 0;
                            } else {
                                save_window_words_state.answer = 4;
                            }
                        } else {
                            if (pak_findings[0] == 8) {
                                save_window_words_state.answer = 2;
                            } else if (pak_findings[0] == 10 || pak_findings[0] == 17) {
                                save_window_words_state.answer = 15;
                            } else if (pak_findings[0] == 7) {
                                save_window_words_state.answer = 4;
                            } else {
                                save_window_words_state.answer = 5;
                            }
                        }
                        menu_question_step[0] += 2;
                    }
                }
                break;
            case 7:
            case 8:
            case 9:
            case 10:
            case 11:
            case 12:
            case 13:
            case 17:
                if ((buttons_pressed[0] & BUTTON_A) || (buttons_pressed[0] & BUTTON_START)) {
                    SoundPlay(SOUND_ANSWER, VOLUME);
                    menu_question_step[0] = TEXT_LEADS_TO(pak_findings[0]);
                }
                break;
            case 15:
                if ((buttons_pressed[0] & BUTTON_A) || (buttons_pressed[0] & BUTTON_START)) {
                    SoundPlay(SOUND_ANSWER, VOLUME);
                    menu_question_step[0] = TEXT_LEADS_TO(pak_findings[0]);
                }
                break;
            case 14:
            case 16:
                if ((buttons_pressed[0] & BUTTON_A) || (buttons_pressed[0] & BUTTON_START)) {
                    SoundPlay(SOUND_ANSWER, VOLUME);
                    if (pak_findings[0] == 14) {
                        if (window != NULL) {
                            save_window_words_state.state = WINDOW_CHANGING;
                            save_window_words_state.next = 18;
                        } else {
                            pak_findings[0] = 7;
                        }
                    } else {
                        if (window != NULL) {
                            save_window_words_state.state = WINDOW_OPEN;
                            save_window_words_state.bright = 0x100;
                            pak_findings[0] = 0;
                        } else {
                            pak_findings[0] = 0;
                        }
                    }
                }
                break;
            case 18:
                if ((buttons_pressed[0] & BUTTON_A) || (buttons_pressed[0] & BUTTON_START)) {
                    SoundPlay(SOUND_ANSWER, VOLUME);
                    save_window_words_state.state = WINDOW_CHANGING;
                    save_window_words_state.bright = 0x100;
                    save_window_words_state.next = 0;
                }
                break;
            }
        }
        done = riders[0].menu_stage & 1;
    } else {
        choice_blink++;
    }
    if (done) {
        choice_blink = TICKS(1);
    }
    if (choice_blink == TICKS(LEAVE_FRAMES)) {
        TaskSetStep(PakSaveFadeOut, 0);
    }
    ObjectsRun();
}

/*
 * @routine 800095DC PakSaveFadeOut
 * WHAT IT DOES: Fades the save screen out and ends it.
 * HOW: Goes on drawing until the screen is black, asks for the drawing to
 *   stop, waits until it has and frees what was loaded.
 * Entry: nothing. Exit: scene_signal is as it was set before.
 */
void PakSaveFadeOut(void) {
    if (current_task->fade != BLACK) {
        current_task->fade = ScreenDarkStep(current_task->fade, FADE_OUT_STEP, 1);
        ObjectsRun();
        if (current_task->fade == BLACK) {
            drawing_off = 1;
        }
    } else if (frames_free == 2) {
        DataSlotsFreeScene();
        drawing_off = 0;
        draw_wait_length = 0;
        TaskResume(2);
        TaskEnd(4);
    }
}

/*
 * @routine 80009690 PakSaveAsk
 * WHAT IT DOES: The question the save screen opens with: save or not.
 * HOW: Up and down move between the two answers. The upper goes on to the talk
 *   about the Pak, the lower and B leave with the result 1.
 * Entry: nothing. Exit: scene_signal is 1 when the player leaves.
 */
void PakSaveAsk(void) {
    if ((buttons_pressed[0] & BUTTON_UP) && pak_screen.reply != 0) {
        pak_screen.reply = 0;
        SoundPlay(SOUND_MOVE, VOLUME);
    } else if ((buttons_pressed[0] & BUTTON_DOWN) && pak_screen.reply != 1) {
        pak_screen.reply = 1;
        SoundPlay(SOUND_MOVE, VOLUME);
    }
    if ((buttons_pressed[0] & BUTTON_A) || (buttons_pressed[0] & BUTTON_START)) {
        SoundPlay(SOUND_PICK, VOLUME);
        if (pak_screen.reply == 0) {
            pak_screen.part = 0;
            TaskSetStep(PakSaveRun, 0);
        } else {
            scene_signal = 1;
            TaskSetStep(PakSaveFadeOut, 0);
        }
    } else if (buttons_pressed[0] & BUTTON_B) {
        SoundPlay(SOUND_PICK, VOLUME);
        scene_signal = 1;
        TaskSetStep(PakSaveFadeOut, 0);
    }
    ObjectsRun();
}
