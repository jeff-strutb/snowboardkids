/* The music thread: all calls of the music player are made there. Who wants
 * something of it fills an order, sends a command and waits for the answer. The
 * many ways to start a sound are here too: with and without a pan, a volume, a
 * priority, a channel (which stops what it played before) and an echo. */
#include "sbk2.h"

#define CHANNELS 16
#define REQUESTS 32
#define EARS 8

/* A sound at a place, asked for in this frame. */
typedef struct SoundRequest {
    /* 0x00 */ s16 sound;
    /* 0x02 */ s16 channel;  /* -1: none, it is started and forgotten */
    /* 0x04 */ s16 priority;
    /* 0x06 */ s16 pitched;  /* it goes on and pitch follows */
    /* 0x08 */ f32 pitch;
    /* 0x0C */ Vec3i at;
    /* 0x18 */ s16 volume;
    /* 0x1A */ s16 pad1A;
} SoundRequest; /* 0x1C */

typedef struct SoundState {
    /* 0x000 */ void *wave_bank;
    /* 0x004 */ void *song_bank;   /* the waves of the song that plays */
    /* 0x008 */ void *song;
    /* 0x00C */ s32 song_handle;
    /* 0x010 */ u16 song_wanted;
    /* 0x012 */ u16 song_loaded;
    /* 0x014 */ u16 song_fade;     /* how slowly it is to stop */
    /* 0x016 */ s16 song_volume;
    /* 0x018 */ s16 song_volume_to;
    /* 0x01A */ u16 song_volume_steps;
    /* 0x01C */ u8 song_reverb;
    /* 0x01D */ u8 song_state;     /* SONG_ below */
    /* 0x01E */ u8 song_stopping;
    /* 0x01F */ u8 pad01F;
    /* 0x020 */ s32 serial;        /* sounds started: of two with one priority the later wins */
    /* 0x024 */ s32 handles[CHANNELS];
    /* 0x064 */ s16 sounds[CHANNELS]; /* what each channel plays */
    /* 0x084 */ s32 request_count;
    /* 0x088 */ SoundRequest requests[REQUESTS];
    /* 0x408 */ s32 ear_count;
    /* 0x40C */ Xform ears[EARS];
    /* 0x50C */ s8 ear_ids[EARS];
    /* 0x514 */ s32 ear_reverbs[EARS];
    /* 0x534 */ s32 near;          /* up to here full volume, in 65536ths of a place's unit */
    /* 0x538 */ s32 far;           /* from here on nothing */
} SoundState; /* 0x53C */

enum { SONG_NONE = 0, SONG_PLAY = 2 };

extern SoundState *sound_state;

/* What a command to the music thread needs. The one who sends it waits for the
 * answer, so one record does. */
typedef struct MusicOrder {
    /* 0x00 */ void *song;
    /* 0x04 */ void *song_bank;
    /* 0x08 */ s32 song_waves; /* in the cartridge */
    /* 0x0C */ s32 sound;
    /* 0x10 */ s32 priority;
    /* 0x14 */ s32 volume;
    /* 0x18 */ s32 pan;
    /* 0x1C */ s32 handle;
    /* 0x20 */ s32 speed;      /* how slowly it fades */
    /* 0x24 */ f32 pitch;
    /* 0x28 */ s32 reverb;
} MusicOrder; /* 0x2C */

enum {
    MUSIC_COUNT_ALL,
    MUSIC_START,
    MUSIC_RESTART,       /* stops the channel's sound first */
    MUSIC_CUT,
    MUSIC_RESTART_PITCHED,
    MUSIC_CHANGE,        /* volume, pan and pitch of one that goes on */
    MUSIC_STOP_SOUNDS,
    MUSIC_STOP,
    MUSIC_COUNT_SOUNDS,
    MUSIC_COUNT,
    MUSIC_SET_BANK,
    MUSIC_START_SONG,
    MUSIC_SET_VOLUME,
    MUSIC_STOP_ALL,
    MUSIC_COUNT_SONGS
};

