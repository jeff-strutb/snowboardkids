/* The music player: songs and sound effects. Each has some channels, a channel
 * reads a track of notes and commands (music_commands.c) and two smaller
 * streams, volume and pitch bend, and drives one voice of the synthesizer. The
 * game only starts, stops and sets things here; the sound thread calls the
 * update once for each frame of the television. */
#include "sbk2.h"

#define TEMPO_UNIT 0x6000       /* 96 ticks a second in 256ths, at 120 beats a minute */
#define MICROSECONDS 1000000
#define ENDLESS 0x7FFF          /* the length of a note that is never let go */
#define NOT_STOPPING (-1)
#define TABLE_PRIORITY (-1)
#define AS_WRITTEN 0x80         /* volume, pan or tempo as the track has it */
#define FULL_VOLUME 0x7FFF
#define PAUSE 0x60              /* the note that is none */
#define LOWEST_KEY 0x30         /* added to the waves' own notes in the file */
#define BANK_PLACED 0x80000000
#define DRIVE_ROM 0xFF000000    /* a wave whose place starts so lies in the disk drive's ROM */
#define SIGNED(byte) (((byte) & 0x80) ? (byte) - 0x100 : (byte))

enum { KIND_EFFECTS = 1, KIND_SONGS = 2 };
enum { CHANNEL_HELD = 1 };      /* set until the sound thread lets a new song go */
enum { ENVELOPE_NONE, ENVELOPE_ATTACK, ENVELOPE_DECAY, ENVELOPE_SUSTAIN, ENVELOPE_RELEASE };
enum { COMMAND_HOLD, COMMAND_GO, COMMAND_REVERB };

/* A drum set's entry: one for each note. */
typedef struct Drum {
    u8 wave;
    u8 envelope;
    u8 pan;
    u8 note;
} Drum; /* 4 */

/* A song: for each of its tracks three streams of bytes, the notes, the volume
 * and the pitch bend. Offsets from the song's start, addresses once it has
 * played. */
typedef struct Song {
    /* 0x00 */ s32 count;
    /* 0x04 */ u8 **tracks;
    /* 0x08 */ u8 **volumes;
    /* 0x0C */ u8 **bends;
    /* 0x10 */ u8 *envelopes;   /* 7 bytes each */
    /* 0x14 */ s32 *drum_sets;  /* where each lies, from the song's start */
} Song; /* 0x18 */

/* A sampled sound, as Nintendo's synthesizer takes it. */
typedef struct Wave {
    /* 0x00 */ u8 *data;
    /* 0x04 */ s32 size;
    /* 0x08 */ u8 type;
    /* 0x09 */ u8 placed;       /* the addresses in it are fixed */
    /* 0x0A */ u8 pad0A[2];
    /* 0x0C */ void *loop;
    /* 0x10 */ void *book;
} Wave;

/* A set of waves with each one's own pitch. */
typedef struct Bank {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ s32 flags;       /* BANK_PLACED once its offsets are addresses */
    /* 0x14 */ u8 pad14[0xC];
    /* 0x20 */ s32 count;
    /* 0x24 */ u8 *base_notes;
    /* 0x28 */ f32 *detunes;    /* in the file a signed byte of 100ths of a semitone each */
    /* 0x2C */ Wave **waves;
} Bank; /* 0x30 */

/* One channel of the player: a song's track or a sound effect. Times are in
 * 256ths of a tick. */
typedef struct Channel {
    /* 0x000 */ u32 flags;         /* CHANNEL_HELD */
    /* 0x004 */ u8 *data;          /* the next byte to play, NULL: the channel is free */
    /* 0x008 */ Wave *wave_to_start; /* what the voice is to start in this update */
    /* 0x00C */ u32 time;
    /* 0x010 */ s32 stopping;      /* updates until it is silent, -1: goes on */
    /* 0x014 */ u32 volume_time;
    /* 0x018 */ u32 bend_time;
    /* 0x01C */ s32 stop_time;     /* what stopping started from */
    /* 0x020 */ f32 vibrato_depth;
    /* 0x024 */ f32 bend_pitch;    /* the bend in semitones */
    /* 0x028 */ f32 old_frequency; /* what the voice was last told */
    /* 0x02C */ f32 note_pitch;    /* the note against the wave's own */
    /* 0x030 */ f32 pitch_offset;  /* the detune and what is set from outside, by handle */
    /* 0x034 */ u8 *bend_data;
    /* 0x038 */ u8 *volume_data;
    /* 0x03C */ u32 note_end;
    /* 0x040 */ u32 note_start;
    /* 0x044 */ s32 handle;
    /* 0x048 */ s32 priority;
    /* 0x04C */ f32 last_note;     /* where a slide starts */
    /* 0x050 */ f32 slid_note;     /* where a slide is now */
    /* 0x054 */ u32 release_time;
    /* 0x058 */ f32 attack_step;   /* what the envelope moves in a tick, in each part */
    /* 0x05C */ f32 decay_step;
    /* 0x060 */ f32 release_step;
    /* 0x064 */ s32 envelope_scale; /* 1024ths of a tick for an envelope's step */
    /* 0x068 */ f32 vibrato;
    /* 0x06C */ f32 bend_scale;
    /* 0x070 */ f32 bend;          /* 0: none */
    /* 0x074 */ Song *song;
    /* 0x078 */ Bank *bank;
    /* 0x07C */ u8 *data_start;
    /* 0x080 */ Drum *drums;       /* NULL: notes are notes */
    /* 0x084 */ u8 *bend_start;
    /* 0x088 */ u8 *volume_start;
    /* 0x08C */ f32 detune;
    /* 0x090 */ u32 sweep_time;
    /* 0x094 */ s16 handle_tempo;  /* set from outside, 0x80: as written */
    /* 0x096 */ u16 length;
    /* 0x098 */ u16 tempo;
    /* 0x09A */ s16 handle_volume;
    /* 0x09C */ u16 old_volume;
    /* 0x09E */ u16 volume_length;
    /* 0x0A0 */ u16 bend_length;
    /* 0x0A2 */ u16 effect;        /* the sound effect's number, 0: a song */
    /* 0x0A4 */ u16 song_tempo;    /* before handle_tempo */
    /* 0x0A6 */ u16 ticks;         /* since the note started */
    /* 0x0A8 */ u16 fixed_length;
    /* 0x0AA */ u16 wave;
    /* 0x0AC */ s16 handle_pan;
    /* 0x0AE */ u16 cutoff;        /* a note is let go this long after it starts */
    /* 0x0B0 */ u16 early_end;     /* or this long before it ends */
    /* 0x0B2 */ u8 vibrato_delay;
    /* 0x0B3 */ u8 ignore_fixed;   /* for one note */
    /* 0x0B4 */ u8 slide;          /* ticks a slide takes */
    /* 0x0B5 */ u8 transpose;      /* added to a note, a byte that wraps */
    /* 0x0B6 */ u8 ignore_transpose; /* for one note */
    /* 0x0B7 */ u8 velocity;
    /* 0x0B8 */ u8 volume;
    /* 0x0B9 */ u8 pan;
    /* 0x0BA */ u8 old_pan;
    /* 0x0BB */ u8 envelope_speed;
    /* 0x0BC */ u8 envelope_first;
    /* 0x0BD */ u8 envelope_peak;
    /* 0x0BE */ u8 envelope_sustain;
    /* 0x0BF */ u8 envelope_phase;
    /* 0x0C0 */ u8 envelope;       /* where it is now */
    /* 0x0C1 */ u8 envelope_wait;
    /* 0x0C2 */ u8 attack;
    /* 0x0C3 */ u8 decay;
    /* 0x0C4 */ u8 release;
    /* 0x0C5 */ u8 playing;        /* the voice sounds */
    /* 0x0C6 */ u8 reverb;
    /* 0x0C7 */ u8 reverb_base;    /* added to it, set from outside */
    /* 0x0C8 */ u8 old_reverb;
    /* 0x0C9 */ u8 release_from;
    /* 0x0CA */ u8 wobble_on;
    /* 0x0CB */ u8 wobble_off;
    /* 0x0CC */ u8 wobble_wait;
    /* 0x0CD */ s8 wobble;
    /* 0x0CE */ u8 has_velocity;   /* 1: each note brings its own */
    /* 0x0CF */ u8 default_velocity;
    /* 0x0D0 */ u8 sweep_speed;    /* 0: the pan stands still */
    /* 0x0D1 */ u8 vibrato_speed;
    /* 0x0D2 */ u8 no_envelope;    /* 1: a new note goes on with the envelope */
    /* 0x0D3 */ u8 no_trigger;     /* 1: a new note does not start the wave again */
    /* 0x0D4 */ u8 wobble_amount;
    /* 0x0D5 */ u8 sweep_fraction;
    /* 0x0D6 */ u8 sweep_direction;
    /* 0x0D7 */ u8 loop_depth;
    /* 0x0D8 */ f32 vibrato_step;  /* a full turn over the speed */
    /* 0x0DC */ u8 *loop_data[4];
    /* 0x0EC */ u8 *loop_volume_data[4];
    /* 0x0FC */ u8 *loop_bend_data[4];
    /* 0x10C */ u16 loop_volume_length[4];
    /* 0x114 */ u16 loop_bend_length[4];
    /* 0x11C */ u8 loop_count[4];
    /* 0x120 */ u8 loop_volume[4];
    /* 0x124 */ u8 loop_bend[4];
    /* 0x128 */ u8 pad128[0xC];
} Channel; /* 0x134 */

