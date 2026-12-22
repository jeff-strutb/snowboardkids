/* The end of a time attack: the lap time just ridden beside the course's five
 * best. The first routine draws any time and serves the fan chase and the
 * records screen as well. */
#include "sbk.h"
#include "save.h"

typedef struct LapScreen {
    OBJECT_HEAD(LapScreen);    /* arg: the new record's place, 5 or more none */
    s16 title_fade;            /* 0x18: 0 clear, 0xFF solid */
    s16 time_fade;             /* 0x1A */
    s16 timer;                 /* 0x1C */
} LapScreen;

#define A_BUTTON 0x8000
#define SOLID 0xFF               /* a fade that has ended */
#ifndef G_RM_XLU_SURF
#endif

extern s16 loaded_blocks[];         /* handles of the loaded files; 0x1F the panel pictures */
extern s16 course;           /* the course */
extern RaceTime clock_up;          /* the clock that counts up */
extern s32 buttons_pressed[];         /* buttons newly down, a word for each pad */
extern s32 scene_signal;           /* the race's flags; 0x10 ends the results */
extern Gfx *gfx_next;          /* where the display list goes on */
extern void *front_text_list;         /* draw list: text */
extern void *front_draw_list;         /* draw list: pictures */
extern s16 frames_built;           /* counts frames */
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
 * @routine 80059A04 LapScreenDrawTime
 * WHAT IT DOES: Draws a time as minutes, seconds and hundredths.
 * HOW: Two figures each, eight dots apart, with a mark after the first two pairs.
 *   The sheet holds the figures at their character less 5.
 * Entry: the time, where, and the colours. Exit: nothing.
 */
void LapScreenDrawTime(RaceTime *time, s32 x, s32 y, s32 colour) {
    s32 i;
    char text[100];

    sprintf(text, "%2.2d", time->minutes);
    for (i = 0; i < 2; i++) {
        SpriteDrawRecoloured(x, y, MemoryAddress(loaded_blocks[0x1F]), text[i] - 5, colour);
        x += 8;
    }
    SpriteDrawRecoloured(x, y, MemoryAddress(loaded_blocks[0x1F]), 0x36, colour);
    x += 8;
    sprintf(text, "%2.2d", time->seconds);
    for (i = 0; i < 2; i++) {
        SpriteDrawRecoloured(x, y, MemoryAddress(loaded_blocks[0x1F]), text[i] - 5, colour);
        x += 8;
    }
    SpriteDrawRecoloured(x, y, MemoryAddress(loaded_blocks[0x1F]), 0x35, colour);
    x += 8;
    sprintf(text, "%2.2d", time->fraction >> 8);
    for (i = 0; i < 2; i++) {
        SpriteDrawRecoloured(x, y, MemoryAddress(loaded_blocks[0x1F]), text[i] - 5, colour);
        x += 8;
    }
}

/*
 * @routine 80059C34 LapScreenDrawBest
 * WHAT IT DOES: Draws the course's five best laps with rider and board.
 * HOW: The new one, if it is among them, blinks in a colour of its own; the first
 *   three have another than the rest.
 * Entry: the object. Exit: nothing.
 */
void LapScreenDrawBest(LapScreen *o) {
    s32 i;
    s32 y;

    y = -0x50;
    for (i = 0; i < 5; i++) {
        SpriteDraw(-8, y, MemoryAddress(loaded_blocks[0x1F]), i + 0x77);
        if (i == o->arg && (frames_built & 1)) {
            LapScreenDrawTime(&save_records[0].trial_times[course][i], 0x10, y, 0x10);
        } else if (i < 3) {
            LapScreenDrawTime(&save_records[0].trial_times[course][i], 0x10, y, 0xC);
        } else {
            LapScreenDrawTime(&save_records[0].trial_times[course][i], 0x10, y, 0xD);
        }
        SpriteDraw(0x58, y, MemoryAddress(loaded_blocks[0x1F]), (save_records[0].trial_riders[course][i] & 7) + 0x51);
        SpriteDraw(0x6C, y, MemoryAddress(loaded_blocks[0x1F]), (save_records[0].trial_riders[course][i] >> 3) + 0x7C);
        y += 0x20;
    }
}

/*
 * @routine 80059E5C LapScreenDrawLap
 * WHAT IT DOES: Draws the lap time just ridden.
 * HOW: Through its own fade while that lasts.
 * Entry: the object. Exit: nothing.
 */
