/* The player's place with the rider's picture, shown once a wait is over. */
#include "sbk.h"

typedef struct PlacePicture {
    OBJECT_HEAD(PlacePicture); /* arg: frames still to wait */
} PlacePicture;

extern s16 loaded_blocks[];         /* handles of the loaded files; 0x1F the panel pictures */
extern void *front_draw_list;         /* draw list: pictures */

void *MemoryAddress(s32 handle);
void SpriteDraw(s16 x, s16 y, void *sheet, u16 image);
void DrawQueueAdd();

/*
 * @routine 8005E5B4 PlacePictureDraw
 * WHAT IT DOES: Draws the place the player is at, and the rider.
 * HOW: Four pictures, for the first place too.
 * Entry: the object. Exit: nothing.
 */
void PlacePictureDraw(PlacePicture *o) {
    SpriteDraw(-0x68, -0x2C, MemoryAddress(loaded_blocks[0x1F]), 0x4D);
    SpriteDraw(-0x42, -0xC, MemoryAddress(loaded_blocks[0x1F]), riders[0].place);
    SpriteDraw(-0x22, 4, MemoryAddress(loaded_blocks[0x1F]), riders[0].place + 0x48);
    SpriteDraw(-0x68, 6, MemoryAddress(loaded_blocks[0x1F]), riders[0].character + 0x91);
}

/*
 * @routine 8005E68C PlacePictureUpdate
 * WHAT IT DOES: Waits, then has the place drawn every frame.
 * HOW: Counts its argument down.
 * Entry: the object. Exit: nothing.
 */
void PlacePictureUpdate(PlacePicture *o) {
    if (o->arg != 0) {
        o->arg--;
    } else {
        DrawQueueAdd(&front_draw_list, PlacePictureDraw, o);
    }
}
