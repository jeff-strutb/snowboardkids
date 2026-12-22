/* The echo behind the sounds. There is one, with room for the largest of the game's
 * six kinds; the values of another kind can be put in at any time. It is a line of
 * past samples with taps that read it at two places each, mix the two and put them
 * back. */
#include <math.h>
#include "synth.h"

#define HALF_POWER 0.70710678f  /* one over the root of two */
#define SILENT 1e-6f            /* a sample this small is none */

/* What a tap keeps from block to block. */
typedef struct TapState {
    f32 last;                   /* its filter's last sample */
    f32 chorus_at;              /* from -2 to 2, round and round */
    s32 chorus_shift;           /* samples the output's end has swayed toward the newer ones */
    Resampler resampler;
} TapState;

static const Echo *echo_kinds;          /* the game's six */
static const Echo *echo;                /* the one that sounds */
static f32 echo_line[ECHO_ROOM];
static s32 echo_at;                     /* where in the line the next sample goes */
static TapState echo_taps[ECHO_TAPS];

/*
 * @routine 80074BB8 EchoStart
 * WHAT IT DOES: Tells the echo of its kinds.
 * Entry: the synthesizer's tables. Exit: nothing.
 */
void EchoStart(const struct SynthTables *tables) {
    echo_kinds = tables->echoes;
}

/*
 * @routine 80075084 EchoChange
 * WHAT IT DOES: Changes the echo.
 * HOW: The line is cleared and every tap begins anew with the other kind's values.
 * Entry: the echo's number. Exit: 0, or 1 when there is no such echo.
 */
s32 EchoChange(s32 number) {
    s32 i;

    if (number < 0 || number >= ECHOES) {
        return 1;
    }
    echo = &echo_kinds[number];
    memset(echo_line, 0, sizeof(echo_line));
    echo_at = 0;
    memset(echo_taps, 0, sizeof(echo_taps));
    for (i = 0; i < ECHO_TAPS; i++) {
        echo_taps[i].chorus_at = 1.0f;
    }
    return 0;
}

/*
 * WHAT IT DOES: Reads a stretch out of the line.
 * Entry: how many samples back it starts; where to; how many. Exit: nothing.
 */
static void EchoLoad(s32 back, f32 *out, s32 count) {
    s32 at = echo_at - back;
    s32 i;

    if (at < 0) {
        at += echo->length;
    }
    for (i = 0; i < count; i++) {
        out[i] = echo_line[at];
        if (++at == echo->length) {
            at = 0;
        }
    }
}

/*
 * WHAT IT DOES: Writes a stretch into the line.
 * Entry: how many samples back it starts; the samples; how many. Exit: nothing.
 */
static void EchoSave(s32 back, const f32 *in, s32 count) {
    s32 at = echo_at - back;
    s32 i;

    if (at < 0) {
        at += echo->length;
    }
    for (i = 0; i < count; i++) {
        echo_line[at] = in[i] > -SILENT && in[i] < SILENT ? 0.0f : SampleHeld(in[i]);
        if (++at == echo->length) {
            at = 0;
        }
    }
}

/*
 * WHAT IT DOES: Reads what a tap's output end finds when that end sways.
 * HOW: It goes to and fro in a straight line; the samples are played a little faster
 *   or slower for it, and the place moves by what was taken too many or too few.
 * Entry: the tap, what it keeps, where to, how many. Exit: nothing.
 */
static void ChorusLoad(const EchoTap *tap, TapState *state, f32 *out, s32 count) {
    f32 in[TAPS + 2 * BLOCK + 1];
    f32 sway;
    f32 slower;
    s32 speed;
    s32 taken;

    state->chorus_at += tap->chorus_step * (f32)count;
    if (state->chorus_at > 2.0f) {
        state->chorus_at -= 4.0f;
    }
    sway = tap->chorus_depth * (fabsf(state->chorus_at) - 1.0f);
    slower = (f32)(s32)(sway / (f32)(tap->out - tap->in) * UNITY) / UNITY;
    speed = (s32)((1.0f - slower) * UNITY);
    taken = ResamplerNeeds(&state->resampler, speed, count);
    EchoLoad(tap->out - state->chorus_shift, in + TAPS, taken);
    ResamplerRun(&state->resampler, in, speed, out, count);
    state->chorus_shift += taken - count;
}

/*
 * WHAT IT DOES: Makes the echo of a block.
 * HOW: The two sides, added up, go into the line. Each tap takes two blocks of it, a
 *   newer and an older one, adds to each a part of the other and puts them back; the
 *   older one is also what is heard. The taps follow one another within the block, so
 *   each finds what the ones before it left. An end that sways is not put back.
 * Entry: the mix; how many samples. Exit: nothing; the echo is added to both sides.
 */
void EchoMix(struct Mix *mix, s32 count) {
    f32 newer[BLOCK];
    f32 older[BLOCK];
    f32 heard[BLOCK];
    const EchoTap *tap;
    TapState *state;
    s32 n;
    s32 i;

    for (i = 0; i < count; i++) {
        newer[i] = (SampleHeld(mix->wet[0][i]) + SampleHeld(mix->wet[1][i])) * HALF_POWER;
        heard[i] = 0.0f;
    }
    EchoSave(0, newer, count);
    for (n = 0; n < echo->tap_count; n++) {
        tap = &echo->taps[n];
        state = &echo_taps[n];
        EchoLoad(tap->in, newer, count);
        if (tap->chorus_step != 0.0f) {
            ChorusLoad(tap, state, older, count);
        } else {
            EchoLoad(tap->out, older, count);
        }
        if (tap->forward != 0.0f) {
            for (i = 0; i < count; i++) {
                older[i] += newer[i] * tap->forward;
            }
        }
        if (tap->back != 0.0f) {
            for (i = 0; i < count; i++) {
                newer[i] += older[i] * tap->back;
            }
            EchoSave(tap->in, newer, count);
        }
        if (tap->low_pass != 0.0f) {
            for (i = 0; i < count; i++) {
                state->last = older[i] * (1.0f - tap->low_pass) + state->last * tap->low_pass;
                older[i] = state->last;
            }
            if (state->last > -SILENT && state->last < SILENT) {
                state->last = 0.0f;
            }
        }
        if (tap->chorus_step == 0.0f) {
            EchoSave(tap->out, older, count);
        }
        if (tap->gain != 0.0f) {
            for (i = 0; i < count; i++) {
                heard[i] += older[i] * tap->gain;
            }
        }
    }
    echo_at = (echo_at + count) % echo->length;
    for (i = 0; i < count; i++) {
        mix->dry[0][i] += heard[i];
        mix->dry[1][i] += heard[i];
    }
}
