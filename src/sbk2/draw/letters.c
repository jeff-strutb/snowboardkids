/* The game's own letters: writing a line of them, all of it or only its first
 * letters, and drawing one letter by hand.
 *
 * A text is a list of 16 bit numbers. The low 12 bits are the letter's picture
 * in the sheet and the high 4 its width, 0 standing for 12 dots. The numbers
 * from 0xFFF0 on are commands. */
#include "sbk2.h"

enum {
    TEXT_SKIP = 0xFFF0,     /* three numbers that are not for the writer */
    TEXT_NOTHING = 0xFFF1,
    TEXT_THIN_SPACE = 0xFFFB,
    TEXT_COLOR = 0xFFFC,    /* the number after it is the colour from here on */
    TEXT_NEW_LINE = 0xFFFD,
    TEXT_SPACE = 0xFFFE,
    TEXT_END = 0xFFFF
};

enum { LINE_HEIGHT = 16, SPACE_WIDTH = 4, THIN_SPACE_WIDTH = 4, WIDE_LETTER = 12 };
enum { STATE_SPRITES = 0x100 };  /* the display list is set up for sprites */
enum { PALETTE_WHITE = 0xFF };   /* stands for the palette outside of the sheet */

/* the texture's colour times the primitive colour, the alpha the same */
#define COMBINE_LIT_0 0x119623
#define COMBINE_LIT_1 0xFF2FFFFF
/* the texture alone: how plain sprites are drawn */
#define COMBINE_PLAIN_0 0xFFFFFF
#define COMBINE_PLAIN_1 0xFFFCF279

/* the sprite microcode's own way to say how a rectangle is drawn */
#define G_OBJ_RENDERMODE 0x0B
#define G_OBJRM_XLU 0x02
#define G_OBJRM_ANTIALIAS 0x04
#define G_OBJRM_BILERP 0x08
#define gSPObjRenderMode(pkt, mode) gImmp1(pkt, G_OBJ_RENDERMODE, mode)

/* one picture of a sheet */
typedef struct {
    /* 0x0 */ s32 texels; /* from the start of the sheet */
    /* 0x4 */ u16 palette;
    /* 0x6 */ u16 width;
    /* 0x8 */ u16 height;
    /* 0xA */ u16 format;
    /* 0xC */ u16 size;
    /* 0xE */ u16 unkE;
} Frame; /* 0x10 */

typedef struct {
    /* 0x0 */ s32 unk0;
    /* 0x4 */ s32 count;
    /* 0x8 */ Frame frames[1]; /* count of them, then the palettes */
} Sheet;

/* A letter for the draw queue. */
typedef struct {
    /* 0x0 */ s16 x, y;
    /* 0x4 */ Sheet *sheet;
    /* 0x8 */ u16 picture;
    /* 0xA */ u16 shade;
    /* 0xC */ u8 flip;
    /* 0xD */ u8 color; /* from 1; 0 is the picture's own */
    /* 0xE */ u8 alpha;
    /* 0xF */ u8 padF;
} LetterSprite; /* 0x10 */

/* A line for the draw queue. */
typedef struct {
    /* 0x00 */ s16 x, y;
    /* 0x04 */ u16 *text;
    /* 0x08 */ Sheet *sheet;
    /* 0x0C */ u16 shade;
    /* 0x0E */ u16 alpha;
    /* 0x10 */ u8 palette; /* 0 lets the text choose */
    /* 0x11 */ u8 limit;   /* how much of the text LettersDrawLineStart writes */
} Letters; /* 0x14 */

extern Gfx sprite_setup_list[];  /* sets the drawing up for sprites */
extern u16 *sprite_loaded_palette;   /* the palette loaded last */
extern Gfx *draw_list_end;   /* the end of the display list being built */
extern s16 drawn_last;    /* what the display list is set up for */
extern u16 white_palette[];  /* the white palette */
extern u8 *sprite_loaded_texture;    /* the texture loaded last */
extern s16 clip_right;    /* the view's right and bottom edge */
extern s16 clip_bottom;
extern s16 clip_middle_x;    /* its middle */
extern s16 clip_middle_y;

void SheetSpriteDrawFaded();
void SheetSpriteDrawFlash();
void PrizePanelClear(void *sprite);
void *NodeAllocAny(s32 size);
void DrawAdd(u16 layer, s32 priority, void (*draw)(), void *data);

