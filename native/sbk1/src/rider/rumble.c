/* The shaking of a rider's controller. */
#include "sbk.h"

extern u8 rumble_steady[16];       /* when to shake, a byte for each of 16 frames */
extern u8 rumble_slow_beat[16];
extern u8 rumble_double_beat[8];
extern u8 rumble_fast_beat[16];
extern u8 net_race;               /* everyone has the first pad of his machine */

/*
 * @routine 800830C0 RiderRumbleStep
 * WHAT IT DOES: Shakes a player's controller in the pattern he has coming.
 * HOW: Called in whole ticks only, as the motors run: it all counts the console's
 *   frames. rumble_time is how long it goes on, rumble_pattern the pattern,
 *   rumble_at the place in it.
 *   A pattern is 16 frames, pattern 2 only six.
 * Entry: the rider; nothing is done for a computer rider or one with is_ghost set.
 *   Exit: nothing.
 */
void RiderRumbleStep(Player *p) {
    u8 *pattern;

    if (p->by_computer == 0 && p->is_ghost == 0) {
        if (p->rumble_time == 0) {
            p->rumble_at = 0;
        } else {
            p->rumble_time--;
            pattern = rumble_steady;
            if (p->rumble_pattern == 1) {
                pattern = rumble_slow_beat;
            }
            if (p->rumble_pattern == 2) {
                pattern = rumble_double_beat;
            }
            if (p->rumble_pattern == 3) {
                pattern = rumble_fast_beat;
            }
            if (p->rumble_pattern == 2 && p->rumble_at >= 6) {
                p->rumble_at = 0;
            }
            if (pattern[p->rumble_at] != 0) {
                if (ShownHere(p->number)) {
                    RumbleAsk(net_race != 0 ? 0 : p->number);
                }
            }
            p->rumble_at = (p->rumble_at + 1) & 0xF;
        }
    }
}
