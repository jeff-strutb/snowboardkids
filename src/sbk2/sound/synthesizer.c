/* Setting up the synthesizer: the voices, the buses they are mixed on and the
 * list of changes waiting for them. It is Nintendo's own set-up with one thing
 * added, the game's choice of echo. */
#include "sbk2.h"

enum { SET_SOURCE = 1, ADD_SOURCE = 2 }; /* what a filter is asked for */
enum { SAMPLES_AT_ONCE = 160 };

typedef struct Link {
    struct Link *next;
    struct Link *prev;
} Link;

/* what the maker of the synthesizer asks for */
typedef struct SynthConfig {
    /* 0x00 */ s32 max_voices;
    /* 0x04 */ s32 max_playing;
    /* 0x08 */ s32 max_changes;
    /* 0x0C */ s32 max_buses;
    /* 0x10 */ void *dma;
    /* 0x14 */ void *heap;
    /* 0x18 */ s32 rate;
    /* 0x1C */ u8 effect;
    /* 0x20 */ s32 *effect_values;
} SynthConfig;

/* a change to a voice, kept until its time */
typedef struct Change {
    struct Change *next;
    s32 values[6];
} Change; /* 0x1C */

typedef struct Voice {
    /* 0x00 */ Link link;
    /* 0x08 */ void *owner;
    /* 0x0C */ void *knob;
    /* 0x10 */ s32 decoder[0x12];
    /* 0x58 */ s32 resampler[0xD];
    /* 0x8C */ s32 mixer[0x14];
} Voice; /* 0xDC */

typedef struct EchoBus { s32 words[0x13]; } EchoBus;
typedef struct MainBus { s32 words[8]; } MainBus;
typedef struct Output { s32 words[7]; } Output;

typedef struct Synth {
    /* 0x00 */ void *players;
    /* 0x04 */ Link free;
    /* 0x0C */ Link playing;
    /* 0x14 */ Link lame;
    /* 0x1C */ s32 change_samples;
    /* 0x20 */ s32 samples;
    /* 0x24 */ void *dma;
    /* 0x28 */ void *heap;
    /* 0x2C */ Change *changes;
    /* 0x30 */ MainBus *main_bus;
    /* 0x34 */ EchoBus *echo_bus;
    /* 0x38 */ Output *output;
    /* 0x3C */ s32 voice_count;
    /* 0x40 */ s32 bus_count;
    /* 0x44 */ s32 rate;
    /* 0x48 */ s32 samples_at_once;
} Synth;

extern Synth *synthesizer;

void SynthesizerBuild(Synth *synth, SynthConfig *config);
void EchoConnect(Synth *synth, s16 bus, SynthConfig *config, void *heap);
void EchoAskFirst(SynthConfig *config);
void *alHeapDBAlloc(void *file, s32 line, void *heap, s32 count, s32 size);
void alSaveNew(Output *output);
void alAuxBusNew(EchoBus *bus, void *sources, s32 count);
void alMainBusNew(MainBus *bus, void *sources, s32 count);
void alLoadNew(void *decoder, void *dma, void *heap);
void alResampleNew(void *resampler, void *heap);
void alEnvmixerNew(void *mixer, void *heap);
s32 alLoadParam(void *decoder, s32 what, void *value);
s32 alResampleParam(void *resampler, s32 what, void *value);
s32 alEnvmixerParam(void *mixer, s32 what, void *value);
s32 alAuxBusParam(void *bus, s32 what, void *value);
s32 alMainBusParam(void *bus, s32 what, void *value);
s32 alSaveParam(void *output, s32 what, void *value);
void alLink(Link *item, Link *after);

/*
 * @routine 80074800 SynthesizerStart
 * WHAT IT DOES: Makes the game's one synthesizer.
 * HOW: Only the first call does anything: it notes where the synthesizer is, sets the echo in the request and builds it.
 * Entry: room for the synthesizer, what is asked of it. Exit: nothing.
 */
void SynthesizerStart(Synth *synth, SynthConfig *config) {
    if (synthesizer == NULL) {
        synthesizer = synth;
        EchoAskFirst(config);
        SynthesizerBuild(synthesizer, config);
    }
}

/*
 * @routine 80074850 SynthesizerBuild
 * WHAT IT DOES: Builds a synthesizer.
 * HOW: Takes everything from the audio heap: the output, the echo bus and the main bus, then the voices, each a chain of
 *   decoder, resampler and mixer that feeds the echo bus, then the free changes. With an echo the main bus is fed by it, without one by the echo bus.
 * Entry: the synthesizer, what is asked of it. Exit: nothing.
 */
void SynthesizerBuild(Synth *synth, SynthConfig *config) {
    s32 i;
    Voice *voice;
    Voice *voices;
    void *heap = config->heap;
    Output *output;
    void *sources;
    Change *changes;
    Change *change;

    synth->players = NULL;
    synth->voice_count = config->max_playing;
    synth->samples = 0;
    synth->change_samples = 0;
    synth->rate = config->rate;
    synth->samples_at_once = SAMPLES_AT_ONCE;
    synth->dma = config->dma;

    output = alHeapDBAlloc(NULL, 0, heap, 1, sizeof(Output));
    alSaveNew(output);
    synth->output = output;

    synth->echo_bus = alHeapDBAlloc(NULL, 0, heap, 1, sizeof(EchoBus));
    synth->bus_count = 1;
    sources = alHeapDBAlloc(NULL, 0, heap, config->max_playing, sizeof(void *));
    alAuxBusNew(synth->echo_bus, sources, config->max_playing);

    synth->main_bus = alHeapDBAlloc(NULL, 0, heap, 1, sizeof(MainBus));
    sources = alHeapDBAlloc(NULL, 0, heap, config->max_playing, sizeof(void *));
    alMainBusNew(synth->main_bus, sources, config->max_playing);

    if (config->effect != 0) {
        EchoConnect(synth, 0, config, heap);
    } else {
        alMainBusParam(synth->main_bus, ADD_SOURCE, synth->echo_bus);
    }

    synth->free.next = NULL;
    synth->free.prev = NULL;
    synth->lame.next = NULL;
    synth->lame.prev = NULL;
    synth->playing.next = NULL;
    synth->playing.prev = NULL;

    voices = alHeapDBAlloc(NULL, 0, heap, config->max_playing, sizeof(Voice));
    for (i = 0; i < config->max_playing; i++) {
        voice = &voices[i];
        alLink(&voice->link, &synth->free);
        voice->owner = NULL;

        alLoadNew(voice->decoder, synth->dma, heap);
        alLoadParam(voice->decoder, SET_SOURCE, NULL);

        alResampleNew(voice->resampler, heap);
        alResampleParam(voice->resampler, SET_SOURCE, voice->decoder);

        alEnvmixerNew(voice->mixer, heap);
        alEnvmixerParam(voice->mixer, SET_SOURCE, voice->resampler);

        alAuxBusParam(synth->echo_bus, ADD_SOURCE, voice->mixer);
        voice->knob = voice->mixer;
    }
    alSaveParam(output, SET_SOURCE, synth->main_bus);

    changes = alHeapDBAlloc(NULL, 0, heap, config->max_changes, sizeof(Change));
    synth->changes = NULL;
    for (i = 0; i < config->max_changes; i++) {
        change = &changes[i];
        change->next = synth->changes;
        synth->changes = change;
    }
    synth->heap = heap;
}
