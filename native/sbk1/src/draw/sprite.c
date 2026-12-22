/* Sprites straight on the screen, and the plain box: each is measured from the
 * middle of the view, cut to the view's edges and drawn as one rectangle. */
#include "sbk.h"
#include "frame.h"

#define ONE_TO_ONE (1 << 10)    /* a texture step of one texel a pixel */
#define HALF_TEXEL 16
#define FILTER_POINT 0
#define FILTER_AVERAGE (3 << G_MDSFT_TEXTFILT)

/* texel times the primitive colour, in both cycles */
#define COMBINE_TINT_0 0x119623
#define COMBINE_TINT_1 0xFF2FFFFF

extern Gfx flat_dl[];        /* back to the state sprites are drawn in */
extern s16 frame_counter;          /* counts ticks */

/*
 * WHAT IT DOES: Finds where a sprite lies on the screen, cut to the view.
 * Entry: the place from the view's middle, the sprite; the rectangle to set.
 *   Exit: 0 when no part of it is in the view.
 */
static s32 SpriteCut(s16 x, s16 y, const Sprite *sprite, ScreenCut *cut) {
    cut->left = x + view_middle_x;
    cut->top = y + view_middle_y;
    cut->right = cut->left + sprite->width;
    cut->bottom = cut->top + sprite->height;
    cut->s = 0;
    cut->t = 0;
    return ScreenCutToView(cut, 0);
}

/*
 * WHAT IT DOES: The same for a sprite at a half, a quarter and so on of its size, about
 *   its middle.
 */
static s32 SpriteCutShrunk(s16 x, s16 y, const Sprite *sprite, u16 scale, ScreenCut *cut) {
    s32 width;
    s32 height;

    width = sprite->width >> scale;
    height = sprite->height >> scale;
    cut->left = (sprite->width - width) / 2 + x + view_middle_x;
    cut->top = (sprite->height - height) / 2 + y + view_middle_y;
    cut->right = cut->left + width;
    cut->bottom = cut->top + height;
    cut->s = 0;
    cut->t = 0;
    return ScreenCutToView(cut, 0);
}

/*
 * WHAT IT DOES: Binds a sprite's image, with the column and the row after it, and a
 *   palette of 16 colours.
 */
