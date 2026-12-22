/* The commands of the music player. A track is a stream of bytes: below 0x80 a
 * note, from 0x80 up a command, which reads what follows it and hands back
 * where the stream goes on. The commands are called through a table, in the
 * order they have here but for two. */
#include "sbk.h"

#define WIDE 0x80            /* set in a first byte: a second one follows */
#define TEMPO_UNIT 0x6000    /* 96 ticks a second in 256ths, at 120 beats a minute */
#define LOOP_FOREVER 0xFF

/* A drum set's entry: one for each note. */
typedef struct Drum {
    u8 wave;
    u8 envelope;
    u8 pan;
    u8 note;
} Drum; /* 4 */

/* A song: for each of its tracks three streams of bytes, the notes, the volume
 * and the pitch bend. Offsets in the cartridge, addresses once it has played. */
typedef struct Song {
    /* 0x00 */ s32 count;
    /* 0x04 */ u8 **tracks;
    /* 0x08 */ u8 **volumes;
    /* 0x0C */ u8 **bends;
    /* 0x10 */ u8 *envelopes;   /* 7 bytes each */
    /* 0x14 */ s32 *drum_sets;  /* where each lies, from the song's start */
} Song; /* 0x18 */

/* One channel of the player: a song's track or a sound effect. Times are in
 * 256ths of a tick. */
typedef struct Channel {
    /* 0x000 */ u32 time;
    /* 0x004 */ u32 volume_time;
    /* 0x008 */ u32 bend_time;
    /* 0x00C */ u32 note_end;
    /* 0x010 */ u32 note_start;
    /* 0x014 */ s32 handle;
    /* 0x018 */ s32 stopping;      /* updates until it is silent, -1: goes on */
    /* 0x01C */ s32 stop_time;     /* what stopping started from */
    /* 0x020 */ s32 priority;
    /* 0x024 */ f32 old_frequency; /* what the voice was last told */
    /* 0x028 */ f32 length_f;
    /* 0x02C */ f32 detune;
    /* 0x030 */ f32 attack_step;   /* one over each part's length */
    /* 0x034 */ f32 decay_step;
    /* 0x038 */ f32 release_step;
    /* 0x03C */ f32 last_note;     /* where a slide starts */
    /* 0x040 */ f32 ticks_f;       /* ticks, as a float */
    /* 0x044 */ f32 vibrato_depth;
    /* 0x048 */ f32 vibrato;
    /* 0x04C */ f32 base_note;
    /* 0x050 */ f32 pitch_offset;  /* set from outside, by handle */
    /* 0x054 */ Song *song;
    /* 0x058 */ u8 *data;          /* the next byte to play, NULL: the channel is free */
    /* 0x05C */ u8 *data_start;
    /* 0x060 */ u8 *volume_data;
    /* 0x064 */ u8 *volume_start;
    /* 0x068 */ u8 *bend_data;
    /* 0x06C */ u8 *bend_start;
    /* 0x070 */ Drum *drums;       /* NULL: notes are notes */
    /* 0x074 */ u8 *loop_data[5];
    /* 0x088 */ u8 *loop_volume_data[5];
    /* 0x09C */ u8 *loop_bend_data[5];
    /* 0x0B0 */ s16 handle_volume; /* set from outside, 0x80: as written */
    /* 0x0B2 */ s16 handle_pan;
    /* 0x0B4 */ s16 handle_tempo;
    /* 0x0B6 */ u16 old_volume;
    /* 0x0B8 */ u16 tempo;
    /* 0x0BA */ u16 song_tempo;    /* before handle_tempo */
    /* 0x0BC */ u16 length;
    /* 0x0BE */ u16 effect;        /* the sound effect's number, 0: a song */
    /* 0x0C0 */ u16 fixed_length;
    /* 0x0C2 */ u16 cutoff;        /* a note is let go this long after it starts */
    /* 0x0C4 */ u16 early_end;     /* or this long before it ends */
    /* 0x0C6 */ u16 ticks;         /* since the note started */
    /* 0x0C8 */ u16 volume_length;
    /* 0x0CA */ u16 bend_length;
    /* 0x0CC */ u16 wave;
    /* 0x0CE */ u16 loop_volume_length[5];
    /* 0x0D8 */ u16 loop_bend_length[5];
    /* 0x0E2 */ u8 old_reverb;
    /* 0x0E3 */ u8 old_pan;
    /* 0x0E4 */ u8 playing;        /* the voice sounds */
    /* 0x0E5 */ u8 no_trigger;     /* 1: a new note does not start the wave again */
    /* 0x0E6 */ u8 ignore_fixed;   /* for one note */
    /* 0x0E7 */ u8 ignore_transpose; /* for one note */
    /* 0x0E8 */ u8 no_envelope;    /* 1: a new note goes on with the envelope */
    /* 0x0E9 */ u8 vibrato_speed;
    /* 0x0EA */ u8 slide;          /* ticks a slide takes */
    /* 0x0EB */ u8 wobble_on;
    /* 0x0EC */ u8 loop_depth;
    /* 0x0ED */ u8 has_velocity;   /* 1: each note brings its own */
    /* 0x0EE */ u8 default_velocity;
    /* 0x0EF */ u8 volume;
    /* 0x0F0 */ u8 bend;           /* 0x40: none */
    /* 0x0F1 */ u8 bend_range;
    /* 0x0F2 */ u8 pan;
    /* 0x0F3 */ u8 reverb;
    /* 0x0F4 */ u8 envelope_speed;
    /* 0x0F5 */ u8 envelope_first;
    /* 0x0F6 */ u8 envelope_peak;
    /* 0x0F7 */ u8 envelope_sustain;
    /* 0x0F8 */ u8 envelope_phase;
    /* 0x0F9 */ u8 envelope;       /* where it is now */
    /* 0x0FA */ u8 envelope_wait;
    /* 0x0FB */ u8 attack;
    /* 0x0FC */ u8 decay;
    /* 0x0FD */ u8 release;
    /* 0x0FE */ u8 note;
    /* 0x0FF */ u8 key;
    /* 0x100 */ u32 release_time;
    /* 0x104 */ u8 release_from;
    /* 0x105 */ u8 vibrato_delay;
    /* 0x106 */ u8 wobble_off;
    /* 0x107 */ u8 wobble_wait;
    /* 0x108 */ u8 velocity;
    /* 0x109 */ u8 loop_count[5];
    /* 0x10E */ u8 loop_volume[5];
    /* 0x113 */ u8 loop_bend[5];
    /* 0x118 */ s8 transpose;
    /* 0x119 */ s8 wobble_amount;
    /* 0x11A */ s8 wobble;
} Channel; /* 0x11C */

