/* The many ways to start and stop a sound: with and without a pan, a volume, a
 * priority, a channel (which stops what it played before) and an echo. The music
 * player belongs to the mixer's thread, so each of its calls here is made with that
 * held off (MachineSoundLock). */
#include "music.h"

#define FULL 0x80
#define SOME_REVERB 12
#define KIND_ALL (KIND_EFFECTS | KIND_SONGS)

static u8 music_runs;               /* the player was started */
static u8 music_stopped_for_good;   /* everything was told to stop, for good */

/*
 * @routine 8005758C MusicThreadStart
 * WHAT IT DOES: Starts the music.
 * HOW: The mixer's thread sets out; from now on it calls the player.
 * Entry: nothing. Exit: nothing.
 */
void MusicThreadStart(void) {
    MachineSoundStart();
    music_runs = 1;
}

/*
 * WHAT IT DOES: Starts a sound effect in the player.
 * HOW: What plays under the handle goes at once. A pitch and an echo are set when there
 *   is one.
 * Entry: the sound, its volume, pan and priority, the handle or 0, its pitch or 0, its
 *   echo or 0. Exit: its handle, 0 when no channel was to be had.
 */
static s32 EffectStart(s32 sound, s32 volume, s32 pan, s32 priority, s32 handle, f32 pitch, s32 reverb) {
    s32 started;

    MachineSoundLock();
    SoundFadeOut(handle, 0);
    started = EffectPlayWith(sound, volume, pan, 0, priority);
    if (pitch != 0.0f) {
        SoundPitchSet(started, pitch);
    }
    if (reverb != 0) {
        SoundReverbSet(started, reverb);
    }
    MachineSoundUnlock();
    return started;
}

/*
 * WHAT IT DOES: Starts a sound that is forgotten.
 * Entry: the sound, its volume and pan, its priority with the count of sounds, its echo
 *   or 0. Exit: nothing.
 */
static void EffectStartOnce(s32 sound, s32 volume, s32 pan, s32 priority, s32 reverb) {
    EffectStart(sound, volume, pan, priority, 0, 0.0f, reverb);
    SoundCountStarted();
}

/*
 * WHAT IT DOES: Finds the handle of what a channel plays.
 * HOW: The cutscenes' scripts use channels up to 151. The handle of one from 16 on lies in what
 *   follows the handles: up to 23 in the sounds of two channels, the first of them the high half,
 *   behind them in the requests, which may have been written over it.
 * Entry: the channel. Exit: the handle, or whatever lies there.
 */
static s32 ChannelHandle(s32 channel) {
    const s16 *halves;

    if (channel >= SOUND_CHANNELS && channel < SOUND_CHANNELS + SOUND_CHANNELS / 2) {
        halves = &sound_state->sounds[(channel - SOUND_CHANNELS) * 2];
        return (s32)((u32)(u16)halves[0] << 16 | (u16)halves[1]);
    }
    return sound_state->far_handles[channel];
}

/*
 * WHAT IT DOES: Notes what a channel plays from now on.
 * HOW: As ChannelHandle. The sound of a channel from 16 on goes into the requests too.
 * Entry: the channel, the handle, the sound. Exit: nothing.
 */
static void ChannelKeep(s32 channel, s32 handle, s32 sound) {
    s16 *halves;

    if (channel >= SOUND_CHANNELS && channel < SOUND_CHANNELS + SOUND_CHANNELS / 2) {
        halves = &sound_state->sounds[(channel - SOUND_CHANNELS) * 2];
        halves[0] = handle >> 16;
        halves[1] = handle;
    } else {
        sound_state->far_handles[channel] = handle;
    }
    sound_state->far_sounds[2 * SOUND_CHANNELS + channel] = sound;
}

/*
 * WHAT IT DOES: Starts a sound on a channel, in place of what plays there.
 * Entry: the sound, its volume and pan, its priority with the count of sounds, the
 *   channel, its pitch or 0, its echo or 0. Exit: nothing.
 */
static void EffectStartOn(s32 sound, s32 volume, s32 pan, s32 priority, s32 channel, f32 pitch, s32 reverb) {
    ChannelKeep(channel, EffectStart(sound, volume, pan, priority, ChannelHandle(channel), pitch, reverb), sound);
    SoundCountStarted();
}

