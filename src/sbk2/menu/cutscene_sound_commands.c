/* A cutscene's commands for sounds. */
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
#define PAD_B 0x4000

typedef struct SoundPlay {
    /* 0x0 */ s16 sound;
    /* 0x2 */ s16 volume;
    /* 0x4 */ s16 count;
    /* 0x6 */ s16 interval;
    /* 0x8 */ s16 unk8;
    /* 0xA */ s16 pan;
} SoundPlay;

typedef struct SoundStop {
    /* 0x0 */ s16 frames;
    /* 0x2 */ s16 channel;
} SoundStop;

extern s32 pads_pressed[4];  /* the buttons just pressed on each controller */

void MusicStopChannel();
void CutsceneSoundPlay();
void CutsceneSoundPlayAt();
void CutsceneSoundPreview();
void CutsceneSoundStop();
void RepeatedSoundMake();
void RepeatedSoundMakeAt();

/*
 * @routine 860B20D0 CutsceneSoundTry
 * WHAT IT DOES: Plays a sound with A on the fourth controller and stops it with B, for whoever made the scenes. Nothing is known to reach it.
 * HOW: Looks at the buttons just pressed.
 * Entry: the sound. Exit: nothing.
 */
void CutsceneSoundTry(s32 sound) {
    if (pads_pressed[3] & PAD_A) {
        CutsceneSoundPreview(sound);
    } else if (pads_pressed[3] & PAD_B) {
        CutsceneSoundStop();
    }
}

/*
 * @routine 860B2118 CutsceneSePlaySetup
 * WHAT IT DOES: Readies a new SE PLAY event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneSePlaySetup(void) {
}
/*
 * @routine 860B2120 CutsceneSePlayEdit
 * WHAT IT DOES: Would let a cutscene's editor change a SE PLAY event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSePlayEdit(void) {
    return 0;
}
/*
 * @routine 860B2128 CutsceneSePlayStart
 * WHAT IT DOES: Plays a sound, once or several times.
 * HOW: Once at once; for more a task repeats it.
 * Entry: the event. Exit: nothing.
 */
void CutsceneSePlayStart(SoundPlay *event) {
    if (event->count == 1) {
        CutsceneSoundPlay(event->sound, event->volume, event->pan, event->unk8);
    } else {
        RepeatedSoundMake(event->sound, event->volume, event->pan, event->count, event->unk8, event->interval);
    }
}

/*
 * @routine 860B218C CutsceneSe3dPlaySetup
 * WHAT IT DOES: Readies a new SE3D PLAY event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneSe3dPlaySetup(void) {
}
/*
 * @routine 860B2194 CutsceneSe3dPlayEdit
 * WHAT IT DOES: Would let a cutscene's editor change a SE3D PLAY event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSe3dPlayEdit(void) {
    return 0;
}
/*
 * @routine 860B219C CutsceneSe3dPlayStart
 * WHAT IT DOES: Plays a sound where an actor stands, once or several times.
 * HOW: As SE PLAY, with the actor's figure to tell the place.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneSe3dPlayStart(SoundPlay *event, CutscenePlayer *player, s8 slot) {
    Figure *figure;

    figure = player->actors[slot].figure;
    if (event->count == 1) {
        CutsceneSoundPlayAt(event->sound, event->volume, event->unk8, figure);
    } else {
        RepeatedSoundMakeAt(event->sound, event->volume, event->count, event->unk8, event->interval, figure);
    }
}

/*
 * @routine 860B2220 CutsceneSeStopSetup
 * WHAT IT DOES: Readies a new SE STOP event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneSeStopSetup(void) {
}
/*
 * @routine 860B2228 CutsceneSeStopEdit
 * WHAT IT DOES: Would let a cutscene's editor change a SE STOP event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSeStopEdit(void) {
    return 0;
}
/*
 * @routine 860B2230 CutsceneSeStopStart
 * WHAT IT DOES: Stops a sound in a cutscene.
 * HOW: Hands the two settings on, the second first.
 * Entry: the event. Exit: nothing.
 */
void CutsceneSeStopStart(SoundStop *event) {
    MusicStopChannel(event->channel, event->frames);
}
