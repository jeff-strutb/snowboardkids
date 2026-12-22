/* The song. The game says which it wants and how loud; a task of the sound's
 * scene loads it, starts it, moves its volume and lets it fade before the next. */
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

#define FULL_VOLUME 0x80
#define SHORTEST_FADE 8

typedef struct PackedFile {
    u8 *start;
    u8 *end;
    s32 size; /* unpacked */
} PackedFile;

extern PackedFile song_files[33]; /* the songs */
extern PackedFile song_bank_files[33]; /* the banks of their waves */
extern s32 song_waves[33];        /* the waves themselves, in the cartridge */
extern u8 song_echoes[33];         /* each song's echo */

void TaskSetStep(void (*update)());
void TaskRunStep(void (*update)());
void TaskSetEnd(void (*on_end)());
void LoadPackedInto(u8 *start, u8 *end, s32 size, void *to);
void MusicStop(s32 handle, s32 speed);
void MusicSetVolume(s32 handle, s32 volume);
s32 MusicStartSong(void *bank, void *song, s32 reverb);
void MusicSetBank(void *bank, s32 waves);
s32 MusicIsPlaying(s32 handle);
s32 MusicCountSongs(void);
void SongTaskLoad(void);
void SongTaskSetBank(void);
void SongTaskStart(void);
void SongTaskPlaying(void);
void SongTaskFading(void);
void SongTaskStopped(void);

/*
 * @routine 800570E0 SongTaskIdle
 * WHAT IT DOES: The song's task, with no song: waits for one to be asked for.
 * HOW: Asks to be called again itself when the task is ended.
 * Entry: nothing. Exit: nothing.
 */
void SongTaskIdle(void) {
    TaskSetEnd(SongTaskIdle);
    if (sound_state->song_state != SONG_NONE) {
        TaskSetStep(SongTaskLoad);
    }
}

/*
 * @routine 80057124 SongTaskLoad
 * WHAT IT DOES: Loads the song that is wanted and the bank of its waves.
 * HOW: Both go to the room kept for them.
 * Entry: nothing. Exit: nothing.
 */
void SongTaskLoad(void) {
    sound_state->song_loaded = sound_state->song_wanted;
    LoadPackedInto(song_files[sound_state->song_loaded].start, song_files[sound_state->song_loaded].end, song_files[sound_state->song_loaded].size, sound_state->song);
    LoadPackedInto(song_bank_files[sound_state->song_loaded].start, song_bank_files[sound_state->song_loaded].end, song_bank_files[sound_state->song_loaded].size, sound_state->song_bank);
    TaskSetStep(SongTaskSetBank);
}

/*
 * @routine 800571D0 SongTaskSetBank
 * WHAT IT DOES: Tells the player about the loaded bank.
 * HOW: Gives it where the waves lie in the cartridge too.
 * Entry: nothing. Exit: nothing.
 */
void SongTaskSetBank(void) {
    MusicSetBank(sound_state->song_bank, song_waves[sound_state->song_loaded]);
    TaskSetStep(SongTaskStart);
}

/*
 * @routine 80057214 SongTaskStart
 * WHAT IT DOES: Starts the loaded song.
 * HOW: Goes back to the beginning when another is wanted by now. Until the player gives a handle it is tried again.
 * Entry: nothing. Exit: nothing.
 */
void SongTaskStart(void) {
    if (sound_state->song_wanted != sound_state->song_loaded) {
        TaskRunStep(SongTaskIdle);
    } else if (sound_state->song_state == SONG_PLAY) {
        sound_state->song_handle = MusicStartSong(sound_state->song_bank, sound_state->song, sound_state->song_reverb);
        if (sound_state->song_handle != 0) {
            if (sound_state->song_volume != FULL_VOLUME) {
                MusicSetVolume(sound_state->song_handle, sound_state->song_volume);
            }
            sound_state->song_stopping = 0;
            TaskRunStep(SongTaskPlaying);
        }
    }
}

/*
 * @routine 800572B0 SongTaskPlaying
 * WHAT IT DOES: Looks after the song while it plays.
 * HOW: Moves its volume by one of the steps that are left. Fades it out when another is wanted (quickly) or none (as asked); goes on when it has ended by itself.
 * Entry: nothing. Exit: nothing.
 */
