/* The music player: plays songs and sound effects on a number of channels, each
 * with one voice of the synthesizer. The synthesizer calls it at a steady pace,
 * once for each field of the television; it moves every channel on by one step
 * and tells the voices what changed. */
#include "sound.h"

#define UPDATES 60           /* a second */
#define AS_WRITTEN 0x80      /* volume, pan and tempo from outside that change nothing */
#define ENDLESS 0x7FFF       /* a note's length: it goes on until it is stopped */
#define TABLE_PRIORITY -1    /* take the sound effect's own */
#define NOT_STOPPING -1
#define MICROSECONDS 1000000
#define TEMPO_UNIT 0x6000    /* 96 ticks a second in 256ths, at 120 beats a minute */

enum {
    ENVELOPE_NONE,
    ENVELOPE_ATTACK,
    ENVELOPE_DECAY,
    ENVELOPE_SUSTAIN,
    ENVELOPE_RELEASE
};

/* the running player's settings and state */
extern const u8 *music_wave_keys;           /* the key each wave was recorded at */
extern const f32 *music_wave_detunes;       /* what each wave's pitch is off by */
extern u8 *const *effect_tracks;            /* the sound effects' tracks */
extern const s32 *music_effect_priorities;  /* their priorities */
extern u16 effects_volume;                  /* the volume of all sound effects */
extern u16 songs_volume;                    /* the volume of all songs */
extern s32 music_next_handle;               /* the next handle to give out */
extern s32 music_random_state;              /* the random numbers' state */
extern s32 wave_count;                      /* how many waves there are */
extern s32 music_update_count;              /* updates made */
extern const WaveBankFile *wave_bank;
/* the program's tables */
extern const u8 *(*music_commands[41])(struct Channel *channel, const u8 *data);/* the commands, 0x80 and up */
extern u8 velocity_curve[128];              /* a note's velocity made even to the ear */

static Channel channels[CHANNELS];
static s32 effect_count;              /* how many sound effects there are */

/*
 * @routine 8009D5A8 MusicSetUp
 * WHAT IT DOES: Starts the music player: channels, voices and waves.
 * HOW: 60 updates a second, as many as the television has fields. The synthesizer
 *   calls MusicUpdate; it has a voice for each channel.
 * Entry: the settings. Exit: nothing.
 */
void MusicSetUp(const struct PlayerSetup *setup) {
    s32 i;

    channel_count = CHANNELS;
    music_channels = channels;
    music_wave_keys = setup->wave_keys;
    music_wave_detunes = setup->wave_detunes;
    effect_tracks = setup->effects;
    music_effect_priorities = setup->effect_priorities;
    effect_count = setup->effect_count;
    music_updates_a_second = UPDATES;
    wave_bank = setup->bank;
    wave_count = wave_bank->wave_count;
    MusicSetKindVolume(KIND_EFFECTS | KIND_SONGS, FULL_VOLUME);
    music_update_count = 0;
    music_next_handle = 1;
    music_random_state = 0x12345678;
    for (i = 0; i < channel_count; i++) {
        music_channels[i].playing = 0;
        ChannelReset(&music_channels[i]);
    }
    SynthSetUp(wave_bank);
}

/*
 * @routine 8009D8B0 MusicSetKindVolume
 * WHAT IT DOES: Sets the volume of all sound effects, of all songs, or both.
 * HOW: The channels take it at their next update.
 * Entry: kinds, 1 effects and 2 songs; the volume, up to 0x7FFF. Exit: nothing.
 */
void MusicSetKindVolume(s32 kinds, s32 volume) {
    if (kinds & KIND_EFFECTS) {
        effects_volume = volume;
    }
    if (kinds & KIND_SONGS) {
        songs_volume = volume;
    }
}

/*
 * @routine 8009D8D8 MusicStartSong
 * WHAT IT DOES: Starts a song.
 * HOW: Each of its tracks gets a free channel, all under one handle; when there are
 *   not enough nothing starts.
 * Entry: the song. Exit: its handle, 0 when it was not started.
 */
