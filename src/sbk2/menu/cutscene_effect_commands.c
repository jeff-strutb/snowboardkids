/* A cutscene's commands for effects on an actor, and the empty command every
 * track begins with. */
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

typedef struct EffectShow {
    /* 0x00 */ Vec3i at;
    /* 0x0C */ s16 unkC;
    /* 0x0E */ s16 unkE;
    /* 0x10 */ s16 percent;
    /* 0x12 */ s8 pad12;
    /* 0x13 */ s8 flip;
    /* 0x14 */ s16 roll_angle;
    /* 0x16 */ s16 on_bone;
} EffectShow;

typedef struct EffectFrames {
    /* 0x0 */ s16 frames;
} EffectFrames;

typedef struct EffectLight {
    /* 0x00 */ s16 frames;
    /* 0x04 */ Vec3i at;
    /* 0x10 */ s16 kind;
} EffectLight;

typedef struct EffectTrick {
    /* 0x0 */ s16 frames;
    /* 0x2 */ s16 kind;
} EffectTrick;

/* The trail of a trick, while it goes on. */
typedef struct TrickWork {
    /* 0x0 */ s16 frames;
    /* 0x2 */ s16 kind;
} TrickWork;

extern Xform identity_matrix;  /* no turn, no place */

void PuffMakeOn();
void GrowingMarkShow();
void TurnZ(Xform *to, u16 angle);
void XformJoin();
void PointThroughXform();
void CutsceneActorSetBusy(CutscenePlayer *player, s16 slot);
void CutsceneActorSetDone(CutscenePlayer *player, s16 slot);
TrickWork *CutsceneActorWork(CutscenePlayer *player, s16 slot);
void RocketFanMake();
void TrickTrailMake();
void LightSpotMake();
void GrowingLightMake();

