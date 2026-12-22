/* The end of a race alone against the computer: the place, the prize for it and
 * the coins picked up, which run into the player's money while they count
 * down. Each part of the screen joins in after 20 frames. */
#include "sbk.h"

typedef struct PrizeScreen {
    OBJECT_HEAD(PrizeScreen);
    s16 fade;              /* 0x18: 0 clear, 0xFF solid */
    s16 timer;             /* 0x1A */
    s16 prize;             /* 0x1C: what is left to pay out */
} PrizeScreen;

#define A_BUTTON 0x8000
#define LAST_PLACE 3
#define SOLID 0xFF               /* a fade that has ended */
#ifndef G_RM_XLU_SURF
#endif
#define MONEY riders[0].money /* the first rider's, in G */
#define MONEY_LIMIT 1000000

extern s16 loaded_blocks[];         /* handles of the loaded files; 0x1F the panel pictures */
extern s16 course;           /* the course */
extern s32 buttons_pressed[];         /* buttons newly down, a word for each pad */
extern s32 scene_signal;           /* the race's flags; 0x10 ends the results */
extern Gfx *gfx_next;          /* where the display list goes on */
extern void *front_text_list;         /* draw list: text */
extern void *front_draw_list;         /* draw list: pictures */
extern s16 race_prizes[][4];      /* the prizes: by course, then by place */
extern Gfx flat_dl[];         /* back to the usual colours after a fade */

int sprintf(char *out, const char *format, ...);
void *MemoryAddress(s32 handle);
void SpriteDraw(s16 x, s16 y, void *sheet, u16 image);
void SpriteDrawRecoloured(s16 x, s16 y, void *sheet, u16 image, u16 colour);
void SmallLettersWrite(s16 x, s16 y, char *text, u16 colour);
void DrawQueueAdd();
void ObjectSetUpdate();
s32 SoundPlay(s16 sound, s16 a1);

/*
 * @routine 80057E90 PrizeScreenDrawPlace
 * WHAT IT DOES: Draws the place the player came in at, and the rider.
 * HOW: Four pictures, unless it was the first place. While the screen fades
 *   in they are drawn through the fade.
 * Entry: the object. Exit: nothing.
 */
void PrizeScreenDrawPlace(PrizeScreen *o) {
    if (riders[0].place != 0) {
        if (o->fade != SOLID) {
            gDPPipeSync(gfx_next++);
            gDPSetCombine(gfx_next++, 0x119623, 0xFF2FFFFF);
            gDPSetRenderMode(gfx_next++, G_RM_XLU_SURF, G_RM_XLU_SURF2);
            gDPSetPrimColor(gfx_next++, 0, 0, 0xFF, 0xFF, 0xFF, o->fade);
        }
        SpriteDraw(-0x68, -0x2C, MemoryAddress(loaded_blocks[0x1F]), 0x4D);
        SpriteDraw(-0x42, -0xC, MemoryAddress(loaded_blocks[0x1F]), riders[0].place);
        SpriteDraw(-0x22, 4, MemoryAddress(loaded_blocks[0x1F]), riders[0].place + 0x48);
        SpriteDraw(-0x68, 6, MemoryAddress(loaded_blocks[0x1F]), riders[0].character + 0x91);
        if (o->fade != SOLID) {
            gSPDisplayList(gfx_next++, flat_dl);
        }
    }
}

/*
 * @routine 8005804C PrizeScreenDrawPrize
 * WHAT IT DOES: Draws the prize that is still to be paid out.
 * HOW: Figure by figure, then the picture that follows a sum.
 * Entry: the object. Exit: nothing.
 */
void PrizeScreenDrawPrize(PrizeScreen *o) {
    s32 i;
    s32 x;
    char text[32];

    i = 0;
    sprintf(text, "%5d", o->prize);
    x = 0x20;
    while (1) {
        if (text[i] == 0) {
            break;
        }
        if (text[i] != ' ') {
            SpriteDraw(x, -0x3F, MemoryAddress(loaded_blocks[0x1F]), text[i] - 5);
        }
        x += 8;
        i++;
    }
    SpriteDraw(x, -0x3F, MemoryAddress(loaded_blocks[0x1F]), 0x37);
}