void LettersDrawOne(s16 x, s16 y, u16 picture, s32 shade, u16 alpha, u16 palette, Sheet *sheet);

/*
 * @routine 80035260 LettersWrite
 * WHAT IT DOES: Writes a text.
 * HOW: Makes a sprite for each letter in the frame's memory and puts it in the draw queue. When there is
 *      no memory left the letter is missing but keeps its place.
 * Entry: the letters, the text, the place, brightness, alpha, palette (0 lets the text choose), the draw
 *        queue's layer and priority. Exit: nothing.
 */
void LettersWrite(Sheet *sheet, u16 *text, s16 x, s16 y, u8 shade, u8 alpha, u8 palette, u8 layer, u8 priority) {
    LetterSprite *sprite;
    s16 at;
    s16 down;
    u16 letter;
    u16 width;
    s32 color;

    at = x;
    down = y;
    letter = *text;
    color = palette;
    while (letter != TEXT_END) {
        if (letter == TEXT_NEW_LINE) {
            at = x;
            down += LINE_HEIGHT;
        } else if (letter == TEXT_SPACE || letter == TEXT_THIN_SPACE) {
            if (letter == TEXT_SPACE) {
                at += SPACE_WIDTH;
            } else {
                at += THIN_SPACE_WIDTH;
            }
        } else if (letter == TEXT_COLOR) {
            text++;
            if (palette == 0) {
                color = *text;
            }
        } else if (letter == TEXT_SKIP) {
            text += 3;
        } else if (letter != TEXT_NOTHING) {
            if (((letter & 0xF000) >> 12) == 0) {
                width = WIDE_LETTER;
            } else {
                width = (letter & 0xF000) >> 12;
            }
            sprite = NodeAllocAny(sizeof(LetterSprite));
            if (sprite != NULL) {
                PrizePanelClear(sprite);
                sprite->alpha = alpha;
                sprite->shade = shade;
                sprite->sheet = sheet;
                sprite->color = color + 1;
                sprite->x = at;
                sprite->y = down;
                sprite->picture = letter & 0xFFF;
                DrawAdd(layer, priority, SheetSpriteDrawFaded, sprite);
            }
            at += width;
        }
        text++;
        letter = *text;
    }
}

/*
 * @routine 80035408 LettersDrawLine
 * WHAT IT DOES: Draws a line of the draw queue.
 * HOW: Reads the text as LettersWrite does and draws every letter at once.
 * Entry: the line. Exit: nothing.
 */
void LettersDrawLine(Letters *line) {
    u16 *text;
    s16 x;
    s16 y;
    u16 letter;
    u16 width;
    s32 color;

    text = line->text;
    x = line->x;
    y = line->y;
    letter = *text;
    color = line->palette;
    while (letter != TEXT_END) {
        if (letter == TEXT_NEW_LINE) {
            x = line->x;
            y += LINE_HEIGHT;
        } else if (letter == TEXT_SPACE || letter == TEXT_THIN_SPACE) {
            if (letter == TEXT_SPACE) {
                x += SPACE_WIDTH;
            } else {
                x += THIN_SPACE_WIDTH;
            }
        } else if (letter == TEXT_COLOR) {
            text++;
            if (line->palette == 0) {
                color = *text;
            }
        } else if (letter == TEXT_SKIP) {
            text += 3;
        } else if (letter != TEXT_NOTHING) {
            if (((letter & 0xF000) >> 12) == 0) {
                width = WIDE_LETTER;
            } else {
                width = (letter & 0xF000) >> 12;
            }
            LettersDrawOne(x, y, letter & 0xFFF, line->shade, line->alpha, color, line->sheet);
            x += width;
        }
        text++;
        letter = *text;
    }
}

/*
 * @routine 80035548 LettersDrawLineStart
 * WHAT IT DOES: Draws the start of a line of the draw queue, for text that appears bit by bit.
 * HOW: As LettersDrawLine, but stops after the line's limit, which counts the text's numbers and not its
 *      letters.
 * Entry: the line. Exit: nothing.
 */
