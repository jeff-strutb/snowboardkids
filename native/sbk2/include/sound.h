/* sound.h: the sound as the game sees it: the sounds asked for at places, the ears they
 * are heard from, and the song. sbk2.h includes it; it needs Vec3i and Xform of there.
 *
 * What the rest of the game calls (functions.h has the prototypes):
 *
 *   SoundSceneBegin                 the scene that makes the sound (made once, at the start)
 *   SoundPutEar, SoundPutEarWithEcho, SoundAddEar
 *                                   an ear for this tick, in every tick a place is to be
 *                                   heard from: with none up the tick's requests are dropped
 *   SoundSetReach                   how far sounds are heard
 *   SoundAt                         a sound at a place, once
 *   SoundAtWithPriority             the same on a channel, in place of what plays there
 *   SoundAtPitchedWithVolume        a sound that goes on, its pitch and volume followed
 *   SoundOnce...                    a sound without a place, once
 *   ChannelPlay...                  a sound without a place on a channel
 *   MusicStopChannel, MusicStopSounds, MusicStopForGood
 *   SongPlay, SongPlaySwelling, SongSetVolume, SongFadeOut
 *
 * A sound that is to start once is asked for in one tick only: on a whole step
 * (TickWhole) or where a state changes. One that goes on may be asked for in every tick.
 * Times given to these routines (SongSetVolume's steps) are the original's steps, a
 * thirtieth of a second each; fades (speed) are the music player's updates, 60 a second.
 * The player runs in the mixer's thread by its own clock (MachineSoundLock). */
#ifndef SOUND_H
#define SOUND_H
#include "types.h"

#define SOUND_CHANNELS 16       /* what a sound's channel may be, 0 to 15 */
#define SOUND_FAR_CHANNELS 152  /* what the cutscenes' scripts use as one, 0 to 151 */
#define SOUND_REQUESTS 32       /* in one tick */
#define SOUND_EARS 8

struct WaveBankFile;            /* src/sound/sound_data.h */
struct SongFile;

/* A sound at a place, asked for in this tick. */
typedef struct SoundRequest {
    s16 sound;
    s16 channel;                /* -1: none, it is started and forgotten */
    s16 priority;
    s16 pitched;                /* it goes on and pitch follows */
    f32 pitch;                  /* in semitones, 0 as written */
    Vec3i at;
    s16 volume;                 /* 0x80 as written */
} SoundRequest;

enum { SONG_NONE = 0, SONG_PLAY = 2 };

/* The memory of the sound's scene. */
typedef struct SoundState {
    const struct WaveBankFile *wave_bank;   /* the waves of the sound effects */
    const struct WaveBankFile *song_bank;   /* the waves of the song that plays */
    const struct SongFile *song;
    s32 song_handle;
    u16 song_wanted;
    u16 song_loaded;
    u16 song_fade;              /* how slowly it is to stop */
    s16 song_volume;
    s16 song_volume_to;
    u16 song_volume_steps;
    u8 song_reverb;
    u8 song_state;              /* SONG_ above */
    u8 song_stopping;
    s32 serial;                 /* sounds started: of two with one priority the later wins */
    /* The scripts' channels from 16 on have no place of their own: their handles and sounds
     * lie in the channels' sounds and in the requests, as in the original (ChannelHandle,
     * music_thread.c). These four lie as they did on the console. */
    union {
        struct {
            s32 handles[SOUND_CHANNELS];
            s16 sounds[SOUND_CHANNELS]; /* what each channel plays */
            s32 request_count;
            SoundRequest requests[SOUND_REQUESTS];
        };
        s32 far_handles[SOUND_FAR_CHANNELS];
        s16 far_sounds[2 * SOUND_CHANNELS + SOUND_FAR_CHANNELS];    /* the first channel's is 2 * SOUND_CHANNELS */
    };
    s32 ear_count;
    Xform ears[SOUND_EARS];
    s8 ear_ids[SOUND_EARS];
    s32 ear_reverbs[SOUND_EARS];
    s32 near;                   /* up to here full volume, in 65536ths of a place's unit */
    s32 far;                    /* from here on nothing */
} SoundState;

extern SoundState *sound_state;

#endif
