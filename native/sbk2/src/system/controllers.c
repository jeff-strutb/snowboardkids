/* The controllers: their sticks and buttons, read in every tick. */
#include "sbk2.h"

#define PADS 4

/* the stick */
#define STICK_DEAD 8     /* less than this is nothing */
#define STICK_RANGE 55   /* what is left of its way after that */
#define STICK_STEPS 30
#define STICK_PRESS 20   /* past this the stick counts as a button */
#define STICK_HOLD 10    /* and stays one down to this */

#define STICK_UP 0x10000
#define STICK_DOWN 0x20000
#define STICK_RIGHT 0x40000
#define STICK_LEFT 0x80000

/* a button that is held gives itself again after so many steps, then every second one */
#define REPEAT_AFTER 5
#define REPEAT_FROM 3

extern u8 pads_connected;             /* the ports with a controller, a bit each */
extern u8 pads_present;             /* the ports up to the first empty one, a bit each */
extern u8 pads_hold_time[PADS];       /* how long each pad's buttons have been held */
extern s8 pads_stick_y[PADS];       /* the sticks, up and down */
extern s8 pads_stick_x[PADS];       /* the sticks, left and right */
extern s32 pads_held[PADS];      /* buttons held */
extern s32 pads_held_before[PADS];      /* buttons held the tick before */
extern s32 pads_pressed[PADS];      /* buttons just pressed */
extern s32 pads_repeated[PADS];      /* buttons pressed, again and again while held */
extern u8 reset_seen;             /* 1: the motors are left alone */

static s32 pads_pressed_since[PADS];    /* buttons pressed since the last whole step */

/* looks which ports hold a controller. One may come while the game runs, and then more can play.
 * pads_present never loses one: menus and races go on with the players they were begun with */
static void PadsLook(void) {
    s32 i;

    pads_connected = MachinePadsPresent();
    for (i = 0; i < PADS; i++) {
        if (!((pads_connected >> i) & 1)) {
            break;
        }
        pads_present |= 1 << i;
    }
}

/*
 * WHAT IT DOES: Forgets what the pads did so far, as if nothing had been held.
 * Entry: nothing. Exit: nothing.
 */
void PadsRest(void) {
    s32 i;

    for (i = 0; i < PADS; i++) {
        pads_stick_x[i] = 0;
        pads_stick_y[i] = 0;
        pads_held[i] = 0;
        pads_held_before[i] = 0;
        pads_pressed[i] = 0;
        pads_pressed_since[i] = 0;
        pads_repeated[i] = 0;
        pads_hold_time[i] = 0;
    }
}

/*
 * @routine 800395F0 PadsInit
 * WHAT IT DOES: Sets the controllers up.
 * HOW: Looks which ports hold one, marks those up to the first empty one and clears the readings.
 * Entry: nothing. Exit: nothing.
 */
void PadsInit(void) {
    pads_present = 0;
    PadsLook();
    PadsRest();
    RumbleClear();
    reset_seen = 1;
}

/* a stick's way, cut to a dead middle and 31 steps each side */
static s8 StickSteps(s16 stick) {
    s16 way;

    way = stick < 0 ? -stick : stick;
    if (way < STICK_DEAD) {
        return 0;
    }
    way -= STICK_DEAD - 1;
    if (way > STICK_RANGE) {
        way = STICK_RANGE;
    }
    way = way * STICK_STEPS / STICK_RANGE + 1;
    return stick < 0 ? -way : way;
}

/* a stick as one of the four buttons: pushed far enough it is held, and stays so until it is nearly back */
static s32 StickButton(s32 way, s32 before, s32 button) {
    return way > ((before & button) ? STICK_HOLD : STICK_PRESS) ? button : 0;
}

/*
 * @routine 80039C34 PadsTakeRead
 * WHAT IT DOES: Reads the controllers and works out what is held and what was pressed.
 * HOW: What is held is taken in every tick. What was pressed is gathered and given out in the first tick of a step, so
 *   that nobody misses a press and nobody sees one twice. A button held gives itself again after five steps and then
 *   every second one. A controller that is gone is at rest.
 * Entry: nothing. Exit: nothing.
 */
void PadsTakeRead(void) {
    OSContPad pads[PADS];
    s32 held;
    s32 i;

    if (NetRaceOn()) {
        pads_connected = NetPadsRead(pads);
    } else {
        PadsLook();
        MachinePadsRead(pads);
    }
    for (i = 0; i < PADS; i++) {
        pads_held_before[i] = pads_held[i];
        if (((pads_connected >> i) & 1) && pads[i].errno_ == 0) {
            pads_stick_x[i] = StickSteps(pads[i].stick_x);
            pads_stick_y[i] = StickSteps(pads[i].stick_y);
            held = pads[i].button;
        } else {
            pads_stick_x[i] = 0;
            pads_stick_y[i] = 0;
            held = 0;
        }
        held |= StickButton(pads_stick_x[i], pads_held_before[i], STICK_RIGHT);
        held |= StickButton(-pads_stick_x[i], pads_held_before[i], STICK_LEFT);
        held |= StickButton(-pads_stick_y[i], pads_held_before[i], STICK_DOWN);
        held |= StickButton(pads_stick_y[i], pads_held_before[i], STICK_UP);
        pads_held[i] = held;
        pads_pressed_since[i] |= held & ~pads_held_before[i];
        if (!TickWhole()) {
            pads_pressed[i] = 0;
            pads_repeated[i] = 0;
            continue;
        }
        pads_pressed[i] = pads_pressed_since[i];
        pads_pressed_since[i] = 0;
        pads_repeated[i] = pads_pressed[i];
        if (held == 0) {
            pads_hold_time[i] = 0;
        } else if (pads_hold_time[i] >= REPEAT_AFTER) {
            pads_hold_time[i] = REPEAT_FROM;
            pads_repeated[i] |= held;
        } else {
            pads_hold_time[i]++;
        }
    }
}
