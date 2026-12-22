/* Sprites: pictures out of a sheet, put straight on the screen as rectangles.
 * Each routine here draws one record of the draw queue. A sheet holds a list of
 * pictures and its palettes. Places are dots from the middle of the view; what
 * lies outside of the view is not drawn. The routines differ in how they size,
 * flip, light and colour the sprite. */
#include "sbk2.h"

enum { OWN_SIZE = 0x400 };       /* the scale at which a texel is a dot */
enum { BIGGEST = 0x7FFF };
enum { FLIPPED = -1 };           /* the way through the texture, else 1 */
enum { ROW_LAST = 29, SECOND_ROW = 32 }; /* the last line of a row, and where the second one starts */

/* the texture's colour times the primitive colour, the alpha the same */
#define COMBINE_LIT_0 0x119623
#define COMBINE_LIT_1 0xFF2FFFFF
/* the same with the texture's own alpha */
#define COMBINE_TINT_0 0x11FE23
#define COMBINE_TINT_1 0xFFFFF3F9
#define COMBINE_SHADE_0 0x11E223
#define COMBINE_SHADE_1 0xFFC7FFFF
/* between the environment colour and the texture's, by the primitive alpha */
#define COMBINE_BLEND_0 0x551AAA
#define COMBINE_BLEND_1 0x1134FE7F
/* the texture alone: how plain sprites are drawn */
#define COMBINE_PLAIN_0 0xFFFFFF
#define COMBINE_PLAIN_1 0xFFFCF279

#define RM_TEX_EDGE 0x0F0A7008       /* sharp edges */
#define RM_AA_TEX_EDGE 0x00503048    /* smoothed ones, as plain sprites have */
#define RM_AA_XLU_SURF 0x005041C8    /* lets through what is behind, smoothed */

extern s16 sprite_ways[4][2];   /* for each flip the way across, then down */
extern Gfx sprite_setup_list[]; /* sets the drawing up for sprites */

static u32 white_colours[256];
const SbkPalette white_palette = { 1, 256, white_colours };

/* Where a sprite goes: the edges in quarters of a dot, where it starts in the texture in
 * 32nds of a texel, which way through it. */
typedef struct Placed {
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s32 s;
    s32 t;
    s16 way_x;
    s16 way_y;
} Placed;

/*
 * WHAT IT DOES: Finds a palette of a sheet.
 * HOW: A picture of 256 colours takes the row that starts at the palette, any other one of 16.
 *   A number the sheet does not have stands for the picture's own.
 * Entry: the sheet, the picture, the palette's number from 0, PALETTE_WHITE for the white one.
 *   Exit: the palette.
 */
const SbkPalette *SheetPalette(const SpriteSheet *sheet, const SheetPicture *picture, s32 number) {
    if (number == PALETTE_WHITE) {
        return &white_palette;
    }
    if (number >= sheet->palette_count) {
        number = picture->palette;
    }
    return picture->wide ? &sheet->wide[number] : &sheet->palettes[number];
}

/*
 * WHAT IT DOES: Has the display list draw sprites now.
 */
void SheetSpriteBegin(void) {
    if (drawn_last != DRAWN_SPRITES) {
        drawn_last = DRAWN_SPRITES;
        gSPDisplayList(draw_list_end++, sprite_setup_list);
    }
}

/*
 * WHAT IT DOES: Binds a picture and one of its sheet's palettes.
 * Entry: the sheet, the picture, the palette's number from 0. Exit: nothing.
 */
void SheetSpriteBind(const SpriteSheet *sheet, const SheetPicture *picture, s32 palette) {
    SheetSpriteLoadTexture(picture);
    if (picture->wide) {
        gDPLoadTLUT_pal256(draw_list_end++, SheetPalette(sheet, picture, palette));
    } else {
        gDPLoadTLUT_pal16(draw_list_end++, 0, SheetPalette(sheet, picture, palette));
    }
}

/*
 * WHAT IT DOES: SheetSpriteBind with a palette that is named from 1, 0 for the picture's own.
 */
static void SpriteBind(const SpriteSheet *sheet, const SheetPicture *picture, u8 palette) {
    SheetSpriteBind(sheet, picture, palette == 0 ? picture->palette : palette - 1);
}

