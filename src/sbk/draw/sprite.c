/* Sprites straight on the screen, and the plain box: each is measured from the
 * middle of the view, cut to the view's edges and drawn as one rectangle. */
#include "sbk.h"

#define CI 2                    /* a texture of palette indexes */
#define CLAMP 2
#define PALETTE_BYTES 32
#define ONE_TO_ONE (1 << 10)    /* a texture step of one texel a pixel */
#define HALF_TEXEL 16
#define FILTER_POINT 0
#define FILTER_AVERAGE (3 << G_MDSFT_TEXTFILT)

/* texel times the primitive colour, in both cycles */
#define COMBINE_TINT_0 0x119623
#define COMBINE_TINT_1 0xFF2FFFFF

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

extern u16 dark_palette[16];      /* a palette of one colour, nearly black */
extern Gfx flat_dl[];        /* back to the state sprites are drawn in */
extern s16 frame_counter;          /* counts frames */
extern Gfx *gfx_next;         /* the end of the display list being built */
extern s16 view_width;          /* the view's width, height and middle */
extern s16 view_height;
extern s16 view_middle_x;
extern s16 view_middle_y;

/*
 * @routine 80045A78 SpriteDraw
 * WHAT IT DOES: Draws a sprite of 16 colours.
 * HOW: Left out when no part of it is in the view; what the cut takes off at
 *   the left and top is added to the texture's start. The tile is loaded one
 *   texel wider and higher than the sprite is.
 * Entry: the place from the view's middle, the sheet, the sprite. Exit: nothing.
 */
void SpriteDraw(s16 x, s16 y, SpriteSheet *sheet, u16 index) {
    Sprite *sprite;
    s32 unused1[1];
    s32 palettes;
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s32 s;
    s32 t;

    palettes = sheet->count * 8 + (s32)sheet + 8;
    left = x + view_middle_x;
    top = y + view_middle_y;
    sprite = (Sprite *)((s32)sheet + index * 8 + 8);
    right = sprite->width + left;
    bottom = sprite->height + top;
    s = 0;
    t = 0;
    if (left < view_middle_x + view_width / 2 && top < view_middle_y + view_height / 2 && right >= view_middle_x - view_width / 2 && bottom >= view_middle_y - view_height / 2) {
        if (left < view_middle_x - view_width / 2) {
            s = (view_middle_x - view_width / 2) - left;
            left = view_middle_x - view_width / 2;
        }
        if (top < view_middle_y - view_height / 2) {
            t = (view_middle_y - view_height / 2) - top;
            top = view_middle_y - view_height / 2;
        }
        if (right >= view_middle_x + view_width / 2) {
            right = view_middle_x + view_width / 2;
        }
        if (bottom >= view_middle_y + view_height / 2) {
            bottom = view_middle_y + view_height / 2;
        }
        gDPLoadTextureTile_4b(gfx_next++, sprite->texels + (s32)sheet, CI, sprite->width, sprite->height, 0, 0, sprite->width, sprite->height, 0, CLAMP, CLAMP, 0, 0, 0, 0);
        gDPLoadTLUT_pal16(gfx_next++, 0, sprite->palette * PALETTE_BYTES + palettes);
        gSPTextureRectangle(gfx_next++, left << 2, top << 2, right << 2, bottom << 2, 0, s << 5, t << 5, ONE_TO_ONE, ONE_TO_ONE);
    }
}

/*
 * @routine 80045E84 SpriteDrawGlowing
 * WHAT IT DOES: Draws a sprite that glows between white and yellow, for what is chosen.
 * HOW: As SpriteDraw, in a colour whose blue goes up and down once in 32
 *   frames; then the usual state is set again.
 * Entry: the place from the view's middle, the sheet, the sprite. Exit: nothing.
 */
