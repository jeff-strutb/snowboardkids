/* The end of a race between players: the four riders by place, each with the
 * races won so far and whose rider it is. */
#include "sbk.h"

typedef struct Standings {
    OBJECT_HEAD(Standings);
    s16 fade;              /* 0x18: 0 clear, 0xFF solid */
    s16 timer;             /* 0x1A */
    s8 order[4];           /* 0x1C: the rider at each place, -1 not in yet */
} Standings;

#define A_BUTTON 0x8000
#define FINISHED 0x40
#define SOLID 0xFF               /* a fade that has ended */
#ifndef G_RM_XLU_SURF
#endif
#define WINS(rider) riders[rider].races_won

extern s16 loaded_blocks[];         /* handles of the loaded files; 0x1F the panel pictures */
extern u8 player_count;            /* how many players */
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
void SpriteDrawFullPalette(s16 x, s16 y, void *sheet, u16 image);
void SmallLettersWrite(s16 x, s16 y, char *text, u16 colour);
void DrawQueueAdd();
void ObjectSetUpdate();
s32 SoundPlay(s16 sound, s16 a1);

/*
 * @routine 80058C00 StandingsDrawPictures
 * WHAT IT DOES: Draws the riders by place: number, ending, portrait and frame.
 * HOW: Four pictures for each place that has a rider, laid out in two columns;
 *   through the fade while the screen fades in.
 * Entry: the object. Exit: nothing.
 */
void StandingsDrawPictures(Standings *o) {
    if (o->fade != SOLID) {
        gDPPipeSync(gfx_next++);
        gDPSetCombine(gfx_next++, 0x119623, 0xFF2FFFFF);
        gDPSetRenderMode(gfx_next++, G_RM_XLU_SURF, G_RM_XLU_SURF2);
        gDPSetPrimColor(gfx_next++, 0, 0, 0xFF, 0xFF, 0xFF, o->fade);
    }
    if (o->order[0] != -1) {
        SpriteDraw(-0x88, -0x50, MemoryAddress(loaded_blocks[0x1F]), 0);
        SpriteDraw(-0x68, -0x40, MemoryAddress(loaded_blocks[0x1F]), 0x48);
        SpriteDrawFullPalette(-0x54, -0x50, MemoryAddress(loaded_blocks[0x1F]), riders[o->order[0]].character + 0x41);
        SpriteDraw(-0x30, -0x40, MemoryAddress(loaded_blocks[0x1F]), 0x4C);
    }
    if (o->order[1] != -1) {
        SpriteDraw(8, -0x30, MemoryAddress(loaded_blocks[0x1F]), 1);
        SpriteDraw(0x28, -0x20, MemoryAddress(loaded_blocks[0x1F]), 0x49);
        SpriteDrawFullPalette(0x3C, -0x30, MemoryAddress(loaded_blocks[0x1F]), riders[o->order[1]].character + 0x41);
        SpriteDraw(0x60, -0x20, MemoryAddress(loaded_blocks[0x1F]), 0x4C);
    }
    if (o->order[2] != -1) {
        SpriteDraw(-0x88, -0x10, MemoryAddress(loaded_blocks[0x1F]), 2);
        SpriteDraw(-0x68, 0, MemoryAddress(loaded_blocks[0x1F]), 0x4A);
        SpriteDrawFullPalette(-0x54, -0x10, MemoryAddress(loaded_blocks[0x1F]), riders[o->order[2]].character + 0x41);
        SpriteDraw(-0x30, 0, MemoryAddress(loaded_blocks[0x1F]), 0x4C);
    }
    if (o->order[3] != -1) {
        SpriteDraw(8, 0x10, MemoryAddress(loaded_blocks[0x1F]), 3);
        SpriteDraw(0x28, 0x20, MemoryAddress(loaded_blocks[0x1F]), 0x4B);
        SpriteDrawFullPalette(0x3C, 0x10, MemoryAddress(loaded_blocks[0x1F]), riders[o->order[3]].character + 0x41);
        SpriteDraw(0x60, 0x20, MemoryAddress(loaded_blocks[0x1F]), 0x4C);
    }
    if (o->fade != SOLID) {
        gSPDisplayList(gfx_next++, flat_dl);
    }
}

/*
 * @routine 8005905C StandingsDrawWords
 * WHAT IT DOES: Draws the words beside the riders: races won, and "1P" to "4P" or
 *   "COM".
 * HOW: The winner's count blinks between two colours.
 * Entry: the object. Exit: nothing.
 */
