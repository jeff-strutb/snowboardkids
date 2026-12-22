/* The shaking of a player's controller: which pattern is asked for. The riders'
 * frame plays it (rider_frame.c). */
#include "sbk2.h"

extern u8 rumble_lengths[]; /* how many frames each pattern lasts */

/*
 * @routine 820B7B44 RumbleStart
 * WHAT IT DOES: Has a rider's controller shake in one of the patterns, from the pattern's beginning.
 * HOW: Notes the pattern and its length, and that no pattern runs, so that the same one starts anew.
 * Entry: the rider, the pattern. Exit: nothing.
 */
void RumbleStart(Player *p, s32 pattern) {
    p->rumble_pattern = pattern;
    p->rumble_running = -1;
    p->rumble_length = rumble_lengths[pattern];
}

/*
 * @routine 820B7B64 RumbleKeep
 * WHAT IT DOES: Has a rider's controller shake in one of the patterns for as long as this is called.
 * HOW: Notes the pattern and its length; one that runs already goes on.
 * Entry: the rider, the pattern. Exit: nothing.
 */
void RumbleKeep(Player *p, s32 pattern) {
    p->rumble_pattern = pattern;
    p->rumble_length = rumble_lengths[pattern];
}