/*
 * @routine 860B1C90 CutsceneEffectDispSetup
 * WHAT IT DOES: Readies a new EFFECT DISP event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneEffectDispSetup(void) {
}
/*
 * @routine 860B1C98 CutsceneEffectDispEdit
 * WHAT IT DOES: Would let a cutscene's editor change a EFFECT DISP event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneEffectDispEdit(void) {
    return 0;
}
/*
 * @routine 860B1CA0 CutsceneEffectDispStart
 * WHAT IT DOES: Shows an effect on an actor.
 * HOW: Hands the settings on, the size as 16.16.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneEffectDispStart(EffectShow *event, CutscenePlayer *player, s8 slot) {
    PuffMakeOn((player->actors + slot)->figure, player->view->number, event->unkC, event->unkE, &event->at,
                  (event->percent << 16) / 100, event->flip, 1, 0, event->roll_angle, event->on_bone);
}

/*
 * @routine 860B1D44 CutsceneEffectDispLast
 * WHAT IT DOES: The fifth routine of the EFFECT DISP command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneEffectDispLast(void) {
    return 0;
}
/*
 * @routine 860B1D4C CutsceneEffectFanSetup
 * WHAT IT DOES: Readies a new EFFECT FAN event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneEffectFanSetup(void) {
}
/*
 * @routine 860B1D54 CutsceneEffectFanEdit
 * WHAT IT DOES: Would let a cutscene's editor change a EFFECT FAN event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneEffectFanEdit(void) {
    return 0;
}
/*
 * @routine 860B1D5C CutsceneEffectFanStart
 * WHAT IT DOES: Gives an actor a turning fan that lets go after some frames.
 * HOW: Makes the fan's task.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneEffectFanStart(EffectFrames *event, CutscenePlayer *player, s8 slot) {
    RocketFanMake((player->actors + slot)->figure, event->frames);
}

/*
 * @routine 860B1D9C CutsceneEffectFanLast
 * WHAT IT DOES: The fifth routine of the EFFECT FAN command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneEffectFanLast(void) {
    return 0;
}
/*
 * @routine 860B1DA4 CutsceneEffectRocketSetup
 * WHAT IT DOES: Readies a new EFFECT ROCKET event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneEffectRocketSetup(void) {
}
/*
 * @routine 860B1DAC CutsceneEffectRocketEdit
 * WHAT IT DOES: Would let a cutscene's editor change a EFFECT ROCKET event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneEffectRocketEdit(void) {
    return 0;
}
/*
 * @routine 860B1DB4 CutsceneEffectRocketStart
 * WHAT IT DOES: Gives an actor a rocket.
 * HOW: Makes the rocket's task.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneEffectRocketStart(EffectFrames *event, CutscenePlayer *player, s8 slot) {
    GrowingMarkShow((player->actors + slot)->figure, event->frames);
}

/*
 * @routine 860B1DF4 CutsceneEffectRocketLast
 * WHAT IT DOES: The fifth routine of the EFFECT ROCKET command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneEffectRocketLast(void) {
    return 0;
}
/*
 * @routine 860B1DFC CutsceneEffectMlightSetup
 * WHAT IT DOES: Readies a new EFFECT MLIGHT event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneEffectMlightSetup(void) {
}
/*
 * @routine 860B1E04 CutsceneEffectMlightEdit
 * WHAT IT DOES: Would let a cutscene's editor change a EFFECT MLIGHT event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneEffectMlightEdit(void) {
    return 0;
}
/*
 * @routine 860B1E0C CutsceneEffectMlightStart
 * WHAT IT DOES: Puts a light at a place of an actor: one that stands as the actor does, or one that lies flat and grows.
 * HOW: Works out the place in the scene and makes the task for the kind.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneEffectMlightStart(EffectLight *event, CutscenePlayer *player, s8 slot) {
    Actor *actor;
    Xform turn;
    Xform figure;
    Xform to;
    Vec3i at;

    actor = &player->actors[slot];
    turn = identity_matrix;
    figure = identity_matrix;
    to = identity_matrix;
    figure = actor->figure->m;
    PointThroughXform(&event->at, &figure, &at);
    switch (event->kind) {
    case 0:
        to = figure;
        to.t.x = at.x;
        to.t.y = at.y;
        to.t.z = at.z;
        LightSpotMake((u16)actor->figure->view->number, &to, event->frames, event->kind);
        break;
    case 1:
        TurnZ(&turn, 0x1000);
        XformJoin(&turn, &figure, &to);
        to.t.x = at.x;
        to.t.y = at.y;
        to.t.z = at.z;
        GrowingLightMake((u16)actor->figure->view->number, &to, event->frames, 0x4000);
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
void CutsceneEffectTrickSetup(void) {
}
/*
 * @routine 860B1FA4 CutsceneEffectTrickEdit
 * WHAT IT DOES: Would let a cutscene's editor change a EFFECT TRICK event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneEffectTrickEdit(void) {
    return 0;
}
/*
 * @routine 860B1FAC CutsceneEffectTrickStart
 * WHAT IT DOES: Starts the trail of a trick behind an actor.
 * HOW: Notes the frames and the kind and marks the actor busy.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneEffectTrickStart(EffectTrick *event, CutscenePlayer *player, s8 slot) {
    TrickWork *work;

    work = CutsceneActorWork(player, slot);
    work->frames = event->frames;
    work->kind = event->kind;
    CutsceneActorSetBusy(player, slot);
}

/*
 * @routine 860B2010 CutsceneEffectTrickStep
 * WHAT IT DOES: Goes on with the trail of a trick.
 * HOW: Makes one more piece of the trail each frame.
 * Entry: the player, the track. Exit: nothing.
 */
void CutsceneEffectTrickStep(CutscenePlayer *player, s8 slot) {
    Actor *actor;
    TrickWork *work;

    actor = &player->actors[slot];
    work = CutsceneActorWork(player, slot);
    if (work->frames > 0) {
        TrickTrailMake(actor->figure, work->kind);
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
s32 CutsceneEffectLast(void) {
    return 0;
}

/*
 * @routine 860B20B0 CutsceneInitTrackSetup
 * WHAT IT DOES: Readies a new INIT TRACK event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneInitTrackSetup(void) {
}
/*
 * @routine 860B20B8 CutsceneInitTrackEdit
 * WHAT IT DOES: Would let a cutscene's editor change a INIT TRACK event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneInitTrackEdit(void) {
    return 0;
}
/*
 * @routine 860B20C0 CutsceneInitTrackStart
 * WHAT IT DOES: What the first event of every track does: nothing.
 * HOW: Empty.
 * Entry: the event, the player, the track, none used. Exit: nothing.
 */
void CutsceneInitTrackStart(void) {
}