enum { KIND_SOUNDS = 1, KIND_SONGS = 2, KIND_ALL = 3 };

#define MIDDLE 0x80
#define FULL_VOLUME 0x80
#define SOME_REVERB 12

extern OSThread music_thread;    /* the music thread */
extern u8 music_thread_stack[0x188];   /* its stack */
extern OSMesgQueue music_commands; /* commands */
extern OSMesg music_command_room[1];
extern OSMesgQueue music_answers; /* answers */
extern OSMesg music_answer_room[1];
extern MusicOrder music_order;
extern u8 music_thread_runs;          /* the thread runs */
extern u8 music_stopped_for_good;          /* everything was told to stop, for good */

/* the music player */
s32 EffectPlayWith(s32 sound, s32 volume, s32 pan, s32 restart, s32 priority);
void PlayerStop(s32 kinds, s32 speed);
s32 PlayerCount(s32 kinds);
s32 SoundFadeOut(s32 handle, s32 speed);
s32 SoundCount(s32 handle);
void SoundVolumeSet(s32 handle, s32 volume);
void SoundPanSet(s32 handle, s32 pan);
void SoundPitchSet(s32 handle, f32 pitch);
void SoundReverbSet(s32 handle, s32 reverb);
void BankLoad(void *bank, s32 waves);
s32 SongPlayFromBank(void *bank, void *song);

void SoundCountStarted(void);
void MusicThreadMain(void *arg);

/*
 * @routine 8005758C MusicThreadStart
 * WHAT IT DOES: Starts the music thread.
 * HOW: Makes the queue for commands and the one for answers, then the thread, with priority 6.
 * Entry: nothing. Exit: nothing.
 */
void MusicThreadStart(void) {
    osCreateMesgQueue(&music_commands, music_command_room, 1);
    osCreateMesgQueue(&music_answers, music_answer_room, 1);
    osCreateThread(&music_thread, 11, MusicThreadMain, NULL, music_thread_stack + sizeof(music_thread_stack), 6);
    osStartThread(&music_thread);
}

/*
 * @routine 80057614 MusicThreadMain
 * WHAT IT DOES: The music thread: does what it is told, one command after the other.
 * HOW: Every command is answered; where there is no result the answer is the one before.
 * Entry: nothing is made of it. Exit: never.
 */
void MusicThreadMain(void *arg) {
    OSMesg command;
    s32 result;

    while (1) {
        osRecvMesg(&music_commands, &command, OS_MESG_BLOCK);
        switch ((u32)command) {
        case MUSIC_COUNT_ALL:
            result = PlayerCount(KIND_ALL);
            break;
        case MUSIC_START:
            result = EffectPlayWith(music_order.sound, music_order.volume, music_order.pan, 0, music_order.priority);
            if (music_order.reverb != 0) {
                SoundReverbSet(result, music_order.reverb);
            }
            break;
        case MUSIC_RESTART:
            SoundFadeOut(music_order.handle, 0);
            result = EffectPlayWith(music_order.sound, music_order.volume, music_order.pan, 0, music_order.priority);
            if (music_order.reverb != 0) {
                SoundReverbSet(result, music_order.reverb);
            }
            break;
        case MUSIC_CUT:
            result = SoundFadeOut(music_order.handle, 0);
            break;
        case MUSIC_RESTART_PITCHED:
            SoundFadeOut(music_order.handle, 0);
            result = EffectPlayWith(music_order.sound, music_order.volume, music_order.pan, 0, music_order.priority);
            SoundPitchSet(result, music_order.pitch);
            if (music_order.reverb != 0) {
                SoundReverbSet(result, music_order.reverb);
            }
            break;
        case MUSIC_CHANGE:
            SoundVolumeSet(music_order.handle, music_order.volume);
            SoundPanSet(music_order.handle, music_order.pan);
            SoundPitchSet(music_order.handle, music_order.pitch);
            if (music_order.reverb != 0) {
                SoundReverbSet(music_order.handle, music_order.reverb);
            }
            break;
        case MUSIC_STOP_SOUNDS:
            PlayerStop(KIND_SOUNDS, music_order.speed);
            break;
        case MUSIC_STOP:
            result = SoundFadeOut(music_order.handle, music_order.speed);
            break;
        case MUSIC_COUNT_SOUNDS:
            result = PlayerCount(KIND_SOUNDS);
            break;
        case MUSIC_COUNT:
            result = SoundCount(music_order.handle);
            break;
        case MUSIC_SET_BANK:
            BankLoad(music_order.song_bank, music_order.song_waves);
            break;
        case MUSIC_START_SONG:
            result = SongPlayFromBank(music_order.song_bank, music_order.song);
            if (music_order.reverb != 0) {
                SoundReverbSet(result, music_order.reverb);
            }
            break;
        case MUSIC_SET_VOLUME:
            SoundVolumeSet(music_order.handle, music_order.volume);
            break;
        case MUSIC_STOP_ALL:
            PlayerStop(KIND_ALL, music_order.speed);
            break;
        case MUSIC_COUNT_SONGS:
            result = PlayerCount(KIND_SONGS);
            break;
        }
        osSendMesg(&music_answers, (OSMesg)result, OS_MESG_BLOCK);
    }
}

