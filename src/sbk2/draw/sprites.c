/* Sprites: pictures out of a sheet, put straight on the screen as rectangles.
 * Each routine here draws one record of the draw queue. A sheet holds a list of
 * frames, then its palettes. Places are dots from the middle of the view; what
 * lies outside of the view is cut off, and what is cut at the left or the top
 * moves the start in the texture on. The routines differ in how they size,
 * flip, light and colour the sprite. They remember which texture and palette
 * were loaded last and do not load those again. */
#include "sbk2.h"

enum { FORMAT_CI = 2 };          /* G_IM_FMT_CI: the texels are numbers of colours */
enum { SIZE_4B = 0 };            /* G_IM_SIZ_4b: 16 colours; the other is 256 */
enum { STATE_SPRITES = 0x100 };  /* the display list is set up for sprites */
enum { PALETTE_WHITE = 0xFE };   /* stands for the palette outside of the sheet */
enum { OWN_SIZE = 0x400 };       /* the scale at which a texel is a dot */
enum { BIGGEST = 0x7FFF };
enum { FLIPPED = -1 };           /* the way through the texture, else 1 */
enum { ROW_LAST = 29 };          /* the last line of a sprite of two rows */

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

/* the sprite microcode's own way to say how a rectangle is drawn */
#define G_OBJ_RENDERMODE 0x0B
#define G_OBJRM_ANTIALIAS 0x04
#define G_OBJRM_BILERP 0x08
#define G_OBJRM_SHRINKSIZE_1 0x10
#define gSPObjRenderMode(pkt, mode) gImmp1(pkt, G_OBJ_RENDERMODE, mode)

/* one picture of a sheet */
typedef struct Frame {
    /* 0x0 */ s32 texels;  /* from the start of the sheet */
    /* 0x4 */ u16 palette;
    /* 0x6 */ u16 width;
    /* 0x8 */ u16 height;
    /* 0xA */ u16 format;  /* places in the tables sprite_formats and sprite_sizes */
    /* 0xC */ u16 size;
    /* 0xE */ u16 unkE;
} Frame; /* 0x10 */

typedef struct Sheet {
    /* 0x0 */ s32 unk0;
    /* 0x4 */ s32 count;
    /* 0x8 */ Frame frames[1];  /* count of them, then the palettes */
} Sheet;

/* a sprite as it is */
typedef struct Sprite {
    /* 0x0 */ s16 x;
    /* 0x2 */ s16 y;
    /* 0x4 */ Sheet *sheet;
    /* 0x8 */ u16 frame;
    /* 0xA */ u8 palette;
} Sprite; /* 0xC */

/* one that can be lit, flipped and recoloured */
typedef struct LitSprite {
    /* 0x0 */ s16 x;
    /* 0x2 */ s16 y;
    /* 0x4 */ Sheet *sheet;
    /* 0x8 */ u16 frame;
    /* 0xA */ s16 bright;
    /* 0xC */ u8 flip;
    /* 0xD */ u8 palette;   /* from 1; 0 is the frame's own */
    /* 0xE */ u8 alpha;
} LitSprite; /* 0x10 */

/* one that fades into a colour */
typedef struct BlendedSprite {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ Sheet *sheet;
    /* 0x08 */ u16 frame;
    /* 0x0A */ u8 red;
    /* 0x0B */ u8 green;
    /* 0x0C */ u8 blue;
    /* 0x0D */ u8 alpha;
    /* 0x0E */ u8 flip;
    /* 0x0F */ u8 palette;
    /* 0x10 */ u8 blend;
} BlendedSprite; /* 0x12 */

/* one of any size */
typedef struct ScaledSprite {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ Sheet *sheet;
    /* 0x08 */ u16 frame;
    /* 0x0A */ u16 scale_x;  /* texels a dot, OWN_SIZE for one */
    /* 0x0C */ u16 scale_y;
    /* 0x0E */ s16 unkE;
    /* 0x10 */ s16 bright;
    /* 0x12 */ u8 flip;
    /* 0x13 */ u8 palette;
    /* 0x14 */ u8 alpha;     /* or the row of a sprite of two rows */
} ScaledSprite; /* 0x18 */

/* one of any size of which only the start is shown */
typedef struct PartSprite {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ Sheet *sheet;
    /* 0x08 */ u16 frame;
    /* 0x0A */ u16 scale_x;
    /* 0x0C */ u16 scale_y;
    /* 0x0E */ u16 width;    /* how much of it, in texels */
    /* 0x10 */ u16 height;
    /* 0x12 */ u8 flip;
    /* 0x13 */ u8 palette;
} PartSprite; /* 0x14 */

extern u16 sprite_formats[4];      /* a frame's format as the drawing unit names it */
extern u16 sprite_sizes[4];      /* and its size */
extern s16 sprite_ways[4][2];   /* for each flip the way across, then down */
extern Gfx sprite_setup_list[];       /* sets the drawing up for sprites */
extern u16 *sprite_loaded_palette;        /* the palette loaded last */
extern Gfx *draw_list_end;        /* the end of the display list being built */
extern s16 drawn_last;         /* what the display list is set up for */
extern u16 white_palette[256];    /* the white palette */
extern u8 *sprite_loaded_texture;         /* the texture loaded last */
extern s16 clip_edges;         /* the edges of the view: left, top, right, bottom */
extern s16 clip_top;
extern s16 clip_right;
extern s16 clip_bottom;
extern s16 clip_middle_x;         /* its middle */
extern s16 clip_middle_y;