/*
 * WHAT IT DOES: Places a sprite of a size in quarters of a dot.
 * HOW: A flipped one starts at the texture's last texel and steps backwards. What sticks out of
 *   the view is cut off by the scissor.
 * Entry: where to put it, the picture, the left upper corner on the screen and the size, in
 *   quarters, the flip. Exit: 0 when nothing of it lies in the view.
 */
static s32 SpritePlace(Placed *at, const SheetPicture *picture, s32 left, s32 top, s32 width, s32 height, u8 flip) {
    at->left = left;
    at->top = top;
    at->right = left + width;
    at->bottom = top + height;
    at->way_x = sprite_ways[flip & 3][0];
    at->way_y = sprite_ways[flip & 3][1];
    at->s = at->way_x == FLIPPED ? (picture->width - 1) << 5 : 0;
    at->t = at->way_y == FLIPPED ? (picture->height - 1) << 5 : 0;
    return width > 0 && height > 0 && left < clip_edges.right * 4 && top < clip_edges.bottom * 4 &&
           at->right > clip_edges.left * 4 && at->bottom > clip_edges.top * 4;
}

/*
 * WHAT IT DOES: Draws a sprite that is bound, where it was placed.
 * Entry: the place, the texels a dot, OWN_SIZE for one. Exit: nothing.
 */
static void SpriteRectangle(const Placed *at, s32 scale_x, s32 scale_y) {
    gSPTextureRectangle(draw_list_end++, at->left, at->top, at->right, at->bottom, 0, at->s, at->t,
                        at->way_x * scale_x, at->way_y * scale_y);
}

/*
 * WHAT IT DOES: Draws a sprite as it is.
 * Entry: the sprite, the number of its palette, 0 for its own size and 1 for half of it. Exit:
 *   nothing.
 */
static void SpriteDrawPlain(const Sprite *s, s32 palette, s32 half) {
    const SheetPicture *picture;
    Placed at;

    picture = &s->sheet->pictures[s->frame];
    if (SpritePlace(&at, picture, (s->x + clip_middle.x) * 4, (s->y + clip_middle.y) * 4,
                    (picture->width >> half) * 4, (picture->height >> half) * 4, 0)) {
        SheetSpriteBegin();
        SheetSpriteBind(s->sheet, picture, palette);
        SpriteRectangle(&at, OWN_SIZE << half, OWN_SIZE << half);
    }
}

/*
 * WHAT IT DOES: Places a sprite of any size about its middle.
 * Entry: where to put it, the sprite, its picture, how many lines of it. Exit: 0 when there is
 *   nothing to draw.
 */
static s32 ScaledPlace(Placed *at, const ScaledSprite *s, const SheetPicture *picture, s32 lines) {
    s32 width;
    s32 height;

    if (s->scale_x > BIGGEST || s->scale_x == 0 || s->scale_y > BIGGEST || s->scale_y == 0) {
        return 0;
    }
    width = (picture->width << 12) / s->scale_x;
    height = (lines << 12) / s->scale_y;
    return SpritePlace(at, picture, (s->x + clip_middle.x) * 4 - width / 2,
                       (s->y + clip_middle.y) * 4 - height / 2, width, height, s->flip);
}

/*
 * WHAT IT DOES: Places a sprite of its own size.
 */
static s32 LitPlace(Placed *at, s32 x, s32 y, const SheetPicture *picture, u8 flip) {
    return SpritePlace(at, picture, (x + clip_middle.x) * 4, (y + clip_middle.y) * 4, picture->width * 4,
                       picture->height * 4, flip);
}

/*
 * WHAT IT DOES: Sets the colours back to plain sprites'.
 */
static void SpriteEndLight(void) {
    gDPSetCombine(draw_list_end++, COMBINE_PLAIN_0, COMBINE_PLAIN_1);
    gDPSetPrimColor(draw_list_end++, 0, 0, 255, 255, 255, 255);
}

/*
 * @routine 8000FED0 SheetSpriteDraw
 * WHAT IT DOES: Draws a sprite as it is, in its own palette.
 * HOW: One rectangle, a texel to a dot.
 * Entry: the sprite. Exit: nothing.
 */
void SheetSpriteDraw(Sprite *s) {
    SpriteDrawPlain(s, s->sheet->pictures[s->frame].palette, 0);
}

