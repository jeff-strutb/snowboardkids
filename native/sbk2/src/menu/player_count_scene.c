/* How many play: a number from one to the count of pads that are plugged in. What
 * stands on the screen is drawn by an overlay's tasks. */
#include "sbk2.h"
#include "menu.h"

enum { BUTTON_A = 0x8000, BUTTON_B = 0x4000 };
#define PRESS_RIGHT 0x40100 /* the pad or the stick */
#define PRESS_LEFT 0x80200

enum { SOUND_MOVE = 0x2B, SOUND_ACCEPT = 0x2C, SOUND_DECIDE = 0x2D, SOUND_BACK = 0x2E };

enum { COUNT_CHOOSE = 0, COUNT_CHOSEN = 1, COUNT_CONFIRM = 2, COUNT_ASK_BACK = 10 };
enum { LEAVE_ON = 1, LEAVE_BACK = 99 };

extern u8 default_riders_of_players[];
extern u8 pads_present;    /* the pads that are plugged in, a bit for each */
extern s32 pads_pressed[]; /* the buttons pressed since the last step, by pad */

/*
 * @routine 80022130 PlayerCountInit
 * WHAT IT DOES: Opens the question how many players there are.
 * HOW: Gets the overlay that draws it ready, counts the pads and proposes the number of the last time, as far as there are pads for it.
 * Entry: nothing. Exit: nothing.
 */
void PlayerCountInit(void) {
    CountScene *scene;
    s32 i;

    scene = SceneGetMemory(sizeof(CountScene));
    OverlayEnter(OVERLAY_PLAYER_COUNT);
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
    scene->files[0] = LoadPacked(FILE_PLAYER_COUNT_PICTURES);
    scene->files[1] = LoadPacked(FILE_WINDOW_MARKS);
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
    CountNumber *task;
    s32 fade;

    if (!TickWhole()) {
        return;
    }
    scene = SceneMemory();
    fade = ViewFadeLeft(&scene->view);
    if (fade == 0) {
        scene->timer = 0;
        SceneSetStep(PlayerCountChoose);
        TaskStart(CountLineStart, 0, 0, 0x5A);
        TaskStart(CountSignStart, 0, 0, 0x5A);
    } else if (scene->timer < 4 && fade == 12 - scene->timer * 2) {
        task = TaskStart(CountNumberStart, 0, 0, 0x5A);
        task->number = scene->timer;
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

    if (!TickWhole()) {
        return;
    }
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
 * HOW: Ends its tasks at once, gives the files back and writes the number down.
 * Entry: nothing. Exit: nothing.
 */
void PlayerCountClose(void) {
    CountScene *scene;
    s32 i;

    scene = SceneMemory();
    if (TickWhole() && ViewFadeLeft(&scene->view) == 0) {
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
