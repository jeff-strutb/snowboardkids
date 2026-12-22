/* Sounds that belong to a place. In a race everything asks for its sounds with
 * the place they come from; once a frame the scene of the sound works out how
 * loud each is heard, from the ears (cameras) of that frame, and has it played.
 * With one ear a sound also comes from left or right. */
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

/* What the music player is told when it starts. */
typedef struct PlayerSetup {
    /* 0x00 */ u32 flags;
    /* 0x04 */ s32 channels;
    /* 0x08 */ s32 thread_priority;
    /* 0x0C */ void *heap;
    /* 0x10 */ s32 heap_size;
    /* 0x14 */ void *bank;
    /* 0x18 */ void *wave_rom;
    /* 0x1C */ void *effects;
    /* 0x20 */ void *effect_priorities;
    /* 0x24 */ s32 voices;
    /* 0x28 */ s32 pad28; /* left as it is found */
    /* 0x2C */ s32 updates;
    /* 0x30 */ s32 rate;
    /* 0x34 */ s32 commands;
    /* 0x38 */ s32 fields;
    /* 0x3C */ s32 read_buffers;
    /* 0x40 */ s32 read_size;
} PlayerSetup; /* 0x44 */

#define HEAP_SIZE 0x37A20
#define OUT_OF_HEARING 0xC800000
#define NO_SONG 0xFFFF
#define WHOLE_TURN 0x2000

extern u8 sound_effects[];     /* the sounds' tracks */
extern u8 sound_effect_priorities[];     /* their priorities */
extern u8 music_thread_runs;       /* the music thread runs */
extern u8 placed_sounds_bank_file[];     /* in the cartridge: the bank of waves */
extern u8 placed_sounds_bank_file_end[];
extern u8 placed_sounds_waves[];     /* the waves */

void SceneRunStep(void (*update)(void));
void SceneMakeTasks(s32 kind0, s32 kind1, s32 kind2, s32 kind3, s32 kind4, s32 kind5, s32 kind6, s32 kind7);
void *TaskStart(void (*update)(), u8 kind, u8 id, u8 priority);
void *BlockGet(s32 owner, s32 size, s32 *found);
void PointTurnBack(Vec3i *point, Xform *turn, Vec3i *to);
s32 SquareRootLong(s64 square);
s32 LengthOfLine(s32 x, s32 y, s32 z);
s16 DirectionOfLine(s32 x, s32 z);
void PlayerStart(PlayerSetup *setup);
void SongTaskIdle(void);
void MusicThreadStart(void);
s32 MusicIsPlaying(s32 handle);
s32 MusicCountSounds(void);
void MusicStopChannel(s32 channel, s32 speed);
void ChannelKeepPitched(s32 sound, s32 volume, s32 pan, f32 pitch, s32 priority, s32 channel, s32 reverb);
void ChannelPlay(s32 sound, s32 volume, s32 pan, s32 priority, s32 channel, s32 reverb);
void ChannelPlayMiddle(s32 sound, s32 volume, s32 priority, s32 channel, s32 reverb);
void SoundOnceMiddle(s32 sound, s32 volume, s32 priority, s32 reverb);
void SoundOnce(s32 sound, s32 volume, s32 pan, s32 priority, s32 reverb);
void SoundSceneSetUp(void);
void SoundSceneUpdate(void);

/*
 * @routine 80056080 SoundSceneBegin
 * WHAT IT DOES: Begins the scene that makes the sound.
 * HOW: Takes its memory, has the bank of waves loaded, and room for a song and a song's own waves.
 * Entry: nothing. Exit: nothing.
 */
void SoundSceneBegin(void) {
    s32 found;

    sound_state = SceneGetMemory(sizeof(SoundState));
    sound_state->wave_bank = LoadPacked(placed_sounds_bank_file, placed_sounds_bank_file_end, 0xCFD8);
    sound_state->song = BlockGet(0, 0x9000, &found);
    sound_state->song_bank = BlockGet(0, 0x8000, &found);
    SceneRunStep(SoundSceneSetUp);
}

