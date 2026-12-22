/* A cutscene's commands for its actors: where they stand and go, how they
 * turn, grow and fade, and what they do meanwhile. Each command is a few
 * settings and a routine that hands them to the actor's mover and figure.
 * CHR in the commands' own names is an actor. */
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

/* The settings shared by the commands that take an actor somewhere. */
typedef struct ActorPlace {
    /* 0x00 */ Vec3i to;
    /* 0x0C */ s16 turn;
    /* 0x0E */ s16 motion;
    /* 0x10 */ s8 signal;
    /* 0x11 */ s8 repeat;
    /* 0x12 */ s16 next_motion;
    /* 0x14 */ s8 blend;
    /* 0x16 */ s16 forward_lean;
    /* 0x18 */ s16 side_lean;
} ActorPlace;

typedef struct ActorMove {
    /* 0x00 */ Vec3i to;
    /* 0x0C */ s16 turn;
    /* 0x0E */ s16 frames;
    /* 0x10 */ s16 motion;
    /* 0x12 */ s8 signal;
    /* 0x13 */ s8 repeat;
    /* 0x14 */ s16 next_motion;
    /* 0x16 */ s8 option;
    /* 0x17 */ s8 option2;
} ActorMove;

typedef struct ActorAnime {
    /* 0x0 */ s16 motion;
    /* 0x2 */ s8 unk2;
    /* 0x3 */ s8 repeat;
    /* 0x4 */ s16 next_motion;
} ActorAnime;

typedef struct ActorSwitch {
    /* 0x0 */ s8 unk0;
    /* 0x1 */ s8 value;
    /* 0x2 */ s16 on;
} ActorSwitch;

typedef struct ActorTurn {
    /* 0x0 */ s16 turn;
    /* 0x2 */ s16 motion;
    /* 0x4 */ s16 next_motion;
    /* 0x6 */ s16 unk6;
    /* 0x8 */ s16 unk8;
    /* 0xA */ s16 unkA;
} ActorTurn;

typedef struct ActorZoom {
    /* 0x0 */ s32 percent;
    /* 0x4 */ s16 frames;
} ActorZoom;

typedef struct ActorZoom2 {
    /* 0x0 */ s32 percent_x;
    /* 0x4 */ s32 percent_y;
    /* 0x8 */ s32 percent_z;
    /* 0xC */ s16 frames;
} ActorZoom2;

typedef struct ActorHop {
    /* 0x0 */ s32 unk0;
    /* 0x4 */ s32 unk4;
    /* 0x8 */ s32 unk8;
    /* 0xC */ s16 motion;
    /* 0xE */ s16 next_motion;
} ActorHop;

typedef struct ActorSight {
    /* 0x00 */ Vec3i to;
    /* 0x0C */ s16 unkC;
    /* 0x0E */ s16 frames;
    /* 0x10 */ s16 motion;
    /* 0x12 */ s8 signal;
    /* 0x13 */ s8 repeat;
    /* 0x14 */ s16 next_motion;
    /* 0x18 */ s32 climb;
    /* 0x1C */ s32 pull;
} ActorSight;

typedef struct ActorAlpha {
    /* 0x0 */ u8 red;
    /* 0x1 */ u8 green;
    /* 0x2 */ u8 blue;
    /* 0x3 */ u8 alpha;
    /* 0x4 */ s16 frames;
} ActorAlpha;

/* A change of an actor's alpha that is going on. */
typedef struct AlphaWork {
    /* 0x00 */ s16 frames;
    /* 0x02 */ u8 pad02[0xE];
    /* 0x10 */ s32 alpha;
    /* 0x14 */ s32 red;
    /* 0x18 */ s32 green;
    /* 0x1C */ s32 blue;
    /* 0x20 */ s32 to;
    /* 0x24 */ s32 step;
} AlphaWork;

typedef struct ActorFace {
    /* 0x0 */ s8 face;
} ActorFace;

typedef struct ActorShadow {
    /* 0x0 */ s16 on;
} ActorShadow;

/* What the mover says about the turn it has to make: the figure takes a step
 * for it, to one side or the other. */
enum { TURN_ONE_WAY = 1, TURN_OTHER_WAY = 2 };

