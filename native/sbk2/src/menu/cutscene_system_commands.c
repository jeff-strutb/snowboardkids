/* A cutscene's commands for the screen as a whole: showing the figures,
 * fading, flashing, waiting, the curtain. */
#include "sbk2.h"
#include "cutscene.h"

#define PAD_A 0x8000

extern const u8 cutscene_fade_levels[];     /* black and white, by the number a script gives */
extern s32 pads_held[4];

/*
 * @routine 860B2260 CutsceneSysDispSetup
 * WHAT IT DOES: Readies a new SYS DISP event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneSysDispSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B2268 CutsceneSysDispEdit
 * WHAT IT DOES: Would let a cutscene's editor change a SYS DISP event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSysDispEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B2270 CutsceneSysDispStart
 * WHAT IT DOES: Sets the display switch of a cutscene.
 * HOW: The player hands it to the set and all figures each step.
 * Entry: the event, the player. Exit: nothing.
 */
void CutsceneSysDispStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    SystemDisplay *event = &data->display;

    player->display = event->on;
}

/*
 * @routine 860B227C CutsceneSysFadeInSetup
 * WHAT IT DOES: Readies a new SYS FADE IN event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneSysFadeInSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B2284 CutsceneSysFadeInEdit
 * WHAT IT DOES: Would let a cutscene's editor change a SYS FADE IN event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSysFadeInEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B228C CutsceneSysFadeInStart
 * WHAT IT DOES: Fades the picture in from black or white.
 * HOW: Sets the view's cover colour and lets it go to 0.
 * Entry: the event, the player. Exit: nothing.
 */
void CutsceneSysFadeInStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    FadeIn *event = &data->fade_in;
    u8 level;

    level = cutscene_fade_levels[event->color];
    ViewSetFadeColour(player->view, level, level, level);
    ViewFade(player->view, 0, event->frames);
}

/*
 * @routine 860B22E8 CutsceneSysFadeInLast
 * WHAT IT DOES: The fifth routine of the SYS FADE IN command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s16 CutsceneSysFadeInLast(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    return 0;
}

/*
 * @routine 860B22F0 CutsceneSysFadeOutSetup
 * WHAT IT DOES: Readies a new SYS FADE OUT event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneSysFadeOutSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B22F8 CutsceneSysFadeOutEdit
 * WHAT IT DOES: Would let a cutscene's editor change a SYS FADE OUT event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSysFadeOutEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B2300 CutsceneSysFadeOutStart
 * WHAT IT DOES: Fades the picture out to black or white.
 * HOW: Sets the view's cover colour and lets it go to full.
 * Entry: the event, the player. Exit: nothing.
 */
void CutsceneSysFadeOutStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    FadeOut *event = &data->fade_out;
    u8 level;

    level = cutscene_fade_levels[event->color];
    ViewSetFadeColour(player->view, level, level, level);
    ViewFade(player->view, 0xFF, event->frames);
}

/*
 * @routine 860B235C CutsceneSysFadeOutLast
 * WHAT IT DOES: The fifth routine of the SYS FADE OUT command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s16 CutsceneSysFadeOutLast(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    return 0;
}

/*
 * @routine 860B2364 CutsceneSysFlashSetup
 * WHAT IT DOES: Readies a new SYS FLASH event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneSysFlashSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B236C CutsceneSysFlashEdit
 * WHAT IT DOES: Would let a cutscene's editor change a SYS FLASH event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSysFlashEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B2374 CutsceneSysFlashStart
 * WHAT IT DOES: Starts a flash of two colours in turn.
 * HOW: Copies the settings and marks the track busy.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneSysFlashStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    Flash *event = &data->flash;
    FlashWork *work;

    work = &CutsceneActorWork(player, slot)->work.flash;
    work->frames = event->frames;
    work->phase = 0xFF;
    work->colors[0] = event->first;
    work->colors[1] = event->second;
    CutsceneActorSetBusy(player, slot);
}

/*
 * @routine 860B2404 CutsceneSysFlashStep
 * WHAT IT DOES: Goes on with a flash.
 * HOW: In each whole step it covers the picture with one colour and changes to the other for the next. When the second is black the cover is left off in its steps.
 * Entry: the player, the track. Exit: nothing.
 */
void CutsceneSysFlashStep(CutscenePlayer *player, s8 slot) {
    FlashWork *work;
    u8 alpha = 0xFF;

    if (!TickWhole()) {
        return;
    }
    work = &CutsceneActorWork(player, slot)->work.flash;
    if (work->frames > 0) {
        ViewSetFadeColour(player->view, work->colors[work->phase & 1].red, work->colors[work->phase & 1].green, work->colors[work->phase & 1].blue);
        if (work->phase != 0) {
            work->phase = 0;
            if (work->colors[1].red == 0 && work->colors[1].green == 0 && work->colors[1].blue == 0) {
                alpha = 0;
            }
        } else {
            work->phase = 0xFF;
        }
        ViewFade(player->view, alpha, 0);
        work->frames--;
    } else {
        ViewFade(player->view, 0, 0);
        CutsceneActorSetDone(player, slot);
    }
}

/*
 * @routine 860B24E0 CutsceneSysFlashLast
 * WHAT IT DOES: The fifth routine of the SYS FLASH command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s16 CutsceneSysFlashLast(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    return 0;
}

/*
 * @routine 860B24E8 CutsceneSysIntmodeSetup
 * WHAT IT DOES: Readies a new SYS INTMODE event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneSysIntmodeSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B24F0 CutsceneSysIntmodeEdit
 * WHAT IT DOES: Would let a cutscene's editor change a SYS INTMODE event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSysIntmodeEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B24F8 CutsceneSysIntmodeStart
 * WHAT IT DOES: Would set how many pictures the console leaves out.
 * HOW: Empty: here every retrace of the window has its own picture.
 * Entry: the event. Exit: nothing.
 */
void CutsceneSysIntmodeStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B2514 CutsceneSysWipeColorSetup
 * WHAT IT DOES: Readies a new SYS WIPE COLOR event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneSysWipeColorSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B251C CutsceneSysWipeColorEdit
 * WHAT IT DOES: Would let a cutscene's editor change a SYS WIPE COLOR event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSysWipeColorEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B2524 CutsceneSysWipeColorStart
 * WHAT IT DOES: Sets the colour of the wipe.
 * HOW: Hands it on.
 * Entry: the event, the player. Exit: nothing.
 */
void CutsceneSysWipeColorStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    WipeColor *event = &data->wipe_color;

    IrisSetColor(&player->wipe, event->red, event->green, event->blue);
}

/*
 * @routine 860B2550 CutsceneWaitForA
 * WHAT IT DOES: A task: lets the cutscene go on when A is held, and ends itself. Nothing is known to reach it.
 * HOW: Clears the player's mark for waiting.
 * Entry: the task's work. Exit: nothing.
 */
void CutsceneWaitForA(NoteWindow *task) {
    CutscenePlayer *player;

    player = task->scene;
    if (player->waiting && (pads_held[0] & PAD_A)) {
        player->waiting = 0;
        TaskEnd();
    }
}

/*
 * @routine 860B2590 CutsceneSysWaitSetup
 * WHAT IT DOES: Readies a new SYS WAIT event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneSysWaitSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B2598 CutsceneSysWaitEdit
 * WHAT IT DOES: Would let a cutscene's editor change a SYS WAIT event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSysWaitEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B25A0 CutsceneSysWaitStart
 * WHAT IT DOES: Stops a cutscene until a task lets it go on.
 * HOW: Makes the task and marks the player as waiting.
 * Entry: the event, the player. Exit: nothing.
 */
void CutsceneSysWaitStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    SystemWait *event = &data->system_wait;
    NoteWindow *task;

    task = TaskStart(NoteWindowOpen, 1, 0, 0x64);
    if (task != NULL) {
        CutscenePlayerWait(player);
        task->scene = player;
        task->group = event->text;
    }
}

/*
 * @routine 860B260C CutsceneSysCurtainSetup
 * WHAT IT DOES: Readies a new SYS CURTAIN event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneSysCurtainSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B2614 CutsceneSysCurtainEdit
 * WHAT IT DOES: Would let a cutscene's editor change a SYS CURTAIN event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSysCurtainEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B261C CutsceneSysCurtainStart
 * WHAT IT DOES: Starts to open or close the curtain: the black above and below the picture.
 * HOW: Sets it at once when there are no frames for it or nothing to do, else works out the step and marks the track busy.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneSysCurtainStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    Curtain *event = &data->curtain;
    CurtainWork *work;

    work = &CutsceneActorWork(player, slot)->work.curtain;
    work->to = (event->percent << 16) / 100;
    if (event->frames != 0) {
        work->step = (work->to - player->curtain) / event->frames;
        work->frames = event->frames;
        if (work->step != 0) {
            CutsceneActorSetBusy(player, slot);
        } else {
            player->curtain = work->to;
        }
    } else {
        player->curtain = work->to;
    }
}

/*
 * @routine 860B2700 CutsceneSysCurtainStep
 * WHAT IT DOES: Goes on with the curtain.
 * HOW: Moves it in every tick and ends when it is past its place.
 * Entry: the player, the track. Exit: nothing.
 */
void CutsceneSysCurtainStep(CutscenePlayer *player, s8 slot) {
    CurtainWork *work;

    work = &CutsceneActorWork(player, slot)->work.curtain;
    player->curtain += TickPart(work->step);
    if (work->step > 0) {
        if (work->to < player->curtain) {
            player->curtain = work->to;
            CutsceneActorSetDone(player, slot);
        }
    } else {
        if (player->curtain < work->to) {
            player->curtain = work->to;
            CutsceneActorSetDone(player, slot);
        }
    }
}

/*
 * @routine 860B2784 CutsceneSysCurtainLast
 * WHAT IT DOES: The fifth routine of the SYS CURTAIN command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s16 CutsceneSysCurtainLast(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    return 0;
}

/*
 * @routine 860B278C CutsceneSysFilterSetup
 * WHAT IT DOES: Readies a new SYS FILTER event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneSysFilterSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B2794 CutsceneSysFilterEdit
 * WHAT IT DOES: Would let a cutscene's editor change a SYS FILTER event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSysFilterEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B279C CutsceneSysFilterStart
 * WHAT IT DOES: Covers the picture with a colour, thin or thick.
 * HOW: Sets the view's cover colour and lets its alpha go to the one wanted.
 * Entry: the event, the player. Exit: nothing.
 */
void CutsceneSysFilterStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    Filter *event = &data->filter;

    ViewSetFadeColour(player->view, event->red, event->green, event->blue);
    ViewFade(player->view, event->alpha, event->frames);
}

/*
 * @routine 860B27EC CutsceneSysFilterLast
 * WHAT IT DOES: The fifth routine of the SYS FILTER command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s16 CutsceneSysFilterLast(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    return 0;
}