/* A voice of the synthesizer. */
typedef struct Voice {
    s32 pad00[7];
} Voice; /* 0x1C */

typedef struct Synthesizer {
    s32 pad00[0x14];
} Synthesizer;

/* What the synthesizer calls to be told what to play. */
typedef struct MusicPlayer {
    /* 0x00 */ struct MusicPlayer *next;
    /* 0x04 */ void *argument;
    /* 0x08 */ s32 (*update)(void *argument);
    /* 0x0C */ s32 pad0C[3];
} MusicPlayer;

typedef struct Heap {
    /* 0x00 */ u8 *base;
    /* 0x04 */ u8 *current;
    /* 0x08 */ s32 size;
    /* 0x0C */ s32 count;
} Heap; /* 0x10 */

typedef struct VoiceSetup {
    /* 0x00 */ s16 priority;
    /* 0x02 */ s16 effect_bus;
    /* 0x04 */ u8 unity_pitch;
} VoiceSetup; /* 6 */

typedef struct SynthesizerSetup {
    /* 0x00 */ s32 virtual_voices;
    /* 0x04 */ s32 physical_voices;
    /* 0x08 */ s32 updates;
    /* 0x0C */ s32 effect_buses;
    /* 0x10 */ void *read_wave;
    /* 0x14 */ Heap *heap;
    /* 0x18 */ s32 rate;
    /* 0x1C */ u8 effect;
    /* 0x20 */ s32 *effect_values;
} SynthesizerSetup; /* 0x24 */

typedef struct OutputSetup {
    /* 0x00 */ s32 rate;
    /* 0x04 */ s32 frames;
    /* 0x08 */ s32 commands;
} OutputSetup; /* 0xC */

typedef struct PlayerSetup {
    /* 0x00 */ s32 flags;       /* 1: the waves' data lies in memory */
    /* 0x04 */ s32 channels;
    /* 0x08 */ s32 thread_priority;
    /* 0x0C */ u8 *heap;
    /* 0x10 */ s32 heap_size;
    /* 0x14 */ Bank *bank;
    /* 0x18 */ s32 wave_rom;
    /* 0x1C */ u8 **effects;
    /* 0x20 */ s32 *effect_priorities;
    /* 0x24 */ s32 commands_waiting; /* places in the queue of commands */
    /* 0x28 */ s32 pad28;
    /* 0x2C */ s32 updates;
    /* 0x30 */ s32 rate;
    /* 0x34 */ s32 commands;
    /* 0x38 */ s32 frames;
    /* 0x3C */ s32 read_buffers;
    /* 0x40 */ s32 read_size;
} PlayerSetup;

/* What the game asks of the sound thread. */
typedef struct Command {
    u8 command;
    s32 value;
} Command; /* 8 */

extern s32 tv_kind;            /* the television's kind, left by the boot code */
extern s32 player_flags;            /* the player's flags */
extern MusicPlayer player_client;
extern Heap player_heap;
extern s32 channel_count;            /* how many channels there are */
extern Voice *channel_voices;         /* a voice for each */
extern Channel *player_channels;       /* the channels */
extern u8 **effect_tracks;           /* the sound effects' tracks */
extern s32 *effect_priority_table;           /* their priorities */
extern s32 player_rate;            /* updates a second: the television's fields */
extern s32 player_period;            /* microseconds from one to the next */
extern u16 effects_volume;            /* the volume of all sound effects */
extern u16 songs_volume;            /* the volume of all songs */
extern s32 sound_next_handle;            /* the next handle to give out */
extern s32 player_random_state;            /* the random numbers' state */
extern Bank *bank_now;          /* the bank new channels get */
extern Bank *bank_usual;          /* the one it goes back to */
extern s32 reverb_songs_allowed;            /* 1: songs may change the reverb */
extern s32 reverb_kind;            /* the kind of reverb the game asked for */
extern s32 player_queue_read;            /* the next command to read */
extern s32 player_queue_write;            /* where the next one is written */
extern s32 player_queue_size;            /* how many the queue holds */
extern Command *player_queue;       /* the queue */
extern Synthesizer sound_synthesizer;

typedef struct TrackCommand {
    u8 *(*run)(Channel *channel, u8 *data); /* gives back where the track goes on */
} TrackCommand; /* 4 */

extern TrackCommand track_commands[]; /* the commands, 0x80 and up */

f32 sinf(f32 angle);
void osWritebackDCacheAll(void);
void alHeapInit(Heap *heap, u8 *base, s32 size);
void *alHeapDBAlloc(u8 *file, s32 line, Heap *heap, s32 count, s32 size);
void alSynAddPlayer(Synthesizer *synthesizer, MusicPlayer *player);
s32 alSynAllocVoice(Synthesizer *synthesizer, Voice *voice, VoiceSetup *setup);
void alSynStopVoice(Synthesizer *synthesizer, Voice *voice);
void alSynStartVoice(Synthesizer *synthesizer, Voice *voice, Wave *wave);
void alSynSetPitch(Synthesizer *synthesizer, Voice *voice, f32 pitch);
void alSynSetVol(Synthesizer *synthesizer, Voice *voice, s16 volume, s32 time);
void alSynSetFXMix(Synthesizer *synthesizer, Voice *voice, u8 reverb);
void alSynSetPan(Synthesizer *synthesizer, Voice *voice, u8 pan);

void SoundMakerStart(SynthesizerSetup *setup, s32 priority, OutputSetup *output, s32 buffers, s32 buffer_size, s32 fields);
s32 EchoChange(s32 type);
u8 *MusicTrackEnd(Channel *channel, u8 *data);
u8 *MusicEnvelopeSet(Channel *channel, u8 *data);
void PlayerVolumeSet(s32 kinds, s32 volume);
s32 PlayerSongStart(Song *song);
s32 EffectPlay(s32 number);
s32 EffectPlayWith(s32 number, s32 volume, s32 pan, s32 restart, s32 priority);
s32 SoundRelease(s32 handle);
s32 ReverbKindSet(s32 type);
void PlayerQueueMake(s32 size);
void PlayerQueueRun(void);
void PlayerCommandRun(Command *command);
s32 PlayerCommandPut(Command *command);
s32 PlayerUpdate(void *argument);
void ChannelReadNote(Channel *channel, s32 number);
void ChannelStartWave(Channel *channel, s32 number);
void ChannelTellVolume(Channel *channel, s32 number);
void ChannelTellPitch(Channel *channel, s32 number, f32 pitch);
void ChannelStartEnvelope(Channel *channel);
void ChannelMoveEnvelope(Channel *channel);
void ChannelStartSweep(Channel *channel);
void ChannelMoveSweep(Channel *channel);
f32 ChannelMoveWobble(Channel *channel);
f32 ChannelMoveVibrato(Channel *channel);
void ChannelReadVolume(Channel *channel);
void ChannelReadBend(Channel *channel);
f32 PowerOfTwo(f32 power);
void BankPlace(u8 *file, s32 wave_rom);
void ChannelReset(Channel *channel);
s32 ChannelFind(Song *song, s32 track);
void PlayerFill(u8 *to, u8 value, s32 size);
void PlayerCopy(u8 *from, u8 *to, s32 size);
void OffsetsPlace(s32 *offsets, void *base, s32 count);
s32 ChannelStartEffect(Channel *channel, s32 number, s32 volume, s32 pan, s32 priority);
void SoundFlagsSet(s32 handle, s32 mask, s32 bits);

