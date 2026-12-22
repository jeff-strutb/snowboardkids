/* The twinkle on the title. */
#include "sbk.h"

#define FILE_MENU 6

typedef struct Twinkle {
    OBJECT_HEAD(Twinkle); /* arg: which place */
    s16 x;
    s16 y;
} Twinkle;

extern s16 loaded_blocks[];      /* the loaded files' handles */
extern u8 twinkle_images[];       /* the images of the twinkling, one after another */
extern s16 twinkle_places[];      /* its places, x and y; there is one */
extern s16 frame_counter;        /* counts frames */
extern void *front_draw_list;

void *MemoryAddress(s32 handle);
void SpriteDraw(s16 x, s16 y, void *file, u16 index);
void DrawQueueAdd(void **layer, void (*draw)(), void *o);
void ObjectSetUpdate(void *o, void (*update)());

/*
 * @routine 80054644 TitleTwinkleDraw
 * WHAT IT DOES: Draws the picture, at rest for 32 frames and twinkling for 32.
 * HOW: Twinkling, two frames to an image.
 * Entry: the object. Exit: nothing.
 */
void TitleTwinkleDraw(Twinkle *o) {
    if ((frame_counter & 0x3E) > 0x1E) {
        SpriteDraw(o->x, o->y, MemoryAddress(loaded_blocks[FILE_MENU]), 1);
    } else {
        SpriteDraw(o->x, o->y, MemoryAddress(loaded_blocks[FILE_MENU]), twinkle_images[(frame_counter & 0x1E) >> 1]);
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