/*
 * @routine 8005812C PrizeScreenDrawCoins
 * WHAT IT DOES: Draws the coins that are still to be paid out.
 * HOW: As the prize. In last place, where they are not paid, in another colour
 *   with a picture over them.
 * Entry: the object. Exit: nothing.
 */
void PrizeScreenDrawCoins(PrizeScreen *o) {
    s32 i;
    s32 x;
    s32 colour;
    char text[32];

    i = 0;
    sprintf(text, "%5d", riders[0].coins);
    x = 0x20;
    if (riders[0].place == LAST_PLACE) {
        colour = 0xD;
    } else {
        colour = 0xC;
    }
    while (1) {
        if (text[i] == 0) {
            break;
        }
        if (text[i] != ' ') {
            SpriteDrawRecoloured(x, -0xF, MemoryAddress(loaded_blocks[0x1F]), text[i] - 5, colour);
        }
        x += 8;
        i++;
    }
    SpriteDrawRecoloured(x, -0xF, MemoryAddress(loaded_blocks[0x1F]), 0x37, colour);
    if (riders[0].place == LAST_PLACE) {
        SpriteDraw(0x18, -0xB, MemoryAddress(loaded_blocks[0x1F]), 0x4E);
    }
}

/*
 * @routine 8005827C PrizeScreenDrawMoney
 * WHAT IT DOES: Draws the player's money.
 * HOW: As the prize.
 * Entry: the object. Exit: nothing.
 */
void PrizeScreenDrawMoney(PrizeScreen *o) {
    s32 i;
    s32 x;
    char text[32];

    i = 0;
    sprintf(text, "%6d", MONEY);
    x = 0x18;
    while (1) {
        if (text[i] == 0) {
            break;
        }
        if (text[i] != ' ') {
            SpriteDraw(x, 0x21, MemoryAddress(loaded_blocks[0x1F]), text[i] - 5);
        }
        x += 8;
        i++;
    }
    SpriteDraw(x, 0x21, MemoryAddress(loaded_blocks[0x1F]), 0x37);
}

/*
 * @routine 80058360 PrizeScreenDrawHeadings
 * WHAT IT DOES: Draws the headings of the three sums.
 * HOW: Through the fade while the screen fades in.
 * Entry: the object. Exit: nothing.
 */
void PrizeScreenDrawHeadings(PrizeScreen *o) {
    if (o->fade != SOLID) {
        gDPPipeSync(gfx_next++);
        gDPSetCombine(gfx_next++, 0x119623, 0xFF2FFFFF);
        gDPSetRenderMode(gfx_next++, G_RM_XLU_SURF, G_RM_XLU_SURF2);
        gDPSetPrimColor(gfx_next++, 0, 0, 0xFF, 0xFF, 0xFF, o->fade);
    }
    SmallLettersWrite(8, -0x48, "-Rank Prize-", 5);
    SmallLettersWrite(0, -0x18, "  -Get Coin-", 5);
    SmallLettersWrite(4, 0x18, "-Total Money-", 5);
    if (o->fade != SOLID) {
        gSPDisplayList(gfx_next++, flat_dl);
    }
}

/*
 * @routine 800584A0 PrizeScreenEnd
 * WHAT IT DOES: Shows the whole prize screen until the race is taken down.
 * HOW: Only draws.
 * Entry: the object. Exit: nothing.
 */
void PrizeScreenEnd(PrizeScreen *o) {
    DrawQueueAdd(&front_draw_list, PrizeScreenDrawPlace, o);
    DrawQueueAdd(&front_draw_list, PrizeScreenDrawPrize, o);
    DrawQueueAdd(&front_draw_list, PrizeScreenDrawCoins, o);
    DrawQueueAdd(&front_draw_list, PrizeScreenDrawMoney, o);
    DrawQueueAdd(&front_text_list, PrizeScreenDrawHeadings, o);
}

