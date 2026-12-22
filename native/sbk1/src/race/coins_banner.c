/* The banner that slides in with the coins a rider has just been given. */
#include "sbk.h"

typedef struct CoinsBanner {
    OBJECT_HEAD(CoinsBanner);
    u16 wait;      /* ticks */
    s32 x;
    s32 y;
    s32 step;      /* a console's frame */
    s32 coins;
    s8 rider;
} CoinsBanner;
OBJECT_FITS(CoinsBanner);

#define DISPLAY_IMAGES 31 /* in the list of loaded files */
#define PLATE_IMAGE 139
#define COIN_SIGN_IMAGE 55
#define DIGITS 4

extern u8 player_count;                     /* how the screen is split */
extern u8 net_race;                        /* and in such a one it is not */
extern u8 view_number;                     /* the view being drawn */

/*
 * @routine 80060D10 CoinsBannerDraw
 * WHAT IT DOES: Draws the banner in its rider's view.
 * HOW: The plate, four digits 8 apart with blanks left out, and the sign after
 *   them. A digit's picture is its character less 5.
 * Entry: the banner. Exit: nothing.
 */
void CoinsBannerDraw(CoinsBanner *o) {
    s32 i;
    char text[32];

    if (view_number == o->rider) {
        SpriteDraw(o->x - 52, o->y - 8, MemoryAddress(loaded_blocks[DISPLAY_IMAGES]), PLATE_IMAGE);
        sprintf(text, "%4d", o->coins);
        for (i = 0; i < DIGITS; i++) {
            if (text[i] != ' ') {
                SpriteDrawRecoloured(o->x + i * 8 + 4, o->y - 8, MemoryAddress(loaded_blocks[DISPLAY_IMAGES]), text[i] - 5, 14);
            }
        }
        SpriteDrawRecoloured(o->x + i * 8 + 4, o->y - 8, MemoryAddress(loaded_blocks[DISPLAY_IMAGES]), COIN_SIGN_IMAGE, 14);
    }
}

/*
 * @routine 80060E7C CoinsBannerSlideOut
 * WHAT IT DOES: Slides the banner out to the right, then is done.
 * HOW: Four faster in each of the console's frames, until the step is 56.
 * Entry: the banner. Exit: nothing.
 */
void CoinsBannerSlideOut(CoinsBanner *o) {
    o->x += TickStep(o->step) - TickRest(4);
    o->step += TickStep(4);
    if (o->step == 56) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&view_front_draw_list, CoinsBannerDraw, o);
    }
}

/*
 * @routine 80060EDC CoinsBannerStand
 * WHAT IT DOES: Lets the banner stand.
 * HOW: Counts wait down, then slides it out.
 * Entry: the banner. Exit: nothing.
 */
void CoinsBannerStand(CoinsBanner *o) {
    o->wait--;
    if (o->wait == 0) {
        ObjectSetUpdate(o, CoinsBannerSlideOut);
    }
    DrawQueueAdd(&view_front_draw_list, CoinsBannerDraw, o);
}

/*
 * @routine 80060F38 CoinsBannerSlideIn
 * WHAT IT DOES: Slides the banner in from the right.
 * HOW: Four slower in each of the console's frames; at rest it stands for a
 *   second and a half.
 * Entry: the banner. Exit: nothing.
 */
void CoinsBannerSlideIn(CoinsBanner *o) {
    o->x -= TickStep(o->step) - TickRest(-4);
    o->step -= TickStep(4);
    if (o->step == 0) {
        o->wait = TICKS(45);
        ObjectSetUpdate(o, CoinsBannerStand);
    }
    DrawQueueAdd(&view_front_draw_list, CoinsBannerDraw, o);
}

/*
 * @routine 80060FA4 CoinsBannerInit
 * WHAT IT DOES: Sets the banner up, if its rider has a view of his own.
 * HOW: Off to the right; higher up when there are two views.
 * Entry: the banner. Exit: nothing.
 */
void CoinsBannerInit(CoinsBanner *o) {
    if (views[o->rider].active != 0) {
        if (player_count == 1 || net_race != 0) {
            o->y = -36;
        } else {
            o->y = -22;
        }
        o->step = 56;
        o->x = 420;
        ObjectSetUpdate(o, CoinsBannerSlideIn);
    } else {
        ObjectFree(o);
    }
}

/*
 * @routine 80061034 CoinsBannerMake
 * WHAT IT DOES: Shows a rider how many coins he got.
 * HOW: Makes the banner, priority 0x64.
 * Entry: the coins, the rider's number. Exit: nothing.
 */
void CoinsBannerMake(s32 coins, s16 rider) {
    CoinsBanner *o;

    o = (CoinsBanner *)ObjectMake(CoinsBannerInit, 0, 0x64);
    if (o != NULL) {
        o->coins = coins;
        o->rider = rider;
    }
}