void StandingsDrawWords(Object *arg) {
    Standings *o = (Standings *)arg;
    char text[100];

    if (o->fade != SOLID) {
        gDPPipeSync(gfx_next++);
        gDPSetCombine(gfx_next++, 0x119623, 0xFF2FFFFF);
        gDPSetRenderMode(gfx_next++, G_RM_XLU_SURF, G_RM_XLU_SURF2);
        gDPSetPrimColor(gfx_next++, 0, 0, 0xFF, 0xFF, 0xFF, o->fade);
    }
    if (o->order[0] != -1) {
        sprintf(text, "*%d", WINS(o->order[0]));
        if (frames_built & 1) {
            SmallLettersWrite(-0x20, -0x38, text, 6);
        } else {
            SmallLettersWrite(-0x20, -0x38, text, 0);
        }
        if (riders[o->order[0]].by_computer == 0) {
            sprintf(text, "%dP", riders[o->order[0]].number + 1);
            SmallLettersWrite(-0x30, -0x48, text, 5);
        } else {
            SmallLettersWrite(-0x30, -0x48, "COM", 4);
        }
    }
    if (o->order[1] != -1) {
        sprintf(text, "*%d", WINS(o->order[1]));
        SmallLettersWrite(0x70, -0x18, text, 6);
        if (riders[o->order[1]].by_computer == 0) {
            sprintf(text, "%dP", riders[o->order[1]].number + 1);
            SmallLettersWrite(0x60, -0x28, text, 5);
        } else {
            SmallLettersWrite(0x60, -0x28, "COM", 4);
        }
    }
    if (o->order[2] != -1) {
        sprintf(text, "*%d", WINS(o->order[2]));
        SmallLettersWrite(-0x20, 8, text, 6);
        if (riders[o->order[2]].by_computer == 0) {
            sprintf(text, "%dP", riders[o->order[2]].number + 1);
            SmallLettersWrite(-0x30, -8, text, 5);
        } else {
            SmallLettersWrite(-0x30, -8, "COM", 4);
        }
    }
    if (o->order[3] != -1) {
        sprintf(text, "*%d", WINS(o->order[3]));
        SmallLettersWrite(0x70, 0x28, text, 6);
        if (riders[o->order[3]].by_computer == 0) {
            sprintf(text, "%dP", riders[o->order[3]].number + 1);
            SmallLettersWrite(0x60, 0x18, text, 5);
        } else {
            SmallLettersWrite(0x60, 0x18, "COM", 4);
        }
    }
    if (o->fade != SOLID) {
        gSPDisplayList(gfx_next++, flat_dl);
    }
}

/*
 * @routine 80059518 StandingsSort
 * WHAT IT DOES: Sorts the riders by place and leaves out who has not finished.
 * HOW: Exchanges until the places rise; a rider without the finished flag gives
 *   way to -1.
 * Entry: the object. Exit: nothing.
 */
void StandingsSort(Object *arg) {
    Standings *o = (Standings *)arg;
    s32 i;
    s32 j;
    s32 rider;

    for (i = 0; i < 4; i++) {
        o->order[i] = i;
    }
    for (i = 0; i < 3; i++) {
        for (j = i + 1; j < 4; j++) {
            if (riders[o->order[j]].place < riders[o->order[i]].place) {
                rider = o->order[i];
                o->order[i] = o->order[j];
                o->order[j] = rider;
            }
        }
    }
    for (i = 0; i < 4; i++) {
        if (!(riders[o->order[i]].flags & FINISHED)) {
            o->order[i] = -1;
        }
    }
}

/*
 * @routine 80059804 StandingsEnd
 * WHAT IT DOES: Shows the standings until the race is taken down.
 * HOW: Sorts again each frame, as riders may still come in.
 * Entry: the object. Exit: nothing.
 */
void StandingsEnd(Standings *o) {
    StandingsSort(o);
    DrawQueueAdd(&front_draw_list, StandingsDrawPictures, o);
    DrawQueueAdd(&front_text_list, StandingsDrawWords, o);
}

/*
 * @routine 80059854 StandingsAwaitButton
 * WHAT IT DOES: Shows the standings until any player presses A.
 * HOW: The first to press sets the flag that ends the results.
 * Entry: the object. Exit: nothing.
 */
void StandingsAwaitButton(Standings *o) {
    s32 i;

    for (i = 0; i < player_count; i++) {
        if ((buttons_pressed[i] & A_BUTTON) && !(scene_signal & 0x10)) {
            scene_signal |= 0x10;
            SoundPlay(0x18, 0x32);
            ObjectSetUpdate(o, StandingsEnd);
        }
    }
    StandingsSort(o);
    DrawQueueAdd(&front_draw_list, StandingsDrawPictures, o);
    DrawQueueAdd(&front_text_list, StandingsDrawWords, o);
}

/*
 * @routine 80059950 StandingsFadeIn
 * WHAT IT DOES: Fades the standings in.
 * HOW: 16 steps. The timer it sets is not used.
 * Entry: the object. Exit: nothing.
 */
void StandingsFadeIn(Standings *o) {
    o->fade += 0x10;
    if (o->fade >= 0x100) {
        o->timer = 150;
        o->fade = SOLID;
        ObjectSetUpdate(o, StandingsAwaitButton);
    }
    StandingsSort(o);
    DrawQueueAdd(&front_draw_list, StandingsDrawPictures, o);
    DrawQueueAdd(&front_text_list, StandingsDrawWords, o);
}

/*
 * @routine 800599DC StandingsInit
 * WHAT IT DOES: Sets up the standings.
 * HOW: Starts the fade.
 * Entry: the object. Exit: nothing.
 */
void StandingsInit(Standings *o) {
    o->fade = 0;
    ObjectSetUpdate(o, StandingsFadeIn);
}