/*
 * @routine 80058538 PrizeScreenAwaitButton
 * WHAT IT DOES: Shows the finished sums until the player presses A.
 * HOW: Then sets the flag that ends the results.
 * Entry: the object. Exit: nothing.
 */
void PrizeScreenAwaitButton(PrizeScreen *o) {
    if (buttons_pressed[0] & A_BUTTON) {
        SoundPlay(0x18, 0x32);
        scene_signal |= 0x10;
        ObjectSetUpdate(o, PrizeScreenEnd);
    }
    DrawQueueAdd(&front_draw_list, PrizeScreenDrawPlace, o);
    DrawQueueAdd(&front_draw_list, PrizeScreenDrawPrize, o);
    DrawQueueAdd(&front_draw_list, PrizeScreenDrawCoins, o);
    DrawQueueAdd(&front_draw_list, PrizeScreenDrawMoney, o);
    DrawQueueAdd(&front_text_list, PrizeScreenDrawHeadings, o);
}

/*
 * @routine 80058610 PrizeScreenPay
 * WHAT IT DOES: Pays the prize and the coins out into the player's money.
 * HOW: 8 of each a frame, all that is left once A is pressed; the coins not
 *   in last place. The money stops at 999999. A sound every third frame while
 *   either runs, another when both are done.
 * Entry: the object. Exit: nothing.
 */
void PrizeScreenPay(Object *arg) {
    PrizeScreen *o = (PrizeScreen *)arg;
    s32 counting;

    counting = 0;
    if (o->prize != 0) {
        counting = 1;
    }
    if (o->prize > 8) {
        MONEY += 8;
        o->prize -= 8;
    } else {
        MONEY += o->prize;
        o->prize = 0;
    }
    if (riders[0].place != LAST_PLACE) {
        if (riders[0].coins != 0) {
            counting = 1;
        }
        if (riders[0].coins > 8) {
            MONEY += 8;
            riders[0].coins -= 8;
        } else {
            MONEY += riders[0].coins;
            riders[0].coins = 0;
        }
    }
    if (buttons_pressed[0] & A_BUTTON) {
        MONEY += o->prize;
        if (riders[0].place != LAST_PLACE) {
            MONEY += riders[0].coins;
            riders[0].coins = 0;
        }
        o->prize = 0;
    }
    if (MONEY >= MONEY_LIMIT) {
        MONEY = MONEY_LIMIT - 1;
    }
    if (riders[0].place != LAST_PLACE) {
        if (o->prize == 0 && riders[0].coins == 0) {
            SoundPlay(2, 0x32);
            ObjectSetUpdate(o, PrizeScreenAwaitButton);
        }
    } else {
        if (o->prize == 0) {
            counting = 0;
            SoundPlay(2, 0x32);
            ObjectSetUpdate(o, PrizeScreenAwaitButton);
        }
    }
    if (counting != 0) {
        if (o->timer == 0) {
            o->timer = 2;
            SoundPlay(0x1A, 0x32);
        } else {
            o->timer--;
        }
    }
    DrawQueueAdd(&front_draw_list, PrizeScreenDrawPlace, o);
    DrawQueueAdd(&front_draw_list, PrizeScreenDrawPrize, o);
    DrawQueueAdd(&front_draw_list, PrizeScreenDrawCoins, o);
    DrawQueueAdd(&front_draw_list, PrizeScreenDrawMoney, o);
    DrawQueueAdd(&front_text_list, PrizeScreenDrawHeadings, o);
}

/*
 * @routine 80058880 PrizeScreenShowMoney
 * WHAT IT DOES: Shows all sums, then starts to pay out.
 * HOW: 20 frames.
 * Entry: the object. Exit: nothing.
 */
