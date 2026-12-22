/* The controllers: the sticks and buttons, and the motors in the pads. */
#include "sbk.h"

#define PADS 4

/* why a pad cannot shake, as the menus know it */
#define PFS_ERR_NOPACK 1

extern u8 controller_ports;       /* which ports hold a controller, a bit each */
u8 controller_count;              /* how many controllers */
OSContPad controllers_new_pads[PADS]; /* the sticks as just read */
OSContPad controllers_pads[PADS]; /* the last good reading */
s32 rumble_errors[PADS];          /* what became of each Rumble Pak, 0 when it is there */
s16 rumble_wanted[PADS];          /* rumble this frame */
u8 rumble_on;                     /* rumble is on */
extern u8 rumble_pads;            /* pads with a Rumble Pak, a bit each */

/*
 * WHAT IT DOES: Looks which ports hold a controller and counts them up to the
 *   first empty port.
 * HOW: A pad may come while the game runs, and then more can play. The count
 *   never falls: menus and races go on with the players they were begun with,
 *   and a pad that was pulled reads as one that is let go.
 * Entry: nothing. Exit: nothing; controller_ports and controller_count.
 */
static void ControllersCount(void) {
    s32 i;

    controller_ports = MachinePadsPresent();
    for (i = 0; i < PADS; i++) {
        if (!((controller_ports >> i) & 1)) {
            break;
        }
    }
    if (i > controller_count) {
        controller_count = i;
    }
}

/*
 * @routine 80000450 ControllersInit
 * WHAT IT DOES: Sets the controllers up.
 * HOW: Counts them, clears the last readings and marks every Rumble Pak as
 *   absent.
 * Entry: nothing. Exit: nothing; controller_count the number of controllers.
 */
void ControllersInit(void) {
    s32 i;

    controller_count = 0;
    ControllersCount();
    for (i = 0; i < PADS; i++) {
        controllers_pads[i].button = 0;
        controllers_pads[i].stick_x = 0;
        controllers_pads[i].stick_y = 0;
        rumble_wanted[i] = 0;
        rumble_errors[i] = PFS_ERR_NOPACK;
    }
}

/*
 * @routine 80000960 ControllersRead
 * WHAT IT DOES: Reads the controllers for the next tick.
 * HOW: A pad that is not there is at rest.
 * Entry: nothing. Exit: nothing; controllers_pads the sticks and buttons.
 */
void ControllersRead(void) {
    s32 i;

    ControllersCount();
    MachinePadsRead(controllers_new_pads);
    for (i = 0; i < PADS; i++) {
        if (((controller_ports >> i) & 1) && controllers_new_pads[i].errno_ == 0) {
            controllers_pads[i] = controllers_new_pads[i];
        } else {
            controllers_pads[i].button = 0;
            controllers_pads[i].stick_x = 0;
            controllers_pads[i].stick_y = 0;
        }
    }
}

/*
 * @routine 80000A40 RumbleFind
 * WHAT IT DOES: Looks for a Rumble Pak in a pad, and stops its motor.
 * Entry: pad. Exit: nothing; rumble_errors the result, 0 when there is one.
 */
void RumbleFind(u16 pad) {
    MachineRumbleSet(pad, 0);
    if (MachineRumblePresent(pad)) {
        rumble_errors[pad] = 0;
    } else {
        rumble_errors[pad] = PFS_ERR_NOPACK;
    }
}

/*
 * @routine 80000A8C RumbleRun
 * WHAT IT DOES: Works a pad's motor once a frame.
 * HOW: A pad that was not there, but is one of those the game uses, is looked
 *   for again; a good one shakes if RumbleAsk asked for it since the last frame
 *   and stops if not.
 * Entry: pad. Exit: nothing; the request is used up.
 */
void RumbleRun(u16 pad) {
    if (rumble_errors[pad] != 0) {
        if (rumble_pads & (1 << pad)) {
            RumbleFind(pad);
        }
    } else {
        MachineRumbleSet(pad, rumble_wanted[pad] != 0);
    }
    rumble_wanted[pad] = 0;
}

/*
 * @routine 80000C00 RumbleAsk
 * WHAT IT DOES: Asks for a pad to rumble this frame.
 * HOW: Heeded when rumble is on and the pad has a Rumble Pak.
 * Entry: pad. Exit: nothing; rumble_wanted.
 */
void RumbleAsk(u16 pad) {
    if (rumble_on != 0 && (rumble_pads & (1 << pad))) {
        rumble_wanted[pad] = 1;
    }
}
