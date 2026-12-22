/* Sprites out of a sheet, drawn as rectangles. Places are dots from the middle
 * of the view; each routine cuts the sprite to the part of the view it may draw
 * on. They differ in how they size it, light it and cut it. The rectangle's
 * edges are in quarters of a dot, its place in the texture in 32nds. */
#include "sbk.h"
#include "frame.h"

#define FULL_BRIGHT 0x100
#define BIGGEST 0x200           /* sixteen times its own size; 0x20 is its size */
#define PALETTE_WHITE 0xFE      /* stands for the palette outside of the sheet */
#define ONE_TO_ONE (1 << 10)    /* a texture step of one texel a dot */

/* the colour is the texture's times the primitive colour */
#define COMBINE_LIT_0 0x119623
#define COMBINE_LIT_1 0xFF2FFFFF

#define FILTER_POINT (0 << G_MDSFT_TEXTFILT)
#define FILTER_AVERAGE (3 << G_MDSFT_TEXTFILT)

extern s16 tile_turns[8];       /* for each flip the way across, then down */
extern Gfx flat_dl[];        /* sets the drawing back to plain sprites */

/* Where a sprite is drawn: the rectangle and the place in the texture its corner
 * shows; the edges it is cut to. */
typedef struct Placed {
    s32 x0;
    s32 y0;
    s32 x1;
    s32 y1;
    s32 s;
    s32 t;
    s16 way_x;                  /* 1, or -1 where the texture runs backwards */
    s16 way_y;
} Placed;

/*
 * WHAT IT DOES: Binds a sprite's image, with the column and the row after it, and a
 *   palette of 16 colours.
 */
