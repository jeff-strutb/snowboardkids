/* The flash over an item's box in the race's display. */
#include "sbk.h"

#define FILE_ICONS 31
#define FIRST_IMAGE 0x5C
#define PALETTE_1 0x1D
#define PALETTE_2 0x1E

typedef struct ItemFlash {
    OBJECT_HEAD(ItemFlash);
    s16 x;
    s16 y;
    u16 age;
    u8 pad1E[2];
    u8 view;     /* whose part of the screen */
    u8 large;
    u8 second;   /* which of two palettes */
} ItemFlash;

extern s16 loaded_blocks[];                /* the loaded files' handles */
extern u8 view_number;                   /* the view being drawn */
extern void *view_front_draw_list;

void *MemoryAddress(s32 handle);
void SpriteDrawRecoloured(s16 x, s16 y, void *file, u16 index, s32 palette);
void SpriteDrawShrunkRecoloured(s16 x, s16 y, void *file, u16 index, u16 palette, u16 scale);
void DrawQueueAdd(void **layer, void (*draw)(), void *o);
void ObjectFree(void *o);
void ObjectSetUpdate(void *o, void (*update)());
void *ObjectMakeRaw(void (*update)(), u16 pool, s32 priority);

/*
 * @routine 8005019C ItemFlashDraw
 * WHAT IT DOES: Draws the flash, in its own rider's view only.
 * HOW: Two frames to an image. The large one starts 8 further up and left.
 * Entry: the flash. Exit: nothing.
 */
void ItemFlashDraw(ItemFlash *o) {
    if (o->view == view_number) {
        if (o->large == 0) {
            if (o->second == 0) {
                SpriteDrawRecoloured(o->x, o->y, MemoryAddress(loaded_blocks[FILE_ICONS]), (o->age >> 1) + FIRST_IMAGE, PALETTE_1);
            } else {
                SpriteDrawRecoloured(o->x, o->y, MemoryAddress(loaded_blocks[FILE_ICONS]), (o->age >> 1) + FIRST_IMAGE, PALETTE_2);
            }
        } else {
            if (o->second == 0) {
                SpriteDrawShrunkRecoloured(o->x - 8, o->y - 8, MemoryAddress(loaded_blocks[FILE_ICONS]), (o->age >> 1) + FIRST_IMAGE, PALETTE_1, 1);
            } else {
                SpriteDrawShrunkRecoloured(o->x - 8, o->y - 8, MemoryAddress(loaded_blocks[FILE_ICONS]), (o->age >> 1) + FIRST_IMAGE, PALETTE_2, 1);
            }
        }
    }
}

/*
 * @routine 80050340 ItemFlashUpdate
 * WHAT IT DOES: Runs the flash for sixteen frames.
 * HOW: Counts its age. It goes on in a pause.
 * Entry: the flash. Exit: nothing.
 */
void ItemFlashUpdate(ItemFlash *o) {
    o->age++;
    if (o->age >= 16) {
        ObjectFree(o);
        return;
    }
    DrawQueueAdd(&view_front_draw_list, ItemFlashDraw, o);
}

/*
 * @routine 80050398 ItemFlashInit
 * WHAT IT DOES: Starts the flash.
 * HOW: Age -1, which its first frame makes 0.
 * Entry: the flash. Exit: nothing.
 */
void ItemFlashInit(ItemFlash *o) {
    o->age = 0xFFFF;
    ItemFlashUpdate(o);
    ObjectSetUpdate(o, ItemFlashUpdate);
}

/*
 * @routine 800503D0 ItemFlashMake
 * WHAT IT DOES: Makes a flash over an item's box.
 * HOW: The place is the box's middle.
 * Entry: the place on the screen, the view, whether it is the large one, which
 *   of two palettes. Exit: nothing.
 */
void ItemFlashMake(s32 x, s32 y, s16 view, s16 large, s16 second) {
    ItemFlash *o;

    o = ObjectMakeRaw(ItemFlashInit, 5, 3);
    if (o != NULL) {
        o->x = x - 8;
        o->y = y - 8;
        o->view = view;
        o->large = large;
        o->second = second;
    }
}
