/* Sounds for cutscenes, by the numbers the scripts use. */
#include "sbk2.h"

extern const s16 cutscene_sounds[];
extern const s16 cutscene_sound_count;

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
 * HOW: On the channel it is given, or on any free one.
 * Entry: the sound, its volume, its side with 0 in the middle, the channel or 0. Exit: nothing.
 */
void CutsceneSoundPlay(s16 sound, s16 volume, s16 pan, s16 channel) {
    if (channel <= 0) {
        SoundOnceEcho(CutsceneSoundNumber(sound), volume, pan + 0x80, 0);
    } else {
        ChannelPlayEcho(CutsceneSoundNumber(sound), volume, pan + 0x80, 0, channel);
    }
}

/*
 * @routine 860B4BDC CutsceneSoundPlayAt
 * WHAT IT DOES: Plays a sound where an actor stands.
 * HOW: Without an actor it is in the middle of the scene. The volume is not used.
 * Entry: the sound, its volume, the channel or 0, the actor or NULL. Exit: nothing.
 */
void CutsceneSoundPlayAt(s16 sound, s16 volume, s16 channel, Actor *actor) {
    Vec3i at;

    if (actor != NULL) {
        at = actor->at.t;
    } else {
        at.x = 0;
        at.y = 0;
        at.z = 0;
    }
    if (channel <= 0) {
        SoundAt(&at, CutsceneSoundNumber(sound));
    } else {
        SoundAtWithPriority(&at, CutsceneSoundNumber(sound), 0, channel);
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
