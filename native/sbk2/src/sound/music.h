/* music.h: what the files of the sound share: the music player's channels and its
 * settings. The player is run by the synthesizer in the mixer's thread; whoever else
 * calls it holds MachineSoundLock. */
#ifndef MUSIC_H
#define MUSIC_H
#include "sbk2.h"
#include "sound.h"
#include "sound_data.h"

#define CHANNELS 24             /* the player's, each with one voice of the synthesizer */
#define KIND_EFFECTS 1
#define KIND_SONGS 2
#define FULL_VOLUME 0x7FFF
#define AS_WRITTEN 0x80         /* volume, pan or tempo as the track has it */
#define UPDATES 60              /* the player's a second: the television's fields */
#define TEMPO_UNIT 0x6000       /* 96 ticks a second in 256ths, at 120 beats a minute */

enum {
    CHANNEL_HELD = 1,           /* it stands still */
    CHANNEL_LET_GO = 2          /* a held one goes on at the next update */
};

/* One channel of the player: a song's track or a sound effect. Times are in
 * 256ths of a tick. */
typedef struct Channel {
    u32 flags;                  /* CHANNEL_ above */
    const u8 *data;             /* the next byte to play, NULL: the channel is free */
    const Wave *wave_to_start;  /* what the voice is to start in this update */
    u32 time;
    s32 stopping;               /* updates until it is silent, -1: goes on */
    u32 volume_time;
    u32 bend_time;
    s32 stop_time;              /* what stopping started from */
    f32 vibrato_depth;
    f32 bend_pitch;             /* the bend in semitones */
    f32 old_frequency;          /* what the voice was last told */
    f32 note_pitch;             /* the note against the wave's own */
    f32 pitch_offset;           /* the detune and what is set from outside, by handle */
    const u8 *bend_data;
    const u8 *volume_data;
    u32 note_end;
    u32 note_start;
    s32 handle;
    s32 priority;
    f32 last_note;              /* where a slide starts */
    f32 slid_note;              /* where a slide is now */
    u32 release_time;
    f32 attack_step;            /* what the envelope moves in a tick, in each part */
    f32 decay_step;
    f32 release_step;
    s32 envelope_scale;         /* 1024ths of a tick for an envelope's step */
    f32 vibrato;
    f32 bend_scale;
    f32 bend;                   /* 0: none */
    const SongFile *song;
    const WaveBankFile *bank;
    const u8 *data_start;
    const Drum *drums;          /* NULL: notes are notes */
    const u8 *bend_start;
    const u8 *volume_start;
    f32 detune;
    u32 sweep_time;
    s16 handle_tempo;           /* set from outside, 0x80: as written */
    u16 length;
    u16 tempo;
    s16 handle_volume;
    u16 old_volume;
    u16 volume_length;
    u16 bend_length;
    u16 effect;                 /* the sound effect's number, 0: a song */
    u16 song_tempo;             /* before handle_tempo */
    u16 ticks;                  /* since the note started */
    u16 fixed_length;
    u16 wave;
    s16 handle_pan;
    u16 cutoff;                 /* a note is let go this long after it starts */
    u16 early_end;              /* or this long before it ends */
    u8 vibrato_delay;
    u8 ignore_fixed;            /* for one note */
    u8 slide;                   /* ticks a slide takes */
    u8 transpose;               /* added to a note, a byte that wraps */
    u8 ignore_transpose;        /* for one note */
    u8 velocity;
    u8 volume;
    u8 pan;
    u8 old_pan;
    u8 envelope_speed;
    u8 envelope_first;
    u8 envelope_peak;
    u8 envelope_sustain;
    u8 envelope_phase;
    u8 envelope;                /* where it is now */
    u8 envelope_wait;
    u8 attack;
    u8 decay;
    u8 release;
    u8 playing;                 /* the voice sounds */
    u8 reverb;
    u8 reverb_base;             /* added to it, set from outside */
    u8 old_reverb;
    u8 release_from;
    u8 wobble_on;
    u8 wobble_off;
    u8 wobble_wait;
    s8 wobble;
    u8 has_velocity;            /* 1: each note brings its own */
    u8 default_velocity;
    u8 sweep_speed;             /* 0: the pan stands still */
    u8 vibrato_speed;
    u8 no_envelope;             /* 1: a new note goes on with the envelope */
    u8 no_trigger;              /* 1: a new note does not start the wave again */
    u8 wobble_amount;
    u8 sweep_fraction;
    u8 sweep_direction;
    u8 loop_depth;
    f32 vibrato_step;           /* a full turn over the speed */
    const u8 *loop_data[4];
    const u8 *loop_volume_data[4];
    const u8 *loop_bend_data[4];
    u16 loop_volume_length[4];
    u16 loop_bend_length[4];
    u8 loop_count[4];
    u8 loop_volume[4];
    u8 loop_bend[4];
} Channel;

/* What the player is told when it starts. */
typedef struct PlayerSetup {
    const WaveBankFile *bank;   /* the sound effects' waves */
    u8 *const *effects;         /* the sound effects' tracks */
    const s32 *effect_priorities;
} PlayerSetup;

extern Channel player_channels[CHANNELS];
extern s32 reverb_songs_allowed;    /* 1: songs may change the reverb */

#endif