s32 MusicStartSong(const struct Song *song) {
    s32 i;
    s32 handle;
    Channel *channel;
    s32 needed;
    s32 available;

    needed = 0;
    for (i = 0; i < song->count; i++) {
        if (song->tracks[i] != NULL) {
            needed++;
        }
    }
    for (i = 0, channel = music_channels, available = 0; i < channel_count; i++, channel++) {
        if (channel->data == NULL) {
            available++;
        }
    }
    if (available < needed) {
        return 0;
    }
    handle = music_next_handle++;
    for (i = 0; i < song->count; i++) {
        if (song->tracks[i] != NULL) {
            channel = &music_channels[ChannelFindFree()];
            ChannelReset(channel);
            channel->song = song;
            channel->volume_data = channel->volume_start = song->volumes[i];
            channel->bend_data = channel->bend_start = song->bends[i];
            channel->data = channel->data_start = song->tracks[i];
            channel->handle = handle;
        }
    }
    return handle;
}

/*
 * @routine 8009DBE4 MusicStartEffectPlain
 * WHAT IT DOES: Starts a sound effect as it was written. Nothing is known to
 *   reach it.
 * HOW: On the first free channel, with its own priority.
 * Entry: its number. Exit: its handle, 0 when no channel is free.
 */
s32 MusicStartEffectPlain(s32 number) {
    s32 i;
    s32 priority;
    Channel *channel;

    priority = music_effect_priorities[number];
    for (i = 0, channel = music_channels; i < channel_count; i++, channel++) {
        if (channel->data == NULL) {
            return ChannelStartEffect(channel, number, AS_WRITTEN, AS_WRITTEN, priority);
        }
    }
    return 0;
}

/*
 * @routine 8009DC68 MusicStartEffect
 * WHAT IT DOES: Starts a sound effect.
 * HOW: On the first free channel; with restart set, first on one that already
 *   plays the same effect. It never takes a channel from another sound, the
 *   priority is only kept.
 * Entry: its number; volume and pan, 0x80 as written; restart; priority, -1 for
 *   its own. Exit: its handle, 0 when no channel is free.
 */
s32 MusicStartEffect(s32 number, s32 volume, s32 pan, s32 restart, s32 priority) {
    s32 i;
    Channel *channel;

    if (priority == TABLE_PRIORITY) {
        priority = music_effect_priorities[number];
    }
    if (restart) {
        for (i = 0, channel = music_channels; i < channel_count; i++, channel++) {
            if (number == channel->effect) {
                return ChannelStartEffect(channel, number, volume, pan, priority);
            }
        }
    }
    for (i = 0, channel = music_channels; i < channel_count; i++, channel++) {
        if (channel->data == NULL) {
            return ChannelStartEffect(channel, number, volume, pan, priority);
        }
    }
    return 0;
}

/*
 * @routine 8009DD5C MusicStopKind
 * WHAT IT DOES: Stops all sound effects, all songs, or both, fading them out.
 * HOW: Each channel counts down and frees itself.
 * Entry: kinds, 1 effects and 2 songs; time, the updates the fade takes.
 *   Exit: nothing.
 */
void MusicStopKind(s32 kinds, s32 time) {
    s32 i;
    s32 whole;
    Channel *channel;

    if (time != 0) {
        whole = time;
    } else {
        whole = 1;
    }
    for (i = 0, channel = music_channels; i < channel_count; i++, channel++) {
        if ((channel->effect != 0 && (kinds & KIND_EFFECTS)) || (channel->effect == 0 && (kinds & KIND_SONGS))) {
            channel->stopping = time;
            channel->stop_time = whole;
        }
    }
}

/*
 * @routine 8009DDE4 MusicCountKind
 * WHAT IT DOES: Counts the channels that play sound effects, songs, or both.
 * HOW: A channel plays while it has something to read.
 * Entry: kinds, 1 effects and 2 songs. Exit: how many.
 */
