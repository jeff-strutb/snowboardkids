/* What the game asks of the music player: the song that plays, a queue of
 * sounds that take turns on the player's channels, and the sounds that go on
 * and on for each rider. The player runs in a thread of its own; it is stopped
 * while its handles are looked through. */
#include "sbk.h"

#define VOICES 13
#define QUEUE 64
#define NO_SONG -1
#define HEARD_FROM 0x4000000 /* farther than this along any axis nothing is heard */

/* What the player is told when it starts. */
typedef struct PlayerSetup {
    /* 0x00 */ s32 channels;
    /* 0x04 */ void *scheduler;
    /* 0x08 */ s32 thread_priority;
    /* 0x0C */ void *heap;
    /* 0x10 */ s32 heap_size;
    /* 0x14 */ void *bank;
    /* 0x18 */ void *wave_rom;
    /* 0x1C */ void *wave_keys;
    /* 0x20 */ void *wave_detunes;
    /* 0x24 */ void *effects;
    /* 0x28 */ void *effect_priorities;
    /* 0x2C */ s32 updates;
    /* 0x30 */ s32 rate;
    /* 0x34 */ s32 commands;
    /* 0x38 */ s32 fields;
    /* 0x3C */ s32 read_buffers;
    /* 0x40 */ s32 read_size;
} PlayerSetup; /* 0x44 */

/* A sound that is playing. The list is kept by priority, high first. */
typedef struct Voice {
    /* 0x00 */ struct Voice *prev;
    /* 0x04 */ struct Voice *next;
    /* 0x08 */ s32 handle;
    /* 0x0C */ u16 priority;
    /* 0x0E */ u8 playing;
    /* 0x0F */ s8 spare; /* from the queue; never read */
} Voice; /* 0x10 */

/* A sound that waits for its turn. */
typedef struct Waiting {
    u8 full;
    u8 sound;
    u8 volume;
    u8 pan;
    u8 priority;
    u8 spare; /* always 0 */
} Waiting; /* 6 */

/* A sound at a place, asked for in this frame. */
typedef struct Request {
    /* 0x00 */ struct Request *next;
    /* 0x04 */ Vec3i at;
    /* 0x10 */ s16 sound;
    /* 0x12 */ s16 volume;
    /* 0x14 */ s16 least;
    /* 0x16 */ s16 priority;
    /* 0x18 */ s16 kind; /* -1 once, 0 to 3 and 4 to 7 a rider's two, 10 the one for all */
    /* 0x1C */ f32 pitch;
} Request; /* 0x20 */

typedef struct Camera {
    /* 0x00 */ u8 pad00[0x94];
    /* 0x94 */ Vec3i ear;
    /* 0xA0 */ u8 padA0[0xC];
    /* 0xAC */ s8 shown;
    /* 0xAD */ u8 padAD[3];
} Camera; /* 0xB0 */

extern u8 wave_bank_file[];            /* the bank, in the cartridge */
extern u8 waves_file[];            /* its end, and the waves */
extern u8 music_wave_key_table[];
extern u8 music_wave_detune_table[];
extern u8 effect_track_table[];
extern u8 effect_priority_table[];
extern s32 song_table[];           /* where each song starts and ends in the cartridge */
extern s32 ending_song_entry[];           /* song 10 of these, the loud one */
extern u16 course_songs[];           /* the song of each course */
extern s16 loaded_blocks[];           /* the memory blocks things were loaded to */
extern Camera cameras[4];
extern s32 song_request;             /* what to do about the song: 1 start, 2 stop */
extern s32 song_request_arg;             /* which song, or how slowly to stop */
extern s32 song_handle;             /* the song's handle */
extern s32 song_halted;             /* the song was told to stop */
extern Voice voices[VOICES];
extern Voice *voice_first;          /* the list's first */
extern Voice *voice_last;          /* its last */
extern Request *sound_requests;        /* this frame's requests, last one first */
extern s32 voice_free_count;             /* how many voices are free */
extern Voice *voice_free_stack[VOICES];  /* the free ones */
extern s32 song_wanted;             /* the song asked for */
extern Waiting sound_queue[QUEUE];
extern s32 sound_queue_head;             /* the queue's head: the next to fill */
extern s32 sound_queue_tail;             /* its tail: the next to take */
extern u8 sound_next_full;              /* the sound taken from the queue */
extern u8 sound_next;
extern u8 sound_next_volume;
extern u8 sound_next_pan;
extern u8 sound_next_priority;
extern u8 sound_next_spare;
extern s32 rider_second_sounds[4];          /* each rider's second sound */
extern s32 rider_first_sounds[4];          /* each rider's first */
extern s16 rider_first_sound_ids[4];          /* which sound the first is */
extern s32 place_sound;             /* the one for all */
extern s16 course;
extern u8 opening_scene_on;
extern u8 main_scheduler[];            /* the scheduler */
extern OSThread sound_thread;        /* the player's thread */

