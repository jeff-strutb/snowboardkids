/* The game's own letters: writing a line of them, all of it or only its first
 * letters, and drawing one letter by hand.
 *
 * A text is a list of 16 bit numbers. The low 12 bits are the letter's picture
 * in the sheet and the high 4 its width, 0 standing for 12 dots. The numbers
 * from 0xFFF0 on are commands. */
#include "sbk2.h"

enum { LINE_HEIGHT = 16, SPACE_WIDTH = 4, WIDE_LETTER = 12 };
enum { ALL_WHITE = 0xFF };       /* the palette outside of the sheet, as a text's */
enum { NO_LIMIT = -1 };

/* the texture's colour times the primitive colour, the alpha the same */
#define COMBINE_LIT_0 0x119623
#define COMBINE_LIT_1 0xFF2FFFFF
/* the texture alone: how plain sprites are drawn */
#define COMBINE_PLAIN_0 0xFFFFFF
#define COMBINE_PLAIN_1 0xFFFCF279

/* A letter on a view's list: it lasts for one tick, so the text says whose it is. */
typedef struct WrittenLetter {
    LitSprite sprite;
    const u16 *text;
    s32 number;
} WrittenLetter;

/* Where the reading of a text has got to, and the letter it found. */
typedef struct Reader {
    const u16 *text;
    s32 left;                   /* where lines begin */
    s32 next;                   /* where the next letter stands */
    s32 y;
    s32 x;                      /* the letter's place, */
    u16 picture;
    s32 color;                  /* its palette */
    s32 chosen;                 /* the palette is not the text's to choose */
    s32 limit;                  /* how many numbers are read, or NO_LIMIT */
    s32 count;
} Reader;

/*
 * WHAT IT DOES: Begins to read a text.
 * Entry: the reader, the text, its place, its palette (0 lets the text choose), how many of its
 *   numbers to read. Exit: nothing.
 */
static void ReaderOpen(Reader *r, const u16 *text, s32 x, s32 y, s32 palette, s32 limit) {
    r->text = text;
    r->left = r->next = r->x = x;
    r->y = y;
    r->picture = 0;
    r->color = palette;
    r->chosen = palette != 0;
    r->limit = limit;
    r->count = 0;
}

/*
 * WHAT IT DOES: Goes on to the next letter of a text.
 * HOW: Follows the commands on the way: spaces, new lines, colours.
 * Entry: the reader. Exit: 0 when there is none left; its x, y, picture and color.
 */
static s32 ReaderNext(Reader *r) {
    u16 letter;
    s32 width;

    for (;;) {
        letter = *r->text;
        if (letter == TEXT_END || (r->limit != NO_LIMIT && r->count >= r->limit)) {
            return 0;
        }
        r->text++;
        r->count++;
        switch (letter) {
        case TEXT_NEW_LINE:
            r->next = r->left;
            r->y += LINE_HEIGHT;
            break;
        case TEXT_SPACE:
        case TEXT_THIN_SPACE:
            r->next += SPACE_WIDTH;
            break;
        case TEXT_COLOUR:
            if (!r->chosen) {
                r->color = *r->text;
            }
            r->text++;
            r->count++;
            break;
        case TEXT_SKIP:
            r->text += 3;
            r->count += 3;
            break;
        case TEXT_NOTHING:
            break;
        default:
            width = letter >> 12;
            r->x = r->next;
            r->next += width == 0 ? WIDE_LETTER : width;
            r->picture = letter & 0xFFF;
            return 1;
        }
    }
}

/*
 * WHAT IT DOES: Draws a letter that is on a view's list, with its alpha.
 * HOW: Says first whose it is: the text's, by its number in it.
 */
static void WrittenLetterDrawFaded(WrittenLetter *letter) {
    gxSpriteOf(draw_list_end++, DrawOwner(letter->text), (draw_layer + 1) << 16 | letter->number);
    SheetSpriteDrawFaded(&letter->sprite);
}

/*
 * WHAT IT DOES: The same with SheetSpriteDrawFlash.
 */
static void WrittenLetterDrawFlash(WrittenLetter *letter) {
    gxSpriteOf(draw_list_end++, DrawOwner(letter->text), (draw_layer + 1) << 16 | letter->number);
    SheetSpriteDrawFlash(&letter->sprite);
}

/*
 * WHAT IT DOES: Puts every letter of a text on a view's list.
 * HOW: Makes a sprite for each in the tick's memory. When there is no memory left the letter is
 *   missing but keeps its place.
 * Entry: the letters, the text, the place, the limit, brightness, alpha, palette, how to draw one,
 *   the view and the layer. Exit: nothing.
 */
static void TextWrite(const SpriteSheet *sheet, const u16 *text, s32 x, s32 y, s32 limit, u8 shade, u8 alpha, u8 palette, void (*draw)(WrittenLetter *letter), u8 view, u8 layer) {
    WrittenLetter *letter;
    Reader reader;
    s32 number;

    ReaderOpen(&reader, text, x, y, palette, limit);
    for (number = 0; ReaderNext(&reader); number++) {
        letter = NodeAllocAny(sizeof(WrittenLetter));
        if (letter != NULL) {
            letter->sprite.x = reader.x;
            letter->sprite.y = reader.y;
            letter->sprite.sheet = sheet;
            letter->sprite.frame = reader.picture;
            letter->sprite.bright = shade;
            letter->sprite.flip = 0;
            letter->sprite.palette = reader.color + 1;
            letter->sprite.alpha = alpha;
            letter->text = text;
            letter->number = number;
            DrawAdd(view, layer, draw, letter);
        }
    }
}