/*
 * @routine 8005610C SoundSceneSetUp
 * WHAT IT DOES: Starts the music player and empties everything here.
 * HOW: 24 channels, 22050 samples a second, a heap of its own. Makes the task that looks after the song and the music thread.
 * Entry: nothing. Exit: nothing.
 */
void SoundSceneSetUp(void) {
    PlayerSetup setup;
    s32 found;
    s32 i;

    SceneMakeTasks(1, 0, 0, 0, 0, 0, 0, 0);
    setup.flags = 0;
    setup.channels = 24;
    setup.thread_priority = 5;
    setup.heap = BlockGet(0, HEAP_SIZE, &found);
    setup.heap_size = HEAP_SIZE;
    setup.voices = 64;
    setup.bank = sound_state->wave_bank;
    setup.wave_rom = placed_sounds_waves;
    setup.effects = sound_effects;
    setup.effect_priorities = sound_effect_priorities;
    setup.rate = 22050;
    setup.updates = 0x100;
    setup.commands = 0x1000;
    setup.fields = 1;
    setup.read_buffers = 100;
    setup.read_size = 0x400;
    PlayerStart(&setup);
    music_thread_runs = 1;
    sound_state->song_state = SONG_NONE;
    sound_state->song_wanted = NO_SONG;
    sound_state->song_loaded = NO_SONG;
    sound_state->song_fade = 0;
    TaskStart(SongTaskIdle, 0, 0, 100);
    sound_state->serial = 0;
    for (i = 0; i < CHANNELS; i++) {
        sound_state->handles[i] = 0;
    }
    sound_state->near = 0x20;
    sound_state->request_count = 0;
    sound_state->ear_count = 0;
    sound_state->far = 0xC80;
    MusicThreadStart();
    SceneRunStep(SoundSceneUpdate);
}

/*
 * @routine 8005628C SoundSceneUpdate
 * WHAT IT DOES: Plays the frame's sounds as they are heard from the ears.
 * HOW: Forgets the channels that have fallen silent. One ear: the volume falls from near to far, and the angle of the place seen from the ear gives the pan, before and behind alike. Several: the nearest ear counts and the sound comes from the middle. A sound that goes on is told to stop when it is too far to be heard, but only with one ear.
 * Entry: nothing. Exit: nothing; the requests and ears are used up.
 */
