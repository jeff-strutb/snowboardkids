/* The sine and cosine of an angle, as the console's library computed them, from a table
 * for whole numbers and by a series for radians: bit for bit, since the vibrato of the music and the views' lenses go by them. */
#include "sbk2.h"

/* The library's numbers, from the cartridge. It has them twice, once for each. */
extern f64 D_8009EC00[5];
extern f64 D_8009EC28;
extern f64 D_8009EC30;
extern f64 D_8009EC38;
extern f64 D_8009EB50[5];
extern f64 D_8009EB78;
extern f64 D_8009EB80;
extern f64 D_8009EB88;
#define sine_series D_8009EC00          /* the first, 1, is not read */
#define sine_half_turns D_8009EC28      /* half turns in a radian */
#define sine_half_turn D_8009EC30       /* a half turn, in radians, */
#define sine_half_turn_rest D_8009EC38  /* and what is missing from that */
#define cosine_series D_8009EB50
#define cosine_half_turns D_8009EB78
#define cosine_half_turn D_8009EB80
#define cosine_half_turn_rest D_8009EB88

/* a quarter of a sine in 1024 steps, 0x7FFF for 1 */
extern u16 D_8009B310[0x400];
#define sine_quarter D_8009B310

/* An angle's size, by its exponent and the top bit of its fraction. */
#define SMALL 0xE6              /* below it the sine is the angle */
#define NEAR 0xFF               /* below it no half turn is taken off */
#define TOO_LARGE 0x136         /* from it on nothing is left of the angle */

/*
 * WHAT IT DOES: The size class of a number.
 * HOW: Bits 22 to 30, its sign left out.
 */
static s32 SizeClass(f32 number) {
    u32 bits;

    memcpy(&bits, &number, sizeof(bits));
    return (bits >> 22) & 0x1FF;
}

/*
 * WHAT IT DOES: The sine of a small angle by its series.
 * HOW: The angle and its odd powers; everything in 64 bits.
 */
static f64 SineSeries(f64 angle, const f64 *series) {
    f64 square;
    f64 sum;

    square = angle * angle;
    sum = ((series[4] * square + series[3]) * square + series[2]) * square + series[1];
    return angle * square * sum + angle;
}

/*
 * @library 80075E50 sinf
 * WHAT IT DOES: The sine.
 * HOW: Takes off whole half turns, to the nearest, and turns the sign for each. What
 *   is too large or infinite gives 0, and what is no number is given back.
 * Entry: the angle in radians. Exit: its sine.
 */
f32 SineOf(f32 angle) {
    s32 size;
    s32 half_turns;
    f64 left;
    f32 sine;

    size = SizeClass(angle);
    if (size < NEAR) {
        if (size < SMALL) {
            return angle;
        }
        return (f32)SineSeries(angle, sine_series);
    }
    if (size < TOO_LARGE) {
        left = (f64)angle * sine_half_turns;
        half_turns = left >= 0 ? (s32)(left + 0.5) : (s32)(left - 0.5);
        left = (f64)angle - half_turns * sine_half_turn;
        left -= half_turns * sine_half_turn_rest;
        sine = (f32)SineSeries(left, sine_series);
        return half_turns & 1 ? -sine : sine;
    }
    return angle != angle ? angle : 0.0f;
}

/*
 * @library 800750E0 cosf
 * WHAT IT DOES: The cosine.
 * HOW: The sine of the angle a quarter turn on: half a half turn is taken off after
 *   the whole ones were counted.
 * Entry: the angle in radians. Exit: its cosine.
 */
f32 CosineOf(f32 angle) {
    s32 half_turns;
    f64 size;
    f64 turns;
    f64 left;
    f32 cosine;

    if (SizeClass(angle) >= TOO_LARGE) {
        return angle != angle ? angle : 0.0f;
    }
    size = angle > 0 ? angle : -angle;
    turns = size * cosine_half_turns + 0.5;
    half_turns = turns >= 0 ? (s32)(turns + 0.5) : (s32)(turns - 0.5);
    turns = half_turns - 0.5;
    left = size - turns * cosine_half_turn;
    left -= turns * cosine_half_turn_rest;
    cosine = (f32)SineSeries(left, cosine_series);
    return half_turns & 1 ? -cosine : cosine;
}

/*
 * @library 80075FF0 sins
 * WHAT IT DOES: The sine from the table.
 * HOW: Every second quarter runs through it backwards, the last two are below 0.
 * Entry: the angle, 0x10000 to a turn. Exit: its sine, 0x7FFF for 1.
 */
s16 SineTable(u16 angle) {
    s32 step;
    s32 sine;

    step = angle >> 4;
    sine = sine_quarter[(step & 0x400 ? ~step : step) & 0x3FF];
    return step & 0x800 ? -sine : sine;
}

/*
 * @library 80075230 coss
 * WHAT IT DOES: The cosine from the table.
 * HOW: The sine a quarter turn on.
 * Entry: the angle, 0x10000 to a turn. Exit: its cosine, 0x7FFF for 1.
 */
s16 CosineTable(u16 angle) {
    return SineTable(angle + 0x4000);
}
