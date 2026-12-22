/* The options screen, reached from the title: three switches for the
 * rules of the battle mode, and the way out. */
#include "sbk2.h"
#include "menu.h"

enum { ROW_COINS = 0, ROW_SHOPS = 1, ROW_LAPS = 2, ROW_EXIT = 3, ROW_CONTROLS = OPTION_CONTROLS, ROWS = OPTION_ROWS_SHOWN };
enum { OPTIONS_CHOOSE = 0, OPTIONS_LEAVE = 1, OPTIONS_CONTROLS = 2 };
enum { SOUND_MOVE = 0x2B, SOUND_ACCEPT = 0x2C, SOUND_BACK = 0x2E };

#define PRESSED_B 0x4000
#define PRESSED_A_OR_START 0x9000
#define PRESSED_UP 0x10800     /* the cross or the stick */
#define PRESSED_DOWN 0x20400
#define PRESSED_SIDEWAYS 0xC8300 /* or A */

extern s32 pads_pressed[]; /* the buttons newly pressed */

/* how long a row has been the chosen one, in steps */
static u8 *RowBlink(OptionsScene *scene, s32 row) {
    return row == ROW_CONTROLS ? &scene->controls_blink : &scene->blink[row];
}

/* how bright it is */
u8 *OptionsRowGlow(OptionsScene *scene, s32 row) {
    return row == ROW_CONTROLS ? &scene->controls_glow : &scene->glow[row];
}

/*
 * @routine 80037270 OptionsInit
 * WHAT IT DOES: Starts the options screen.
 * HOW: Sets up its view, loads the pictures and letters, starts its four tasks and its music.
 * Entry: nothing. Exit: nothing.
 */
void OptionsInit(void) {
    OptionsScene *scene;
    s32 i;

    scene = SceneGetMemory(sizeof(OptionsScene));
    SceneMakeTasks(20, 0, 0, 0, 0, 0, 0, 0);
    MenuViewFullScreen(&scene->view, 8, 15, 1);
    ViewFade(NULL, 0xFF, 0);
    ViewFade(NULL, 0, 16);
    scene->sheet = LoadPacked(FILE_OPTIONS_SHEET);
    scene->letters = LettersLoad(1);
    scene->timer = 0;
    scene->state = OPTIONS_CHOOSE;
    scene->row = ROW_COINS;
    for (i = 0; i < ROWS; i++) {
        *RowBlink(scene, i) = 0;
    }
    TaskStart(OptionsTitleInit, 0, 0, 90);
    TaskStart(OptionsSwitchesInit, 0, 0, 90);
    TaskStart(OptionsRowNamesInit, 0, 0, 90);
    TaskStart(OptionsFrameInit, 0, 0, 90);
    SongPlay(6);
    SceneSetStep(OptionsWaitFade);
}

/*
 * @routine 800373B0 OptionsWaitFade
 * WHAT IT DOES: Waits until the screen has faded in.
 * HOW: Asks the fade.
 * Entry: nothing. Exit: nothing.
 */
void OptionsWaitFade(void) {
    if (ViewFadeLeft(NULL) == 0) {
        SceneSetStep(OptionsRun);
    }
}

/*
 * @routine 800373E0 OptionsRun
 * WHAT IT DOES: Runs the options screen.
 * HOW: Up and down change the row, left, right and A its switch, B leaves at once and A or START on the
 *      last row after 17 frames. When the laps can no longer be chosen they go back to three. The row's
 *      glow rises for 16 frames and falls for 16. All of it is counted and pressed, so it runs on whole steps;
 *      the panel draws in every tick. Between the switches and the way out a row leads to the Controls page
 *      (controls.c), which then runs in the panel's place.
 * Entry: nothing. Exit: nothing.
 */
