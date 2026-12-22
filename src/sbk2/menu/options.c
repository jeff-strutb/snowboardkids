/* The options screen, reached from the title: three switches for the
 * rules of the battle mode, and the way out. */
#include "sbk2.h"

enum { ROW_COINS = 0, ROW_SHOPS = 1, ROW_LAPS = 2, ROW_EXIT = 3, ROWS = 4 };
enum { OPTIONS_CHOOSE = 0, OPTIONS_LEAVE = 1 };
enum { SOUND_MOVE = 0x2B, SOUND_ACCEPT = 0x2C, SOUND_BACK = 0x2E };

#define PRESSED_B 0x4000
#define PRESSED_A_OR_START 0x9000
#define PRESSED_UP 0x10800     /* the cross or the stick */
#define PRESSED_DOWN 0x20400
#define PRESSED_SIDEWAYS 0xC8300 /* or A */

typedef struct {
    /* 0x000 */ u8 pad000[0x1D8];
} View;

typedef struct {
    /* 0x000 */ View view;
    /* 0x1D8 */ void *sheet;
    /* 0x1DC */ void *letters;
    /* 0x1E0 */ u16 timer;
    /* 0x1E2 */ u16 state;
    /* 0x1E4 */ u8 blink[ROWS];
    /* 0x1E8 */ u8 glow[ROWS];
    /* 0x1EC */ u8 row;
} OptionsScene; /* 0x1F0 */

typedef struct {
    /* 0x00 */ u8 pad00[0x19];
    /* 0x19 */ u8 laps;
    /* 0x1A */ u8 pad1A[5];
    /* 0x1F */ u8 no_coins;
    /* 0x20 */ u8 no_shops;
    /* 0x21 */ u8 choose_laps;
    /* 0x22 */ u8 chosen_laps;
} GameSetup;

/* packed pictures in the cartridge, each from its start to its end */
extern u8 options_sheet_file[];
extern u8 options_sheet_file_end[];

extern GameSetup *session;
extern s32 pads_pressed[]; /* the buttons newly pressed */

void MenuViewFullScreen(View *view, s32 id, s32 unk1, s32 unk2);
void *LettersLoad(u8 which);
void OptionsTitleInit();
void OptionsSwitchesInit();
void OptionsRowNamesInit();
void OptionsFrameInit();
void SongPlay(s32 song);
void SongFadeOut(s32 frames);
void SoundOnceFullLowEcho(s32 sound);
void SceneEnd();
void SceneSetResult(s16 result);
void SceneSetStep();
void SceneMakeTasks(s32 kind0, s32 kind1, s32 kind2, s32 kind3, s32 kind4, s32 kind5, s32 kind6, s32 kind7);
void *TaskStart(void (*update)(), u8 kind, u8 id, u8 priority);
void ViewFade(View *view, s32 shade, s32 speed);
s32 ViewFadeLeft(View *view);
void ViewRemove(View *view);

void OptionsWaitFade(void);
void OptionsRun(void);
void OptionsClose(void);
void OptionsTellOver(void);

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
    scene->sheet = LoadPacked(options_sheet_file, options_sheet_file_end, 0xBB8);
    scene->letters = LettersLoad(1);
    scene->timer = 0;
    scene->state = OPTIONS_CHOOSE;
    scene->row = ROW_COINS;
    for (i = 0; i < ROWS; i++) {
        scene->blink[i] = 0;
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
 *      glow rises for 16 frames and falls for 16.
 * Entry: nothing. Exit: nothing.
 */
void OptionsRun(void) {
    OptionsScene *scene;
    u8 done;
    u16 old;
    s32 i;

    scene = SceneMemory();
    done = FALSE;
    switch (scene->state) {
    case OPTIONS_CHOOSE:
        old = scene->row;
        if (pads_pressed[0] & PRESSED_UP) {
            if (scene->row != ROW_COINS) {
                scene->row--;
            }
        } else if (pads_pressed[0] & PRESSED_DOWN) {
            if (scene->row != ROW_EXIT) {
                scene->row++;
            }
        }
        if (old != scene->row) {
            scene->blink[scene->row] = 0;
            SoundOnceFullLowEcho(SOUND_MOVE);
            break;
        }
        if ((pads_pressed[0] & PRESSED_A_OR_START) && scene->row == ROW_EXIT) {
            SoundOnceFullLowEcho(SOUND_ACCEPT);
            scene->state = OPTIONS_LEAVE;
        } else if (pads_pressed[0] & PRESSED_SIDEWAYS) {
            if (scene->row != ROW_EXIT) {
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
            if (i == scene->row) {
                scene->blink[i]++;
                if (scene->blink[scene->row] < 17) {
                    scene->glow[i] += 14;
                } else {
                    scene->glow[i] -= 14;
                }
                if (scene->blink[scene->row] == 32) {
                    scene->blink[i] = 0;
                    scene->glow[i] = 0;
                }
            } else {
                scene->blink[i] = 0;
                scene->glow[i] = 0;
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