void SongTaskPlaying(void) {
    if (sound_state->song_volume != sound_state->song_volume_to) {
        if (sound_state->song_volume_steps != 0) {
            sound_state->song_volume += (sound_state->song_volume_to - sound_state->song_volume) / sound_state->song_volume_steps;
            MusicSetVolume(sound_state->song_handle, sound_state->song_volume);
            sound_state->song_volume_steps--;
        } else {
            sound_state->song_volume = sound_state->song_volume_to;
            MusicSetVolume(sound_state->song_handle, sound_state->song_volume);
        }
    }
    if (sound_state->song_wanted != sound_state->song_loaded) {
        sound_state->song_stopping = 1;
        MusicStop(sound_state->song_handle, SHORTEST_FADE);
        TaskRunStep(SongTaskFading);
    } else {
        if (sound_state->song_state == SONG_NONE) {
            sound_state->song_stopping = 1;
            MusicStop(sound_state->song_handle, sound_state->song_fade);
            TaskRunStep(SongTaskFading);
        }
        if (MusicIsPlaying(sound_state->song_handle) == 0) {
            sound_state->song_state = SONG_NONE;
            TaskRunStep(SongTaskStopped);
        }
    }
}

/*
 * @routine 800573F8 SongTaskFading
 * WHAT IT DOES: Waits until the song has faded.
 * HOW: When a new one is asked for meanwhile, the fade is made quick, once.
 * Entry: nothing. Exit: nothing.
 */
void SongTaskFading(void) {
    if (MusicIsPlaying(sound_state->song_handle) == 0) {
        TaskRunStep(SongTaskStopped);
    } else if (sound_state->song_state != SONG_NONE && sound_state->song_stopping == 0) {
        sound_state->song_stopping = 1;
        MusicStop(sound_state->song_handle, SHORTEST_FADE);
    }
}

/*
 * @routine 80057470 SongTaskStopped
 * WHAT IT DOES: Waits until the player has no song left, then waits for the next.
 * HOW: Asks it.
 * Entry: nothing. Exit: nothing.
 */
void SongTaskStopped(void) {
    if (MusicCountSongs() == 0) {
        TaskRunStep(SongTaskIdle);
    }
}

/*
 * @routine 800574A0 SongPlay
 * WHAT IT DOES: Asks for a song.
 * HOW: At full volume and with the song's own echo.
 * Entry: the song. Exit: nothing.
 */
void SongPlay(s32 song) {
    sound_state->song_state = SONG_PLAY;
    sound_state->song_wanted = song;
    sound_state->song_volume = FULL_VOLUME;
    sound_state->song_volume_to = FULL_VOLUME;
    sound_state->song_volume_steps = 0;
    sound_state->song_reverb = song_echoes[song];
}

/*
 * @routine 800574E0 SongPlayWithEcho
 * WHAT IT DOES: Asks for a song with an echo that is given. Nothing is known to call it.
 * HOW: At full volume.
 * Entry: the song, its echo. Exit: nothing.
 */
void SongPlayWithEcho(s32 song, s32 reverb) {
    sound_state->song_state = SONG_PLAY;
    sound_state->song_wanted = song;
    sound_state->song_volume = FULL_VOLUME;
    sound_state->song_volume_to = FULL_VOLUME;
    sound_state->song_volume_steps = 0;
    sound_state->song_reverb = reverb;
}

/*
 * @routine 80057514 SongPlaySwelling
 * WHAT IT DOES: Asks for a song that swells up from silence.
 * HOW: Its volume starts at 0 and has some frames to get where it should.
 * Entry: the song, the volume it gets to, in how many frames. Exit: nothing.
 */
void SongPlaySwelling(s32 song, s32 volume, s32 steps) {
    sound_state->song_state = SONG_PLAY;
    sound_state->song_wanted = song;
    sound_state->song_volume = 0;
    sound_state->song_volume_to = volume;
    sound_state->song_volume_steps = steps;
    sound_state->song_reverb = song_echoes[song];
}

/*
 * @routine 80057550 SongSetVolume
 * WHAT IT DOES: Moves the song's volume.
 * HOW: Leaves word for the task.
 * Entry: the volume it gets to, in how many frames. Exit: nothing.
 */
void SongSetVolume(s32 volume, s32 steps) {
    sound_state->song_volume_to = volume;
    sound_state->song_volume_steps = steps;
}

/*
 * @routine 80057564 SongFadeOut
 * WHAT IT DOES: Asks for the song to fade out.
 * HOW: Never quicker than 8.
 * Entry: how slowly. Exit: nothing.
 */
void SongFadeOut(s32 speed) {
    if (speed < SHORTEST_FADE) {
        speed = SHORTEST_FADE;
    }
    sound_state->song_state = SONG_NONE;
    sound_state->song_fade = speed;
}