static void SpriteBind(const Sprite *sprite, const SbkPalette *palette) {
    gDPLoadTextureTile_4b(gfx_next++, sprite->image, G_IM_FMT_CI, sprite->width, sprite->height, 0, 0, sprite->width, sprite->height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
    gDPLoadTLUT_pal16(gfx_next++, 0, palette);
}

/*
 * WHAT IT DOES: Draws the sprite that is bound at its own size.
 */
static void SpriteRectangle(const ScreenCut *cut) {
    gSPTextureRectangle(gfx_next++, cut->left << 2, cut->top << 2, cut->right << 2, cut->bottom << 2, 0, cut->s << 5, cut->t << 5, ONE_TO_ONE, ONE_TO_ONE);
}

/*
 * @routine 80045A78 SpriteDraw
 * WHAT IT DOES: Draws a sprite of 16 colours.
 * HOW: Left out when no part of it is in the view; what the cut takes off at
 *   the left and top is added to the texture's start.
 * Entry: the place from the view's middle, the sheet, the sprite. Exit: nothing.
 */
void SpriteDraw(s16 x, s16 y, const SpriteSheet *sheet, u16 index) {
    const Sprite *sprite;
    ScreenCut cut;

    sprite = &sheet->sprites[index];
    if (SpriteCut(x, y, sprite, &cut)) {
        SpriteBind(sprite, &sheet->palettes[sprite->palette]);
        SpriteRectangle(&cut);
    }
}

/*
 * @routine 80045E84 SpriteDrawGlowing
 * WHAT IT DOES: Draws a sprite that glows between white and yellow, for what is chosen.
 * HOW: As SpriteDraw, in a colour whose blue goes up and down once in 32
 *   frames; then the usual state is set again.
 * Entry: the place from the view's middle, the sheet, the sprite. Exit: nothing.
 */
void SpriteDrawGlowing(s16 x, s16 y, const SpriteSheet *sheet, u16 index) {
    const Sprite *sprite;
    ScreenCut cut;
    s32 level;

    sprite = &sheet->sprites[index];
    if (SpriteCut(x, y, sprite, &cut)) {
        level = FRAMES(frame_counter) & 0x1F;
        if (level > 16) {
            level = 32 - level;
        }
        level = level * 16;
        if (level > 255) {
            level = 255;
        }
        gDPSetCombine(gfx_next++, COMBINE_TINT_0, COMBINE_TINT_1);
        gDPSetPrimColor(gfx_next++, 0, 0, 255, 255, level, 255);
        SpriteBind(sprite, &sheet->palettes[sprite->palette]);
        SpriteRectangle(&cut);
        gSPDisplayList(gfx_next++, flat_dl);
    }
}

/*
 * @routine 80046358 SpriteDrawDark
 * WHAT IT DOES: Draws a sprite's dark shape, for what cannot be chosen.
 * HOW: As SpriteDraw, with a palette of one colour in place of its own.
 * Entry: the place from the view's middle, the sheet, the sprite. Exit: nothing.
 */
void SpriteDrawDark(s16 x, s16 y, const SpriteSheet *sheet, u16 index) {
    const Sprite *sprite;
    ScreenCut cut;

    sprite = &sheet->sprites[index];
    if (SpriteCut(x, y, sprite, &cut)) {
        SpriteBind(sprite, dark_palette);
        SpriteRectangle(&cut);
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
    ScreenCut cut;

    cut.left = x + view_middle_x;
    cut.top = y + view_middle_y;
    cut.right = width + cut.left;
    cut.bottom = height + cut.top;
    cut.s = 0;
    cut.t = 0;
    if (!ScreenCutToView(&cut, 0)) {
        return;
    }
    gDPSetCycleType(gfx_next++, G_CYC_FILL);
    gDPSetRenderMode(gfx_next++, 0, 0);
    gDPSetFillColor(gfx_next++, GPACK_RGBA5551(red, green, blue, 1) << 16 | GPACK_RGBA5551(red, green, blue, 1));
    gDPFillRectangle(gfx_next++, cut.left, cut.top, cut.right - 1, cut.bottom - 1);
    gSPDisplayList(gfx_next++, flat_dl);
}

/*
 * @routine 80046970 SpriteDrawFullPalette
 * WHAT IT DOES: Draws a sprite of 256 colours.
 * HOW: As SpriteDraw, with the 256 colours that start at the sprite's palette.
 * Entry: the place from the view's middle, the sheet, the sprite. Exit: nothing.
 */
void SpriteDrawFullPalette(s16 x, s16 y, const SpriteSheet *sheet, u16 index) {
    const Sprite *sprite;
    ScreenCut cut;

    sprite = &sheet->sprites[index];
    if (SpriteCut(x, y, sprite, &cut)) {
        gDPLoadTextureTile_8b(gfx_next++, sprite->image, G_IM_FMT_CI, sprite->width, sprite->height, 0, 0, sprite->width, sprite->height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
        gDPLoadTLUT_pal256(gfx_next++, &sheet->wide[sprite->palette]);
        SpriteRectangle(&cut);
    }
}

/*
 * @routine 80046D68 SpriteDrawRecoloured
 * WHAT IT DOES: Draws a sprite of 16 colours in any palette of its sheet.
 * HOW: As SpriteDraw, with the palette's number from the caller.
 * Entry: the place from the view's middle, the sheet, the sprite, the palette. Exit: nothing.
 */
void SpriteDrawRecoloured(s16 x, s16 y, const SpriteSheet *sheet, u16 index, u16 palette) {
    const Sprite *sprite;
    ScreenCut cut;

    sprite = &sheet->sprites[index];
    if (SpriteCut(x, y, sprite, &cut)) {
        SpriteBind(sprite, &sheet->palettes[palette]);
        SpriteRectangle(&cut);
    }
}

/*
 * @routine 80047174 SpriteDrawShrunk
 * WHAT IT DOES: Draws a sprite at a half, a quarter and so on of its size, about its
 *   middle.
 * HOW: SpriteDrawShrunkRecoloured with the sprite's own palette.
 * Entry: the place from the view's middle, the sheet, the sprite, the power of two
 *   it is shrunk by. Exit: nothing.
 */
void SpriteDrawShrunk(s16 x, s16 y, const SpriteSheet *sheet, u16 index, u16 scale) {
    SpriteDrawShrunkRecoloured(x, y, sheet, index, sheet->sprites[index].palette, scale);
}

/*
 * @routine 8004767C SpriteDrawShrunkRecoloured
 * WHAT IT DOES: Draws a sprite shrunk, in any palette of its sheet.
 * HOW: The texture's step is shifted up as the size is shifted down, and the
 *   texels are averaged while it is drawn. What is cut off moves the texture on by
 *   as many of its texels, less than it should.
 * Entry: the place from the view's middle, the sheet, the sprite, the palette, the
 *   power of two it is shrunk by. Exit: nothing.
 */
void SpriteDrawShrunkRecoloured(s16 x, s16 y, const SpriteSheet *sheet, u16 index, u16 palette, u16 scale) {
    const Sprite *sprite;
    ScreenCut cut;

    sprite = &sheet->sprites[index];
    scale &= 31;
    if (!SpriteCutShrunk(x, y, sprite, scale, &cut)) {
        return;
    }
    gDPSetTextureFilter(gfx_next++, FILTER_AVERAGE);
    SpriteBind(sprite, &sheet->palettes[palette]);
    gSPTextureRectangle(gfx_next++, cut.left << 2, cut.top << 2, cut.right << 2, cut.bottom << 2, 0, (cut.s << 5) + HALF_TEXEL, (cut.t << 5) + HALF_TEXEL, 1u << ((scale + 10) & 31), 1u << ((scale + 10) & 31));
    gDPSetTextureFilter(gfx_next++, FILTER_POINT);
}