s32 MemoryTake(s32 size);
void *MemoryAddress(s16 block);
void FileLoadPacked(void *start, void *end, s32 block);
void *DrawQueueAlloc(s32 size);
s32 Sine(s16 angle);
s32 SquareRoot(s64 square);
void CartRead(s32 from, void *to, s32 size);
void MusicSetUp(PlayerSetup *setup);
void MusicSetKindVolume(s32 kinds, s32 volume);
s32 MusicStartSong(void *song);
s32 MusicStartEffect(s32 sound, s32 volume, s32 pan, s32 restart, s32 priority);
void MusicStopKind(s32 kinds, s32 speed);
s32 MusicCountKind(s32 kinds);
void MusicStop(s32 handle, s32 speed);
s32 MusicCount(s32 handle);
void MusicSetVolume(s32 handle, s32 volume);
void MusicSetPitch(s32 handle, f32 pitch);
void osStopThread(OSThread *thread);

/*
 * @routine 80071830 SoundInit
 * WHAT IT DOES: Starts the music player and empties everything here.
 * HOW: Clears the song, the voices, the queue and the riders' sounds, takes
 *   0x80000 bytes for the player and 0x10000 for a song, loads the bank, and
 *   hands it all over: 24 channels, 22050 a second.
 * Entry: nothing. Exit: nothing.
 */
void SoundInit(void) {
    PlayerSetup setup;
    Voice *voice;
    Voice **free;
    s32 i;
    s32 unused;

    song_request = 0;
    song_request_arg = 0;
    song_halted = 1;
    song_handle = 0;
    song_wanted = NO_SONG;
    for (free = voice_free_stack, voice = voices; voice < &voices[VOICES]; voice++, free++) {
        *free = voice;
    }
    voice_free_count = VOICES;
    sound_next_full = 0;
    sound_queue_head = 0;
    sound_queue_tail = 0;
    voice_first = NULL;
    voice_last = NULL;
    for (i = 0; i < 4; i++) {
        rider_second_sounds[i] = 0;
        rider_first_sounds[i] = 0;
        rider_first_sound_ids[i] = 0;
    }
    place_sound = 0;
    loaded_blocks[3] = MemoryTake(0x80000);
    FileLoadPacked(wave_bank_file, waves_file, 4);
    loaded_blocks[5] = MemoryTake(0x10000);
    setup.channels = 24;
    setup.scheduler = main_scheduler;
    setup.thread_priority = 110;
    setup.heap = MemoryAddress(loaded_blocks[3]);
    setup.heap_size = 0x80000;
    setup.bank = MemoryAddress(loaded_blocks[4]);
    setup.wave_rom = waves_file;
    setup.wave_keys = music_wave_key_table;
    setup.wave_detunes = music_wave_detune_table;
    setup.effects = effect_track_table;
    setup.effect_priorities = effect_priority_table;
    setup.updates = 0x100;
    setup.rate = 22050;
    setup.commands = 0x2000;
    setup.fields = 1;
    setup.read_buffers = 32;
    setup.read_size = 0x1000;
    MusicSetUp(&setup);
    MusicSetKindVolume(1, 0x7FFF);
}

/*
 * @routine 80071A3C SongHalt
 * WHAT IT DOES: Tells the song to stop, once.
 * HOW: By its handle, if there is one.
 * Entry: how slowly it fades. Exit: nothing.
 */
