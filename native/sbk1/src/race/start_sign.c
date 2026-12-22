/* The two signs in the middle of the screen that start a race. */
#include "sbk.h"

typedef struct StartSign {
    OBJECT_HEAD(StartSign);
    s16 shrink;   /* in ticks: 0 is full size, TICKS(4) is gone */
    u16 wait;     /* ticks */
} StartSign;
OBJECT_FITS(StartSign);

extern s32 scene_signal;       /* what the race waits for, one bit each */

/* The controls on a screen that is touched are there from the first sign on, for one who rides
 * himself; the first rider tells it once he is off (RiderInputRead). */
static void ControlsShow(void) {
    if (riders[0].run_playing == 0) {
        MachineScene(SCENE_RIDES);
        MachineHolds(riders[0].shot_count != 0 || riders[0].shots_left != 0, riders[0].item != 0);
    }
}

/*
 * @routine 80069890 StartSignDrawFirst
 * WHAT IT DOES: Draws the first sign.
 * HOW: Picture 0x3F, shrunk while it opens or closes.
 * Entry: the object. Exit: nothing.
 */
void StartSignDrawFirst(StartSign *o) {
    if (o->shrink != 0) {
        SpriteDrawShrunk(-0x34, -0xC, MemoryAddress(loaded_blocks[28]), 0x3F, FRAMES(o->shrink));
    } else {
        SpriteDraw(-0x34, -0xC, MemoryAddress(loaded_blocks[28]), 0x3F);
    }
}

/*
 * @routine 80069914 StartSignDrawSecond
 * WHAT IT DOES: Draws the second sign.
 * HOW: Picture 0x40, shrunk while it opens or closes.
 * Entry: the object. Exit: nothing.
 */
void StartSignDrawSecond(StartSign *o) {
    if (o->shrink != 0) {
        SpriteDrawShrunk(-0x20, -0xC, MemoryAddress(loaded_blocks[28]), 0x40, FRAMES(o->shrink));
    } else {
        SpriteDraw(-0x20, -0xC, MemoryAddress(loaded_blocks[28]), 0x40);
    }
}

/*
 * @routine 80069998 StartSignCloseSecond
 * WHAT IT DOES: Closes the second sign and removes the object.
 * HOW: Smaller each tick, gone after four of the console's frames.
 * Entry: the object. Exit: nothing.
 */
void StartSignCloseSecond(StartSign *o) {
    o->shrink++;
    if (o->shrink == TICKS(4)) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, StartSignDrawSecond, o);
    }
}

/*
 * @routine 800699F0 StartSignShowSecond
 * WHAT IT DOES: Opens the second sign, shows it and starts the race.
 * HOW: Larger each tick; when the wait is over it clears bit 0 of
 *   the race's flags, which holds everybody at the start. That is done in the tick that
 *   ends one of the console's frames, so that the riders set off with a whole one.
 * Entry: the object. Exit: nothing.
 */
void StartSignShowSecond(StartSign *o) {
    ControlsShow();
    if (o->shrink != 0) {
        o->shrink--;
    }
    if (o->wait != 0) {
        o->wait--;
    }
    if (o->wait == 0 && TICK_LAST) {
        scene_signal &= ~1;
        ObjectSetUpdate(o, StartSignCloseSecond);
    }
    DrawQueueAdd(&front_draw_list, StartSignDrawSecond, o);
}

/*
 * @routine 80069A78 StartSignCloseFirst
 * WHAT IT DOES: Closes the first sign and goes over to the second.
 * HOW: Smaller each tick; after four of the console's frames comes sound 0x4C
 *   and the second sign, for two thirds of a second.
 * Entry: the object. Exit: nothing.
 */
void StartSignCloseFirst(StartSign *o) {
    ControlsShow();
    o->shrink++;
    if (o->shrink == TICKS(4)) {
        SoundPlay(0x4C, 0x5A);
        o->wait = TICKS(20);
        ObjectSetUpdate(o, StartSignShowSecond);
    }
    DrawQueueAdd(&front_draw_list, StartSignDrawFirst, o);
}

/*
 * @routine 80069AF0 StartSignShowFirst
 * WHAT IT DOES: Opens the first sign and shows it.
 * HOW: Larger each tick; closes it when the wait is over.
 * Entry: the object. Exit: nothing.
 */
void StartSignShowFirst(StartSign *o) {
    ControlsShow();
    if (o->shrink != 0) {
        o->shrink--;
    }
    if (--o->wait == 0) {
        ObjectSetUpdate(o, StartSignCloseFirst);
    }
    DrawQueueAdd(&front_draw_list, StartSignDrawFirst, o);
}

/*
 * @routine 80069B60 StartSignWait
 * WHAT IT DOES: Waits a little before the first sign.
 * HOW: Then sound 0x4B and the sign, for two seconds.
 * Entry: the object. Exit: nothing.
 */
void StartSignWait(StartSign *o) {
    if (--o->wait == 0) {
        SoundPlay(0x4B, 0x5A);
        o->shrink = TICKS(4);
        o->wait = TICKS(60);
        ObjectSetUpdate(o, StartSignShowFirst);
    }
}

/*
 * @routine 80069BC0 StartSignsInit
 * WHAT IT DOES: Sets up the start signs.
 * HOW: Two thirds of a second pass before the first one.
 * Entry: the object. Exit: nothing.
 */
void StartSignsInit(StartSign *o) {
    o->wait = TICKS(20);
    ObjectSetUpdate(o, StartSignWait);
}
