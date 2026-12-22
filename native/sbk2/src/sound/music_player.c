/* The music player: songs and sound effects. Each has some channels, a channel
 * reads a track of notes and commands (music_commands.c) and two smaller
 * streams, volume and pitch bend, and drives one voice of the synthesizer. The
 * game only starts, stops and sets things here; the synthesizer calls the
 * update, 60 times in a second of the sound it makes. */
#include <math.h>
#include "music.h"

#define MICROSECONDS 1000000
#define PERIOD (MICROSECONDS / UPDATES) /* microseconds from one update to the next */
#define ENDLESS 0x7FFF          /* the length of a note that is never let go */
#define NOT_STOPPING (-1)
#define TABLE_PRIORITY (-1)
#define PAUSE 0x60              /* the note that is none */
#define SIGNED(byte) (((byte) & 0x80) ? (byte) - 0x100 : (byte))

enum { ENVELOPE_NONE, ENVELOPE_ATTACK, ENVELOPE_DECAY, ENVELOPE_SUSTAIN, ENVELOPE_RELEASE };

extern const u8 *(*track_commands[43])(struct Channel *channel, const u8 *data); /* the commands, 0x80 and up */

Channel player_channels[CHANNELS];
s32 reverb_songs_allowed;
static u8 *const *effect_tracks;            /* the sound effects' tracks */
static const s32 *effect_priority_table;    /* their priorities */
static u16 effects_volume;                  /* the volume of all sound effects */
static u16 songs_volume;                    /* the volume of all songs */
static s32 sound_next_handle;               /* the next handle to give out */
static s32 player_random_state;             /* the random numbers' state */
static const WaveBankFile *bank_now;        /* the bank new channels get */
static const WaveBankFile *bank_usual;      /* the one it goes back to */
static s32 reverb_kind;                     /* the kind of reverb the game asked for */

/*
 * @routine 80072030 PlayerStart
 * WHAT IT DOES: Starts the music player: channels, voices and waves.
 * HOW: Everything is empty, all volumes are full. The synthesizer is given the
 *   tables that come with the bank and calls PlayerUpdate from then on.
 * Entry: the settings. Exit: nothing.
 */
