/* A cutscene's commands for the screen as a whole: showing the figures,
 * fading, flashing, waiting, the curtain. */
#include "sbk2.h"

/* A view: a part of the screen with its own list of things to draw. */
typedef struct View {
    /* 0x00 */ u8 pad00[0x16];
    /* 0x16 */ s16 number;
    /* 0x18 */ u8 pad18[0xC2];
    /* 0xDA */ u16 light;
} View;

/* A figure of a cutscene, animated and drawn from its parts. */
typedef struct Figure {
    /* 0x00 */ struct Part *parts;
    /* 0x04 */ u8 pad04[0xC];
    /* 0x10 */ View *view;
    /* 0x14 */ s16 pad14;
    /* 0x16 */ s16 pad16;
    /* 0x18 */ Xform m;
} Figure;

/* How an actor is being moved. */
typedef struct Mover {
    /* 0x00 */ s8 kind;
    /* 0x01 */ u8 pad01[3];
    /* 0x04 */ Xform m;
    /* 0x24 */ Vec3i at;
    /* 0x30 */ u8 pad30[0x5E];
    /* 0x8E */ s16 blend;
    /* 0x90 */ u8 pad90[0x18];
} Mover; /* 0xA8 */

/* An actor: what one track of the script plays on. The first part is the
 * memory of the command that is going on over several frames. */
typedef struct Actor {
    /* 0x00 */ s32 work[0x10];
    /* 0x40 */ s16 model;
    /* 0x42 */ u8 group;
    /* 0x43 */ u8 command;
    /* 0x44 */ u8 busy;
    /* 0x45 */ u8 pad45;
    /* 0x46 */ u8 pad46[2];
    /* 0x48 */ Figure *figure;
    /* 0x4C */ Mover mover;
} Actor; /* 0xF4 */

/* A text for SmallLettersDraw to draw. */
typedef struct Label {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ s16 color;
    /* 0x06 */ s16 pad06;
    /* 0x08 */ char *text;
} Label; /* 0x0C */

/* A running cutscene. */
typedef struct CutscenePlayer {
    /* 0x0000 */ View *view;
    /* 0x0004 */ void *unk4;
    /* 0x0008 */ void *unk8;
    /* 0x000C */ struct Camera *camera;
    /* 0x0010 */ u8 set[0x88];
    /* 0x0098 */ u16 frame;
    /* 0x009A */ u16 play_to;  /* the frame to come to in this update */
    /* 0x009C */ u16 length;
    /* 0x009E */ u8 pad9E[2];
    /* 0x00A0 */ char text[8];
    /* 0x00A8 */ Actor actors[16];
    /* 0x0FE8 */ Label label;
    /* 0x0FF4 */ s8 show_frame;
    /* 0x0FF5 */ s8 display;
    /* 0x0FF6 */ s8 padFF6;
    /* 0x0FF7 */ s8 waiting;
    /* 0x0FF8 */ u8 wipe[0x220];
    /* 0x1218 */ View *view2;
    /* 0x121C */ View *view3;
    /* 0x1220 */ s32 curtain;  /* how far it is open, 1.0 is all */
} CutscenePlayer;

#define PAD_A 0x8000

typedef struct SystemDisplay {
    /* 0x0 */ u8 on;
} SystemDisplay;

typedef struct FadeIn {
    /* 0x0 */ u8 unk0;
    /* 0x1 */ u8 frames;
    /* 0x2 */ s8 color;
} FadeIn;

typedef struct FadeOut {
    /* 0x0 */ u8 unk0;
    /* 0x1 */ u8 frames;
    /* 0x2 */ u8 color;
} FadeOut;

typedef struct FlashColor {
    u8 red, green, blue, pad;
} FlashColor;

typedef struct Flash {
    /* 0x0 */ s16 frames;
    /* 0x2 */ FlashColor first;
    /* 0x6 */ FlashColor second;
} Flash;

