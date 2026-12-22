/* The sine and cosine of an angle in radians, as the console's library computed them:
 * bit for bit, since the vibrato of the music and the views' perspective go by them. */
#include "sbk.h"

/* The library's numbers, from the cartridge. It has them twice, once for each. */
extern f64 D_800E1B80[5];
extern f64 D_800E1BA8;
extern f64 D_800E1BB0;
extern f64 D_800E1BB8;
extern f64 D_800E1D30[5];
extern f64 D_800E1D58;
extern f64 D_800E1D60;
extern f64 D_800E1D68;
#define sine_series D_800E1B80          /* the first, 1, is not read */
#define sine_half_turns D_800E1BA8      /* half turns in a radian */
#define sine_half_turn D_800E1BB0       /* a half turn, in radians, */
#define sine_half_turn_rest D_800E1BB8  /* and what is missing from that */
#define cosine_series D_800E1D30
#define cosine_half_turns D_800E1D58
#define cosine_half_turn D_800E1D60
#define cosine_half_turn_rest D_800E1D68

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
 * @library 800A5570 sinf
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
 * @library 800AA280 cosf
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