void SpriteDrawGlowing(s16 x, s16 y, SpriteSheet *sheet, u16 index) {
    Sprite *sprite;
    s32 unused1[1];
    s32 palettes;
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s32 s;
    s32 t;
    s32 level;

    palettes = sheet->count * 8 + (s32)sheet + 8;
    left = x + view_middle_x;
    top = y + view_middle_y;
    sprite = (Sprite *)((s32)sheet + index * 8 + 8);
    right = sprite->width + left;
    bottom = sprite->height + top;
    s = 0;
    t = 0;
    if (left < view_middle_x + view_width / 2 && top < view_middle_y + view_height / 2 && right >= view_middle_x - view_width / 2 && bottom >= view_middle_y - view_height / 2) {
        if (left < view_middle_x - view_width / 2) {
            s = (view_middle_x - view_width / 2) - left;
            left = view_middle_x - view_width / 2;
        }
        if (top < view_middle_y - view_height / 2) {
            t = (view_middle_y - view_height / 2) - top;
            top = view_middle_y - view_height / 2;
        }
        if (right >= view_middle_x + view_width / 2) {
            right = view_middle_x + view_width / 2;
        }
        if (bottom >= view_middle_y + view_height / 2) {
            bottom = view_middle_y + view_height / 2;
        }
        level = frame_counter & 0x1F;
        if (level > 16) {
            level = 32 - level;
        }
        level = level * 16;
        if (level > 255) {
            level = 255;
        }
        gDPPipeSync(gfx_next++);
        gDPSetCombine(gfx_next++, COMBINE_TINT_0, COMBINE_TINT_1);
        gDPSetPrimColor(gfx_next++, 0, 0, 255, 255, level, 255);
        gDPLoadTextureTile_4b(gfx_next++, sprite->texels + (s32)sheet, CI, sprite->width, sprite->height, 0, 0, sprite->width, sprite->height, 0, CLAMP, CLAMP, 0, 0, 0, 0);
        gDPLoadTLUT_pal16(gfx_next++, 0, sprite->palette * PALETTE_BYTES + palettes);
        gSPTextureRectangle(gfx_next++, left << 2, top << 2, right << 2, bottom << 2, 0, s << 5, t << 5, ONE_TO_ONE, ONE_TO_ONE);
        gSPDisplayList(gfx_next++, flat_dl);
    }
}

/*
 * @routine 80046358 SpriteDrawDark
 * WHAT IT DOES: Draws a sprite's dark shape, for what cannot be chosen.
 * HOW: As SpriteDraw, with a palette of one colour in place of its own.
 * Entry: the place from the view's middle, the sheet, the sprite. Exit: nothing.
 */
void SpriteDrawDark(s16 x, s16 y, SpriteSheet *sheet, u16 index) {
    Sprite *sprite;
    s32 unused1[1];
    s32 palettes;
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s32 s;
    s32 t;

    left = x + view_middle_x;
    top = y + view_middle_y;
    sprite = (Sprite *)((s32)sheet + index * 8 + 8);
    right = sprite->width + left;
    bottom = sprite->height + top;
    s = 0;
    t = 0;
    if (left < view_middle_x + view_width / 2 && top < view_middle_y + view_height / 2 && right >= view_middle_x - view_width / 2 && bottom >= view_middle_y - view_height / 2) {
        if (left < view_middle_x - view_width / 2) {
            s = (view_middle_x - view_width / 2) - left;
            left = view_middle_x - view_width / 2;
        }
        if (top < view_middle_y - view_height / 2) {
            t = (view_middle_y - view_height / 2) - top;
            top = view_middle_y - view_height / 2;
        }
        if (right >= view_middle_x + view_width / 2) {
            right = view_middle_x + view_width / 2;
        }
        if (bottom >= view_middle_y + view_height / 2) {
            bottom = view_middle_y + view_height / 2;
        }
        gDPLoadTextureTile_4b(gfx_next++, sprite->texels + (s32)sheet, CI, sprite->width, sprite->height, 0, 0, sprite->width, sprite->height, 0, CLAMP, CLAMP, 0, 0, 0, 0);
        gDPLoadTLUT_pal16(gfx_next++, 0, dark_palette);
        gSPTextureRectangle(gfx_next++, left << 2, top << 2, right << 2, bottom << 2, 0, s << 5, t << 5, ONE_TO_ONE, ONE_TO_ONE);
    }
}

