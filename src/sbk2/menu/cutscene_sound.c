/* Sounds for cutscenes, by the numbers the scripts use. */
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

extern s16 cutscene_sounds[];
extern s16 cutscene_sound_count;

void SoundAt();
void SoundAtWithPriority();
void MusicStopChannel();
void ChannelPlayEcho();
void ChannelPlayFullLowEcho();
void SoundOnceEcho();

/*
 * @routine 860B4AF0 CutsceneSoundCount
 * WHAT IT DOES: Tells how many sounds the scripts can use. Nothing is known to reach it.
 * HOW: Reads the global.
 * Entry: nothing. Exit: how many.
 */
s16 CutsceneSoundCount(void) {
    return cutscene_sound_count;
}

/*
 * @routine 860B4AFC CutsceneSoundNumber
 * WHAT IT DOES: Finds the game's number for a sound of the scripts.
 * HOW: Looks it up; a number past the end becomes the first one.
 * Entry: the script's number. Exit: the game's number.
 */
s16 CutsceneSoundNumber(s16 sound) {
    if (sound >= cutscene_sound_count) {
        sound = 0;
    }
    return cutscene_sounds[sound];
}

/*
 * @routine 860B4B30 CutsceneSoundPlay
 * WHAT IT DOES: Plays a sound of the scripts.
 * HOW: With a number of frames, another routine gets them.
 * Entry: the sound, its volume, its side with 0 in the middle, the frames or 0. Exit: nothing.
 */
void CutsceneSoundPlay(s16 sound, s16 volume, s16 pan, s16 frames) {
    if (frames <= 0) {
        SoundOnceEcho(CutsceneSoundNumber(sound), volume, pan + 0x80, 0);
    } else {
        ChannelPlayEcho(CutsceneSoundNumber(sound), volume, pan + 0x80, 0, frames);
    }
}

/*
 * @routine 860B4BDC CutsceneSoundPlayAt
 * WHAT IT DOES: Plays a sound where a figure stands.
 * HOW: Without a figure it is in the middle of the scene. The volume is not used.
 * Entry: the sound, its volume, the frames or 0, the figure or NULL. Exit: nothing.
 */
void CutsceneSoundPlayAt(s16 sound, s16 volume, s16 frames, Figure *figure) {
    Vec3i at;

    if (figure != NULL) {
        at = figure->m.t;
    } else {
        at.x = 0;
        at.y = 0;
        at.z = 0;
    }
    if (frames <= 0) {
        SoundAt(&at, CutsceneSoundNumber(sound));
    } else {
        SoundAtWithPriority(&at, CutsceneSoundNumber(sound), 0, frames);
    }
}

/*
 * @routine 860B4C80 CutsceneSoundPreview
 * WHAT IT DOES: Plays a sound on its own, to hear what it is.
 * HOW: Hands its number on with 0.
 * Entry: the sound. Exit: nothing.
 */
void CutsceneSoundPreview(s16 sound) {
    ChannelPlayFullLowEcho(CutsceneSoundNumber(sound), 0);
}

/*
 * @routine 860B4CB0 CutsceneSoundStop
 * WHAT IT DOES: Stops the sound at once.
 * HOW: Hands two zeros on.
 * Entry: nothing. Exit: nothing.
 */
void CutsceneSoundStop(void) {
    MusicStopChannel(0, 0);
}
