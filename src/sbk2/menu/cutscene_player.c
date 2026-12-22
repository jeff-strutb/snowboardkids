/* The player of cutscenes. A cutscene is a script of 16 tracks, each with an
 * actor. Every frame the player starts the events that are due, goes on with
 * the ones that take longer, and moves the actors and the camera. */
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
    /* 0x14 */ s16 last_motion;
    /* 0x16 */ s16 motion;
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
    /* 0x45 */ u8 cleared_at_start;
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

#define NO_EVENT 0xFFFF
#define EVENT_DATA 0x38

/* An event: a command on a track at a frame, with its settings. */
typedef struct Event {
    /* 0x00 */ u8 data[EVENT_DATA];
    /* 0x38 */ u16 next;
    /* 0x3A */ u16 prev;
    /* 0x3C */ u16 frame;
    /* 0x3E */ u8 group;
    /* 0x3F */ u8 command;
} Event; /* 0x40 */

/* A track: what one actor does, a list of events in order of time. */
typedef struct Track {
    /* 0x00 */ u16 first;
    /* 0x02 */ u16 pad02;
    /* 0x04 */ s16 model;
    /* 0x06 */ s8 unk6;
    /* 0x07 */ s8 unk7;
    /* 0x08 */ s8 unk8;
    /* 0x09 */ s8 unk9;
} Track; /* 0x0A */

#define TRACKS 16
#define PAD_A 0x8000
#define CURTAIN_OPEN 0x10000
#define GROUP_SOUND 4
#define GROUP_EFFECT 5
#define GROUP_SYSTEM2 8
#define SYSTEM2_WAIT 1

extern Xform identity_matrix;  /* no turn, no place */
extern s32 pads_held[4];

s32 sprintf(char *to, const char *format, ...);
void PlaceShow();
s32 PlaceOpen();
void PlaceClose();
void ActorUseFlatShadow();
void ActorSetPlace();
void ActorSetVisible();
void ActorSetShown();
void ActorShowHeld();
void ActorSetFace();
s32 ActorKindUsesRider();
void ActorStopMotion();
Figure *ActorMakePlain();
Figure *ActorMake();
Figure *ActorFree();
void ActorPlay();
void ActorStep();
void ActorStepShare();
void ActorDraw();
void PictureRowsMake();
void IrisTurnOff();
void IrisOpen();
void IrisClose();
void SmallLettersDraw();
void ViewSetPlace();
void DrawAdd(u16 view, s32 order, void (*draw)(), void *what);
s32 CutsceneEventStart(Event *event, CutscenePlayer *player, s8 slot);
s32 CutsceneActorStep(CutscenePlayer *player, s8 slot);
u8 CutsceneScriptTracks(void);
s16 CutsceneScriptSet(void);
Track *CutsceneTrackFind(s32 slot);
s16 CutsceneScriptLength(void);
u16 CutsceneTrackEventAt(u8 track, u16 frame);
Event *CutsceneEventFind(u16 event);
void CutsceneCameraLock();
struct Camera *CutsceneCameraMake();
void CutsceneCameraFree();
void CutsceneCameraApply();
s16 CutsceneCameraUpdate();
void ActorMotionClear();
void ActorShapeMake();
void ActorGrowX();
void ActorGrowY();
void ActorGrowZ();
void ActorMotionRun();

/*
 * @routine 860B29F0 CutscenePlayerWait
 * WHAT IT DOES: Stops a cutscene's time until something lets it go on.
 * HOW: Sets the mark for waiting.
 * Entry: the player. Exit: nothing.
 */
void CutscenePlayerWait(CutscenePlayer *player) {
    player->waiting = 1;
}

/*
 * @routine 860B29FC CutscenePlayerGoOnWithA
 * WHAT IT DOES: Lets a waiting cutscene go on when A is held. Nothing is known to reach it.
 * HOW: Clears the mark for waiting.
 * Entry: the player. Exit: nothing.
 */
void CutscenePlayerGoOnWithA(CutscenePlayer *player) {
    if (player->waiting && (pads_held[0] & PAD_A)) {
        player->waiting = 0;
    }
}

/*
 * @routine 860B2A24 CutsceneActorSetBusy
 * WHAT IT DOES: Marks a track as busy: its command's step is called every frame.
 * HOW: Sets the mark of its actor.
 * Entry: the player, the track. Exit: nothing.
 */
void CutsceneActorSetBusy(CutscenePlayer *player, s16 slot) {
    player->actors[slot].busy = 1;
}

/*
 * @routine 860B2A50 CutsceneActorSetDone
 * WHAT IT DOES: Marks a track's command as done.
 * HOW: Clears the mark of its actor.
 * Entry: the player, the track. Exit: nothing.
 */
void CutsceneActorSetDone(CutscenePlayer *player, s16 slot) {
    player->actors[slot].busy = 0;
}

/*
 * @routine 860B2A78 CutsceneActorWork
 * WHAT IT DOES: Finds the memory a track's command may use while it goes on.
 * HOW: It is the first part of the track's actor.
 * Entry: the player, the track. Exit: the memory.
 */