void LettersDrawLineStart(Letters *line) {
    u16 *text;
    s16 x;
    s16 y;
    u16 letter;
    u16 width;
    s32 color;
    u8 count;

    text = line->text;
    x = line->x;
    y = line->y;
    letter = *text;
    count = 0;
    color = line->palette;
    while (letter != TEXT_END) {
        if (count >= line->limit) {
            break;
        }
        if (letter == TEXT_NEW_LINE) {
            x = line->x;
            y += LINE_HEIGHT;
        } else if (letter == TEXT_SPACE || letter == TEXT_THIN_SPACE) {
            if (letter == TEXT_SPACE) {
                x += SPACE_WIDTH;
            } else {
                x += THIN_SPACE_WIDTH;
            }
        } else if (letter == TEXT_COLOR) {
            text++;
            count++;
            if (line->palette == 0) {
                color = *text;
            }
        } else if (letter == TEXT_SKIP) {
            text += 3;
            count += 3;
        } else if (letter != TEXT_NOTHING) {
            if (((letter & 0xF000) >> 12) == 0) {
                width = WIDE_LETTER;
            } else {
                width = (letter & 0xF000) >> 12;
            }
            LettersDrawOne(x, y, letter & 0xFFF, line->shade, line->alpha, color, line->sheet);
            x += width;
        }
        text++;
        letter = *text;
        count++;
    }
}

/*
 * @routine 800356AC LettersWriteStart
 * WHAT IT DOES: Writes the start of a text; nothing is known to reach it.
 * HOW: As LettersWrite with the limit of LettersDrawLineStart.
 * Entry: the letters, the text, the place, brightness, alpha, palette, the limit, the draw queue's layer
 *        and priority. Exit: nothing.
 */
void LettersWriteStart(Sheet *sheet, u16 *text, s16 x, s16 y, u8 shade, u8 alpha, u8 palette, u8 limit, u8 layer,
                   u8 priority) {
    LetterSprite *sprite;
    s16 at;
    u16 letter;
    u16 width;
    s32 color;
    u8 count;

    at = x;
    letter = *text;
    color = palette;
    count = 0;
    while (letter != TEXT_END) {
        if (count >= limit) {
            break;
        }
        if (letter == TEXT_NEW_LINE) {
            at = x;
            y += LINE_HEIGHT;
        } else if (letter == TEXT_SPACE || letter == TEXT_THIN_SPACE) {
            if (letter == TEXT_SPACE) {
                at += SPACE_WIDTH;
            } else {
                at += THIN_SPACE_WIDTH;
            }
        } else if (letter == TEXT_COLOR) {
            text++;
            count++;
            if (palette == 0) {
                color = *text;
            }
        } else if (letter == TEXT_SKIP) {
            text += 3;
            count += 3;
        } else if (letter != TEXT_NOTHING) {
            if (((letter & 0xF000) >> 12) == 0) {
                width = WIDE_LETTER;
            } else {
                width = (letter & 0xF000) >> 12;
            }
            sprite = NodeAllocAny(sizeof(LetterSprite));
            if (sprite != NULL) {
                PrizePanelClear(sprite);
                sprite->alpha = alpha;
                sprite->shade = shade;
                sprite->sheet = sheet;
                sprite->color = color + 1;
                sprite->x = at;
                sprite->y = y;
                sprite->picture = letter & 0xFFF;
                DrawAdd(layer, priority, SheetSpriteDrawFaded, sprite);
            }
            at += width;
        }
        text++;
        letter = *text;
        count++;
    }
}

/*
 * @routine 80035878 LettersDrawOne
 * WHAT IT DOES: Draws one letter.
 * HOW: A rectangle in the letter's own size, lit and let through by the primitive colour. It is left out
 *      when it starts right of or below the view; one that starts left of or above the view is not cut.
 *      The palette and the texture are loaded only when they are not the ones loaded last. After it the
 *      drawing is set up for plain sprites again.
 * Entry: the place from the view's middle, the picture, brightness, alpha, palette, the letters.
 * Exit: nothing.
 */
