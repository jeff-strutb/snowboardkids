/* The echo behind the sounds. Nintendo's library builds one echo for good;
 * here the memory is taken once, large enough for any of the game's echoes, and
 * the values of another one can be put in at any time. */
#include "sbk2.h"

enum { SET_SOURCE = 1, ADD_SOURCE = 2 };
enum { FILTER_ECHO = 5, ECHO_CHOSEN = 6 };

typedef struct Filter {
    /* 0x00 */ struct Filter *source;
    /* 0x04 */ void *run;
    /* 0x08 */ void *set;
    /* 0x0C */ s16 in;
    /* 0x0E */ s16 out;
    /* 0x10 */ s32 kind;
} Filter; /* 0x14 */

typedef struct Lowpass {
    /* 0x00 */ s16 strength;
    /* 0x02 */ s16 values[0x13];
    /* 0x28 */ void *state;
    /* 0x2C */ s32 first;
} Lowpass; /* 0x30 */

typedef struct Resampler {
    /* 0x00 */ Filter filter;
    /* 0x14 */ void *state;
    /* 0x18 */ f32 ratio;
    /* 0x1C */ s32 upward;
    /* 0x20 */ f32 delta;
    /* 0x24 */ s32 first;
    /* 0x28 */ void *changes;
    /* 0x2C */ void *last_change;
    /* 0x30 */ s32 moves;
} Resampler; /* 0x34 */

/* one of the echo's taps on its delay line */
typedef struct Tap {
    /* 0x00 */ u32 in;
    /* 0x04 */ u32 out;
    /* 0x08 */ s16 forward;
    /* 0x0A */ s16 back;
    /* 0x0C */ s16 gain;
    /* 0x10 */ f32 chorus_step;
    /* 0x14 */ f32 chorus_at;
    /* 0x18 */ s32 chorus_last;
    /* 0x1C */ f32 chorus_depth;
    /* 0x20 */ Lowpass *lowpass;
    /* 0x24 */ Resampler *resampler;
} Tap; /* 0x28 */

typedef struct Echo {
    /* 0x00 */ Filter filter;
    /* 0x14 */ s16 *line;
    /* 0x18 */ s16 *at;
    /* 0x1C */ u32 length;
    /* 0x20 */ Tap *taps;
    /* 0x24 */ u8 tap_count;
    /* 0x28 */ void *set;
} Echo; /* 0x2C */

typedef struct EchoBus {
    /* 0x00 */ Filter filter;
    /* 0x14 */ s32 source_count;
    /* 0x18 */ s32 max_sources;
    /* 0x1C */ Filter **sources;
    /* 0x20 */ Echo echo[1];
} EchoBus; /* 0x4C */

typedef struct Synth {
    /* 0x00 */ s32 pad00[0xC];
    /* 0x30 */ Filter *main_bus;
    /* 0x34 */ EchoBus *echo_bus;
    /* 0x38 */ s32 pad38[3];
    /* 0x44 */ s32 rate;
} Synth;

typedef struct SynthConfig {
    /* 0x00 */ s32 pad00[7];
    /* 0x1C */ u8 effect;
    /* 0x20 */ s32 *effect_values;
} SynthConfig;

/* whose echo it is */
typedef struct EchoOwner { Synth *synth; } EchoOwner;

/* what every echo is built in */
typedef struct EchoMemory {
    /* 0x0 */ Tap *taps;
    /* 0x4 */ s16 *line;
} EchoMemory;

/* the one resampler and the one lowpass an echo may use, with their states */
typedef struct TapParts {
    /* 0x0 */ Resampler *resampler;
    /* 0x4 */ void *resampler_state;
    /* 0x8 */ Lowpass *lowpass;
    /* 0xC */ void *lowpass_state;
} TapParts;

extern EchoOwner echo_owner;
extern EchoMemory echo_memory;
extern TapParts echo_parts;
extern s32 echo_first[]; /* an echo's values: how many taps, how long the line, then eight for each tap */
extern s32 echo_count;
extern s32 *echo_table[];

void EchoBuild(Echo *echo, SynthConfig *config, void *heap);
void EchoSetValues(s32 *values);
s32 EchoMostTaps(void);
s32 EchoLongestLine(void);
void init_lpfilter(Lowpass *lowpass);
void alFilterNew(Filter *filter, void *run, void *set, s32 kind);
s32 alMainBusParam(Filter *bus, s32 what, void *value);
void alFxPull();
s32 alFxParam(void *echo, s32 what, void *value);
void alFxParamHdl();
void *alHeapDBAlloc(void *file, s32 line, void *heap, s32 count, s32 size);

/*
 * @routine 80074B1C EchoConnect
 * WHAT IT DOES: Puts the echo between the echo bus and the main bus.
 * HOW: Builds it in the bus's own record and connects both sides. Notes the synthesizer for later changes of the echo.
 * Entry: the synthesizer, which bus, what was asked of it, the audio heap. Exit: the echo.
 */
void *EchoConnect(Synth *synth, s16 bus, SynthConfig *config, void *heap) {
    echo_owner.synth = synth;
    EchoBuild(&synth->echo_bus[bus].echo[0], config, heap);
    alFxParam(&synth->echo_bus[bus].echo[0], SET_SOURCE, &synth->echo_bus[bus]);
    alMainBusParam(synth->main_bus, ADD_SOURCE, &synth->echo_bus[bus].echo[0]);
    return &synth->echo_bus[bus].echo[0];
}