Actor *CutsceneActorWork(CutscenePlayer *player, s16 slot) {
    return &player->actors[slot];
}

/*
 * @routine 860B2AA0 CutscenePlayerInit
 * WHAT IT DOES: Makes what a cutscene needs: the set, a figure for each track that has one, the camera, the wipe.
 * HOW: Which set and figures is in the script. A model that ActorKindUsesRider names gets four more settings from its track.
 * Entry: the player, its view, two more views. Exit: nothing.
 */
void CutscenePlayerInit(CutscenePlayer *player, View *view, View *view2, View *view3) {
    s32 has_set;
    s32 i;
    Track *track;

    has_set = PlaceOpen(player->set, CutsceneScriptSet(), view);
    PlaceShow(player->set, 0);
    for (i = 0; i < CutsceneScriptTracks(); i++) {
        track = CutsceneTrackFind(i);
        player->actors[i].model = track->model;
        if (track->model != -1) {
            if (ActorKindUsesRider(track->model)) {
                player->actors[i].figure = ActorMake(track->model, view, track->unk6, track->unk7, track->unk8, track->unk9);
            } else {
                player->actors[i].figure = ActorMakePlain(track->model, view);
            }
            if (has_set) {
                ActorUseFlatShadow(player->actors[i].figure);
            }
        } else {
            player->actors[i].figure = NULL;
        }
        ActorMotionClear(&player->actors[i].mover);
    }
    player->camera = CutsceneCameraMake(view->light);
    if (has_set) {
        PictureRowsMake(player, 0, 0x8000, 1, 0x10000);
        CutsceneCameraLock(player->camera, 1);
    }
    IrisOpen(player->wipe, 2, 0xC, view->light, 0, 2, 0);
    IrisTurnOff(player->wipe);
    player->view2 = view2;
    player->view3 = view3;
    player->curtain = CURTAIN_OPEN;
}

/*
 * @routine 860B2C78 CutscenePlayerFree
 * WHAT IT DOES: Gives back what a cutscene needed.
 * HOW: The wipe, the camera, the figures, the set.
 * Entry: the player. Exit: nothing.
 */
void CutscenePlayerFree(CutscenePlayer *player) {
    s32 i;

    IrisClose(player->wipe);
    CutsceneCameraFree(player->camera);
    for (i = 0; i < CutsceneScriptTracks(); i++) {
        if (player->actors[i].figure != NULL) {
            player->actors[i].figure = ActorFree(player->actors[i].figure);
        }
    }
    PlaceClose(player->set);
}

/*
 * @routine 860B2D04 CutsceneFiguresDisplayOff
 * WHAT IT DOES: Clears the display switch of all figures.
 * HOW: Goes through the tracks that have one.
 * Entry: the player. Exit: nothing.
 */
void CutsceneFiguresDisplayOff(CutscenePlayer *player) {
    s32 i;

    for (i = 0; i < CutsceneScriptTracks(); i++) {
        if (player->actors[i].figure != NULL) {
            ActorSetVisible(player->actors[i].figure, 0);
        }
    }
}

/*
 * @routine 860B2D68 CutsceneFiguresDisplayOn
 * WHAT IT DOES: Sets the display switch of all figures.
 * HOW: Goes through the tracks that have one.
 * Entry: the player. Exit: nothing.
 */
void CutsceneFiguresDisplayOn(CutscenePlayer *player) {
    s32 i;

    for (i = 0; i < CutsceneScriptTracks(); i++) {
        if (player->actors[i].figure != NULL) {
            ActorSetVisible(player->actors[i].figure, 1);
        }
    }
}

/*
 * @routine 860B2DCC CutsceneFiguresReset
 * WHAT IT DOES: Puts all figures in the middle of the scene with their first motion. Nothing is known to reach it.
 * HOW: Gives each the matrix without turn or place, and motion 0.
 * Entry: the player. Exit: nothing.
 */
void CutsceneFiguresReset(CutscenePlayer *player) {
    s32 i;

    for (i = 0; i < CutsceneScriptTracks(); i++) {
        CutsceneTrackFind(i);
        if (player->actors[i].figure != NULL) {
            ActorSetPlace(player->actors[i].figure, &identity_matrix);
            ActorPlay(player->actors[i].figure, 0);
        }
    }
}

/*
 * @routine 860B2E48 CutsceneFiguresPlace
 * WHAT IT DOES: Gives all figures their full size and puts them where their movers are.
 * HOW: Sets each mover to size 1.0 at once and builds its matrix.
 * Entry: the player. Exit: nothing.
 */