/*
 * @routine 80010240 SheetSpriteDrawPalette
 * WHAT IT DOES: Draws a sprite as it is, in any palette of its sheet.
 * HOW: As SheetSpriteDraw, with the palette from the record.
 * Entry: the sprite. Exit: nothing.
 */
void SheetSpriteDrawPalette(Sprite *s) {
    SpriteDrawPlain(s, s->palette, 0);
}

/*
 * @routine 800105B0 SheetSpriteDrawHalf
 * WHAT IT DOES: Draws a sprite at half its size, in its own palette.
 * HOW: As SheetSpriteDraw, with two texels to a dot.
 * Entry: the sprite. Exit: nothing.
 */
void SheetSpriteDrawHalf(Sprite *s) {
    SpriteDrawPlain(s, s->sheet->pictures[s->frame].palette, 1);
}

/*
 * @routine 80010924 SheetSpriteDrawHalfPalette
 * WHAT IT DOES: Draws a sprite at half its size, in any palette of its sheet.
 * HOW: As SheetSpriteDrawHalf, with the palette from the record.
 * Entry: the sprite. Exit: nothing.
 */
void SheetSpriteDrawHalfPalette(Sprite *s) {
    SpriteDrawPlain(s, s->palette, 1);
}

/*
 * @routine 80010C98 SheetSpriteDrawPart
 * WHAT IT DOES: Draws the start of a sprite at any size, flipped or not.
 * HOW: The place is the corner. Edges are in quarters of a dot. A flipped sprite starts at the texture's last dot and
 *   steps backwards. At any size but its own the edges are drawn sharp.
 * Entry: the sprite. Exit: nothing.
 */
void SheetSpriteDrawPart(PartSprite *s) {
    const SheetPicture *picture;
    Placed at;

    picture = &s->sheet->pictures[s->frame];
    if (s->scale_x <= BIGGEST && s->scale_x != 0 && s->scale_y <= BIGGEST && s->scale_y != 0 &&
        SpritePlace(&at, picture, (s->x + clip_middle.x) * 4, (s->y + clip_middle.y) * 4,
                    (s->width << 12) / s->scale_x, (s->height << 12) / s->scale_y, s->flip)) {
        SheetSpriteBegin();
        if (s->scale_x != OWN_SIZE || s->scale_y != OWN_SIZE) {
            gDPSetRenderMode(draw_list_end++, RM_TEX_EDGE, 0);
        }
        SpriteBind(s->sheet, picture, s->palette);
        SpriteRectangle(&at, s->scale_x, s->scale_y);
        gDPSetRenderMode(draw_list_end++, RM_AA_TEX_EDGE, 0);
    }
}

/*
 * @routine 800112AC SheetSpriteDrawScaledLit
 * WHAT IT DOES: Draws a sprite at any size about its middle, flipped or not, with light on it.
 * HOW: As SheetSpriteDrawPart, but whole and with the place in its middle. The texture is multiplied by a grey, and the
 *   drawing is set back to plain at the end.
 * Entry: the sprite. Exit: nothing.
 */
void SheetSpriteDrawScaledLit(ScaledSprite *s) {
    const SheetPicture *picture;
    Placed at;

    picture = &s->sheet->pictures[s->frame];
    if (ScaledPlace(&at, s, picture, picture->height)) {
        SheetSpriteBegin();
        gDPSetCombine(draw_list_end++, COMBINE_SHADE_0, COMBINE_SHADE_1);
        gDPSetPrimColor(draw_list_end++, 0, 0, s->bright, s->bright, s->bright, 255);
        if (s->scale_x != OWN_SIZE || s->scale_y != OWN_SIZE) {
            gDPSetRenderMode(draw_list_end++, RM_TEX_EDGE, 0);
        }
        SpriteBind(s->sheet, picture, s->palette);
        SpriteRectangle(&at, s->scale_x, s->scale_y);
        gDPSetCombine(draw_list_end++, COMBINE_PLAIN_0, COMBINE_PLAIN_1);
        gDPSetRenderMode(draw_list_end++, RM_AA_TEX_EDGE, 0);
    }
}

/*
 * @routine 80011924 SheetSpriteDrawScaledFaded
 * WHAT IT DOES: Draws a sprite at any size about its middle, flipped or not, with light on it and letting through what is behind.
 * HOW: As SheetSpriteDrawScaledLit, with an alpha; at less than all of it the edges blend with what is behind.
 * Entry: the sprite. Exit: nothing.
 */