void SheetSpriteLoadTexture(u8 *texels, u16 width, u16 height, u16 size, s32 format);

/* Sets the drawing up for sprites, if it is not. The two globals are what was loaded last. */
#define BEGIN_SPRITES(first, second) \
    if (drawn_last != STATE_SPRITES) {              \
        drawn_last = STATE_SPRITES;                 \
        first = NULL;                               \
        second = NULL;                              \
        gSPDisplayList(draw_list_end++, sprite_setup_list);   \
    }

/* Loads the frame's texels, if they are not the ones loaded last. */
#define USE_TEXTURE(s) \
    if ((u8 *)(s)->sheet + frame->texels != sprite_loaded_texture) {       \
        sprite_loaded_texture = (u8 *)(s)->sheet + frame->texels;          \
        SheetSpriteLoadTexture((u8 *)(s)->sheet + frame->texels, frame->width, frame->height, size, format); \
    }

#define LOAD_PALETTE(colours) \
    if (size == SIZE_4B) {                                      \
        gDPLoadTLUT_pal16(draw_list_end++, 0, colours);            \
    } else {                                                    \
        gDPLoadTLUT_pal256(draw_list_end++, colours);              \
    }

/* Loads the palette, if it is not the one loaded last. */
#define USE_PALETTE() \
    if (palette == PALETTE_WHITE) {                             \
        if (sprite_loaded_palette != white_palette) {                         \
            sprite_loaded_palette = white_palette;                            \
            LOAD_PALETTE(white_palette);                           \
        }                                                       \
    } else if (palettes[palette] != sprite_loaded_palette) {               \
        sprite_loaded_palette = palettes[palette];                         \
        LOAD_PALETTE(palettes[palette]);                        \
    }

/*
 * @routine 8000FED0 SheetSpriteDraw
 * WHAT IT DOES: Draws a sprite as it is, in its own palette.
 * HOW: One rectangle, a texel to a dot; the palette is loaded only for texels that are numbers of colours.
 * Entry: the sprite. Exit: nothing.
 */
void SheetSpriteDraw(Sprite *s) {
    u16 (*palettes)[16];
    Frame *frame;
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s32 cut_s;
    s32 cut_t;
    u16 palette;
    u16 format;
    u16 size;

    frame = s->sheet->frames;
    palettes = (u16 (*)[16])&frame[s->sheet->count];
    frame += s->frame;
    palette = frame->palette;
    left = s->x + clip_middle_x;
    top = s->y + clip_middle_y;
    cut_s = cut_t = 0;
    format = sprite_formats[frame->format];
    size = sprite_sizes[frame->size];
    right = left + frame->width;
    bottom = top + frame->height;
    if (left < clip_edges) {
        cut_s = clip_edges - left;
        left = clip_edges;
    }
    if (top < clip_top) {
        cut_t = clip_top - top;
        top = clip_top;
    }
    if (clip_right >= left && clip_bottom >= top && left < right && top < bottom) {
        BEGIN_SPRITES(sprite_loaded_palette, sprite_loaded_texture);
        USE_TEXTURE(s);
        if (palettes[palette] != sprite_loaded_palette) {
            sprite_loaded_palette = palettes[palette];
            if (format == FORMAT_CI) {
                LOAD_PALETTE(palettes[palette]);
            }
        }
        gSPTextureRectangle(draw_list_end++, left << 2, top << 2, right << 2, bottom << 2, 0, cut_s << 5, cut_t << 5, 1 << 10, 1 << 10);
    }
}

/*
 * @routine 80010240 SheetSpriteDrawPalette
 * WHAT IT DOES: Draws a sprite as it is, in any palette of its sheet.
 * HOW: As SheetSpriteDraw, with the palette from the record.
 * Entry: the sprite. Exit: nothing.
 */
void SheetSpriteDrawPalette(Sprite *s) {
    u16 (*palettes)[16];
    Frame *frame;
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s32 cut_s;
    s32 cut_t;
    u16 palette;
    u16 format;
    u16 size;

    frame = s->sheet->frames;
    palettes = (u16 (*)[16])&frame[s->sheet->count];
    frame += s->frame;
    palette = s->palette;
    left = s->x + clip_middle_x;
    top = s->y + clip_middle_y;
    cut_s = cut_t = 0;
    format = sprite_formats[frame->format];
    size = sprite_sizes[frame->size];
    right = left + frame->width;
    bottom = top + frame->height;
    if (left < clip_edges) {
        cut_s = clip_edges - left;
        left = clip_edges;
    }
    if (top < clip_top) {
        cut_t = clip_top - top;
        top = clip_top;
    }
    if (clip_right >= left && clip_bottom >= top && left < right && top < bottom) {
        BEGIN_SPRITES(sprite_loaded_palette, sprite_loaded_texture);
        if (sprite_loaded_texture != (u8 *)s->sheet + frame->texels) {
            sprite_loaded_texture = (u8 *)s->sheet + frame->texels;
            SheetSpriteLoadTexture((u8 *)s->sheet + frame->texels, frame->width, frame->height, size, format);
        }
        if (palettes[palette] != sprite_loaded_palette) {
            sprite_loaded_palette = palettes[palette];
            if (format == FORMAT_CI) {
                LOAD_PALETTE(palettes[palette]);
            }
        }
        gSPTextureRectangle(draw_list_end++, left << 2, top << 2, right << 2, bottom << 2, 0, cut_s << 5, cut_t << 5, 1 << 10, 1 << 10);
    }
}

