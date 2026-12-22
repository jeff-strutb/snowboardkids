/* A cutscene's commands for sounds. */
#include "sbk2.h"
#include "cutscene.h"

#define PAD_A 0x8000
#define PAD_B 0x4000

extern s32 pads_pressed[4];  /* the buttons just pressed on each controller */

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
void CutsceneSePlaySetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B2120 CutsceneSePlayEdit
 * WHAT IT DOES: Would let a cutscene's editor change a SE PLAY event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSePlayEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B2128 CutsceneSePlayStart
 * WHAT IT DOES: Plays a sound, once or several times.
 * HOW: Once at once; for more a task repeats it.
 * Entry: the event. Exit: nothing.
 */
void CutsceneSePlayStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    SoundPlay *event = &data->sound;

    if (event->count == 1) {
        CutsceneSoundPlay(event->sound, event->volume, event->pan, event->frames);
    } else {
        RepeatedSoundMake(event->sound, event->volume, event->pan, event->count, event->frames, event->interval);
    }
}

/*
 * @routine 860B218C CutsceneSe3dPlaySetup
 * WHAT IT DOES: Readies a new SE3D PLAY event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneSe3dPlaySetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B2194 CutsceneSe3dPlayEdit
 * WHAT IT DOES: Would let a cutscene's editor change a SE3D PLAY event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSe3dPlayEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B219C CutsceneSe3dPlayStart
 * WHAT IT DOES: Plays a sound where an actor stands, once or several times.
 * HOW: As SE PLAY, with the track's actor to tell the place.
 * Entry: the event, the player, the track. Exit: nothing.
 */
void CutsceneSe3dPlayStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    SoundPlay *event = &data->sound;
    Actor *actor;

    actor = player->actors[slot].actor;
    if (event->count == 1) {
        CutsceneSoundPlayAt(event->sound, event->volume, event->frames, actor);
    } else {
        RepeatedSoundMakeAt(event->sound, event->volume, event->count, event->frames, event->interval, actor);
    }
}

/*
 * @routine 860B2220 CutsceneSeStopSetup
 * WHAT IT DOES: Readies a new SE STOP event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneSeStopSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B2228 CutsceneSeStopEdit
 * WHAT IT DOES: Would let a cutscene's editor change a SE STOP event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneSeStopEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B2230 CutsceneSeStopStart
 * WHAT IT DOES: Stops a sound in a cutscene.
 * HOW: Hands the two settings on, the second first.
 * Entry: the event. Exit: nothing.
 */
void CutsceneSeStopStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    SoundStop *event = &data->sound_stop;

    MusicStopChannel(event->channel, event->frames);
}
