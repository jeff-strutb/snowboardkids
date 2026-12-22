/* A cutscene's commands for the music. */
#include "sbk2.h"
#include "cutscene.h"

/*
 * @routine 860B0810 CutsceneBgmPlaySetup
 * WHAT IT DOES: Readies a new BGM PLAY event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneBgmPlaySetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B0818 CutsceneBgmPlayEdit
 * WHAT IT DOES: Would let a cutscene's editor change a BGM PLAY event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneBgmPlayEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B0820 CutsceneBgmPlayStart
 * WHAT IT DOES: Starts a song in a cutscene.
 * HOW: Hands the settings on in another order.
 * Entry: the event. Exit: nothing.
 */
void CutsceneBgmPlayStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    MusicPlay *event = &data->music;

    SongPlaySwelling(event->song, event->unk4, event->unk2);
}

/*
 * @routine 860B0848 CutsceneBgmFadeOutSetup
 * WHAT IT DOES: Readies a new BGM FADE OUT event of a cutscene: there is nothing to ready.
 * HOW: Empty.
 * Entry: the event, the player, neither used. Exit: nothing.
 */
void CutsceneBgmFadeOutSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B0850 CutsceneBgmFadeOutEdit
 * WHAT IT DOES: Would let a cutscene's editor change a BGM FADE OUT event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneBgmFadeOutEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B0858 CutsceneBgmFadeOutStart
 * WHAT IT DOES: Fades the song out in a cutscene.
 * HOW: Takes at least four frames for it.
 * Entry: the event. Exit: nothing.
 */
void CutsceneBgmFadeOutStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    MusicFade *event = &data->music_fade;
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
void CutsceneBgmVolumeSetup(CutsceneData *data, CutscenePlayer *player, s8 slot) {
}

/*
 * @routine 860B088C CutsceneBgmVolumeEdit
 * WHAT IT DOES: Would let a cutscene's editor change a BGM VOLUME event: left empty.
 * HOW: Returns 0.
 * Entry: nothing it uses. Exit: 0.
 */
s32 CutsceneBgmVolumeEdit(CutsceneData *data, CutscenePlayer *player, s32 a, s32 b, s32 c, s8 slot) {
    return 0;
}

/*
 * @routine 860B0894 CutsceneBgmVolumeStart
 * WHAT IT DOES: Changes the song's volume in a cutscene.
 * HOW: Hands the two settings on, the second first.
 * Entry: the event. Exit: nothing.
 */
void CutsceneBgmVolumeStart(CutsceneData *data, CutscenePlayer *player, s8 slot) {
    MusicVolume *event = &data->music_volume;

    SongSetVolume(event->unk2, event->unk0);
}