/*
 * @routine 80046748 BoxFill
 * WHAT IT DOES: Fills a box with one colour.
 * HOW: Cut to the view as the sprites are, then a rectangle in fill mode; the
 *   usual state is set again after it.
 * Entry: the place from the view's middle, the size, the colour. Exit: nothing.
 */
void BoxFill(s16 x, s16 y, s16 width, s16 height, u8 red, u8 green, u8 blue) {
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;

    left = x + view_middle_x;
    top = y + view_middle_y;
    right = width + left;
    bottom = height + top;
    if (left >= view_middle_x + view_width / 2) {
        return;
    }
    if (top >= view_middle_y + view_height / 2) {
        return;
    }
    if (right < view_middle_x - view_width / 2) {
        return;
    }
    if (bottom < view_middle_y - view_height / 2) {
        return;
    }
    if (left < view_middle_x - view_width / 2) {
        left = view_middle_x - view_width / 2;
    }
    if (top < view_middle_y - view_height / 2) {
        top = view_middle_y - view_height / 2;
    }
    if (right >= view_middle_x + view_width / 2) {
        right = view_middle_x + view_width / 2;
    }
    if (bottom >= view_middle_y + view_height / 2) {
        bottom = view_middle_y + view_height / 2;
    }
    gDPPipeSync(gfx_next++);
    gDPSetCycleType(gfx_next++, G_CYC_FILL);
    gDPSetRenderMode(gfx_next++, 0, 0);
    gDPSetFillColor(gfx_next++, GPACK_RGBA5551(red, green, blue, 1) << 16 | GPACK_RGBA5551(red, green, blue, 1));
    gDPFillRectangle(gfx_next++, left, top, right - 1, bottom - 1);
    gSPDisplayList(gfx_next++, flat_dl);
}

/*
 * @routine 80046970 SpriteDrawFullPalette
 * WHAT IT DOES: Draws a sprite of 256 colours.
 * HOW: As SpriteDraw, with a byte a texel and the whole palette loaded.
 * Entry: the place from the view's middle, the sheet, the sprite. Exit: nothing.
 */
void SpriteDrawFullPalette(s16 x, s16 y, SpriteSheet *sheet, u16 index) {
    Sprite *sprite;
    s32 unused1[1];
    s32 palettes;
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s32 s;
    s32 t;

    palettes = sheet->count * 8 + (s32)sheet + 8;
    left = x + view_middle_x;
    top = y + view_middle_y;
    sprite = (Sprite *)((s32)sheet + index * 8 + 8);
    right = sprite->width + left;
    bottom = sprite->height + top;
    s = 0;
    t = 0;
    if (left < view_middle_x + view_width / 2 && top < view_middle_y + view_height / 2 && right >= view_middle_x - view_width / 2 && bottom >= view_middle_y - view_height / 2) {
        if (left < view_middle_x - view_width / 2) {
            s = (view_middle_x - view_width / 2) - left;
            left = view_middle_x - view_width / 2;
        }
        if (top < view_middle_y - view_height / 2) {
            t = (view_middle_y - view_height / 2) - top;
            top = view_middle_y - view_height / 2;
        }
        if (right >= view_middle_x + view_width / 2) {
            right = view_middle_x + view_width / 2;
        }
        if (bottom >= view_middle_y + view_height / 2) {
            bottom = view_middle_y + view_height / 2;
        }
        gDPLoadTextureTile_8b(gfx_next++, sprite->texels + (s32)sheet, CI, sprite->width, sprite->height, 0, 0, sprite->width, sprite->height, 0, CLAMP, CLAMP, 0, 0, 0, 0);
        gDPLoadTLUT_pal256(gfx_next++, sprite->palette * PALETTE_BYTES + palettes);
        gSPTextureRectangle(gfx_next++, left << 2, top << 2, right << 2, bottom << 2, 0, s << 5, t << 5, ONE_TO_ONE, ONE_TO_ONE);
    }
}