/*
 * @routine 80057870 MusicStopForGood
 * WHAT IT DOES: Fades everything out for good; the main thread does so before a reset.
 * HOW: Once only, and only when the player runs.
 * Entry: how slowly. Exit: nothing.
 */
void MusicStopForGood(s32 speed) {
    if (music_runs != 0 && music_stopped_for_good == 0) {
        music_stopped_for_good++;
        MachineSoundLock();
        PlayerStop(KIND_ALL, speed);
        MachineSoundUnlock();
    }
}

/*
 * @routine 800578DC MusicStop
 * WHAT IT DOES: Stops one sound or song.
 * HOW: By its handle.
 * Entry: the handle, how slowly it fades. Exit: nothing.
 */
void MusicStop(s32 handle, s32 speed) {
    MachineSoundLock();
    SoundFadeOut(handle, speed);
    MachineSoundUnlock();
}

/*
 * @routine 80057928 MusicSetVolume
 * WHAT IT DOES: Sets the volume of one sound or song.
 * HOW: By its handle.
 * Entry: the handle, the volume. Exit: nothing.
 */
void MusicSetVolume(s32 handle, s32 volume) {
    MachineSoundLock();
    SoundVolumeSet(handle, volume);
    MachineSoundUnlock();
}

/*
 * @routine 80057974 MusicStartSong
 * WHAT IT DOES: Starts a song.
 * HOW: The echo is set before its first note.
 * Entry: the bank, the song, its echo or 0. Exit: its handle, or 0.
 */
s32 MusicStartSong(const struct WaveBankFile *bank, const struct SongFile *song, s32 reverb) {
    s32 handle;

    MachineSoundLock();
    handle = SongPlayFromBank(bank, song);
    if (reverb != 0) {
        SoundReverbSet(handle, reverb);
    }
    MachineSoundUnlock();
    return handle;
}

/*
 * @routine 800579CC MusicStartSongDry
 * WHAT IT DOES: Starts a song without an echo. Nothing is known to call it.
 * HOW: As MusicStartSong.
 * Entry: the bank, the song. Exit: its handle, or 0.
 */
s32 MusicStartSongDry(const struct WaveBankFile *bank, const struct SongFile *song) {
    return MusicStartSong(bank, song, 0);
}

/*
 * @routine 80057A34 MusicIsPlaying
 * WHAT IT DOES: Asks whether a sound or song still plays.
 * HOW: By its handle.
 * Entry: the handle. Exit: on how many channels, 0 when it has ended.
 */
s32 MusicIsPlaying(s32 handle) {
    s32 count;

    MachineSoundLock();
    count = SoundCount(handle);
    MachineSoundUnlock();
    return count;
}

/*
 * @routine 80057A7C MusicCountSounds
 * WHAT IT DOES: Asks whether any sound still plays.
 * HOW: Songs do not count.
 * Entry: nothing. Exit: on how many channels.
 */
s32 MusicCountSounds(void) {
    s32 count;

    MachineSoundLock();
    count = PlayerCount(KIND_EFFECTS);
    MachineSoundUnlock();
    return count;
}

/*
 * @routine 80057ABC MusicStopChannel
 * WHAT IT DOES: Stops what plays on a channel.
 * HOW: By the handle kept for it.
 * Entry: the channel, how slowly it fades. Exit: nothing.
 */
void MusicStopChannel(s32 channel, s32 speed) {
    MusicStop(ChannelHandle(channel), speed);
}

/*
 * @routine 80057B1C MusicStopSounds
 * WHAT IT DOES: Stops all sounds, but not the song.
 * HOW: Forgets this tick's requests and ears too.
 * Entry: how slowly they fade. Exit: nothing.
 */
void MusicStopSounds(s32 speed) {
    MachineSoundLock();
    PlayerStop(KIND_EFFECTS, speed);
    MachineSoundUnlock();
    sound_state->request_count = 0;
    sound_state->ear_count = 0;
}

/*
 * @routine 80057B70 ChannelKeepPitched
 * WHAT IT DOES: Keeps a sound with a pitch going on a channel.
 * HOW: A sound that is there already is only changed; another is stopped and this one started. At volume 0 the channel falls silent.
 * Entry: the sound, its volume, pan, pitch and priority, the channel, its echo or 0. Exit: nothing.
 */