void OptionsRun(void) {
    OptionsScene *scene;
    u8 *blink;
    u8 *glow;
    u8 done;
    u16 old;
    s32 i;

    scene = SceneMemory();
    if (scene->state == OPTIONS_CONTROLS && ControlsRun(scene->letters)) {
        scene->state = OPTIONS_CHOOSE;
        return;
    }
    if (!TickWhole()) {
        return;
    }
    done = FALSE;
    switch (scene->state) {
    case OPTIONS_CHOOSE:
        old = scene->row;
        if (pads_pressed[0] & PRESSED_UP) {
            if (scene->row == ROW_CONTROLS) {
                scene->row = ROW_LAPS;
            } else if (scene->row == ROW_EXIT && MachineControlsShown()) {
                scene->row = ROW_CONTROLS;
            } else if (scene->row != ROW_COINS) {
                scene->row--;
            }
        } else if (pads_pressed[0] & PRESSED_DOWN) {
            if (scene->row == ROW_CONTROLS) {
                scene->row = ROW_EXIT;
            } else if (scene->row == ROW_LAPS && MachineControlsShown()) {
                scene->row = ROW_CONTROLS;
            } else if (scene->row != ROW_EXIT) {
                scene->row++;
            }
        }
        if (old != scene->row) {
            *RowBlink(scene, scene->row) = 0;
            SoundOnceFullLowEcho(SOUND_MOVE);
            break;
        }
        if ((pads_pressed[0] & PRESSED_A_OR_START) && scene->row == ROW_EXIT) {
            SoundOnceFullLowEcho(SOUND_ACCEPT);
            scene->state = OPTIONS_LEAVE;
        } else if ((pads_pressed[0] & PRESSED_A_OR_START) && scene->row == ROW_CONTROLS) {
            SoundOnceFullLowEcho(SOUND_ACCEPT);
            ControlsOpen();
            scene->state = OPTIONS_CONTROLS;
        } else if (pads_pressed[0] & PRESSED_SIDEWAYS) {
            if (scene->row != ROW_EXIT && scene->row != ROW_CONTROLS) {
                if (scene->row == ROW_COINS) {
                    session->no_coins = (session->no_coins + 1) & 1;
                } else if (scene->row == ROW_SHOPS) {
                    session->no_shops = (session->no_shops + 1) & 1;
                } else if (scene->row == ROW_LAPS) {
                    session->choose_laps = (session->choose_laps + 1) & 1;
                    if (session->choose_laps == 0) {
                        session->chosen_laps = 3;
                        session->laps = 3;
                    }
                }
                SoundOnceFullLowEcho(SOUND_MOVE);
            }
        } else if (pads_pressed[0] & PRESSED_B) {
            SoundOnceFullLowEcho(SOUND_BACK);
            done = TRUE;
        }
        for (i = 0; i < ROWS; i++) {
            blink = RowBlink(scene, i);
            glow = OptionsRowGlow(scene, i);
            if (i == scene->row) {
                (*blink)++;
                if (*blink < 17) {
                    *glow += 14;
                } else {
                    *glow -= 14;
                }
                if (*blink == 32) {
                    *blink = 0;
                    *glow = 0;
                }
            } else {
                *blink = 0;
                *glow = 0;
            }
        }
        break;
    case OPTIONS_LEAVE:
        scene->timer++;
        if (scene->timer == 17) {
            scene->timer = 0;
            done = TRUE;
        }
        break;
    }
    if (done) {
        SongFadeOut(32);
        ViewFade(NULL, 0xFF, 16);
        SceneSetStep(OptionsClose);
    }
}

/*
 * @routine 80037688 OptionsClose
 * WHAT IT DOES: Ends the options screen once it has faded out.
 * HOW: Gives up the view, the pictures and the letters.
 * Entry: nothing. Exit: nothing.
 */
void OptionsClose(void) {
    OptionsScene *scene;

    scene = SceneMemory();
    if (ViewFadeLeft(NULL) == 0) {
        ViewRemove(&scene->view);
        scene->sheet = BlockFree(scene->sheet);
        scene->letters = BlockFree(scene->letters);
        SceneEnd(OptionsTellOver);
    }
}

/*
 * @routine 800376EC OptionsTellOver
 * WHAT IT DOES: Tells the scene that asked for the options that they are over.
 * HOW: Hands 1 to the parent.
 * Entry: nothing. Exit: nothing.
 */
void OptionsTellOver(void) {
    SceneSetResult(1);
}
