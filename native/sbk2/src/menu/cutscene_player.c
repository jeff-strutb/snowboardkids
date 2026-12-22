/* The player of cutscenes. A cutscene is a script of 16 tracks, each with an
 * actor. The script counts in frames, one for each whole step of the game. In the first tick of a
 * step the player starts the events that are due; in every tick it goes on with the ones that
 * take longer, and moves the actors and the camera. */
#include "sbk2.h"
#include "cutscene.h"
#include <stdio.h>

#define PAD_A 0x8000
#define CURTAIN_OPEN 0x10000
#define CURTAIN_LAYER 7      /* over all else in the view */
#define GROUP_SOUND 4
#define GROUP_EFFECT 5
#define GROUP_SYSTEM2 8
#define SYSTEM2_WAIT 1

extern Xform identity_matrix;  /* no turn, no place */
extern s32 pads_held[4];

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
 * WHAT IT DOES: Marks a track as busy: its command's step is called in every tick.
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
 * HOW: It is the union the track's actor begins with.
 * Entry: the player, the track. Exit: the actor, whose work it is.
 */
CutsceneActor *CutsceneActorWork(CutscenePlayer *player, s16 slot) {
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
    CutsceneTrack *track;

    has_set = PlaceOpen(&player->set, CutsceneScriptSet(), view);
    PlaceShow(&player->set, 0);
    for (i = 0; i < CutsceneScriptTracks(); i++) {
        track = CutsceneTrackFind(i);
        player->actors[i].model = track->model;
        if (track->model != -1) {
            if (ActorKindUsesRider(track->model)) {
                player->actors[i].actor = ActorMake(track->model, view, track->unk6, track->unk7, track->unk8, track->unk9);
            } else {
                player->actors[i].actor = ActorMakePlain(track->model, view);
            }
            if (has_set) {
                ActorUseFlatShadow(player->actors[i].actor);
            }
        } else {
            player->actors[i].actor = NULL;
        }
        ActorMotionClear(&player->actors[i].mover);
    }
    player->camera = CutsceneCameraMake(view->group);
    if (has_set) {
        PictureRowsMake(player, 0, 0x8000, 1, 0x10000);
        CutsceneCameraLock(player->camera, 1);
    }
    IrisOpen(&player->wipe, 2, 0xC, view->group, 0, 2, 0);
    IrisTurnOff(&player->wipe);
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

    IrisClose(&player->wipe);
    CutsceneCameraFree(player->camera);
    for (i = 0; i < CutsceneScriptTracks(); i++) {
        if (player->actors[i].actor != NULL) {
            player->actors[i].actor = ActorFree(player->actors[i].actor);
        }
    }
    PlaceClose(&player->set);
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
        if (player->actors[i].actor != NULL) {
            ActorSetVisible(player->actors[i].actor, 0);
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
        if (player->actors[i].actor != NULL) {
            ActorSetVisible(player->actors[i].actor, 1);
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
        if (player->actors[i].actor != NULL) {
            ActorSetPlace(player->actors[i].actor, &identity_matrix);
            ActorCut(player->actors[i].actor);
            ActorPlay(player->actors[i].actor, 0);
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
    CutsceneActor *track;

    for (i = 0; i < CutsceneScriptTracks(); i++) {
        track = &player->actors[i];
        if (track->actor != NULL) {
            ActorGrowX(&track->mover, 0x10000, 0);
            ActorGrowY(&track->mover, 0x10000, 0);
            ActorGrowZ(&track->mover, 0x10000, 0);
            ActorShapeMake(&track->mover);
            ActorSetPlace(track->actor, &track->mover.shape);
            ActorCut(track->actor);
        }
    }
}

/*
 * @routine 860B2F2C CutscenePlayerStart
 * WHAT IT DOES: Sets the player to the start of a cutscene.
 * HOW: Clears the time and every actor's command, puts the figures in their first state and readies the text that shows the frame.
 * Entry: the player, the view, the lights and the light from all around, which are only kept, the frame to come to first, whether to show the frame's number. Exit: nothing.
 */
void CutscenePlayerStart(CutscenePlayer *player, View *view, const LightSource *lights, const u8 *ambient, u16 play_to, s8 show_frame) {
    s32 i;

    player->view = view;
    player->lights = lights;
    player->ambient = ambient;
    player->frame = 0;
    player->play_to = play_to;
    player->length = CutsceneScriptLength();
    for (i = 0; i < CUTSCENE_TRACKS; i++) {
        player->actors[i].model = CutsceneTrackFind(i)->model;
        player->actors[i].group = 0xFF;
        player->actors[i].command = 0xFF;
        player->actors[i].busy = 0;
        player->actors[i].unk45 = 0;
        if (player->actors[i].actor != NULL) {
            player->actors[i].actor->last_motion = -1;
            player->actors[i].actor->motion = -1;
            ActorSetShown(player->actors[i].actor, 1);
            ActorShowHeld(player->actors[i].actor, 0);
            ActorSetFace(player->actors[i].actor, -1);
            ActorStopMotion(player->actors[i].actor);
        }
    }
    player->label.x = -0x90;
    player->label.y = 0x68;
    player->label.palette = 0;
    player->label.text = player->text;
    player->show_frame = show_frame;
    player->display = 0;
    player->waiting = 0;
    player->running = 0;
    CutsceneFiguresDisplayOn(player);
    CutsceneFiguresPlace(player);
    IrisTurnOff(&player->wipe);
}

/* which events of a frame are started: none (its later ticks), all, or those that last (it is catching up) */
enum { EVENTS_NONE, EVENTS_ALL, EVENTS_LASTING };

/*
 * WHAT IT DOES: Starts the event a track has in the frame a cutscene is at, if it has one.
 * HOW: When it has to catch up, sounds, effects and waits are left out.
 * Entry: the player, the track, which events. Exit: nothing.
 */
static void EventStart(CutscenePlayer *player, s32 track, s32 events) {
    CutsceneEvent *event;
    u16 number;

    number = CutsceneTrackEventAt(track, player->frame);
    if (number == CUTSCENE_NO_EVENT) {
        return;
    }
    event = CutsceneEventFind(number);
    if (events == EVENTS_LASTING && (event->group == GROUP_SOUND || event->group == GROUP_EFFECT ||
                                     (event->group == GROUP_SYSTEM2 && event->command == SYSTEM2_WAIT))) {
        return;
    }
    CutsceneEventStart(event, player, track);
}

/*
 * WHAT IT DOES: Moves the actors and the camera of a cutscene on by a tick.
 * HOW: Track by track: its event first, then its actor. So an event finds the actors of the tracks before it
 *   already moved.
 * Entry: the player, which events. Exit: nothing.
 */
static void MoveOn(CutscenePlayer *player, s32 events) {
    s32 i;

    for (i = 0; i < CutsceneScriptTracks(); i++) {
        if (events != EVENTS_NONE) {
            EventStart(player, i, events);
        }
        CutsceneActorStep(player, i);
        ActorMotionRun(&player->actors[i].mover, player->actors[i].actor);
    }
    CutsceneCameraUpdate(player->camera);
}

/*
 * WHAT IT DOES: Plays the script up to the frame it should be at, in the first tick of a step.
 * HOW: The frames gone by are played whole, all their ticks at once. The frame it stops at is not played here;
 *   running says that this step's ticks belong to it.
 * Entry: the player. Exit: nothing.
 */
static void ScriptPlay(CutscenePlayer *player) {
    player->running = 0;
    while (player->frame <= player->play_to && player->waiting == 0) {
        if (player->frame == player->play_to) {
            player->running = 1;
            break;
        }
        for (tick_part = 0; tick_part < tick_rate; tick_part++) {
            MoveOn(player, tick_part == 0 ? EVENTS_LASTING : EVENTS_NONE);
        }
        tick_part = 0;
        player->frame++;
    }
}

/*
 * WHAT IT DOES: Draws the curtain: the black above and below the picture.
 * HOW: On the console the views themselves became lower. Here they stay as they are and black lies over
 *   them, from the window's real edges on, so that it moves evenly in a window of any shape.
 * Entry: the player. Exit: nothing.
 */
static void CurtainDraw(CutscenePlayer *player) {
    u16 view;
    s32 left;
    s32 right;
    s32 top;
    s32 bottom;
    s32 high;
    s32 low;

    if (player->curtain >= CURTAIN_OPEN) {
        return;
    }
    view = player->view2->number;
    left = ViewFromLeft(view, -160);
    right = ViewFromRight(view, 159);
    top = ViewFromTop(view, -120);
    bottom = ViewFromBottom(view, 119);
    high = -((player->curtain * -top) >> 16);
    low = (player->curtain * bottom) >> 16;
    player->bars[0].red = player->bars[0].green = player->bars[0].blue = 0;
    player->bars[1].red = player->bars[1].green = player->bars[1].blue = 0;
    player->bars[0].x = left;
    player->bars[0].y = top;
    player->bars[0].width = right - left;
    player->bars[0].height = high - top - 1;
    player->bars[1].x = left;
    player->bars[1].y = low + 1;
    player->bars[1].width = right - left;
    player->bars[1].height = bottom - low - 1;
    DrawAdd(view, CURTAIN_LAYER, RectFill, &player->bars[0]);
    DrawAdd(view, CURTAIN_LAYER, RectFill, &player->bars[1]);
}

/*
 * @routine 860B305C CutscenePlayerUpdate
 * WHAT IT DOES: Runs a cutscene for one tick.
 * HOW: In the first tick of a step it plays the script up to the frame it should be at; then it moves the
 *   figures and the camera, and draws the figures, the set and the curtain. While something waits, the
 *   time stands still.
 * Entry: the player. Exit: 1 while the cutscene goes on, 0 at its end, which comes in the last tick of a step.
 */
s32 CutscenePlayerUpdate(CutscenePlayer *player) {
    CutsceneActor *track;
    s32 i;

    if (player->show_frame) {
        sprintf(player->text, "%5d", player->frame);
        DrawAdd(player->view->number, 6, SmallLettersDraw, &player->label);
    }
    if (TickWhole()) {
        ScriptPlay(player);
    }
    if (player->running) {
        MoveOn(player, TickWhole() ? EVENTS_ALL : EVENTS_NONE);
    }
    CutsceneCameraApply(player->camera);
    if (TickLast()) {
        if (player->running) {
            player->frame++;
        }
        if (player->waiting == 0) {
            player->play_to++;
        }
    }
    for (i = 0; i < CutsceneScriptTracks(); i++) {
        track = &player->actors[i];
        if (track->actor != NULL) {
            ActorShapeMake(&track->mover);
            ActorSetPlace(track->actor, &track->mover.shape);
            ActorSetVisible(track->actor, player->display != 0);
            ActorDraw(track->actor);
            if (track->mover.lean != 0) {
                ActorStepShare(track->actor, track->mover.lean);
            } else {
                ActorStep(track->actor);
            }
        }
    }
    PlaceShow(&player->set, player->display);
    CurtainDraw(player);
    return player->frame <= player->length;
}