void ChannelKeepPitched(s32 sound, s32 volume, s32 pan, f32 pitch, s32 priority, s32 channel, s32 reverb) {
    s32 handle;

    handle = ChannelHandle(channel);
    if (volume <= 0) {
        MusicStop(handle, 0);
    } else if (handle == 0 || sound_state->far_sounds[2 * SOUND_CHANNELS + channel] != sound) {
        EffectStartOn(sound, volume, pan, sound_state->serial + (priority << 24), channel, pitch, reverb);
    } else {
        MachineSoundLock();
        SoundVolumeSet(handle, volume);
        SoundPanSet(handle, pan);
        SoundPitchSet(handle, pitch);
        if (reverb != 0) {
            SoundReverbSet(handle, reverb);
        }
        MachineSoundUnlock();
    }
}

/*
 * @routine 80057CB4 ChannelKeepPitchedEcho
 * WHAT IT DOES: Keeps a sound with a pitch going on a channel, with some echo. Nothing is known to call it.
 * HOW: As ChannelKeepPitched, echo 12.
 * Entry: as there, without the echo. Exit: nothing.
 */
void ChannelKeepPitchedEcho(s32 sound, s32 volume, s32 pan, f32 pitch, s32 priority, s32 channel) {
    ChannelKeepPitched(sound, volume, pan, pitch, priority, channel, SOME_REVERB);
}

/*
 * @routine 80057CE4 ChannelPlay
 * WHAT IT DOES: Plays a sound on a channel, in place of what plays there.
 * HOW: At volume 0 the channel only falls silent.
 * Entry: the sound, its volume, pan and priority, the channel, its echo or 0. Exit: nothing.
 */
void ChannelPlay(s32 sound, s32 volume, s32 pan, s32 priority, s32 channel, s32 reverb) {
    if (volume > 0) {
        EffectStartOn(sound, volume, pan, sound_state->serial + (priority << 24), channel, 0.0f, reverb);
    } else {
        MusicStop(ChannelHandle(channel), 0);
    }
}

/*
 * @routine 80057DF0 ChannelPlayEcho
 * WHAT IT DOES: Plays a sound on a channel with some echo.
 * HOW: As ChannelPlay, echo 12.
 * Entry: as there, without the echo. Exit: nothing.
 */
void ChannelPlayEcho(s32 sound, s32 volume, s32 pan, s32 priority, s32 channel) {
    ChannelPlay(sound, volume, pan, priority, channel, SOME_REVERB);
}

/*
 * @routine 80057E18 ChannelPlayMiddle
 * WHAT IT DOES: Plays a sound on a channel, from the middle.
 * HOW: At volume 0 the channel only falls silent.
 * Entry: the sound, its volume and priority, the channel, its echo or 0. Exit: nothing.
 */
void ChannelPlayMiddle(s32 sound, s32 volume, s32 priority, s32 channel, s32 reverb) {
    if (volume > 0) {
        EffectStartOn(sound, volume, AS_WRITTEN, sound_state->serial + (priority << 24), channel, 0.0f, reverb);
    } else {
        MusicStop(ChannelHandle(channel), 0);
    }
}

/*
 * @routine 80057F28 ChannelPlayMiddleEcho
 * WHAT IT DOES: Plays a sound on a channel, from the middle, with some echo. Nothing is known to call it.
 * HOW: As ChannelPlayMiddle, echo 12.
 * Entry: as there, without the echo. Exit: nothing.
 */
void ChannelPlayMiddleEcho(s32 sound, s32 volume, s32 priority, s32 channel) {
    ChannelPlayMiddle(sound, volume, priority, channel, SOME_REVERB);
}

/*
 * @routine 80057F48 ChannelPlayMiddleLow
 * WHAT IT DOES: Plays a sound on a channel, from the middle, with the least priority.
 * HOW: At volume 0 the channel only falls silent.
 * Entry: the sound, its volume, the channel, its echo or 0. Exit: nothing.
 */
void ChannelPlayMiddleLow(s32 sound, s32 volume, s32 channel, s32 reverb) {
    if (volume > 0) {
        EffectStartOn(sound, volume, AS_WRITTEN, sound_state->serial, channel, 0.0f, reverb);
    } else {
        MusicStop(ChannelHandle(channel), 0);
    }
}