void SongHalt(s32 speed) {
    if (song_halted == 0) {
        if (song_handle != 0) {
            MusicStop(song_handle, speed);
        }
        song_halted = 1;
    }
}

/*
 * @routine 80071A8C SongLoadAndStart
 * WHAT IT DOES: Loads a song and starts it, or makes the one that plays stop
 *   first.
 * HOW: Copies it from the cartridge to its block. One song is played louder
 *   than all the others.
 * Entry: the song. Exit: 0 when it plays, 1 to try again.
 */
s32 SongLoadAndStart(s32 number) {
    s32 size;
    s32 *song;

    if (song_handle == 0) {
        song = &song_table[number * 2];
        size = song[1] - song[0];
        CartRead(song[0], MemoryAddress(loaded_blocks[5]), size);
        song_handle = MusicStartSong(MemoryAddress(loaded_blocks[5]));
        if (song_handle != 0) {
            song_wanted = number;
            if (song == ending_song_entry) {
                MusicSetKindVolume(2, 0x7FFF);
            } else {
                MusicSetKindVolume(2, 0x60FF);
            }
            song_halted = 0;
            return 0;
        }
    } else {
        SongHalt(4);
    }
    return 1;
}

/*
 * @routine 80071B74 SoundQueuePut
 * WHAT IT DOES: Takes the next place to fill in the queue.
 * HOW: A ring of 64; it is full one short of that.
 * Entry: nothing. Exit: the place, or -1 when the queue is full.
 */
s32 SoundQueuePut(void) {
    s32 place;

    if (sound_queue_tail == ((sound_queue_head + 1) & (QUEUE - 1))) {
        return -1;
    }
    place = sound_queue_head;
    sound_queue_head = (sound_queue_head + 1) & (QUEUE - 1);
    return place;
}

/*
 * @routine 80071BB0 SoundQueueTake
 * WHAT IT DOES: Takes the oldest place out of the queue.
 * HOW: The other end of the ring.
 * Entry: nothing. Exit: the place, or -1 when the queue is empty.
 */
s32 SoundQueueTake(void) {
    s32 place;

    if (sound_queue_head == sound_queue_tail) {
        return -1;
    }
    place = sound_queue_tail;
    sound_queue_tail = (place + 1) & (QUEUE - 1);
    return place;
}

/*
 * @routine 80071BE8 VoiceFree
 * WHAT IT DOES: Takes a voice off the list and gives it back.
 * HOW: Links its neighbours, or moves the list's ends, then pushes it on the
 *   free stack.
 * Entry: the voice. Exit: nothing.
 */
void VoiceFree(Voice *voice) {
    if (voice->prev == NULL) {
        voice_first = voice->next;
        if (voice->next != NULL) {
            voice->next->prev = voice->prev;
        } else {
            voice_last = NULL;
        }
    } else {
        voice->prev->next = voice->next;
        if (voice->next != NULL) {
            voice->next->prev = voice->prev;
        } else {
            voice_last = voice->prev;
        }
    }
    voice_free_stack[voice_free_count] = voice;
    voice_free_count++;
}

/*
 * @routine 80071C84 VoiceTake
 * WHAT IT DOES: Takes a free voice.
 * HOW: The top of the free stack.
 * Entry: nothing. Exit: the voice, or NULL when none is free.
 */
Voice *VoiceTake(void) {
    if (voice_free_count == 0) {
        return NULL;
    }
    voice_free_count--;
    return voice_free_stack[voice_free_count];
}

/*
 * @routine 80071CC0 VoiceStart
 * WHAT IT DOES: Plays the sound taken from the queue.
 * HOW: With no voice free, a sound of less priority than the last voice is
 *   dropped; for any other that voice is told to stop, and the sound waits for
 *   it. Else it starts the sound and links its voice in before the first one
 *   whose priority is not higher.
 * Entry: the sound in sound_next to sound_next_spare. Exit: 1 when done with it, 0 to
 *   try again.
 */