void LapScreenDrawLap(LapScreen *o) {
    if (o->time_fade != SOLID) {
        gDPPipeSync(gfx_next++);
        gDPSetCombine(gfx_next++, 0x119623, 0xFF2FFFFF);
        gDPSetRenderMode(gfx_next++, G_RM_XLU_SURF, G_RM_XLU_SURF2);
        gDPSetPrimColor(gfx_next++, 0, 0, 0xFF, 0xFF, 0xFF, o->time_fade);
    }
    LapScreenDrawTime(&clock_up, -0x6C, -0x30, 0xC);
    if (o->time_fade != SOLID) {
        gSPDisplayList(gfx_next++, flat_dl);
    }
}

/*
 * @routine 80059F6C LapScreenDrawHeading
 * WHAT IT DOES: Draws the heading.
 * HOW: Through its own fade while that lasts.
 * Entry: the object. Exit: nothing.
 */
void LapScreenDrawHeading(LapScreen *o) {
    if (o->title_fade != SOLID) {
        gDPPipeSync(gfx_next++);
        gDPSetCombine(gfx_next++, 0x119623, 0xFF2FFFFF);
        gDPSetRenderMode(gfx_next++, G_RM_XLU_SURF, G_RM_XLU_SURF2);
        gDPSetPrimColor(gfx_next++, 0, 0, 0xFF, 0xFF, 0xFF, o->title_fade);
    }
    SmallLettersWrite(-0x74, -0x3C, "-Lap Time-", 5);
    if (o->title_fade != SOLID) {
        gSPDisplayList(gfx_next++, flat_dl);
    }
}

/*
 * @routine 8005A07C LapScreenEnd
 * WHAT IT DOES: Shows the whole screen until the race is taken down.
 * HOW: Only draws.
 * Entry: the object. Exit: nothing.
 */
void LapScreenEnd(LapScreen *o) {
    DrawQueueAdd(&front_draw_list, LapScreenDrawLap, o);
    DrawQueueAdd(&front_draw_list, LapScreenDrawBest, o);
    DrawQueueAdd(&front_text_list, LapScreenDrawHeading, o);
}

/*
 * @routine 8005A0E0 LapScreenAwaitButton
 * WHAT IT DOES: Shows the whole screen until the player presses A.
 * HOW: Then sets the flag that ends the results.
 * Entry: the object. Exit: nothing.
 */
void LapScreenAwaitButton(LapScreen *o) {
    if (buttons_pressed[0] & A_BUTTON) {
        scene_signal |= 0x10;
        SoundPlay(0x18, 0x32);
        ObjectSetUpdate(o, LapScreenEnd);
    }
    DrawQueueAdd(&front_draw_list, LapScreenDrawLap, o);
    DrawQueueAdd(&front_draw_list, LapScreenDrawBest, o);
    DrawQueueAdd(&front_text_list, LapScreenDrawHeading, o);
}

/*
 * @routine 8005A184 LapScreenShowLap
 * WHAT IT DOES: Shows heading and time, then the best laps too.
 * HOW: 30 frames.
 * Entry: the object. Exit: nothing.
 */
void LapScreenShowLap(LapScreen *o) {
    o->timer--;
    if (o->timer == 0) {
        ObjectSetUpdate(o, LapScreenAwaitButton);
    }
    DrawQueueAdd(&front_draw_list, LapScreenDrawLap, o);
    DrawQueueAdd(&front_text_list, LapScreenDrawHeading, o);
}

/*
 * @routine 8005A1FC LapScreenFadeLapIn
 * WHAT IT DOES: Fades the lap time in.
 * HOW: 16 steps.
 * Entry: the object. Exit: nothing.
 */
void LapScreenFadeLapIn(LapScreen *o) {
    o->time_fade += 0x10;
    if (o->time_fade >= 0x100) {
        o->timer = 30;
        o->time_fade = SOLID;
        ObjectSetUpdate(o, LapScreenShowLap);
    }
    DrawQueueAdd(&front_draw_list, LapScreenDrawLap, o);
    DrawQueueAdd(&front_text_list, LapScreenDrawHeading, o);
}

/*
 * @routine 8005A288 LapScreenFadeHeadingIn
 * WHAT IT DOES: Fades the heading in.
 * HOW: 16 steps.
 * Entry: the object. Exit: nothing.
 */
void LapScreenFadeHeadingIn(LapScreen *o) {
    o->title_fade += 0x10;
    if (o->title_fade >= 0x100) {
        o->title_fade = SOLID;
        ObjectSetUpdate(o, LapScreenFadeLapIn);
    }
    DrawQueueAdd(&front_text_list, LapScreenDrawHeading, o);
}

/*
 * @routine 8005A2F0 LapScreenInit
 * WHAT IT DOES: Sets up the screen.
 * HOW: Starts with both fades clear.
 * Entry: the object. Exit: nothing.
 */
void LapScreenInit(LapScreen *o) {
    o->title_fade = 0;
    o->time_fade = 0;
    ObjectSetUpdate(o, LapScreenFadeHeadingIn);
}