s32 MusicCountKind(s32 kinds) {
    s32 i;
    s32 count;
    Channel *channel;

    for (i = 0, channel = music_channels, count = 0; i < channel_count; i++, channel++) {
        if (channel->data != NULL) {
            if ((channel->effect != 0 && (kinds & KIND_EFFECTS)) || (channel->effect == 0 && (kinds & KIND_SONGS))) {
                count++;
            }
        }
    }
    return count;
}

/*
 * @routine 8009DE50 MusicStop
 * WHAT IT DOES: Stops one sound or song, fading it out.
 * HOW: All channels under the handle count down and free themselves.
 * Entry: its handle; time, the updates the fade takes. Exit: how many channels
 *   it has, 0 for handle 0.
 */
s32 MusicStop(s32 handle, s32 time) {
    s32 i;
    s32 count;
    s32 whole;
    Channel *channel;

    if (handle == 0) {
        return 0;
    }
    if (time != 0) {
        whole = time;
    } else {
        whole = 1;
    }
    for (i = 0, channel = music_channels, count = 0; i < channel_count; i++, channel++) {
        if (handle == channel->handle) {
            channel->stopping = time;
            channel->stop_time = whole;
            count++;
        }
    }
    return count;
}

/*
 * @routine 8009DEC4 MusicCount
 * WHAT IT DOES: Counts the channels that still play a sound or song.
 * HOW: A channel gives up its handle when it ends.
 * Entry: the handle. Exit: how many, 0 for handle 0.
 */
s32 MusicCount(s32 handle) {
    s32 i;
    s32 count;
    Channel *channel;

    if (handle == 0) {
        return 0;
    }
    for (i = 0, channel = music_channels, count = 0; i < channel_count; i++, channel++) {
        if (handle == channel->handle) {
            count++;
        }
    }
    return count;
}

/*
 * @routine 8009DF14 MusicSetVolume
 * WHAT IT DOES: Sets the volume of one sound or song.
 * HOW: On top of what it sets for itself.
 * Entry: the handle; the volume, 0x80 as written. Exit: how many channels it
 *   has, 0 for handle 0.
 */
s32 MusicSetVolume(s32 handle, s32 volume) {
    s32 i;
    s32 count;
    Channel *channel;

    if (handle == 0) {
        return 0;
    }
    for (i = 0, channel = music_channels, count = 0; i < channel_count; i++, channel++) {
        if (handle == channel->handle) {
            channel->handle_volume = volume;
            count++;
        }
    }
    return count;
}

/*
 * @routine 8009DF78 MusicSetPan
 * WHAT IT DOES: Sets where one sound or song is heard, left to right. Nothing
 *   is known to reach it.
 * HOW: Its own pan is multiplied by it.
 * Entry: the handle; the pan, 0x80 as written. Exit: how many channels it has,
 *   0 for handle 0.
 */
s32 MusicSetPan(s32 handle, s32 pan) {
    s32 i;
    s32 count;
    Channel *channel;

    if (handle == 0) {
        return 0;
    }
    for (i = 0, channel = music_channels, count = 0; i < channel_count; i++, channel++) {
        if (handle == channel->handle) {
            channel->handle_pan = pan;
            count++;
        }
    }
    return count;
}

/*
 * @routine 8009DFDC MusicSetPitch
 * WHAT IT DOES: Moves the pitch of one sound or song.
 * HOW: Added to every note.
 * Entry: the handle; the pitch in semitones, 0 as written. Exit: how many
 *   channels it has, 0 for handle 0.
 */
s32 MusicSetPitch(s32 handle, f32 pitch) {
    s32 i;
    s32 count;
    Channel *channel;

    if (handle == 0) {
        return 0;
    }
    for (i = 0, channel = music_channels, count = 0; i < channel_count; i++, channel++) {
        if (handle == channel->handle) {
            channel->pitch_offset = pitch;
            count++;
        }
    }
    return count;
}