void PrizeScreenShowMoney(PrizeScreen *o) {
    o->timer--;
    if (o->timer == 0) {
        o->timer = 0;
        ObjectSetUpdate(o, PrizeScreenPay);
    }
    DrawQueueAdd(&front_draw_list, PrizeScreenDrawPlace, o);
    DrawQueueAdd(&front_draw_list, PrizeScreenDrawPrize, o);
    DrawQueueAdd(&front_draw_list, PrizeScreenDrawCoins, o);
    DrawQueueAdd(&front_draw_list, PrizeScreenDrawMoney, o);
    DrawQueueAdd(&front_text_list, PrizeScreenDrawHeadings, o);
}

/*
 * @routine 8005893C PrizeScreenShowCoins
 * WHAT IT DOES: Shows prize and coins, then the money too.
 * HOW: 20 frames, and a sound for the change.
 * Entry: the object. Exit: nothing.
 */
void PrizeScreenShowCoins(PrizeScreen *o) {
    o->timer--;
    if (o->timer == 0) {
        o->timer = 20;
        SoundPlay(0x1A, 0x32);
        ObjectSetUpdate(o, PrizeScreenShowMoney);
    }
    DrawQueueAdd(&front_draw_list, PrizeScreenDrawPlace, o);
    DrawQueueAdd(&front_draw_list, PrizeScreenDrawPrize, o);
    DrawQueueAdd(&front_draw_list, PrizeScreenDrawCoins, o);
    DrawQueueAdd(&front_text_list, PrizeScreenDrawHeadings, o);
}

/*
 * @routine 800589F4 PrizeScreenShowPrize
 * WHAT IT DOES: Shows the prize, then the coins too.
 * HOW: 20 frames, and a sound for the change.
 * Entry: the object. Exit: nothing.
 */
void PrizeScreenShowPrize(PrizeScreen *o) {
    o->timer--;
    if (o->timer == 0) {
        SoundPlay(0x1A, 0x32);
        o->timer = 20;
        ObjectSetUpdate(o, PrizeScreenShowCoins);
    }
    DrawQueueAdd(&front_draw_list, PrizeScreenDrawPlace, o);
    DrawQueueAdd(&front_draw_list, PrizeScreenDrawPrize, o);
    DrawQueueAdd(&front_text_list, PrizeScreenDrawHeadings, o);
}

/*
 * @routine 80058A98 PrizeScreenShowPlace
 * WHAT IT DOES: Shows place and headings, then the prize too.
 * HOW: 20 frames, and a sound for the change.
 * Entry: the object. Exit: nothing.
 */
void PrizeScreenShowPlace(PrizeScreen *o) {
    o->timer--;
    if (o->timer == 0) {
        o->timer = 20;
        SoundPlay(0x1A, 0x32);
        ObjectSetUpdate(o, PrizeScreenShowPrize);
    }
    DrawQueueAdd(&front_draw_list, PrizeScreenDrawPlace, o);
    DrawQueueAdd(&front_text_list, PrizeScreenDrawHeadings, o);
}

/*
 * @routine 80058B20 PrizeScreenFadeIn
 * WHAT IT DOES: Fades place and headings in.
 * HOW: 16 steps.
 * Entry: the object. Exit: nothing.
 */
void PrizeScreenFadeIn(PrizeScreen *o) {
    o->fade += 0x10;
    if (o->fade >= 0x100) {
        o->timer = 20;
        o->fade = SOLID;
        ObjectSetUpdate(o, PrizeScreenShowPlace);
    }
    DrawQueueAdd(&front_draw_list, PrizeScreenDrawPlace, o);
    DrawQueueAdd(&front_text_list, PrizeScreenDrawHeadings, o);
}

/*
 * @routine 80058BAC PrizeScreenInit
 * WHAT IT DOES: Sets up the prize screen.
 * HOW: Looks the prize up by course and place.
 * Entry: the object. Exit: nothing.
 */
void PrizeScreenInit(PrizeScreen *o) {
    o->fade = 0;
    o->prize = race_prizes[0][course * 4 + riders[0].place];
    ObjectSetUpdate(o, PrizeScreenFadeIn);
}