void ActorHideShadow();
void ActorShowShadow();
void ActorSetAlpha();
u8 ActorGetAlpha();
void ActorSetPlace();
void ActorSetSignal();
s16 ActorFixedNumberFirst();
s16 ActorFixedNumberSecond();
void ActorSetShown();
void ActorShowHeld();
void ActorSetFace();
void ActorShowPart();
void ActorHidePart();
void ActorPlayThen();
void ActorPlayChain();
void ActorStartMotion();
void CutsceneActorSetBusy(CutscenePlayer *player, s16 slot);
void CutsceneActorSetDone(CutscenePlayer *player, s16 slot);
AlphaWork *CutsceneActorWork(CutscenePlayer *player, s16 slot);
Track *CutsceneTrackFind(s32 slot);
void ActorShapeMake();
void ActorPutUpright();
void ActorPut();
s32 ActorWalkTo();
void ActorWalkTurning();
void ActorWalkAndSlide();
s32 ActorTurnTo();
s32 ActorTurnInFrames();
void ActorSpin();
void ActorCircle();
void ActorGrowX();
void ActorGrowY();
void ActorGrowZ();
void ActorJump();
void ActorWalkBackward();
void ActorSlideTo();
void ActorThrow();

/*
 * @routine 860B0A40 CutsceneChrPositionSetup
 * WHAT IT DOES: Readies a new CHR POSITION event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrPositionSetup(void) {
}
/*
 * @routine 860B0A48 CutsceneChrPositionEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR POSITION event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrPositionEdit(void) {
    return 0;
}
/*
 * @routine 860B0A50 CutsceneChrPositionStart
 * WHAT IT DOES: Puts an actor somewhere at once and sets its motion.
 * HOW: Sets the mover, builds its matrix and gives it to the figure.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrPositionStart(ActorPlace *event, CutscenePlayer *player, s8 slot) {
    Actor *actor;

    actor = &player->actors[slot];
    ActorPutUpright(&actor->mover, event->to.x, event->to.y, event->to.z, event->turn);
    ActorShapeMake(&actor->mover);
    ActorSetPlace(actor->figure, &actor->mover.m);
    ActorStartMotion(actor->figure, event->motion, event->next_motion, event->repeat, -1, event->blend);
    ActorSetSignal(actor->figure, event->signal);
}

/*
 * @routine 860B0B08 CutsceneChrPositionLast
 * WHAT IT DOES: The fifth routine of the CHR POSITION command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrPositionLast(void) {
    return 0;
}
/*
 * @routine 860B0B10 CutsceneChrMoveSetup
 * WHAT IT DOES: Readies a new CHR MOVE event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrMoveSetup(void) {
}
/*
 * @routine 860B0B18 CutsceneChrMoveEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR MOVE event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrMoveEdit(void) {
    return 0;
}
/*
 * @routine 860B0B20 CutsceneChrMoveStart
 * WHAT IT DOES: Starts an actor on its way to a place.
 * HOW: When the mover says it has to turn about first, a turning motion for that side goes before the event's own.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrMoveStart(ActorMove *event, CutscenePlayer *player, s8 slot) {
    Actor *actor;
    Vec3i to;  /* not used */
    s16 model;
    s16 turning = -1;

    actor = &player->actors[slot];
    model = CutsceneTrackFind(slot)->model;
    switch (ActorWalkTo(&actor->mover, actor->figure, event->to.x, event->to.y, event->to.z, event->frames, event->turn, 0, 1)) {
    case TURN_ONE_WAY:
        turning = ActorFixedNumberFirst(model);
        break;
    case TURN_OTHER_WAY:
        turning = ActorFixedNumberSecond(model);
        break;
    }
    ActorStartMotion(actor->figure, event->motion, event->next_motion, event->repeat, turning, event->option);
    ActorSetSignal(actor->figure, event->signal);
}