/*
 * @routine 8009E040 MusicSetTempo
 * WHAT IT DOES: Sets the tempo of one sound or song. Nothing is known to reach
 *   it.
 * HOW: Kept between 1 and 0x100, and used on the tempo it has set for itself.
 * Entry: the handle; the tempo, 0x80 as written. Exit: how many channels it
 *   has, 0 for handle 0.
 */
s32 MusicSetTempo(s32 handle, s32 tempo) {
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
    for (i = 0, channel = music_channels, count = 0; i < channel_count; i++, channel++) {
        if (handle == channel->handle) {
            channel->handle_tempo = tempo;
            channel->tempo = (channel->song_tempo * tempo) >> 7;
            count++;
        }
    }
    return count;
}

/*
 * @routine 8009E0D4 MusicUpdate
 * WHAT IT DOES: One update of the player: moves every channel on.
 * HOW: Reads the notes that have come due, then the volume and bend streams. A
 *   channel that is being stopped counts down, and at the end is freed and its
 *   voice silenced. While a voice sounds, its envelope, vibrato, wobble, pitch
 *   and volume are worked out.
 * Entry: nothing. Exit: the microseconds until the next update.
 */
s32 MusicUpdate(void) {
    s32 i;
    Channel *channel;

    for (i = 0, channel = music_channels; i < channel_count; i++, channel++) {
        if (channel->data == NULL) {
            continue;
        }
        channel->time += channel->tempo;
        if (channel->length != ENDLESS) {
            while (channel->note_end < channel->time && channel->data != NULL) {
                ChannelNextNote(channel, i);
            }
        }
        if (channel->data == NULL) {
            continue;
        }
        if (channel->volume_data != NULL) {
            ChannelReadVolume(channel);
        }
        if (channel->bend_data != NULL) {
            ChannelReadBend(channel);
        }
        if (channel->stopping != NOT_STOPPING) {
            channel->stopping--;
            if (channel->stopping == NOT_STOPPING) {
                channel->data = MusicCmdEnd(channel, NULL);
                if (channel->playing) {
                    channel->playing = 0;
                    SynthStopVoice(i);
                }
            }
        }
        if (channel->playing) {
            ChannelRunEnvelope(channel);
            ChannelRunVibrato(channel);
            ChannelRunWobble(channel);
            ChannelTellPitch(channel, i);
            ChannelTellVolume(channel, i);
        }
        channel->ticks = (channel->time - channel->note_start) >> 8;
        channel->ticks_f = (f32)channel->ticks;
    }
    music_update_count++;
    return MICROSECONDS / music_updates_a_second;
}

/*
 * @routine 8009E354 ChannelNextNote
 * WHAT IT DOES: Reads a channel's next note, with the commands before it, and
 *   starts it.
 * HOW: Commands are carried out until a byte below 0x80 comes, which is the
 *   note. After it its velocity and its length, where they are not set for all
 *   notes. Note 0 is a pause: the note before is let go. With a drum set the
 *   note stands for an entry of it, which brings wave, pan, envelope and the
 *   real note. A wave the bank does not have becomes wave 0. When the track has
 *   ended the voice is silenced.
 * Entry: the channel, its number. Exit: nothing.
 */