/*
 * @routine 80057870 MusicStopForGood
 * WHAT IT DOES: Fades everything out for good; the main thread does so before a reset.
 * HOW: Once only, and only when the thread runs.
 * Entry: how slowly. Exit: nothing.
 */
void MusicStopForGood(s32 speed) {
    OSMesg answer;

    if (music_thread_runs != 0 && music_stopped_for_good == 0) {
        music_stopped_for_good++;
        music_order.speed = speed;
        osSendMesg(&music_commands, (OSMesg)MUSIC_STOP_ALL, OS_MESG_BLOCK);
        osRecvMesg(&music_answers, &answer, OS_MESG_BLOCK);
    }
}

/*
 * @routine 800578DC MusicStop
 * WHAT IT DOES: Stops one sound or song.
 * HOW: By its handle.
 * Entry: the handle, how slowly it fades. Exit: nothing.
 */
void MusicStop(s32 handle, s32 speed) {
    OSMesg answer;

    music_order.handle = handle;
    music_order.speed = speed;
    osSendMesg(&music_commands, (OSMesg)MUSIC_STOP, OS_MESG_BLOCK);
    osRecvMesg(&music_answers, &answer, OS_MESG_BLOCK);
}

/*
 * @routine 80057928 MusicSetVolume
 * WHAT IT DOES: Sets the volume of one sound or song.
 * HOW: By its handle.
 * Entry: the handle, the volume. Exit: nothing.
 */
void MusicSetVolume(s32 handle, s32 volume) {
    OSMesg answer;

    music_order.handle = handle;
    music_order.volume = volume;
    osSendMesg(&music_commands, (OSMesg)MUSIC_SET_VOLUME, OS_MESG_BLOCK);
    osRecvMesg(&music_answers, &answer, OS_MESG_BLOCK);
}

/*
 * @routine 80057974 MusicStartSong
 * WHAT IT DOES: Starts a song.
 * HOW: Its bank must be known to the player.
 * Entry: the bank, the song, its echo or 0. Exit: its handle, or 0.
 */
s32 MusicStartSong(void *bank, void *song, s32 reverb) {
    OSMesg answer;

    music_order.song_bank = bank;
    music_order.song = song;
    music_order.reverb = reverb;
    osSendMesg(&music_commands, (OSMesg)MUSIC_START_SONG, OS_MESG_BLOCK);
    osRecvMesg(&music_answers, &answer, OS_MESG_BLOCK);
    return (s32)answer;
}