/* A flash that is going on. */
typedef struct FlashWork {
    /* 0x0 */ s16 frames;
    /* 0x2 */ FlashColor colors[2];
    /* 0xA */ u8 phase;  /* 0xFF for the first colour, 0 for the second */
} FlashWork;

typedef struct InterlaceMode {
    /* 0x0 */ s8 mode;
} InterlaceMode;

typedef struct WipeColor {
    /* 0x0 */ u8 red;
    /* 0x1 */ u8 green;
    /* 0x2 */ u8 blue;
} WipeColor;

typedef struct SystemWait {
    /* 0x0 */ s16 text;
} SystemWait;

/* The task that waits for the player. */
typedef struct WaitTask {
    /* 0x0 */ CutscenePlayer *player;
    /* 0x4 */ u8 pad4[0xA];
    /* 0xE */ s16 text;
} WaitTask;

typedef struct Curtain {
    /* 0x0 */ s32 percent;
    /* 0x4 */ u16 frames;
} Curtain;

/* A curtain that is moving. */
typedef struct CurtainWork {
    /* 0x0 */ s32 to;
    /* 0x4 */ s32 step;
    /* 0x8 */ u16 frames;
} CurtainWork;

typedef struct Filter {
    /* 0x0 */ u8 unk0;
    /* 0x1 */ u8 frames;
    /* 0x2 */ u8 unk2;
    /* 0x3 */ u8 alpha;
    /* 0x4 */ u8 red;
    /* 0x5 */ u8 green;
    /* 0x6 */ u8 blue;
} Filter;

extern u8 cutscene_fade_levels[];
extern s32 pads_held[4];

void IrisSetColor();
void NoteWindowOpen();
void PictureRateSet();
void ViewFade();
void ViewSetFadeColour();
void *TaskStart();
void TaskEnd();
void CutscenePlayerWait();
void CutsceneActorSetBusy(CutscenePlayer *player, s16 slot);
void CutsceneActorSetDone(CutscenePlayer *player, s16 slot);
void *CutsceneActorWork(CutscenePlayer *player, s16 slot);

/*
 * @routine 860B2260 CutsceneSysDispSetup
 * WHAT IT DOES: Readies a new SYS DISP event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneSysDispSetup(void) {
}
/*
 * @routine 860B2268 CutsceneSysDispEdit
 * WHAT IT DOES: Would let a cutscene's editor change a SYS DISP event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSysDispEdit(void) {
    return 0;
}
/*
 * @routine 860B2270 CutsceneSysDispStart
 * WHAT IT DOES: Sets the display switch of a cutscene.
 * HOW: The player hands it to the set and all figures each frame.
 * Entry: the event, the player. Exit: nothing.
 */
void CutsceneSysDispStart(SystemDisplay *event, CutscenePlayer *player) {
    player->display = event->on;
}

/*
 * @routine 860B227C CutsceneSysFadeInSetup
 * WHAT IT DOES: Readies a new SYS FADE IN event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneSysFadeInSetup(void) {
}
/*
 * @routine 860B2284 CutsceneSysFadeInEdit
 * WHAT IT DOES: Would let a cutscene's editor change a SYS FADE IN event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSysFadeInEdit(void) {
    return 0;
}
/*
 * @routine 860B228C CutsceneSysFadeInStart
 * WHAT IT DOES: Fades the picture in from black or white.
 * HOW: Sets the view's cover colour and lets it go to 0.
 * Entry: the event, the player. Exit: nothing.
 */
void CutsceneSysFadeInStart(FadeIn *event, CutscenePlayer *player) {
    ViewSetFadeColour(player->view, cutscene_fade_levels[event->color], cutscene_fade_levels[event->color], cutscene_fade_levels[event->color]);
    ViewFade(player->view, 0, event->frames);
}