void ChannelNextNote(struct Channel *channel, s32 number) {
    const u8 *data;
    u8 value;
    s32 wave;

    data = channel->data;
    while (data != NULL && (value = *data) >= 0x80) {
        data = music_commands[value & 0x7F](channel, data + 1);
    }
    channel->data = data;
    if (data != NULL) {
        channel->last_note = channel->base_note;
        channel->note = *channel->data++;
        if (channel->has_velocity) {
            channel->velocity = velocity_curve[*channel->data++];
        } else {
            channel->velocity = velocity_curve[channel->default_velocity];
        }
        if (channel->fixed_length != 0) {
            channel->length_f = (f32)(channel->length = channel->fixed_length);
        }
        if (channel->ignore_fixed || channel->fixed_length == 0) {
            channel->ignore_fixed = 0;
            value = *channel->data++;
            if (value < 0x80) {
                channel->length_f = (f32)(channel->length = value);
            } else {
                channel->length = (value & 0x7F) << 8;
                channel->length_f = (f32)(channel->length += *channel->data++);
            }
        }
        channel->note_start = channel->note_end;
        channel->note_end += channel->length << 8;
        channel->ticks = 0;
        channel->ticks_f = 0;
        channel->wobble = 0;
        channel->wobble_wait = channel->wobble_off;
        if (channel->note != 0) {
            if (channel->drums != NULL) {
                channel->wave = channel->drums[channel->note - 12].wave;
                channel->pan = channel->drums[channel->note - 12].pan / 2;
                MusicCmdEnvelope(channel, &channel->song->envelopes[channel->drums[channel->note - 12].envelope * 7]);
                channel->note = channel->drums[channel->note - 12].note;
            }
            if (channel->wave >= wave_count) {
                wave = 0;
            } else {
                wave = channel->wave;
            }
            if (!channel->no_trigger) {
                if (channel->playing) {
                    SynthStopVoice(number);
                }
                channel->playing = 1;
                channel->old_volume = 0xFFFF;
                channel->old_pan = 0xFF;
                SynthStartVoice(number, &wave_bank->waves[wave]);
            }
            channel->key = music_wave_keys[wave] + channel->note - 5;
            if (!channel->no_envelope) {
                channel->envelope_phase = ENVELOPE_NONE;
                channel->envelope = channel->envelope_first;
                ChannelStartEnvelope(channel);
            }
            ChannelTellPitch(channel, number);
            ChannelTellVolume(channel, number);
            if (channel->reverb != channel->old_reverb) {
                channel->old_reverb = channel->reverb;
                SynthSetReverb(number, channel->reverb);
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
            SynthStopVoice(number);
        }
    }
}

/*
 * @routine 8009E76C ChannelTellVolume
 * WHAT IT DOES: Works out a channel's volume and pan and tells its voice.
 * HOW: The volume is the product of the channel's own, the envelope, the
 *   velocity, the one set from outside, that of all songs or all effects, and
 *   the fade when it is being stopped. The voice is told only what changed, and
 *   takes one update to get there.
 * Entry: the channel, its number. Exit: nothing.
 */
void ChannelTellVolume(struct Channel *channel, s32 number) {
    u32 volume;
    s32 pan;

    volume = channel->volume * channel->envelope * channel->velocity * channel->handle_volume;
    volume >>= 13;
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
        volume = channel->stopping * volume / channel->stop_time;
    }
    if (volume != channel->old_volume) {
        channel->old_volume = volume;
        SynthSetVolume(number, volume, MICROSECONDS / music_updates_a_second);
    }
    pan = channel->pan * channel->handle_pan;
    pan = (pan >> 7) & 0x7F;
    if (pan != channel->old_pan) {
        channel->old_pan = pan;
        SynthSetPan(number, pan);
    }
}

/*
 * @routine 8009E938 ChannelTellPitch
 * WHAT IT DOES: Works out a channel's pitch and tells its voice.
 * HOW: In semitones: the key, or where a slide from the last note has got to,
 *   then vibrato, transposing, detuning, wobble, what the wave is off by, the
 *   bend and what was set from outside. An octave doubles the speed the wave
 *   is played at; the same variable holds that speed from there on. More than
 *   twice the speed cannot be played: then the note is made silent. The voice
 *   is told only when the pitch changed.
 * Entry: the channel, its number. Exit: nothing.
 */