void SoundSceneUpdate(void) {
    Vec3i away;
    Vec3i seen;
    s32 i;
    s32 j; /* an ear, or the angle to the only one */
    s32 distance;
    s32 nearest; /* how far off a sound is, then how loud it is */
    s32 pan;
    s32 reverb;

    if (MusicCountSounds() == 0) {
        sound_state->serial = 0;
    }
    for (i = 0; i < CHANNELS; i++) {
        if (sound_state->handles[i] != 0) {
            if (MusicIsPlaying(sound_state->handles[i]) == 0) {
                sound_state->handles[i] = 0;
            }
        }
    }
    if (sound_state->ear_count == 1) {
        for (i = 0; i < sound_state->request_count; i++) {
            away.x = sound_state->requests[i].at.x - sound_state->ears[0].t.x;
            away.y = sound_state->requests[i].at.y - sound_state->ears[0].t.y;
            away.z = sound_state->requests[i].at.z - sound_state->ears[0].t.z;
            nearest = OUT_OF_HEARING;
            if (away.x < nearest && away.x > -nearest && away.y < nearest && away.y > -nearest && away.z < nearest && away.z > -nearest) {
                nearest = LengthOfLine(away.x, away.y, away.z) >> 16;
            }
            if (nearest < sound_state->near) {
                PointTurnBack(&away, &sound_state->ears[0], &seen);
                j = -DirectionOfLine(seen.x, seen.z);
                j = (j + WHOLE_TURN / 4) & (WHOLE_TURN - 1);
                if (j > WHOLE_TURN / 2) {
                    j = WHOLE_TURN - j;
                }
                pan = j >> 4;
                pan -= 0x80;
                pan = pan * nearest / sound_state->near;
                pan -= 0x80;
                if (sound_state->requests[i].channel < 0) {
                    SoundOnce(sound_state->requests[i].sound, sound_state->requests[i].volume, pan, sound_state->requests[i].priority, sound_state->ear_reverbs[0]);
                } else if (sound_state->requests[i].pitched != 0) {
                    ChannelKeepPitched(sound_state->requests[i].sound, sound_state->requests[i].volume, pan, sound_state->requests[i].pitch, sound_state->requests[i].priority, sound_state->requests[i].channel, sound_state->ear_reverbs[0]);
                } else {
                    ChannelPlay(sound_state->requests[i].sound, sound_state->requests[i].volume, pan, sound_state->requests[i].priority, sound_state->requests[i].channel, sound_state->ear_reverbs[0]);
                }
            } else if (nearest < sound_state->far) {
                nearest = (sound_state->far - sound_state->near) - (nearest - sound_state->near);
                nearest = sound_state->requests[i].volume * nearest / (sound_state->far - sound_state->near);
                if (nearest != 0) {
                    PointTurnBack(&away, &sound_state->ears[0], &seen);
                    j = -DirectionOfLine(seen.x, seen.z);
                    j = (j + WHOLE_TURN / 4) & (WHOLE_TURN - 1);
                    if (j > WHOLE_TURN / 2) {
                        j = WHOLE_TURN - j;
                    }
                    pan = j >> 4;
                    if (sound_state->requests[i].channel < 0) {
                        SoundOnce(sound_state->requests[i].sound, nearest, pan, sound_state->requests[i].priority, sound_state->ear_reverbs[0]);
                    } else if (sound_state->requests[i].pitched != 0) {
                        ChannelKeepPitched(sound_state->requests[i].sound, nearest, pan, sound_state->requests[i].pitch, sound_state->requests[i].priority, sound_state->requests[i].channel, sound_state->ear_reverbs[0]);
                    } else {
                        ChannelPlay(sound_state->requests[i].sound, nearest, pan, sound_state->requests[i].priority, sound_state->requests[i].channel, sound_state->ear_reverbs[0]);
                    }
                } else if (sound_state->requests[i].pitched != 0) {
                    MusicStopChannel(sound_state->requests[i].channel, 0);
                }
            }
        }
    }
    if (sound_state->ear_count >= 2) {
        for (i = 0; i < sound_state->request_count; i++) {
            nearest = OUT_OF_HEARING;
            reverb = 0;
            for (j = 0; j < sound_state->ear_count; j++) {
                away.x = sound_state->requests[i].at.x - sound_state->ears[j].t.x;
                away.y = sound_state->requests[i].at.y - sound_state->ears[j].t.y;
                away.z = sound_state->requests[i].at.z - sound_state->ears[j].t.z;
                if (away.x < nearest && away.x > -nearest && away.y < nearest && away.y > -nearest && away.z < nearest && away.z > -nearest) {
                    distance = SquareRootLong((s64)away.x * away.x + (s64)away.y * away.y + (s64)away.z * away.z);
                    if (distance < nearest) {
                        nearest = distance;
                        reverb = sound_state->ear_reverbs[j];
                    }
                }
            }
            nearest >>= 16;
            if (nearest < sound_state->near) {
                if (sound_state->requests[i].channel < 0) {
                    SoundOnceMiddle(sound_state->requests[i].sound, sound_state->requests[i].volume, sound_state->requests[i].priority, reverb);
                } else if (sound_state->requests[i].pitched != 0) {
                    ChannelKeepPitched(sound_state->requests[i].sound, sound_state->requests[i].volume, 0x80, sound_state->requests[i].pitch, sound_state->requests[i].priority, sound_state->requests[i].channel, reverb);
                } else {
                    ChannelPlayMiddle(sound_state->requests[i].sound, sound_state->requests[i].volume, sound_state->requests[i].priority, sound_state->requests[i].channel, reverb);
                }
            } else if (nearest < sound_state->far) {
                nearest = (sound_state->far - sound_state->near) - (nearest - sound_state->near);
                nearest = sound_state->requests[i].volume * nearest / (sound_state->far - sound_state->near);
                if (sound_state->requests[i].channel < 0) {
                    SoundOnceMiddle(sound_state->requests[i].sound, nearest, sound_state->requests[i].priority, reverb);
                } else if (sound_state->requests[i].pitched != 0) {
                    ChannelKeepPitched(sound_state->requests[i].sound, nearest, 0x80, sound_state->requests[i].pitch, sound_state->requests[i].priority, sound_state->requests[i].channel, reverb);
                } else {
                    ChannelPlayMiddle(sound_state->requests[i].sound, nearest, sound_state->requests[i].priority, sound_state->requests[i].channel, reverb);
                }
            }
        }
    }
    sound_state->request_count = 0;
    sound_state->ear_count = 0;
}

