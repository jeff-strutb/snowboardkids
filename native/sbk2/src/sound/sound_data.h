/* sound_data.h: the sound's files as the build makes them (convert/sounds.c): the banks
 * of waves, the synthesizer's tables, and the songs. */
#ifndef SOUND_DATA_H
#define SOUND_DATA_H
#include "types.h"

/* Samples a second. The game asks for 22050; the console's audio clock, 48681812 a
 * second, is divided by a whole number, which gives this. */
#define SOUND_RATE 22047

/* A sampled sound, unpacked. One that loops goes back from loop_end to loop_start,
 * loop_count times, -1 for ever. */
typedef struct Wave {
    const s16 *samples;
    s32 length;
    s32 loop_start;
    s32 loop_end;           /* the first sample that is not played */
    s32 loop_count;         /* 0: it plays once, to its end */
    f32 pitch;              /* semitones added to a note for it */
} Wave;

/* A tap of an echo: it reads the line at two places, in and out samples back. */
typedef struct EchoTap {
    s32 in;
    s32 out;
    f32 back;               /* what the output's end adds to the input's */
    f32 forward;            /* what the input's end adds to the output's */
    f32 gain;               /* what is heard of it */
    f32 chorus_step;        /* how far the output's end sways in a sample, 0: it stands still */
    f32 chorus_depth;       /* samples it sways at most, to both sides */
    f32 low_pass;           /* how much of the last sample stays, 0: no filter */
} EchoTap;

#define ECHOES 6
#define ECHO_TAPS 4         /* the most one has */
#define ECHO_ROOM 8000      /* the longest line, in samples */

typedef struct Echo {
    s32 tap_count;
    s32 length;             /* the line's */
    EchoTap taps[ECHO_TAPS];
} Echo;

/* The synthesizer library's own tables, the signal processor's, and the game's echoes. */
typedef struct SynthTables {
    s16 equal_power[128];   /* a quarter of a cosine, 0x7FFF is one */
    f64 log2_steps[8];      /* the base 2 logarithm in the middle of each 16th from a half to one */
    f32 filter[64][4];      /* four samples' shares in one that lies between the second and third */
    Echo echoes[ECHOES];
} SynthTables;

/* A bank of waves. */
typedef struct WaveBankFile {
    s32 wave_count;
    const Wave *waves;
    const SynthTables *tables;  /* only the sound effects' bank has them */
} WaveBankFile;

/* A drum set's entry: one for each note. */
typedef struct Drum {
    u8 wave;
    u8 envelope;
    u8 pan;
    u8 note;
} Drum; /* 4 */

/* A song: for each of its tracks three streams of bytes, the notes, the volume and the
 * pitch bend. Numbers of two bytes in them come high byte first. NULL: no such track. */
typedef struct SongFile {
    s32 count;
    const u8 *const *tracks;
    const u8 *const *volumes;
    const u8 *const *bends;
    const u8 *envelopes;            /* 7 bytes each */
    const Drum *const *drum_sets;   /* NULL: none, as all of the game's songs have it */
} SongFile;

#endif
