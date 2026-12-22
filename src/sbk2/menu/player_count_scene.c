/* How many play: a number from one to the count of pads that are plugged in. What
 * stands on the screen is drawn by an overlay's tasks. */
#include "sbk2.h"

enum { BUTTON_A = 0x8000, BUTTON_B = 0x4000 };
#define PRESS_RIGHT 0x40100 /* the pad or the stick */
#define PRESS_LEFT 0x80200

enum { SOUND_MOVE = 0x2B, SOUND_ACCEPT = 0x2C, SOUND_DECIDE = 0x2D, SOUND_BACK = 0x2E };

enum { COUNT_CHOOSE = 0, COUNT_CHOSEN = 1, COUNT_CONFIRM = 2, COUNT_ASK_BACK = 10 };
enum { LEAVE_ON = 1, LEAVE_BACK = 99 };

typedef struct View { u8 pad000[0x1D8]; } View;

typedef struct CountScene {
    /* 0x000 */ View view;
    /* 0x1D8 */ void *files[2];
    /* 0x1E0 */ u16 timer;
    /* 0x1E2 */ u16 count;   /* one less than the players */
    /* 0x1E4 */ u8 pads;
    /* 0x1E5 */ u8 leaving;
    /* 0x1E6 */ u8 state;
    /* 0x1E7 */ u8 pad1E7;
} CountScene; /* 0x1E8 */

typedef struct Game {
    /* 0x00 */ s32 money;
    /* 0x04 */ u8 pad04[4];
    /* 0x08 */ u8 players;
    /* 0x09 */ u8 riders[4];
} Game;

typedef struct FigureTask {
    /* 0x00 */ u8 pad00[0x2B];
    /* 0x2B */ u8 which;
} FigureTask;

extern u8 default_riders_of_players[];
extern u8 pads_present;    /* the pads that are plugged in, a bit for each */
extern Game *session;
extern u32 pads_pressed[]; /* the buttons pressed in this frame, by pad */
extern u8 player_count_overlay_rom[], player_count_overlay_rom_end[], window_marks_sheet[], window_marks_sheet_end[], player_count_pictures_file[], player_count_pictures_file_end[];
extern u8 player_count_code[], count_number_frames[], player_count_data_end[], player_count_bss[];

void MenuViewFullScreen();
void RomLoadOverlay(void *rom, void *rom_end, void *start, void *text, void *text_end, void *data, void *data_end, void *bss, void *bss_end);
void SongFadeOut();
void ChannelPlayFullLowEcho();
void SoundOnceFullLowEcho();
void SceneEnd();
void SceneSetResult();
void SceneSetStep();
void SceneMakeTasks();
void *TaskStart();
void TaskEndAll(void);
void ViewFade();
s32 ViewFadeLeft();
void ViewRemove();
void CountNumberStart();
void CountCornersStart();
void CountLineStart();
void CountSignStart();
void CountAskedSignStart();
void player_count_code_end();
void player_count_bss_end();
void PlayerCountFiguresEnter(void);
void PlayerCountChoose(void);
void PlayerCountClose(void);
void PlayerCountReturnOn(void);
void PlayerCountReturnBack(void);

/*
 * @routine 80022130 PlayerCountInit
 * WHAT IT DOES: Opens the question how many players there are.
 * HOW: Copies the overlay in that draws it, counts the pads and proposes the number of the last time, as far as there are pads for it.
 * Entry: nothing. Exit: nothing.
 */
void PlayerCountInit(void) {
    CountScene *scene;
    s32 i;

    scene = SceneGetMemory(sizeof(CountScene));
    RomLoadOverlay(player_count_overlay_rom, player_count_overlay_rom_end, CountNumberStart, player_count_code, player_count_code_end, count_number_frames, player_count_data_end, player_count_bss, player_count_bss_end);
    SceneMakeTasks(20, 0, 0, 0, 0, 0, 0, 0);
    scene->timer = 0;
    scene->leaving = 0;
    scene->pads = 0;
    scene->state = COUNT_CHOOSE;
    for (i = 0; i < 4; i++) {
        if ((pads_present >> i) & 1) {
            scene->pads++;
        }
    }
    if (session->players != 0) {
        scene->count = session->players - 1;
    } else {
        scene->count = 0;
    }
    if (scene->pads < scene->count + 1) {
        scene->count = scene->pads - 1;
    }
    MenuViewFullScreen(&scene->view, 8, 10, 1);
    ViewFade(&scene->view, 0xFF, 0);
    ViewFade(&scene->view, 0, 16);
    scene->files[0] = LoadPacked(player_count_pictures_file, player_count_pictures_file_end, 0xEEE8);
    scene->files[1] = LoadPacked(window_marks_sheet, window_marks_sheet_end, 0x1B48);
    TaskStart(CountCornersStart, 0, 0, 0x5A);
    TaskStart(CountAskedSignStart, 0, 0, 0x5A);
    SceneSetStep(PlayerCountFiguresEnter);
}