/*
 * @routine 80058048 ChannelPlayMiddleLowEcho
 * WHAT IT DOES: Plays a sound on a channel, from the middle, with the least priority, with some echo. Nothing is known to call it.
 * HOW: As ChannelPlayMiddleLow, echo 12.
 * Entry: as there, without the echo. Exit: nothing.
 */
void ChannelPlayMiddleLowEcho(s32 sound, s32 volume, s32 channel) {
    ChannelPlayMiddleLow(sound, volume, channel, SOME_REVERB);
}

/*
 * @routine 80058064 ChannelPlayFull
 * WHAT IT DOES: Plays a sound on a channel at full volume, from the middle.
 * HOW: In place of what plays there.
 * Entry: the sound, its priority, the channel, its echo or 0. Exit: nothing.
 */
void ChannelPlayFull(s32 sound, s32 priority, s32 channel, s32 reverb) {
    EffectStartOn(sound, FULL, AS_WRITTEN, sound_state->serial + (priority << 24), channel, 0.0f, reverb);
}

/*
 * @routine 80058138 ChannelPlayFullEcho
 * WHAT IT DOES: Plays a sound on a channel at full volume with some echo. Nothing is known to call it.
 * HOW: As ChannelPlayFull, echo 12.
 * Entry: as there, without the echo. Exit: nothing.
 */
void ChannelPlayFullEcho(s32 sound, s32 priority, s32 channel) {
    ChannelPlayFull(sound, priority, channel, SOME_REVERB);
}

/*
 * @routine 80058154 ChannelPlayFullLow
 * WHAT IT DOES: Plays a sound on a channel at full volume, with the least priority.
 * HOW: In place of what plays there.
 * Entry: the sound, the channel, its echo or 0. Exit: nothing.
 */
void ChannelPlayFullLow(s32 sound, s32 channel, s32 reverb) {
    EffectStartOn(sound, FULL, AS_WRITTEN, sound_state->serial, channel, 0.0f, reverb);
}

/*
 * @routine 80058220 ChannelPlayFullLowEcho
 * WHAT IT DOES: Plays a sound on a channel at full volume, with the least priority, with some echo.
 * HOW: As ChannelPlayFullLow, echo 12.
 * Entry: as there, without the echo. Exit: nothing.
 */
void ChannelPlayFullLowEcho(s32 sound, s32 channel) {
    ChannelPlayFullLow(sound, channel, SOME_REVERB);
}

/*
 * @routine 8005823C SoundOnceMiddle
 * WHAT IT DOES: Plays a sound once, from the middle.
 * HOW: Started and forgotten.
 * Entry: the sound, its volume, its priority, its echo or 0. Exit: nothing.
 */
void SoundOnceMiddle(s32 sound, s32 volume, s32 priority, s32 reverb) {
    EffectStartOnce(sound, volume, AS_WRITTEN, sound_state->serial + (priority << 24), reverb);
}

/*
 * @routine 800582C0 SoundOnceMiddleEcho
 * WHAT IT DOES: Plays a sound once, from the middle, with some echo. Nothing is known to call it.
 * HOW: As SoundOnceMiddle, echo 12.
 * Entry: as there, without the echo. Exit: nothing.
 */
void SoundOnceMiddleEcho(s32 sound, s32 volume, s32 priority) {
    SoundOnceMiddle(sound, volume, priority, SOME_REVERB);
}

/*
 * @routine 800582DC SoundOnce
 * WHAT IT DOES: Plays a sound once.
 * HOW: Started and forgotten.
 * Entry: the sound, its volume, pan and priority, its echo or 0. Exit: nothing.
 */
void SoundOnce(s32 sound, s32 volume, s32 pan, s32 priority, s32 reverb) {
    EffectStartOnce(sound, volume, pan, sound_state->serial + (priority << 24), reverb);
}

/*
 * @routine 80058360 SoundOnceEcho
 * WHAT IT DOES: Plays a sound once with some echo.
 * HOW: As SoundOnce, echo 12.
 * Entry: as there, without the echo. Exit: nothing.
 */
void SoundOnceEcho(s32 sound, s32 volume, s32 pan, s32 priority) {
    SoundOnce(sound, volume, pan, priority, SOME_REVERB);
}

/*
 * @routine 80058380 SoundOnceLow
 * WHAT IT DOES: Plays a sound once with the least priority.
 * HOW: Started and forgotten.
 * Entry: the sound, its volume and pan, its echo or 0. Exit: nothing.
 */