void CutsceneFiguresPlace(CutscenePlayer *player) {
    s32 i;
    Figure *figure;
    Actor *actor;
    Mover *mover;

    for (i = 0; i < CutsceneScriptTracks(); i++) {
        CutsceneTrackFind(i);
        figure = player->actors[i].figure;
        if (figure != NULL) {
            actor = &player->actors[i];
            mover = &actor->mover;
            ActorGrowX(mover, 0x10000, 0);
            ActorGrowY(mover, 0x10000, 0);
            ActorGrowZ(mover, 0x10000, 0);
            ActorShapeMake(mover);
            ActorSetPlace(figure, &actor->mover.m);
        }
    }
}

/*
 * @routine 860B2F2C CutscenePlayerStart
 * WHAT IT DOES: Sets the player to the start of a cutscene.
 * HOW: Clears the time and every actor's command, puts the figures in their first state and readies the text that shows the frame.
 * Entry: the player, the view, two things only kept, the frame to come to first, whether to show the frame's number. Exit: nothing.
 */
void CutscenePlayerStart(CutscenePlayer *player, View *view, void *unk4, void *unk8, u16 play_to, s8 show_frame) {
    s32 i;

    player->view = view;
    player->unk4 = unk4;
    player->unk8 = unk8;
    player->frame = 0;
    player->play_to = play_to;
    player->length = CutsceneScriptLength();
    for (i = 0; i < TRACKS; i++) {
        player->actors[i].model = CutsceneTrackFind(i)->model;
        player->actors[i].group = 0xFF;
        player->actors[i].command = 0xFF;
        player->actors[i].busy = 0;
        player->actors[i].cleared_at_start = 0;
        if (player->actors[i].figure != NULL) {
            player->actors[i].figure->last_motion = -1;
            player->actors[i].figure->motion = -1;
            ActorSetShown(player->actors[i].figure, 1);
            ActorShowHeld(player->actors[i].figure, 0);
            ActorSetFace(player->actors[i].figure, -1);
            ActorStopMotion(player->actors[i].figure);
        }
    }
    player->label.x = -0x90;
    player->label.y = 0x68;
    player->label.color = 0;
    player->label.text = player->text;
    player->show_frame = show_frame;
    player->display = 0;
    player->waiting = 0;
    CutsceneFiguresDisplayOn(player);
    CutsceneFiguresPlace(player);
    IrisTurnOff(player->wipe);
}

/*
 * @routine 860B305C CutscenePlayerUpdate
 * WHAT IT DOES: Runs a cutscene for one frame.
 * HOW: Plays the script up to the frame it should be at, then moves the figures, the set, the camera and the curtain. When it has to catch up, sounds, effects and waits of the frames gone by are left out. While something waits, the time stands still.
 * Entry: the player. Exit: 1 while the cutscene goes on, 0 at its end.
 */
s32 CutscenePlayerUpdate(CutscenePlayer *player) {
    s32 i;
    s32 start;
    u16 number;
    s16 top;
    s16 bottom;
    Event *event;
    Figure *figure;
    Mover *mover;

    if (player->show_frame) {
        sprintf(player->text, "%5d", player->frame);
        DrawAdd(player->view->number, 6, SmallLettersDraw, &player->label);
    }
    while (player->frame <= player->play_to && player->waiting == 0) {
        for (i = 0; i < CutsceneScriptTracks(); i++) {
            figure = player->actors[i].figure;
            mover = &player->actors[i].mover;
            number = CutsceneTrackEventAt(i, player->frame);
            if (number != NO_EVENT) {
                event = CutsceneEventFind(number);
                start = 1;
                if (player->frame < player->play_to) {
                    if (event->group == GROUP_SOUND || event->group == GROUP_EFFECT ||
                        (event->group == GROUP_SYSTEM2 && event->command == SYSTEM2_WAIT)) {
                        start = 0;
                    }
                }
                if (start) {
                    CutsceneEventStart(event, player, i);
                }
            }
            CutsceneActorStep(player, i);
            ActorMotionRun(mover, figure);
        }
        player->frame++;
        CutsceneCameraUpdate(player->camera);
    }
    CutsceneCameraApply(player->camera);
    if (player->waiting == 0) {
        player->play_to++;
    }
    for (i = 0; i < CutsceneScriptTracks(); i++) {
        figure = player->actors[i].figure;
        mover = &player->actors[i].mover;
        if (figure != NULL) {
            ActorShapeMake(mover);
            ActorSetPlace(figure, &mover->m);
            if (player->display) {
                ActorSetVisible(figure, 1);
            } else {
                ActorSetVisible(figure, 0);
            }
            ActorDraw(figure);
            if (mover->blend != 0) {
                ActorStepShare(figure, mover->blend);
            } else {
                ActorStep(figure);
            }
        }
    }
    top = -((player->curtain * 120) >> 16);
    bottom = (player->curtain * 119) >> 16;
    PlaceShow(player->set, player->display);
    ViewSetPlace(player->view, 0, 0, -0xA0, top, 0x9F, bottom);
    ViewSetPlace(player->view2, 0, 0, -0xA0, top, 0x9F, bottom);
    ViewSetPlace(player->view3, 0, 0, -0xA0, top, 0x9F, bottom);
    return player->frame <= player->length;
}