s32 VoiceStart(void) {
    Voice *voice;
    Voice *at;

    voice = VoiceTake();
    if (voice == NULL) {
        if (sound_next_priority < voice_last->priority) {
            return 1;
        }
        if (voice_last->playing != 0) {
            voice_last->playing = 0;
            MusicStop(voice_last->handle, 0);
        }
        return 0;
    }
    if (sound_next >= 0x70 || sound_next < 0) {
        sound_next = 0;
    }
    voice->handle = MusicStartEffect(sound_next, sound_next_volume, sound_next_pan, 0, sound_next_priority);
    voice->spare = sound_next_spare;
    voice->priority = sound_next_priority;
    voice->playing = 1;
    if (voice_first == NULL) {
        voice->prev = voice_first;
        voice->next = NULL;
        voice_first = voice;
        voice_last = voice;
        return 1;
    }
    for (at = voice_first; at != NULL; at = at->next) {
        if (voice->priority >= at->priority) {
            voice->prev = at->prev;
            voice->next = at;
            if (voice->prev == NULL) {
                voice_first = voice;
            } else {
                voice->prev->next = voice;
            }
            at->prev = voice;
            return 1;
        }
    }
    voice->next = voice_last->next;
    voice->prev = voice_last;
    voice_last->next = voice;
    voice_last = voice;
    return 1;
}

/*
 * @routine 80071E80 SoundUpdate
 * WHAT IT DOES: Does the frame's sound work: frees what has ended, starts one
 *   waiting sound, starts or stops the song.
 * HOW: With the player's thread stopped. A sound that found no voice stays in
 *   sound_next_full and is tried again the next frame.
 * Entry: nothing. Exit: nothing.
 */
void SoundUpdate(void) {
    Voice *voice;
    s32 *first;
    s32 *second;
    s32 place;

    osStopThread(&sound_thread);
    for (voice = voice_first; voice != NULL; voice = voice->next) {
        if (voice->handle == 0) {
            VoiceFree(voice);
        } else if (MusicCount(voice->handle) == 0) {
            VoiceFree(voice);
        }
    }
    for (first = rider_first_sounds, second = rider_second_sounds; second < &rider_second_sounds[4]; second++, first++) {
        if (*first != 0) {
            if (MusicCount(*first) == 0) {
                *first = 0;
            }
        }
        if (*second != 0) {
            if (MusicCount(*second) == 0) {
                *second = 0;
            }
        }
    }
    if (place_sound != 0) {
        if (MusicCount(place_sound) == 0) {
            place_sound = 0;
        }
    }
    if (sound_next_full == 0) {
        place = SoundQueueTake();
        if (place != -1) {
            sound_next_full = sound_queue[place].full;
            sound_next = sound_queue[place].sound;
            sound_next_volume = sound_queue[place].volume;
            sound_next_pan = sound_queue[place].pan;
            sound_next_priority = sound_queue[place].priority;
            sound_next_spare = sound_queue[place].spare;
        }
    }
    if (sound_next_full == 1) {
        if (VoiceStart() != 0) {
            sound_next_full = 0;
        }
    }
    if (song_handle != 0) {
        if (MusicCount(song_handle) == 0) {
            song_handle = 0;
            song_wanted = NO_SONG;
        }
    }
    if (song_request == 1) {
        if (SongLoadAndStart(song_request_arg) == 0) {
            song_request = 0;
        }
    }
    if (song_request == 2) {
        SongHalt(song_request_arg);
        song_request = 0;
    }
    osStartThread(&sound_thread);
}

/*
 * @routine 800720E4 SongPlay
 * WHAT IT DOES: Asks for a song, unless it is the one asked for last.
 * HOW: Leaves word for SoundUpdate.
 * Entry: the song. Exit: nothing.
 */
void SongPlay(s32 song) {
    if (song != song_wanted) {
        song_wanted = song;
        song_request = 1;
        song_request_arg = song;
    }
}

/*
 * @routine 80072114 SongStop
 * WHAT IT DOES: Asks for the song to stop.
 * HOW: Leaves word for SoundUpdate.
 * Entry: how slowly it fades. Exit: nothing.
 */
void SongStop(s32 speed) {
    song_request = 2;
    song_request_arg = speed;
    song_wanted = NO_SONG;
}

