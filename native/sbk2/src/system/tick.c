/* The ticks: how a step of the console's, a thirtieth of a second, is shared out over
 * two of them. tick.h says what is used for what. */
#include "sbk2.h"

s32 tick_rate = 1;
s32 tick_part = 0;

static s32 tick_rate_next = 1;      /* what it is from the next whole step on */

/*
 * WHAT IT DOES: Sets how many ticks make a step.
 * HOW: Takes effect at the next whole step. Never more than the machine was asked for: with
 *   SBK2_TICK=30 it is always 1.
 * Entry: 1 or 2. Exit: nothing.
 */
void TickRateSet(s32 rate) {
    s32 most;

    most = MachineTickRate();
    tick_rate_next = rate < 1 ? 1 : rate > most ? most : rate;
}

/*
 * WHAT IT DOES: Begins the run at the machine's own rate.
 */
void TickStart(void) {
    TickRateSet(2);
    tick_rate = tick_rate_next;
    tick_part = tick_rate - 1;      /* the first TickNext begins a step */
}

/*
 * WHAT IT DOES: Goes on to the next tick. The main loop calls it before each.
 */
void TickNext(void) {
    tick_part++;
    if (tick_part >= tick_rate) {
        tick_rate = tick_rate_next;
        tick_part = 0;
    }
}

/* the square root, cut to a whole number */
static u64 Root(u64 value) {
    u64 root;
    u64 bit;

    root = 0;
    for (bit = (u64)1 << 62; bit > value; bit >>= 2) {
    }
    for (; bit != 0; bit >>= 2) {
        if (value >= root + bit) {
            value -= root + bit;
            root = (root >> 1) + bit;
        } else {
            root >>= 1;
        }
    }
    return root;
}

/* value * share, share in 2.30, to the nearest whole number */
static s64 Share(s64 value, s64 share) {
    return (value * share + ((s64)1 << 29)) >> 30;
}

/* Something loses a part of itself in each step. In the first tick it loses the part of the
 * loss that keeps the ratio the same in both ticks: with root as what is kept in one tick
 * the first takes 1 / (1 + root) of it. */
typedef s64 (*StepLoss)(s64 value, s32 by);

static s64 LossKeep(s64 value, s32 keep) {
    return value - (value * keep >> 12);
}

static s64 LossEase(s64 left, s32 share) {
    return left / share;
}

/*
 * WHAT IT DOES: Finds what the second tick takes away, from what the first one left.
 * HOW: Looks for the value the step began with. As it grows by 1 the loss grows by 1 or not
 *   at all, and so does the first tick's part of it, so what the first tick leaves takes
 *   every whole number, and values that leave the same lose the same in the second tick.
 *   So both ticks together give exactly the step's result when nothing else has changed the
 *   value between them.
 * Entry: what is left, what the step loses, its number, the first tick's part of a loss in
 *   2.30. Exit: the loss.
 */
static s64 SecondLoss(s64 left, StepLoss loss, s32 by, s64 first) {
    s64 value;
    s64 miss;
    s32 i;

    value = left;
    for (i = 0; i < 4096; i++) {
        miss = left - (value - Share(loss(value, by), first));
        if (miss == 0) {
            break;
        }
        value += miss;
    }
    return loss(value, by) - Share(loss(value, by), first);
}

/* 1 / (1 + root) in 2.30, for a root in 2.30 */
static s64 FirstPart(s64 root) {
    return ((s64)1 << 60) / (((s64)1 << 30) + root);
}

/*
 * WHAT IT DOES: Keeps a share of a value: value * keep >> 12 in a whole step.
 * HOW: Each of two ticks keeps the share's square root, and what is lost to whole numbers in
 *   the first is made good in the second.
 * Entry: the value, the share in 4.12. Exit: the value after this tick.
 */
s32 TickKeep(s32 value, s32 keep) {
    s64 root;
    s64 first;

    if (tick_rate == 1) {
        return value * keep >> 12;
    }
    if (keep <= 0) {
        return tick_part == 0 ? value : value * keep >> 12;
    }
    root = Root((u64)keep << 48);
    if (keep > TICK_ONE) {              /* it grows: there is nothing to come to rest */
        return Share(value, root);
    }
    first = FirstPart(root);
    if (tick_part == 0) {
        return value - Share(LossKeep(value, keep), first);
    }
    return value - SecondLoss(value, LossKeep, keep, first);
}

/*
 * WHAT IT DOES: Goes a share of the way that is left: left / share in a whole step.
 * HOW: As TickKeep: in two ticks what is still left shrinks by the same ratio.
 * Entry: the way that is left now, the share, 1 or more. Exit: how far to go in this tick.
 */
s32 TickEase(s32 left, s32 share) {
    s64 first;

    if (tick_rate == 1) {
        return left / share;
    }
    if (share < 1) {
        return TickPart(left / share);
    }
    if (share == 1) {
        return left;
    }
    first = FirstPart(Root(((u64)(share - 1) << 60) / share));
    if (tick_part == 0) {
        return Share(LossEase(left, share), first);
    }
    return SecondLoss(left, LossEase, share, first);
}

/*
 * WHAT IT DOES: As TickKeep, for a value with a fraction: value * keep in a whole step.
 */
f32 TickKeepF(f32 value, f32 keep) {
    if (tick_rate == 1) {
        return value * keep;
    }
    if (keep <= 0.0f) {
        return tick_part == 0 ? value : value * keep;
    }
    return value * __builtin_sqrtf(keep);
}