void LettersDrawOne(s16 x, s16 y, u16 picture, s32 shade, u16 alpha, u16 palette, Sheet *sheet) {
    u16 (*palettes)[16];
    Frame *frame;
    u8 *texels;
    s16 left;
    s16 top;
    s16 right;
    s16 bottom;

    frame = sheet->frames;
    palettes = (u16 (*)[16])(frame + sheet->count);
    frame += picture;
    left = x + clip_middle_x;
    top = y + clip_middle_y;
    right = left + frame->width;
    bottom = top + frame->height;
    if (left <= clip_right && top <= clip_bottom && left < right && top < bottom) {
        if (drawn_last != STATE_SPRITES) {
            drawn_last = STATE_SPRITES;
            sprite_loaded_palette = NULL;
            sprite_loaded_texture = NULL;
            gSPDisplayList(draw_list_end++, sprite_setup_list);
        }
        gDPPipeSync(draw_list_end++);
        gDPSetRenderMode(draw_list_end++, G_RM_XLU_SURF, G_RM_XLU_SURF2);
        gSPObjRenderMode(draw_list_end++, G_OBJRM_XLU | G_OBJRM_ANTIALIAS | G_OBJRM_BILERP);
        gDPSetCombine(draw_list_end++, COMBINE_LIT_0, COMBINE_LIT_1);
        gDPSetPrimColor(draw_list_end++, 0, 0, shade, shade, shade, alpha);
        if (palette == PALETTE_WHITE) {
            if (sprite_loaded_palette != white_palette) {
                sprite_loaded_palette = white_palette;
                gDPLoadTLUT_pal16(draw_list_end++, 0, white_palette);
            }
        } else if (palettes[palette] != sprite_loaded_palette) {
            sprite_loaded_palette = palettes[palette];
            gDPLoadTLUT_pal16(draw_list_end++, 0, palettes[palette]);
        }
        texels = (u8 *)sheet + frame->texels;
        if (texels != sprite_loaded_texture) {
            gDPLoadTextureTile_4b(draw_list_end++, (u8 *)sheet + frame->texels, G_IM_FMT_CI, frame->width, frame->height,
                                  0, 0, frame->width - 1, frame->height - 1, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
            sprite_loaded_texture = texels;
        }
        gSPTextureRectangle(draw_list_end++, left << 2, top << 2, right << 2, bottom << 2, 0, 0, 0, 1 << 10, 1 << 10);
        gDPPipeSync(draw_list_end++);
        gDPSetRenderMode(draw_list_end++, 0x00500000, 0x00053048);
        gDPSetCombine(draw_list_end++, COMBINE_PLAIN_0, COMBINE_PLAIN_1);
        gSPObjRenderMode(draw_list_end++, G_OBJRM_ANTIALIAS | G_OBJRM_BILERP);
        gDPSetPrimColor(draw_list_end++, 0, 0, 255, 255, 255, 255);
    }
}

/*
 * @routine 80035DE0 LettersWritePlain
 * WHAT IT DOES: Writes a text whose letters are drawn without alpha.
 * HOW: As LettersWrite, with another draw routine.
 * Entry: the letters, the text, the place, brightness, palette (0 lets the text choose), the draw queue's
 *        layer and priority. Exit: nothing.
 */
void LettersWritePlain(Sheet *sheet, u16 *text, s16 x, s16 y, u8 shade, u8 palette, u8 layer, u8 priority) {
    LetterSprite *sprite;
    s16 at;
    s16 down;
    u16 letter;
    u16 width;
    s32 color;

    at = x;
    down = y;
    letter = *text;
    color = palette;
    while (letter != TEXT_END) {
        if (letter == TEXT_NEW_LINE) {
            at = x;
            down += LINE_HEIGHT;
        } else if (letter == TEXT_SPACE || letter == TEXT_THIN_SPACE) {
            if (letter == TEXT_SPACE) {
                at += SPACE_WIDTH;
            } else {
                at += THIN_SPACE_WIDTH;
            }
        } else if (letter == TEXT_COLOR) {
            text++;
            if (palette == 0) {
                color = *text;
            }
        } else if (letter == TEXT_SKIP) {
            text += 3;
        } else if (letter != TEXT_NOTHING) {
            if (((letter & 0xF000) >> 12) == 0) {
                width = WIDE_LETTER;
            } else {
                width = (letter & 0xF000) >> 12;
            }
            sprite = NodeAllocAny(sizeof(LetterSprite));
            if (sprite != NULL) {
                PrizePanelClear(sprite);
                sprite->shade = shade;
                sprite->sheet = sheet;
                sprite->color = color + 1;
                sprite->x = at;
                sprite->y = down;
                sprite->picture = letter & 0xFFF;
                DrawAdd(layer, priority, SheetSpriteDrawFlash, sprite);
            }
            at += width;
        }
        text++;
        letter = *text;
    }
}
