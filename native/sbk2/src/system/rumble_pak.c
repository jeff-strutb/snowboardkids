/* The motors in the pads: once a step each is switched on or off as was asked for since
 * the step before. */
#include "sbk2.h"

#define PADS 4

/* What becomes of the motors. */
typedef struct Rumble {
    s16 wanted[PADS]; /* it was asked for since the last step */
    u8 runs[PADS];    /* it was switched on */
} Rumble;

static Rumble rumble_state;
static s32 rumble_answer = -1;    /* what the look for a motor found, until it is taken */

extern u8 reset_seen;          /* 1: the motors are left alone */
extern u8 rumble_present;          /* pads with a Rumble Pak, a bit each */

/*
 * @routine 8003AC30 RumbleEmpty
 * WHAT IT DOES: Nothing. Nothing is known to reach it.
 * HOW: Empty.
 * Entry: nothing. Exit: nothing.
 */
void RumbleEmpty(void) {
}

/*
 * @routine 8003AC38 RumbleFrame
 * WHAT IT DOES: Works the pads' motors, once a step.
 * HOW: Hands their record on.
 * Entry: nothing. Exit: nothing.
 */
void RumbleFrame(void) {
    if (TickWhole()) {
        RumblePadsRun(&rumble_state);
    }
}

/*
 * @routine 8003AC58 RumblePadsRun
 * WHAT IT DOES: Works every pad's motor for a step.
 * HOW: One that was asked for since the last step runs, one that was not stops.
 * Entry: the motors' record. Exit: nothing; what was asked for is used up.
 */
void RumblePadsRun(Rumble *rumble) {
    s32 i;

    for (i = 0; i < PADS; i++) {
        if (reset_seen == 0 && ((rumble_present >> i) & 1)) {
            if (rumble->wanted[i] != 0 || rumble->runs[i]) {
                rumble->runs[i] = rumble->wanted[i] != 0;
                MachineRumbleSet(i, rumble->runs[i]);
            }
            rumble->wanted[i] = 0;
        }
    }
}

/*
 * @routine 8003AF38 RumbleAsk
 * WHAT IT DOES: Asks for a pad to rumble in this step.
 * HOW: Heeded when a Rumble Pak is in it. Over a network the player at this machine has its first pad.
 * Entry: the pad. Exit: nothing.
 */
void RumbleAsk(u16 pad) {
    if (NetRaceOn()) {
        if (pad != NetMe()) {
            return;
        }
        pad = 0;
    }
    if ((rumble_present >> pad) & 1) {
        rumble_state.wanted[pad] = 1;
    }
}

/*
 * @routine 8003AF6C RumbleStopAll
 * WHAT IT DOES: Stops every motor.
 * HOW: At once, whether they are left alone or not.
 * Entry: nothing. Exit: nothing.
 */
void RumbleStopAll(void) {
    s32 i;

    for (i = 0; i < PADS; i++) {
        MachineRumbleSet(i, FALSE);
        rumble_state.runs[i] = FALSE;
    }
}

/*
 * @routine 8003AFA0 RumbleClear
 * WHAT IT DOES: Clears the motors' record.
 * HOW: None runs and none was asked for.
 * Entry: nothing. Exit: nothing.
 */
void RumbleClear(void) {
    s32 i;

    for (i = 0; i < PADS; i++) {
        rumble_state.wanted[i] = 0;
        rumble_state.runs[i] = FALSE;
    }
}

/*
 * @routine 8003B000 RumbleLookAsk
 * WHAT IT DOES: Has a pad looked at for a Rumble Pak.
 * HOW: Looks at once and stops its motor; RumbleLookAnswer gives the answer.
 * Entry: the pad. Exit: nothing.
 */
void RumbleLookAsk(u16 pad) {
    MachineRumbleSet(pad, FALSE);
    rumble_answer = MachineRumblePresent(pad) ? 0 : 1;
}

/*
 * @routine 8003B098 RumbleLookAnswer
 * WHAT IT DOES: Says how the look for a Rumble Pak went.
 * HOW: Takes the answer if there is one.
 * Entry: nothing. Exit: -1 while there is no answer, 0 for a Rumble Pak, else 1.
 */
s32 RumbleLookAnswer(void) {
    s32 answer;

    answer = rumble_answer;
    rumble_answer = -1;
    return answer;
}