/*
 * @routine 860B0C38 CutsceneChrMoveLast
 * WHAT IT DOES: The fifth routine of the CHR MOVE command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrMoveLast(void) {
    return 0;
}
/*
 * @routine 860B0C40 CutsceneChrAnimeSetup
 * WHAT IT DOES: Readies a new CHR ANIME event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrAnimeSetup(void) {
}
/*
 * @routine 860B0C48 CutsceneChrAnimeEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR ANIME event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrAnimeEdit(void) {
    return 0;
}
/*
 * @routine 860B0C50 CutsceneChrAnimeStart
 * WHAT IT DOES: Stops an actor where it is and gives it a motion.
 * HOW: Sets the mover to standing.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrAnimeStart(ActorAnime *event, CutscenePlayer *player, s8 slot) {
    Actor *actor;

    actor = &player->actors[slot];
    actor->mover.kind = 0;
    ActorStartMotion(actor->figure, event->motion, event->next_motion, event->repeat, -1, -1);
    ActorSetSignal(actor->figure, event->unk2);
}

/*
 * @routine 860B0CCC CutsceneChrAnimeLast
 * WHAT IT DOES: The fifth routine of the CHR ANIME command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrAnimeLast(void) {
    return 0;
}
/*
 * @routine 860B0CD4 CutsceneChrDispSetup
 * WHAT IT DOES: Readies a new CHR DISP event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrDispSetup(void) {
}
/*
 * @routine 860B0CDC CutsceneChrDispEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR DISP event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrDispEdit(void) {
    return 0;
}
/*
 * @routine 860B0CE4 CutsceneChrDispStart
 * WHAT IT DOES: Shows or hides an actor.
 * HOW: Hands the setting to the figure.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrDispStart(ActorSwitch *event, CutscenePlayer *player, s8 slot) {
    ActorSetShown((player->actors + slot)->figure, event->value);
}

/*
 * @routine 860B0D24 CutsceneChrItemSetup
 * WHAT IT DOES: Readies a new CHR ITEM event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrItemSetup(void) {
}
/*
 * @routine 860B0D2C CutsceneChrItemEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR ITEM event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrItemEdit(void) {
    return 0;
}
/*
 * @routine 860B0D34 CutsceneChrItemStart
 * WHAT IT DOES: Sets what an actor carries.
 * HOW: Hands the setting to the figure.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrItemStart(ActorSwitch *event, CutscenePlayer *player, s8 slot) {
    ActorShowHeld((player->actors + slot)->figure, event->value);
}

/*
 * @routine 860B0D74 CutsceneChrTurnSetup
 * WHAT IT DOES: Readies a new CHR TURN event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrTurnSetup(void) {
}
/*
 * @routine 860B0D7C CutsceneChrTurnEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR TURN event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrTurnEdit(void) {
    return 0;
}
/*
 * @routine 860B0D84 CutsceneChrTurnStart
 * WHAT IT DOES: Turns an actor on the spot.
 * HOW: The mover says which way round is shorter; the figure gets the turning motion for that side first.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrTurnStart(void *work, CutscenePlayer *player, s8 slot) {
    ActorTurn *event = work;
    Actor *actor;
    s16 model;
    s16 turning = -1;

    actor = &player->actors[slot];
    model = CutsceneTrackFind(slot)->model;
    switch (ActorTurnTo(&actor->mover, actor->figure, event->turn)) {
    case TURN_ONE_WAY:
        turning = ActorFixedNumberFirst(model);
        break;
    case TURN_OTHER_WAY:
        turning = ActorFixedNumberSecond(model);
        break;
    }
    ActorPlayChain(actor->figure, event->motion, event->next_motion, -1, turning);
}

/*
 * @routine 860B0E5C CutsceneChrMove2Setup
 * WHAT IT DOES: Readies a new CHR MOVE2 event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrMove2Setup(void) {
}
/*
 * @routine 860B0E64 CutsceneChrMove2Edit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR MOVE2 event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrMove2Edit(void) {
    return 0;
}
/*
 * @routine 860B0E6C CutsceneChrMove2Start
 * WHAT IT DOES: Starts an actor on its way to a place, as CHR MOVE but gathering speed.
 * HOW: As CHR MOVE, with the mover's other way of moving.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrMove2Start(ActorMove *event, CutscenePlayer *player, s8 slot) {
    Actor *actor;
    s16 model;
    s16 turning = -1;

    actor = &player->actors[slot];
    model = CutsceneTrackFind(slot)->model;
    switch (ActorWalkTo(&actor->mover, actor->figure, event->to.x, event->to.y, event->to.z, event->frames, event->turn, 1, event->option)) {
    case TURN_ONE_WAY:
        turning = ActorFixedNumberFirst(model);
        break;
    case TURN_OTHER_WAY:
        turning = ActorFixedNumberSecond(model);
        break;
    }
    ActorStartMotion(actor->figure, event->motion, event->next_motion, event->repeat, turning, event->option2);
    ActorSetSignal(actor->figure, event->signal);
}

/*
 * @routine 860B0F88 CutsceneChrMove2Last
 * WHAT IT DOES: The fifth routine of the CHR MOVE2 command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrMove2Last(void) {
    return 0;
}
/*
 * @routine 860B0F90 CutsceneChrZoomSetup
 * WHAT IT DOES: Readies a new CHR ZOOM event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrZoomSetup(void) {
}
/*
 * @routine 860B0F98 CutsceneChrZoomEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR ZOOM event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrZoomEdit(void) {
    return 0;
}
/*
 * @routine 860B0FA0 CutsceneChrZoomStart
 * WHAT IT DOES: Makes an actor grow or shrink, the same in all directions.
 * HOW: Turns percent into 16.16 and sets it for x, y and z.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrZoomStart(ActorZoom *event, CutscenePlayer *player, s8 slot) {
    Mover *mover;
    s32 size;

    mover = &player->actors[slot].mover;
    size = (event->percent << 16) / 100;
    ActorGrowX(mover, size, event->frames);
    ActorGrowY(mover, size, event->frames);
    ActorGrowZ(mover, size, event->frames);
}

/*
 * @routine 860B1048 CutsceneChrZoomLast
 * WHAT IT DOES: The fifth routine of the CHR ZOOM command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrZoomLast(void) {
    return 0;
}
/*
 * @routine 860B1050 CutsceneChrBoardMoveSetup
 * WHAT IT DOES: Readies a new CHR BOARD MOVE event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrBoardMoveSetup(void) {
}
/*
 * @routine 860B1058 CutsceneChrBoardMoveEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR BOARD MOVE event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrBoardMoveEdit(void) {
    return 0;
}
/*
 * @routine 860B1060 CutsceneChrBoardMoveStart
 * WHAT IT DOES: Starts an actor on its way to a place on its board.
 * HOW: Hands the settings to the mover and the figure.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrBoardMoveStart(ActorMove *event, CutscenePlayer *player, s8 slot) {
    Actor *actor;

    actor = &player->actors[slot];
    CutsceneTrackFind(slot);
    ActorWalkAndSlide(&actor->mover, actor->figure, event->to.x, event->to.y, event->to.z, event->frames, event->turn, event->motion, event->option, event->option2);
    ActorPlayChain(actor->figure, event->motion, event->next_motion, event->repeat, -1);
    ActorSetSignal(actor->figure, event->signal);
}

/*
 * @routine 860B111C CutsceneChrBoardMoveLast
 * WHAT IT DOES: The fifth routine of the CHR BOARD MOVE command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrBoardMoveLast(void) {
    return 0;
}
/*
 * @routine 860B1124 CutsceneChrTurn2Setup
 * WHAT IT DOES: Readies a new CHR TURN2 event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrTurn2Setup(void) {
}
/*
 * @routine 860B112C CutsceneChrTurn2Edit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR TURN2 event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrTurn2Edit(void) {
    return 0;
}
/*
 * @routine 860B1134 CutsceneChrTurn2Start
 * WHAT IT DOES: Turns an actor on the spot, with two more settings than CHR TURN.
 * HOW: As CHR TURN.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrTurn2Start(ActorTurn *event, CutscenePlayer *player, s8 slot) {
    Actor *actor;
    s16 model;
    s16 turning = -1;

    actor = &player->actors[slot];
    model = CutsceneTrackFind(slot)->model;
    switch (ActorTurnInFrames(&actor->mover, actor->figure, event->turn, event->unk8, event->unk6)) {
    case TURN_ONE_WAY:
        turning = ActorFixedNumberFirst(model);
        break;
    case TURN_OTHER_WAY:
        turning = ActorFixedNumberSecond(model);
        break;
    }
    ActorPlayChain(actor->figure, event->motion, event->next_motion, -1, turning);
}

/*
 * @routine 860B1218 CutsceneChrRotateSetup
 * WHAT IT DOES: Readies a new CHR ROTATE event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrRotateSetup(void) {
}
/*
 * @routine 860B1220 CutsceneChrRotateEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR ROTATE event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrRotateEdit(void) {
    return 0;
}
/*
 * @routine 860B1228 CutsceneChrRotateStart
 * WHAT IT DOES: Takes an actor round the middle of the scene in a circle.
 * HOW: Hands the settings to the mover and sets the motion.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrRotateStart(ActorTurn *event, CutscenePlayer *player, s8 slot) {
    Actor *actor;

    actor = &player->actors[slot];
    ActorCircle(&actor->mover, event->turn, event->unk6, event->unk8);
    ActorPlayThen(actor->figure, event->motion, event->next_motion, -1);
}

/*
 * @routine 860B129C CutsceneChrRotateLast
 * WHAT IT DOES: The fifth routine of the CHR ROTATE command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrRotateLast(void) {
    return 0;
}
/*
 * @routine 860B12A4 CutsceneChrHopSetup
 * WHAT IT DOES: Readies a new CHR HOP event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrHopSetup(void) {
}
/*
 * @routine 860B12AC CutsceneChrHopEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR HOP event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrHopEdit(void) {
    return 0;
}
/*
 * @routine 860B12B4 CutsceneChrHopStart
 * WHAT IT DOES: Makes an actor hop.
 * HOW: Hands three settings to the mover and sets the motion, once.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrHopStart(ActorHop *event, CutscenePlayer *player, s8 slot) {
    Actor *actor;

    actor = &player->actors[slot];
    ActorJump(&actor->mover, event->unk0, event->unk4, event->unk8);
    ActorPlayThen(actor->figure, event->motion, event->next_motion, 1);
}

/*
 * @routine 860B1328 CutsceneChrBackSetup
 * WHAT IT DOES: Readies a new CHR BACK event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrBackSetup(void) {
}
/*
 * @routine 860B1330 CutsceneChrBackEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR BACK event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrBackEdit(void) {
    return 0;
}
/*
 * @routine 860B1338 CutsceneChrBackStart
 * WHAT IT DOES: Takes an actor to a place without turning it.
 * HOW: Hands the settings to the mover and sets the motion.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrBackStart(ActorMove *event, CutscenePlayer *player, s8 slot) {
    Actor *actor;

    actor = &player->actors[slot];
    ActorWalkBackward(&actor->mover, event->to.x, event->to.y, event->to.z, event->frames);
    ActorPlayChain(actor->figure, event->motion, event->next_motion, event->repeat, -1);
    ActorSetSignal(actor->figure, event->signal);
}

/*
 * @routine 860B13C8 CutsceneChrBackLast
 * WHAT IT DOES: The fifth routine of the CHR BACK command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrBackLast(void) {
    return 0;
}
/*
 * @routine 860B13D0 CutsceneChrZoom2Setup
 * WHAT IT DOES: Readies a new CHR ZOOM2 event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrZoom2Setup(void) {
}
/*
 * @routine 860B13D8 CutsceneChrZoom2Edit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR ZOOM2 event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrZoom2Edit(void) {
    return 0;
}
/*
 * @routine 860B13E0 CutsceneChrZoom2Start
 * WHAT IT DOES: Stretches an actor, with a size of its own for x, y and z.
 * HOW: Turns each percent into 16.16 and sets it.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrZoom2Start(ActorZoom2 *event, CutscenePlayer *player, s8 slot) {
    Mover *mover;
    s32 x;
    s32 y;
    s32 z;

    mover = &player->actors[slot].mover;
    x = (event->percent_x << 16) / 100;
    y = (event->percent_y << 16) / 100;
    z = (event->percent_z << 16) / 100;
    ActorGrowX(mover, x, event->frames);
    ActorGrowY(mover, y, event->frames);
    ActorGrowZ(mover, z, event->frames);
}

/*
 * @routine 860B14CC CutsceneChrZoom2Last
 * WHAT IT DOES: The fifth routine of the CHR ZOOM2 command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrZoom2Last(void) {
    return 0;
}
/*
 * @routine 860B14D4 CutsceneChrUpdownSetup
 * WHAT IT DOES: Readies a new CHR UPDOWN event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrUpdownSetup(void) {
}
/*
 * @routine 860B14DC CutsceneChrUpdownEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR UPDOWN event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrUpdownEdit(void) {
    return 0;
}
/*
 * @routine 860B14E4 CutsceneChrUpdownStart
 * WHAT IT DOES: Takes an actor up or down to a place.
 * HOW: Hands the settings to the mover and sets the motion.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrUpdownStart(ActorMove *event, CutscenePlayer *player, s8 slot) {
    Actor *actor;

    actor = &player->actors[slot];
    CutsceneTrackFind(slot);
    ActorSlideTo(&actor->mover, actor->figure, event->to.x, event->to.y, event->to.z, event->frames);
    ActorStartMotion(actor->figure, event->motion, event->next_motion, event->repeat, -1, event->option);
    ActorSetSignal(actor->figure, event->signal);
}

/*
 * @routine 860B1588 CutsceneChrUpdownLast
 * WHAT IT DOES: The fifth routine of the CHR UPDOWN command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrUpdownLast(void) {
    return 0;
}
/*
 * @routine 860B1590 CutsceneChrFaceSetup
 * WHAT IT DOES: Readies a new CHR FACE event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrFaceSetup(void) {
}
/*
 * @routine 860B1598 CutsceneChrFaceEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR FACE event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrFaceEdit(void) {
    return 0;
}
/*
 * @routine 860B15A0 CutsceneChrFaceStart
 * WHAT IT DOES: Gives an actor a face.
 * HOW: Hands the setting to the figure.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrFaceStart(ActorFace *event, CutscenePlayer *player, s8 slot) {
    ActorSetFace((player->actors + slot)->figure, event->face);
}

/*
 * @routine 860B15E0 CutsceneChrAnime2Setup
 * WHAT IT DOES: Readies a new CHR ANIME2 event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrAnime2Setup(void) {
}
/*
 * @routine 860B15E8 CutsceneChrAnime2Edit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR ANIME2 event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrAnime2Edit(void) {
    return 0;
}
/*
 * @routine 860B15F0 CutsceneChrAnime2Start
 * WHAT IT DOES: Gives an actor a motion while it goes on moving.
 * HOW: As CHR ANIME, but the mover stays under way.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrAnime2Start(ActorAnime *event, CutscenePlayer *player, s8 slot) {
    Actor *actor;

    actor = &player->actors[slot];
    actor->mover.kind = 1;
    ActorStartMotion(actor->figure, event->motion, event->next_motion, event->repeat, -1, -1);
    ActorSetSignal(actor->figure, event->unk2);
}

/*
 * @routine 860B1670 CutsceneChrAnime2Last
 * WHAT IT DOES: The fifth routine of the CHR ANIME2 command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrAnime2Last(void) {
    return 0;
}
/*
 * @routine 860B1678 CutsceneChrMove3Setup
 * WHAT IT DOES: Readies a new CHR MOVE3 event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrMove3Setup(void) {
}
/*
 * @routine 860B1680 CutsceneChrMove3Edit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR MOVE3 event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrMove3Edit(void) {
    return 0;
}
/*
 * @routine 860B1688 CutsceneChrMove3Start
 * WHAT IT DOES: Starts an actor on its way to a place, with no turning motion first.
 * HOW: Hands the settings to the mover and sets the motion.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrMove3Start(ActorMove *event, CutscenePlayer *player, s8 slot) {
    Actor *actor;

    actor = &player->actors[slot];
    CutsceneTrackFind(slot);
    ActorWalkTurning(&actor->mover, actor->figure, event->to.x, event->to.y, event->to.z, event->frames, event->turn);
    ActorStartMotion(actor->figure, event->motion, event->next_motion, event->repeat, -1, event->option);
    ActorSetSignal(actor->figure, event->signal);
}

/*
 * @routine 860B1734 CutsceneChrMove3Last
 * WHAT IT DOES: The fifth routine of the CHR MOVE3 command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrMove3Last(void) {
    return 0;
}
/*
 * @routine 860B173C CutsceneChrModelDispSetup
 * WHAT IT DOES: Readies a new CHR MODEL DISP event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrModelDispSetup(void) {
}
/*
 * @routine 860B1744 CutsceneChrModelDispEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR MODEL DISP event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrModelDispEdit(void) {
    return 0;
}
/*
 * @routine 860B174C CutsceneChrModelDispStart
 * WHAT IT DOES: Sets or clears the mark of one part of an actor, which says whether it is drawn.
 * HOW: The figure keeps a bit for each part.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrModelDispStart(ActorSwitch *event, CutscenePlayer *player, s8 slot) {
    Actor *actor;

    actor = &player->actors[slot];
    if (event->on != 0) {
        ActorShowPart(actor->figure, event->value);
    } else {
        ActorHidePart(actor->figure, event->value);
    }
}

/*
 * @routine 860B17B0 CutsceneChrMoveSightSetup
 * WHAT IT DOES: Readies a new CHR MOVE SIGHT event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrMoveSightSetup(void) {
}
/*
 * @routine 860B17B8 CutsceneChrMoveSightEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR MOVE SIGHT event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrMoveSightEdit(void) {
    return 0;
}
/*
 * @routine 860B17C0 CutsceneChrMoveSightStart
 * WHAT IT DOES: Starts an actor on a way for which the mover also gets a place and two more settings.
 * HOW: Copies the place and hands it on.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrMoveSightStart(ActorSight *event, CutscenePlayer *player, s8 slot) {
    Actor *actor;
    Vec3i to;

    to.x = event->to.x;
    to.y = event->to.y;
    to.z = event->to.z;
    actor = &player->actors[slot];
    ActorThrow(&actor->mover, &to, event->frames, event->climb, event->pull);
    ActorPlayThen(actor->figure, event->motion, event->next_motion, event->repeat);
    ActorSetSignal(actor->figure, event->signal);
}

/*
 * @routine 860B1860 CutsceneChrMoveSightLast
 * WHAT IT DOES: The fifth routine of the CHR MOVE SIGHT command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrMoveSightLast(void) {
    return 0;
}
/*
 * @routine 860B1868 CutsceneChrAlphaSetup
 * WHAT IT DOES: Readies a new CHR ALPHA event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrAlphaSetup(void) {
}
/*
 * @routine 860B1870 CutsceneChrAlphaEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR ALPHA event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrAlphaEdit(void) {
    return 0;
}
/*
 * @routine 860B1878 CutsceneChrAlphaStart
 * WHAT IT DOES: Starts an actor fading to another alpha.
 * HOW: Sets it at once when there are no frames for it or it has that alpha already, else works out the step and marks the actor busy. The colour is kept too but nothing uses it.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrAlphaStart(ActorAlpha *event, CutscenePlayer *player, s8 slot) {
    AlphaWork *work;
    Actor *actor;
    u8 alpha;

    work = CutsceneActorWork(player, slot);
    actor = &player->actors[slot];
    work->frames = event->frames;
    alpha = ActorGetAlpha(actor->figure);
    if (work->frames == 0 || event->alpha == alpha) {
        ActorSetAlpha(actor->figure, event->alpha);
    } else {
        work->red = event->red << 16;
        work->green = event->green << 16;
        work->blue = event->blue << 16;
        work->to = event->alpha << 16;
        work->alpha = ActorGetAlpha(actor->figure) << 16;
        work->step = (work->to - work->alpha) / work->frames;
        CutsceneActorSetBusy(player, slot);
    }
}

/*
 * @routine 860B19B8 CutsceneChrAlphaStep
 * WHAT IT DOES: Goes on with an actor's fading.
 * HOW: Sets the alpha, then steps it; past the end no frames are left, and the next call ends it.
 * Entry: the player, the track. Exit: nothing.
 */