/*
 * @routine 800105B0 SheetSpriteDrawHalf
 * WHAT IT DOES: Draws a sprite at half its size, in its own palette.
 * HOW: As SheetSpriteDraw, with two texels to a dot. What is cut off is counted as if there were one, so a sprite over the
 *   left or top edge shows the wrong part.
 * Entry: the sprite. Exit: nothing.
 */
void SheetSpriteDrawHalf(Sprite *s) {
    u16 (*palettes)[16];
    Frame *frame;
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s32 cut_s;
    s32 cut_t;
    u16 palette;
    u16 format;
    u16 size;

    frame = s->sheet->frames;
    palettes = (u16 (*)[16])&frame[s->sheet->count];
    frame += s->frame;
    palette = frame->palette;
    left = s->x + clip_middle_x;
    top = s->y + clip_middle_y;
    cut_s = cut_t = 0;
    format = sprite_formats[frame->format];
    size = sprite_sizes[frame->size];
    right = left + (frame->width >> 1);
    bottom = top + (frame->height >> 1);
    if (left < clip_edges) {
        cut_s = clip_edges - left;
        left = clip_edges;
    }
    if (top < clip_top) {
        cut_t = clip_top - top;
        top = clip_top;
    }
    if (clip_right >= left && clip_bottom >= top && left < right && top < bottom) {
        BEGIN_SPRITES(sprite_loaded_palette, sprite_loaded_texture);
        USE_TEXTURE(s);
        if (palettes[palette] != sprite_loaded_palette) {
            sprite_loaded_palette = palettes[palette];
            if (format == FORMAT_CI) {
                LOAD_PALETTE(palettes[palette]);
            }
        }
        gSPTextureRectangle(draw_list_end++, left << 2, top << 2, right << 2, bottom << 2, 0, cut_s << 5, cut_t << 5, 1 << 11, 1 << 11);
    }
}

/*
 * @routine 80010924 SheetSpriteDrawHalfPalette
 * WHAT IT DOES: Draws a sprite at half its size, in any palette of its sheet.
 * HOW: As SheetSpriteDrawHalf, with the palette from the record.
 * Entry: the sprite. Exit: nothing.
 */
void SheetSpriteDrawHalfPalette(Sprite *s) {
    u16 (*palettes)[16];
    Frame *frame;
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s32 cut_s;
    s32 cut_t;
    u16 palette;
    u16 format;
    u16 size;

    frame = s->sheet->frames;
    palettes = (u16 (*)[16])&frame[s->sheet->count];
    frame += s->frame;
    palette = s->palette;
    left = s->x + clip_middle_x;
    top = s->y + clip_middle_y;
    cut_s = cut_t = 0;
    format = sprite_formats[frame->format];
    size = sprite_sizes[frame->size];
    right = left + (frame->width >> 1);
    bottom = top + (frame->height >> 1);
    if (left < clip_edges) {
        cut_s = clip_edges - left;
        left = clip_edges;
    }
    if (top < clip_top) {
        cut_t = clip_top - top;
        top = clip_top;
    }
    if (clip_right >= left && clip_bottom >= top && left < right && top < bottom) {
        BEGIN_SPRITES(sprite_loaded_palette, sprite_loaded_texture);
        USE_TEXTURE(s);
        if (palettes[palette] != sprite_loaded_palette) {
            sprite_loaded_palette = palettes[palette];
            if (format == FORMAT_CI) {
                LOAD_PALETTE(palettes[palette]);
            }
        }
        gSPTextureRectangle(draw_list_end++, left << 2, top << 2, right << 2, bottom << 2, 0, cut_s << 5, cut_t << 5, 1 << 11, 1 << 11);
    }
}

/*
 * @routine 80010C98 SheetSpriteDrawPart
 * WHAT IT DOES: Draws the start of a sprite at any size, flipped or not.
 * HOW: The place is the corner. Edges are in quarters of a dot. A flipped sprite starts at the texture's last dot and
 *   steps backwards. At any size but its own the edges are drawn sharp. The flip is cut to two bits only after it was used.
 * Entry: the sprite. Exit: nothing.
 */