void SoundOnceLow(s32 sound, s32 volume, s32 pan, s32 reverb) {
    EffectStartOnce(sound, volume, pan, sound_state->serial, reverb);
}

/*
 * @routine 800583F8 SoundOnceLowEcho
 * WHAT IT DOES: Plays a sound once with the least priority, with some echo. Nothing is known to call it.
 * HOW: As SoundOnceLow, echo 12.
 * Entry: as there, without the echo. Exit: nothing.
 */
void SoundOnceLowEcho(s32 sound, s32 volume, s32 pan) {
    SoundOnceLow(sound, volume, pan, SOME_REVERB);
}

/*
 * @routine 80058414 SoundOnceMiddleLow
 * WHAT IT DOES: Plays a sound once from the middle, with the least priority.
 * HOW: Started and forgotten.
 * Entry: the sound, its volume, its echo or 0. Exit: nothing.
 */
void SoundOnceMiddleLow(s32 sound, s32 volume, s32 reverb) {
    EffectStartOnce(sound, volume, AS_WRITTEN, sound_state->serial, reverb);
}

/*
 * @routine 80058490 SoundOnceMiddleLowEcho
 * WHAT IT DOES: Plays a sound once from the middle, with the least priority, with some echo. Nothing is known to call it.
 * HOW: As SoundOnceMiddleLow, echo 12.
 * Entry: as there, without the echo. Exit: nothing.
 */
void SoundOnceMiddleLowEcho(s32 sound, s32 volume) {
    SoundOnceMiddleLow(sound, volume, SOME_REVERB);
}

/*
 * @routine 800584AC SoundOnceFull
 * WHAT IT DOES: Plays a sound once at full volume.
 * HOW: Started and forgotten.
 * Entry: the sound, its priority, its echo or 0. Exit: nothing.
 */
void SoundOnceFull(s32 sound, s32 priority, s32 reverb) {
    EffectStartOnce(sound, FULL, AS_WRITTEN, sound_state->serial + (priority << 24), reverb);
}

/*
 * @routine 80058530 SoundOnceFullEcho
 * WHAT IT DOES: Plays a sound once at full volume with some echo.
 * HOW: As SoundOnceFull, echo 12.
 * Entry: as there, without the echo. Exit: nothing.
 */
void SoundOnceFullEcho(s32 sound, s32 priority) {
    SoundOnceFull(sound, priority, SOME_REVERB);
}

/*
 * @routine 8005854C SoundOnceFullLow
 * WHAT IT DOES: Plays a sound once at full volume, with the least priority.
 * HOW: Started and forgotten.
 * Entry: the sound, its echo or 0. Exit: nothing.
 */
void SoundOnceFullLow(s32 sound, s32 reverb) {
    EffectStartOnce(sound, FULL, AS_WRITTEN, sound_state->serial, reverb);
}

/*
 * @routine 800585C8 SoundOnceFullLowEcho
 * WHAT IT DOES: Plays a sound once at full volume, with the least priority, with some echo.
 * HOW: As SoundOnceFullLow, echo 12.
 * Entry: as there, without the echo. Exit: nothing.
 */
void SoundOnceFullLowEcho(s32 sound) {
    SoundOnceFullLow(sound, SOME_REVERB);
}

/*
 * @routine 800585E4 MusicCountAll
 * WHAT IT DOES: Asks whether anything still plays. Nothing is known to call it.
 * HOW: Before the player runs the answer is none.
 * Entry: nothing. Exit: on how many channels.
 */
s32 MusicCountAll(void) {
    s32 count;

    if (music_runs == 0) {
        return 0;
    }
    MachineSoundLock();
    count = PlayerCount(KIND_ALL);
    MachineSoundUnlock();
    return count;
}

/*
 * @routine 80058638 MusicCountSongs
 * WHAT IT DOES: Asks whether a song still plays.
 * HOW: Before the player runs the answer is none.
 * Entry: nothing. Exit: on how many channels.
 */
s32 MusicCountSongs(void) {
    s32 count;

    if (music_runs == 0) {
        return 0;
    }
    MachineSoundLock();
    count = PlayerCount(KIND_SONGS);
    MachineSoundUnlock();
    return count;
}
