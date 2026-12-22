/* A line of digits and signs, drawn as pictures of a sheet: the times, the
 * counts and the money of the race's display. */
#include "sbk2.h"

enum { OPAQUE = 0xFF, LETTER_WIDTH = 8 };
enum { PICTURE_G = 0xA, PICTURE_QUOTES = 0xB, PICTURE_QUOTE = 0xC, PICTURE_COLON = 0xD };

/* a picture for the display list, solid */
typedef struct Picture {
    /* 0x0 */ s16 x;
    /* 0x2 */ s16 y;
    /* 0x4 */ void *sheet;
    /* 0x8 */ s16 frame;
    /* 0xA */ u8 palette;
} Picture; /* 0xC */

/* and one that lets through what is behind it */
typedef struct FadedPicture {
    /* 0x0 */ s16 x;
    /* 0x2 */ s16 y;
    /* 0x4 */ void *sheet;
    /* 0x8 */ s16 frame;
    /* 0xA */ s16 tint;
    /* 0xC */ u8 unkC;
    /* 0xD */ u8 palette;
    /* 0xE */ u8 alpha;
} FadedPicture; /* 0x10 */

void *NodeAllocAny(s32 size);
void DrawAdd(u16 view, u8 layer, void *draw, void *arg);
void SheetSpriteDrawPalette();
void SheetSpriteDrawFaded();

/*
 * @routine 8003BD60 MarkTextDraw
 * WHAT IT DOES: Draws a line of digits, 'G', ':', '"' and '\'' with the pictures of a sheet.
 * HOW: Counts the letters that show and takes a record for each from the frame's memory. The bytes 1 to 4 set the
 *   palette, a space only moves on. Solid ones are drawn with SheetSpriteDrawPalette, the others with SheetSpriteDrawFaded, whose palettes
 *   count from 1.
 * Entry: the text, its place, its alpha (0xFF is solid), the sheet, the view, the layer. Exit: nothing.
 */
void MarkTextDraw(u8 *text, s16 x, s16 y, s16 alpha, void *sheet, s16 view, s16 layer) {
    s32 count;
    s32 palette;
    s32 i;
    Picture *p;
    FadedPicture *f;

    count = 0;
    palette = 0;
    for (i = 0; text[i] != 0; i++) {
        switch (text[i]) {
        case 1:
        case 2:
        case 3:
        case 4:
        case ' ':
            break;
        default:
            count++;
            break;
        }
    }
    if (alpha == OPAQUE) {
        p = NodeAllocAny(count * sizeof(Picture));
        for (i = 0; text[i] != 0; i++) {
            switch (text[i]) {
            case 1:
                palette = 1;
                break;
            case 2:
                palette = 2;
                break;
            case 3:
                palette = 3;
                break;
            case 4:
                palette = 4;
                break;
            case ' ':
                x += LETTER_WIDTH;
                break;
            case 'G':
                p->frame = PICTURE_G;
                p->x = x;
                p->y = y;
                p->sheet = sheet;
                p->palette = palette;
                x += LETTER_WIDTH;
                DrawAdd(view, layer, SheetSpriteDrawPalette, p);
                p++;
                break;
            case ':':
                p->frame = PICTURE_COLON;
                p->x = x;
                p->y = y;
                p->sheet = sheet;
                p->palette = palette;
                x += LETTER_WIDTH;
                DrawAdd(view, layer, SheetSpriteDrawPalette, p);
                p++;
                break;
            case '"':
                p->frame = PICTURE_QUOTES;
                p->x = x;
                p->y = y;
                p->sheet = sheet;
                p->palette = palette;
                x += LETTER_WIDTH;
                DrawAdd(view, layer, SheetSpriteDrawPalette, p);
                p++;
                break;
            case '\'':
                p->frame = PICTURE_QUOTE;
                p->x = x;
                p->y = y;
                p->sheet = sheet;
                p->palette = palette;
                x += LETTER_WIDTH;
                DrawAdd(view, layer, SheetSpriteDrawPalette, p);
                p++;
                break;
            default:
                p->frame = text[i] - '0';
                p->x = x;
                p->y = y;
                p->sheet = sheet;
                p->palette = palette;
                x += LETTER_WIDTH;
                DrawAdd(view, layer, SheetSpriteDrawPalette, p);
                p++;
                break;
            }
        }
    } else {
        f = NodeAllocAny(count * sizeof(FadedPicture));
        for (i = 0; i < count; i++) {
            f[i].unkC = 0;
            f[i].palette = 0;
            f[i].alpha = alpha;
            f[i].tint = 0xFF;
        }
        for (i = 0; text[i] != 0; i++) {
            switch (text[i]) {
            case 1:
                palette = 1;
                break;
            case 2:
                palette = 2;
                break;
            case 3:
                palette = 3;
                break;
            case 4:
                palette = 4;
                break;
            case ' ':
                x += LETTER_WIDTH;
                break;
            case 'G':
                f->frame = PICTURE_G;
                f->x = x;
                f->y = y;
                f->sheet = sheet;
                f->palette = palette + 1;
                x += LETTER_WIDTH;
                DrawAdd(view, layer, SheetSpriteDrawFaded, f);
                f++;
                break;
            case ':':
                f->frame = PICTURE_COLON;
                f->x = x;
                f->y = y;
                f->sheet = sheet;
                f->palette = palette + 1;
                x += LETTER_WIDTH;
                DrawAdd(view, layer, SheetSpriteDrawFaded, f);
                f++;
                break;
            case '"':
                f->frame = PICTURE_QUOTES;
                f->x = x;
                f->y = y;
                f->sheet = sheet;
                f->palette = palette + 1;
                x += LETTER_WIDTH;
                DrawAdd(view, layer, SheetSpriteDrawFaded, f);
                f++;
                break;
            case '\'':
                f->frame = PICTURE_QUOTE;
                f->x = x;
                f->y = y;
                f->sheet = sheet;
                f->palette = palette + 1;
                x += LETTER_WIDTH;
                DrawAdd(view, layer, SheetSpriteDrawFaded, f);
                f++;
                break;
            default:
                f->frame = text[i] - '0';
                f->x = x;
                f->y = y;
                f->sheet = sheet;
                f->palette = palette + 1;
                x += LETTER_WIDTH;
                DrawAdd(view, layer, SheetSpriteDrawFaded, f);
                f++;
                break;
            }
        }
    }
}