/*
 * @routine 80072030 PlayerStart
 * WHAT IT DOES: Starts the music player: memory, channels, voices, waves and
 *   the thread that makes the sound.
 * HOW: The memory it is given is cleared and everything taken from it. A PAL
 *   television gives 50 updates a second, any other 60. The synthesizer is
 *   told to call the update (PlayerUpdate).
 * Entry: the settings. Exit: how much of the memory is used.
 */
s32 PlayerStart(PlayerSetup *setup) {
    VoiceSetup voice;
    SynthesizerSetup synthesizer;
    OutputSetup output;
    s32 i;

    player_flags = setup->flags;
    channel_count = setup->channels;
    effect_tracks = setup->effects;
    effect_priority_table = setup->effect_priorities;
    if (tv_kind == 0) {
        player_rate = 50;
    } else {
        player_rate = 60;
    }
    player_period = MICROSECONDS / player_rate;
    PlayerFill(setup->heap, 0, setup->heap_size);
    alHeapInit(&player_heap, setup->heap, setup->heap_size);
    channel_voices = alHeapDBAlloc(NULL, 0, &player_heap, 1, channel_count * sizeof(Voice));
    player_channels = alHeapDBAlloc(NULL, 0, &player_heap, 1, channel_count * sizeof(Channel));
    PlayerQueueMake(setup->commands_waiting);
    PlayerFill((u8 *)channel_voices, 0, channel_count * sizeof(Voice));
    PlayerFill((u8 *)player_channels, 0, channel_count * sizeof(Channel));
    if (setup->bank != NULL) {
        BankPlace((u8 *)setup->bank, setup->wave_rom);
        bank_usual = bank_now = setup->bank;
    } else {
        bank_usual = NULL;
    }
    synthesizer.virtual_voices = channel_count;
    synthesizer.physical_voices = channel_count;
    synthesizer.updates = setup->updates;
    synthesizer.read_wave = NULL;
    synthesizer.effect = 2;
    synthesizer.rate = 0;
    synthesizer.heap = &player_heap;
    output.rate = setup->rate;
    output.frames = setup->frames;
    output.commands = setup->commands;
    reverb_kind = 2;
    SoundMakerStart(&synthesizer, setup->thread_priority, &output, setup->read_buffers, setup->read_size, player_rate);
    PlayerVolumeSet(KIND_EFFECTS | KIND_SONGS, FULL_VOLUME);
    sound_next_handle = 1;
    player_random_state = 0x12345678;
    player_client.next = NULL;
    player_client.update = PlayerUpdate;
    player_client.argument = &player_client;
    alSynAddPlayer(&sound_synthesizer, &player_client);
    for (i = 0; i < channel_count; i++) {
        player_channels[i].playing = 0;
        ChannelReset(&player_channels[i]);
        voice.unity_pitch = 0;
        voice.priority = setup->thread_priority;
        voice.effect_bus = 0;
        alSynAllocVoice(&sound_synthesizer, &channel_voices[i], &voice);
    }
    return player_heap.current - player_heap.base;
}

/*
 * @routine 8007239C PlayerVolumeSet
 * WHAT IT DOES: Sets the volume of all sound effects, of all songs, or both.
 * HOW: The channels take it at their next update.
 * Entry: kinds, 1 effects and 2 songs; the volume, up to 0x7FFF. Exit:
 *   nothing.
 */
void PlayerVolumeSet(s32 kinds, s32 volume) {
    if (kinds & KIND_EFFECTS) {
        effects_volume = volume;
    }
    if (kinds & KIND_SONGS) {
        songs_volume = volume;
    }
}

/*
 * @routine 800723C8 PlayerSongStart
 * WHAT IT DOES: Starts a song.
 * HOW: The first time the offsets in it are made into addresses. Then each of
 *   its tracks gets a channel, all under one handle and held, and a command
 *   to the sound thread lets them go together. A channel can be taken from
 *   another sound (ChannelFind), so this always starts.
 * Entry: the song. Exit: its handle.
 */
s32 PlayerSongStart(Song *song) {
    s32 i;
    s32 handle;
    s32 count;
    Channel *channel;

    count = song->count;
    if ((u32)song->tracks < 0x400) {
        OffsetsPlace((s32 *)&song->tracks, song, 5);
        OffsetsPlace((s32 *)song->tracks, song, count);
        OffsetsPlace((s32 *)song->volumes, song, count);
        OffsetsPlace((s32 *)song->bends, song, count);
    }
    handle = sound_next_handle++;
    for (i = 0; i < count; i++) {
        if (song->tracks[i] != NULL) {
            channel = &player_channels[ChannelFind(song, i)];
            ChannelReset(channel);
            channel->flags |= CHANNEL_HELD;
            channel->song = song;
            channel->volume_data = channel->volume_start = song->volumes[i];
            channel->bend_data = channel->bend_start = song->bends[i];
            channel->data = channel->data_start = song->tracks[i];
            channel->handle = handle;
        }
    }
    SoundRelease(handle);
    return handle;
}

/*
 * @routine 80072540 EffectPlay
 * WHAT IT DOES: Starts a sound effect as it was written.
 * HOW: On the first free channel. When there is none, on the effect's channel
 *   of the lowest priority, as long as that is lower than its own.
 * Entry: its number. Exit: its handle, 0 when no channel was to be had.
 */
s32 EffectPlay(s32 number) {
    s32 i;
    s32 priority;
    s32 lowest;
    Channel *channel;
    Channel *best;

    priority = effect_priority_table[number];
    lowest = priority + 1;
    for (i = 0, channel = player_channels; i < channel_count; i++, channel++) {
        if (channel->data == NULL) {
            return ChannelStartEffect(channel, number, AS_WRITTEN, AS_WRITTEN, priority);
        }
        if (channel->effect != 0 && channel->priority < lowest) {
            lowest = channel->priority;
            best = channel;
        }
    }
    if (lowest < priority) {
        return ChannelStartEffect(best, number, AS_WRITTEN, AS_WRITTEN, priority);
    }
    return 0;
}

/*
 * @routine 800725F4 EffectPlayWith
 * WHAT IT DOES: Starts a sound effect.
 * HOW: With restart set, first on a channel that already plays the same
 *   effect. Then on the first free one, and when there is none on the
 *   effect's channel of the lowest priority, as long as that is lower than
 *   this one's.
 * Entry: its number; volume and pan, 0x80 as written; restart; priority, -1
 *   for its own. Exit: its handle, 0 when no channel was to be had.
 */
s32 EffectPlayWith(s32 number, s32 volume, s32 pan, s32 restart, s32 priority) {
    s32 i;
    s32 lowest;
    Channel *channel;
    Channel *best;

    if (priority == TABLE_PRIORITY) {
        priority = effect_priority_table[number];
    }
    if (restart != 0) {
        for (i = 0, channel = player_channels; i < channel_count; i++, channel++) {
            if (channel->effect == number) {
                return ChannelStartEffect(channel, number, volume, pan, priority);
            }
        }
    }
    lowest = priority + 1;
    for (i = 0, channel = player_channels; i < channel_count; i++, channel++) {
        if (channel->data == NULL) {
            return ChannelStartEffect(channel, number, volume, pan, priority);
        }
        if (channel->effect != 0 && channel->priority < lowest) {
            lowest = channel->priority;
            best = channel;
        }
    }
    if (lowest < priority) {
        return ChannelStartEffect(best, number, volume, pan, priority);
    }
    return 0;
}

/*
 * @routine 80072704 EffectPlayInPlace
 * WHAT IT DOES: Starts a sound effect in place of another. Nothing is known
 *   to reach it.
 * HOW: As EffectPlayWith, but the channel tried first is the one that plays
 *   the given handle.
 * Entry: its number; volume and pan, 0x80 as written; the handle to take
 *   over, 0 for none; priority, -1 for its own. Exit: its handle, 0 when no
 *   channel was to be had.
 */
s32 EffectPlayInPlace(s32 number, s32 volume, s32 pan, s32 handle, s32 priority) {
    s32 i;
    s32 lowest;
    Channel *channel;
    Channel *best;

    if (priority == TABLE_PRIORITY) {
        priority = effect_priority_table[number];
    }
    if (handle != 0) {
        for (i = 0, channel = player_channels; i < channel_count; i++, channel++) {
            if (channel->handle == handle) {
                return ChannelStartEffect(channel, number, volume, pan, priority);
            }
        }
    }
    lowest = priority + 1;
    for (i = 0, channel = player_channels; i < channel_count; i++, channel++) {
        if (channel->data == NULL) {
            return ChannelStartEffect(channel, number, volume, pan, priority);
        }
        if (channel->effect != 0 && channel->priority < lowest) {
            lowest = channel->priority;
            best = channel;
        }
    }
    if (lowest < priority) {
        return ChannelStartEffect(best, number, volume, pan, priority);
    }
    return 0;
}

