/* The two signs in the middle of the screen that start a race. */
#include "sbk.h"

typedef struct StartSign {
    OBJECT_HEAD(StartSign);
    s16 shrink;   /* 0x18: 0 is full size, 4 is gone */
    u16 wait;     /* 0x1A */
} StartSign;

extern s16 loaded_blocks[];     /* handles of the loaded files */
extern s32 scene_signal;       /* what the race waits for, one bit each */
extern void *front_draw_list;

void *MemoryAddress(s32 handle);
void SpriteDraw(s16 x, s16 y, void *bank, u16 index);
void SpriteDrawShrunk(s16 x, s16 y, void *bank, u16 index, s16 shrink);
void DrawQueueAdd(void **list, void (*draw)(), void *o);
void ObjectFree(void *o);
void ObjectSetUpdate(void *o, void (*update)());
s32 SoundPlay(s16 sound, s16 volume);

/*
 * @routine 80069890 StartSignDrawFirst
 * WHAT IT DOES: Draws the first sign.
 * HOW: Picture 0x3F, shrunk while it opens or closes.
 * Entry: the object. Exit: nothing.
 */
void StartSignDrawFirst(StartSign *o) {
    if (o->shrink != 0) {
        SpriteDrawShrunk(-0x34, -0xC, MemoryAddress(loaded_blocks[28]), 0x3F, o->shrink);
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
        SpriteDrawShrunk(-0x20, -0xC, MemoryAddress(loaded_blocks[28]), 0x40, o->shrink);
    } else {
        SpriteDraw(-0x20, -0xC, MemoryAddress(loaded_blocks[28]), 0x40);
    }
}

/*
 * @routine 80069998 StartSignCloseSecond
 * WHAT IT DOES: Closes the second sign and removes the object.
 * HOW: One step smaller each frame, gone at the fourth.
 * Entry: the object. Exit: nothing.
 */
void StartSignCloseSecond(StartSign *o) {
    o->shrink++;
    if (o->shrink == 4) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, StartSignDrawSecond, o);
    }
}

/*
 * @routine 800699F0 StartSignShowSecond
 * WHAT IT DOES: Opens the second sign, shows it and starts the race.
 * HOW: One step larger each frame; when the wait is over it clears bit 0 of
 *   the race's flags, which holds everybody at the start.
 * Entry: the object. Exit: nothing.
 */
void StartSignShowSecond(StartSign *o) {
    if (o->shrink != 0) {
        o->shrink--;
    }
    if (--o->wait == 0) {
        scene_signal &= ~1;
        ObjectSetUpdate(o, StartSignCloseSecond);
    }
    DrawQueueAdd(&front_draw_list, StartSignDrawSecond, o);
}

/*
 * @routine 80069A78 StartSignCloseFirst
 * WHAT IT DOES: Closes the first sign and goes over to the second.
 * HOW: One step smaller each frame; at the fourth comes sound 0x4C and the
 *   second sign for 20 frames.
 * Entry: the object. Exit: nothing.
 */
void StartSignCloseFirst(StartSign *o) {
    o->shrink++;
    if (o->shrink == 4) {
        SoundPlay(0x4C, 0x5A);
        o->wait = 20;
        ObjectSetUpdate(o, StartSignShowSecond);
    }
    DrawQueueAdd(&front_draw_list, StartSignDrawFirst, o);
}

/*
 * @routine 80069AF0 StartSignShowFirst
 * WHAT IT DOES: Opens the first sign and shows it.
 * HOW: One step larger each frame; closes it when the wait is over.
 * Entry: the object. Exit: nothing.
 */
void StartSignShowFirst(StartSign *o) {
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
 * HOW: Then sound 0x4B and the sign, for 60 frames.
 * Entry: the object. Exit: nothing.
 */
void StartSignWait(StartSign *o) {
    if (--o->wait == 0) {
        SoundPlay(0x4B, 0x5A);
        o->shrink = 4;
        o->wait = 60;
        ObjectSetUpdate(o, StartSignShowFirst);
    }
}

/*
 * @routine 80069BC0 StartSignsInit
 * WHAT IT DOES: Sets up the start signs.
 * HOW: Twenty frames pass before the first one.
 * Entry: the object. Exit: nothing.
 */
void StartSignsInit(StartSign *o) {
    o->wait = 20;
    ObjectSetUpdate(o, StartSignWait);
}
