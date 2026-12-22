/* The commands of the music player. A track is a stream of bytes: below 0x80 a
 * note, from 0x80 up a command, which reads what follows it and hands back
 * where the stream goes on. The commands are called through a table, in the
 * order they have here but for two. */
#include "sound.h"

#define WIDE 0x80            /* set in a first byte: a second one follows */
#define TEMPO_UNIT 0x6000    /* 96 ticks a second in 256ths, at 120 beats a minute */
#define LOOP_FOREVER 0xFF

/*
 * @routine 8009CCA0 MusicCmdEnd
 * WHAT IT DOES: Command 0x80: ends the track and frees the channel.
 * HOW: The player itself calls it too when a channel has faded out.
 * Entry: the channel, the stream (not used). Exit: NULL.
 */
const u8 *MusicCmdEnd(struct Channel *channel, const u8 *data) {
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
const u8 *MusicCmdWave(struct Channel *channel, const u8 *data) {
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
const u8 *MusicCmdSlideOn(struct Channel *channel, const u8 *data) {
    channel->slide = *data++;
    return data;
}

/*
 * @routine 8009CD0C MusicCmdSlideOff
 * WHAT IT DOES: Command 0x83: no more slides.
 * HOW: A slide of no ticks.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
const u8 *MusicCmdSlideOff(struct Channel *channel, const u8 *data) {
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
const u8 *MusicCmdEnvelope(struct Channel *channel, const u8 *data) {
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
const u8 *MusicCmdTempo(struct Channel *channel, const u8 *data) {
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
const u8 *MusicCmdEarlyEnd(struct Channel *channel, const u8 *data) {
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
const u8 *MusicCmdCutoff(struct Channel *channel, const u8 *data) {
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
const u8 *MusicCmdVibratoUp(struct Channel *channel, const u8 *data) {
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
const u8 *MusicCmdVibratoDown(struct Channel *channel, const u8 *data) {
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
const u8 *MusicCmdVibratoOff(struct Channel *channel, const u8 *data) {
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
const u8 *MusicCmdFixedLength(struct Channel *channel, const u8 *data) {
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
const u8 *MusicCmdOwnLength(struct Channel *channel, const u8 *data) {
    channel->ignore_fixed = 1;
    return data;
}

/*
 * @routine 8009D074 MusicCmdTranspose
 * WHAT IT DOES: Command 0x8D: moves all notes up or down by semitones.
 * HOW: One signed byte.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
const u8 *MusicCmdTranspose(struct Channel *channel, const u8 *data) {
    channel->transpose = *data++;
    return data;
}

/*
 * @routine 8009D084 MusicCmdNotTransposed
 * WHAT IT DOES: Command 0x8E: the next note is not moved by command 0x8D.
 * HOW: A mark that is taken away when the pitch is set.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
const u8 *MusicCmdNotTransposed(struct Channel *channel, const u8 *data) {
    channel->ignore_transpose = 1;
    return data;
}

/*
 * @routine 8009D094 MusicCmdDetune
 * WHAT IT DOES: Command 0x8F: detunes the channel.
 * HOW: One signed byte, in 100ths of a semitone.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
const u8 *MusicCmdDetune(struct Channel *channel, const u8 *data) {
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
const u8 *MusicCmdSongEnvelope(struct Channel *channel, const u8 *data) {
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
const u8 *MusicCmdEnvelopeOff(struct Channel *channel, const u8 *data) {
    channel->no_envelope = 1;
    return data;
}

/*
 * @routine 8009D148 MusicCmdEnvelopeOn
 * WHAT IT DOES: Command 0x92: each note starts the envelope again.
 * HOW: A switch.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
const u8 *MusicCmdEnvelopeOn(struct Channel *channel, const u8 *data) {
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
const u8 *MusicCmdTriggerOff(struct Channel *channel, const u8 *data) {
    channel->no_trigger = 1;
    return data;
}

/*
 * @routine 8009D164 MusicCmdTriggerOn
 * WHAT IT DOES: Command 0x94: each note starts the wave.
 * HOW: A switch.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
const u8 *MusicCmdTriggerOn(struct Channel *channel, const u8 *data) {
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
const u8 *MusicCmdLoopStart(struct Channel *channel, const u8 *data) {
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
const u8 *MusicCmdLoopEnd(struct Channel *channel, const u8 *data) {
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
const u8 *MusicCmdWobbleOn(struct Channel *channel, const u8 *data) {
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
const u8 *MusicCmdWobbleOff(struct Channel *channel, const u8 *data) {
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
const u8 *MusicCmdVelocityOn(struct Channel *channel, const u8 *data) {
    channel->has_velocity = 1;
    return data;
}

/*
 * @routine 8009D2BC MusicCmdVelocityOff
 * WHAT IT DOES: Command 0x9A: notes come without a velocity.
 * HOW: A switch; the default one is used.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
const u8 *MusicCmdVelocityOff(struct Channel *channel, const u8 *data) {
    channel->has_velocity = 0;
    return data;
}

/*
 * @routine 8009D2C8 MusicCmdVelocity
 * WHAT IT DOES: Command 0x9B: sets the velocity all notes have from here on.
 * HOW: Also turns the notes' own off.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
const u8 *MusicCmdVelocity(struct Channel *channel, const u8 *data) {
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
const u8 *MusicCmdPan(struct Channel *channel, const u8 *data) {
    channel->pan = *data++ / 2;
    return data;
}

/*
 * @routine 8009D2FC MusicCmdSkipTwo
 * WHAT IT DOES: Command 0x9D: does nothing.
 * HOW: Skips the two bytes that go with it.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
const u8 *MusicCmdSkipTwo(struct Channel *channel, const u8 *data) {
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
const u8 *MusicCmdDrumsOn(struct Channel *channel, const u8 *data) {
    channel->drums = channel->song->drum_sets[*data++];
    return data;
}

/*
 * @routine 8009D330 MusicCmdDrumsOff
 * WHAT IT DOES: Command 0x9F: notes are notes again.
 * HOW: No drum set.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
const u8 *MusicCmdDrumsOff(struct Channel *channel, const u8 *data) {
    channel->drums = NULL;
    return data;
}

/*
 * @routine 8009D33C MusicCmdNothing
 * WHAT IT DOES: Command 0xA0: does nothing.
 * HOW: Nothing is left of it.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
const u8 *MusicCmdNothing(struct Channel *channel, const u8 *data) {
    return data;
}

/*
 * @routine 8009D348 MusicCmdGoto
 * WHAT IT DOES: Command 0xA1: jumps to another place of the track.
 * HOW: Three offsets of two bytes, high first: into the notes, the volume and
 *   the bend, each from its start.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
const u8 *MusicCmdGoto(struct Channel *channel, const u8 *data) {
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
const u8 *MusicCmdReverb(struct Channel *channel, const u8 *data) {
    channel->reverb = *data++;
    return data;
}

/*
 * @routine 8009D3BC MusicCmdRandomTranspose
 * WHAT IT DOES: Command 0xA3: moves the notes by a random number of semitones.
 * HOW: Two bytes: the range, and what is added.
 * Entry: the channel, the stream. Exit: where the stream goes on.
 */
const u8 *MusicCmdRandomTranspose(struct Channel *channel, const u8 *data) {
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
const u8 *MusicCmdRandomVolume(struct Channel *channel, const u8 *data) {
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
const u8 *MusicCmdRandomPan(struct Channel *channel, const u8 *data) {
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
const u8 *MusicCmdVolume(struct Channel *channel, const u8 *data) {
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
const u8 *MusicCmdStartEffect(struct Channel *channel, const u8 *data) {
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
const u8 *MusicCmdBendRange(struct Channel *channel, const u8 *data) {
    channel->bend_range = *data++;
    return data;
}