/*
 * @routine 800579CC MusicStartSongDry
 * WHAT IT DOES: Starts a song without an echo. Nothing is known to call it.
 * HOW: As MusicStartSong.
 * Entry: the bank, the song. Exit: its handle, or 0.
 */
s32 MusicStartSongDry(void *bank, void *song) {
    return MusicStartSong(bank, song, 0);
}

/*
 * @routine 800579E8 MusicSetBank
 * WHAT IT DOES: Tells the player about a bank that was loaded.
 * HOW: It makes its places in the cartridge into places in memory.
 * Entry: the bank, where its waves lie in the cartridge. Exit: nothing.
 */
void MusicSetBank(void *bank, s32 waves) {
    OSMesg answer;

    music_order.song_bank = bank;
    music_order.song_waves = waves;
    osSendMesg(&music_commands, (OSMesg)MUSIC_SET_BANK, OS_MESG_BLOCK);
    osRecvMesg(&music_answers, &answer, OS_MESG_BLOCK);
}

/*
 * @routine 80057A34 MusicIsPlaying
 * WHAT IT DOES: Asks whether a sound or song still plays.
 * HOW: By its handle.
 * Entry: the handle. Exit: on how many channels, 0 when it has ended.
 */
s32 MusicIsPlaying(s32 handle) {
    OSMesg answer;

    music_order.handle = handle;
    osSendMesg(&music_commands, (OSMesg)MUSIC_COUNT, OS_MESG_BLOCK);
    osRecvMesg(&music_answers, &answer, OS_MESG_BLOCK);
    return (s32)answer;
}

/*
 * @routine 80057A7C MusicCountSounds
 * WHAT IT DOES: Asks whether any sound still plays.
 * HOW: Songs do not count.
 * Entry: nothing. Exit: on how many channels.
 */
s32 MusicCountSounds(void) {
    OSMesg answer;

    osSendMesg(&music_commands, (OSMesg)MUSIC_COUNT_SOUNDS, OS_MESG_BLOCK);
    osRecvMesg(&music_answers, &answer, OS_MESG_BLOCK);
    return (s32)answer;
}

/*
 * @routine 80057ABC MusicStopChannel
 * WHAT IT DOES: Stops what plays on a channel.
 * HOW: By the handle kept for it.
 * Entry: the channel, how slowly it fades. Exit: nothing.
 */
void MusicStopChannel(s32 channel, s32 speed) {
    OSMesg answer;

    music_order.handle = sound_state->handles[channel];
    music_order.speed = speed;
    osSendMesg(&music_commands, (OSMesg)MUSIC_STOP, OS_MESG_BLOCK);
    osRecvMesg(&music_answers, &answer, OS_MESG_BLOCK);
}

/*
 * @routine 80057B1C MusicStopSounds
 * WHAT IT DOES: Stops all sounds, but not the song.
 * HOW: Forgets this frame's requests and ears too.
 * Entry: how slowly they fade. Exit: nothing.
 */
