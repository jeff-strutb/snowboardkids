/* A cutscene's second group of commands for the screen: a wipe that closes on
 * an actor, and waiting while an actor speaks. */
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

typedef struct Wipe {
    /* 0x0 */ s16 percent;
    /* 0x2 */ s16 frames;
    /* 0x4 */ s16 x;
    /* 0x6 */ s16 y;
    /* 0x8 */ s8 unk8;
    /* 0x9 */ s8 kind;
} Wipe;

typedef struct ActorWait {
    /* 0x0 */ s16 unk0;
    /* 0x2 */ s16 unk2;
    /* 0x4 */ s16 unk4;
} ActorWait;

/* The part of the task at BalloonSetUp that its maker fills in. */
typedef struct ActorWaitTask {
    /* 0x00 */ CutscenePlayer *player;
    /* 0x04 */ Figure *figure;
    /* 0x08 */ u8 pad08[8];
    /* 0x10 */ s16 x;
    /* 0x12 */ s16 y;
    /* 0x14 */ u8 pad14[0x72];
    /* 0x86 */ s16 speech;
} ActorWaitTask;

void IrisTurnOn();
void IrisSetShape();
void IrisSizeTo();
void IrisMoveTo();
void *TaskStart();
void CutscenePlayerWait();
void BalloonSetUp();

/*
 * @routine 860B2800 CutsceneSys2WipeSetup
 * WHAT IT DOES: Readies a new SYS2 WIPE event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneSys2WipeSetup(void) {
}
/*
 * @routine 860B2808 CutsceneSys2WipeEdit
 * WHAT IT DOES: Would let a cutscene's editor change a SYS2 WIPE event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSys2WipeEdit(void) {
    return 0;
}
/*
 * @routine 860B2810 CutsceneSys2WipeStart
 * WHAT IT DOES: Starts a wipe that opens or closes round an actor.
 * HOW: The middle is the actor's place, moved by the settings in steps of 0.2.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneSys2WipeStart(Wipe *event, CutscenePlayer *player, s8 slot) {
    Actor *actor;
    Vec3i at;

    actor = &player->actors[slot];
    at.x = actor->mover.at.x;
    at.y = actor->mover.at.y;
    at.z = actor->mover.at.z;
    at.x += event->x * 0x33333;
    at.y += event->y * 0x33333;
    IrisTurnOn(player->wipe);
    IrisSizeTo(player->wipe, (event->percent << 16) / 100, event->frames);
    IrisMoveTo(player->wipe, &at, event->frames);
    IrisSetShape(player->wipe, event->kind);
}

/*
 * @routine 860B292C CutsceneSys2WipeLast
 * WHAT IT DOES: The fifth routine of the SYS2 WIPE command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSys2WipeLast(void) {
    return 0;
}
/*
 * @routine 860B2934 CutsceneSys2WaitSetup
 * WHAT IT DOES: Readies a new SYS2 WAIT event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneSys2WaitSetup(void) {
}
/*
 * @routine 860B293C CutsceneSys2WaitEdit
 * WHAT IT DOES: Would let a cutscene's editor change a SYS2 WAIT event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSys2WaitEdit(void) {
    return 0;
}
/*
 * @routine 860B2944 CutsceneSys2WaitStart
 * WHAT IT DOES: Stops a cutscene until a task that belongs to an actor lets it go on.
 * HOW: Marks the player as waiting and makes the task; without one the mark is taken back.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneSys2WaitStart(ActorWait *event, CutscenePlayer *player, s8 slot) {
    Actor *actor;
    ActorWaitTask *task;

    actor = &player->actors[slot];
    CutscenePlayerWait(player);
    task = TaskStart(BalloonSetUp, 1, 0, 0x64);
    if (task != NULL) {
        task->player = player;
        task->figure = actor->figure;
        task->x = event->unk2;
        task->y = event->unk4;
        task->speech = event->unk0;
    } else {
        player->waiting = 0;
    }
}