/*
 * @routine 80072138 SoundPlay
 * WHAT IT DOES: Plays a sound at full volume, from the middle.
 * HOW: Puts it in the queue.
 * Entry: the sound, its priority. Exit: 0, or 1 when the queue is full.
 */
s32 SoundPlay(s16 sound, s16 priority) {
    s32 place;

    place = SoundQueuePut();
    if (place == -1) {
        return 1;
    }
    sound_queue[place].full = 1;
    sound_queue[place].sound = sound;
    sound_queue[place].volume = 0xFF;
    sound_queue[place].pan = 0x80;
    sound_queue[place].priority = priority;
    sound_queue[place].spare = 0;
    return 0;
}

/*
 * @routine 800721B8 SoundPlayAtVolume
 * WHAT IT DOES: Plays a sound at a volume, from the middle.
 * HOW: Puts it in the queue; one of no volume is left out.
 * Entry: the sound, its volume, its priority. Exit: 0, or 1 when the queue is
 *   full.
 */
s32 SoundPlayAtVolume(s16 sound, s16 volume, s16 priority) {
    s32 place;

    if (volume <= 0) {
        return 0;
    }
    place = SoundQueuePut();
    if (place == -1) {
        return 1;
    }
    if (volume >= 0x100) {
        volume = 0xFF;
    }
    sound_queue[place].full = 1;
    sound_queue[place].sound = sound;
    sound_queue[place].volume = volume;
    sound_queue[place].pan = 0x80;
    sound_queue[place].priority = priority;
    sound_queue[place].spare = 0;
    return 0;
}

/*
 * @routine 80072260 SoundsSilence
 * WHAT IT DOES: Silences all sounds at once and empties the queue.
 * HOW: With the player's thread stopped.
 * Entry: nothing. Exit: nothing.
 */
void SoundsSilence(void) {
    osStopThread(&sound_thread);
    sound_next_full = 0;
    sound_queue_head = 0;
    sound_queue_tail = 0;
    MusicStopKind(1, 0);
    osStartThread(&sound_thread);
}

/*
 * @routine 800722B4 SoundFadeAll
 * WHAT IT DOES: Fades everything out, songs and sounds.
 * HOW: With the player's thread stopped.
 * Entry: nothing. Exit: nothing.
 */
void SoundFadeAll(void) {
    osStopThread(&sound_thread);
    MusicStopKind(3, 20);
    osStartThread(&sound_thread);
}

/*
 * @routine 800722F0 SoundHeardVolume
 * WHAT IT DOES: How loud a sound at a place is heard.
 * HOW: Takes the nearest of the cameras in use and scales the volume by one
 *   less the sine of the distance, a quarter wave over 0x4000000. One farther
 *   along any axis is not measured.
 * Entry: the place, the volume it has there. Exit: the volume, 0 to 0x7F.
 */
s32 SoundHeardVolume(Vec3i *at, s32 volume) {
    s32 i;
    s32 nearest;
    s32 dx;
    s32 dy;
    s32 dz;
    s32 distance;
    s32 heard;

    nearest = HEARD_FROM;
    if (volume <= 0) {
        return 0;
    }
    if (volume >= 0x80) {
        volume = 0x7F;
    }
    for (i = 0; i < 4; i++) {
        if (cameras[i].shown == 1) {
            dx = cameras[i].ear.x - at->x;
            if (dx >= -HEARD_FROM && dx <= HEARD_FROM) {
                dy = cameras[i].ear.y - at->y;
                if (dy >= -HEARD_FROM && dy <= HEARD_FROM) {
                    dz = cameras[i].ear.z - at->z;
                    if (dz >= -HEARD_FROM && dz <= HEARD_FROM) {
                        distance = SquareRoot((s64)dy * dy + ((s64)dx * dx + (s64)dz * dz));
                        if (distance < nearest) {
                            nearest = distance;
                        }
                    }
                }
            }
        }
    }
    heard = 0x1000 - Sine(nearest / 0x10000);
    heard = volume * heard / 0x1000;
    if (heard < 0) {
        heard = 0;
    }
    return heard;
}

