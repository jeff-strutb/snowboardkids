/* Sprites out of a sheet, drawn as rectangles. Places are dots from the middle
 * of the view; each routine cuts the sprite to the part of the view it may draw
 * on. They differ in how they size it, light it and cut it. The rectangle's
 * edges are in quarters of a dot, its place in the texture in 32nds. */
#include "sbk.h"

#define PALETTE_BYTES 32        /* 16 colours */
#define FULL_BRIGHT 0x100
#define BIGGEST 0x200           /* sixteen times its own size; 0x20 is its size */
#define PALETTE_WHITE 0xFE      /* stands for the palette outside of the sheet */
#define K0 0x80000000

/* the colour is the texture's times the primitive colour */
#define COMBINE_LIT_0 0x119623
#define COMBINE_LIT_1 0xFF2FFFFF

#define FILTER_POINT (0 << G_MDSFT_TEXTFILT)
#define FILTER_AVERAGE (3 << G_MDSFT_TEXTFILT)

/* the bytes of a texture's line in 64 bit words */
#define LINE_4B(width) ((((width) + 1) >> 1) + 7 >> 3)
#define LINE_8B(width) ((width) + 8 >> 3)

/* a texture of 16 colours, loaded as one of half the width with 256 */
#define LOAD_TEXTURE_4B(image, width, height) \
    gDPSetTextureImage(gfx_next++, G_IM_FMT_CI, G_IM_SIZ_8b, (width) >> 1, image) \
    gDPSetTile(gfx_next++, G_IM_FMT_CI, G_IM_SIZ_8b, LINE_4B(width), 0, 7, 0, 2, 0, 0, 2, 0, 0) \
    gDPLoadSync(gfx_next++) \
    gDPLoadTile(gfx_next++, 7, 0, 0, (width) << 1, (height) << 2) \
    gDPPipeSync(gfx_next++) \
    gDPSetTile(gfx_next++, G_IM_FMT_CI, G_IM_SIZ_4b, LINE_4B(width), 0, 0, 0, 2, 0, 0, 2, 0, 0) \
    gDPSetTileSize(gfx_next++, 0, 0, 0, (width) << 2, (height) << 2)

#define LOAD_TEXTURE_8B(image, width, height) \
    gDPSetTextureImage(gfx_next++, G_IM_FMT_CI, G_IM_SIZ_8b, width, image) \
    gDPSetTile(gfx_next++, G_IM_FMT_CI, G_IM_SIZ_8b, LINE_8B(width), 0, 7, 0, 2, 0, 0, 2, 0, 0) \
    gDPLoadSync(gfx_next++) \
    gDPLoadTile(gfx_next++, 7, 0, 0, (width) << 2, (height) << 2) \
    gDPPipeSync(gfx_next++) \
    gDPSetTile(gfx_next++, G_IM_FMT_CI, G_IM_SIZ_8b, LINE_8B(width), 0, 0, 0, 2, 0, 0, 2, 0, 0) \
    gDPSetTileSize(gfx_next++, 0, 0, 0, (width) << 2, (height) << 2)

#define LOAD_PALETTE(image, last) \
    gDPSetTextureImage(gfx_next++, G_IM_FMT_RGBA, G_IM_SIZ_16b, 1, image) \
    gDPTileSync(gfx_next++) \
    gDPSetTile(gfx_next++, 0, 0, 0, 0x100, 7, 0, 0, 0, 0, 0, 0, 0) \
    gDPLoadSync(gfx_next++) \
    gDPLoadTLUTCmd(gfx_next++, 7, last) \
    gDPPipeSync(gfx_next++)

typedef struct Sprite {
    s32 texels;                 /* from the start of the sheet */
    u16 palette;
    u8 width;
    u8 height;
} Sprite;

typedef struct SpriteSheet {
    s32 pad0;
    s32 count;
    Sprite sprites[1];          /* count of them, then the palettes */
} SpriteSheet;

extern u16 white_palette[16];      /* a palette outside of the sheets */
extern s16 tile_turns[8];       /* for each flip the way across, then down */
extern Gfx flat_dl[];        /* sets the drawing back to plain sprites */
extern Gfx *gfx_next;         /* where the display list has got to */
extern s16 view_width;          /* the view's width */
extern s16 view_height;          /* its height */
extern s16 view_middle_x;          /* its middle on the screen */
extern s16 view_middle_y;