/*
 * @routine 80072814 PlayerStop
 * WHAT IT DOES: Stops all sound effects, all songs, or both, fading them out.
 * HOW: Each channel counts down and frees itself. One that is still held goes
 *   at once. A channel that is being stopped already is left alone.
 * Entry: kinds, 1 effects and 2 songs; time, the updates the fade takes.
 *   Exit: nothing.
 */
void PlayerStop(s32 kinds, s32 time) {
    s32 i;
    s32 whole;
    Channel *channel;

    whole = (time == 0) ? 1 : time;
    for (i = 0, channel = player_channels; i < channel_count; i++, channel++) {
        if ((channel->effect != 0 && (kinds & KIND_EFFECTS)) || (channel->effect == 0 && (kinds & KIND_SONGS))) {
            if (channel->data != NULL && channel->stopping == NOT_STOPPING) {
                if (channel->flags & CHANNEL_HELD) {
                    channel->stop_time = 1;
                    channel->stopping = 0;
                    channel->flags &= ~CHANNEL_HELD;
                } else {
                    channel->stop_time = whole;
                    channel->stopping = time;
                }
            }
        }
    }
}

/*
 * @routine 800728E0 PlayerCount
 * WHAT IT DOES: Counts the channels that play sound effects, songs, or both.
 * HOW: A channel plays while it has something to read.
 * Entry: kinds, 1 effects and 2 songs. Exit: how many.
 */
s32 PlayerCount(s32 kinds) {
    s32 i;
    s32 count;
    Channel *channel;

    for (i = 0, channel = player_channels, count = 0; i < channel_count; i++, channel++) {
        if (channel->data != NULL) {
            if ((channel->effect != 0 && (kinds & KIND_EFFECTS)) || (channel->effect == 0 && (kinds & KIND_SONGS))) {
                count++;
            }
        }
    }
    return count;
}

/*
 * @routine 80072960 SoundFadeOut
 * WHAT IT DOES: Stops one sound or song, fading it out.
 * HOW: All channels under the handle count down and free themselves; held
 *   ones go at once.
 * Entry: its handle; time, the updates the fade takes. Exit: how many
 *   channels it has that were not being stopped already, 0 for handle 0.
 */
s32 SoundFadeOut(s32 handle, s32 time) {
    s32 i;
    s32 count;
    s32 whole;
    Channel *channel;

    if (handle == 0) {
        return 0;
    }
    whole = (time == 0) ? 1 : time;
    for (i = 0, channel = player_channels, count = 0; i < channel_count; i++, channel++) {
        if (channel->handle == handle && channel->stopping == NOT_STOPPING) {
            if (channel->flags & CHANNEL_HELD) {
                channel->stop_time = 1;
                channel->stopping = 0;
                channel->flags &= ~CHANNEL_HELD;
            } else {
                channel->stop_time = whole;
                channel->stopping = time;
            }
            count++;
        }
    }
    return count;
}

/*
 * @routine 80072A14 SoundCount
 * WHAT IT DOES: Counts the channels that still play a sound or song.
 * HOW: A channel gives up its handle when it ends.
 * Entry: the handle. Exit: how many, 0 for handle 0.
 */
s32 SoundCount(s32 handle) {
    Channel *channel;
    u32 count;
    s32 i;

    if (handle == 0) {
        return 0;
    }
    count = 0;
    for (i = 0, channel = player_channels; i < channel_count; i++, channel++) {
        if (channel->handle == handle) {
            count++;
        }
    }
    return count;
}

/*
 * @routine 80072A6C SoundVolumeSet
 * WHAT IT DOES: Sets the volume of one sound or song.
 * HOW: On top of what it sets for itself.
 * Entry: the handle; the volume, 0x80 as written. Exit: how many channels it
 *   has, 0 for handle 0.
 */
s32 SoundVolumeSet(s32 handle, s32 volume) {
    s32 i;
    s32 count;
    Channel *channel;

    if (handle == 0) {
        return 0;
    }
    for (i = 0, channel = player_channels, count = 0; i < channel_count; i++, channel++) {
        if (channel->handle == handle) {
            channel->handle_volume = volume;
            count++;
        }
    }
    return count;
}

/*
 * @routine 80072ACC SoundPanSet
 * WHAT IT DOES: Sets where one sound or song is heard, left to right.
 * HOW: Its own pan is multiplied by it; the voice is told at the next update.
 * Entry: the handle; the pan, 0x80 as written. Exit: how many channels it
 *   has, 0 for handle 0.
 */
s32 SoundPanSet(s32 handle, s32 pan) {
    s32 i;
    s32 count;
    Channel *channel;

    if (handle == 0) {
        return 0;
    }
    for (i = 0, channel = player_channels, count = 0; i < channel_count; i++, channel++) {
        if (channel->handle == handle) {
            channel->handle_pan = pan;
            channel->old_pan = 0xFF;
            count++;
        }
    }
    return count;
}

/*
 * @routine 80072B3C SoundPitchSet
 * WHAT IT DOES: Moves the pitch of one sound or song.
 * HOW: Added to every note, next to the channel's own detuning.
 * Entry: the handle; the pitch in semitones, 0 as written. Exit: how many
 *   channels it has, 0 for handle 0.
 */
s32 SoundPitchSet(s32 handle, f32 pitch) {
    s32 i;
    s32 count;
    Channel *channel;

    if (handle == 0) {
        return 0;
    }
    for (i = 0, channel = player_channels, count = 0; i < channel_count; i++, channel++) {
        if (channel->handle == handle) {
            channel->pitch_offset = pitch + channel->detune;
            count++;
        }
    }
    return count;
}

/*
 * @routine 80072BAC SoundTempoSet
 * WHAT IT DOES: Sets the tempo of one sound or song. Nothing is known to
 *   reach it.
 * HOW: Kept between 1 and 0x100, and used on the tempo it has set for itself.
 * Entry: the handle; the tempo, 0x80 as written. Exit: how many channels it
 *   has, 0 for handle 0.
 */
s32 SoundTempoSet(s32 handle, s32 tempo) {
    s32 i;
    s32 count;
    Channel *channel;

    if (handle == 0) {
        return 0;
    }
    if (tempo < 1) {
        tempo = 1;
    } else if (tempo > 0x100) {
        tempo = 0x100;
    }
    for (i = 0, channel = player_channels, count = 0; i < channel_count; i++, channel++) {
        if (channel->handle == handle) {
            channel->handle_tempo = tempo;
            channel->tempo = (channel->song_tempo * tempo) >> 7;
            count++;
        }
    }
    return count;
}

/*
 * @routine 80072C38 SoundReverbSet
 * WHAT IT DOES: Sets the reverb one sound or song has at least.
 * HOW: Kept between 0 and 0x7F. Its own reverb fills what is left above it;
 *   the voice is told at the next note.
 * Entry: the handle; the reverb. Exit: how many channels it has, 0 for handle
 *   0.
 */
s32 SoundReverbSet(s32 handle, s32 reverb) {
    s32 i;
    s32 count;
    Channel *channel;

    if (handle == 0) {
        return 0;
    }
    if (reverb < 0) {
        reverb = 0;
    } else if (reverb > 0x7F) {
        reverb = 0x7F;
    }
    for (i = 0, channel = player_channels, count = 0; i < channel_count; i++, channel++) {
        if (channel->handle == handle) {
            channel->reverb_base = reverb;
            channel->old_reverb = 0xFF;
            count++;
        }
    }
    return count;
}

/*
 * @routine 80072CC0 BankLoad
 * WHAT IT DOES: Makes a newly loaded bank of waves ready.
 * HOW: What the player's start does with its own bank.
 * Entry: the bank; where in the cartridge the waves' data begins. Exit:
 *   nothing.
 */
void BankLoad(u8 *file, s32 wave_rom) {
    BankPlace(file, wave_rom);
}

/*
 * @routine 80072CDC SongPlayFromBank
 * WHAT IT DOES: Starts a song with the waves of a given bank.
 * HOW: The bank is the current one for the length of the call, if it has been
 *   made ready.
 * Entry: the bank, NULL for the usual one; the song. Exit: the song's handle.
 */