/*
 * @routine 860B22E8 CutsceneSysFadeInLast
 * WHAT IT DOES: The fifth routine of the SYS FADE IN command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSysFadeInLast(void) {
    return 0;
}
/*
 * @routine 860B22F0 CutsceneSysFadeOutSetup
 * WHAT IT DOES: Readies a new SYS FADE OUT event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneSysFadeOutSetup(void) {
}
/*
 * @routine 860B22F8 CutsceneSysFadeOutEdit
 * WHAT IT DOES: Would let a cutscene's editor change a SYS FADE OUT event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSysFadeOutEdit(void) {
    return 0;
}
/*
 * @routine 860B2300 CutsceneSysFadeOutStart
 * WHAT IT DOES: Fades the picture out to black or white.
 * HOW: Sets the view's cover colour and lets it go to full.
 * Entry: the event, the player. Exit: nothing.
 */
void CutsceneSysFadeOutStart(FadeOut *event, CutscenePlayer *player) {
    ViewSetFadeColour(player->view, cutscene_fade_levels[event->color], cutscene_fade_levels[event->color], cutscene_fade_levels[event->color]);
    ViewFade(player->view, 0xFF, event->frames);
}

/*
 * @routine 860B235C CutsceneSysFadeOutLast
 * WHAT IT DOES: The fifth routine of the SYS FADE OUT command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSysFadeOutLast(void) {
    return 0;
}
/*
 * @routine 860B2364 CutsceneSysFlashSetup
 * WHAT IT DOES: Readies a new SYS FLASH event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneSysFlashSetup(void) {
}
/*
 * @routine 860B236C CutsceneSysFlashEdit
 * WHAT IT DOES: Would let a cutscene's editor change a SYS FLASH event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSysFlashEdit(void) {
    return 0;
}
/*
 * @routine 860B2374 CutsceneSysFlashStart
 * WHAT IT DOES: Starts a flash of two colours in turn.
 * HOW: Copies the settings and marks the track busy.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneSysFlashStart(Flash *event, CutscenePlayer *player, s8 slot) {
    FlashWork *work;

    work = CutsceneActorWork(player, slot);
    work->frames = event->frames;
    work->phase = 0xFF;
    work->colors[0] = event->first;
    work->colors[1] = event->second;
    CutsceneActorSetBusy(player, slot);
}

/*
 * @routine 860B2404 CutsceneSysFlashStep
 * WHAT IT DOES: Goes on with a flash.
 * HOW: Covers the picture with one colour and changes to the other for the next frame. When the second is black the cover is left off in its frames.
 * Entry: the player, the track. Exit: nothing.
 */