/*
 * WHAT IT DOES: Draws a line of the draw queue, all of it or its start.
 */
static void LineDraw(const Letters *line, s32 limit) {
    Reader reader;

    ReaderOpen(&reader, line->text, line->x, line->y, line->palette, limit);
    while (ReaderNext(&reader)) {
        LettersDrawOne(reader.x, reader.y, reader.picture, line->bright, line->alpha, reader.color, line->sheet);
    }
}

/*
 * @routine 80035260 LettersWrite
 * WHAT IT DOES: Writes a text.
 * HOW: Makes a sprite for each letter in the tick's memory and puts it in the draw queue. When there is
 *      no memory left the letter is missing but keeps its place.
 * Entry: the letters, the text, the place, brightness, alpha, palette (0 lets the text choose), the view
 *        and the layer. Exit: nothing.
 */
void LettersWrite(const SpriteSheet *sheet, const u16 *text, s16 x, s16 y, u8 shade, u8 alpha, u8 palette, u8 view, u8 layer) {
    TextWrite(sheet, text, x, y, NO_LIMIT, shade, alpha, palette, WrittenLetterDrawFaded, view, layer);
}

/*
 * @routine 80035408 LettersDrawLine
 * WHAT IT DOES: Draws a line of the draw queue.
 * HOW: Reads the text as LettersWrite does and draws every letter at once.
 * Entry: the line. Exit: nothing.
 */
void LettersDrawLine(Letters *line) {
    LineDraw(line, NO_LIMIT);
}

/*
 * @routine 80035548 LettersDrawLineStart
 * WHAT IT DOES: Draws the start of a line of the draw queue, for text that appears bit by bit.
 * HOW: As LettersDrawLine, but stops after the line's limit, which counts the text's numbers and not its
 *      letters.
 * Entry: the line. Exit: nothing.
 */
void LettersDrawLineStart(Letters *line) {
    LineDraw(line, line->limit);
}

/*
 * @routine 800356AC LettersWriteStart
 * WHAT IT DOES: Writes the start of a text; nothing is known to reach it.
 * HOW: As LettersWrite with the limit of LettersDrawLineStart.
 * Entry: the letters, the text, the place, brightness, alpha, palette, the limit, the view
 *        and the layer. Exit: nothing.
 */
void LettersWriteStart(const SpriteSheet *sheet, const u16 *text, s16 x, s16 y, u8 shade, u8 alpha, u8 palette, u8 limit, u8 view, u8 layer) {
    TextWrite(sheet, text, x, y, limit, shade, alpha, palette, WrittenLetterDrawFaded, view, layer);
}

/*
 * @routine 80035878 LettersDrawOne
 * WHAT IT DOES: Draws one letter.
 * HOW: A rectangle in the letter's own size, lit and let through by the primitive colour. It is left out
 *      when it starts right of or below the view. After it the
 *      drawing is set up for plain sprites again.
 * Entry: the place from the view's middle, the picture, brightness, alpha, palette, the letters.
 * Exit: nothing.
 */
void LettersDrawOne(s16 x, s16 y, u16 picture, s32 shade, u16 alpha, u16 palette, const SpriteSheet *sheet) {
    const SheetPicture *letter;
    s32 left;
    s32 top;

    letter = &sheet->pictures[picture];
    left = x + clip_middle.x;
    top = y + clip_middle.y;
    if (left <= clip_edges.right && top <= clip_edges.bottom) {
        SheetSpriteBegin();
        gDPSetRenderMode(draw_list_end++, G_RM_XLU_SURF, G_RM_XLU_SURF2);
        gSPObjRenderMode(draw_list_end++, G_OBJRM_XLU | G_OBJRM_ANTIALIAS | G_OBJRM_BILERP);
        gDPSetCombine(draw_list_end++, COMBINE_LIT_0, COMBINE_LIT_1);
        gDPSetPrimColor(draw_list_end++, 0, 0, shade, shade, shade, alpha);
        SheetSpriteBind(sheet, letter, palette == ALL_WHITE ? PALETTE_WHITE : palette);
        gSPTextureRectangle(draw_list_end++, left * 4, top * 4, (left + letter->width) * 4, (top + letter->height) * 4, 0, 0, 0,
                            1 << 10, 1 << 10);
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
 * Entry: the letters, the text, the place, brightness, palette (0 lets the text choose), the view and
 *        the layer. Exit: nothing.
 */
void LettersWritePlain(const SpriteSheet *sheet, const u16 *text, s16 x, s16 y, u8 shade, u8 palette, u8 view, u8 layer) {
    TextWrite(sheet, text, x, y, NO_LIMIT, shade, 0xFF, palette, WrittenLetterDrawFlash, view, layer);
}
