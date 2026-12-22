/* The large snowflakes that fall behind the menus. */
#include "sbk.h"

#define FILE_SNOWFLAKES 42
#define FIRST_IMAGE 2
#define FLAKE_TOP -0x780      /* places are in sixteenths of a dot */
#define FLAKE_BOTTOM 0x6E0

typedef struct Flake {
    OBJECT_HEAD(Flake); /* arg: the view it falls in */
    s16 x;
    s16 y;
    s16 image;
    s16 width;                /* how wide it swings, beyond 0x30 */
    s16 speed;                /* sideways */
    s16 fall;
    s16 angle;                /* where in its swing; or which way it speeds up */
    s16 wait;                 /* frames left of speeding up */
    u16 size;
    s16 palette;
} Flake;

extern s16 loaded_blocks[];      /* the loaded files' handles */
extern u8 view_number;         /* the view being drawn */
extern void *view_front_draw_list;

s32 RandomDraw(void);
void *MemoryAddress(s32 handle);
void SheetSpriteDraw(s16 x, s16 y, void *file, u16 index, s32 width, s32 height, s32 flip, s32 palette);
void DrawQueueAdd(void **layer, void (*draw)(), void *o);
void ObjectFree(void *o);
void ObjectSetUpdate(void *o, void (*update)());
s16 Sine(s16 angle);

/*
 * @routine 80053660 MenuSnowDraw
 * WHAT IT DOES: Draws a snowflake, in its own view only.
 * HOW: One of four images, scaled to its size, in one of five palettes.
 * Entry: the flake. Exit: nothing.
 */
void MenuSnowDraw(Flake *o) {
    if (view_number == o->arg) {
        SheetSpriteDraw(o->x >> 4, o->y >> 4, MemoryAddress(loaded_blocks[FILE_SNOWFLAKES]), o->image + FIRST_IMAGE, o->size, o->size, 0, o->palette + 2);
    }
}

/*
 * @routine 800536F4 MenuSnowDrift
 * WHAT IT DOES: Runs a flake that drifts from side to side at random, until it
 *   is below the screen.
 * HOW: It speeds up one way for a random time, then slows until it stands, and
 *   goes the other way.
 * Entry: the flake. Exit: nothing.
 */
void MenuSnowDrift(Flake *o) {
    o->image = (o->image + 1) & 3;
    if (o->angle >= 0) {
        if (o->wait != 0) {
            o->speed += 4;
            o->wait--;
        } else {
            o->speed -= 4;
            if (o->speed == 0) {
                o->wait = (RandomDraw() & 0x1F) + 0x10;
                o->angle = -1;
            }
        }
    } else {
        if (o->wait != 0) {
            o->speed -= 4;
            o->wait--;
        } else {
            o->speed += 4;
            if (o->speed == 0) {
                o->wait = (RandomDraw() & 0x1F) + 0x10;
                o->angle = 1;
            }
        }
    }
    o->x += o->speed;
    o->y += o->fall;
    if (o->y > FLAKE_BOTTOM) {
        ObjectFree(o);
        return;
    }
    DrawQueueAdd(&view_front_draw_list, MenuSnowDraw, o);
}

/*
 * @routine 80053858 MenuSnowSwing
 * WHAT IT DOES: Runs a flake that swings evenly, until it is below the screen.
 * HOW: Its sideways speed is a sine. Each time the sine is 0 it gets another
 *   width by chance.
 * Entry: the flake. Exit: nothing.
 */
void MenuSnowSwing(Flake *o) {
    o->image = (o->image + 1) & 3;
    o->y += o->fall;
    o->angle = (o->angle + 0x20) & 0xFFF;
    o->x += Sine(o->angle) * (o->width + 0x30) / 0x1000;
    if (o->angle == 0 || o->angle == 0x800) {
        o->width = RandomDraw() & 0xF;
    }
    if (o->y > FLAKE_BOTTOM) {
        ObjectFree(o);
        return;
    }
    DrawQueueAdd(&view_front_draw_list, MenuSnowDraw, o);
}

/*
 * @routine 8005393C MenuSnowInit
 * WHAT IT DOES: Starts a flake above the screen, of one kind or the other.
 * HOW: Place, size, speed and palette come by chance; large ones fall faster.
 *   Of the drifting kind none ever starts speeding to the right: its way is 0
 *   or -1, so the test for more than 0 always fails.
 * Entry: the flake. Exit: nothing.
 */
void MenuSnowInit(Flake *o) {
    switch (RandomDraw() & 1) {
    case 0:
        o->x = (RandomDraw() - 0x80) << 4;
        o->y = FLAKE_TOP;
        o->width = RandomDraw() & 0xF;
        o->angle = (u16)(RandomDraw() << 4) & 0xFFFF;
        if (RandomDraw() & 1) {
            o->size = 0x20;
            o->fall = (RandomDraw() & 7) + 0x40;
        } else {
            o->size = 0x1B;
            o->fall = (RandomDraw() & 7) + 0x20;
        }
        o->palette = RandomDraw() % 5;
        ObjectSetUpdate(o, MenuSnowSwing);
        break;
    case 1:
        o->x = (RandomDraw() - 0x80) << 4;
        o->y = FLAKE_TOP;
        o->width = (RandomDraw() & 0x1F) - 0xF;
        o->angle = (u16)(RandomDraw() << 4) & 0xFFFF;
        if (RandomDraw() & 1) {
            o->size = 0x20;
            o->fall = (RandomDraw() & 7) + 0x3C;
        } else {
            o->size = 0x1B;
            o->fall = (RandomDraw() & 7) + 0x22;
        }
        o->palette = RandomDraw() % 5;
        o->angle = (RandomDraw() & 1) - 1;
        if (o->angle > 0) {
            o->speed = (RandomDraw() << 3) & 0xF;
        } else {
            o->speed = (RandomDraw() * -8) & 0xF;
        }
        o->wait = RandomDraw() & 0xF;
        ObjectSetUpdate(o, MenuSnowDrift);
        break;
    }
}