/*
 * @routine 80046D68 SpriteDrawRecoloured
 * WHAT IT DOES: Draws a sprite of 16 colours in any palette of its sheet.
 * HOW: As SpriteDraw, with the palette's number from the caller.
 * Entry: the place from the view's middle, the sheet, the sprite, the palette. Exit: nothing.
 */
void SpriteDrawRecoloured(s16 x, s16 y, SpriteSheet *sheet, u16 index, u16 palette) {
    Sprite *sprite;
    s32 unused1[1];
    s32 palettes;
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s32 s;
    s32 t;

    palettes = sheet->count * 8 + (s32)sheet + 8;
    left = x + view_middle_x;
    top = y + view_middle_y;
    sprite = (Sprite *)((s32)sheet + index * 8 + 8);
    right = sprite->width + left;
    bottom = sprite->height + top;
    s = 0;
    t = 0;
    if (left < view_middle_x + view_width / 2 && top < view_middle_y + view_height / 2 && right >= view_middle_x - view_width / 2 && bottom >= view_middle_y - view_height / 2) {
        if (left < view_middle_x - view_width / 2) {
            s = (view_middle_x - view_width / 2) - left;
            left = view_middle_x - view_width / 2;
        }
        if (top < view_middle_y - view_height / 2) {
            t = (view_middle_y - view_height / 2) - top;
            top = view_middle_y - view_height / 2;
        }
        if (right >= view_middle_x + view_width / 2) {
            right = view_middle_x + view_width / 2;
        }
        if (bottom >= view_middle_y + view_height / 2) {
            bottom = view_middle_y + view_height / 2;
        }
        gDPLoadTextureTile_4b(gfx_next++, sprite->texels + (s32)sheet, CI, sprite->width, sprite->height, 0, 0, sprite->width, sprite->height, 0, CLAMP, CLAMP, 0, 0, 0, 0);
        gDPLoadTLUT_pal16(gfx_next++, 0, palette * PALETTE_BYTES + palettes);
        gSPTextureRectangle(gfx_next++, left << 2, top << 2, right << 2, bottom << 2, 0, s << 5, t << 5, ONE_TO_ONE, ONE_TO_ONE);
    }
}

/*
 * @routine 80047174 SpriteDrawShrunk
 * WHAT IT DOES: Draws a sprite at a half, a quarter and so on of its size, about its
 *   middle.
 * HOW: The texture's step is shifted up as the size is shifted down, and the
 *   texels are averaged while it is drawn. The scale is unsigned, so the test
 *   for a negative one never holds.
 * Entry: the place from the view's middle, the sheet, the sprite, the power of two
 *   it is shrunk by. Exit: nothing.
 */
void SpriteDrawShrunk(s16 x, s16 y, SpriteSheet *sheet, u16 index, u16 scale) {
    Sprite *sprite;
    s32 unused1[1];
    s32 palettes;
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s32 s;
    s32 t;
    s32 unused2;

    if (scale < 0) {
        return;
    }
    palettes = sheet->count * 8 + (s32)sheet + 8;
    left = x + view_middle_x;
    top = y + view_middle_y;
    sprite = (Sprite *)((s32)sheet + index * 8 + 8);
    left = (sprite->width - (sprite->width >> scale)) / 2 + left;
    top = (sprite->height - (sprite->height >> scale)) / 2 + top;
    right = (sprite->width >> scale) + left;
    bottom = (sprite->height >> scale) + top;
    s = 0;
    t = 0;
    if (left >= view_middle_x + view_width / 2) {
        return;
    }
    if (top >= view_middle_y + view_height / 2) {
        return;
    }
    if (right < view_middle_x - view_width / 2) {
        return;
    }
    if (bottom < view_middle_y - view_height / 2) {
        return;
    }
    if (left < view_middle_x - view_width / 2) {
        s = (view_middle_x - view_width / 2) - left;
        left = view_middle_x - view_width / 2;
    }
    if (top < view_middle_y - view_height / 2) {
        t = (view_middle_y - view_height / 2) - top;
        top = view_middle_y - view_height / 2;
    }
    if (right >= view_middle_x + view_width / 2) {
        right = view_middle_x + view_width / 2;
    }
    if (bottom >= view_middle_y + view_height / 2) {
        bottom = view_middle_y + view_height / 2;
    }
    gDPPipeSync(gfx_next++);
    gDPSetTextureFilter(gfx_next++, FILTER_AVERAGE);
    gDPLoadTextureTile_4b(gfx_next++, sprite->texels + (s32)sheet, CI, sprite->width, sprite->height, 0, 0, sprite->width, sprite->height, 0, CLAMP, CLAMP, 0, 0, 0, 0);
    gDPLoadTLUT_pal16(gfx_next++, 0, sprite->palette * PALETTE_BYTES + palettes);
    gSPTextureRectangle(gfx_next++, left << 2, top << 2, right << 2, bottom << 2, 0, (s << 5) + HALF_TEXEL, (t << 5) + HALF_TEXEL, 1 << (scale + 10), 1 << (scale + 10));
    gDPPipeSync(gfx_next++);
    gDPSetTextureFilter(gfx_next++, FILTER_POINT);
    gDPPipeSync(gfx_next++);
}

