/* A cutscene's commands for effects on an actor, and the empty command every
 * track begins with. */
#include "sbk2.h"
#include "cutscene.h"

extern Xform identity_matrix;  /* no turn, no place */

/*
 * @routine 860B1C90 CutsceneEffectDispSetup
 * WHAT IT DOES: Readies a new EFFECT DISP event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneEffectDispSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B1C98 CutsceneEffectDispEdit
 * WHAT IT DOES: Would let a cutscene's editor change a EFFECT DISP event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneEffectDispEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B1CA0 CutsceneEffectDispStart
 * WHAT IT DOES: Shows an effect on an actor.
 * HOW: Hands the settings on, the size as 16.16.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneEffectDispStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    EffectShow *event = &data->effect;

    PuffMakeOn(player->actors[slot].actor, player->view->number, event->unkC, event->unkE, &event->at,
               (event->percent << 16) / 100, event->flip, 1, 0, event->roll_angle, event->on_bone);
}

/*
 * @routine 860B1D44 CutsceneEffectDispLast
 * WHAT IT DOES: The fifth routine of the EFFECT DISP command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s16 CutsceneEffectDispLast(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    return 0;
}

/*
 * @routine 860B1D4C CutsceneEffectFanSetup
 * WHAT IT DOES: Readies a new EFFECT FAN event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneEffectFanSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B1D54 CutsceneEffectFanEdit
 * WHAT IT DOES: Would let a cutscene's editor change a EFFECT FAN event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneEffectFanEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B1D5C CutsceneEffectFanStart
 * WHAT IT DOES: Gives an actor a turning fan that lets go after some frames.
 * HOW: Makes the fan's task.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneEffectFanStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    EffectFrames *event = &data->effect_frames;

    RocketFanMake(player->actors[slot].actor, event->frames);
}

/*
 * @routine 860B1D9C CutsceneEffectFanLast
 * WHAT IT DOES: The fifth routine of the EFFECT FAN command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s16 CutsceneEffectFanLast(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    return 0;
}

/*
 * @routine 860B1DA4 CutsceneEffectRocketSetup
 * WHAT IT DOES: Readies a new EFFECT ROCKET event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneEffectRocketSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B1DAC CutsceneEffectRocketEdit
 * WHAT IT DOES: Would let a cutscene's editor change a EFFECT ROCKET event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneEffectRocketEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B1DB4 CutsceneEffectRocketStart
 * WHAT IT DOES: Gives an actor a rocket.
 * HOW: Makes the rocket's task.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneEffectRocketStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    EffectFrames *event = &data->effect_frames;

    GrowingMarkShow(player->actors[slot].actor, event->frames);
}

/*
 * @routine 860B1DF4 CutsceneEffectRocketLast
 * WHAT IT DOES: The fifth routine of the EFFECT ROCKET command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s16 CutsceneEffectRocketLast(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    return 0;
}

/*
 * @routine 860B1DFC CutsceneEffectMlightSetup
 * WHAT IT DOES: Readies a new EFFECT MLIGHT event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneEffectMlightSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B1E04 CutsceneEffectMlightEdit
 * WHAT IT DOES: Would let a cutscene's editor change a EFFECT MLIGHT event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneEffectMlightEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B1E0C CutsceneEffectMlightStart
 * WHAT IT DOES: Puts a light at a place of an actor: one that stands as the actor does, or one that lies flat and grows.
 * HOW: Works out the place in the scene and makes the task for the kind.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneEffectMlightStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    EffectLight *event = &data->effect_light;
    Actor *actor;
    Xform turn;
    Xform stands;
    Xform to;
    Vec3i at;

    actor = player->actors[slot].actor;
    turn = identity_matrix;
    to = identity_matrix;
    stands = actor->at;
    PointThroughXform(&event->at, &stands, &at);
    switch (event->kind) {
    case 0:
        to = stands;
        to.t.x = at.x;
        to.t.y = at.y;
        to.t.z = at.z;
        LightSpotMake(actor->view->number, &to, event->frames, event->kind);
        break;
    case 1:
        TurnZ(&turn, 0x1000);
        XformJoin(&turn, &stands, &to);
        to.t.x = at.x;
        to.t.y = at.y;
        to.t.z = at.z;
        GrowingLightMake(actor->view->number, &to, event->frames, 0x4000);
        break;
    }
}

/*
 * @routine 860B1F94 CutsceneEffectNothing
 * WHAT IT DOES: Does nothing. Nothing is known to reach it.
 * HOW: Returns 0.
 * Entry: nothing. Exit: 0.
 */
s32 CutsceneEffectNothing(void) {
    return 0;
}

/*
 * @routine 860B1F9C CutsceneEffectTrickSetup
 * WHAT IT DOES: Readies a new EFFECT TRICK event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneEffectTrickSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B1FA4 CutsceneEffectTrickEdit
 * WHAT IT DOES: Would let a cutscene's editor change a EFFECT TRICK event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneEffectTrickEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B1FAC CutsceneEffectTrickStart
 * WHAT IT DOES: Starts the trail of a trick behind an actor.
 * HOW: Notes the frames and the kind and marks the actor busy.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneEffectTrickStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    EffectTrick *event = &data->trick;
    TrickWork *work;

    work = &CutsceneActorWork(player, slot)->work.trick;
    work->frames = event->frames;
    work->kind = event->kind;
    CutsceneActorSetBusy(player, slot);
}

/*
 * @routine 860B2010 CutsceneEffectTrickStep
 * WHAT IT DOES: Goes on with the trail of a trick.
 * HOW: Makes one more piece of the trail in each whole step.
 * Entry: the player, the track. Exit: nothing.
 */
void CutsceneEffectTrickStep(CutscenePlayer *player, s8 slot) {
    TrickWork *work;

    if (!TickWhole()) {
        return;
    }
    work = &CutsceneActorWork(player, slot)->work.trick;
    if (work->frames > 0) {
        TrickTrailMake(player->actors[slot].actor, work->kind);
        work->frames--;
    } else {
        CutsceneActorSetDone(player, slot);
    }
}

/*
 * @routine 860B20A8 CutsceneEffectLast
 * WHAT IT DOES: The fifth routine of EFFECT MLIGHT and EFFECT TRICK: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s16 CutsceneEffectLast(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    return 0;
}

/*
 * @routine 860B20B0 CutsceneInitTrackSetup
 * WHAT IT DOES: Readies a new INIT TRACK event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneInitTrackSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B20B8 CutsceneInitTrackEdit
 * WHAT IT DOES: Would let a cutscene's editor change a INIT TRACK event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneInitTrackEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B20C0 CutsceneInitTrackStart
 * WHAT IT DOES: What the first event of every track does: nothing.
 * HOW: Empty.
 * Entry: the event, the player, the track, none used. Exit: nothing.
 */
void CutsceneInitTrackStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}