s32 SongPlayFromBank(Bank *bank, Song *song) {
    s32 handle;

    if (bank != NULL && bank->flags < 0) {
        bank_now = bank;
    }
    handle = PlayerSongStart(song);
    bank_now = bank_usual;
    return handle;
}

/*
 * @routine 80072D20 EffectPlayFromBank
 * WHAT IT DOES: Starts a sound effect as it was written with the waves of a
 *   given bank. Nothing is known to reach it.
 * HOW: As SongPlayFromBank does for a song.
 * Entry: the bank, NULL for the usual one; the effect's number. Exit: its
 *   handle, 0 when it was not started.
 */
s32 EffectPlayFromBank(Bank *bank, s32 number) {
    s32 handle;

    if (bank != NULL && bank->flags < 0) {
        bank_now = bank;
    }
    handle = EffectPlay(number);
    bank_now = bank_usual;
    return handle;
}

/*
 * @routine 80072D64 EffectPlayFromBankWith
 * WHAT IT DOES: Starts a sound effect with the waves of a given bank. Nothing
 *   is known to reach it.
 * HOW: As SongPlayFromBank does for a song.
 * Entry: the bank, NULL for the usual one; then as EffectPlayWith. Exit: the
 *   effect's handle, 0 when it was not started.
 */
s32 EffectPlayFromBankWith(Bank *bank, s32 number, s32 volume, s32 pan, s32 restart, s32 priority) {
    s32 handle;

    if (bank != NULL && bank->flags < 0) {
        bank_now = bank;
    }
    handle = EffectPlayWith(number, volume, pan, restart, priority);
    bank_now = bank_usual;
    return handle;
}

/*
 * @routine 80072DBC SoundBank
 * WHAT IT DOES: Tells which bank a sound or song plays from. Nothing is known
 *   to reach it.
 * HOW: The bank of the first channel under the handle.
 * Entry: the handle. Exit: the bank, NULL for handle 0 or when nothing plays
 *   under it.
 */
Bank *SoundBank(s32 handle) {
    s32 i;
    Channel *channel;

    if (handle == 0) {
        return NULL;
    }
    for (i = 0, channel = player_channels; i < channel_count; i++, channel++) {
        if (channel->handle == handle) {
            return channel->bank;
        }
    }
    return NULL;
}

/*
 * @routine 80072E18 SoundHold
 * WHAT IT DOES: Holds a sound or song where it is. Nothing is known to reach
 *   it.
 * HOW: A command for the sound thread.
 * Entry: the handle. Exit: 1, or 0 when the queue is full.
 */
s32 SoundHold(s32 handle) {
    Command command;

    command.command = COMMAND_HOLD;
    command.value = handle;
    return PlayerCommandPut(&command);
}

/*
 * @routine 80072E3C SoundRelease
 * WHAT IT DOES: Lets a held sound or song go.
 * HOW: A command for the sound thread, so that all its channels start in the
 *   same update.
 * Entry: the handle. Exit: 1, or 0 when the queue is full.
 */
s32 SoundRelease(s32 handle) {
    Command command;

    command.command = COMMAND_GO;
    command.value = handle;
    return PlayerCommandPut(&command);
}

/*
 * @routine 80072E64 ReverbKindSet
 * WHAT IT DOES: Chooses the kind of reverb.
 * HOW: Remembered, and a command for the sound thread.
 * Entry: the kind. Exit: 1, or 0 when the queue is full.
 */
s32 ReverbKindSet(s32 type) {
    Command command;

    command.command = COMMAND_REVERB;
    command.value = type;
    reverb_kind = type;
    return PlayerCommandPut(&command);
}

/*
 * @routine 80072E94 ReverbAllowSongs
 * WHAT IT DOES: Lets songs change the reverb, or not. Nothing is known to
 *   reach it.
 * HOW: When they no longer may, the kind the game asked for last is set
 *   first.
 * Entry: 1: they may, 0: they may not. Exit: 1, or 0 when the queue is full;
 *   then nothing changes.
 */
s32 ReverbAllowSongs(s32 allowed) {
    s32 done;

    done = 1;
    if (allowed == 0) {
        done = ReverbKindSet(reverb_kind);
    }
    if (done != 0) {
        reverb_songs_allowed = allowed;
    }
    return done;
}

/*
 * @routine 80072ED8 PlayerQueueMake
 * WHAT IT DOES: Makes the queue of commands for the sound thread.
 * HOW: Between 0x40 and 0x400 places, from the player's memory.
 * Entry: how many places are asked for. Exit: nothing.
 */
void PlayerQueueMake(s32 size) {
    if (size < 0x40) {
        size = 0x40;
    } else if (size > 0x400) {
        size = 0x400;
    }
    player_queue = alHeapDBAlloc(NULL, 0, &player_heap, 1, size * sizeof(Command));
    player_queue_size = size;
    player_queue_write = 0;
    player_queue_read = 0;
}

/*
 * @routine 80072F54 PlayerQueueRun
 * WHAT IT DOES: Carries out the commands that wait.
 * HOW: Reads on until it has caught up with the writer; the queue goes round.
 * Entry: nothing. Exit: nothing.
 */
void PlayerQueueRun(void) {
    while (player_queue_read != player_queue_write) {
        PlayerCommandRun(&player_queue[player_queue_read]);
        player_queue_read++;
        if (player_queue_read == player_queue_size) {
            player_queue_read = 0;
        }
    }
}

/*
 * @routine 80072FD8 PlayerCommandRun
 * WHAT IT DOES: Carries out one command: hold, let go, or change the reverb.
 * HOW: The first two set and clear the mark in every channel of the handle.
 * Entry: the command. Exit: nothing.
 */
void PlayerCommandRun(Command *command) {
    switch (command->command) {
    case COMMAND_HOLD:
        SoundFlagsSet(command->value, ~CHANNEL_HELD, CHANNEL_HELD);
        break;
    case COMMAND_GO:
        SoundFlagsSet(command->value, ~CHANNEL_HELD, 0);
        break;
    case COMMAND_REVERB:
        EchoChange(command->value);
        break;
    }
}

/*
 * @routine 80073058 PlayerCommandPut
 * WHAT IT DOES: Puts a command in the queue.
 * HOW: One place always stays empty, so that a full queue does not look like
 *   an empty one. The place counts only once the command is in it.
 * Entry: the command. Exit: 1, or 0 when the queue is full.
 */
s32 PlayerCommandPut(Command *command) {
    s32 next;

    next = (player_queue_write + 1) % player_queue_size;
    if (next == player_queue_read) {
        return 0;
    }
    PlayerCopy((u8 *)command, (u8 *)&player_queue[player_queue_write], sizeof(Command));
    player_queue_write = next;
    return 1;
}

/*
 * @routine 800730EC PlayerUpdate
 * WHAT IT DOES: One update of the player: moves every channel on.
 * HOW: Carries out the waiting commands. Then, for each channel that is not
 *   held: starts the wave the last update left to be started, reads the notes
 *   that have come due, then the volume and bend streams. A channel that is
 *   being stopped counts down, and at the end is freed and its voice
 *   silenced. While a voice sounds, its envelope, sweep, vibrato, wobble,
 *   pitch and volume are worked out.
 * Entry: argument, not used. Exit: the microseconds until the next update.
 */
s32 PlayerUpdate(void *argument) {
    s32 i;
    Channel *channel;
    f32 pitch;

    PlayerQueueRun();
    for (i = 0, channel = player_channels; i < channel_count; i++, channel++) {
        if (channel->data == NULL) {
            continue;
        }
        if (channel->flags & CHANNEL_HELD) {
            continue;
        }
        if (channel->wave_to_start != NULL) {
            ChannelStartWave(channel, i);
        }
        channel->time += channel->tempo;
        if (channel->length != ENDLESS) {
            while (channel->note_end < channel->time && channel->data != NULL) {
                ChannelReadNote(channel, i);
            }
            if (channel->data == NULL) {
                continue;
            }
        }
        if (channel->volume_data != NULL && channel->volume_time < channel->time) {
            ChannelReadVolume(channel);
        }
        if (channel->bend_data != NULL && channel->bend_time < channel->time) {
            ChannelReadBend(channel);
        }
        if (channel->stopping != NOT_STOPPING) {
            channel->stopping--;
            if (channel->stopping == NOT_STOPPING) {
                channel->data = MusicTrackEnd(channel, NULL);
                if (channel->playing) {
                    channel->playing = 0;
                    alSynStopVoice(&sound_synthesizer, &channel_voices[i]);
                }
            }
        }
        if (channel->playing) {
            if (channel->envelope_phase != ENVELOPE_NONE) {
                ChannelMoveEnvelope(channel);
            }
            if (channel->sweep_speed != 0 && channel->sweep_time < channel->time) {
                ChannelMoveSweep(channel);
            }
            pitch = channel->pitch_offset;
            if (channel->vibrato_speed != 0) {
                pitch += ChannelMoveVibrato(channel);
            }
            if (channel->wobble_on != 0) {
                pitch += ChannelMoveWobble(channel);
            }
            if (channel->wave_to_start == NULL) {
                ChannelTellPitch(channel, i, pitch);
                ChannelTellVolume(channel, i);
            }
        }
        channel->ticks = (channel->time - channel->note_start) >> 8;
    }
    return player_period;
}