/*
 * @routine 8004767C SpriteDrawShrunkRecoloured
 * WHAT IT DOES: Draws a sprite shrunk, in any palette of its sheet.
 * HOW: As SpriteDrawShrunk, with the palette's number from the caller.
 * Entry: the place from the view's middle, the sheet, the sprite, the palette, the
 *   power of two it is shrunk by. Exit: nothing.
 */
void SpriteDrawShrunkRecoloured(s16 x, s16 y, SpriteSheet *sheet, u16 index, u16 palette, u16 scale) {
    Sprite *sprite;
    s32 unused1[1];
    s32 palettes;
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s32 s;
    s32 t;
    s32 unused2;

    if (scale < 0) {
        return;
    }
    palettes = sheet->count * 8 + (s32)sheet + 8;
    left = x + view_middle_x;
    top = y + view_middle_y;
    sprite = (Sprite *)((s32)sheet + index * 8 + 8);
    left = (sprite->width - (sprite->width >> scale)) / 2 + left;
    top = (sprite->height - (sprite->height >> scale)) / 2 + top;
    right = (sprite->width >> scale) + left;
    bottom = (sprite->height >> scale) + top;
    s = 0;
    t = 0;
    if (left >= view_middle_x + view_width / 2) {
        return;
    }
    if (top >= view_middle_y + view_height / 2) {
        return;
    }
    if (right < view_middle_x - view_width / 2) {
        return;
    }
    if (bottom < view_middle_y - view_height / 2) {
        return;
    }
    if (left < view_middle_x - view_width / 2) {
        s = (view_middle_x - view_width / 2) - left;
        left = view_middle_x - view_width / 2;
    }
    if (top < view_middle_y - view_height / 2) {
        t = (view_middle_y - view_height / 2) - top;
        top = view_middle_y - view_height / 2;
    }
    if (right >= view_middle_x + view_width / 2) {
        right = view_middle_x + view_width / 2;
    }
    if (bottom >= view_middle_y + view_height / 2) {
        bottom = view_middle_y + view_height / 2;
    }
    gDPPipeSync(gfx_next++);
    gDPSetTextureFilter(gfx_next++, FILTER_AVERAGE);
    gDPLoadTextureTile_4b(gfx_next++, sprite->texels + (s32)sheet, CI, sprite->width, sprite->height, 0, 0, sprite->width, sprite->height, 0, CLAMP, CLAMP, 0, 0, 0, 0);
    gDPLoadTLUT_pal16(gfx_next++, 0, palette * PALETTE_BYTES + palettes);
    gSPTextureRectangle(gfx_next++, left << 2, top << 2, right << 2, bottom << 2, 0, (s << 5) + HALF_TEXEL, (t << 5) + HALF_TEXEL, 1 << (scale + 10), 1 << (scale + 10));
    gDPPipeSync(gfx_next++);
    gDPSetTextureFilter(gfx_next++, FILTER_POINT);
    gDPPipeSync(gfx_next++);
}