void CutsceneChrAlphaStep(CutscenePlayer *player, s8 slot) {
    AlphaWork *work;
    Actor *actor;

    work = CutsceneActorWork(player, slot);
    actor = &player->actors[slot];
    if (work->frames > 0) {
        ActorSetAlpha(actor->figure, (u8)(work->alpha >> 16));
        work->frames--;
        work->alpha += work->step;
        if (work->step > 0) {
            if (work->to < work->alpha) {
                work->frames = 0;
            }
        } else if (work->step < 0) {
            if (work->alpha < work->to) {
                work->frames = 0;
            }
        } else {
            work->frames = 0;
        }
    } else {
        CutsceneActorSetDone(player, slot);
    }
}

/*
 * @routine 860B1A88 CutsceneChrAlphaLast
 * WHAT IT DOES: The fifth routine of the CHR ALPHA command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrAlphaLast(void) {
    return 0;
}
/*
 * @routine 860B1A90 CutsceneChrPosition2Setup
 * WHAT IT DOES: Readies a new CHR POSITION2 event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrPosition2Setup(void) {
}
/*
 * @routine 860B1A98 CutsceneChrPosition2Edit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR POSITION2 event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrPosition2Edit(void) {
    return 0;
}
/*
 * @routine 860B1AA0 CutsceneChrPosition2Start
 * WHAT IT DOES: Puts an actor somewhere at once, with two more turns than CHR POSITION.
 * HOW: As CHR POSITION.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrPosition2Start(ActorPlace *event, CutscenePlayer *player, s8 slot) {
    Actor *actor;

    actor = &player->actors[slot];
    ActorPut(&actor->mover, event->to.x, event->to.y, event->to.z, event->turn, event->forward_lean, event->side_lean);
    ActorShapeMake(&actor->mover);
    ActorSetPlace(actor->figure, &actor->mover.m);
    ActorStartMotion(actor->figure, event->motion, event->next_motion, event->repeat, -1, event->blend);
    ActorSetSignal(actor->figure, event->signal);
}

/*
 * @routine 860B1B68 CutsceneChrPosition2Last
 * WHAT IT DOES: The fifth routine of the CHR POSITION2 command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrPosition2Last(void) {
    return 0;
}
/*
 * @routine 860B1B70 CutsceneChrTurn3Setup
 * WHAT IT DOES: Readies a new CHR TURN3 event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrTurn3Setup(void) {
}
/*
 * @routine 860B1B78 CutsceneChrTurn3Edit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR TURN3 event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrTurn3Edit(void) {
    return 0;
}
/*
 * @routine 860B1B80 CutsceneChrTurn3Start
 * WHAT IT DOES: Turns an actor on the spot, with three more settings than CHR TURN and no turning motion.
 * HOW: Hands the settings to the mover and sets the motion.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrTurn3Start(ActorTurn *event, CutscenePlayer *player, s8 slot) {
    Actor *actor;

    actor = &player->actors[slot];
    CutsceneTrackFind(slot);
    ActorSpin(&actor->mover, actor->figure, event->turn, event->unk8, event->unk6, event->unkA);
    ActorPlayChain(actor->figure, event->motion, event->next_motion, -1, -1);
}

/*
 * @routine 860B1C10 CutsceneChrTurn3Last
 * WHAT IT DOES: The fifth routine of the CHR TURN3 command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrTurn3Last(void) {
    return 0;
}
/*
 * @routine 860B1C18 CutsceneChrKagedispSetup
 * WHAT IT DOES: Readies a new CHR KAGEDISP event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneChrKagedispSetup(void) {
}
/*
 * @routine 860B1C20 CutsceneChrKagedispEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CHR KAGEDISP event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneChrKagedispEdit(void) {
    return 0;
}
/*
 * @routine 860B1C28 CutsceneChrKagedispStart
 * WHAT IT DOES: Switches an actor's shadow (kage) on or off.
 * HOW: Two routines of the figure, one for each.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneChrKagedispStart(ActorShadow *event, CutscenePlayer *player, s8 slot) {
    Actor *actor;

    actor = &player->actors[slot];
    if (event->on != 0) {
        ActorShowShadow(actor->figure);
    } else {
        ActorHideShadow(actor->figure);
    }
}