/*
 * @routine 80056914 SoundAddEar
 * WHAT IT DOES: Puts an ear up for this frame, one that has no number.
 * HOW: Copies it to the next free place, if there is one.
 * Entry: the ear's turn and place. Exit: nothing.
 */
void SoundAddEar(Xform *ear) {
    if (sound_state->ear_count < EARS) {
        sound_state->ear_ids[sound_state->ear_count] = -1;
        sound_state->ears[sound_state->ear_count] = *ear;
        sound_state->ear_reverbs[sound_state->ear_count] = 0;
        sound_state->ear_count++;
    }
}

/*
 * @routine 80056990 SoundSetReach
 * WHAT IT DOES: Sets how far sounds are heard.
 * HOW: Stores both ends of the fall.
 * Entry: up to where they have full volume, from where on they are not heard. Exit: nothing.
 */
void SoundSetReach(s32 near, s32 far) {
    sound_state->far = far;
    sound_state->near = near;
}

/*
 * @routine 800569A4 SoundPutEar
 * WHAT IT DOES: Puts an ear up for this frame, or moves it when it is up already.
 * HOW: Looks its number up first.
 * Entry: the ear's turn and place, its number. Exit: nothing.
 */
void SoundPutEar(Xform *ear, s8 id) {
    s32 i;

    for (i = 0; i < sound_state->ear_count; i++) {
        if (sound_state->ear_ids[i] == id) {
            sound_state->ears[i] = *ear;
            return;
        }
    }
    if (sound_state->ear_count < EARS) {
        sound_state->ear_ids[sound_state->ear_count] = id;
        sound_state->ears[sound_state->ear_count] = *ear;
        sound_state->ear_reverbs[sound_state->ear_count] = 0;
        sound_state->ear_count++;
    }
}

/*
 * @routine 80056A88 SoundPutEarWithEcho
 * WHAT IT DOES: Puts an ear up for this frame that hears an echo, or moves it.
 * HOW: As SoundPutEar; moving it leaves its echo as it was.
 * Entry: the ear's turn and place, its echo, its number. Exit: nothing.
 */
void SoundPutEarWithEcho(Xform *ear, u8 reverb, s8 id) {
    s32 i;

    for (i = 0; i < sound_state->ear_count; i++) {
        if (sound_state->ear_ids[i] == id) {
            sound_state->ears[i] = *ear;
            return;
        }
    }
    if (sound_state->ear_count < EARS) {
        sound_state->ear_ids[sound_state->ear_count] = id;
        sound_state->ears[sound_state->ear_count] = *ear;
        sound_state->ear_reverbs[sound_state->ear_count] = reverb;
        sound_state->ear_count++;
    }
}

/*
 * @routine 80056B7C SoundAt
 * WHAT IT DOES: Asks for a sound at a place, once.
 * HOW: Fills the next request, if there is room for one more. Priority 4, full volume.
 * Entry: the place, the sound. Exit: nothing.
 */
void SoundAt(Vec3i *at, s32 sound) {
    if (sound_state->request_count < REQUESTS) {
        sound_state->requests[sound_state->request_count].at = *at;
        sound_state->requests[sound_state->request_count].sound = sound;
        sound_state->requests[sound_state->request_count].channel = -1;
        sound_state->requests[sound_state->request_count].priority = 4;
        sound_state->requests[sound_state->request_count].pitched = 0;
        sound_state->requests[sound_state->request_count].volume = 0x80;
        sound_state->request_count++;
    }
}

