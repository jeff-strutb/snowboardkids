/* A line of digits and signs, drawn as pictures of a sheet: the times, the
 * counts and the money of the race's display. */
#include "sbk2.h"

enum { OPAQUE = 0xFF, LETTER_WIDTH = 8 };
enum { PICTURE_G = 0xA, PICTURE_QUOTES = 0xB, PICTURE_QUOTE = 0xC, PICTURE_COLON = 0xD };

/*
 * @routine 8003BD60 MarkTextDraw
 * WHAT IT DOES: Draws a line of digits, 'G', ':', '"' and '\'' with the pictures of a sheet.
 * HOW: Counts the letters that show and takes a record for each from the tick's memory. The bytes 1 to 4 set the
 *   palette, a space only moves on. Solid ones are drawn with SheetSpriteDrawPalette, the others with SheetSpriteDrawFaded, whose palettes
 *   count from 1.
 * Entry: the text, its place, its alpha (0xFF is solid), the sheet, the view, the layer. Exit: nothing.
 */
void MarkTextDraw(const char *text, s16 x, s16 y, s16 alpha, const SpriteSheet *sheet, s16 view, s16 layer) {
    s32 count;
    s32 palette;
    s32 frame;
    s32 i;
    Sprite *p;
    LitSprite *f;

    count = 0;
    for (i = 0; text[i] != 0; i++) {
        if (text[i] != ' ' && (text[i] < 1 || text[i] > 4)) {
            count++;
        }
    }
    p = NULL;
    f = NULL;
    if (alpha == OPAQUE) {
        p = NodeAllocAny(count * sizeof(Sprite));
    } else {
        f = NodeAllocAny(count * sizeof(LitSprite));
    }
    if (p == NULL && f == NULL) {
        return;
    }
    palette = 0;
    for (i = 0; text[i] != 0; i++) {
        switch (text[i]) {
        case 1:
        case 2:
        case 3:
        case 4:
            palette = text[i];
            continue;
        case ' ':
            x += LETTER_WIDTH;
            continue;
        case 'G':
            frame = PICTURE_G;
            break;
        case ':':
            frame = PICTURE_COLON;
            break;
        case '"':
            frame = PICTURE_QUOTES;
            break;
        case '\'':
            frame = PICTURE_QUOTE;
            break;
        default:
            frame = text[i] - '0';
            break;
        }
        if (p != NULL) {
            p->frame = frame;
            p->x = x;
            p->y = y;
            p->sheet = sheet;
            p->palette = palette;
            DrawAdd(view, layer, SheetSpriteDrawPalette, p);
            p++;
        } else {
            f->frame = frame;
            f->x = x;
            f->y = y;
            f->sheet = sheet;
            f->palette = palette + 1;
            f->flip = 0;
            f->alpha = alpha;
            f->bright = 0xFF;
            DrawAdd(view, layer, SheetSpriteDrawFaded, f);
            f++;
        }
        x += LETTER_WIDTH;
    }
}
