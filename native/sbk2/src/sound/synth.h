/* synth.h: what the synthesizer and its echo share. */
#ifndef SYNTH_H
#define SYNTH_H
#include "music.h"

#define BLOCK 160               /* samples made at once; the echo reads its line by blocks */
#define TAPS 4                  /* samples the filter takes for one */
#define UNITY 32768.0f

/* What the voices add up to: left and right, as they are and for the echo. */
typedef struct Mix {
    f32 dry[2][BLOCK];
    f32 wet[2][BLOCK];
} Mix;

/* Plays samples at another speed. */
typedef struct Resampler {
    s32 fraction;               /* in 65536ths, how far past the second of the last four */
    f32 last[TAPS];             /* the samples taken last */
} Resampler;

#endif