/*
 * @routine 80056C6C SoundAtOnChannel
 * WHAT IT DOES: Asks for a sound at a place on a channel of its own. Nothing is known to call it.
 * HOW: Fills the next request, if there is room for one more. Priority 4, full volume.
 * Entry: the place, the sound, the channel. Exit: nothing.
 */
void SoundAtOnChannel(Vec3i *at, s32 sound, s32 channel) {
    if (sound_state->request_count < REQUESTS) {
        sound_state->requests[sound_state->request_count].at = *at;
        sound_state->requests[sound_state->request_count].sound = sound;
        sound_state->requests[sound_state->request_count].channel = channel;
        sound_state->requests[sound_state->request_count].priority = 4;
        sound_state->requests[sound_state->request_count].pitched = 0;
        sound_state->requests[sound_state->request_count].volume = 0x80;
        sound_state->request_count++;
    }
}

/*
 * @routine 80056D64 SoundAtWithPriority
 * WHAT IT DOES: Asks for a sound at a place on a channel, with a priority. The riders' voices come this way.
 * HOW: Fills the next request, if there is room for one more.
 * Entry: the place, the sound, its priority, the channel. Exit: nothing.
 */
void SoundAtWithPriority(Vec3i *at, s32 sound, s32 priority, s32 channel) {
    if (sound_state->request_count < REQUESTS) {
        sound_state->requests[sound_state->request_count].at = *at;
        sound_state->requests[sound_state->request_count].sound = sound;
        sound_state->requests[sound_state->request_count].channel = channel;
        sound_state->requests[sound_state->request_count].priority = priority;
        sound_state->requests[sound_state->request_count].pitched = 0;
        sound_state->requests[sound_state->request_count].volume = 0x80;
        sound_state->request_count++;
    }
}

/*
 * @routine 80056E64 SoundAtPitched
 * WHAT IT DOES: Asks for a sound at a place that goes on, at a pitch. Nothing is known to call it.
 * HOW: Fills the next request, if there is room for one more. Full volume.
 * Entry: the place, the sound, its pitch, its priority, the channel. Exit: nothing.
 */
void SoundAtPitched(Vec3i *at, s32 sound, f32 pitch, s32 priority, s32 channel) {
    if (sound_state->request_count < REQUESTS) {
        sound_state->requests[sound_state->request_count].at = *at;
        sound_state->requests[sound_state->request_count].sound = sound;
        sound_state->requests[sound_state->request_count].channel = channel;
        sound_state->requests[sound_state->request_count].priority = priority;
        sound_state->requests[sound_state->request_count].pitched = 1;
        sound_state->requests[sound_state->request_count].pitch = pitch;
        sound_state->requests[sound_state->request_count].volume = 0x80;
        sound_state->request_count++;
    }
}

/*
 * @routine 80056F8C SoundAtPitchedWithVolume
 * WHAT IT DOES: Asks for a sound at a place that goes on, at a pitch and a volume.
 * HOW: Fills the next request, if there is room for one more.
 * Entry: the place, the sound, its pitch, its priority, the channel, its volume. Exit: nothing.
 */
void SoundAtPitchedWithVolume(Vec3i *at, s32 sound, f32 pitch, s32 priority, s32 channel, s32 volume) {
    if (sound_state->request_count < REQUESTS) {
        sound_state->requests[sound_state->request_count].at = *at;
        sound_state->requests[sound_state->request_count].sound = sound;
        sound_state->requests[sound_state->request_count].channel = channel;
        sound_state->requests[sound_state->request_count].priority = priority;
        sound_state->requests[sound_state->request_count].pitched = 1;
        sound_state->requests[sound_state->request_count].pitch = pitch;
        sound_state->requests[sound_state->request_count].volume = volume;
        sound_state->request_count++;
    }
}

/*
 * @routine 800570BC SoundCountStarted
 * WHAT IT DOES: Counts a sound that was started.
 * HOW: The count is added to the priority of the next one, below its top byte.
 * Entry: nothing. Exit: nothing.
 */
void SoundCountStarted(void) {
    sound_state->serial = (sound_state->serial + 1) & 0xFFFFFF;
}
