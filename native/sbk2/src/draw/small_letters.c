/* The small letters: 8 by 8 dots, 64 of them on one picture that stays loaded while only letters are drawn. */
#include "sbk2.h"

enum { LETTER = 8, LETTERS = 64, SHEET = 64 }; /* dots, how many, dots */
enum { OWN_PALETTE = 0xFF };
enum { ONE_TO_ONE = 1 << 10 };   /* a step of one dot of the picture for one of the screen */

extern Gfx small_letters_setup[];     /* sets up for letters */

static const SpriteSheet *small_letters; /* the letters' sheet: one picture and its palettes */

/*
 * WHAT IT DOES: Chooses one of the letters' palettes.
 * Entry: its number, 0xFF for the white one. Exit: nothing.
 */
static void SmallLettersPalette(s32 number) {
    const SheetPicture *picture;

    picture = &small_letters->pictures[0];
    gDPLoadTLUT_pal16(draw_list_end++, 0, SheetPalette(small_letters, picture, number == OWN_PALETTE ? PALETTE_WHITE : picture->palette + number));
}

/*
 * WHAT IT DOES: Gets the drawing ready for a text.
 */
static void SmallLettersBegin(void) {
    if (view_now_kind != 0) {
        gSPTexture(draw_list_end++, 0x8000, 0x8000, 0, G_TX_RENDERTILE, 1);
    }
    if (drawn_last != DRAWN_SMALL_LETTERS) {
        drawn_last = DRAWN_SMALL_LETTERS;
        gSPDisplayList(draw_list_end++, small_letters_setup);
        gDPLoadTextureBlock_4b(draw_list_end++, small_letters->pictures[0].image, G_IM_FMT_CI, SHEET, SHEET, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
    }
}

/*
 * WHAT IT DOES: Draws the letters of a text.
 * HOW: Each from '!' to '_' is a rectangle. The bytes 1 to 4 and 7 change the palette, '\n' starts a
 *   new line.
 * Entry: the text's record. Exit: nothing.
 */
static void SmallLettersWrite(const Label *label) {
    const char *text;
    s32 x;
    s32 y;
    s32 left;
    s32 top;
    s32 cell;

    SmallLettersPalette(label->palette);
    x = label->x;
    y = label->y;
    for (text = label->text; *text != 0; text++) {
        if ((u8)*text < ' ') {
            if (*text == '\n') {
                x = label->x;
                y += LETTER;
            } else if ((*text >= 1 && *text <= 4) || *text == 7) {
                SmallLettersPalette(*text);
            }
            continue;
        }
        cell = (u8)*text - ' ';
        left = x + clip_middle.x;
        top = y + clip_middle.y;
        if (cell != 0 && cell < LETTERS && left <= clip_edges.right && top <= clip_edges.bottom) {
            gSPTextureRectangle(draw_list_end++, left * 4, top * 4, (left + LETTER) * 4, (top + LETTER) * 4, G_TX_RENDERTILE,
                                (cell & 7) * LETTER << 5, (cell & 0x38) << 5, ONE_TO_ONE, ONE_TO_ONE);
        }
        x += LETTER;
    }
}

/*
 * @routine 800680F0 SmallLettersSet
 * WHAT IT DOES: Takes over the sheet of the small letters.
 * HOW: Keeps it.
 * Entry: the sheet. Exit: small_letters.
 */
void SmallLettersSet(const SpriteSheet *sheet) {
    small_letters = sheet;
}

/*
 * WHAT IT DOES: Tells whether the letters are loaded: they are not when the game has only just begun.
 */
s32 SmallLettersThere(void) {
    return small_letters != NULL;
}

/*
 * @routine 80068128 SmallLettersDraw
 * WHAT IT DOES: Draws a text in the small letters.
 * HOW: Binds their picture unless letters were drawn just before. Each letter from '!' to '_' is a rectangle; one that
 *   starts past the right or the bottom is left out.
 * Entry: the text's record. Exit: draw_list_end moves on; drawn_last.
 */
void SmallLettersDraw(Label *label) {
    if (*label->text != 0) {
        SmallLettersBegin();
        SmallLettersWrite(label);
    }
}

/*
 * @routine 800688D4 SmallLettersShow
 * WHAT IT DOES: Asks for a text in the small letters to be drawn in a view.
 * HOW: Copies the text and makes its record, both in the tick's own memory. Without that it is not drawn.
 * Entry: its place from the middle of the view, the palette, the text, the view, the layer. Exit: nothing.
 */
void SmallLettersShow(s16 x, s16 y, u16 palette, const char *text, s32 view, s32 layer) {
    s32 size;
    char *copy;
    Label *label;

    size = strlen(text) + 1;
    copy = NodeAllocAny(size);
    label = NodeAllocAny(sizeof(Label));
    if (copy != NULL && label != NULL) {
        memcpy(copy, text, size);
        label->x = x;
        label->y = y;
        label->palette = palette;
        label->bright = 0xFF;
        label->text = copy;
        DrawAdd(view, layer, SmallLettersDraw, label);
    }
}

/*
 * @routine 800689C0 SmallLettersDrawDark
 * WHAT IT DOES: Draws a text in the small letters, darkened as the record says.
 * HOW: As SmallLettersDraw, with the colours multiplied by a gray, which is taken off again behind the text. Palette 0xFF
 *   is the white one.
 * Entry: the text's record. Exit: draw_list_end moves on; drawn_last.
 */
void SmallLettersDrawDark(Label *label) {
    if (*label->text != 0) {
        SmallLettersBegin();
        gDPSetCombine(draw_list_end++, 0x11FE23, 0xFFFFF3F9);
        gDPSetPrimColor(draw_list_end++, 0, 0, label->bright, label->bright, label->bright, 0xFF);
        SmallLettersWrite(label);
        gDPSetCombine(draw_list_end++, 0x60E2C1, 0xFFC7FFFF);
        gDPSetPrimColor(draw_list_end++, 0, 0, 0xFF, 0xFF, 0xFF, 0xFF);
    }
}