void MusicStopSounds(s32 speed) {
    OSMesg answer;

    music_order.speed = speed;
    osSendMesg(&music_commands, (OSMesg)MUSIC_STOP_SOUNDS, OS_MESG_BLOCK);
    osRecvMesg(&music_answers, &answer, OS_MESG_BLOCK);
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
    OSMesg answer;

    music_order.handle = sound_state->handles[channel];
    if (volume > 0) {
        music_order.pan = pan;
        music_order.volume = volume;
        music_order.pitch = pitch;
        music_order.reverb = reverb;
        if (sound_state->handles[channel] == 0 || sound_state->sounds[channel] != sound) {
            music_order.sound = sound;
            music_order.priority = sound_state->serial + (priority << 24);
            osSendMesg(&music_commands, (OSMesg)MUSIC_RESTART_PITCHED, OS_MESG_BLOCK);
            osRecvMesg(&music_answers, &answer, OS_MESG_BLOCK);
            sound_state->handles[channel] = (s32)answer;
            sound_state->sounds[channel] = sound;
            SoundCountStarted();
        } else {
            osSendMesg(&music_commands, (OSMesg)MUSIC_CHANGE, OS_MESG_BLOCK);
            osRecvMesg(&music_answers, &answer, OS_MESG_BLOCK);
        }
    } else {
        osSendMesg(&music_commands, (OSMesg)MUSIC_CUT, OS_MESG_BLOCK);
        osRecvMesg(&music_answers, &answer, OS_MESG_BLOCK);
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
    OSMesg answer;

    music_order.handle = sound_state->handles[channel];
    if (volume > 0) {
        music_order.sound = sound;
        music_order.volume = volume;
        music_order.pan = pan;
        music_order.reverb = reverb;
        music_order.priority = sound_state->serial + (priority << 24);
        osSendMesg(&music_commands, (OSMesg)MUSIC_RESTART, OS_MESG_BLOCK);
        osRecvMesg(&music_answers, &answer, OS_MESG_BLOCK);
        sound_state->handles[channel] = (s32)answer;
        sound_state->sounds[channel] = sound;
        SoundCountStarted();
    } else {
        osSendMesg(&music_commands, (OSMesg)MUSIC_CUT, OS_MESG_BLOCK);
        osRecvMesg(&music_answers, &answer, OS_MESG_BLOCK);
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
    OSMesg answer;

    music_order.handle = sound_state->handles[channel];
    if (volume > 0) {
        music_order.sound = sound;
        music_order.volume = volume;
        music_order.pan = MIDDLE;
        music_order.priority = sound_state->serial + (priority << 24);
        music_order.reverb = reverb;
        osSendMesg(&music_commands, (OSMesg)MUSIC_RESTART, OS_MESG_BLOCK);
        osRecvMesg(&music_answers, &answer, OS_MESG_BLOCK);
        sound_state->handles[channel] = (s32)answer;
        sound_state->sounds[channel] = sound;
        SoundCountStarted();
    } else {
        osSendMesg(&music_commands, (OSMesg)MUSIC_CUT, OS_MESG_BLOCK);
        osRecvMesg(&music_answers, &answer, OS_MESG_BLOCK);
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
    OSMesg answer;

    music_order.handle = sound_state->handles[channel];
    if (volume > 0) {
        music_order.sound = sound;
        music_order.volume = volume;
        music_order.pan = MIDDLE;
        music_order.priority = sound_state->serial;
        music_order.reverb = reverb;
        osSendMesg(&music_commands, (OSMesg)MUSIC_RESTART, OS_MESG_BLOCK);
        osRecvMesg(&music_answers, &answer, OS_MESG_BLOCK);
        sound_state->handles[channel] = (s32)answer;
        sound_state->sounds[channel] = sound;
        SoundCountStarted();
    } else {
        osSendMesg(&music_commands, (OSMesg)MUSIC_CUT, OS_MESG_BLOCK);
        osRecvMesg(&music_answers, &answer, OS_MESG_BLOCK);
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
    OSMesg answer;

    music_order.sound = sound;
    music_order.volume = FULL_VOLUME;
    music_order.pan = MIDDLE;
    music_order.priority = sound_state->serial + (priority << 24);
    music_order.handle = sound_state->handles[channel];
    music_order.reverb = reverb;
    osSendMesg(&music_commands, (OSMesg)MUSIC_RESTART, OS_MESG_BLOCK);
    osRecvMesg(&music_answers, &answer, OS_MESG_BLOCK);
    sound_state->handles[channel] = (s32)answer;
    sound_state->sounds[channel] = sound;
    SoundCountStarted();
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
    OSMesg answer;

    music_order.sound = sound;
    music_order.volume = FULL_VOLUME;
    music_order.pan = MIDDLE;
    music_order.priority = sound_state->serial;
    music_order.handle = sound_state->handles[channel];
    music_order.reverb = reverb;
    osSendMesg(&music_commands, (OSMesg)MUSIC_RESTART, OS_MESG_BLOCK);
    osRecvMesg(&music_answers, &answer, OS_MESG_BLOCK);
    sound_state->handles[channel] = (s32)answer;
    sound_state->sounds[channel] = sound;
    SoundCountStarted();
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
    OSMesg answer;

    music_order.sound = sound;
    music_order.volume = volume;
    music_order.pan = MIDDLE;
    music_order.priority = sound_state->serial + (priority << 24);
    music_order.reverb = reverb;
    osSendMesg(&music_commands, (OSMesg)MUSIC_START, OS_MESG_BLOCK);
    osRecvMesg(&music_answers, &answer, OS_MESG_BLOCK);
    SoundCountStarted();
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
    OSMesg answer;

    music_order.sound = sound;
    music_order.volume = volume;
    music_order.pan = pan;
    music_order.priority = sound_state->serial + (priority << 24);
    music_order.reverb = reverb;
    osSendMesg(&music_commands, (OSMesg)MUSIC_START, OS_MESG_BLOCK);
    osRecvMesg(&music_answers, &answer, OS_MESG_BLOCK);
    SoundCountStarted();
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
    OSMesg answer;

    music_order.sound = sound;
    music_order.volume = volume;
    music_order.pan = pan;
    music_order.priority = sound_state->serial;
    music_order.reverb = reverb;
    osSendMesg(&music_commands, (OSMesg)MUSIC_START, OS_MESG_BLOCK);
    osRecvMesg(&music_answers, &answer, OS_MESG_BLOCK);
    SoundCountStarted();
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
    OSMesg answer;

    music_order.sound = sound;
    music_order.volume = volume;
    music_order.pan = MIDDLE;
    music_order.priority = sound_state->serial;
    music_order.reverb = reverb;
    osSendMesg(&music_commands, (OSMesg)MUSIC_START, OS_MESG_BLOCK);
    osRecvMesg(&music_answers, &answer, OS_MESG_BLOCK);
    SoundCountStarted();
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
    OSMesg answer;

    music_order.sound = sound;
    music_order.volume = FULL_VOLUME;
    music_order.pan = MIDDLE;
    music_order.priority = sound_state->serial + (priority << 24);
    music_order.reverb = reverb;
    osSendMesg(&music_commands, (OSMesg)MUSIC_START, OS_MESG_BLOCK);
    osRecvMesg(&music_answers, &answer, OS_MESG_BLOCK);
    SoundCountStarted();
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
    OSMesg answer;

    music_order.sound = sound;
    music_order.volume = FULL_VOLUME;
    music_order.pan = MIDDLE;
    music_order.priority = sound_state->serial;
    music_order.reverb = reverb;
    osSendMesg(&music_commands, (OSMesg)MUSIC_START, OS_MESG_BLOCK);
    osRecvMesg(&music_answers, &answer, OS_MESG_BLOCK);
    SoundCountStarted();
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
 * HOW: Before the thread runs the answer is none.
 * Entry: nothing. Exit: on how many channels.
 */
s32 MusicCountAll(void) {
    OSMesg answer;

    if (music_thread_runs != 0) {
        osSendMesg(&music_commands, (OSMesg)MUSIC_COUNT_ALL, OS_MESG_BLOCK);
        osRecvMesg(&music_answers, &answer, OS_MESG_BLOCK);
        return (s32)answer;
    }
    return 0;
}

/*
 * @routine 80058638 MusicCountSongs
 * WHAT IT DOES: Asks whether a song still plays.
 * HOW: Before the thread runs the answer is none.
 * Entry: nothing. Exit: on how many channels.
 */
s32 MusicCountSongs(void) {
    OSMesg answer;

    if (music_thread_runs != 0) {
        osSendMesg(&music_commands, (OSMesg)MUSIC_COUNT_SONGS, OS_MESG_BLOCK);
        osRecvMesg(&music_answers, &answer, OS_MESG_BLOCK);
        return (s32)answer;
    }
    return 0;
}