void CutsceneSysFlashStep(CutscenePlayer *player, s8 slot) {
    FlashWork *work;
    u8 alpha = 0xFF;

    work = CutsceneActorWork(player, slot);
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
s32 CutsceneSysFlashLast(void) {
    return 0;
}
/*
 * @routine 860B24E8 CutsceneSysIntmodeSetup
 * WHAT IT DOES: Readies a new SYS INTMODE event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneSysIntmodeSetup(void) {
}
/*
 * @routine 860B24F0 CutsceneSysIntmodeEdit
 * WHAT IT DOES: Would let a cutscene's editor change a SYS INTMODE event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSysIntmodeEdit(void) {
    return 0;
}
/*
 * @routine 860B24F8 CutsceneSysIntmodeStart
 * WHAT IT DOES: Sets a mode of the picture through PictureRateSet.
 * HOW: Hands the setting on.
 * Entry: the event. Exit: nothing.
 */
void CutsceneSysIntmodeStart(InterlaceMode *event) {
    PictureRateSet(event->mode);
}

/*
 * @routine 860B2514 CutsceneSysWipeColorSetup
 * WHAT IT DOES: Readies a new SYS WIPE COLOR event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneSysWipeColorSetup(void) {
}
/*
 * @routine 860B251C CutsceneSysWipeColorEdit
 * WHAT IT DOES: Would let a cutscene's editor change a SYS WIPE COLOR event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSysWipeColorEdit(void) {
    return 0;
}
/*
 * @routine 860B2524 CutsceneSysWipeColorStart
 * WHAT IT DOES: Sets the colour of the wipe.
 * HOW: Hands it on.
 * Entry: the event, the player. Exit: nothing.
 */
void CutsceneSysWipeColorStart(WipeColor *event, CutscenePlayer *player) {
    IrisSetColor(player->wipe, event->red, event->green, event->blue);
}

/*
 * @routine 860B2550 CutsceneWaitForA
 * WHAT IT DOES: A task: lets the cutscene go on when A is held, and ends itself. Nothing is known to reach it.
 * HOW: Clears the player's mark for waiting.
 * Entry: the task's work. Exit: nothing.
 */
void CutsceneWaitForA(WaitTask *task) {
    CutscenePlayer *player;

    player = task->player;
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
void CutsceneSysWaitSetup(void) {
}
/*
 * @routine 860B2598 CutsceneSysWaitEdit
 * WHAT IT DOES: Would let a cutscene's editor change a SYS WAIT event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSysWaitEdit(void) {
    return 0;
}
/*
 * @routine 860B25A0 CutsceneSysWaitStart
 * WHAT IT DOES: Stops a cutscene until a task lets it go on.
 * HOW: Makes the task and marks the player as waiting.
 * Entry: the event, the player. Exit: nothing.
 */
void CutsceneSysWaitStart(SystemWait *event, CutscenePlayer *player) {
    WaitTask *task;

    task = TaskStart(NoteWindowOpen, 1, 0, 0x64);
    if (task != NULL) {
        CutscenePlayerWait(player);
        task->player = player;
        task->text = event->text;
    }
}

/*
 * @routine 860B260C CutsceneSysCurtainSetup
 * WHAT IT DOES: Readies a new SYS CURTAIN event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneSysCurtainSetup(void) {
}
/*
 * @routine 860B2614 CutsceneSysCurtainEdit
 * WHAT IT DOES: Would let a cutscene's editor change a SYS CURTAIN event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSysCurtainEdit(void) {
    return 0;
}
/*
 * @routine 860B261C CutsceneSysCurtainStart
 * WHAT IT DOES: Starts to open or close the curtain: the black above and below the picture.
 * HOW: Sets it at once when there are no frames for it or nothing to do, else works out the step and marks the track busy.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneSysCurtainStart(Curtain *event, CutscenePlayer *player, s8 slot) {
    CurtainWork *work;

    work = CutsceneActorWork(player, slot);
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
 * HOW: Steps it and ends when it is past its place.
 * Entry: the player, the track. Exit: nothing.
 */
void CutsceneSysCurtainStep(CutscenePlayer *player, s8 slot) {
    CurtainWork *work;

    work = CutsceneActorWork(player, slot);
    player->curtain += work->step;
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
s32 CutsceneSysCurtainLast(void) {
    return 0;
}
/*
 * @routine 860B278C CutsceneSysFilterSetup
 * WHAT IT DOES: Readies a new SYS FILTER event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneSysFilterSetup(void) {
}
/*
 * @routine 860B2794 CutsceneSysFilterEdit
 * WHAT IT DOES: Would let a cutscene's editor change a SYS FILTER event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSysFilterEdit(void) {
    return 0;
}
/*
 * @routine 860B279C CutsceneSysFilterStart
 * WHAT IT DOES: Covers the picture with a colour, thin or thick.
 * HOW: Sets the view's cover colour and lets its alpha go to the one wanted.
 * Entry: the event, the player. Exit: nothing.
 */
void CutsceneSysFilterStart(Filter *event, CutscenePlayer *player) {
    ViewSetFadeColour(player->view, event->red, event->green, event->blue);
    ViewFade(player->view, event->alpha, event->frames);
}

/*
 * @routine 860B27EC CutsceneSysFilterLast
 * WHAT IT DOES: The fifth routine of the SYS FILTER command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSysFilterLast(void) {
    return 0;
}
