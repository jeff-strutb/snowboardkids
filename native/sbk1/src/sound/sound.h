/* sound.h: what the files of the sound share: the music player's channels and
 * settings, and the game's own list of sounds that play. */
#ifndef SOUND_H
#define SOUND_H
#include "sbk.h"
#include "sound_data.h"

#define CHANNELS 24             /* the player's, each with one voice of the synthesizer */
#define KIND_EFFECTS 1
#define KIND_SONGS 2
#define FULL_VOLUME 0x7FFF

/* One channel of the player: a song's track or a sound effect. Times are in
 * 256ths of a tick. */
typedef struct Channel {
    u32 time;
    u32 volume_time;
    u32 bend_time;
    u32 note_end;
    u32 note_start;
    s32 handle;
    s32 stopping;                 /* updates until it is silent, -1: goes on */
    s32 stop_time;                /* what stopping started from */
    s32 priority;
    f32 old_frequency;            /* what the voice was last told */
    f32 length_f;
    f32 detune;
    f32 attack_step;              /* one over each part's length */
    f32 decay_step;
    f32 release_step;
    f32 last_note;                /* where a slide starts */
    f32 ticks_f;                  /* ticks, as a float */
    f32 vibrato_depth;
    f32 vibrato;
    f32 base_note;
    f32 pitch_offset;             /* set from outside, by handle */
    const Song *song;
    const u8 *data;               /* the next byte to play, NULL: the channel is free */
    const u8 *data_start;
    const u8 *volume_data;
    const u8 *volume_start;
    const u8 *bend_data;
    const u8 *bend_start;
    const Drum *drums;            /* NULL: notes are notes */
    const u8 *loop_data[5];
    const u8 *loop_volume_data[5];
    const u8 *loop_bend_data[5];
    s16 handle_volume;            /* set from outside, 0x80: as written */
    s16 handle_pan;
    s16 handle_tempo;
    u16 old_volume;
    u16 tempo;
    u16 song_tempo;               /* before handle_tempo */
    u16 length;
    u16 effect;                   /* the sound effect's number, 0: a song */
    u16 fixed_length;
    u16 cutoff;                   /* a note is let go this long after it starts */
    u16 early_end;                /* or this long before it ends */
    u16 ticks;                    /* since the note started */
    u16 volume_length;
    u16 bend_length;
    u16 wave;
    u16 loop_volume_length[5];
    u16 loop_bend_length[5];
    u8 old_reverb;
    u8 old_pan;
    u8 playing;                   /* the voice sounds */
    u8 no_trigger;                /* 1: a new note does not start the wave again */
    u8 ignore_fixed;              /* for one note */
    u8 ignore_transpose;          /* for one note */
    u8 no_envelope;               /* 1: a new note goes on with the envelope */
    u8 vibrato_speed;
    u8 slide;                     /* ticks a slide takes */
    u8 wobble_on;
    u8 loop_depth;
    u8 has_velocity;              /* 1: each note brings its own */
    u8 default_velocity;
    u8 volume;
    u8 bend;                      /* 0x40: none */
    u8 bend_range;
    u8 pan;
    u8 reverb;
    u8 envelope_speed;
    u8 envelope_first;
    u8 envelope_peak;
    u8 envelope_sustain;
    u8 envelope_phase;
    u8 envelope;                  /* where it is now */
    u8 envelope_wait;
    u8 attack;
    u8 decay;
    u8 release;
    u8 note;
    u8 key;
    u32 release_time;
    u8 release_from;
    u8 vibrato_delay;
    u8 wobble_off;
    u8 wobble_wait;
    u8 velocity;
    u8 loop_count[5];
    u8 loop_volume[5];
    u8 loop_bend[5];
    s8 transpose;
    s8 wobble_amount;
    s8 wobble;
} Channel;

/* What the player is told when it starts. */
typedef struct PlayerSetup {
    const WaveBankFile *bank;
    const u8 *wave_keys;          /* the key each wave was recorded at */
    const f32 *wave_detunes;      /* what each wave's pitch is off by */
    u8 *const *effects;           /* the sound effects' tracks */
    const s32 *effect_priorities;
    s32 effect_count;
} PlayerSetup;

/* A sound of the game's queue that is playing. The list is kept by priority, high
 * first. */
typedef struct Voice {
    struct Voice *prev;
    struct Voice *next;
    s32 handle;
    u16 priority;
    u8 playing;
    s8 spare;                     /* from the queue; never read */
} Voice;

extern s32 channel_count;                   /* how many channels there are */
extern Channel *music_channels;             /* the channels */
extern s32 music_updates_a_second;          /* updates a second: the television's fields */

#endif