void SheetSpriteDrawInWindow(s16 x, s16 y, SpriteSheet *sheet, u16 index, u16 scale_x, u16 scale_y, u8 flip, u8 palette, s16 left, s16 top, s16 right, s16 bottom);
void SheetSpriteDrawLitInWindow(s16 x, s16 y, SpriteSheet *sheet, u16 index, u16 scale_x, u16 scale_y, u8 flip, u16 bright, u8 palette, s16 left, s16 top, s16 right, s16 bottom);
void SheetSpriteDrawFullInWindow(s16, s16, SpriteSheet *, u16, u16, u16, s32, s32);
u16 *MatrixHeapAlloc(s32 bytes);

/*
 * @routine 8000EA80 SheetSpriteDrawPartOld
 * WHAT IT DOES: Draws a part of a sprite at any size. Nothing is known to reach
 *   it.
 * HOW: The part is a place and a size in the sprite; 0x20 is its own size. What
 *   is cut off on the left or above moves the place in the texture on. The sheet
 *   is taken to lie in the machine's own addresses, so 0x80000000 is added.
 * Entry: the place on the screen, the sheet, the sprite, the two scales, the
 *   part. Exit: nothing.
 */
void SheetSpriteDrawPartOld(s16 x, s16 y, SpriteSheet *sheet, u16 index, u16 scale_x, u16 scale_y, u8 part_x, u8 part_y, u8 width, u8 height) {
    s32 unused;
    Sprite *sprite;
    s32 palettes;
    s32 x0;
    s32 y0;
    s32 x1;
    s32 y1;
    s32 s;
    s32 t;
    s32 unused2;
    s16 left;
    s16 top;
    s16 right;
    s16 bottom;

    sprite = (Sprite *)((s32)sheet + index * 8 + 8);
    palettes = sheet->count * 8 + (s32)sheet + 8;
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
    LOAD_TEXTURE_4B(sprite->texels + (s32)sheet + K0, sprite->width, sprite->height);
    LOAD_PALETTE(sprite->palette * PALETTE_BYTES + palettes + K0, 15);
    gSPTextureRectangle(gfx_next++, x0, y0, x1, y1, 0, s, t, (u16)(0x8000 / scale_x), (u16)(0x8000 / scale_y));
}

/*
 * @routine 8000F030 SheetSpriteDraw
 * WHAT IT DOES: Draws a sprite cut to the whole view.
 * HOW: SheetSpriteDrawInWindow with half the view on each side.
 * Entry: the place, the sheet, the sprite, the two scales (0x20 is its own size),
 *   the flip, the palette from 1 or 0 for its own. Exit: nothing.
 */
void SheetSpriteDraw(s16 x, s16 y, SpriteSheet *sheet, u16 index, u16 scale_x, u16 scale_y, u8 flip, u8 palette) {
    SheetSpriteDrawInWindow(x, y, sheet, index, scale_x, scale_y, flip, palette, view_width / 2, view_height / 2, view_width / 2, view_height / 2);
}

/*
 * @routine 8000F0EC SheetSpriteDrawInWindow
 * WHAT IT DOES: Draws a sprite at any size, flipped or not, cut to a window.
 * HOW: The window's four sides are distances from the view's middle, and never
 *   beyond the view. Flipping starts at the texture's last dot and steps
 *   backwards. An edge that reaches the window's is set a whole dot inside it.
 *   Palette 0xFF, which counts as number 0xFE, is the white one at white_palette.
 * Entry: as SheetSpriteDraw, and the window. Exit: nothing.
 */
