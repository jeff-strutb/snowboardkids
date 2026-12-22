/* A cutscene's commands for the camera. */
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

typedef struct CameraReset {
    /* 0x00 */ s16 turn;
    /* 0x02 */ s16 tilt;
    /* 0x04 */ s32 y;
    /* 0x08 */ s32 z;
    /* 0x0C */ s32 x;
} CameraReset;

typedef struct CameraMove {
    /* 0x00 */ s16 turn;
    /* 0x02 */ s16 tilt;
    /* 0x04 */ s32 y;
    /* 0x08 */ s32 z;
    /* 0x0C */ s16 frames;
    /* 0x10 */ s32 x;
} CameraMove;

typedef struct CameraShake {
    /* 0x00 */ s16 size;
    /* 0x02 */ s16 frames;
} CameraShake;

typedef struct CameraRotate {
    /* 0x00 */ s16 speed;
    /* 0x02 */ s16 frames;
} CameraRotate;

void CutsceneCameraReset();
void CutsceneCameraTurn();
void CutsceneCameraTilt();
void CutsceneCameraMoveX();
void CutsceneCameraMoveY();
void CutsceneCameraMoveZ();
void CutsceneCameraRotate();
void CutsceneCameraShake();

/*
 * @routine 860B08C0 CutsceneCameraResetSetup
 * WHAT IT DOES: Readies a new CAMERA RESET event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneCameraResetSetup(void) {
}
/*
 * @routine 860B08C8 CutsceneCameraResetEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CAMERA RESET event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneCameraResetEdit(void) {
    return 0;
}
/*
 * @routine 860B08D0 CutsceneCameraResetStart
 * WHAT IT DOES: Puts the camera somewhere at once.
 * HOW: Hands the settings to the camera.
 * Entry: the event, the player. Exit: nothing.
 */
void CutsceneCameraResetStart(CameraReset *event, CutscenePlayer *player) {
    CutsceneCameraReset(player->camera, event->turn, event->tilt, event->y, event->z, event->x);
}

/*
 * @routine 860B0910 CutsceneCameraMoveSetup
 * WHAT IT DOES: Readies a new CAMERA MOVE event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneCameraMoveSetup(void) {
}
/*
 * @routine 860B0918 CutsceneCameraMoveEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CAMERA MOVE event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneCameraMoveEdit(void) {
    return 0;
}
/*
 * @routine 860B0920 CutsceneCameraMoveStart
 * WHAT IT DOES: Starts moving the camera to a new place and turn.
 * HOW: Sets each of the five values on its way, in the same number of frames.
 * Entry: the event, the player. Exit: nothing.
 */
void CutsceneCameraMoveStart(CameraMove *event, CutscenePlayer *player) {
    CutsceneCameraTurn(player->camera, event->turn, event->frames);
    CutsceneCameraTilt(player->camera, event->tilt, event->frames);
    CutsceneCameraMoveX(player->camera, event->x, event->frames);
    CutsceneCameraMoveY(player->camera, event->y, event->frames);
    CutsceneCameraMoveZ(player->camera, event->z, event->frames);
}

/*
 * @routine 860B099C CutsceneCameraMoveLast
 * WHAT IT DOES: The fifth routine of the CAMERA MOVE command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneCameraMoveLast(void) {
    return 0;
}
/*
 * @routine 860B09A4 CutsceneCameraJishinSetup
 * WHAT IT DOES: Readies a new CAMERA JISHIN event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneCameraJishinSetup(void) {
}
/*
 * @routine 860B09AC CutsceneCameraJishinEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CAMERA JISHIN event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneCameraJishinEdit(void) {
    return 0;
}
/*
 * @routine 860B09B4 CutsceneCameraJishinStart
 * WHAT IT DOES: Shakes the camera as in an earthquake (jishin).
 * HOW: The setting counts in steps of 0.64.
 * Entry: the event, the player. Exit: nothing.
 */
void CutsceneCameraJishinStart(CameraShake *event, CutscenePlayer *player) {
    CutsceneCameraShake(player->camera, event->size * 0xA3D7, event->frames);
}

/*
 * @routine 860B09F4 CutsceneCameraRotateSetup
 * WHAT IT DOES: Readies a new CAMERA ROTATE event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneCameraRotateSetup(void) {
}
/*
 * @routine 860B09FC CutsceneCameraRotateEdit
 * WHAT IT DOES: Would let a cutscene's editor change a CAMERA ROTATE event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneCameraRotateEdit(void) {
    return 0;
}
/*
 * @routine 860B0A04 CutsceneCameraRotateStart
 * WHAT IT DOES: Turns the camera on at an even speed.
 * HOW: Hands the settings to the camera.
 * Entry: the event, the player. Exit: nothing.
 */
void CutsceneCameraRotateStart(CameraRotate *event, CutscenePlayer *player) {
    CutsceneCameraRotate(player->camera, event->speed, event->frames);
}

/*
 * @routine 860B0A2C CutsceneCameraRotateLast
 * WHAT IT DOES: The fifth routine of the CAMERA ROTATE command of a cutscene: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneCameraRotateLast(void) {
    return 0;
}
