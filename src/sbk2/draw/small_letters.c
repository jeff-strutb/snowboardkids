/* The small letters: 8 by 8 dots, 64 of them on one picture that stays loaded while only letters are drawn. */
#include "sbk2.h"

enum { DRAWING_LETTERS = 1 };    /* drawn_last */
enum { LETTER = 8, LETTERS = 64, SHEET = 64, PALETTE = 32 }; /* dots, how many, dots, bytes */
enum { NO_PALETTE = -1, OWN_PALETTE = 0xFF };
enum { ONE_TO_ONE = 1 << 10 };   /* a step of one dot of the picture for one of the screen */

/* a text to be drawn. The bytes 1 to 4 and 7 in it change its palette, '\n' starts a new line */
typedef struct LettersJob {
    /* 0x0 */ s16 x;
    /* 0x2 */ s16 y;
    /* 0x4 */ u16 palette;
    /* 0x6 */ u8 pad6;
    /* 0x7 */ u8 brightness;
    /* 0x8 */ u8 *text;
} LettersJob; /* 0xC */

/* a picture of a sheet */
typedef struct SheetPicture {
    /* 0x0 */ void *texels;
    /* 0x4 */ void *palette;
    /* 0x8 */ u16 width;
    /* 0xA */ u16 height;
} SheetPicture;

/* the part of the screen the view covers */
typedef struct Window {
    /* 0x0 */ s16 left;
    /* 0x2 */ s16 top;
    /* 0x4 */ s16 right;
    /* 0x6 */ s16 bottom;
    /* 0x8 */ s16 middle_x;
    /* 0xA */ s16 middle_y;
    /* 0xC */ s16 texture_off;  /* textures have to be switched on first */
} Window;

extern Gfx small_letters_setup[];     /* sets up for letters */
extern void *small_letters_texels;     /* the letters' picture */
extern u8 *small_letters_palettes;       /* their palettes */
extern s8 small_letters_palette_loaded;        /* the palette loaded now */
extern Gfx *draw_list_end;      /* the end of the display list being built */
extern s16 drawn_last;       /* what the last things drawn were */
extern u16 white_palette[16];   /* a palette that is mixed while the game runs */
extern Window clip_edges;

void SheetFindPicture(void *sheet, u16 frame, SheetPicture *out);
void *NodeAllocAny(s32 size);
void DrawAdd(u16 view, u8 layer, void *draw, void *arg);

/*
 * @routine 800680F0 SmallLettersSet
 * WHAT IT DOES: Takes over the file of the small letters.
 * HOW: Looks up its first picture and keeps where that and its palettes lie.
 * Entry: the file. Exit: small_letters_texels, small_letters_palettes.
 */
void SmallLettersSet(void *sheet) {
    SheetPicture found;

    SheetFindPicture(sheet, 0, &found);
    small_letters_texels = found.texels;
    small_letters_palettes = found.palette;
}

/*
 * @routine 80068128 SmallLettersDraw
 * WHAT IT DOES: Draws a text in the small letters.
 * HOW: Loads their picture unless letters were drawn just before, and the palette when it is another one. Each letter
 *   from '!' to '_' is a rectangle, cut at the left and the top of the view; one that starts past the right or the
 *   bottom is left out.
 * Entry: the text's record. Exit: draw_list_end moves on; drawn_last, small_letters_palette_loaded say what is loaded.
 */
