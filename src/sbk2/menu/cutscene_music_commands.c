/* A cutscene's commands for the music. */
#include "sbk2.h"

typedef struct MusicPlay {
    /* 0x0 */ s16 song;
    /* 0x2 */ u16 unk2;
    /* 0x4 */ u16 unk4;
} MusicPlay;

typedef struct MusicFade {
    /* 0x0 */ s16 frames;
} MusicFade;

typedef struct MusicVolume {
    /* 0x0 */ u16 unk0;
    /* 0x2 */ u16 unk2;
} MusicVolume;

void SongPlaySwelling();
void SongSetVolume();
void SongFadeOut();

/*
 * @routine 860B0810 CutsceneBgmPlaySetup
 * WHAT IT DOES: Readies a new BGM PLAY event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneBgmPlaySetup(void) {
}
/*
 * @routine 860B0818 CutsceneBgmPlayEdit
 * WHAT IT DOES: Would let a cutscene's editor change a BGM PLAY event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneBgmPlayEdit(void) {
    return 0;
}
/*
 * @routine 860B0820 CutsceneBgmPlayStart
 * WHAT IT DOES: Starts a song in a cutscene.
 * HOW: Hands the settings on in another order.
 * Entry: the event. Exit: nothing.
 */
void CutsceneBgmPlayStart(MusicPlay *event) {
    SongPlaySwelling(event->song, event->unk4, event->unk2);
}

/*
 * @routine 860B0848 CutsceneBgmFadeOutSetup
 * WHAT IT DOES: Readies a new BGM FADE OUT event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneBgmFadeOutSetup(void) {
}
/*
 * @routine 860B0850 CutsceneBgmFadeOutEdit
 * WHAT IT DOES: Would let a cutscene's editor change a BGM FADE OUT event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneBgmFadeOutEdit(void) {
    return 0;
}
/*
 * @routine 860B0858 CutsceneBgmFadeOutStart
 * WHAT IT DOES: Fades the song out in a cutscene.
 * HOW: Takes at least four frames for it.
 * Entry: the event. Exit: nothing.
 */
void CutsceneBgmFadeOutStart(MusicFade *event) {
    s32 frames;

    frames = event->frames;
    if (frames < 4) {
        frames = 4;
    }
    SongFadeOut(frames);
}

/*
 * @routine 860B0884 CutsceneBgmVolumeSetup
 * WHAT IT DOES: Readies a new BGM VOLUME event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneBgmVolumeSetup(void) {
}
/*
 * @routine 860B088C CutsceneBgmVolumeEdit
 * WHAT IT DOES: Would let a cutscene's editor change a BGM VOLUME event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneBgmVolumeEdit(void) {
    return 0;
}
/*
 * @routine 860B0894 CutsceneBgmVolumeStart
 * WHAT IT DOES: Changes the song's volume in a cutscene.
 * HOW: Hands the two settings on, the second first.
 * Entry: the event. Exit: nothing.
 */
void CutsceneBgmVolumeStart(MusicVolume *event) {
    SongSetVolume(event->unk2, event->unk0);
}