void SheetSpriteDrawPart(PartSprite *s) {
    u16 (*palettes)[16];
    Frame *frame;
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s16 cut_s;
    s16 cut_t;
    s16 way_x;
    s16 way_y;
    s16 width;
    s16 height;
    u16 scale;
    u16 palette;
    u16 format;
    u16 size;

    frame = s->sheet->frames;
    palettes = (u16 (*)[16])&frame[s->sheet->count];
    frame += s->frame;
    format = sprite_formats[frame->format];
    size = sprite_sizes[frame->size];
    way_x = *&sprite_ways[s->flip][0];
    way_y = *&sprite_ways[s->flip][1];
    if (s->palette == 0) {
        palette = frame->palette;
    } else {
        palette = s->palette - 1;
    }
    scale = s->scale_x;
    if (scale > BIGGEST || scale <= 0) {
        return;
    }
    scale = s->scale_y;
    if (scale > BIGGEST || scale <= 0) {
        return;
    }
    s->flip &= 3;
    width = (s->width << 12) / s->scale_x;
    height = (s->height << 12) / s->scale_y;
    left = (clip_middle_x + s->x) * 4;
    top = (clip_middle_y + s->y) * 4;
    right = left + width;
    bottom = top + height;
    cut_s = 0;
    if (way_x == FLIPPED) {
        cut_s = (frame->width << 2) - 4;
    }
    if (left < (clip_edges << 2)) {
        if (way_x == FLIPPED) {
            cut_s -= (clip_edges << 2) - left;
        } else {
            cut_s = (clip_edges << 2) - left;
        }
        left = clip_edges << 2;
    }
    cut_t = 0;
    if (way_y == FLIPPED) {
        cut_t = (frame->height << 2) - 4;
    }
    if (top < (clip_top << 2)) {
        if (way_y == FLIPPED) {
            cut_t -= (clip_top << 2) - top;
        } else {
            cut_t = (clip_top << 2) - top;
        }
        top = clip_top << 2;
    }
    if ((clip_right << 2) >= left && (clip_bottom << 2) >= top && left < right && top < bottom) {
        BEGIN_SPRITES(sprite_loaded_palette, sprite_loaded_texture);
        gDPPipeSync(draw_list_end++);
        if (s->scale_x != OWN_SIZE || s->scale_y != OWN_SIZE) {
            gDPSetRenderMode(draw_list_end++, RM_TEX_EDGE, 0);
        }
        USE_TEXTURE(s);
        USE_PALETTE();
        gSPTextureRectangle(draw_list_end++, left, top, right, bottom, 0, cut_s * 8, cut_t * 8, way_x * s->scale_x, way_y * s->scale_y);
        gDPPipeSync(draw_list_end++);
        if (s->scale_x != OWN_SIZE || s->scale_y != OWN_SIZE) {
            gDPSetRenderMode(draw_list_end++, RM_AA_TEX_EDGE, 0);
        }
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
    u16 (*palettes)[16];
    Frame *frame;
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s32 cut_s;
    s32 cut_t;
    s16 way_x;
    s16 way_y;
    u32 width;
    u32 height;
    u16 scale;
    u16 palette;
    u16 format;
    u16 size;

    frame = s->sheet->frames;
    palettes = (u16 (*)[16])&frame[s->sheet->count];
    frame += s->frame;
    format = sprite_formats[frame->format];
    size = sprite_sizes[frame->size];
    way_x = *&sprite_ways[s->flip][0];
    way_y = *&sprite_ways[s->flip][1];
    if (s->palette == 0) {
        palette = frame->palette;
    } else {
        palette = s->palette - 1;
    }
    scale = s->scale_x;
    if (scale > BIGGEST || scale <= 0) {
        return;
    }
    scale = s->scale_y;
    if (scale > BIGGEST || scale <= 0) {
        return;
    }
    s->flip &= 3;
    width = ((frame->width << 2) << 10) / s->scale_x;
    height = ((frame->height << 2) << 10) / s->scale_y;
    left = (s->x << 2) - (width >> 1) + (clip_middle_x << 2);
    top = (s->y << 2) - (height >> 1) + (clip_middle_y << 2);
    right = left + width;
    bottom = top + height;
    cut_s = 0;
    if (way_x == FLIPPED) {
        cut_s = (frame->width << 2) - 4;
    }
    if (left < (clip_edges << 2)) {
        if (way_x == FLIPPED) {
            cut_s -= (clip_edges << 2) - left;
        } else {
            cut_s = (clip_edges << 2) - left;
        }
        left = clip_edges << 2;
    }
    cut_t = 0;
    if (way_y == FLIPPED) {
        cut_t = (frame->height << 2) - 4;
    }
    if (top < (clip_top << 2)) {
        if (way_y == FLIPPED) {
            cut_t -= (clip_top << 2) - top;
        } else {
            cut_t = (clip_top << 2) - top;
        }
        top = clip_top << 2;
    }
    if ((clip_right << 2) >= left && (clip_bottom << 2) >= top && left < right && top < bottom) {
        BEGIN_SPRITES(sprite_loaded_palette, sprite_loaded_texture);
        gDPPipeSync(draw_list_end++);
        gDPSetCombine(draw_list_end++, COMBINE_SHADE_0, COMBINE_SHADE_1);
        gDPSetPrimColor(draw_list_end++, 0, 0, s->bright, s->bright, s->bright, 255);
        if (s->scale_x != OWN_SIZE || s->scale_y != OWN_SIZE) {
            gDPSetRenderMode(draw_list_end++, RM_TEX_EDGE, 0);
        }
        USE_TEXTURE(s);
        USE_PALETTE();
        gSPTextureRectangle(draw_list_end++, left, top, right, bottom, 0, cut_s << 3, cut_t << 3, way_x * s->scale_x, way_y * s->scale_y);
        gDPPipeSync(draw_list_end++);
        gDPSetCombine(draw_list_end++, COMBINE_PLAIN_0, COMBINE_PLAIN_1);
        if (s->scale_x != OWN_SIZE || s->scale_y != OWN_SIZE) {
            gDPSetRenderMode(draw_list_end++, RM_AA_TEX_EDGE, 0);
        }
    }
}

/*
 * @routine 80011924 SheetSpriteDrawScaledFaded
 * WHAT IT DOES: Draws a sprite at any size about its middle, flipped or not, with light on it and letting through what is behind.
 * HOW: As SheetSpriteDrawScaledLit, with an alpha; at less than all of it the edges blend with what is behind.
 * Entry: the sprite. Exit: nothing.
 */
void SheetSpriteDrawScaledFaded(ScaledSprite *s) {
    u16 (*palettes)[16];
    Frame *frame;
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s16 cut_s;
    s16 cut_t;
    s16 way_x;
    s16 way_y;
    s16 width;
    s16 height;
    u16 scale;
    u16 palette;
    u16 format;
    u16 size;

    frame = s->sheet->frames;
    palettes = (u16 (*)[16])&frame[s->sheet->count];
    frame += s->frame;
    format = sprite_formats[frame->format];
    size = sprite_sizes[frame->size];
    way_x = *&sprite_ways[s->flip][0];
    way_y = *&sprite_ways[s->flip][1];
    if (s->palette == 0) {
        palette = frame->palette;
    } else {
        palette = s->palette - 1;
    }
    scale = s->scale_x;
    if (scale > BIGGEST || scale <= 0) {
        return;
    }
    scale = s->scale_y;
    if (scale > BIGGEST || scale <= 0) {
        return;
    }
    s->flip &= 3;
    width = (frame->width << 12) / s->scale_x;
    height = (frame->height << 12) / s->scale_y;
    left = (s->x << 2) - width / 2 + (clip_middle_x << 2);
    top = (s->y << 2) - height / 2 + (clip_middle_y << 2);
    right = left + width;
    bottom = top + height;
    cut_s = 0;
    if (way_x == FLIPPED) {
        cut_s = (frame->width << 2) - 4;
    }
    if (left < (clip_edges << 2)) {
        if (way_x == FLIPPED) {
            cut_s -= (clip_edges << 2) - left;
        } else {
            cut_s = (clip_edges << 2) - left;
        }
        left = clip_edges << 2;
    }
    cut_t = 0;
    if (way_y == FLIPPED) {
        cut_t = (frame->height << 2) - 4;
    }
    if (top < (clip_top << 2)) {
        if (way_y == FLIPPED) {
            cut_t -= (clip_top << 2) - top;
        } else {
            cut_t = (clip_top << 2) - top;
        }
        top = clip_top << 2;
    }
    if ((clip_right << 2) >= left && (clip_bottom << 2) >= top && left < right && top < bottom) {
        BEGIN_SPRITES(sprite_loaded_palette, sprite_loaded_texture);
        gDPPipeSync(draw_list_end++);
        if (s->alpha != 255) {
            gDPSetRenderMode(draw_list_end++, RM_AA_XLU_SURF, 0);
        } else if (s->scale_x != OWN_SIZE || s->scale_y != OWN_SIZE) {
            gDPSetRenderMode(draw_list_end++, RM_TEX_EDGE, 0);
        }
        gDPSetCombine(draw_list_end++, COMBINE_LIT_0, COMBINE_LIT_1);
        gDPSetPrimColor(draw_list_end++, 0, 0, s->bright, s->bright, s->bright, s->alpha);
        USE_TEXTURE(s);
        USE_PALETTE();
        gSPTextureRectangle(draw_list_end++, left, top, right, bottom, 0, cut_s * 8, cut_t * 8, way_x * s->scale_x, way_y * s->scale_y);
        gDPPipeSync(draw_list_end++);
        gDPSetCombine(draw_list_end++, COMBINE_PLAIN_0, COMBINE_PLAIN_1);
        gDPSetPrimColor(draw_list_end++, 0, 0, 255, 255, 255, 255);
        gDPSetRenderMode(draw_list_end++, RM_AA_TEX_EDGE, 0);
    }
}

/*
 * @routine 80012004 SheetSpriteDrawLit
 * WHAT IT DOES: Draws a sprite at its own size, flipped or not, with light on it.
 * HOW: The texture is multiplied by a grey, and the drawing is set back to plain at the end. A flipped sprite that is cut
 *   at the left or top starts where one that is not flipped would.
 * Entry: the sprite. Exit: nothing.
 */
void SheetSpriteDrawLit(LitSprite *s) {
    u16 (*palettes)[16];
    Frame *frame;
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s32 cut_s;
    s32 cut_t;
    s16 way_x;
    s16 way_y;
    u16 palette;
    u16 format;
    u16 size;

    frame = s->sheet->frames;
    palettes = (u16 (*)[16])&frame[s->sheet->count];
    frame += s->frame;
    if (s->palette == 0) {
        palette = frame->palette;
    } else {
        palette = s->palette - 1;
    }
    s->flip &= 3;
    way_x = *&sprite_ways[s->flip][0];
    way_y = *&sprite_ways[s->flip][1];
    left = s->x + clip_middle_x;
    top = s->y + clip_middle_y;
    cut_s = cut_t = 0;
    format = sprite_formats[frame->format];
    size = sprite_sizes[frame->size];
    right = left + frame->width;
    bottom = top + frame->height;
    if (way_x == FLIPPED) {
        cut_s = frame->width - 1;
    }
    if (way_y == FLIPPED) {
        cut_t = frame->height - 1;
    }
    if (left < clip_edges) {
        cut_s = clip_edges - left;
        left = clip_edges;
    }
    if (top < clip_top) {
        cut_t = clip_top - top;
        top = clip_top;
    }
    if (clip_right >= left && clip_bottom >= top && left < right && top < bottom) {
        BEGIN_SPRITES(sprite_loaded_texture, sprite_loaded_palette);
        gDPPipeSync(draw_list_end++);
        gDPSetCombine(draw_list_end++, COMBINE_TINT_0, COMBINE_TINT_1);
        gDPSetPrimColor(draw_list_end++, 0, 0, s->bright, s->bright, s->bright, 255);
        USE_TEXTURE(s);
        if (format == FORMAT_CI) {
            USE_PALETTE();
        }
        gSPTextureRectangle(draw_list_end++, left << 2, top << 2, right << 2, bottom << 2, 0, cut_s << 5, cut_t << 5, way_x * 1024, way_y * 1024);
        gDPPipeSync(draw_list_end++);
        gDPSetCombine(draw_list_end++, COMBINE_PLAIN_0, COMBINE_PLAIN_1);
        gDPSetPrimColor(draw_list_end++, 0, 0, 255, 255, 255, 255);
    }
}

/*
 * @routine 80012518 SheetSpriteDrawFaded
 * WHAT IT DOES: Draws a sprite at its own size, flipped or not, with light on it and letting through what is behind.
 * HOW: As SheetSpriteDrawLit, with an alpha.
 * Entry: the sprite. Exit: nothing.
 */
void SheetSpriteDrawFaded(LitSprite *s) {
    u16 (*palettes)[16];
    Frame *frame;
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s32 cut_s;
    s32 cut_t;
    s16 way_x;
    s16 way_y;
    u16 palette;
    u16 format;
    u16 size;

    frame = s->sheet->frames;
    palettes = (u16 (*)[16])&frame[s->sheet->count];
    frame += s->frame;
    if (s->palette == 0) {
        palette = frame->palette;
    } else {
        palette = s->palette - 1;
    }
    s->flip &= 3;
    way_x = *&sprite_ways[s->flip][0];
    way_y = *&sprite_ways[s->flip][1];
    left = s->x + clip_middle_x;
    top = s->y + clip_middle_y;
    cut_s = cut_t = 0;
    format = sprite_formats[frame->format];
    size = sprite_sizes[frame->size];
    right = left + frame->width;
    bottom = top + frame->height;
    if (way_x == FLIPPED) {
        cut_s = frame->width - 1;
    }
    if (way_y == FLIPPED) {
        cut_t = frame->height - 1;
    }
    if (left < clip_edges) {
        cut_s = clip_edges - left;
        left = clip_edges;
    }
    if (top < clip_top) {
        cut_t = clip_top - top;
        top = clip_top;
    }
    if (clip_right >= left && clip_bottom >= top && left < right && top < bottom) {
        BEGIN_SPRITES(sprite_loaded_texture, sprite_loaded_palette);
        gDPPipeSync(draw_list_end++);
        gDPSetRenderMode(draw_list_end++, G_RM_XLU_SURF, G_RM_XLU_SURF2);
        gDPSetCombine(draw_list_end++, COMBINE_LIT_0, COMBINE_LIT_1);
        gDPSetPrimColor(draw_list_end++, 0, 0, s->bright, s->bright, s->bright, s->alpha);
        USE_TEXTURE(s);
        if (format == FORMAT_CI) {
            USE_PALETTE();
        }
        gSPTextureRectangle(draw_list_end++, left << 2, top << 2, right << 2, bottom << 2, 0, cut_s << 5, cut_t << 5, way_x * 1024, way_y * 1024);
        gDPPipeSync(draw_list_end++);
        gDPSetCombine(draw_list_end++, COMBINE_PLAIN_0, COMBINE_PLAIN_1);
        gDPSetPrimColor(draw_list_end++, 0, 0, 255, 255, 255, 255);
    }
}

/*
 * @routine 80012A58 SheetSpriteDrawBlended
 * WHAT IT DOES: Draws a sprite at its own size, flipped or not, faded into a colour.
 * HOW: As SheetSpriteDrawLit; the primitive alpha says how much of the texture is left over the environment colour.
 * Entry: the sprite. Exit: nothing.
 */
void SheetSpriteDrawBlended(BlendedSprite *s) {
    u16 (*palettes)[16];
    Frame *frame;
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s32 cut_s;
    s32 cut_t;
    s16 way_x;
    s16 way_y;
    u16 palette;
    u16 format;
    u16 size;

    frame = s->sheet->frames;
    palettes = (u16 (*)[16])&frame[s->sheet->count];
    frame += s->frame;
    if (s->palette == 0) {
        palette = frame->palette;
    } else {
        palette = s->palette - 1;
    }
    s->flip &= 3;
    way_x = *&sprite_ways[s->flip][0];
    way_y = *&sprite_ways[s->flip][1];
    left = s->x + clip_middle_x;
    top = s->y + clip_middle_y;
    cut_s = cut_t = 0;
    format = sprite_formats[frame->format];
    size = sprite_sizes[frame->size];
    right = left + frame->width;
    bottom = top + frame->height;
    if (way_x == FLIPPED) {
        cut_s = frame->width - 1;
    }
    if (way_y == FLIPPED) {
        cut_t = frame->height - 1;
    }
    if (left < clip_edges) {
        cut_s = clip_edges - left;
        left = clip_edges;
    }
    if (top < clip_top) {
        cut_t = clip_top - top;
        top = clip_top;
    }
    if (clip_right >= left && clip_bottom >= top && left < right && top < bottom) {
        BEGIN_SPRITES(sprite_loaded_texture, sprite_loaded_palette);
        gDPPipeSync(draw_list_end++);
        gDPSetRenderMode(draw_list_end++, G_RM_XLU_SURF, G_RM_XLU_SURF2);
        gDPSetEnvColor(draw_list_end++, s->red, s->green, s->blue, s->alpha);
        gDPSetPrimColor(draw_list_end++, 0, 0, 255, 255, 255, s->blend);
        gDPSetCombine(draw_list_end++, COMBINE_BLEND_0, COMBINE_BLEND_1);
        USE_TEXTURE(s);
        if (format == FORMAT_CI) {
            USE_PALETTE();
        }
        gSPTextureRectangle(draw_list_end++, left << 2, top << 2, right << 2, bottom << 2, 0, cut_s << 5, cut_t << 5, way_x * 1024, way_y * 1024);
        gDPPipeSync(draw_list_end++);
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
    u16 (*palettes)[16];
    Frame *frame;
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s32 cut_s;
    s32 cut_t;
    s16 way_x;
    s16 way_y;
    u16 palette;
    u16 format;
    u16 size;

    frame = s->sheet->frames;
    palettes = (u16 (*)[16])&frame[s->sheet->count];
    frame += s->frame;
    if (s->palette == 0) {
        palette = frame->palette;
    } else {
        palette = s->palette - 1;
    }
    s->flip &= 3;
    way_x = *&sprite_ways[s->flip][0];
    way_y = *&sprite_ways[s->flip][1];
    left = s->x + clip_middle_x;
    top = s->y + clip_middle_y;
    cut_s = cut_t = 0;
    format = sprite_formats[frame->format];
    size = sprite_sizes[frame->size];
    right = left + frame->width;
    bottom = top + frame->height;
    if (way_x == FLIPPED) {
        cut_s = frame->width - 1;
    }
    if (way_y == FLIPPED) {
        cut_t = frame->height - 1;
    }
    if (left < clip_edges) {
        cut_s = clip_edges - left;
        left = clip_edges;
    }
    if (top < clip_top) {
        cut_t = clip_top - top;
        top = clip_top;
    }
    if (clip_right >= left && clip_bottom >= top && left < right && top < bottom) {
        BEGIN_SPRITES(sprite_loaded_texture, sprite_loaded_palette);
        USE_TEXTURE(s);
        if (format == FORMAT_CI) {
            if (palette == PALETTE_WHITE) {
                if (sprite_loaded_palette != white_palette) {
                    sprite_loaded_palette = white_palette;
                    LOAD_PALETTE(white_palette);
                }
            } else {
                sprite_loaded_palette = NULL;
                LOAD_PALETTE(palettes[palette]);
            }
        }
        gSPTextureRectangle(draw_list_end++, left << 2, top << 2, right << 2, bottom << 2, 0, cut_s << 5, cut_t << 5, way_x * 1024, way_y * 1024);
        gDPPipeSync(draw_list_end++);
        gDPSetRenderMode(draw_list_end++, G_RM_XLU_SURF, G_RM_XLU_SURF2);
        gDPSetCombine(draw_list_end++, COMBINE_LIT_0, COMBINE_LIT_1);
        gDPSetPrimColor(draw_list_end++, 0, 0, 255, 255, 255, s->bright);
        sprite_loaded_palette = white_palette;
        LOAD_PALETTE(white_palette);
        gSPTextureRectangle(draw_list_end++, left << 2, top << 2, right << 2, bottom << 2, 0, cut_s << 5, cut_t << 5, way_x * 1024, way_y * 1024);
        gDPPipeSync(draw_list_end++);
        gDPSetCombine(draw_list_end++, COMBINE_PLAIN_0, COMBINE_PLAIN_1);
        gDPSetPrimColor(draw_list_end++, 0, 0, 255, 255, 255, 255);
    }
}

/*
 * @routine 800136E0 SheetSpriteDrawRow
 * WHAT IT DOES: Draws one row of a sprite of two rows at any size about its middle, flipped or not, with light on it.
 * HOW: As SheetSpriteDrawScaledLit. A row is 30 lines high and the second one starts at line 32 of the texture. It is drawn in the
 *   sprite microcode's mode for textures that are shrunk. The palette loaded last is kept only for the white one.
 * Entry: the sprite; its alpha is 1 for the second row. Exit: nothing.
 */
void SheetSpriteDrawRow(ScaledSprite *s) {
    u16 (*palettes)[16];
    Frame *frame;
    s32 left;
    s32 top;
    s32 right;
    s32 bottom;
    s16 cut_s;
    s16 cut_t;
    s16 way_x;
    s16 way_y;
    s32 second_row;
    s16 width;
    s16 height;
    u16 scale;
    u16 palette;
    u16 format;
    u16 size;

    frame = s->sheet->frames;
    palettes = (u16 (*)[16])&frame[s->sheet->count];
    frame += s->frame;
    format = sprite_formats[frame->format];
    size = sprite_sizes[frame->size];
    way_x = *&sprite_ways[s->flip][0];
    way_y = *&sprite_ways[s->flip][1];
    if (s->palette == 0) {
        palette = frame->palette;
    } else {
        palette = s->palette - 1;
    }
    scale = s->scale_x;
    if (scale > BIGGEST || scale <= 0) {
        return;
    }
    scale = s->scale_y;
    if (scale > BIGGEST || scale <= 0) {
        return;
    }
    s->flip &= 3;
    height = ((ROW_LAST + 1) << 12) / s->scale_y;
    width = (frame->width << 12) / s->scale_x;
    left = (s->x << 2) - width / 2 + (clip_middle_x << 2);
    top = (s->y << 2) - height / 2 + (clip_middle_y << 2);
    right = left + width;
    bottom = top + height;
    cut_s = 0;
    if (way_x == FLIPPED) {
        cut_s = (frame->width << 2) - 4;
    }
    if (left < (clip_edges << 2)) {
        if (way_x == FLIPPED) {
            cut_s -= (clip_edges << 2) - left;
        } else {
            cut_s = (clip_edges << 2) - left;
        }
        left = clip_edges << 2;
    }
    cut_t = way_y == FLIPPED ? ROW_LAST * 4 : 0;
    if (top < (clip_top << 2)) {
        if (way_y == FLIPPED) {
            cut_t -= (clip_top << 2) - top;
        } else {
            cut_t = (clip_top << 2) - top;
        }
        top = clip_top << 2;
    }
    second_row = s->alpha == 1;
    cut_t += second_row << 7;
    if ((clip_right << 2) >= left && (clip_bottom << 2) >= top && left < right && top < bottom) {
        BEGIN_SPRITES(sprite_loaded_palette, sprite_loaded_texture);
        gDPPipeSync(draw_list_end++);
        if (s->scale_x > OWN_SIZE || s->scale_y > OWN_SIZE) {
            gSPObjRenderMode(draw_list_end++, G_OBJRM_ANTIALIAS | G_OBJRM_BILERP | G_OBJRM_SHRINKSIZE_1);
        } else {
            gSPObjRenderMode(draw_list_end++, G_OBJRM_ANTIALIAS | G_OBJRM_BILERP);
        }
        gDPSetCombine(draw_list_end++, COMBINE_TINT_0, COMBINE_TINT_1);
        gDPSetPrimColor(draw_list_end++, 0, 0, s->bright, s->bright, s->bright, 255);
        USE_TEXTURE(s);
        if (palettes[palette] != sprite_loaded_palette) {
            sprite_loaded_palette = palettes[palette];
            if (palette == PALETTE_WHITE) {
                if (sprite_loaded_palette != white_palette) {
                    sprite_loaded_palette = white_palette;
                    LOAD_PALETTE(white_palette);
                }
            } else {
                sprite_loaded_palette = NULL;
                LOAD_PALETTE(palettes[palette]);
            }
        }
        gSPTextureRectangle(draw_list_end++, left, top, right, bottom, 0, cut_s * 8, cut_t * 8, way_x * s->scale_x, way_y * s->scale_y);
        gDPPipeSync(draw_list_end++);
        gDPSetCombine(draw_list_end++, COMBINE_PLAIN_0, COMBINE_PLAIN_1);
        gDPSetPrimColor(draw_list_end++, 0, 0, 255, 255, 255, 255);
    }
}

/* a whole picture of 8 bits a dot */
#define TXL2WORDS_8b(w) MAX(1, (w) / 8)
#define CALC_DXT_8b(w) (((1 << 11) + TXL2WORDS_8b(w) - 1) / TXL2WORDS_8b(w))
#define gDPLoadTextureBlock_8b(pkt, timg, fmt, width, height, pal, cms, cmt, masks, maskt, shifts, shiftt) \
{                                                                       \
    gDPSetTextureImage(pkt, fmt, G_IM_SIZ_16b, 1, timg);                \
    gDPSetTile(pkt, fmt, G_IM_SIZ_16b, 0, 0, G_TX_LOADTILE, 0, cmt, maskt, shiftt, cms, masks, shifts); \
    gDPLoadSync(pkt);                                                   \
    gDPLoadBlock(pkt, G_TX_LOADTILE, 0, 0, (((width) * (height) + 1) >> 1) - 1, CALC_DXT_8b(width)); \
    gDPPipeSync(pkt);                                                   \
    gDPSetTile(pkt, fmt, G_IM_SIZ_8b, (((width) + 7) >> 3), 0, G_TX_RENDERTILE, pal, cmt, maskt, shiftt, cms, masks, shifts); \
    gDPSetTileSize(pkt, G_TX_RENDERTILE, 0, 0, ((width) - 1) << 2, ((height) - 1) << 2); \
}

/*
 * @routine 80013EA0 SheetSpriteLoadTexture
 * WHAT IT DOES: Loads a sprite's texels into the texture memory.
 * HOW: A picture whose lines fill whole 64 bit words goes in one block, any other line by line.
 * Entry: the texels, the width, the height, the size (0 for 16 colours, else 256), the format. Exit: nothing.
 */
void SheetSpriteLoadTexture(u8 *texels, u16 width, u16 height, u16 size, s32 format) {
    s32 kind = format;

    if (size == SIZE_4B) {
        if ((width & 15) == 0) {
            gDPLoadTextureBlock_4b(draw_list_end++, texels, kind, width, height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
        } else {
            gDPLoadTextureTile_4b(draw_list_end++, texels, kind, width, height, 0, 0, width - 1, height - 1, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
        }
    } else {
        if ((width & 7) == 0) {
            gDPLoadTextureBlock_8b(draw_list_end++, texels, kind, width, height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
        } else {
            gDPLoadTextureTile_8b(draw_list_end++, texels, kind, width, height, 0, 0, width - 1, height - 1, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
        }
    }
}

/*
 * @routine 80014440 SheetSpriteMakeWhitePalette
 * WHAT IT DOES: Makes the white palette.
 * HOW: Colour 0 is clear, the 255 others are white.
 * Entry: nothing. Exit: nothing.
 */
void SheetSpriteMakeWhitePalette(void) {
    s32 i;

    white_palette[0] = 0;
    for (i = 1; i < 256; i++) {
        white_palette[i] = 0xFFFF;
    }
}