extern s32 channel_count;      /* how many channels there are */
extern Channel *music_channels; /* the channels */
extern s32 music_updates_a_second;      /* updates a second: the television's fields */

s32 MusicStartEffect(s32 number, s32 volume, s32 pan, s32 restart, s32 priority);
s32 MusicRandom(s32 range);

/*
 * @routine 8009CCA0 MusicCmdEnd
 * WHAT IT DOES: Command 0x80: ends the track and frees the channel.
 * HOW: The player itself calls it too when a channel has faded out.
 * Entry: the channel, the stream (not used). Exit: NULL.
 */
u8 *MusicCmdEnd(Channel *channel, u8 *data) {
    channel->volume_data = NULL;
    channel->bend_data = NULL;
    channel->song = NULL;
    channel->effect = 0;
    channel->handle = 0;
    return NULL;
}

/*
 * @routine 8009CCC0 MusicCmdWave
 * WHAT IT DOES: Command 0x81: chooses the wave the next notes play.
 * HOW: One byte, or two for a number of 0x80 and up.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdWave(Channel *channel, u8 *data) {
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
 * @routine 8009CCFC MusicCmdSlideOn
 * WHAT IT DOES: Command 0x82: makes each note slide up or down from the one
 *   before.
 * HOW: Takes how many ticks a slide lasts.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdSlideOn(Channel *channel, u8 *data) {
    channel->slide = *data++;
    return data;
}

/*
 * @routine 8009CD0C MusicCmdSlideOff
 * WHAT IT DOES: Command 0x83: no more slides.
 * HOW: A slide of no ticks.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdSlideOff(Channel *channel, u8 *data) {
    channel->slide = 0;
    return data;
}

/*
 * @routine 8009CD18 MusicCmdEnvelope
 * WHAT IT DOES: Command 0x84: sets the envelope, how loud a note is as it goes
 *   on. Also used for a song's stored envelopes.
 * HOW: Seven bytes: speed, first level, attack, peak, decay, sustain, release.
 *   A time of 0 is taken as 1, as one over each time is kept.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdEnvelope(Channel *channel, u8 *data) {
    u8 value;

    value = *data++;
    if (value == 0) {
        value = 1;
    }
    channel->envelope_speed = value;
    channel->envelope_first = *data++;
    value = *data++;
    if (value == 0) {
        value = 1;
    }
    channel->attack = value;
    channel->attack_step = 1.0 / (f32)value;
    channel->envelope_peak = *data++;
    value = *data++;
    if (value == 0) {
        value = 1;
    }
    channel->decay = value;
    channel->decay_step = 1.0 / (f32)value;
    channel->envelope_sustain = *data++;
    value = *data++;
    if (value == 0) {
        value = 1;
    }
    channel->release = value;
    channel->release_step = 1.0 / (f32)value;
    return data;
}

/*
 * @routine 8009CE3C MusicCmdTempo
 * WHAT IT DOES: Command 0x85: sets the tempo, in beats a minute.
 * HOW: For a song all its channels change together, each scaled by what was
 *   asked for this one from outside. A sound effect changes alone, and there
 *   the scaling is left out, a slip of the original.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdTempo(Channel *channel, u8 *data) {
    s32 i;
    s32 tempo;
    s32 scaled;
    Channel *other;

    tempo = (*data++ * TEMPO_UNIT / 120) / music_updates_a_second;
    scaled = (channel->handle_tempo * tempo) >> 7;
    if (channel->effect != 0) {
        channel->tempo = tempo;
    } else {
        for (i = 0, other = music_channels; i < channel_count; i++, other++) {
            if (other->song == channel->song) {
                other->song_tempo = tempo;
                other->tempo = scaled;
            }
        }
    }
    return data;
}

/*
 * @routine 8009CF1C MusicCmdEarlyEnd
 * WHAT IT DOES: Command 0x87: lets notes go a number of ticks before they end.
 * HOW: Takes the place of command 0x86.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdEarlyEnd(Channel *channel, u8 *data) {
    channel->early_end = *data++;
    channel->cutoff = 0;
    return data;
}

/*
 * @routine 8009CF30 MusicCmdCutoff
 * WHAT IT DOES: Command 0x86: lets notes go a number of ticks after they
 *   start.
 * HOW: Two bytes, high first. Takes the place of command 0x87.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdCutoff(Channel *channel, u8 *data) {
    s16 cutoff;

    cutoff = *data++ << 8;
    cutoff |= *data++;
    channel->cutoff = cutoff;
    channel->early_end = 0;
    return data;
}

/*
 * @routine 8009CF50 MusicCmdVibratoUp
 * WHAT IT DOES: Command 0x88: vibrato that starts upward.
 * HOW: Three bytes: the ticks before it sets in, its speed, its depth in 50ths
 *   of a semitone.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdVibratoUp(Channel *channel, u8 *data) {
    channel->vibrato_delay = *data++;
    channel->vibrato_speed = *data++;
    channel->vibrato_depth = (f32)*data++ / 50.0;
    return data;
}

/*
 * @routine 8009CFAC MusicCmdVibratoDown
 * WHAT IT DOES: Command 0x89: vibrato that starts downward.
 * HOW: As command 0x88 with the depth turned round.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdVibratoDown(Channel *channel, u8 *data) {
    channel->vibrato_delay = *data++;
    channel->vibrato_speed = *data++;
    channel->vibrato_depth = -(f32)*data++ / 50.0;
    return data;
}

/*
 * @routine 8009D00C MusicCmdVibratoOff
 * WHAT IT DOES: Command 0x8A: no more vibrato.
 * HOW: A speed of 0 is off; the pitch goes back.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdVibratoOff(Channel *channel, u8 *data) {
    channel->vibrato_speed = 0;
    channel->vibrato = 0;
    return data;
}

/*
 * @routine 8009D020 MusicCmdFixedLength
 * WHAT IT DOES: Command 0x8B: gives all notes the same length, so that none is
 *   written with them.
 * HOW: One byte, or two. A length of 0 turns it off.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdFixedLength(Channel *channel, u8 *data) {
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
 * @routine 8009D064 MusicCmdOwnLength
 * WHAT IT DOES: Command 0x8C: the next note brings its own length.
 * HOW: A mark the note reader takes away again.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdOwnLength(Channel *channel, u8 *data) {
    channel->ignore_fixed = 1;
    return data;
}

/*
 * @routine 8009D074 MusicCmdTranspose
 * WHAT IT DOES: Command 0x8D: moves all notes up or down by semitones.
 * HOW: One signed byte.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdTranspose(Channel *channel, u8 *data) {
    channel->transpose = *data++;
    return data;
}

/*
 * @routine 8009D084 MusicCmdNotTransposed
 * WHAT IT DOES: Command 0x8E: the next note is not moved by command 0x8D.
 * HOW: A mark that is taken away when the pitch is set.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdNotTransposed(Channel *channel, u8 *data) {
    channel->ignore_transpose = 1;
    return data;
}

/*
 * @routine 8009D094 MusicCmdDetune
 * WHAT IT DOES: Command 0x8F: detunes the channel.
 * HOW: One signed byte, in 100ths of a semitone.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdDetune(Channel *channel, u8 *data) {
    s32 value;

    value = *data++;
    if (value & 0x80) {
        value |= ~0xFF;
    }
    channel->detune = (f32)value / 100.0;
    return data;
}

/*
 * @routine 8009D0E0 MusicCmdSongEnvelope
 * WHAT IT DOES: Command 0x90: takes one of the song's stored envelopes.
 * HOW: A number of one byte or two; each envelope is 7 bytes, as command 0x84
 *   reads them.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdSongEnvelope(Channel *channel, u8 *data) {
    s32 number;

    number = *data++;
    if (number & WIDE) {
        number &= 0x7F;
        number <<= 8;
        number |= *data++;
    }
    MusicCmdEnvelope(channel, &channel->song->envelopes[number * 7]);
    return data;
}

/*
 * @routine 8009D138 MusicCmdEnvelopeOff
 * WHAT IT DOES: Command 0x91: new notes go on with the envelope where it is.
 * HOW: A switch.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdEnvelopeOff(Channel *channel, u8 *data) {
    channel->no_envelope = 1;
    return data;
}

/*
 * @routine 8009D148 MusicCmdEnvelopeOn
 * WHAT IT DOES: Command 0x92: each note starts the envelope again.
 * HOW: A switch.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdEnvelopeOn(Channel *channel, u8 *data) {
    channel->no_envelope = 0;
    return data;
}

/*
 * @routine 8009D154 MusicCmdTriggerOff
 * WHAT IT DOES: Command 0x93: new notes do not start the wave again, only its
 *   pitch changes.
 * HOW: A switch.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdTriggerOff(Channel *channel, u8 *data) {
    channel->no_trigger = 1;
    return data;
}

/*
 * @routine 8009D164 MusicCmdTriggerOn
 * WHAT IT DOES: Command 0x94: each note starts the wave.
 * HOW: A switch.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdTriggerOn(Channel *channel, u8 *data) {
    channel->no_trigger = 0;
    return data;
}

/*
 * @routine 8009D170 MusicCmdLoopStart
 * WHAT IT DOES: Command 0x95: starts a loop.
 * HOW: One byte, how many times it plays, 0xFF for ever. The places in all
 *   three streams are kept, five loops deep; a sixth is not checked for.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdLoopStart(Channel *channel, u8 *data) {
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
 * @routine 8009D1EC MusicCmdLoopEnd
 * WHAT IT DOES: Command 0x96: the end of a loop.
 * HOW: Goes back to the loop's start with everything as it was there, or on
 *   when it has played often enough.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdLoopEnd(Channel *channel, u8 *data) {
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
    }
    return data;
}

/*
 * @routine 8009D27C MusicCmdWobbleOn
 * WHAT IT DOES: Command 0x97: wobble, a pitch that jumps between two notes.
 * HOW: Three bytes: how far in semitones, updates spent there, updates spent
 *   on the note itself.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdWobbleOn(Channel *channel, u8 *data) {
    channel->wobble_amount = *data++;
    channel->wobble_on = *data++;
    channel->wobble_off = *data++;
    return data;
}

/*
 * @routine 8009D2A0 MusicCmdWobbleOff
 * WHAT IT DOES: Command 0x98: no more wobble.
 * HOW: No updates spent off the note.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdWobbleOff(Channel *channel, u8 *data) {
    channel->wobble_on = 0;
    return data;
}

/*
 * @routine 8009D2AC MusicCmdVelocityOn
 * WHAT IT DOES: Command 0x99: from here on each note is followed by its
 *   velocity.
 * HOW: A switch.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdVelocityOn(Channel *channel, u8 *data) {
    channel->has_velocity = 1;
    return data;
}

/*
 * @routine 8009D2BC MusicCmdVelocityOff
 * WHAT IT DOES: Command 0x9A: notes come without a velocity.
 * HOW: A switch; the default one is used.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdVelocityOff(Channel *channel, u8 *data) {
    channel->has_velocity = 0;
    return data;
}

/*
 * @routine 8009D2C8 MusicCmdVelocity
 * WHAT IT DOES: Command 0x9B: sets the velocity all notes have from here on.
 * HOW: Also turns the notes' own off.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdVelocity(Channel *channel, u8 *data) {
    channel->default_velocity = *data++;
    channel->has_velocity = 0;
    return data;
}

/*
 * @routine 8009D2DC MusicCmdPan
 * WHAT IT DOES: Command 0x9C: sets where the channel sounds, left to right.
 * HOW: Written as 0 to 255, kept as 0 to 127.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdPan(Channel *channel, u8 *data) {
    channel->pan = *data++ / 2;
    return data;
}

/*
 * @routine 8009D2FC MusicCmdSkipTwo
 * WHAT IT DOES: Command 0x9D: does nothing.
 * HOW: Skips the two bytes that go with it.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdSkipTwo(Channel *channel, u8 *data) {
    data += 2;
    return data;
}

/*
 * @routine 8009D308 MusicCmdDrumsOn
 * WHAT IT DOES: Command 0x9E: notes from here on are drums.
 * HOW: One byte, which of the song's drum sets. In a set each note has its own
 *   wave, envelope, place and pitch.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdDrumsOn(Channel *channel, u8 *data) {
    Drum *drums;

    drums = (Drum *)(channel->song->drum_sets[*data++] + (s32)channel->song);
    channel->drums = drums;
    return data;
}

/*
 * @routine 8009D330 MusicCmdDrumsOff
 * WHAT IT DOES: Command 0x9F: notes are notes again.
 * HOW: No drum set.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdDrumsOff(Channel *channel, u8 *data) {
    channel->drums = NULL;
    return data;
}

/*
 * @routine 8009D33C MusicCmdNothing
 * WHAT IT DOES: Command 0xA0: does nothing.
 * HOW: Nothing is left of it.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdNothing(Channel *channel, u8 *data) {
    return data;
}

/*
 * @routine 8009D348 MusicCmdGoto
 * WHAT IT DOES: Command 0xA1: jumps to another place of the track.
 * HOW: Three offsets of two bytes, high first: into the notes, the volume and
 *   the bend, each from its start.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdGoto(Channel *channel, u8 *data) {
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
 * @routine 8009D3AC MusicCmdReverb
 * WHAT IT DOES: Command 0xA2: sets the reverb.
 * HOW: The voice is told at the next note.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdReverb(Channel *channel, u8 *data) {
    channel->reverb = *data++;
    return data;
}

/*
 * @routine 8009D3BC MusicCmdRandomTranspose
 * WHAT IT DOES: Command 0xA3: moves the notes by a random number of semitones.
 * HOW: Two bytes: the range, and what is added.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdRandomTranspose(Channel *channel, u8 *data) {
    channel->transpose = MusicRandom(*data++);
    channel->transpose += *data++;
    return data;
}

/*
 * @routine 8009D40C MusicCmdRandomVolume
 * WHAT IT DOES: Command 0xA4: a random volume.
 * HOW: Two bytes: the range, and what is added.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdRandomVolume(Channel *channel, u8 *data) {
    channel->volume = MusicRandom(*data++);
    channel->volume += *data++;
    return data;
}

/*
 * @routine 8009D45C MusicCmdRandomPan
 * WHAT IT DOES: Command 0xA5: a random place, left to right.
 * HOW: Two bytes: the range, and what is added.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdRandomPan(Channel *channel, u8 *data) {
    channel->pan = MusicRandom(*data++);
    channel->pan += *data++;
    return data;
}

/*
 * @routine 8009D4AC MusicCmdVolume
 * WHAT IT DOES: Command 0xA6: sets the volume.
 * HOW: One byte. The volume stream may change it again.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdVolume(Channel *channel, u8 *data) {
    channel->volume = *data++;
    return data;
}

/*
 * @routine 8009D4BC MusicCmdStartEffect
 * WHAT IT DOES: Command 0xA7: starts a sound effect next to this track.
 * HOW: A number of one byte or two. The effect has this channel's volume and
 *   pan and also its priority, which is raised for the length of the call
 *   only. The new channel gets this one's handle, so both are stopped
 *   together.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdStartEffect(Channel *channel, u8 *data) {
    s32 number;
    s32 handle;
    s32 i;
    Channel *other;

    number = *data++;
    if (number >= 0x80) {
        number = ((number & 0x7F) << 8) + *data++;
    }
    handle = MusicStartEffect(number, channel->volume, channel->pan, 0, channel->priority++);
    channel->priority--;
    if (handle == 0) {
        return data;
    }
    for (i = 0, other = music_channels; i < channel_count; i++, other++) {
        if (handle == other->handle) {
            other->handle = channel->handle;
        }
    }
    return data;
}

/*
 * @routine 8009D598 MusicCmdBendRange
 * WHAT IT DOES: Command 0xA8: sets how far a full pitch bend goes.
 * HOW: In semitones.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
u8 *MusicCmdBendRange(Channel *channel, u8 *data) {
    channel->bend_range = *data++;
    return data;
}