/*
 * @routine 8007335C ChannelReadNote
 * WHAT IT DOES: Reads a channel's next note, with the commands before it, and
 *   starts it.
 * HOW: Commands are carried out until a byte below 0x80 comes, which is the
 *   note. After it its velocity and its length, where they are not set for
 *   all notes. Note 0x60 is a pause: the note before is let go. With a drum
 *   set the note stands for an entry of it, which brings wave, pan, envelope
 *   and the real note. A voice that still sounds is first told to be silent
 *   and gets its new wave in the next update, so that it does not click. When
 *   the track has ended the voice is silenced.
 * Entry: the channel, its number. Exit: nothing.
 */
void ChannelReadNote(Channel *channel, s32 number) {
    u8 *data;
    u8 value;
    u8 reverb;
    s32 note;
    s32 wave;
    Bank *bank;

    data = channel->data;
    while (data != NULL && (value = *data) >= 0x80) {
        data = track_commands[value & 0x7F].run(channel, data + 1);
    }
    channel->data = data;
    if (data != NULL) {
        channel->last_note = channel->slid_note;
        note = *channel->data++;
        if (channel->has_velocity) {
            channel->velocity = *channel->data++;
        } else {
            channel->velocity = channel->default_velocity;
        }
        if (channel->fixed_length != 0) {
            if (channel->ignore_fixed) {
                channel->ignore_fixed = 0;
                value = *channel->data++;
                if (value < 0x80) {
                    channel->length = value;
                } else {
                    channel->length = *channel->data++ + ((value & 0x7F) << 8);
                }
            } else {
                channel->length = channel->fixed_length;
            }
        } else {
            value = *channel->data++;
            if (value < 0x80) {
                channel->length = value;
            } else {
                channel->length = *channel->data++ + ((value & 0x7F) << 8);
            }
        }
        channel->note_start = channel->note_end;
        channel->note_end += channel->length << 8;
        channel->ticks = 0;
        channel->wobble = 0;
        channel->wobble_wait = channel->wobble_off;
        if (note != PAUSE) {
            bank = channel->bank;
            if (channel->drums != NULL) {
                channel->wave = channel->drums[note].wave;
                channel->pan = channel->drums[note].pan / 2;
                MusicEnvelopeSet(channel, &channel->song->envelopes[channel->drums[note].envelope * 7]);
                note = channel->drums[note].note;
            }
            if (!channel->no_envelope) {
                ChannelStartEnvelope(channel);
            }
            if (channel->sweep_speed != 0) {
                ChannelStartSweep(channel);
            }
            wave = channel->wave;
            if (!channel->no_trigger) {
                channel->wave_to_start = bank->waves[wave];
                if (channel->playing && channel->old_volume != 0) {
                    channel->old_volume = 0;
                    alSynSetVol(&sound_synthesizer, &channel_voices[number], 0, player_period);
                } else {
                    ChannelStartWave(channel, number);
                }
            }
            channel->note_pitch = (f32)note + bank->detunes[wave];
            value = channel->transpose * (1 - channel->ignore_transpose);
            channel->note_pitch += (f32)SIGNED(value);
            reverb = channel->reverb;
            if (reverb != channel->old_reverb) {
                channel->old_reverb = reverb;
                alSynSetFXMix(&sound_synthesizer, &channel_voices[number], channel->reverb_base + (((AS_WRITTEN - channel->reverb_base) * reverb) >> 7));
            }
        } else if (channel->envelope_phase < ENVELOPE_RELEASE) {
            channel->envelope_phase = ENVELOPE_RELEASE;
            channel->release_time = channel->time;
            channel->envelope_wait = 1;
            channel->release_from = channel->envelope;
        }
    } else {
        if (channel->playing) {
            channel->playing = 0;
            alSynSetVol(&sound_synthesizer, &channel_voices[number], 0, player_period);
            alSynStopVoice(&sound_synthesizer, &channel_voices[number]);
        }
    }
}

/*
 * @routine 80073738 ChannelStartWave
 * WHAT IT DOES: Starts the wave a channel's note asked for.
 * HOW: The voice is stopped first when it sounds.
 * Entry: the channel, its number. Exit: nothing.
 */
void ChannelStartWave(Channel *channel, s32 number) {
    if (channel->playing) {
        alSynStopVoice(&sound_synthesizer, &channel_voices[number]);
    }
    channel->playing = 1;
    alSynStartVoice(&sound_synthesizer, &channel_voices[number], channel->wave_to_start);
    channel->wave_to_start = NULL;
}

/*
 * @routine 800737C4 ChannelTellVolume
 * WHAT IT DOES: Works out a channel's volume and pan and tells its voice.
 * HOW: The volume is the product of the channel's own, the envelope, the
 *   velocity, the one set from outside, that of all songs or all effects, and
 *   the fade when it is being stopped. The voice is told only what changed,
 *   and takes one update to get there. The channel's own pan is compared with
 *   the one worked out last, so with a pan set from outside it is told every
 *   time, a slip of the original.
 * Entry: the channel, its number. Exit: nothing.
 */
void ChannelTellVolume(Channel *channel, s32 number) {
    u32 volume;
    u8 pan;

    volume = (u32)(channel->volume * channel->envelope * channel->velocity * channel->handle_volume) >> 13;
    if (volume > FULL_VOLUME) {
        volume = FULL_VOLUME;
    }
    if (channel->effect == 0) {
        volume *= songs_volume;
    } else {
        volume *= effects_volume;
    }
    volume >>= 15;
    if (channel->stopping != NOT_STOPPING) {
        volume = volume * channel->stopping / channel->stop_time;
    }
    if (volume != channel->old_volume) {
        channel->old_volume = volume;
        alSynSetVol(&sound_synthesizer, &channel_voices[number], volume, player_period);
    }
    if (channel->pan != channel->old_pan) {
        volume = ((channel->pan * channel->handle_pan) >> 7) & 0x7F;
        channel->old_pan = volume;
        pan = volume;
        alSynSetPan(&sound_synthesizer, &channel_voices[number], pan);
    }
}

/*
 * @routine 80073928 ChannelTellPitch
 * WHAT IT DOES: Works out a channel's pitch and tells its voice.
 * HOW: In semitones: the note, or where a slide from the last note has got
 *   to, then what is added and the bend. An octave doubles the speed the wave
 *   is played at; the same variable holds that speed from there on. More than
 *   twice the speed cannot be played: then the note is made silent. The voice
 *   is told only when the pitch changed.
 * Entry: the channel, its number, what vibrato, wobble and detuning add.
 *   Exit: nothing.
 */
void ChannelTellPitch(Channel *channel, s32 number, f32 pitch) {
    f32 note;

    note = channel->note_pitch;
    if (channel->slide != 0) {
        if (channel->slide >= channel->ticks) {
            note = channel->last_note + (note - channel->last_note) / (f32)channel->slide * (f32)channel->ticks;
        }
        channel->slid_note = note;
    }
    note += pitch + channel->bend_pitch;
    if (note != channel->old_frequency) {
        channel->old_frequency = note;
        note = PowerOfTwo(note * 0.08333333333333333);
        if (note > 2.0) {
            note = 2.0f;
            channel->velocity = 0;
        }
        alSynSetPitch(&sound_synthesizer, &channel_voices[number], note);
    }
}

/*
 * @routine 80073A3C ChannelStartEnvelope
 * WHAT IT DOES: Starts a note's envelope and settles when the note is let go.
 * HOW: A number of ticks after its start, when that is set, or before its
 *   end; an endless note never.
 * Entry: the channel. Exit: nothing.
 */