/*
 * @routine 80072518 SoundRiderLoop
 * WHAT IT DOES: Keeps a rider's first sound going: its volume and pitch follow
 *   him, another sound takes the place of the one before.
 * HOW: The more views are open, the quieter it is; opening_scene_on counts as four
 *   views. Silent, it is stopped.
 * Entry: the sound, the rider, its volume, its pitch in half tones, held to 6
 *   either way. Exit: nothing.
 */
void SoundRiderLoop(s32 sound, s32 rider, s32 volume, f32 pitch) {
    s32 level;
    s32 views;

    if (pitch > 6.0) {
        pitch = 6.0f;
    }
    if (pitch < -6.0) {
        pitch = -6.0f;
    }
    level = SoundHeardVolume(&riders[rider].pos, volume);
    views = 0;
    if (cameras[0].shown != 0) {
        views++;
    }
    if (cameras[1].shown != 0) {
        views++;
    }
    if (cameras[2].shown != 0) {
        views++;
    }
    if (cameras[3].shown != 0) {
        views++;
    }
    if (opening_scene_on != 0) {
        views = 4;
    }
    level = level - (views * 10 - 1) * level / 100;
    if (level == 0) {
        if (rider_first_sounds[rider] != 0) {
            MusicStop(rider_first_sounds[rider], 0);
            rider_first_sounds[rider] = 0;
        }
    } else {
        if (rider_first_sounds[rider] != 0 && sound != rider_first_sound_ids[rider]) {
            MusicStop(rider_first_sounds[rider], 0);
            rider_first_sounds[rider] = 0;
        }
        if (rider_first_sounds[rider] == 0) {
            rider_first_sound_ids[rider] = sound;
            rider_first_sounds[rider] = MusicStartEffect(sound, level, 0x80, 0, 70);
            MusicSetPitch(rider_first_sounds[rider], pitch);
        } else {
            MusicSetVolume(rider_first_sounds[rider], level);
            MusicSetPitch(rider_first_sounds[rider], pitch);
        }
    }
}

/*
 * @routine 8007276C SoundRiderOnce
 * WHAT IT DOES: Plays a rider's second sound, in place of the one before.
 * HOW: Never quieter than the least volume given.
 * Entry: the sound, the rider, its volume, the least volume. Exit: nothing.
 */
void SoundRiderOnce(s32 sound, s32 rider, s32 volume, s32 least) {
    s32 level;

    level = SoundHeardVolume(&riders[rider].pos, volume);
    if (level < least) {
        level = least;
    }
    if (level != 0) {
        if (rider_second_sounds[rider] != 0) {
            MusicStop(rider_second_sounds[rider], 0);
            rider_second_sounds[rider] = 0;
        }
        rider_second_sounds[rider] = MusicStartEffect(sound, level, 0x80, 0, 90);
    }
}

/*
 * @routine 80072844 SoundPlaceLoop
 * WHAT IT DOES: Keeps the one sound going that belongs to a place.
 * HOW: Starts it, follows its volume, stops it when it is silent.
 * Entry: the sound, the place, its volume. Exit: nothing.
 */
void SoundPlaceLoop(s16 sound, Vec3i *at, s16 volume) {
    s32 level;

    level = SoundHeardVolume(at, volume);
    if (level == 0) {
        if (place_sound != 0) {
            MusicStop(place_sound, 0);
            place_sound = 0;
        }
    } else {
        if (place_sound == 0) {
            place_sound = MusicStartEffect(sound, level, 0x80, 0, 50);
        } else {
            MusicSetVolume(place_sound, level);
        }
    }
}

/*
 * @routine 800728E0 SongPlayForCourse
 * WHAT IT DOES: Asks for the course's song.
 * HOW: From a table.
 * Entry: the course in course. Exit: nothing.
 */
void SongPlayForCourse(void) {
    SongPlay(course_songs[course]);
}

/*
 * @routine 80072918 SoundAnyBusy
 * WHAT IT DOES: Whether anything plays. Nothing is known to reach it.
 * HOW: Asks the player about both kinds.
 * Entry: nothing. Exit: how many channels are busy.
 */
