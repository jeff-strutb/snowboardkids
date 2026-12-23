/* The pause menu and the lines that say whose game controller is whose
 * (platform/os/controls.c), written over a finished frame, and the pictures a second. While
 * the menu is open the game stands still, and its last frame is drawn again under it.
 *
 * The menu is laid out as that of Snowboard Kids 2 and made of this game's own pictures: its
 * menus' blue over everything, darker; their black plates and yellow frame for the buttons;
 * the players' figures of the race in the square an item lies in there, on the players'
 * colours, which edge the keys too; and a heading put together from the letters of two
 * others. They are taken from their files' records, so it needs none of the places a scene
 * loads its files in, and can come up over any. */
#include "sbk.h"
#include "frame.h"

#define LETTER 8
#define EDGE 4                  /* pixels of the strip around the lines */
#define ONE_TO_ONE (1 << 10)
#define MENU_BLUE 0x002468
#define SHADE_MENU 0xC8         /* how much of it lies over the game, of 0xFF */
#define SHADE_FAINT 0x90        /* and over the controls of a player who has none */
#define SHADE_LINES 0xB0
#define MARK_SHADE 0x120        /* the marks of what is drawn here, above frame_build.c's */
#define MARK_LINES 0x121
#define MARK_NOTICE 0x122
#define MARK_FPS 0x123

#define OWN (-1)                /* a picture's own palette */

/* the pictures, by their sheets */
#define PANEL_SQUARE 4
#define WINDOWS_PLATE 24        /* (what is written on it is left out) */
#define WINDOWS_FRAME 18
#define MAIN_COURSE 1           /* COURSE, and */
#define SHOP_PAINT 1            /* PAINT: the heading's letters */

#define CELL_WIDTH 54            /* where a key's or a button's name stands */
#define PLATE_WIDTH 80
#define PLATE_HEIGHT 16
#define PLATE_CORNER 3
#define PLATE_EMPTY 24          /* so much of its middle has nothing written on it */

/* the narrow letters' colours */
#define WHITE 0
#define SPACE 5                 /* how wide the space between two of their words is */
#define ORANGE 1
#define YELLOW 3
#define GREEN 4

/* and the small ones' */
#define SMALL_WHITE 0
#define SMALL_YELLOW 3

extern Gfx fade_dl[];
extern Gfx flat_dl[];
extern u8 drawing_off;          /* 1: nothing is drawn */
extern u8 net_race;
extern s16 frame_counter;

static Gfx *page_at;            /* where in the frame's list this begins; NULL before the first frame */
static s32 page_open;
static s32 page_ticks;          /* how long */

/* the picture that is bound, and its palette */
static const SpriteSheet *bound_sheet;
static s32 bound_index;
static s32 bound_palette;

/*
 * WHAT IT DOES: Darkens a part of the screen.
 * Entry: its edges in pixels, its colour, how thick, 0 to 255.
 *   Exit: nothing.
 */
static void ShadeWrite(s32 left, s32 top, s32 right, s32 bottom, u32 colour, s32 thick) {
    gSPDisplayList(gfx_next++, fade_dl);
    gDPSetPrimColor(gfx_next++, 0, 0, colour >> 16, colour >> 8 & 0xFF, colour & 0xFF, thick);
    gSPTextureRectangle(gfx_next++, left << 2, top << 2, right << 2, bottom << 2, 0, 0, 0, ONE_TO_ONE, ONE_TO_ONE);
}

/*
 * WHAT IT DOES: Gets ready to draw pictures with PartDraw.
 */
static void PartsBegin(void) {
    gSPDisplayList(gfx_next++, flat_dl);
    bound_sheet = NULL;
}

/*
 * WHAT IT DOES: Draws a part of a picture at any size.
 * Entry: its sheet's file, its number, a palette or OWN; the part; where from the middle of
 *   the screen, and how large there. Exit: nothing.
 */