void SheetSpriteDrawInWindow(s16 x, s16 y, SpriteSheet *sheet, u16 index, u16 scale_x, u16 scale_y, u8 flip, u8 palette, s16 left, s16 top, s16 right, s16 bottom) {
    s32 unused;
    Sprite *sprite;
    s32 palettes;
    s32 x0;
    s32 y0;
    s32 x1;
    s32 y1;
    s32 s;
    s32 t;
    s32 unused2[2];
    s16 way_x;
    s16 way_y;
    s16 left_edge;
    s16 top_edge;
    s16 right_edge;
    s16 bottom_edge;
    s32 number;

    sprite = (Sprite *)((s32)sheet + index * 8 + 8);
    palettes = sheet->count * 8 + (s32)sheet + 8;
    if (scale_x > BIGGEST || scale_x <= 0 || scale_y > BIGGEST || scale_y <= 0) {
        return;
    }
    flip &= 3;
    way_x = tile_turns[flip * 2];
    way_y = tile_turns[flip * 2 + 1];
    s = sprite->width;
    t = sprite->height;
    x0 = (x + view_middle_x) << 2;
    y0 = (y + view_middle_y) << 2;
    x1 = (((scale_x * s) << 2) >> 5) + x0;
    y1 = (((scale_y * t) << 2) >> 5) + y0;
    s = 0;
    t = 0;
    if (way_x == -1) {
        s = (sprite->width - 1) << 5;
    }
    if (way_y == -1) {
        t = (sprite->height - 1) << 5;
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
    top_edge = top << 2;
    bottom_edge = bottom << 2;
    left_edge = left << 2;
    right_edge = right << 2;
    if (x0 >= right_edge || y0 >= bottom_edge || x1 < left_edge || y1 < top_edge) {
        return;
    }
    if (x0 < left_edge) {
        s = (((left_edge - x0) << 3) << 5) / scale_x;
        if (way_x == -1) s = ((sprite->width - 1) << 5) - s;
        x0 = left_edge;
    }
    if (y0 < top_edge) {
        t = (((top_edge - y0) << 3) << 5) / scale_y;
        if (way_y == -1) t = ((sprite->height - 1) << 5) - t;
        y0 = top_edge;
    }
    if (x1 >= right_edge) {
        x1 = right_edge - 4;
    }
    if (y1 >= bottom_edge) {
        y1 = bottom_edge - 4;
    }
    if (palette == 0) {
        number = sprite->palette;
    } else {
        number = (u16)(palette - 1);
    }
    LOAD_TEXTURE_4B(sprite->texels + (s32)sheet, sprite->width, sprite->height);
    if (number != PALETTE_WHITE) {
        LOAD_PALETTE(number * PALETTE_BYTES + palettes, 15);
    } else {
        LOAD_PALETTE(white_palette, 15);
    }
    gSPTextureRectangle(gfx_next++, x0, y0, x1, y1, 0, s, t, (u16)((u16)(0x8000 / scale_x) * way_x), (u16)((u16)(0x8000 / scale_y) * way_y));
}

/*
 * @routine 8000F8AC SheetSpriteDrawLit
 * WHAT IT DOES: Draws a sprite with light on it, cut to the whole view.
 * HOW: SheetSpriteDrawLitInWindow with half the view on each side.
 * Entry: as SheetSpriteDraw, with the light before the palette, 0x100 for full.
 * Exit: nothing.
 */
void SheetSpriteDrawLit(s16 x, s16 y, SpriteSheet *sheet, u16 index, u16 scale_x, u16 scale_y, u8 flip, u16 bright, u8 palette) {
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
void SheetSpriteDrawLitInWindow(s16 x, s16 y, SpriteSheet *sheet, u16 index, u16 scale_x, u16 scale_y, u8 flip, u16 bright, u8 palette, s16 left, s16 top, s16 right, s16 bottom) {
    s32 unused;
    Sprite *sprite;
    s32 palettes;
    s32 x0;
    s32 y0;
    s32 x1;
    s32 y1;
    s32 s;
    s32 t;
    s32 unused2[3];
    s16 way_x;
    s16 way_y;
    s16 top_edge;
    s16 bottom_edge;
    s16 left_edge;
    s16 right_edge;
    s32 unused3[3];
    u16 unused4;
    u16 number;

    sprite = (Sprite *)((s32)sheet + index * 8 + 8);
    palettes = sheet->count * 8 + (s32)sheet + 8;
    if (scale_x > BIGGEST || scale_x <= 0 || scale_y > BIGGEST || scale_y <= 0) {
        return;
    }
    flip &= 3;
    way_x = tile_turns[flip * 2];
    way_y = tile_turns[flip * 2 + 1];
    s = sprite->width;
    t = sprite->height;
    x0 = (x + view_middle_x) << 2;
    y0 = (y + view_middle_y) << 2;
    x1 = (((scale_x * s) << 2) >> 5) + x0;
    y1 = (((scale_y * t) << 2) >> 5) + y0;
    s = 0;
    t = 0;
    if (way_x == -1) {
        s = (sprite->width - 1) << 5;
    }
    if (way_y == -1) {
        t = (sprite->height - 1) << 5;
    }
    top_edge = (view_middle_y - top) << 2;
    bottom_edge = (view_middle_y + bottom) << 2;
    left_edge = (view_middle_x - left) << 2;
    right_edge = (view_middle_x + right) << 2;
    if (x0 >= right_edge || y0 >= bottom_edge || x1 < left_edge || y1 < top_edge) {
        return;
    }
    if (x0 < left_edge) {
        s = (((left_edge - x0) << 3) << 5) / scale_x;
        if (way_x == -1) s = ((sprite->width - 1) << 5) - s;
        x0 = left_edge;
    }
    if (y0 < top_edge) {
        t = (((top_edge - y0) << 3) << 5) / scale_y;
        if (way_y == -1) t = ((sprite->height - 1) << 5) - t;
        y0 = top_edge;
    }
    if (x1 >= right_edge) {
        x1 = right_edge - 4;
    }
    if (y1 >= bottom_edge) {
        y1 = bottom_edge - 4;
    }
    if (palette == 0) {
        number = sprite->palette;
    } else {
        number = palette - 1;
    }
    if (bright != FULL_BRIGHT) {
        gDPPipeSync(gfx_next++);
        gDPSetCombine(gfx_next++, COMBINE_LIT_0, COMBINE_LIT_1);
        gDPSetPrimColor(gfx_next++, 0, 0, bright, bright, bright, 0xFF);
    }
    LOAD_TEXTURE_4B(sprite->texels + (s32)sheet, sprite->width, sprite->height);
    LOAD_PALETTE(number * PALETTE_BYTES + palettes, 15);
    gSPTextureRectangle(gfx_next++, x0, y0, x1, y1, 0, s, t, (u16)((u16)(0x8000 / scale_x) * way_x), (u16)((u16)(0x8000 / scale_y) * way_y));
    if (bright != FULL_BRIGHT) {
        gSPDisplayList(gfx_next++, flat_dl);
    }
}

/*
 * @routine 80010074 SheetSpriteDrawHalfLit
 * WHAT IT DOES: Draws a sprite at half its size with light on it.
 * HOW: The light is in the palette: a copy of its sixteen colours is made in the
 *   frame's own memory, each part of a colour times the light, but colours that
 *   are not seen stay. The filter averages four dots into one. What is cut off
 *   on the left moves the texture on by as many of its dots, half of what it
 *   should be.
 * Entry: the place, the sheet, the sprite, the light, 0x100 for full.
 * Exit: nothing.
 */
void SheetSpriteDrawHalfLit(s16 x, s16 y, SpriteSheet *sheet, u16 index, u16 bright) {
    s32 unused;
    Sprite *sprite;
    s32 palettes;
    s32 x0;
    s32 y0;
    s32 x1;
    s32 y1;
    s32 s;
    s32 t;
    u16 *lit;
    u16 *to;
    u16 *from;
    s32 i;
    u16 red;
    u16 green;
    u16 blue;

    sprite = (Sprite *)((s32)sheet + index * 8 + 8);
    palettes = sheet->count * 8 + (s32)sheet + 8;
    x0 = x + view_middle_x;
    y0 = y + view_middle_y;
    x1 = (sprite->width >> 1) + x0;
    y1 = (sprite->height >> 1) + y0;
    s = 0;
    t = 0;
    if (x0 < view_middle_x + view_width / 2 && y0 < view_middle_y + view_height / 2 && x1 >= view_middle_x - view_width / 2 && y1 >= view_middle_y - view_height / 2) {
        if (x0 < view_middle_x - view_width / 2) {
            s = view_middle_x - view_width / 2 - x0;
            x0 = view_middle_x - view_width / 2;
        }
        if (y0 < view_middle_y - view_height / 2) {
            t = view_middle_y - view_height / 2 - y0;
            y0 = view_middle_y - view_height / 2;
        }
        if (x1 >= view_middle_x + view_width / 2) {
            x1 = view_middle_x + view_width / 2;
        }
        if (y1 >= view_middle_y + view_height / 2) {
            y1 = view_middle_y + view_height / 2;
        }
        gDPPipeSync(gfx_next++);
        gDPSetTextureFilter(gfx_next++, FILTER_AVERAGE);
        from = (u16 *)(sprite->palette * PALETTE_BYTES + palettes);
        lit = MatrixHeapAlloc(PALETTE_BYTES);
        to = lit;
        for (i = 0; i < 16; i++) {
            to[i] = from[i];
            if (to[i] & 1) {
                red = (to[i] >> 11) & 0x1F;
                green = (to[i] >> 6) & 0x1F;
                blue = (to[i] >> 1) & 0x1F;
                red = red * bright / 256;
                green = green * bright / 256;
                blue = blue * bright / 256;
                to[i] = (red << 11) | (green << 6) | (blue << 1) | 1;
            }
        }
        LOAD_PALETTE(lit, 15);
        LOAD_TEXTURE_4B(sprite->texels + (s32)sheet, sprite->width, sprite->height);
        gSPTextureRectangle(gfx_next++, x0 << 2, y0 << 2, x1 << 2, y1 << 2, 0, s * 0x20 + 0x10, t * 0x20 + 0x10, 0x800, 0x800);
        gDPPipeSync(gfx_next++);
        gDPSetTextureFilter(gfx_next++, FILTER_POINT);
        gDPPipeSync(gfx_next++);
    }
}

/*
 * @routine 8001061C SheetSpriteDrawPart
 * WHAT IT DOES: Draws a part of a sprite at any size.
 * HOW: SheetSpriteDrawPartOld again, with the part before the scales.
 * Entry: the place on the screen, the sheet, the sprite, the part, the two
 *   scales (0x20 is its own size). Exit: nothing.
 */
void SheetSpriteDrawPart(s16 x, s16 y, SpriteSheet *sheet, u16 index, u8 part_x, u8 part_y, u8 width, u8 height, u16 scale_x, u16 scale_y) {
    s32 unused;
    Sprite *sprite;
    s32 palettes;
    s32 x0;
    s32 y0;
    s32 x1;
    s32 y1;
    s32 s;
    s32 t;
    s32 unused2;
    s16 left;
    s16 top;
    s16 right;
    s16 bottom;

    sprite = (Sprite *)((s32)sheet + index * 8 + 8);
    palettes = sheet->count * 8 + (s32)sheet + 8;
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
    LOAD_TEXTURE_4B(sprite->texels + (s32)sheet + K0, sprite->width, sprite->height);
    LOAD_PALETTE(sprite->palette * PALETTE_BYTES + palettes + K0, 15);
    gSPTextureRectangle(gfx_next++, x0, y0, x1, y1, 0, s, t, (u16)(0x8000 / scale_x), (u16)(0x8000 / scale_y));
}

/*
 * @routine 80010BCC SheetSpriteDrawFine
 * WHAT IT DOES: Draws a sprite at any size with finer scales. Nothing is known
 *   to reach it.
 * HOW: As SheetSpriteDraw, but 0x1000 is the sprite's own size, the palette is its
 *   own, and 0x80000000 is added to the sheet's addresses.
 * Entry: the place, the sheet, the sprite, the two scales, the flip.
 * Exit: nothing.
 */
void SheetSpriteDrawFine(s16 x, s16 y, SpriteSheet *sheet, u16 index, u16 scale_x, u16 scale_y, u8 flip) {
    s32 unused;
    Sprite *sprite;
    s32 palettes;
    s32 x0;
    s32 y0;
    s32 x1;
    s32 y1;
    s32 s;
    s32 t;
    s32 unused2[2];
    s16 way_x;
    s16 way_y;
    s16 top;
    s16 bottom;
    s16 left;
    s16 right;

    sprite = (Sprite *)((s32)sheet + index * 8 + 8);
    palettes = sheet->count * 8 + (s32)sheet + 8;
    if (scale_x > 0xF000 || scale_x < 0x10 || scale_y > 0xE800 || scale_y < 0x10) {
        return;
    }
    flip &= 3;
    way_x = tile_turns[flip * 2];
    way_y = tile_turns[flip * 2 + 1];
    s = sprite->width;
    t = sprite->height;
    x0 = (x + view_middle_x) << 2;
    y0 = (y + view_middle_y) << 2;
    x1 = ((scale_x * s) << 2) / 0x1000 + x0;
    y1 = ((scale_y * t) << 2) / 0x1000 + y0;
    s = 0;
    t = 0;
    if (way_x == -1) {
        s = (sprite->width - 1) << 5;
    }
    if (way_y == -1) {
        t = (sprite->height - 1) << 5;
    }
    top = (view_middle_y - view_height / 2) << 2;
    bottom = (view_middle_y + view_height / 2) << 2;
    left = (view_middle_x - view_width / 2) << 2;
    right = (view_middle_x + view_width / 2) << 2;
    if (x0 >= right || y0 >= bottom || x1 < left || y1 < top) {
        return;
    }
    if (x0 < left) {
        s = (((left - x0) << 3) << 12) / scale_x;
        if (way_x == -1) s = ((sprite->width - 1) << 5) - s;
        x0 = left;
    }
    if (y0 < top) {
        t = (((top - y0) << 3) << 12) / scale_y;
        if (way_y == -1) t = ((sprite->height - 1) << 5) - t;
        y0 = top;
    }
    if (x1 >= right) {
        x1 = right - 4;
    }
    if (y1 >= bottom) {
        y1 = bottom - 4;
    }
    LOAD_TEXTURE_4B(sprite->texels + (s32)sheet + K0, sprite->width, sprite->height);
    LOAD_PALETTE(sprite->palette * PALETTE_BYTES + palettes + K0, 15);
    gSPTextureRectangle(gfx_next++, x0, y0, x1, y1, 0, s, t, (u16)((u16)(0x400000 / scale_x) * way_x), (u16)((u16)(0x400000 / scale_y) * way_y));
}

/*
 * @routine 80011264 SheetSpriteDrawFull
 * WHAT IT DOES: Draws a sprite of 256 colours at its own size, cut to the view.
 * HOW: SheetSpriteDrawFullInWindow with half the view on each side.
 * Entry: the place, the sheet, the sprite, a flip that is not used, the light,
 *   0x100 for full. Exit: nothing.
 */
void SheetSpriteDrawFull(x, y, sheet, index, flip, bright)
    s16 x;
    s16 y;
    SpriteSheet *sheet;
    u16 index;
    u16 flip;
    u16 bright;
{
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
void SheetSpriteDrawFullInWindow(x, y, sheet, index, flip, bright, half_width, half_height)
    s16 x;
    s16 y;
    SpriteSheet *sheet;
    u16 index;
    u16 flip;
    u16 bright;
    s16 half_width;
    s16 half_height;
{
    s32 unused;
    Sprite *sprite;
    s32 palettes;
    s32 unused2[5];
    s32 x0;
    s32 y0;
    s32 x1;
    s32 y1;
    s32 s;
    s32 t;
    s32 unused3[3];
    s16 left;
    s16 top;
    s16 right;
    s16 bottom;

    sprite = (Sprite *)((s32)sheet + index * 8 + 8);
    palettes = sheet->count * 8 + (s32)sheet + 8;
    s = sprite->width;
    x0 = x + view_middle_x;
    y0 = y + view_middle_y;
    x1 = x0 + s;
    y1 = sprite->height + y0;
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
    LOAD_TEXTURE_8B(sprite->texels + (s32)sheet, sprite->width, sprite->height);
    if (bright != FULL_BRIGHT) {
        gDPPipeSync(gfx_next++);
        gDPSetCombine(gfx_next++, COMBINE_LIT_0, COMBINE_LIT_1);
        gDPSetPrimColor(gfx_next++, 0, 0, bright, bright, bright, 0xFF);
    }
    LOAD_PALETTE(sprite->palette * PALETTE_BYTES + palettes, 255);
    gSPTextureRectangle(gfx_next++, x0 << 2, y0 << 2, x1 << 2, y1 << 2, 0, s << 5, t << 5, 0x400, 0x400);
    if (bright != FULL_BRIGHT) {
        gSPDisplayList(gfx_next++, flat_dl);
    }
}
