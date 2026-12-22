/* ending.h: how the ending goes at 60 ticks a second.
 *
 * The scene is some two hundred beats that hand over to one another by the cue in
 * ending_step, by a clip's end, by a place that is reached or by a count of frames. A
 * beat that ended a tick early or late would put all that follow it out of step with
 * the song. So everything is decided, counted and made in the tick that ends one of
 * the console's frames (TICK_LAST), when both halves of each step have been taken:
 * the scene then stands exactly where the console's stood. The tick before it only
 * moves and draws. The timers of the ending count the console's frames. */
#ifndef ENDING_H
#define ENDING_H
#include "sbk.h"

/* A place moved on towards the mark where the beat ends; the first of the two ticks does
 * not go past it. */
static inline s32 EndStep(s32 place, s32 step, s32 mark) {
    place += TickStep(step);
    if (!TICK_LAST && (step < 0 ? place < mark : place > mark)) {
        place = mark;
    }
    return place;
}

#endif