/*
 * @routine 80022304 PlayerCountFiguresEnter
 * WHAT IT DOES: Brings the four figures in while the picture fades in.
 * HOW: One after the other at every second step of the fade, then the rest of the tasks, and the player may choose.
 * Entry: nothing. Exit: nothing.
 */
void PlayerCountFiguresEnter(void) {
    CountScene *scene;
    FigureTask *task;
    s32 fade;

    scene = SceneMemory();
    fade = ViewFadeLeft(&scene->view);
    if (fade == 0) {
        scene->timer = 0;
        SceneSetStep(PlayerCountChoose);
        TaskStart(CountLineStart, 0, 0, 0x5A);
        TaskStart(CountSignStart, 0, 0, 0x5A);
    } else if (scene->timer < 4 && fade == 12 - scene->timer * 2) {
        task = TaskStart(CountNumberStart, 0, 0, 0x5A);
        task->which = scene->timer;
        scene->timer++;
    }
}

/*
 * @routine 800223CC PlayerCountChoose
 * WHAT IT DOES: Runs the choice of the number of players.
 * HOW: By state: the number, a short wait, and the question whether it is right. Going back is asked about too.
 * Entry: nothing. Exit: nothing.
 */
void PlayerCountChoose(void) {
    CountScene *scene;

    scene = SceneMemory();
    switch (scene->state) {
    case COUNT_CHOOSE:
        if (pads_pressed[0] & BUTTON_B) {
            SoundOnceFullLowEcho(SOUND_BACK);
            scene->state = COUNT_ASK_BACK;
        } else if ((pads_pressed[0] & PRESS_RIGHT) && scene->count < scene->pads - 1) {
            scene->count++;
            ChannelPlayFullLowEcho(SOUND_MOVE, 0);
        } else if ((pads_pressed[0] & PRESS_LEFT) && scene->count != 0) {
            scene->count--;
            ChannelPlayFullLowEcho(SOUND_MOVE, 0);
        } else if (pads_pressed[0] & BUTTON_A) {
            scene->state = COUNT_CHOSEN;
            scene->timer = 0;
            ChannelPlayFullLowEcho(SOUND_ACCEPT, 0);
        }
        break;
    case COUNT_CHOSEN:
        scene->timer++;
        if (scene->timer == 17) {
            scene->timer = 0;
            scene->state = COUNT_CONFIRM;
        }
        break;
    case COUNT_CONFIRM:
        if (pads_pressed[0] & BUTTON_B) {
            SoundOnceFullLowEcho(SOUND_BACK);
            scene->state = COUNT_CHOOSE;
        } else if (pads_pressed[0] & BUTTON_A) {
            scene->leaving = LEAVE_ON;
            ChannelPlayFullLowEcho(SOUND_DECIDE, 0);
        }
        break;
    case COUNT_ASK_BACK:
        if (pads_pressed[0] & BUTTON_B) {
            SoundOnceFullLowEcho(SOUND_BACK);
            scene->state = COUNT_CHOOSE;
        } else if (pads_pressed[0] & BUTTON_A) {
            scene->leaving = LEAVE_BACK;
        }
        break;
    }
    if (scene->leaving != 0) {
        SongFadeOut(10);
        if (scene->leaving == LEAVE_BACK) {
            ViewFade(&scene->view, 0xFF, 8);
        } else {
            ViewFade(&scene->view, 0xFF, 16);
        }
        SceneSetStep(PlayerCountClose);
    }
}

/*
 * @routine 800225C8 PlayerCountClose
 * WHAT IT DOES: Closes the scene once it is dark.
 * HOW: Ends its tasks at once, since their code is in an overlay, gives the files back and writes the number down.
 * Entry: nothing. Exit: nothing.
 */
void PlayerCountClose(void) {
    CountScene *scene;
    s32 i;

    scene = SceneMemory();
    if (ViewFadeLeft(&scene->view) == 0) {
        TaskEndAll();
        ViewRemove(&scene->view);
        scene->files[0] = BlockFree(scene->files[0]);
        scene->files[1] = BlockFree(scene->files[1]);
        if (scene->leaving == LEAVE_ON) {
            SceneEnd(PlayerCountReturnOn);
            session->players = scene->count + 1;
            for (i = 0; i < session->players; i++) {
                session->riders[i] = default_riders_of_players[i];
            }
        } else {
            SceneEnd(PlayerCountReturnBack);
        }
    }
}

/*
 * @routine 800226B0 PlayerCountReturnOn
 * WHAT IT DOES: Tells the scene before that the number is chosen.
 * HOW: Its result is 1.
 * Entry: nothing. Exit: nothing.
 */
void PlayerCountReturnOn(void) {
    SceneSetResult(1);
}

/*
 * @routine 800226CC PlayerCountReturnBack
 * WHAT IT DOES: Tells the scene before that the player went back.
 * HOW: Its result is 0xFF.
 * Entry: nothing. Exit: nothing.
 */
void PlayerCountReturnBack(void) {
    SceneSetResult(0xFF);
}