void SmallLettersDraw(LettersJob *job) {
    s16 x;
    s16 y;
    s16 left;
    s16 top;
    s16 right;
    s16 bottom;
    s16 s;
    s16 t;
    u8 cell;
    u8 *text;

    if (clip_edges.texture_off != 0) {
        gSPTexture(draw_list_end++, 0x8000, 0x8000, 0, G_TX_RENDERTILE, 1);
    }
    text = job->text;
    x = job->x;
    y = job->y;
    if (*text != 0) {
        if (drawn_last != DRAWING_LETTERS) {
            drawn_last = DRAWING_LETTERS;
            small_letters_palette_loaded = NO_PALETTE;
            gSPDisplayList(draw_list_end++, small_letters_setup);
            gDPLoadTextureBlock_4b(draw_list_end++, small_letters_texels, G_IM_FMT_CI, SHEET, SHEET, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
        }
        if (small_letters_palette_loaded != job->palette) {
            small_letters_palette_loaded = job->palette;
            gDPLoadTLUT_pal16(draw_list_end++, 0, small_letters_palettes + job->palette * PALETTE);
        }
        for (text = job->text; *text != 0; text++) {
            if (*text < ' ') {
                if (*text == '\n') {
                    x = job->x;
                    y += LETTER;
                }
                if (*text == 1) {
                    gDPLoadTLUT_pal16(draw_list_end++, 0, small_letters_palettes + 1 * PALETTE);
                }
                if (*text == 2) {
                    gDPLoadTLUT_pal16(draw_list_end++, 0, small_letters_palettes + 2 * PALETTE);
                }
                if (*text == 3) {
                    gDPLoadTLUT_pal16(draw_list_end++, 0, small_letters_palettes + 3 * PALETTE);
                }
                if (*text == 4) {
                    gDPLoadTLUT_pal16(draw_list_end++, 0, small_letters_palettes + 4 * PALETTE);
                }
                if (*text == 7) {
                    gDPLoadTLUT_pal16(draw_list_end++, 0, small_letters_palettes + 7 * PALETTE);
                }
            } else {
                cell = *text - ' ';
                if (cell != 0 && cell < LETTERS) {
                    left = x + clip_edges.middle_x;
                    top = y + clip_edges.middle_y;
                    right = left + LETTER;
                    bottom = top + LETTER;
                    s = t = 0;
                    if (left < clip_edges.left) {
                        s = clip_edges.left - left;
                        left = clip_edges.left;
                    }
                    if (top < clip_edges.top) {
                        t = clip_edges.top - top;
                        top = clip_edges.top;
                    }
                    if (left <= clip_edges.right && top <= clip_edges.bottom && left < right && top < bottom) {
                        s += (cell & 7) * LETTER;
                        t += cell & 0x38;
                        gSPTextureRectangle(draw_list_end++, left << 2, top << 2, right << 2, bottom << 2, G_TX_RENDERTILE,
                                            s << 5, t << 5, ONE_TO_ONE, ONE_TO_ONE);
                    }
                }
                x += LETTER;
            }
        }
    }
}

/*
 * @routine 800688D4 SmallLettersShow
 * WHAT IT DOES: Asks for a text in the small letters to be drawn in a view.
 * HOW: Copies the text and makes its record, both in the frame's own memory. Without that it is not drawn.
 * Entry: its place from the middle of the view, the palette, the text, the view, the layer. Exit: nothing.
 */
void SmallLettersShow(s16 x, s16 y, u16 palette, u8 *text, s32 view, s32 layer) {
    s32 length;
    s32 i;
    u8 *copy;
    LettersJob *job;

    length = 0;
    while (text[length] != 0) {
        length++;
    }
    length++;
    copy = NodeAllocAny(length);
    if (copy != NULL) {
        for (i = 0; i < length; i++) {
            copy[i] = text[i];
        }
        job = NodeAllocAny(sizeof(LettersJob));
        if (job != NULL) {
            job->x = x;
            job->y = y;
            job->palette = palette;
            job->text = copy;
            DrawAdd(view, layer, SmallLettersDraw, job);
        }
    }
}

/*
 * @routine 800689C0 SmallLettersDrawDark
 * WHAT IT DOES: Draws a text in the small letters, darkened as the record says.
 * HOW: As SmallLettersDraw, with the colours multiplied by a gray, which is taken off again behind the text. Palette 0xFF
 *   is the one that is mixed while the game runs.
 * Entry: the text's record. Exit: draw_list_end moves on; drawn_last, small_letters_palette_loaded say what is loaded.
 */
void SmallLettersDrawDark(LettersJob *job) {
    s16 x;
    s16 y;
    s16 left;
    s16 top;
    s16 right;
    s16 bottom;
    s16 s;
    s16 t;
    u8 cell;
    u8 *text;

    if (clip_edges.texture_off != 0) {
        gSPTexture(draw_list_end++, 0x8000, 0x8000, 0, G_TX_RENDERTILE, 1);
    }
    text = job->text;
    x = job->x;
    y = job->y;
    if (*text != 0) {
        if (drawn_last != DRAWING_LETTERS) {
            drawn_last = DRAWING_LETTERS;
            small_letters_palette_loaded = NO_PALETTE;
            gSPDisplayList(draw_list_end++, small_letters_setup);
            gDPLoadTextureBlock_4b(draw_list_end++, small_letters_texels, G_IM_FMT_CI, SHEET, SHEET, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
        }
        gDPPipeSync(draw_list_end++);
        gDPSetCombine(draw_list_end++, 0x11FE23, 0xFFFFF3F9);
        gDPSetPrimColor(draw_list_end++, 0, 0, job->brightness, job->brightness, job->brightness, 0xFF);
        if (small_letters_palette_loaded != job->palette) {
            small_letters_palette_loaded = job->palette;
            if (job->palette == OWN_PALETTE) {
                gDPLoadTLUT_pal16(draw_list_end++, 0, white_palette);
            } else {
                gDPLoadTLUT_pal16(draw_list_end++, 0, small_letters_palettes + job->palette * PALETTE);
            }
        }
        for (text = job->text; *text != 0; text++) {
            if (*text < ' ') {
                if (*text == '\n') {
                    x = job->x;
                    y += LETTER;
                }
                if (*text == 1) {
                    gDPLoadTLUT_pal16(draw_list_end++, 0, small_letters_palettes + 1 * PALETTE);
                }
                if (*text == 2) {
                    gDPLoadTLUT_pal16(draw_list_end++, 0, small_letters_palettes + 2 * PALETTE);
                }
                if (*text == 3) {
                    gDPLoadTLUT_pal16(draw_list_end++, 0, small_letters_palettes + 3 * PALETTE);
                }
                if (*text == 4) {
                    gDPLoadTLUT_pal16(draw_list_end++, 0, small_letters_palettes + 4 * PALETTE);
                }
                if (*text == 7) {
                    gDPLoadTLUT_pal16(draw_list_end++, 0, small_letters_palettes + 7 * PALETTE);
                }
            } else {
                cell = *text - ' ';
                if (cell != 0 && cell < LETTERS) {
                    left = x + clip_edges.middle_x;
                    top = y + clip_edges.middle_y;
                    right = left + LETTER;
                    bottom = top + LETTER;
                    s = t = 0;
                    if (left < clip_edges.left) {
                        s = clip_edges.left - left;
                        left = clip_edges.left;
                    }
                    if (top < clip_edges.top) {
                        t = clip_edges.top - top;
                        top = clip_edges.top;
                    }
                    if (left <= clip_edges.right && top <= clip_edges.bottom && left < right && top < bottom) {
                        s += (cell & 7) * LETTER;
                        t += cell & 0x38;
                        gSPTextureRectangle(draw_list_end++, left << 2, top << 2, right << 2, bottom << 2, G_TX_RENDERTILE,
                                            s << 5, t << 5, ONE_TO_ONE, ONE_TO_ONE);
                    }
                }
                x += LETTER;
            }
        }
        gDPPipeSync(draw_list_end++);
        gDPSetCombine(draw_list_end++, 0x60E2C1, 0xFFC7FFFF);
        gDPSetPrimColor(draw_list_end++, 0, 0, 0xFF, 0xFF, 0xFF, 0xFF);
    }
}