static void PartDraw(s32 file, s32 index, s32 palette, s32 part_x, s32 part_y, s32 part_w, s32 part_h, s32 x, s32 y, s32 w, s32 h) {
    const SpriteSheet *sheet = FileRecord(file);
    const Sprite *sprite = &sheet->sprites[index];

    if (w <= 0 || h <= 0) {
        return;
    }
    if (palette == OWN) {
        palette = sprite->palette;
    }
    if (sheet != bound_sheet || index != bound_index || palette != bound_palette) {
        gDPLoadTextureTile_4b(gfx_next++, sprite->image, G_IM_FMT_CI, sprite->width, sprite->height, 0, 0, sprite->width, sprite->height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
        gDPLoadTLUT_pal16(gfx_next++, 0, &sheet->palettes[palette]);
        bound_sheet = sheet;
        bound_index = index;
        bound_palette = palette;
    }
    x += view_middle_x;
    y += view_middle_y;
    gSPTextureRectangle(gfx_next++, x << 2, y << 2, (x + w) << 2, (y + h) << 2, 0, part_x << 5, part_y << 5, (part_w << 10) / w, (part_h << 10) / h);
}

/*
 * WHAT IT DOES: Fills a rectangle with one colour.
 * Entry: where from the middle of the screen, how large, the colour. Exit: nothing.
 */
static void FillDraw(s32 x, s32 y, s32 w, s32 h, u32 colour) {
    ShadeWrite(view_middle_x + x, view_middle_y + y, view_middle_x + x + w, view_middle_y + y + h, colour, 0xFF);
    PartsBegin();
}

/*
 * WHAT IT DOES: Draws one of the menus' lines without its words, a plate or the frame of the
 *   chosen one, of any size.
 * HOW: The corners as they are, the edges drawn out between them, and a plate's inside.
 * Entry: the picture, 1 for a plate; where, how large. Exit: nothing.
 */
static void LineDraw(s32 index, s32 filled, s32 x, s32 y, s32 w, s32 h) {
    static const u8 part_x[] = { 0, PLATE_CORNER, PLATE_WIDTH - PLATE_CORNER };
    static const u8 part_w[] = { PLATE_CORNER, PLATE_EMPTY, PLATE_CORNER };
    static const u8 part_y[] = { 0, PLATE_CORNER, PLATE_HEIGHT - PLATE_CORNER };
    static const u8 part_h[] = { PLATE_CORNER, PLATE_HEIGHT - 2 * PLATE_CORNER, PLATE_CORNER };
    s32 at_x[3], at_w[3], at_y[3], at_h[3];
    s32 i;
    s32 j;

    at_x[0] = x;
    at_x[1] = x + PLATE_CORNER;
    at_x[2] = x + w - PLATE_CORNER;
    at_w[0] = at_w[2] = PLATE_CORNER;
    at_w[1] = w - 2 * PLATE_CORNER;
    at_y[0] = y;
    at_y[1] = y + PLATE_CORNER;
    at_y[2] = y + h - PLATE_CORNER;
    at_h[0] = at_h[2] = PLATE_CORNER;
    at_h[1] = h - 2 * PLATE_CORNER;
    for (j = 0; j < 3; j++) {
        for (i = 0; i < 3; i++) {
            if (filled || i != 1 || j != 1) {
                PartDraw(FILE_MENU_WINDOWS, index, OWN, part_x[i], part_y[j], part_w[i], part_h[j], at_x[i], at_y[j], at_w[i], at_h[j]);
            }
        }
    }
}

/*
 * WHAT IT DOES: How wide a text is in the narrow letters.
 */
static s32 NarrowWidth(const char *text) {
    s32 width = 0;

    for (; *text != 0; text++) {
        width += *text == ' ' ? SPACE : LETTER;
    }
    return width;
}

/*
 * WHAT IT DOES: Writes capitals and figures in the narrow letters.
 * Entry: where, the text, the palette. Exit: nothing.
 */
static void NarrowWrite(s32 x, s32 y, const char *text, s32 palette) {
    s32 letter;

    for (; *text != 0; text++) {
        if (*text >= '0' && *text <= '9') {
            letter = *text - '0';
        } else if (*text >= 'A' && *text <= 'Z') {
            letter = 10 + *text - 'A';
        } else {
            x += SPACE;
            continue;
        }
        PartDraw(FILE_NARROW_LETTERS, letter, palette, 0, 0, LETTER, 16, x, y, LETTER, 16);
        x += LETTER;
    }
}

/*
 * WHAT IT DOES: Writes in the small letters around a place, a long text closer together.
 * Entry: the place's middle and the text's top, the text, how wide it may be, the palette.
 *   Exit: nothing.
 */
static void SmallMiddle(s32 x, s32 y, const char *text, s32 width, s32 palette) {
    s32 length = strlen(text);
    s32 step = length * LETTER > width ? (width - LETTER) / (length - 1) : LETTER;

    SmallLettersBegin();
    x -= ((length - 1) * step + LETTER) / 2;
    for (; *text != 0; text++, x += step) {
        SmallLetterDraw(x, y, *text, palette);
    }
    bound_sheet = NULL;
}

/*
 * WHAT IT DOES: Draws the heading, PAUSE.
 * HOW: P and A are from the paint shop's, U, S and E from the course menu's. The letters there
 *   lie into each other, so each is cut out in runs of rows.
 * Entry: the left of it and its top. Exit: nothing.
 */
static void HeadingDraw(s32 x, s32 y) {
    static const struct {
        u8 paint;               /* from PAINT, else from COURSE */
        u8 x, y, w, h;
        u8 at;                  /* from the heading's left */
    } runs[] = {
        { 1, 28, 0, 41, 24, 0 },
        { 0, 56, 0, 7, 2, 42 },                                 /* U */
        { 0, 54, 2, 23, 4, 40 },
        { 0, 54, 6, 24, 9, 40 },
        { 0, 53, 9, 1, 7, 39 },
        { 0, 54, 15, 23, 2, 40 },
        { 0, 54, 17, 22, 2, 40 },
        { 0, 54, 19, 21, 1, 40 },
        { 0, 56, 20, 18, 1, 42 },
        { 0, 58, 21, 12, 1, 44 },
        { 0, 96, 0, 34, 17, 63 },                               /* S and E */
        { 0, 99, 17, 31, 1, 66 },
        { 0, 98, 18, 32, 1, 65 },
        { 0, 97, 19, 33, 1, 64 },
        { 0, 96, 20, 34, 4, 63 },
    };
    u32 i;

    for (i = 0; i < sizeof(runs) / sizeof(runs[0]); i++) {
        PartDraw(runs[i].paint ? FILE_SHOP_SPRITES : FILE_MAIN_MENU_SPRITES, runs[i].paint ? SHOP_PAINT : MAIN_COURSE, OWN,
                 runs[i].x, runs[i].y, runs[i].w, runs[i].h, x + runs[i].at, y + runs[i].y, runs[i].w, runs[i].h);
    }
}
#define HEADING_WIDTH 97

/*
 * WHAT IT DOES: Draws one thing on the menu.
 * HOW: Under the heading is what the player plays with. A player is his figure on his colour,
 *   bright and with the square's white edge when he is shown. A control is its name and, in a
 *   cell edged in the player's colour, its key or button. A button is a plate with its name,
 *   and what it stands at. The chosen one is yellow.
 */
static void ItemDraw(const PauseItem *item) {
    /* the capsules' colours, on which the players stand where they are chosen; and darker */
    static const u32 colours[] = { 0x0083FF, 0xFF4A7B, 0x00C56A, 0x9C39F6 };
    static const u32 darks[] = { 0x002452, 0x4A1025, 0x003A20, 0x2C1050 };
    s32 top = item->y + (item->h - 16) / 2 - 1;
    s32 width = NarrowWidth(item->name);
    s32 colour = item->chosen ? YELLOW : WHITE;
    s32 cell = item->x + item->w - CELL_WIDTH;
    s32 blinks = page_ticks / 16 % 2;

    switch (item->kind) {
    case PAUSE_HEADING:
        HeadingDraw(item->x - HEADING_WIDTH / 2, item->y);
        SmallMiddle(item->x, item->y + 26, item->name, 136, SMALL_WHITE);
        break;
    case PAUSE_PLAYER:
        FillDraw(item->x + 1, item->y + 1, item->w - 2, item->h - 2, item->on ? colours[item->number] : darks[item->number]);
        if (item->on) {
            PartDraw(FILE_PANEL_SPRITES, PANEL_SQUARE, OWN, 0, 0, 32, 32, item->x, item->y, 32, 32);
        }
        PartDraw(FILE_PANEL_SPRITES, item->number, OWN, 0, 0, 32, 32, item->x + 4, item->y + 4, 24, 24);
        break;
    case PAUSE_CONTROL:
        FillDraw(cell, item->y, CELL_WIDTH, item->h, item->chosen ? 0xFFE600 : item->faint ? darks[item->number] : colours[item->number]);
        FillDraw(cell + 1, item->y + 1, CELL_WIDTH - 2, item->h - 2, 0x080808);
        NarrowWrite(item->x, top, item->name, colour);
        if (!item->on || blinks == 0) {
            SmallMiddle(cell + CELL_WIDTH / 2, item->y + 4, item->value, CELL_WIDTH - 4, item->chosen ? SMALL_YELLOW : SMALL_WHITE);
        }
        if (item->faint) {          /* (the menu's own colour over it) */
            ShadeWrite(view_middle_x + item->x, view_middle_y + item->y - 1, view_middle_x + item->x + item->w, view_middle_y + item->y + item->h + 1, MENU_BLUE, SHADE_FAINT);
            PartsBegin();
        }
        break;
    case PAUSE_BUTTON:
        LineDraw(WINDOWS_PLATE, 1, item->x, item->y, item->w, item->h);
        if (item->value[0] != 0) {
            width += 8 + NarrowWidth(item->value);
        }
        NarrowWrite(item->x + (item->w - width) / 2, top, item->name, colour);
        if (item->value[0] != 0) {
            NarrowWrite(item->x + (item->w + width) / 2 - NarrowWidth(item->value), top, item->value, strcmp(item->value, "ON") == 0 ? GREEN : ORANGE);
        }
        break;
    }
    if (item->chosen && item->kind != PAUSE_CONTROL) {
        LineDraw(WINDOWS_FRAME, 0, item->x, item->y, item->w, item->h);
    }
}

/*
 * WHAT IT DOES: Writes the pictures drawn a second in the screen's upper right corner.
 */
static void FpsWrite(s32 fps) {
    char text[16];
    s32 x;

    sprintf(text, "%d FPS", fps);
    x = 140 - (s32)strlen(text) * LETTER;
    gxMark(gfx_next++, MARK_FPS << 4, NULL);
    gxPlace(gfx_next++, GX_PLACE_EACH);
    gSPDisplayList(gfx_next++, flat_dl);
    SmallLettersBegin();
    SmallLettersWrite(x, -103, (const u8 *)text, 1);
}

/*
 * WHAT IT DOES: Writes the menu, or the lines, at the end of the frame being built.
 * HOW: Under the menu the game is out of focus, so that none of it reads as part of the menu.
 *   The menu's shade goes on to the window's edges and the rest stays in the middle, as
 *   do the lines and their strip.
 * Entry: nothing. Exit: nothing; gfx_next.
 */
void ControlsPageWrite(void) {
    static const u8 palettes[] = { 0, 6 };          /* CONTROLS_PLAIN, _TITLE */
    const ControlsLine *line;
    const PauseItem *item;
    const char *hint;
    s32 count;
    s32 longest;
    s32 length;
    s32 i;

    page_at = gfx_next;
    if (page_open) {
        gxMark(gfx_next++, MARK_SHADE << 4, NULL);
        gxBlur(gfx_next++);
        gxPlace(gfx_next++, GX_PLACE_OVER);
        ShadeWrite(0, 0, 320, 240, MENU_BLUE, SHADE_MENU);
    }
    i = MachineFps();
    if (i >= 0 && loaded_blocks[6] != -1) {
        FpsWrite(i);
    }
    if (page_open) {
        count = MachinePauseItems(&item, &hint);
        gxMark(gfx_next++, MARK_LINES << 4, NULL);
        PartsBegin();
        for (i = 0; i < count; i++) {
            ItemDraw(&item[i]);
        }
        SmallMiddle(0, 97, hint, 280, SMALL_WHITE);
        return;
    }
    count = MachineControlsLines(&line);
    if (count == 0) {
        return;
    }
    gxMark(gfx_next++, MARK_SHADE << 4, NULL);
    longest = 0;
    for (i = 0; i < count; i++) {
        length = strlen((const char *)line[i].text);
        if (length > longest) {
            longest = length;
        }
    }
    ShadeWrite(view_middle_x + line[0].x - EDGE, view_middle_y + line[0].y - EDGE, view_middle_x + line[0].x + longest * LETTER + EDGE,
               view_middle_y + line[count - 1].y + LETTER + EDGE, 0, SHADE_LINES);
    gSPDisplayList(gfx_next++, flat_dl);
    SmallLettersBegin();
    for (i = 0; i < count; i++) {
        SmallLettersWrite(line[i].x, line[i].y, line[i].text, palettes[line[i].look]);
    }
}

/*
 * WHAT IT DOES: Runs the menu, and draws the frame that stands still under it.
 * HOW: The last frame's list is still as it was built, up to where the menu was written; only
 *   that end is written anew. What a rider's board sounds like goes on until it is told to
 *   stop, and nobody would.
 * Entry: nothing. Exit: 1 while the menu is open and the game is not to step.
 */
s32 ControlsPageRun(void) {
    s32 state;
    s32 i;

    if (page_at == NULL || (drawing_off && !page_open)) {
        return 0;
    }
    state = MachinePauseRun(AtTitle(), RaceMayLeave());
    if (state == PAUSE_OPEN && !page_open) {
        page_ticks = 0;
        MachineSoundLock();
        for (i = 0; i < 4; i++) {
            MachineRumbleSet(i, 0);
            if (net_race == 0) {
                SoundRiderLoop(0, i, 0, 0.0f);
            }
        }
        MachineSoundUnlock();
    }
    page_ticks++;
    page_open = state == PAUSE_OPEN;
    if (state == PAUSE_TO_TITLE) {
        ReturnToTitle();
        return 0;
    }
    if (state == PAUSE_RACE_AGAIN || state == PAUSE_RACE_LEAVE) {
        RaceLeave(state == PAUSE_RACE_AGAIN);
        return 0;
    }
    if (net_race) {
        return 0;               /* (this one cannot stand still: it goes on under the menu) */
    }
    if (page_open) {
        gfx_next = page_at;
        ControlsPageWrite();
        gSPEndDisplayList(gfx_next++);
        MachineFrameDraw(frame_work->list);
    }
    return page_open;
}

/*
 * WHAT IT DOES: Whether the pause menu is open.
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
    ShadeWrite(view_middle_x - width / 2 - 2 * EDGE, view_middle_y - LETTER, view_middle_x + width / 2 + 2 * EDGE, view_middle_y + LETTER, 0, SHADE_LINES);
    gSPDisplayList(gfx_next++, flat_dl);
    SmallLettersBegin();
    SmallLettersWrite(-width / 2, -LETTER / 2, text, 0);
    gSPEndDisplayList(gfx_next++);
    MachineFrameDraw(frame_work->list);
}
