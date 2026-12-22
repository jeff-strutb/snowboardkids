/* The twinkle on the title. */
#include "sbk.h"

#define SLOT_MENU 6

typedef struct Twinkle {
    OBJECT_HEAD(Twinkle); /* arg: which place */
    s16 x;
    s16 y;
} Twinkle;
OBJECT_FITS(Twinkle);

extern u8 twinkle_images[];       /* the images of the twinkling, one after another */
extern s16 twinkle_places[];      /* its places, x and y; there is one */
extern s16 frame_counter;        /* counts ticks */

/*
 * @routine 80054644 TitleTwinkleDraw
 * WHAT IT DOES: Draws the picture, at rest for 32 frames and twinkling for 32.
 * HOW: Twinkling, two of the console's frames to an image.
 * Entry: the object. Exit: nothing.
 */
void TitleTwinkleDraw(Twinkle *o) {
    if ((FRAMES(frame_counter) & 0x3E) > 0x1E) {
        SpriteDraw(o->x, o->y, MemoryAddress(loaded_blocks[SLOT_MENU]), 1);
    } else {
        SpriteDraw(o->x, o->y, MemoryAddress(loaded_blocks[SLOT_MENU]), twinkle_images[(FRAMES(frame_counter) & 0x1E) >> 1]);
    }
}

/*
 * @routine 800546E4 TitleTwinkleUpdate
 * WHAT IT DOES: Keeps the picture on the screen.
 * HOW: Asks to be drawn each frame.
 * Entry: the object. Exit: nothing.
 */
void TitleTwinkleUpdate(Twinkle *o) {
    DrawQueueAdd(&front_draw_list, TitleTwinkleDraw, o);
}

/*
 * @routine 80054714 TitleTwinkleInit
 * WHAT IT DOES: Starts it at its place.
 * HOW: Looks the place up by arg.
 * Entry: the object. Exit: nothing.
 */
void TitleTwinkleInit(Twinkle *o) {
    o->x = twinkle_places[o->arg * 2];
    o->y = twinkle_places[o->arg * 2 + 1];
    ObjectSetUpdate(o, TitleTwinkleUpdate);
}