void SheetSpriteDrawScaledFaded(ScaledSprite *s) {
    const SheetPicture *picture;
    Placed at;

    picture = &s->sheet->pictures[s->frame];
    if (ScaledPlace(&at, s, picture, picture->height)) {
        SheetSpriteBegin();
        if (s->alpha != 255) {
            gDPSetRenderMode(draw_list_end++, RM_AA_XLU_SURF, 0);
        } else if (s->scale_x != OWN_SIZE || s->scale_y != OWN_SIZE) {
            gDPSetRenderMode(draw_list_end++, RM_TEX_EDGE, 0);
        }
        gDPSetCombine(draw_list_end++, COMBINE_LIT_0, COMBINE_LIT_1);
        gDPSetPrimColor(draw_list_end++, 0, 0, s->bright, s->bright, s->bright, s->alpha);
        SpriteBind(s->sheet, picture, s->palette);
        SpriteRectangle(&at, s->scale_x, s->scale_y);
        SpriteEndLight();
        gDPSetRenderMode(draw_list_end++, RM_AA_TEX_EDGE, 0);
    }
}

/*
 * @routine 80012004 SheetSpriteDrawLit
 * WHAT IT DOES: Draws a sprite at its own size, flipped or not, with light on it.
 * HOW: The texture is multiplied by a grey, and the drawing is set back to plain at the end.
 * Entry: the sprite. Exit: nothing.
 */
void SheetSpriteDrawLit(LitSprite *s) {
    const SheetPicture *picture;
    Placed at;

    picture = &s->sheet->pictures[s->frame];
    if (LitPlace(&at, s->x, s->y, picture, s->flip)) {
        SheetSpriteBegin();
        gDPSetCombine(draw_list_end++, COMBINE_TINT_0, COMBINE_TINT_1);
        gDPSetPrimColor(draw_list_end++, 0, 0, s->bright, s->bright, s->bright, 255);
        SpriteBind(s->sheet, picture, s->palette);
        SpriteRectangle(&at, OWN_SIZE, OWN_SIZE);
        SpriteEndLight();
    }
}

/*
 * @routine 80012518 SheetSpriteDrawFaded
 * WHAT IT DOES: Draws a sprite at its own size, flipped or not, with light on it and letting through what is behind.
 * HOW: As SheetSpriteDrawLit, with an alpha.
 * Entry: the sprite. Exit: nothing.
 */
void SheetSpriteDrawFaded(LitSprite *s) {
    const SheetPicture *picture;
    Placed at;

    picture = &s->sheet->pictures[s->frame];
    if (LitPlace(&at, s->x, s->y, picture, s->flip)) {
        SheetSpriteBegin();
        gDPSetRenderMode(draw_list_end++, G_RM_XLU_SURF, G_RM_XLU_SURF2);
        gDPSetCombine(draw_list_end++, COMBINE_LIT_0, COMBINE_LIT_1);
        gDPSetPrimColor(draw_list_end++, 0, 0, s->bright, s->bright, s->bright, s->alpha);
        SpriteBind(s->sheet, picture, s->palette);
        SpriteRectangle(&at, OWN_SIZE, OWN_SIZE);
        SpriteEndLight();
    }
}

/*
 * @routine 80012A58 SheetSpriteDrawBlended
 * WHAT IT DOES: Draws a sprite at its own size, flipped or not, faded into a colour.
 * HOW: As SheetSpriteDrawLit; the primitive alpha says how much of the texture is left over the environment colour.
 * Entry: the sprite. Exit: nothing.
 */
void SheetSpriteDrawBlended(BlendedSprite *s) {
    const SheetPicture *picture;
    Placed at;

    picture = &s->sheet->pictures[s->frame];
    if (LitPlace(&at, s->x, s->y, picture, s->flip)) {
        SheetSpriteBegin();
        gDPSetRenderMode(draw_list_end++, G_RM_XLU_SURF, G_RM_XLU_SURF2);
        gDPSetEnvColor(draw_list_end++, s->red, s->green, s->blue, s->alpha);
        gDPSetPrimColor(draw_list_end++, 0, 0, 255, 255, 255, s->blend);
        gDPSetCombine(draw_list_end++, COMBINE_BLEND_0, COMBINE_BLEND_1);
        SpriteBind(s->sheet, picture, s->palette);
        SpriteRectangle(&at, OWN_SIZE, OWN_SIZE);
        gDPSetCombine(draw_list_end++, COMBINE_PLAIN_0, COMBINE_PLAIN_1);
    }
}