void ChannelStartEnvelope(Channel *channel) {
    if (channel->length != ENDLESS) {
        if (channel->cutoff != 0) {
            channel->release_time = channel->note_start + (channel->cutoff << 8);
        } else {
            channel->release_time = channel->note_end - (channel->early_end << 8);
        }
    } else {
        channel->release_time = 0x7FFFFFFF;
    }
    channel->envelope_phase = ENVELOPE_ATTACK;
    channel->envelope = channel->envelope_first;
    channel->envelope_wait = channel->envelope_speed;
}

/*
 * @routine 80073AA4 ChannelMoveEnvelope
 * WHAT IT DOES: Moves a channel's envelope on.
 * HOW: Once in envelope_speed updates. The attack goes in a straight line
 *   from the first level to the peak, the decay from there to the sustain
 *   level, where it stays; from the time the note is let go the release goes
 *   down to nothing from wherever it was.
 * Entry: the channel. Exit: nothing.
 */
void ChannelMoveEnvelope(Channel *channel) {
    s32 step;

    if (channel->time >= channel->release_time && channel->envelope_phase < ENVELOPE_RELEASE) {
        channel->envelope_phase = ENVELOPE_RELEASE;
        channel->envelope_wait = 1;
        channel->release_from = channel->envelope;
    }
    if (--channel->envelope_wait == 0) {
        channel->envelope_wait = channel->envelope_speed;
        switch (channel->envelope_phase) {
        case ENVELOPE_ATTACK:
            step = (((channel->time - channel->note_start) >> 8) * channel->envelope_scale) >> 10;
            if (step < channel->attack) {
                channel->envelope = channel->envelope_first + (s32)(channel->attack_step * (f32)step);
            } else {
                channel->envelope_phase++;
                channel->envelope = channel->envelope_peak;
            }
            break;
        case ENVELOPE_DECAY:
            step = ((((channel->time - channel->note_start) >> 8) - channel->attack) * channel->envelope_scale) >> 10;
            if (step < channel->decay) {
                channel->envelope = channel->envelope_peak + (s32)(channel->decay_step * (f32)step);
            } else {
                channel->envelope_phase++;
                channel->envelope = channel->envelope_sustain;
            }
            break;
        case ENVELOPE_SUSTAIN:
            break;
        case ENVELOPE_RELEASE:
            step = (((channel->time - channel->release_time) >> 8) * channel->envelope_scale) >> 10;
            if (step < channel->release) {
                channel->envelope = channel->release_from - (s32)(channel->release_step * (f32)step * (f32)channel->release_from);
            } else {
                channel->envelope_phase++;
                channel->envelope = 0;
            }
            break;
        }
    }
}

/*
 * @routine 80073C98 ChannelStartSweep
 * WHAT IT DOES: Starts a channel's move from side to side with a new note.
 * HOW: From where the pan is, and toward the farther side.
 * Entry: the channel. Exit: nothing.
 */
void ChannelStartSweep(Channel *channel) {
    channel->sweep_time = channel->note_start;
    channel->sweep_fraction = 0;
    channel->sweep_direction = channel->pan & 0x40;
}

/*
 * @routine 80073CB4 ChannelMoveSweep
 * WHAT IT DOES: Moves a channel from side to side.
 * HOW: One step for each tick, in 64ths; at either side it turns round.
 * Entry: the channel. Exit: nothing; its pan.
 */
void ChannelMoveSweep(Channel *channel) {
    u32 moved;
    u32 speed;

    speed = channel->sweep_speed;
    do {
        moved = channel->sweep_fraction + speed;
        channel->sweep_time += 0x100;
        if (moved < 0x40) {
            channel->sweep_fraction = moved;
        } else {
            channel->sweep_fraction = moved & 0x3F;
            moved >>= 6;
            if (channel->sweep_direction == 0) {
                channel->pan += moved;
                if (channel->pan >= 0x80) {
                    channel->pan = 0x7F;
                    channel->sweep_direction = 1;
                }
            } else {
                channel->pan -= moved;
                if (channel->pan >= 0x80 || channel->pan == 0) {
                    channel->pan = 0;
                    channel->sweep_direction = 0;
                }
            }
        }
    } while (channel->sweep_time < channel->time);
}

/*
 * @routine 80073D6C ChannelMoveWobble
 * WHAT IT DOES: Moves a channel's wobble on: the pitch jumps off the note and
 *   back.
 * HOW: Two counts take turns.
 * Entry: the channel. Exit: the wobble in semitones.
 */
f32 ChannelMoveWobble(Channel *channel) {
    if (--channel->wobble_wait == 0) {
        if (channel->wobble == 0) {
            channel->wobble = channel->wobble_amount;
            channel->wobble_wait = channel->wobble_on;
        } else {
            channel->wobble = 0;
            channel->wobble_wait = channel->wobble_off;
        }
    }
    return (f32)channel->wobble;
}

/*
 * @routine 80073DC4 ChannelMoveVibrato
 * WHAT IT DOES: Moves a channel's vibrato on.
 * HOW: A sine that goes round once in vibrato_speed ticks, from vibrato_delay
 *   ticks into the note.
 * Entry: the channel. Exit: the vibrato in semitones.
 */
f32 ChannelMoveVibrato(Channel *channel) {
    s32 ticks;

    ticks = channel->ticks - channel->vibrato_delay;
    if (ticks > 0) {
        channel->vibrato = sinf((f32)ticks * channel->vibrato_step) * channel->vibrato_depth;
    }
    return channel->vibrato;
}

/*
 * @routine 80073E20 ChannelReadVolume
 * WHAT IT DOES: Reads a channel's volume stream up to now.
 * HOW: One step for each tick. A byte is a volume; with its top bit set it
 *   lasts longer than a tick, and one or two bytes more say how long.
 * Entry: the channel. Exit: nothing; its volume.
 */
void ChannelReadVolume(Channel *channel) {
    u8 value;

    do {
        channel->volume_time += 0x100;
        if (--channel->volume_length == 0) {
            value = *channel->volume_data++;
            if (value >= 0x80) {
                channel->volume = value & 0x7F;
                value = *channel->volume_data++;
                if (value >= 0x80) {
                    channel->volume_length = (value & 0x7F) << 8;
                    channel->volume_length += *channel->volume_data++ + 2;
                } else {
                    channel->volume_length = value + 2;
                }
            } else {
                channel->volume = value;
                channel->volume_length = 1;
            }
        }
    } while (channel->volume_time < channel->time);
}

/*
 * @routine 80073EE4 ChannelReadBend
 * WHAT IT DOES: Reads a channel's pitch bend stream up to now.
 * HOW: As ChannelReadVolume reads the volume. A byte of 0x40 is no bend.
 * Entry: the channel. Exit: nothing; its bend, and what that is in semitones.
 */
void ChannelReadBend(Channel *channel) {
    u8 value;

    do {
        channel->bend_time += 0x100;
        if (--channel->bend_length == 0) {
            value = *channel->bend_data++;
            if (value >= 0x80) {
                channel->bend = (f32)(value & 0x7F) - 64.0;
                channel->bend_pitch = channel->bend * channel->bend_scale;
                value = *channel->bend_data++;
                if (value >= 0x80) {
                    channel->bend_length = (value & 0x7F) << 8;
                    channel->bend_length += *channel->bend_data++ + 2;
                } else {
                    channel->bend_length = value + 2;
                }
            } else {
                channel->bend = (f32)value - 64.0;
                channel->bend_pitch = channel->bend * channel->bend_scale;
                channel->bend_length = 1;
            }
        }
    } while (channel->bend_time < channel->time);
}

/*
 * @routine 80073FF8 PowerOfTwo
 * WHAT IT DOES: Two to a power.
 * HOW: The first seven terms of the series, for a negative power one over the
 *   result for the positive one.
 * Entry: the power. Exit: the result.
 */
f32 PowerOfTwo(f32 power) {
    f32 square;

    if (power == 0.0f) {
        return 1.0f;
    }
    if (power > 0.0f) {
        square = power * power;
        return 1.0 + power * 0.693147180559945 + square * 0.240226506959101 + square * power * 0.0555041086648216 + square * square * 0.00961812910762848 + square * square * power * 0.00133335581464284 + square * square * square * 0.000154035303933816;
    }
    power = -power;
    square = power * power;
    return 1.0 / (1.0 + power * 0.693147180559945 + square * 0.240226506959101 + square * power * 0.0555041086648216 + square * square * 0.00961812910762848 + square * square * power * 0.00133335581464284 + square * square * square * 0.000154035303933816);
}