void PlayerStart(const struct PlayerSetup *setup) {
    s32 i;

    effect_tracks = setup->effects;
    effect_priority_table = setup->effect_priorities;
    bank_usual = bank_now = setup->bank;
    reverb_kind = 2;
    reverb_songs_allowed = 0;
    PlayerVolumeSet(KIND_EFFECTS | KIND_SONGS, FULL_VOLUME);
    sound_next_handle = 1;
    player_random_state = 0x12345678;
    for (i = 0; i < CHANNELS; i++) {
        player_channels[i].playing = 0;
        ChannelReset(&player_channels[i]);
    }
    SynthesizerStart(setup->bank->tables, reverb_kind);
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
 * HOW: Each of its tracks gets a channel, all under one handle and held, and
 *   they are let go together. A channel can be taken from another sound
 *   (ChannelFind), so this always starts.
 * Entry: the song. Exit: its handle.
 */
s32 PlayerSongStart(const struct SongFile *song) {
    s32 i;
    s32 handle;
    Channel *channel;

    handle = sound_next_handle++;
    for (i = 0; i < song->count; i++) {
        if (song->tracks[i] != NULL) {
            channel = &player_channels[ChannelFind(song, i)];
            ChannelReset(channel);
            channel->flags = CHANNEL_HELD;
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
    for (i = 0, channel = player_channels; i < CHANNELS; i++, channel++) {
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
        for (i = 0, channel = player_channels; i < CHANNELS; i++, channel++) {
            if (channel->effect == number) {
                return ChannelStartEffect(channel, number, volume, pan, priority);
            }
        }
    }
    lowest = priority + 1;
    for (i = 0, channel = player_channels; i < CHANNELS; i++, channel++) {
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
        for (i = 0, channel = player_channels; i < CHANNELS; i++, channel++) {
            if (channel->handle == handle) {
                return ChannelStartEffect(channel, number, volume, pan, priority);
            }
        }
    }
    lowest = priority + 1;
    for (i = 0, channel = player_channels; i < CHANNELS; i++, channel++) {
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
    for (i = 0, channel = player_channels; i < CHANNELS; i++, channel++) {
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

    for (i = 0, channel = player_channels, count = 0; i < CHANNELS; i++, channel++) {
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
    for (i = 0, channel = player_channels, count = 0; i < CHANNELS; i++, channel++) {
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
    for (i = 0, channel = player_channels; i < CHANNELS; i++, channel++) {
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
    for (i = 0, channel = player_channels, count = 0; i < CHANNELS; i++, channel++) {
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
    for (i = 0, channel = player_channels, count = 0; i < CHANNELS; i++, channel++) {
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
    for (i = 0, channel = player_channels, count = 0; i < CHANNELS; i++, channel++) {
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
    for (i = 0, channel = player_channels, count = 0; i < CHANNELS; i++, channel++) {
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
    for (i = 0, channel = player_channels, count = 0; i < CHANNELS; i++, channel++) {
        if (channel->handle == handle) {
            channel->reverb_base = reverb;
            channel->old_reverb = 0xFF;
            count++;
        }
    }
    return count;
}

/*
 * @routine 80072CDC SongPlayFromBank
 * WHAT IT DOES: Starts a song with the waves of a given bank.
 * HOW: The bank is the current one for the length of the call.
 * Entry: the bank, NULL for the usual one; the song. Exit: the song's handle.
 */
s32 SongPlayFromBank(const struct WaveBankFile *bank, const struct SongFile *song) {
    s32 handle;

    if (bank != NULL) {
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
s32 EffectPlayFromBank(const struct WaveBankFile *bank, s32 number) {
    s32 handle;

    if (bank != NULL) {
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
s32 EffectPlayFromBankWith(const struct WaveBankFile *bank, s32 number, s32 volume, s32 pan, s32 restart, s32 priority) {
    s32 handle;

    if (bank != NULL) {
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
const struct WaveBankFile *SoundBank(s32 handle) {
    s32 i;
    Channel *channel;

    if (handle == 0) {
        return NULL;
    }
    for (i = 0, channel = player_channels; i < CHANNELS; i++, channel++) {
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
 * HOW: Marks its channels.
 * Entry: the handle. Exit: 1.
 */
s32 SoundHold(s32 handle) {
    SoundFlagsSet(handle, 0, CHANNEL_HELD);
    return 1;
}

/*
 * @routine 80072E3C SoundRelease
 * WHAT IT DOES: Lets a held sound or song go.
 * HOW: From the next update on, so that all its channels start in the same one.
 *   Until then they count as held.
 * Entry: the handle. Exit: 1.
 */
s32 SoundRelease(s32 handle) {
    SoundFlagsSet(handle, ~0, CHANNEL_LET_GO);
    return 1;
}

/*
 * @routine 80072E64 ReverbKindSet
 * WHAT IT DOES: Chooses the kind of reverb.
 * HOW: Remembered, and the synthesizer's echo is changed.
 * Entry: the kind. Exit: 1.
 */
s32 ReverbKindSet(s32 type) {
    reverb_kind = type;
    EchoChange(type);
    return 1;
}

/*
 * @routine 80072E94 ReverbAllowSongs
 * WHAT IT DOES: Lets songs change the reverb, or not. Nothing is known to
 *   reach it.
 * HOW: When they no longer may, the kind the game asked for last is set
 *   first.
 * Entry: 1: they may, 0: they may not. Exit: 1.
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
 * @routine 800730EC PlayerUpdate
 * WHAT IT DOES: One update of the player: moves every channel on.
 * HOW: For each channel that is not held: starts the wave the last update left
 *   to be started, reads the notes that have come due, then the volume and
 *   bend streams. A channel that is being stopped counts down, and at the end
 *   is freed and its voice silenced. While a voice sounds, its envelope,
 *   sweep, vibrato, wobble, pitch and volume are worked out.
 * Entry: nothing. Exit: the microseconds until the next update.
 */
s32 PlayerUpdate(void) {
    s32 i;
    Channel *channel;
    f32 pitch;

    for (i = 0, channel = player_channels; i < CHANNELS; i++, channel++) {
        if (channel->flags & CHANNEL_LET_GO) {
            channel->flags = 0;
        }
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
                    SynthStopVoice(i);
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
    return PERIOD;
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
void ChannelReadNote(struct Channel *channel, s32 number) {
    const u8 *data;
    u8 value;
    u8 reverb;
    s32 note;
    s32 wave;
    const WaveBankFile *bank;

    data = channel->data;
    while (data != NULL && (value = *data) >= 0x80) {
        data = track_commands[value & 0x7F](channel, data + 1);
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
                channel->wave_to_start = &bank->waves[wave];
                if (channel->playing && channel->old_volume != 0) {
                    channel->old_volume = 0;
                    SynthSetVolume(number, 0, PERIOD);
                } else {
                    ChannelStartWave(channel, number);
                }
            }
            channel->note_pitch = (f32)note + bank->waves[wave].pitch;
            value = channel->transpose * (1 - channel->ignore_transpose);
            channel->note_pitch += (f32)SIGNED(value);
            reverb = channel->reverb;
            if (reverb != channel->old_reverb) {
                channel->old_reverb = reverb;
                SynthSetReverb(number, channel->reverb_base + (((AS_WRITTEN - channel->reverb_base) * reverb) >> 7));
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
            SynthSetVolume(number, 0, PERIOD);
            SynthStopVoice(number);
        }
    }
}

/*
 * @routine 80073738 ChannelStartWave
 * WHAT IT DOES: Starts the wave a channel's note asked for.
 * HOW: The voice is stopped first when it sounds.
 * Entry: the channel, its number. Exit: nothing.
 */
void ChannelStartWave(struct Channel *channel, s32 number) {
    if (channel->playing) {
        SynthStopVoice(number);
    }
    channel->playing = 1;
    SynthStartVoice(number, channel->wave_to_start);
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
void ChannelTellVolume(struct Channel *channel, s32 number) {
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
        SynthSetVolume(number, volume, PERIOD);
    }
    if (channel->pan != channel->old_pan) {
        volume = ((channel->pan * channel->handle_pan) >> 7) & 0x7F;
        channel->old_pan = volume;
        pan = volume;
        SynthSetPan(number, pan);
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
void ChannelTellPitch(struct Channel *channel, s32 number, f32 pitch) {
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
        SynthSetPitch(number, note);
    }
}

/*
 * @routine 80073A3C ChannelStartEnvelope
 * WHAT IT DOES: Starts a note's envelope and settles when the note is let go.
 * HOW: A number of ticks after its start, when that is set, or before its
 *   end; an endless note never.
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
void ChannelMoveEnvelope(struct Channel *channel) {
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
void ChannelStartSweep(struct Channel *channel) {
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
void ChannelMoveSweep(struct Channel *channel) {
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
f32 ChannelMoveWobble(struct Channel *channel) {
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
f32 ChannelMoveVibrato(struct Channel *channel) {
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
void ChannelReadVolume(struct Channel *channel) {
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
void ChannelReadBend(struct Channel *channel) {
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
void ChannelReset(struct Channel *channel) {
    u8 playing;
    u16 tempo;

    playing = channel->playing;
    memset(channel, 0, sizeof(*channel));
    channel->old_reverb = 0xFF;
    channel->old_pan = 0xFF;
    channel->old_frequency = 99.9f;
    tempo = TEMPO_UNIT / UPDATES;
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
s32 ChannelFind(const struct SongFile *song, s32 track) {
    s32 i;
    s32 lowest;
    s32 best;
    Channel *channel;

    for (i = 0, channel = player_channels; i < CHANNELS; i++, channel++) {
        if (channel->data == NULL) {
            return i;
        }
    }
    channel = player_channels;
    lowest = 0x7FFFFFFF;
    best = -1;
    for (i = 0; i < CHANNELS; i++, channel++) {
        if (channel->effect != 0 && channel->priority <= lowest) {
            lowest = channel->priority;
            best = i;
        }
    }
    if (best != -1) {
        return best;
    }
    for (i = 0, channel = player_channels; i < CHANNELS; i++) {
        if (channel->effect == 0 && channel->song != song) {
            return i;
        }
    }
    for (i = 0, channel = player_channels; i < CHANNELS; i++, channel++) {
        if (channel->song == song && song->tracks[track] == channel->data_start) {
            return i;
        }
    }
    return track % CHANNELS;
}

/*
 * @routine 80074704 ChannelStartEffect
 * WHAT IT DOES: Puts a sound effect on a channel.
 * HOW: The channel is put back to the start and gets a new handle.
 * Entry: the channel; the effect's number; volume and pan, 0x80 as written;
 *   the priority. Exit: the handle.
 */
s32 ChannelStartEffect(struct Channel *channel, s32 number, s32 volume, s32 pan, s32 priority) {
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

    for (i = 0, channel = player_channels; i < CHANNELS; i++, channel++) {
        if (channel->handle == handle) {
            channel->flags = (channel->flags & mask) | bits;
        }
    }
}