/*
 * @routine 80012FA8 SheetSpriteDrawFlash
 * WHAT IT DOES: Draws a sprite at its own size, flipped or not, with a white light over it.
 * HOW: Draws it plain, then once more in the white palette, as solid as its brightness says.
 * Entry: the sprite. Exit: nothing.
 */
void SheetSpriteDrawFlash(LitSprite *s) {
    const SheetPicture *picture;
    Placed at;

    picture = &s->sheet->pictures[s->frame];
    if (LitPlace(&at, s->x, s->y, picture, s->flip)) {
        SheetSpriteBegin();
        SpriteBind(s->sheet, picture, s->palette);
        SpriteRectangle(&at, OWN_SIZE, OWN_SIZE);
        gDPSetRenderMode(draw_list_end++, G_RM_XLU_SURF, G_RM_XLU_SURF2);
        gDPSetCombine(draw_list_end++, COMBINE_LIT_0, COMBINE_LIT_1);
        gDPSetPrimColor(draw_list_end++, 0, 0, 255, 255, 255, s->bright);
        SheetSpriteBind(s->sheet, picture, PALETTE_WHITE);
        SpriteRectangle(&at, OWN_SIZE, OWN_SIZE);
        SpriteEndLight();
    }
}

/*
 * @routine 800136E0 SheetSpriteDrawRow
 * WHAT IT DOES: Draws one row of a sprite of two rows at any size about its middle, flipped or not, with light on it.
 * HOW: As SheetSpriteDrawScaledLit. A row is 30 lines high and the second one starts at line 32 of the texture. It is drawn in the
 *   mode for textures that are shrunk.
 * Entry: the sprite; its alpha is 1 for the second row. Exit: nothing.
 */
void SheetSpriteDrawRow(ScaledSprite *s) {
    const SheetPicture *picture;
    Placed at;

    picture = &s->sheet->pictures[s->frame];
    if (ScaledPlace(&at, s, picture, ROW_LAST + 1)) {
        SheetSpriteBegin();
        at.t = at.way_y == FLIPPED ? ROW_LAST << 5 : 0;
        if (s->alpha == 1) {
            at.t += SECOND_ROW << 5;
        }
        if (s->scale_x > OWN_SIZE || s->scale_y > OWN_SIZE) {
            gSPObjRenderMode(draw_list_end++, G_OBJRM_ANTIALIAS | G_OBJRM_BILERP | G_OBJRM_SHRINKSIZE_1);
        } else {
            gSPObjRenderMode(draw_list_end++, G_OBJRM_ANTIALIAS | G_OBJRM_BILERP);
        }
        gDPSetCombine(draw_list_end++, COMBINE_TINT_0, COMBINE_TINT_1);
        gDPSetPrimColor(draw_list_end++, 0, 0, s->bright, s->bright, s->bright, 255);
        SpriteBind(s->sheet, picture, s->palette);
        SpriteRectangle(&at, s->scale_x, s->scale_y);
        SpriteEndLight();
    }
}

/*
 * @routine 80013EA0 SheetSpriteLoadTexture
 * WHAT IT DOES: Binds a sprite's picture.
 * HOW: The texels at its edges go on beyond them.
 * Entry: the picture. Exit: nothing.
 */
void SheetSpriteLoadTexture(const SheetPicture *picture) {
    gDPLoadTextureBlock_4b(draw_list_end++, picture->image, G_IM_FMT_CI, picture->width, picture->height, 0, G_TX_CLAMP,
                           G_TX_CLAMP, 0, 0, 0, 0);
}

/*
 * @routine 80014440 SheetSpriteMakeWhitePalette
 * WHAT IT DOES: Makes the white palette.
 * HOW: Colour 0 is clear, the 255 others are white.
 * Entry: nothing. Exit: nothing.
 */
void SheetSpriteMakeWhitePalette(void) {
    s32 i;

    white_colours[0] = 0;
    for (i = 1; i < 256; i++) {
        white_colours[i] = sbk_rgba(255, 255, 255, 255);
    }
}
