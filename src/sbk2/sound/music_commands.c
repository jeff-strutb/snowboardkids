/* The commands of the music player. A track is a stream of bytes: below 0x80 a
 * note, from 0x80 up a command, which reads what follows it and hands back
 * where the stream goes on. The commands are called through a table
 * (track_commands), in the order they have here but for two. */
#include "sbk2.h"

#define WIDE 0x80            /* set in a first byte: a second one follows */
#define TEMPO_UNIT 0x6000    /* 96 ticks a second in 256ths, at 120 beats a minute */
#define LOOP_FOREVER 0xFF
#define FULL_TURN 6.2831852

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

extern s32 channel_count;      /* how many channels there are */
extern Channel *player_channels; /* the channels */
extern s32 player_rate;      /* updates a second: the television's fields */
extern s32 reverb_songs_allowed;      /* 1: songs may change the reverb */

s32 EffectPlayWith(s32 number, s32 volume, s32 pan, s32 restart, s32 priority);
s32 PlayerRandom(s32 range);
s32 EchoChange(s32 type);

/*
 * @routine 80071620 MusicTrackEnd
 * WHAT IT DOES: Command 0x80: ends the track and frees the channel.
 * HOW: The player itself calls it too when a channel has faded out.
 * Entry: the channel, the stream (not used). Exit: NULL.
 */
u8 *MusicTrackEnd(Channel *channel, u8 *data) {
    channel->volume_data = NULL;
    channel->bend_data = NULL;
    channel->song = NULL;
    channel->effect = 0;
    channel->handle = 0;
    channel->wave_to_start = NULL;
    return NULL;
}