s32 SoundAnyBusy(void) {
    return MusicCountKind(3);
}

/*
 * @routine 80072938 SongBusy
 * WHAT IT DOES: Whether a song plays.
 * HOW: Asks the player about songs only.
 * Entry: nothing. Exit: how many channels are busy with it.
 */
s32 SongBusy(void) {
    return MusicCountKind(2);
}

/*
 * @routine 80072958 SoundRequestsClear
 * WHAT IT DOES: Forgets the frame's requests for sounds at places.
 * HOW: They lie in memory that lasts one frame, so only the list is cleared.
 * Entry: nothing. Exit: nothing.
 */
void SoundRequestsClear(void) {
    sound_requests = NULL;
}

/*
 * @routine 80072964 SoundRequestAdd
 * WHAT IT DOES: Asks for a sound at a place.
 * HOW: Puts a request before the others; with no memory left it is lost.
 * Entry: the sound, the place, its volume there, its priority, its pitch, its
 *   kind, its least volume. Exit: nothing.
 */
void SoundRequestAdd(s16 sound, Vec3i *at, s16 volume, s16 priority, f32 pitch, s16 kind, s16 least) {
    Request *r;

    r = DrawQueueAlloc(sizeof(Request));
    if (r != NULL) {
        r->next = sound_requests;
        r->at = *at;
        r->sound = sound;
        r->volume = volume;
        r->least = least;
        r->priority = priority;
        r->kind = kind;
        r->pitch = pitch;
        sound_requests = r;
    }
}

/*
 * @routine 80072A20 SoundRequestWithPitch
 * WHAT IT DOES: Asks for a rider's first sound, or the one for all, with a pitch.
 * HOW: SoundRequestAdd with no least volume.
 * Entry: the sound, the place, its volume, its priority, its pitch, its kind.
 *   Exit: nothing.
 */
void SoundRequestWithPitch(s16 sound, Vec3i *at, s16 volume, s16 priority, f32 pitch, s16 kind) {
    SoundRequestAdd(sound, at, volume, priority, pitch, kind, 0);
}

/*
 * @routine 80072A74 SoundRequestOnce
 * WHAT IT DOES: Asks for a sound that plays once at a place.
 * HOW: SoundRequestAdd with kind -1.
 * Entry: the sound, the place, its volume, its priority. Exit: nothing.
 */
void SoundRequestOnce(s16 sound, Vec3i *at, s16 volume, s16 priority) {
    SoundRequestAdd(sound, at, volume, priority, 0.0f, -1, 0);
}

/*
 * @routine 80072AC8 SoundRequestForRider
 * WHAT IT DOES: Asks for a rider's second sound.
 * HOW: SoundRequestAdd with the rider's kind, 4 to 7.
 * Entry: the sound, the place, its volume, its priority, the rider, the least
 *   volume. Exit: nothing.
 */
void SoundRequestForRider(s16 sound, Vec3i *at, s16 volume, s16 priority, s16 rider, s16 least) {
    SoundRequestAdd(sound, at, volume, priority, 0.0f, rider + 4, least);
}

/*
 * @routine 80072B24 SoundRequestsPlay
 * WHAT IT DOES: Plays the frame's requests.
 * HOW: By kind, with the player's thread stopped. For a rider's sounds the place
 *   given is not used: his own is.
 * Entry: nothing. Exit: nothing.
 */
void SoundRequestsPlay(void) {
    Request *r;

    osStopThread(&sound_thread);
    for (r = sound_requests; r != NULL; r = r->next) {
        switch (r->kind) {
        case -1:
            SoundPlayAtVolume(r->sound, SoundHeardVolume(&r->at, r->volume), r->priority);
            break;
        case 0:
        case 1:
        case 2:
        case 3:
            SoundRiderLoop(r->sound, r->kind, r->volume, r->pitch);
            break;
        case 4:
        case 5:
        case 6:
        case 7:
            SoundRiderOnce(r->sound, r->kind - 4, r->volume, r->least);
            break;
        case 10:
            SoundPlaceLoop(r->sound, &r->at, r->volume);
            break;
        }
    }
    osStartThread(&sound_thread);
}