void ChannelTellPitch(struct Channel *channel, s32 number) {
    s32 key;
    f32 note;
    f32 slid;

    key = channel->key;
    if (key & 0x80) {
        note = (f32)-(0x100 - key);
    } else {
        note = (f32)key;
    }
    if (channel->slide != 0 && channel->slide >= channel->ticks) {
        slid = (note - channel->last_note) / (f32)channel->slide;
        slid *= channel->ticks_f;
        note = channel->last_note + slid;
    }
    channel->base_note = note;
    note += channel->vibrato + (f32)channel->transpose * (f32)(1 - channel->ignore_transpose) + channel->detune + (f32)channel->wobble;
    channel->ignore_transpose = 0;
    note += music_wave_detunes[channel->wave];
    note += ((f32)channel->bend_range / 64.0) * ((f32)channel->bend - 64.0);
    note += channel->pitch_offset;
    if (note != channel->old_frequency) {
        channel->old_frequency = note;
        note = MusicPowerOfTwo(note * 0.08333333333333333);
        if (note < 0.0f) {
            note = 0.0f;
        }
        if (note > 2.0) {
            note = 2.0f;
            channel->velocity = 0;
        }
        SynthSetPitch(number, note);
    }
}

/*
 * @routine 8009EB6C ChannelStartEnvelope
 * WHAT IT DOES: Starts a note's envelope and settles when the note is let go.
 * HOW: A number of ticks after its start, when that is set, or before its end;
 *   an endless note never.
 * Entry: the channel. Exit: nothing.
 */
void ChannelStartEnvelope(struct Channel *channel) {
    if (channel->length != ENDLESS) {
        if (channel->cutoff != 0) {
            channel->release_time = channel->note_start + (channel->cutoff << 8);
        } else {
            channel->release_time = channel->note_end - (channel->early_end << 8);
        }
    } else {
        channel->release_time = 0x7FFFFFFF;
    }
    channel->envelope = channel->envelope_first;
    channel->envelope_wait = channel->envelope_speed;
    channel->envelope_phase = ENVELOPE_ATTACK;
}

/*
 * @routine 8009EBDC ChannelRunEnvelope
 * WHAT IT DOES: Moves a channel's envelope on.
 * HOW: Once in envelope_speed updates. The attack goes in a straight line from
 *   the first level to the peak, the decay from there to the sustain level,
 *   where it stays; from the time the note is let go the release goes down to
 *   nothing from wherever it was.
 * Entry: the channel. Exit: nothing.
 */
void ChannelRunEnvelope(struct Channel *channel) {
    u32 step;
    f32 level;

    if (channel->envelope_phase == ENVELOPE_NONE) {
        return;
    }
    if (channel->time >= channel->release_time && channel->envelope_phase < ENVELOPE_RELEASE) {
        channel->envelope_phase = ENVELOPE_RELEASE;
        channel->envelope_wait = 1;
        channel->release_from = channel->envelope;
    }
    if (--channel->envelope_wait == 0) {
        channel->envelope_wait = channel->envelope_speed;
        switch (channel->envelope_phase) {
        case ENVELOPE_ATTACK:
            step = (channel->time - channel->note_start) >> 8;
            step /= channel->envelope_speed;
            if (step < channel->attack) {
                level = (f32)(channel->envelope_peak - channel->envelope_first);
                level *= channel->attack_step;
                level *= (f32)step;
                channel->envelope = (s32)((f32)channel->envelope_first + level);
            } else {
                channel->envelope_phase++;
                channel->envelope = channel->envelope_peak;
            }
            break;
        case ENVELOPE_DECAY:
            step = ((channel->time - channel->note_start) >> 8) - channel->attack;
            step /= channel->envelope_speed;
            if (step < channel->decay) {
                level = (f32)(channel->envelope_sustain - channel->envelope_peak);
                level *= channel->decay_step;
                level *= (f32)step;
                channel->envelope = (s32)((f32)channel->envelope_peak + level);
            } else {
                channel->envelope_phase++;
                channel->envelope = channel->envelope_sustain;
            }
            break;
        case ENVELOPE_SUSTAIN:
            break;
        case ENVELOPE_RELEASE:
            step = (channel->time - channel->release_time) >> 8;
            step /= channel->envelope_speed;
            if (step < channel->release) {
                level = (f32)channel->release_from * channel->release_step;
                level *= (f32)step;
                channel->envelope = (s32)((f32)channel->release_from - level);
            } else {
                channel->envelope_phase++;
                channel->envelope = 0;
            }
            break;
        }
    }
}

