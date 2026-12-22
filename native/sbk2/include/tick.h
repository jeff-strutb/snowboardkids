/* tick.h: how often the game thinks. The console ran one step on every second retrace,
 * 30 a second. Here the game ticks 60 times a second: tick_rate ticks make one step
 * of the console's, and what a step does is shared out over them so that a second
 * holds the same. With a tick_rate of 1 (30 a second) every routine here gives its
 * argument back and the game computes the console's values, bit for bit. What replays
 * recorded inputs (the demos) runs at 1, for it was recorded so (TickRateSet).
 *
 *   counters, timers, random numbers, changes of state     only when TickWhole()
 *   a place moved by a speed, a speed by a pull             x += TickPart(speed)
 *   a way gone by a share of what is left                   x += TickEase(left, share)
 *   a speed that loses a share                              v = TickKeep(v, keep) */
#ifndef TICK_H
#define TICK_H
#include "types.h"

#define TICK_ONE 0x1000                 /* 1 in the 4.12 that shares are written in */

extern s32 tick_rate;                   /* ticks to a step of the console's: 2, or 1 */
extern s32 tick_part;                   /* which of them this one is, from 0 */

void TickRateSet(s32 rate);             /* takes effect at the next whole step */
static inline s32 TickWhole(void) { return tick_part == 0; }    /* the first tick of a step */
static inline s32 TickLast(void) { return tick_part == tick_rate - 1; }

/* This tick's part of an amount for a whole step: the parts of one step add up to the
 * amount exactly, whatever its sign. */
static inline s32 TickPart(s32 amount) {
    s32 half;

    if (tick_rate == 1) {
        return amount;
    }
    half = amount >> 1;
    return tick_part == 0 ? half : amount - half;
}
static inline f32 TickPartF(f32 amount) { return tick_rate == 1 ? amount : amount * 0.5f; }

/* A share kept, or a share of the way gone, in each step. Two ticks keep the share's square
 * root each. Together they give the whole numbers a step gave, exactly, unless something else
 * changes the value between them. */
s32 TickKeep(s32 value, s32 keep);      /* value * keep >> 12 in a whole step; keep in 4.12 */
s32 TickEase(s32 left, s32 share);      /* left / share in a whole step */
f32 TickKeepF(f32 value, f32 keep);     /* value * keep in a whole step */

/* the main loop's: the first tick of the run, and each one after it */
void TickStart(void);
void TickNext(void);

#endif
