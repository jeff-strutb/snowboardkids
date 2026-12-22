/* The controls page and the lines that say whose game controller is whose
 * (platform/os/controls.c), written over a finished frame in the small letters. While the
 * page is open the game stands still, and its last frame is drawn again under the page. */
#include "sbk.h"
#include "frame.h"

#define LETTER 8
#define EDGE 4                  /* pixels of the strip around the lines */
#define ONE_TO_ONE (1 << 10)
#define SHADE_PAGE 0xE0         /* how dark the game lies under the page, of 0xFF */
#define SHADE_LINES 0xB0
#define MARK_SHADE 0x120        /* the marks of what is drawn here, above frame_build.c's */
#define MARK_LINES 0x121
#define MARK_NOTICE 0x122

extern Gfx fade_dl[];
extern Gfx flat_dl[];
extern u8 drawing_off;          /* 1: nothing is drawn */
extern u8 net_race;

static Gfx *page_at;            /* where in the frame's list this begins; NULL before the first frame */
static s32 page_open;

/*
 * WHAT IT DOES: Darkens a part of the screen.
 * Entry: its edges in pixels, how dark, 0 to 255. Exit: nothing.
 */
static void ShadeWrite(s32 left, s32 top, s32 right, s32 bottom, s32 thick) {
    gSPDisplayList(gfx_next++, fade_dl);
    gDPSetPrimColor(gfx_next++, 0, 0, 0, 0, 0, thick);
    gSPTextureRectangle(gfx_next++, left << 2, top << 2, right << 2, bottom << 2, 0, 0, 0, ONE_TO_ONE, ONE_TO_ONE);
}

/*
 * WHAT IT DOES: Writes the page, or the lines, at the end of the frame being built.
 * HOW: The page's shade goes on to the window's edges and its text stays in the middle, as
 *   do the lines and their strip.
 * Entry: nothing. Exit: nothing; gfx_next.
 */
void ControlsPageWrite(void) {
    static const u8 palettes[] = { 0, 6, 1 };       /* CONTROLS_PLAIN, _TITLE, _CHOSEN */
    const ControlsLine *line;
    s32 count;
    s32 longest;
    s32 length;
    s32 i;

    page_at = gfx_next;
    count = MachineControlsLines(&line);
    if (count == 0) {
        return;
    }
    gxMark(gfx_next++, MARK_SHADE << 4, NULL);
    if (page_open) {
        gxPlace(gfx_next++, GX_PLACE_OVER);
        ShadeWrite(0, 0, 320, 240, SHADE_PAGE);
        gxMark(gfx_next++, MARK_LINES << 4, NULL);
    } else {
        longest = 0;
        for (i = 0; i < count; i++) {
            length = strlen((const char *)line[i].text);
            if (length > longest) {
                longest = length;
            }
        }
        ShadeWrite(view_middle_x + line[0].x - EDGE, view_middle_y + line[0].y - EDGE, view_middle_x + line[0].x + longest * LETTER + EDGE,
                   view_middle_y + line[count - 1].y + LETTER + EDGE, SHADE_LINES);
    }
    gSPDisplayList(gfx_next++, flat_dl);
    SmallLettersBegin();
    for (i = 0; i < count; i++) {
        SmallLettersWrite(line[i].x, line[i].y, line[i].text, palettes[line[i].look]);
    }
}

/*
 * WHAT IT DOES: Runs the page, and draws the frame that stands still under it.
 * HOW: The last frame's list is still as it was built, up to where the page was written; only
 *   that end is written anew.
 * Entry: nothing. Exit: 1 while the page is open and the game is not to step.
 */
s32 ControlsPageRun(void) {
    s32 open;

    if (page_at == NULL || (drawing_off && !page_open)) {
        return 0;
    }
    open = MachineControlsRun();
    if (open && !page_open) {
        MachineRumbleSet(0, 0);
        MachineRumbleSet(1, 0);
        MachineRumbleSet(2, 0);
        MachineRumbleSet(3, 0);
    }
    page_open = open;
    if (net_race) {
        return 0;               /* (this one cannot stand still: it goes on under the page) */
    }
    if (open) {
        gfx_next = page_at;
        ControlsPageWrite();
        gSPEndDisplayList(gfx_next++);
        MachineFrameDraw(frame_work->list);
    }
    return open;
}

/*
 * WHAT IT DOES: Whether the page is open.
 */
s32 ControlsPageOpen(void) {
    return page_open;
}

/*
 * WHAT IT DOES: Draws the last frame again with a line in the middle of it, while a race
 *   waits for the other machines.
 * Entry: the line. Exit: nothing.
 */
void NoticeDraw(const char *text) {
    s32 width = strlen(text) * LETTER;

    if (page_at == NULL || drawing_off) {
        return;
    }
    gfx_next = page_at;
    ControlsPageWrite();
    gxMark(gfx_next++, MARK_NOTICE << 4, NULL);
    ShadeWrite(view_middle_x - width / 2 - 2 * EDGE, view_middle_y - LETTER, view_middle_x + width / 2 + 2 * EDGE, view_middle_y + LETTER, SHADE_LINES);
    gSPDisplayList(gfx_next++, flat_dl);
    SmallLettersBegin();
    SmallLettersWrite(-width / 2, -LETTER / 2, text, 0);
    gSPEndDisplayList(gfx_next++);
    MachineFrameDraw(frame_work->list);
}