/*
 * @routine 8009EEE8 ChannelRunWobble
 * WHAT IT DOES: Moves a channel's wobble on: the pitch jumps off the note and
 *   back.
 * HOW: Two counts take turns. The count goes round from 0 to 255 while there is
 *   no wobble.
 * Entry: the channel. Exit: nothing; the wobble in semitones.
 */
void ChannelRunWobble(struct Channel *channel) {
    if (--channel->wobble_wait == 0) {
        if (channel->wobble_on != 0) {
            if (channel->wobble == 0) {
                channel->wobble = channel->wobble_amount;
                channel->wobble_wait = channel->wobble_on;
            } else {
                channel->wobble = 0;
                channel->wobble_wait = channel->wobble_off;
            }
        }
    }
}

/*
 * @routine 8009EF44 ChannelRunVibrato
 * WHAT IT DOES: Moves a channel's vibrato on.
 * HOW: A sine that goes round once in vibrato_speed ticks, from vibrato_delay
 *   ticks into the note.
 * Entry: the channel. Exit: nothing; the vibrato in semitones.
 */
void ChannelRunVibrato(struct Channel *channel) {
    s32 ticks;
    f32 wave;

    if (channel->vibrato_speed != 0) {
        ticks = channel->ticks - channel->vibrato_delay;
        if (ticks > 0) {
            wave = SineOf((f32)ticks / (f32)channel->vibrato_speed * 2 * 3.1415926) * channel->vibrato_depth;
            channel->vibrato = wave;
        }
    }
}

/*
 * @routine 8009EFF4 ChannelReadVolume
 * WHAT IT DOES: Reads a channel's volume stream up to now.
 * HOW: One step for each tick. A byte is a volume; with its top bit set it lasts
 *   longer than a tick, and one or two bytes more say how long.
 * Entry: the channel. Exit: nothing; its volume.
 */
void ChannelReadVolume(struct Channel *channel) {
    u8 value;

    while (channel->volume_time < channel->time) {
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
    }
}

/*
 * @routine 8009F0C4 ChannelReadBend
 * WHAT IT DOES: Reads a channel's pitch bend stream up to now.
 * HOW: As ChannelReadVolume reads the volume.
 * Entry: the channel. Exit: nothing; its bend.
 */
void ChannelReadBend(struct Channel *channel) {
    u8 value;

    while (channel->bend_time < channel->time) {
        channel->bend_time += 0x100;
        if (--channel->bend_length == 0) {
            value = *channel->bend_data++;
            if (value >= 0x80) {
                channel->bend = value & 0x7F;
                value = *channel->bend_data++;
                if (value >= 0x80) {
                    channel->bend_length = (value & 0x7F) << 8;
                    channel->bend_length += *channel->bend_data++ + 2;
                } else {
                    channel->bend_length = value + 2;
                }
            } else {
                channel->bend = value;
                channel->bend_length = 1;
            }
        }
    }
}

/*
 * @routine 8009F194 MusicPowerOfTwo
 * WHAT IT DOES: Two to a power.
 * HOW: The first seven terms of the series, for a negative power one over the
 *   result for the positive one.
 * Entry: the power. Exit: the result.
 */
f32 MusicPowerOfTwo(f32 power) {
    f32 square;
    f32 fourth;

    if (power == 0.0f) {
        return 1.0f;
    }
    if (power > 0.0f) {
        square = power * power;
        fourth = square * square;
        return 1.0 + power * 0.693147180559945 + square * 0.240226506959101 + square * power * 0.0555041086648216 + fourth * 0.00961812910762848 + fourth * power * 0.00133335581464284 + fourth * square * 0.000154035303933816;
    } else {
        power = -power;
        square = power * power;
        fourth = square * square;
        return 1.0 / (1.0 + power * 0.693147180559945 + square * 0.240226506959101 + square * power * 0.0555041086648216 + fourth * 0.00961812910762848 + fourth * power * 0.00133335581464284 + fourth * square * 0.000154035303933816);
    }
}

