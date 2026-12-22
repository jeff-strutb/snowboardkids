/* The song. The game says which it wants and how loud; a task of the sound's
 * scene loads it, starts it, moves its volume and lets it fade before the next. The
 * task acts on whole steps only: the game counts them for a volume that moves, and
 * nothing it does in between would be heard. */
#include "music.h"

#define FULL 0x80
#define SHORTEST_FADE 8
#define SONGS 33

extern PackedFile song_files[SONGS];        /* the songs */
extern PackedFile song_bank_files[SONGS];   /* the banks of their waves */
extern u8 song_echoes[SONGS];               /* each song's echo */

/*
 * @routine 800570E0 SongTaskIdle
 * WHAT IT DOES: The song's task, with no song: waits for one to be asked for.
 * HOW: Asks to be called again itself when the task is ended.
 * Entry: nothing. Exit: nothing.
 */
void SongTaskIdle(void *task) {
    TaskSetEnd(SongTaskIdle);
    if (!TickWhole()) {
        return;
    }
    if (sound_state->song_state != SONG_NONE) {
        TaskSetStep(SongTaskLoad);
    }
}

/*
 * @routine 80057124 SongTaskLoad
 * WHAT IT DOES: Loads the song that is wanted and the bank of its waves.
 * HOW: By the number of the song.
 * Entry: nothing. Exit: nothing.
 */
void SongTaskLoad(void *task) {
    if (!TickWhole()) {
        return;
    }
    sound_state->song_loaded = sound_state->song_wanted;
    sound_state->song = LoadPackedInto(song_files[sound_state->song_loaded].file);
    sound_state->song_bank = LoadPackedInto(song_bank_files[sound_state->song_loaded].file);
    TaskSetStep(SongTaskSetBank);
}

/*
 * @routine 800571D0 SongTaskSetBank
 * WHAT IT DOES: Lets a step go by before the song starts.
 * HOW: The console's player was told of the loaded bank in it; here a bank is ready as it is.
 * Entry: nothing. Exit: nothing.
 */
void SongTaskSetBank(void *task) {
    if (!TickWhole()) {
        return;
    }
    TaskSetStep(SongTaskStart);
}

/*
 * @routine 80057214 SongTaskStart
 * WHAT IT DOES: Starts the loaded song.
 * HOW: Goes back to the beginning when another is wanted by now. Until the player gives a handle it is tried again.
 * Entry: nothing. Exit: nothing.
 */
void SongTaskStart(void *task) {
    if (!TickWhole()) {
        return;
    }
    if (sound_state->song_wanted != sound_state->song_loaded) {
        TaskRunStep(SongTaskIdle);
    } else if (sound_state->song_state == SONG_PLAY) {
        MachineSoundLock(); /* its volume is there before its first note */
        sound_state->song_handle = MusicStartSong(sound_state->song_bank, sound_state->song, sound_state->song_reverb);
        if (sound_state->song_handle != 0 && sound_state->song_volume != FULL) {
            MusicSetVolume(sound_state->song_handle, sound_state->song_volume);
        }
        MachineSoundUnlock();
        if (sound_state->song_handle != 0) {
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
void SongTaskPlaying(void *task) {
    if (!TickWhole()) {
        return;
    }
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
void SongTaskFading(void *task) {
    if (!TickWhole()) {
        return;
    }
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
void SongTaskStopped(void *task) {
    if (!TickWhole()) {
        return;
    }
    if (MusicCountSongs() == 0) {
        TaskRunStep(SongTaskIdle);
    }
}

/*
 * WHAT IT DOES: Stops the song although its task does not run any more.
 * Entry: how slowly it fades. Exit: nothing.
 */
void SongDrop(s32 speed) {
    MusicStop(sound_state->song_handle, speed);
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
    sound_state->song_volume = FULL;
    sound_state->song_volume_to = FULL;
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
    sound_state->song_volume = FULL;
    sound_state->song_volume_to = FULL;
    sound_state->song_volume_steps = 0;
    sound_state->song_reverb = reverb;
}

/*
 * @routine 80057514 SongPlaySwelling
 * WHAT IT DOES: Asks for a song that swells up from silence.
 * HOW: Its volume starts at 0 and has some steps to get where it should.
 * Entry: the song, the volume it gets to, in how many steps. Exit: nothing.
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
 * Entry: the volume it gets to, in how many steps. Exit: nothing.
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