/*
 * @routine 8007418C BankPlace
 * WHAT IT DOES: Makes a bank of waves ready to be played.
 * HOW: Offsets in the bank become addresses, and each wave's data a place in
 *   the cartridge, unless it is marked as lying in the disk drive's ROM. The
 *   signed byte that stands for a wave's detuning becomes a number of
 *   semitones, with the note it was recorded at added. A bank or wave that
 *   was done before is left as it is.
 * Entry: the bank as loaded; where in the cartridge the waves' data begins.
 *   Exit: nothing.
 */
void BankPlace(u8 *file, s32 wave_rom) {
    Bank *bank;
    s32 i;
    f32 *detune;
    u8 value;
    f32 semitones;
    u32 place;

    bank = (Bank *)file;
    if ((bank->flags & BANK_PLACED) == 0) {
        bank->flags |= BANK_PLACED;
        OffsetsPlace((s32 *)&bank->base_notes, bank, 3);
        OffsetsPlace((s32 *)bank->waves, bank, bank->count);
        for (i = 0; i < bank->count; i++) {
            detune = &bank->detunes[i];
            value = *(u8 *)detune;
            semitones = SIGNED(value);
            *detune = semitones / 100.0;
            value = bank->base_notes[i] - LOWEST_KEY;
            semitones = SIGNED(value);
            *detune += semitones;
            if (bank->waves[i]->placed == 0) {
                place = (u32)bank->waves[i]->data;
                if ((place & DRIVE_ROM) != DRIVE_ROM) {
                    place += wave_rom;
                    bank->waves[i]->data = (u8 *)place;
                }
                bank->waves[i]->placed = 1;
                if (bank->waves[i]->loop != NULL) {
                    bank->waves[i]->loop += (s32)file;
                }
                if (bank->waves[i]->type == 0) {
                    bank->waves[i]->book += (s32)file;
                }
            }
        }
        osWritebackDCacheAll();
    }
}

/*
 * @routine 80074324 PlayerRandom
 * WHAT IT DOES: A random number for the commands that want one.
 * HOW: The state is moved up eight bits, each new bit set when exactly the
 *   0x08000000 bit, or that and the 0x40000000 bit, was on. The state is
 *   signed, so half of the results are negative.
 * Entry: the range. Exit: a number between minus and plus half of it.
 */
s32 PlayerRandom(s32 range) {
    s32 i;
    s32 bits;
    f32 part;

    for (i = 0; i < 8; i++) {
        bits = player_random_state & 0x48000000;
        player_random_state <<= 1;
        if (bits == 0x48000000 || bits == 0x08000000) {
            player_random_state |= 1;
        }
    }
    part = (f32)player_random_state / 65536.0f;
    part /= 65536.0f;
    return (f32)range * part;
}

/*
 * @routine 800743B8 ChannelReset
 * WHAT IT DOES: Puts a channel back to how a track finds it.
 * HOW: All zero, then what is not zero: 120 beats a minute, full volume, the
 *   middle. Only whether its voice sounds is kept, and the old values are
 *   ones that never come, so that the voice is told everything.
 * Entry: the channel. Exit: nothing.
 */
void ChannelReset(Channel *channel) {
    s32 i;
    u8 *to;
    u8 playing;
    u16 tempo;

    playing = channel->playing;
    channel->data = NULL;
    to = (u8 *)channel;
    for (i = 0; i < sizeof(Channel); i++) {
        *to++ = 0;
    }
    channel->old_reverb = 0xFF;
    channel->old_pan = 0xFF;
    channel->old_frequency = 99.9f;
    tempo = TEMPO_UNIT / player_rate;
    channel->song_tempo = tempo;
    channel->tempo = tempo;
    channel->has_velocity = 0;
    channel->default_velocity = 0x7F;
    channel->volume = 0x7F;
    channel->pan = 0x40;
    channel->bend_scale = 2.0f / 64.0f;
    channel->envelope_speed = 1;
    channel->attack = 1;
    channel->envelope_peak = 0x7F;
    channel->decay = 0xFF;
    channel->envelope_sustain = 0x7F;
    channel->release = 15;
    channel->attack_step = 1.0f;
    channel->decay_step = 1.0f / 255.0f;
    channel->release_step = 1.0f / 15.0f;
    channel->bank = bank_now;
    channel->old_volume = 0xFFFF;
    channel->length = 1;
    channel->volume_length = 1;
    channel->bend_length = 1;
    channel->stopping = NOT_STOPPING;
    channel->handle_volume = AS_WRITTEN;
    channel->handle_pan = AS_WRITTEN;
    channel->handle_tempo = AS_WRITTEN;
    channel->playing = playing;
}

/*
 * @routine 800744EC ChannelFind
 * WHAT IT DOES: Finds a channel for a song's track.
 * HOW: A free one if there is one. Then the sound effect of the lowest
 *   priority. Then a channel that plays another song, and one that plays the
 *   same track of this one. If all else fails the one that has the track's
 *   number. The third search never steps to the next channel, a slip of the
 *   original: it looks at the first one every time.
 * Entry: the song and the track. Exit: the channel's number.
 */
s32 ChannelFind(Song *song, s32 track) {
    s32 i;
    s32 lowest;
    s32 best;
    Channel *channel;

    for (i = 0, channel = player_channels; i < channel_count; i++, channel++) {
        if (channel->data == NULL) {
            return i;
        }
    }
    channel = player_channels;
    lowest = 0x7FFFFFFF;
    best = -1;
    for (i = 0; i < channel_count; i++, channel++) {
        if (channel->effect != 0 && channel->priority <= lowest) {
            lowest = channel->priority;
            best = i;
        }
    }
    if (best != -1) {
        return best;
    }
    for (i = 0, channel = player_channels; i < channel_count; i++) {
        if (channel->effect == 0 && channel->song != song) {
            return i;
        }
    }
    for (i = 0, channel = player_channels; i < channel_count; i++, channel++) {
        if (channel->song == song && song->tracks[track] == channel->data_start) {
            return i;
        }
    }
    return track % channel_count;
}

/*
 * @routine 8007466C PlayerFill
 * WHAT IT DOES: Fills memory with one value.
 * HOW: Byte by byte.
 * Entry: where; the value; how many bytes. Exit: nothing.
 */
void PlayerFill(u8 *to, u8 value, s32 size) {
    while (--size != -1) {
        *to++ = value;
    }
}

/*
 * @routine 80074698 PlayerCopy
 * WHAT IT DOES: Copies memory.
 * HOW: Byte by byte.
 * Entry: from where; to where; how many bytes. Exit: nothing.
 */
void PlayerCopy(u8 *from, u8 *to, s32 size) {
    while (--size != -1) {
        *to++ = *from++;
    }
}

/*
 * @routine 800746CC OffsetsPlace
 * WHAT IT DOES: Makes offsets into addresses.
 * HOW: An offset of 0 stands for nothing and stays 0.
 * Entry: the offsets; what they count from; how many. Exit: nothing.
 */
void OffsetsPlace(s32 *offsets, void *base, s32 count) {
    s32 i;

    for (i = 0; i < count; i++) {
        if (offsets[i] != 0) {
            offsets[i] += (s32)base;
        }
    }
}

/*
 * @routine 80074704 ChannelStartEffect
 * WHAT IT DOES: Puts a sound effect on a channel.
 * HOW: The channel is put back to the start and gets a new handle.
 * Entry: the channel; the effect's number; volume and pan, 0x80 as written;
 *   the priority. Exit: the handle.
 */
s32 ChannelStartEffect(Channel *channel, s32 number, s32 volume, s32 pan, s32 priority) {
    ChannelReset(channel);
    channel->effect = number;
    channel->handle_volume = volume;
    channel->handle_pan = pan;
    channel->handle = sound_next_handle;
    sound_next_handle++;
    channel->priority = priority;
    channel->data = channel->data_start = effect_tracks[number];
    return channel->handle;
}

/*
 * @routine 800747A0 SoundFlagsSet
 * WHAT IT DOES: Changes the flags of all channels of a sound or song.
 * HOW: Some are kept, some set.
 * Entry: the handle; the flags to keep; the flags to set. Exit: nothing.
 */
void SoundFlagsSet(s32 handle, s32 mask, s32 bits) {
    s32 i;
    Channel *channel;

    for (i = 0, channel = player_channels; i < channel_count; i++, channel++) {
        if (channel->handle == handle) {
            channel->flags = (channel->flags & mask) | bits;
        }
    }
}