/*
 * @routine 8009F4C8 MusicRandom
 * WHAT IT DOES: A random number for the commands that want one.
 * HOW: The state is moved up eight bits, each new bit set when exactly the
 *   0x08000000 bit, or that and the 0x40000000 bit, was on. The state is signed,
 *   so half of the results are negative.
 * Entry: the range. Exit: a number between minus and plus half of it.
 */
s32 MusicRandom(s32 range) {
    s32 i;
    s32 bits;
    f32 part;

    for (i = 0; i < 8; i++) {
        bits = music_random_state & 0x48000000;
        music_random_state <<= 1;
        if (bits == 0x48000000 || bits == 0x08000000) {
            music_random_state |= 1;
        }
    }
    part = (f32)music_random_state / 65536.0f;
    part /= 65536.0f;
    return (f32)range * part;
}

/*
 * @routine 8009F604 ChannelReset
 * WHAT IT DOES: Puts a channel back to how a track finds it.
 * HOW: All zero, then what is not zero: 120 beats a minute, full volume, the
 *   middle. Only whether its voice sounds is kept, and the old values are ones
 *   that never come, so that the voice is told everything.
 * Entry: the channel. Exit: nothing.
 */
void ChannelReset(struct Channel *channel) {
    u8 playing;
    u16 tempo;

    playing = channel->playing;
    memset(channel, 0, sizeof(Channel));
    channel->old_volume = 0xFFFF;
    channel->old_reverb = 0xFF;
    channel->old_pan = 0xFF;
    channel->old_frequency = 99.9f;
    tempo = TEMPO_UNIT / music_updates_a_second;
    channel->song_tempo = tempo;
    channel->tempo = tempo;
    channel->length = 1;
    channel->has_velocity = 0;
    channel->default_velocity = 0x7F;
    channel->volume = 0x7F;
    channel->bend = 0x40;
    channel->bend_range = 2;
    channel->pan = 0x40;
    channel->volume_length = 1;
    channel->bend_length = 1;
    channel->stopping = NOT_STOPPING;
    channel->handle_volume = AS_WRITTEN;
    channel->handle_pan = AS_WRITTEN;
    channel->handle_tempo = AS_WRITTEN;
    channel->playing = playing;
    channel->effect = 0;
}

/*
 * @routine 8009F6F4 ChannelFindFree
 * WHAT IT DOES: Finds a free channel for a song's track.
 * HOW: The first one that has nothing to read.
 * Entry: nothing. Exit: the channel's number, -1 when there is none.
 */
s32 ChannelFindFree(void) {
    s32 i;
    Channel *channel;

    for (i = 0, channel = music_channels; i < channel_count; i++, channel++) {
        if (channel->data == NULL) {
            return i;
        }
    }
    return -1;
}

/*
 * @routine 8009F780 ChannelStartEffect
 * WHAT IT DOES: Puts a sound effect on a channel.
 * HOW: The channel is put back to the start and gets a new handle. A number the
 *   table has not finds nothing to play.
 * Entry: the channel; the effect's number; volume and pan, 0x80 as written; the
 *   priority. Exit: the handle.
 */
s32 ChannelStartEffect(struct Channel *channel, s32 number, s32 volume, s32 pan, s32 priority) {
    ChannelReset(channel);
    channel->effect = number;
    channel->handle_volume = volume;
    channel->handle_pan = pan;
    channel->handle = music_next_handle;
    music_next_handle++;
    channel->priority = priority;
    channel->data = channel->data_start = number < effect_count ? effect_tracks[number] : NULL;
    return channel->handle;
}
