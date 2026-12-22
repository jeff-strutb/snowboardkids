/* tick.h: how often the game steps. The console's game steps 30 times a second; this one
 * steps 60 times, and everything it counts, adds or decides each frame goes through what
 * is here, so that a second holds the same in both. At 30 every one of these is the
 * console's own value, to the bit: that is what the comparison with the cartridge runs
 * (SBK_TICK=30), and what recordings made at 30 frames a second are played at. */
#ifndef TICK_H
#define TICK_H
#include "types.h"

extern s32 tick_hz;             /* 60 or 30; changes only between two ticks (TickSet) */
extern s32 tick_most;           /* the rate the game runs at when no recording needs 30: 30 only with SBK_TICK=30 */
extern s32 tick_half;           /* 0 in the tick that begins one of the console's frames, 1 in the one after; always 0 at 30 */

/* 1 in one tick of two (in each at 30): for what must happen as often as it did: a
 * decision, a draw of random numbers, a thing made every so many frames */
#define TICK_WHOLE (tick_half == 0)
/* 1 in the tick that ends one of the console's frames (in each at 30): a scene that plays
 * a recording is set up here, so that its first tick is a whole one, at the new rate */
#define TICK_LAST (tick_hz == 30 || tick_half != 0)

/* n of the console's frames as ticks (a timer's start, a length, a place in time) */
#define TICKS(n) ((n) * tick_hz / 30)
/* n ticks in the console's frames, rounded down (for a table by frame, a saved time) */
#define FRAMES(n) ((n) * 30 / tick_hz)

/* What the console adds each frame, for this tick: half of it, the odd one in the second
 * half, so that two ticks add exactly x. For places, speeds, turns, fades, counters. */
static inline s32 TickStep(s32 x) {
    if (tick_hz == 30) {
        return x;
    }
    return tick_half ? x - (x >> 1) : x >> 1;
}

/* What two half ticks miss of a place whose speed gains a each frame: a quarter of a, half
 * of that a tick; 0 at 30. With it every second tick is on the console's own place, and a
 * jump is as high and as long. Place first: x += TickStep(v) - TickRest(a); v += TickStep(a);
 * speed first: v += TickStep(a); x += TickStep(v) + TickRest(a); */
static inline s32 TickRest(s32 a) {
    return tick_hz == 30 ? 0 : TickStep(a >> 2);
}

/* The same in floats. */
static inline f32 TickStepF(f32 x) {
    return tick_hz == 30 ? x : x * 0.5f;
}

/* What is left of v when the console keeps num of den each frame (a drag, a decay): two
 * ticks keep as much. Call it only at 60 where the console's own expression rounds in a
 * way of its own: tick_hz == 30 ? (its expression) : TickKeep(...). */
static inline s32 TickKeep(s32 v, s32 num, s32 den) {
    if (tick_hz == 30) {
        return (s32)((s64)v * num / den);
    }
    return (s32)((f64)v * __builtin_sqrt((f64)num / den));
}

/* What the console takes from a distance d each frame when it takes num of den of it (a
 * camera that follows, a thing that eases into place). Never 0 while the console's own
 * would not be 0, in the first half, so that it arrives. */
static inline s32 TickTake(s32 d, s32 num, s32 den) {
    if (tick_hz == 30) {
        return (s32)((s64)d * num / den);
    }
    return d - (s32)((f64)d * __builtin_sqrt(1.0 - (f64)num / den));
}

#endif