/*
 * @routine 80074BB8 EchoBuild
 * WHAT IT DOES: Builds the echo.
 * HOW: Takes taps and a delay line for the largest of the game's echoes, and one resampler and one lowpass with their states. Then puts the
 *   asked echo's values in.
 * Entry: the echo, what was asked of the synthesizer, the audio heap. Exit: nothing.
 */
void EchoBuild(Echo *echo, SynthConfig *config, void *heap) {
    alFilterNew(&echo->filter, NULL, alFxParam, FILTER_ECHO);
    echo->filter.run = alFxPull;
    echo->set = alFxParamHdl;
    echo_memory.taps = alHeapDBAlloc(NULL, 0, heap, EchoMostTaps(), sizeof(Tap));
    echo_memory.line = alHeapDBAlloc(NULL, 0, heap, EchoLongestLine(), sizeof(s16));
    echo_parts.resampler = alHeapDBAlloc(NULL, 0, heap, 1, sizeof(Resampler));
    echo_parts.resampler_state = alHeapDBAlloc(NULL, 0, heap, 1, 0x20);
    echo_parts.lowpass = alHeapDBAlloc(NULL, 0, heap, 1, sizeof(Lowpass));
    echo_parts.lowpass_state = alHeapDBAlloc(NULL, 0, heap, 1, 8);
    EchoSetValues(config->effect_values);
}

/*
 * @routine 80074D04 EchoSetValues
 * WHAT IT DOES: Gives the echo other values.
 * HOW: Clears the delay line and fills the taps in from the values, eight for each. A tap with a chorus gets the resampler, one with a
 *   lowpass the lowpass; there is only one of each, so an echo may use each once. The chorus depth is in hundredths of a cent.
 * Entry: the values. Exit: nothing.
 */
void EchoSetValues(s32 *values) {
    u16 i;
    u16 k;
    Echo *echo;
    Tap *tap;

    echo = &echo_owner.synth->echo_bus->echo[0];
    k = 0;
    echo->tap_count = values[k++];
    echo->length = values[k++];
    echo->taps = echo_memory.taps;
    echo->line = echo_memory.line;
    echo->at = echo->line;
    for (i = 0; i < echo->length; i++) {
        echo->line[i] = 0;
    }
    for (i = 0; i < echo->tap_count; i++) {
        tap = &echo->taps[i];
        tap->in = values[k++];
        tap->out = values[k++];
        tap->back = values[k++];
        tap->forward = values[k++];
        tap->gain = values[k++];
        if (values[k] != 0) {
            tap->chorus_step = (((f32)values[k++]) / 1000 * 2.0) / echo_owner.synth->rate;
            tap->chorus_depth = ((f32)values[k++]) / 173123.404906676 * (tap->out - tap->in);
            tap->chorus_at = 1.0;
            tap->chorus_last = 0;
            tap->resampler = echo_parts.resampler;
            tap->resampler->state = echo_parts.resampler_state;
            tap->resampler->delta = 0.0;
            tap->resampler->first = 1;
        } else {
            tap->resampler = NULL;
            k++;
            k++;
        }
        if (values[k] != 0) {
            tap->lowpass = echo_parts.lowpass;
            tap->lowpass->state = echo_parts.lowpass_state;
            tap->lowpass->strength = values[k++];
            init_lpfilter(tap->lowpass);
        } else {
            tap->lowpass = NULL;
            k++;
        }
    }
}

/*
 * @routine 80074FE4 EchoAskFirst
 * WHAT IT DOES: Asks the synthesizer for the game's first echo.
 * HOW: Sets the kind to values of one's own and gives them.
 * Entry: what is asked of the synthesizer. Exit: nothing.
 */
void EchoAskFirst(SynthConfig *config) {
    config->effect = ECHO_CHOSEN;
    config->effect_values = echo_first;
}

/*
 * @routine 80074FFC EchoMostTaps
 * WHAT IT DOES: Finds how many taps the game's echoes need at most.
 * HOW: Goes through all of them.
 * Entry: nothing. Exit: the count.
 */
s32 EchoMostTaps(void) {
    s32 i;
    s32 most;

    most = 0;
    for (i = 0; echo_table[i] != NULL; i++) {
        if (most < echo_table[i][0]) {
            most = echo_table[i][0];
        }
    }
    return most;
}

/*
 * @routine 80075040 EchoLongestLine
 * WHAT IT DOES: Finds how long a delay line the game's echoes need at most.
 * HOW: Goes through all of them.
 * Entry: nothing. Exit: the length in samples.
 */
s32 EchoLongestLine(void) {
    s32 i;
    s32 most;

    most = 0;
    for (i = 0; echo_table[i] != NULL; i++) {
        if (most < echo_table[i][1]) {
            most = echo_table[i][1];
        }
    }
    return most;
}

/*
 * @routine 80075084 EchoChange
 * WHAT IT DOES: Changes the echo.
 * HOW: Puts the values of another one in and connects the echo bus again.
 * Entry: the echo's number. Exit: 0, or 1 when there is no such echo.
 */
s32 EchoChange(s32 number) {
    s32 wrong;

    if (number < echo_count) {
        EchoSetValues(echo_table[number]);
        alFxParam(&echo_owner.synth->echo_bus->echo[0], SET_SOURCE, echo_owner.synth->echo_bus);
        wrong = 0;
    } else {
        wrong = 1;
    }
    return wrong;
}