static void SheetSpriteBind(const Sprite *sprite, const SbkPalette *palette) {
    gDPLoadTextureTile_4b(gfx_next++, sprite->image, G_IM_FMT_CI, sprite->width, sprite->height, 0, 0, sprite->width, sprite->height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
    gDPLoadTLUT_pal16(gfx_next++, 0, palette);
}

/*
 * WHAT IT DOES: Places a sprite that is sized and flipped, and cuts it to four edges.
 * HOW: Flipping starts at the texture's last dot and steps backwards. An edge that
 *   reaches the window's is set a whole dot inside it. The edges are kept in 16 bits.
 * Entry: the place, the sprite; the two scales and what full size is in them, a power
 *   of two; the flip; the window's edges in dots. Exit: 0 when no part of it lies in
 *   the window.
 */
static s32 SheetSpritePlace(Placed *at, s16 x, s16 y, const Sprite *sprite, u16 scale_x, u16 scale_y, s32 full, u8 flip, s32 left, s32 top, s32 right, s32 bottom) {
    s16 left_edge;
    s16 top_edge;
    s16 right_edge;
    s16 bottom_edge;

    flip &= 3;
    at->way_x = tile_turns[flip * 2];
    at->way_y = tile_turns[flip * 2 + 1];
    at->x0 = (x + view_middle_x) << 2;
    at->y0 = (y + view_middle_y) << 2;
    at->x1 = ((scale_x * sprite->width) << 2) / full + at->x0;
    at->y1 = ((scale_y * sprite->height) << 2) / full + at->y0;
    at->s = 0;
    at->t = 0;
    if (at->way_x == -1) {
        at->s = (sprite->width - 1) << 5;
    }
    if (at->way_y == -1) {
        at->t = (sprite->height - 1) << 5;
    }
    top_edge = top << 2;
    bottom_edge = bottom << 2;
    left_edge = left << 2;
    right_edge = right << 2;
    if (at->x0 >= right_edge || at->y0 >= bottom_edge || at->x1 < left_edge || at->y1 < top_edge) {
        return 0;
    }
    if (at->x0 < left_edge) {
        at->s = ((left_edge - at->x0) << 3) * full / scale_x;
        if (at->way_x == -1) at->s = ((sprite->width - 1) << 5) - at->s;
        at->x0 = left_edge;
    }
    if (at->y0 < top_edge) {
        at->t = ((top_edge - at->y0) << 3) * full / scale_y;
        if (at->way_y == -1) at->t = ((sprite->height - 1) << 5) - at->t;
        at->y0 = top_edge;
    }
    if (at->x1 >= right_edge) {
        at->x1 = right_edge - 4;
    }
    if (at->y1 >= bottom_edge) {
        at->y1 = bottom_edge - 4;
    }
    return 1;
}

/*
 * WHAT IT DOES: Draws the sprite that is bound where it was placed.
 */
static void SheetSpriteRectangle(const Placed *at, u16 scale_x, u16 scale_y, s32 full) {
    gSPTextureRectangle(gfx_next++, at->x0, at->y0, at->x1, at->y1, 0, at->s, at->t, (u16)((u16)((full << 10) / scale_x) * at->way_x), (u16)((u16)((full << 10) / scale_y) * at->way_y));
}

/*
 * @routine 8000EA80 SheetSpriteDrawPartOld
 * WHAT IT DOES: Draws a part of a sprite at any size. Nothing is known to reach
 *   it.
 * HOW: SheetSpriteDrawPart, with the scales before the part.
 * Entry: the place on the screen, the sheet, the sprite, the two scales, the
 *   part. Exit: nothing.
 */
void SheetSpriteDrawPartOld(s16 x, s16 y, const SpriteSheet *sheet, u16 index, u16 scale_x, u16 scale_y, u8 part_x, u8 part_y, u8 width, u8 height) {
    SheetSpriteDrawPart(x, y, sheet, index, part_x, part_y, width, height, scale_x, scale_y);
}

/*
 * @routine 8000F030 SheetSpriteDraw
 * WHAT IT DOES: Draws a sprite cut to the whole view.
 * HOW: SheetSpriteDrawInWindow with half the view on each side.
 * Entry: the place, the sheet, the sprite, the two scales (0x20 is its own size),
 *   the flip, the palette from 1 or 0 for its own. Exit: nothing.
 */
void SheetSpriteDraw(s16 x, s16 y, const SpriteSheet *sheet, u16 index, u16 scale_x, u16 scale_y, u8 flip, u8 palette) {
    SheetSpriteDrawInWindow(x, y, sheet, index, scale_x, scale_y, flip, palette, view_width / 2, view_height / 2, view_width / 2, view_height / 2);
}

/*
 * @routine 8000F0EC SheetSpriteDrawInWindow
 * WHAT IT DOES: Draws a sprite at any size, flipped or not, cut to a window.
 * HOW: The window's four sides are distances from the view's middle, and never
 *   beyond the view. Palette 0xFF, which counts as number 0xFE, is the white one
 *   at white_palette.
 * Entry: as SheetSpriteDraw, and the window. Exit: nothing.
 */
void SheetSpriteDrawInWindow(s16 x, s16 y, const SpriteSheet *sheet, u16 index, u16 scale_x, u16 scale_y, u8 flip, u8 palette, s16 left, s16 top, s16 right, s16 bottom) {
    const Sprite *sprite;
    Placed at;
    s32 number;

    sprite = &sheet->sprites[index];
    if (scale_x > BIGGEST || scale_x == 0 || scale_y > BIGGEST || scale_y == 0) {
        return;
    }
    top = view_middle_y - top;
    bottom = view_middle_y + bottom;
    left = view_middle_x - left;
    right = view_middle_x + right;
    if (left < view_middle_x - view_width / 2) {
        left = view_middle_x - view_width / 2;
    }
    if (right > view_middle_x + view_width / 2) {
        right = view_middle_x + view_width / 2;
    }
    if (top < view_middle_y - view_height / 2) {
        top = view_middle_y - view_height / 2;
    }
    if (bottom > view_middle_y + view_height / 2) {
        bottom = view_middle_y + view_height / 2;
    }
    ScreenWindowOpen(&left, &top, &right, &bottom);
    if (!SheetSpritePlace(&at, x, y, sprite, scale_x, scale_y, 0x20, flip, left, top, right, bottom)) {
        return;
    }
    if (palette == 0) {
        number = sprite->palette;
    } else {
        number = palette - 1;
    }
    SheetSpriteBind(sprite, number != PALETTE_WHITE ? &sheet->palettes[number] : white_palette);
    SheetSpriteRectangle(&at, scale_x, scale_y, 0x20);
}

/*
 * @routine 8000F8AC SheetSpriteDrawLit
 * WHAT IT DOES: Draws a sprite with light on it, cut to the whole view.
 * HOW: SheetSpriteDrawLitInWindow with half the view on each side.
 * Entry: as SheetSpriteDraw, with the light before the palette, 0x100 for full.
 * Exit: nothing.
 */
void SheetSpriteDrawLit(s16 x, s16 y, const SpriteSheet *sheet, u16 index, u16 scale_x, u16 scale_y, u8 flip, u16 bright, u8 palette) {
    SheetSpriteDrawLitInWindow(x, y, sheet, index, scale_x, scale_y, flip, bright, palette, view_width / 2, view_height / 2, view_width / 2, view_height / 2);
}

/*
 * @routine 8000F970 SheetSpriteDrawLitInWindow
 * WHAT IT DOES: Draws a sprite at any size, flipped or not, with light on it,
 *   cut to a window.
 * HOW: As SheetSpriteDrawInWindow, but the window is not held inside the view and there is
 *   no white palette. Below full light the texture is multiplied by a grey, and
 *   the drawing is set back to plain at the end.
 * Entry: as SheetSpriteDrawLit, and the window. Exit: nothing.
 */
void SheetSpriteDrawLitInWindow(s16 x, s16 y, const SpriteSheet *sheet, u16 index, u16 scale_x, u16 scale_y, u8 flip, u16 bright, u8 palette, s16 left, s16 top, s16 right, s16 bottom) {
    const Sprite *sprite;
    Placed at;

    sprite = &sheet->sprites[index];
    if (scale_x > BIGGEST || scale_x == 0 || scale_y > BIGGEST || scale_y == 0) {
        return;
    }
    top = view_middle_y - top;
    bottom = view_middle_y + bottom;
    left = view_middle_x - left;
    right = view_middle_x + right;
    ScreenWindowOpen(&left, &top, &right, &bottom);
    if (!SheetSpritePlace(&at, x, y, sprite, scale_x, scale_y, 0x20, flip, left, top, right, bottom)) {
        return;
    }
    if (bright != FULL_BRIGHT) {
        gDPSetCombine(gfx_next++, COMBINE_LIT_0, COMBINE_LIT_1);
        gDPSetPrimColor(gfx_next++, 0, 0, bright, bright, bright, 0xFF);
    }
    SheetSpriteBind(sprite, &sheet->palettes[palette == 0 ? sprite->palette : palette - 1]);
    SheetSpriteRectangle(&at, scale_x, scale_y, 0x20);
    if (bright != FULL_BRIGHT) {
        gSPDisplayList(gfx_next++, flat_dl);
    }
}

/*
 * @routine 80010074 SheetSpriteDrawHalfLit
 * WHAT IT DOES: Draws a sprite at half its size with light on it.
 * HOW: The light is in the palette (PaletteLit). The filter averages four dots into
 *   one. What is cut off on the left moves the texture on by as many of its dots,
 *   half of what it should be.
 * Entry: the place, the sheet, the sprite, the light, 0x100 for full.
 * Exit: nothing.
 */
void SheetSpriteDrawHalfLit(s16 x, s16 y, const SpriteSheet *sheet, u16 index, u16 bright) {
    const Sprite *sprite;
    ScreenCut cut;

    sprite = &sheet->sprites[index];
    cut.left = x + view_middle_x;
    cut.top = y + view_middle_y;
    cut.right = (sprite->width >> 1) + cut.left;
    cut.bottom = (sprite->height >> 1) + cut.top;
    cut.s = 0;
    cut.t = 0;
    if (ScreenCutToView(&cut, 0)) {
        gDPSetTextureFilter(gfx_next++, FILTER_AVERAGE);
        SheetSpriteBind(sprite, PaletteLit(&sheet->palettes[sprite->palette], bright));
        gSPTextureRectangle(gfx_next++, cut.left << 2, cut.top << 2, cut.right << 2, cut.bottom << 2, 0, cut.s * 0x20 + 0x10, cut.t * 0x20 + 0x10, 0x800, 0x800);
        gDPSetTextureFilter(gfx_next++, FILTER_POINT);
    }
}

/*
 * @routine 8001061C SheetSpriteDrawPart
 * WHAT IT DOES: Draws a part of a sprite at any size.
 * HOW: The part is a place and a size in the sprite; 0x20 is its own size. What
 *   is cut off on the left or above moves the place in the texture on.
 * Entry: the place on the screen, the sheet, the sprite, the part, the two
 *   scales. Exit: nothing.
 */
void SheetSpriteDrawPart(s16 x, s16 y, const SpriteSheet *sheet, u16 index, u8 part_x, u8 part_y, u8 width, u8 height, u16 scale_x, u16 scale_y) {
    const Sprite *sprite;
    s32 x0;
    s32 y0;
    s32 x1;
    s32 y1;
    s32 s;
    s32 t;
    s16 left;
    s16 top;
    s16 right;
    s16 bottom;

    sprite = &sheet->sprites[index];
    if (scale_x == 0 || scale_y == 0) {
        return;
    }
    x0 = (x + view_middle_x) << 2;
    y0 = (y + view_middle_y) << 2;
    x1 = (((width * scale_x) << 2) >> 5) + x0;
    y1 = (((height * scale_y) << 2) >> 5) + y0;
    s = part_x << 5;
    t = part_y << 5;
    top = (view_middle_y - view_height / 2) << 2;
    bottom = (view_middle_y + view_height / 2) << 2;
    left = (view_middle_x - view_width / 2) << 2;
    right = (view_middle_x + view_width / 2) << 2;
    if (gx_fills) {
        left = top = -SCREEN_BEYOND * 4;
        right = bottom = SCREEN_BEYOND * 4;
    }
    if (x0 >= right || y0 >= bottom || x1 < left || y1 < top) {
        return;
    }
    if (x0 < left) {
        s = (((left - x0) << 3) << 5) / scale_x + s;
        x0 = left;
    }
    if (y0 < top) {
        t = (((top - y0) << 3) << 5) / scale_y + t;
        y0 = top;
    }
    if (x1 >= right) {
        x1 = right - 4;
    }
    if (y1 >= bottom) {
        y1 = bottom - 4;
    }
    SheetSpriteBind(sprite, &sheet->palettes[sprite->palette]);
    gSPTextureRectangle(gfx_next++, x0, y0, x1, y1, 0, s, t, (u16)(0x8000 / scale_x), (u16)(0x8000 / scale_y));
}

/*
 * @routine 80010BCC SheetSpriteDrawFine
 * WHAT IT DOES: Draws a sprite at any size with finer scales. Nothing is known
 *   to reach it.
 * HOW: As SheetSpriteDraw, but 0x1000 is the sprite's own size and the palette is
 *   its own.
 * Entry: the place, the sheet, the sprite, the two scales, the flip.
 * Exit: nothing.
 */
void SheetSpriteDrawFine(s16 x, s16 y, const SpriteSheet *sheet, u16 index, u16 scale_x, u16 scale_y, u8 flip) {
    const Sprite *sprite;
    Placed at;
    s16 left;
    s16 top;
    s16 right;
    s16 bottom;

    sprite = &sheet->sprites[index];
    if (scale_x > 0xF000 || scale_x < 0x10 || scale_y > 0xE800 || scale_y < 0x10) {
        return;
    }
    left = view_middle_x - view_width / 2;
    top = view_middle_y - view_height / 2;
    right = view_middle_x + view_width / 2;
    bottom = view_middle_y + view_height / 2;
    ScreenWindowOpen(&left, &top, &right, &bottom);
    if (!SheetSpritePlace(&at, x, y, sprite, scale_x, scale_y, 0x1000, flip, left, top, right, bottom)) {
        return;
    }
    SheetSpriteBind(sprite, &sheet->palettes[sprite->palette]);
    SheetSpriteRectangle(&at, scale_x, scale_y, 0x1000);
}

/*
 * @routine 80011264 SheetSpriteDrawFull
 * WHAT IT DOES: Draws a sprite of 256 colours at its own size, cut to the view.
 * HOW: SheetSpriteDrawFullInWindow with half the view on each side.
 * Entry: the place, the sheet, the sprite, a flip that is not used, the light,
 *   0x100 for full. Exit: nothing.
 */
void SheetSpriteDrawFull(s16 x, s16 y, const SpriteSheet *sheet, u16 index, u16 flip, u16 bright) {
    SheetSpriteDrawFullInWindow(x, y, sheet, index, flip, bright, view_width / 2, view_height / 2);
}

/*
 * @routine 800112F4 SheetSpriteDrawFullInWindow
 * WHAT IT DOES: Draws a sprite of 256 colours at its own size with light on it,
 *   cut to a window round the view's middle.
 * HOW: Works in whole dots until the rectangle is written. The window is held
 *   inside the view. The palettes are counted in steps of 16 colours, so a
 *   sprite's 256 take up sixteen numbers.
 * Entry: as SheetSpriteDrawFull, and the window's half width and half height.
 * Exit: nothing.
 */
void SheetSpriteDrawFullInWindow(s16 x, s16 y, const SpriteSheet *sheet, u16 index, u16 flip, u16 bright, s16 half_width, s16 half_height) {
    const Sprite *sprite;
    s32 x0;
    s32 y0;
    s32 x1;
    s32 y1;
    s32 s;
    s32 t;
    s16 left;
    s16 top;
    s16 right;
    s16 bottom;

    sprite = &sheet->sprites[index];
    x0 = x + view_middle_x;
    y0 = y + view_middle_y;
    x1 = x0 + sprite->width;
    y1 = y0 + sprite->height;
    s = 0;
    t = 0;
    left = view_middle_x - half_width;
    right = view_middle_x + half_width;
    top = view_middle_y - half_height;
    bottom = view_middle_y + half_height;
    if (left < view_middle_x - view_width / 2) {
        left = view_middle_x - view_width / 2;
    }
    if (right > view_middle_x + view_width / 2) {
        right = view_middle_x + view_width / 2;
    }
    if (top < view_middle_y - view_height / 2) {
        top = view_middle_y - view_height / 2;
    }
    if (bottom > view_middle_y + view_height / 2) {
        bottom = view_middle_y + view_height / 2;
    }
    ScreenWindowOpen(&left, &top, &right, &bottom);
    if (x0 >= right || y0 >= bottom || x1 < left || y1 < top) {
        return;
    }
    if (x0 < left) {
        s = left - x0;
        x0 = left;
    }
    if (y0 < top) {
        t = top - y0;
        y0 = top;
    }
    if (x1 >= right) {
        x1 = right - 1;
    }
    if (y1 >= bottom) {
        y1 = bottom - 1;
    }
    gDPLoadTextureTile_8b(gfx_next++, sprite->image, G_IM_FMT_CI, sprite->width, sprite->height, 0, 0, sprite->width, sprite->height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
    if (bright != FULL_BRIGHT) {
        gDPSetCombine(gfx_next++, COMBINE_LIT_0, COMBINE_LIT_1);
        gDPSetPrimColor(gfx_next++, 0, 0, bright, bright, bright, 0xFF);
    }
    gDPLoadTLUT_pal256(gfx_next++, &sheet->wide[sprite->palette]);
    gSPTextureRectangle(gfx_next++, x0 << 2, y0 << 2, x1 << 2, y1 << 2, 0, s << 5, t << 5, ONE_TO_ONE, ONE_TO_ONE);
    if (bright != FULL_BRIGHT) {
        gSPDisplayList(gfx_next++, flat_dl);
    }
}
