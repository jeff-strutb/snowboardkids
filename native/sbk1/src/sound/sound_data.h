/* sound_data.h: the sound's files as the build makes them (convert/sounds.c):
 * the bank of waves with what the synthesizer needs besides, and the songs. */
#ifndef SOUND_DATA_H
#define SOUND_DATA_H
#include "types.h"

/* Samples a second. The game asks for 22050; the console's audio clock, 48681812 a
 * second, is divided by a whole number, which gives this. */
#define SOUND_RATE 22047

/* A sampled sound, unpacked. A one that loops goes back from loop_end to loop_start,
 * loop_count times, -1 for ever. */
typedef struct Wave {
    const s16 *samples;
    s32 length;
    s32 loop_start;
    s32 loop_end;           /* the first sample that is not played */
    s32 loop_count;         /* 0: it plays once, to its end */
} Wave;

/* One section of the reverb: it reads its line input and output samples back. */
typedef struct ReverbSection {
    s32 input;
    s32 output;
    f32 feedback;           /* what the output's end adds to the input's */
    f32 feed_forward;       /* what the input's end adds to the output's */
    f32 gain;               /* what is heard of it */
    f32 low_pass;           /* how much of the last sample stays, 0: no filter */
} ReverbSection;

#define REVERB_SECTIONS 8
#define REVERB_ROOM 0x4000  /* the longest line there is room for */

/* The synthesizer library's own tables, and the signal processor's. */
typedef struct SynthTables {
    s16 equal_power[128];   /* a quarter of a cosine, 0x7FFF is one */
    f64 log2_steps[8];      /* the base 2 logarithm in the middle of each 16th from a half to one */
    f32 filter[64][4];      /* four samples' shares in one that lies between the second and third */
    s32 reverb_length;      /* the line's, in samples */
    s32 reverb_sections;
    ReverbSection reverb[REVERB_SECTIONS];
} SynthTables;

/* FILE_WAVE_BANK */
typedef struct WaveBankFile {
    s32 wave_count;
    const Wave *waves;
    SynthTables tables;
} WaveBankFile;

/* A drum set's entry: one for each note. */
typedef struct Drum {
    u8 wave;
    u8 envelope;
    u8 pan;
    u8 note;
} Drum; /* 4 */

/* FILE_SONG_0 and on. A song: for each of its tracks three streams of bytes, the
 * notes, the volume and the pitch bend. Numbers of two bytes in them come high byte
 * first. NULL: no such track. */
typedef struct Song {
    s32 count;
    const u8 *const *tracks;
    const u8 *const *volumes;
    const u8 *const *bends;
    const u8 *envelopes;            /* 7 bytes each */
    const Drum *const *drum_sets;
} Song;

#endif