/*
 * @routine 80071640 MusicWaveSet
 * WHAT IT DOES: Command 0x81: chooses the wave the next notes play.
 * HOW: One byte, or two for a number of 0x80 and up.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicWaveSet(Channel *channel, u8 *data) {
    u16 wave;

    wave = *data++;
    if (wave & WIDE) {
        wave &= 0x7F;
        wave <<= 8;
        wave |= *data++;
    }
    channel->wave = wave;
    return data;
}

/*
 * @routine 80071670 MusicSlideStart
 * WHAT IT DOES: Command 0x82: makes each note slide up or down from the one
 *   before.
 * HOW: Takes how many ticks a slide lasts. The first one starts from the last
 *   note.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicSlideStart(Channel *channel, u8 *data) {
    s32 ticks;

    ticks = *data++;
    channel->slide = ticks;
    if (ticks != 0) {
        channel->slid_note = channel->note_pitch;
    }
    return data;
}

/*
 * @routine 80071690 MusicSlideStop
 * WHAT IT DOES: Command 0x83: no more slides.
 * HOW: A slide of no ticks.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicSlideStop(Channel *channel, u8 *data) {
    channel->slide = 0;
    return data;
}

/*
 * @routine 8007169C MusicEnvelopeSet
 * WHAT IT DOES: Command 0x84: sets the envelope, how loud a note is as it
 *   goes on. Also used for a song's stored envelopes.
 * HOW: Seven bytes: speed, first level, attack, peak, decay, sustain,
 *   release. A speed of 0 is taken as 1; a time of 0 is not looked for and
 *   gives a step without end. What each part moves in one step is worked out
 *   here.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicEnvelopeSet(Channel *channel, u8 *data) {
    s32 value;

    value = *data++;
    if (value == 0) {
        value = 1;
    }
    channel->envelope_speed = value;
    channel->envelope_scale = 0x400 / value;
    channel->envelope_first = *data++;
    value = *data++;
    channel->attack = value;
    channel->envelope_peak = *data++;
    channel->attack_step = 1.0 / (f32)value * (f32)(channel->envelope_peak - channel->envelope_first);
    value = *data++;
    channel->decay = value;
    channel->envelope_sustain = *data++;
    channel->decay_step = 1.0 / (f32)value * (f32)(channel->envelope_sustain - channel->envelope_peak);
    value = *data++;
    channel->release = value;
    channel->release_step = 1.0 / (f32)value;
    return data;
}

/*
 * @routine 800717C4 MusicTempoSet
 * WHAT IT DOES: Command 0x85: sets the tempo, in beats a minute.
 * HOW: For a song all its channels change together, each scaled by what was
 *   asked for this one from outside. A sound effect changes alone, and there
 *   the scaling is left out, a slip of the original.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicTempoSet(Channel *channel, u8 *data) {
    s32 i;
    s32 tempo;
    s32 scaled;
    Channel *other;

    tempo = *data++ * TEMPO_UNIT / 120 / player_rate;
    scaled = (tempo * channel->handle_tempo) >> 7;
    if (channel->effect != 0) {
        channel->tempo = tempo;
    } else {
        for (i = 0, other = player_channels; i < channel_count; i++, other++) {
            if (other->song == channel->song) {
                other->song_tempo = tempo;
                other->tempo = scaled;
            }
        }
    }
    return data;
}

/*
 * @routine 800718A8 MusicEarlyEndSet
 * WHAT IT DOES: Command 0x87: lets notes go a number of ticks before they
 *   end.
 * HOW: Takes the place of command 0x86.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicEarlyEndSet(Channel *channel, u8 *data) {
    channel->early_end = *data++;
    channel->cutoff = 0;
    return data;
}

/*
 * @routine 800718BC MusicCutoffSet
 * WHAT IT DOES: Command 0x86: lets notes go a number of ticks after they
 *   start.
 * HOW: Two bytes, high first. Takes the place of command 0x87.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCutoffSet(Channel *channel, u8 *data) {
    s16 cutoff;

    cutoff = *data++ << 8;
    cutoff |= *data++;
    channel->cutoff = cutoff;
    channel->early_end = 0;
    return data;
}

/*
 * @routine 800718E0 MusicVibratoUp
 * WHAT IT DOES: Command 0x88: vibrato that starts upward.
 * HOW: Three bytes: the ticks before it sets in, the ticks a full wave takes,
 *   its depth in 50ths of a semitone.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicVibratoUp(Channel *channel, u8 *data) {
    channel->vibrato_delay = *data++;
    channel->vibrato_speed = *data++;
    channel->vibrato_depth = (f32)*data++ / 50.0;
    channel->vibrato_step = FULL_TURN / (f32)channel->vibrato_speed;
    return data;
}

/*
 * @routine 80071950 MusicVibratoDown
 * WHAT IT DOES: Command 0x89: vibrato that starts downward.
 * HOW: As command 0x88 with the depth turned round.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicVibratoDown(Channel *channel, u8 *data) {
    channel->vibrato_delay = *data++;
    channel->vibrato_speed = *data++;
    channel->vibrato_depth = -(f32)*data++ / 50.0;
    channel->vibrato_step = FULL_TURN / (f32)channel->vibrato_speed;
    return data;
}

/*
 * @routine 800719C4 MusicVibratoStop
 * WHAT IT DOES: Command 0x8A: no more vibrato.
 * HOW: A speed of 0 is off; the pitch goes back.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicVibratoStop(Channel *channel, u8 *data) {
    channel->vibrato_speed = 0;
    channel->vibrato = 0.0f;
    return data;
}

/*
 * @routine 800719D4 MusicFixedLengthSet
 * WHAT IT DOES: Command 0x8B: gives all notes the same length, so that none
 *   is written with them.
 * HOW: One byte, or two. A length of 0 turns it off.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicFixedLengthSet(Channel *channel, u8 *data) {
    u8 value;

    value = *data++;
    if (value < 0x80) {
        channel->fixed_length = value;
    } else {
        channel->fixed_length = (value & 0x7F) << 8;
        channel->fixed_length += *data++;
    }
    return data;
}

/*
 * @routine 80071A14 MusicFixedLengthSkip
 * WHAT IT DOES: Command 0x8C: the next note brings its own length.
 * HOW: A mark the note reader takes away again.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicFixedLengthSkip(Channel *channel, u8 *data) {
    channel->ignore_fixed = 1;
    return data;
}

/*
 * @routine 80071A24 MusicTransposeSet
 * WHAT IT DOES: Command 0x8D: moves all notes up or down by semitones.
 * HOW: One byte, taken as signed when a note is read.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicTransposeSet(Channel *channel, u8 *data) {
    channel->transpose = *data++;
    return data;
}

/*
 * @routine 80071A34 MusicTransposeStop
 * WHAT IT DOES: Command 0x8E: notes are no longer moved by command 0x8D.
 * HOW: A mark. In this game nothing takes it away again before the channel is
 *   used anew.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicTransposeStop(Channel *channel, u8 *data) {
    channel->ignore_transpose = 1;
    return data;
}

/*
 * @routine 80071A44 MusicDetuneSet
 * WHAT IT DOES: Command 0x8F: detunes the channel.
 * HOW: One signed byte, in 100ths of a semitone. It takes the place of the
 *   last one in the pitch offset, which also holds what is set from outside.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicDetuneSet(Channel *channel, u8 *data) {
    s32 value;
    f32 detune;

    value = *data++;
    if (value & 0x80) {
        value |= ~0xFF;
    }
    detune = (f32)value / 100.0;
    channel->pitch_offset = channel->pitch_offset - channel->detune + detune;
    channel->detune = detune;
    return data;
}

/*
 * @routine 80071A9C MusicEnvelopeStored
 * WHAT IT DOES: Command 0x90: takes one of the song's stored envelopes.
 * HOW: A number of one byte or two; each envelope is 7 bytes, as command 0x84
 *   reads them.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicEnvelopeStored(Channel *channel, u8 *data) {
    s32 number;

    number = *data++;
    if (number & WIDE) {
        number &= 0x7F;
        number <<= 8;
        number |= *data++;
    }
    MusicEnvelopeSet(channel, &channel->song->envelopes[number * 7]);
    return data;
}

/*
 * @routine 80071AFC MusicEnvelopeKeep
 * WHAT IT DOES: Command 0x91: new notes go on with the envelope where it is.
 * HOW: A switch.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicEnvelopeKeep(Channel *channel, u8 *data) {
    channel->no_envelope = 1;
    return data;
}

/*
 * @routine 80071B0C MusicEnvelopeRestart
 * WHAT IT DOES: Command 0x92: each note starts the envelope again.
 * HOW: A switch.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicEnvelopeRestart(Channel *channel, u8 *data) {
    channel->no_envelope = 0;
    return data;
}

/*
 * @routine 80071B18 MusicWaveKeep
 * WHAT IT DOES: Command 0x93: new notes do not start the wave again, only its
 *   pitch changes.
 * HOW: A switch.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicWaveKeep(Channel *channel, u8 *data) {
    channel->no_trigger = 1;
    return data;
}

/*
 * @routine 80071B28 MusicWaveRestart
 * WHAT IT DOES: Command 0x94: each note starts the wave.
 * HOW: A switch.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicWaveRestart(Channel *channel, u8 *data) {
    channel->no_trigger = 0;
    return data;
}

/*
 * @routine 80071B34 MusicLoopStart
 * WHAT IT DOES: Command 0x95: starts a loop.
 * HOW: One byte, how many times it plays, 0xFF for ever. The places in all
 *   three streams are kept, four loops deep; a fifth is not checked for.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicLoopStart(Channel *channel, u8 *data) {
    s32 depth;

    depth = channel->loop_depth;
    channel->loop_count[depth] = *data++;
    channel->loop_data[depth] = data;
    channel->loop_volume_data[depth] = channel->volume_data;
    channel->loop_bend_data[depth] = channel->bend_data;
    channel->loop_volume[depth] = channel->volume;
    channel->loop_bend[depth] = channel->bend;
    channel->loop_volume_length[depth] = channel->volume_length;
    channel->loop_bend_length[depth] = channel->bend_length;
    channel->loop_depth++;
    return data;
}

/*
 * @routine 80071BE8 MusicLoopEnd
 * WHAT IT DOES: Command 0x96: the end of a loop.
 * HOW: Goes back to the loop's start with everything as it was there, or on
 *   when it has played often enough. The bend is kept as a byte without a
 *   sign, so a downward bend does not come back as it was, a slip of the
 *   original.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicLoopEnd(Channel *channel, u8 *data) {
    s32 depth;

    depth = channel->loop_depth - 1;
    if (channel->loop_count[depth] != LOOP_FOREVER) {
        if (--channel->loop_count[depth] == 0) {
            channel->loop_depth = depth;
            depth = -1;
        }
    }
    if (depth >= 0) {
        data = channel->loop_data[depth];
        channel->volume_data = channel->loop_volume_data[depth];
        channel->bend_data = channel->loop_bend_data[depth];
        channel->volume = channel->loop_volume[depth];
        channel->bend = channel->loop_bend[depth];
        channel->volume_length = channel->loop_volume_length[depth];
        channel->bend_length = channel->loop_bend_length[depth];
        channel->bend_pitch = channel->bend * channel->bend_scale;
    }
    return data;
}

/*
 * @routine 80071C94 MusicWobbleStart
 * WHAT IT DOES: Command 0x97: wobble, a pitch that jumps between two notes.
 * HOW: Three bytes: how far in semitones, updates spent there, updates spent
 *   on the note itself.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicWobbleStart(Channel *channel, u8 *data) {
    channel->wobble_amount = *data++;
    channel->wobble_on = *data++;
    channel->wobble_off = *data++;
    return data;
}

/*
 * @routine 80071CBC MusicWobbleStop
 * WHAT IT DOES: Command 0x98: no more wobble.
 * HOW: No updates spent off the note.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicWobbleStop(Channel *channel, u8 *data) {
    channel->wobble_on = 0;
    return data;
}

/*
 * @routine 80071CC8 MusicVelocityRead
 * WHAT IT DOES: Command 0x99: from here on each note is followed by its
 *   velocity.
 * HOW: A switch.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicVelocityRead(Channel *channel, u8 *data) {
    channel->has_velocity = 1;
    return data;
}

/*
 * @routine 80071CD8 MusicVelocityStop
 * WHAT IT DOES: Command 0x9A: notes come without a velocity.
 * HOW: A switch; the default one is used.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicVelocityStop(Channel *channel, u8 *data) {
    channel->has_velocity = 0;
    return data;
}

/*
 * @routine 80071CE4 MusicVelocitySet
 * WHAT IT DOES: Command 0x9B: sets the velocity all notes have from here on.
 * HOW: Also turns the notes' own off.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicVelocitySet(Channel *channel, u8 *data) {
    channel->default_velocity = *data++;
    channel->has_velocity = 0;
    return data;
}

/*
 * @routine 80071CF8 MusicPanSet
 * WHAT IT DOES: Command 0x9C: sets where the channel sounds, left to right.
 * HOW: Written as 0 to 255, kept as 0 to 127.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicPanSet(Channel *channel, u8 *data) {
    channel->pan = *data++ / 2;
    return data;
}

/*
 * @routine 80071D0C MusicNothing
 * WHAT IT DOES: Command 0x9D: does nothing.
 * HOW: Skips the two bytes that go with it.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicNothing(Channel *channel, u8 *data) {
    data += 2;
    return data;
}

/*
 * @routine 80071D14 MusicDrumsStart
 * WHAT IT DOES: Command 0x9E: notes from here on are drums.
 * HOW: One byte, which of the song's drum sets. In a set each note has its
 *   own wave, envelope, place and pitch.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicDrumsStart(Channel *channel, u8 *data) {
    channel->drums = (Drum *)((s32)channel->song + channel->song->drum_sets[*data++]);
    return data;
}

/*
 * @routine 80071D3C MusicDrumsStop
 * WHAT IT DOES: Command 0x9F: notes are notes again.
 * HOW: No drum set.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicDrumsStop(Channel *channel, u8 *data) {
    channel->drums = NULL;
    return data;
}

/*
 * @routine 80071D48 MusicNothingLater
 * WHAT IT DOES: Command 0xA0: does nothing.
 * HOW: Skips the byte that goes with it.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicNothingLater(Channel *channel, u8 *data) {
    data++;
    return data;
}

/*
 * @routine 80071D50 MusicJump
 * WHAT IT DOES: Command 0xA1: jumps to another place of the track.
 * HOW: Three offsets of two bytes, high first: into the notes, the volume and
 *   the bend, each from its start.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicJump(Channel *channel, u8 *data) {
    s32 to;
    s32 offset;

    to = *data++ << 8;
    to += *data++;
    offset = *data++ << 8;
    offset += *data++;
    channel->volume_data = channel->volume_start + offset;
    channel->volume_length = 1;
    offset = *data++ << 8;
    offset += *data;
    channel->bend_data = channel->bend_start + offset;
    channel->bend_length = 1;
    return channel->data_start + to;
}

/*
 * @routine 80071DC0 MusicReverbSet
 * WHAT IT DOES: Command 0xA2: sets the reverb.
 * HOW: The voice is told at the next note.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicReverbSet(Channel *channel, u8 *data) {
    channel->reverb = *data++;
    return data;
}

/*
 * @routine 80071DD0 MusicRandomTranspose
 * WHAT IT DOES: Command 0xA3: moves the notes by a random number of
 *   semitones.
 * HOW: Two bytes: the range, and what is added.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicRandomTranspose(Channel *channel, u8 *data) {
    channel->transpose = PlayerRandom(*data++);
    channel->transpose += *data++;
    return data;
}

/*
 * @routine 80071E20 MusicRandomVolume
 * WHAT IT DOES: Command 0xA4: a random volume.
 * HOW: Two bytes: the range, and what is added.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicRandomVolume(Channel *channel, u8 *data) {
    channel->volume = PlayerRandom(*data++);
    channel->volume += *data++;
    return data;
}

/*
 * @routine 80071E70 MusicRandomPan
 * WHAT IT DOES: Command 0xA5: a random place, left to right.
 * HOW: Two bytes: the range, and what is added.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicRandomPan(Channel *channel, u8 *data) {
    channel->pan = PlayerRandom(*data++);
    channel->pan += *data++;
    return data;
}

/*
 * @routine 80071EC0 MusicVolumeSet
 * WHAT IT DOES: Command 0xA6: sets the volume.
 * HOW: One byte. The volume stream may change it again.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicVolumeSet(Channel *channel, u8 *data) {
    channel->volume = *data++;
    return data;
}

/*
 * @routine 80071ED0 MusicEffectStart
 * WHAT IT DOES: Command 0xA7: starts a sound effect next to this track.
 * HOW: A number of one byte or two. The effect has this channel's volume and
 *   pan and also its priority, which is raised for the length of the call
 *   only, so that the effect cannot take this very channel. The new channel
 *   gets this one's handle, so both are stopped together, and its bank.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicEffectStart(Channel *channel, u8 *data) {
    s32 number;
    s32 handle;
    s32 i;
    Channel *other;

    number = *data++;
    if (number >= 0x80) {
        number = ((number & 0x7F) << 8) + *data++;
    }
    handle = EffectPlayWith(number, channel->volume, channel->pan, 0, channel->priority++);
    channel->priority--;
    if (handle != 0) {
        for (i = 0, other = player_channels; i < channel_count; i++, other++) {
            if (other->handle == handle) {
                other->handle = channel->handle;
                other->bank = channel->bank;
            }
        }
    }
    return data;
}

/*
 * @routine 80071FA0 MusicBendRangeSet
 * WHAT IT DOES: Command 0xA8: sets how far a full pitch bend goes.
 * HOW: In semitones, kept as what one step of the bend is worth. The bend
 *   that goes on is worked out again with the bend itself in place of the new
 *   scale, a slip of the original; the next byte of the bend stream puts it
 *   right.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicBendRangeSet(Channel *channel, u8 *data) {
    channel->bend_scale = (f32)*data++ * (1.0 / 64.0);
    channel->bend_pitch = channel->bend * channel->bend;
    return data;
}

/*
 * @routine 80071FDC MusicSweepSet
 * WHAT IT DOES: Command 0xA9: lets the channel move from side to side.
 * HOW: How fast, in 64ths of a step for each tick; 0 stops it.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicSweepSet(Channel *channel, u8 *data) {
    channel->sweep_speed = *data++;
    return data;
}

/*
 * @routine 80071FEC MusicReverbKindSet
 * WHAT IT DOES: Command 0xAA: chooses the kind of reverb.
 * HOW: Only while the game lets songs do so; the byte is passed over in any
 *   case.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicReverbKindSet(Channel *channel, u8 *data) {
    s32 type;

    type = *data++;
    if (reverb_songs_allowed == 1) {
        EchoChange(type);
    }
    return data;
}
