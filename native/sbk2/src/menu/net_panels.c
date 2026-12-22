/* What the screens of the network game draw with: the game's own letters, boxes and pictures,
 * put on a view's list for one tick. */
#include "sbk2.h"
#include "menu.h"

enum { TEXT_MOST = 48, SPACES = 2, NARROW = 8, WIDE = 12 };
enum { OWN_SIZE = 0x400 };

/*
 * WHAT IT DOES: Finds the picture of a letter in the game's large letters.
 * HOW: The capitals are 12 dots wide, all else 8; what the game has no letter for is a space.
 * Entry: the letter. Exit: its number in a text.
 */
static u16 LetterOf(char c) {
    static const char others[] = "!\"#'*+,-./:=?@";
    const char *at;

    if (c >= 'A' && c <= 'Z') {
        return 10 + c - 'A';
    }
    if (c >= 'a' && c <= 'z') {
        return (NARROW << 12) + 46 + c - 'a';
    }
    if (c >= '0' && c <= '9') {
        return (NARROW << 12) + 36 + c - '0';
    }
    at = c == 0 ? NULL : strchr(others, c);
    if (at != NULL) {
        return (NARROW << 12) + 72 + (at - others);
    }
    return TEXT_SPACE;
}

/*
 * WHAT IT DOES: Tells how wide a line is in the large letters.
 */
s32 PanelTextWide(const char *text) {
    s32 wide;
    u16 letter;

    for (wide = 0; *text != 0; text++) {
        letter = LetterOf(*text);
        wide += letter == TEXT_SPACE || letter >> 12 != 0 ? NARROW : WIDE;
    }
    return wide;
}

/*
 * WHAT IT DOES: Writes a line in the large letters.
 * HOW: What would go past the width it is given is left out.
 * Entry: the letters, the text, its left upper corner from the middle of the view, the width, how
 *   white it glows (0 to 0xFF), its palette, the view, the layer. Exit: nothing.
 */
void PanelWrite(const SpriteSheet *letters, const char *text, s32 x, s32 y, s32 most, u8 glow, u8 palette, u8 view, u8 layer) {
    u16 *line;
    u16 letter;
    s32 count;

    line = NodeAllocAny((TEXT_MOST * SPACES + 1) * sizeof(u16));
    if (line == NULL) {
        return;
    }
    count = 0;
    for (; *text != 0 && count < (TEXT_MOST - 1) * SPACES; text++) {
        letter = LetterOf(*text);
        most -= letter == TEXT_SPACE || letter >> 12 != 0 ? NARROW : WIDE;
        if (most < 0) {
            break;
        }
        line[count++] = letter;
        if (letter == TEXT_SPACE) {
            line[count++] = letter;         /* one is half as wide as a letter */
        }
    }
    line[count] = TEXT_END;
    LettersWritePlain(letters, line, x, y, glow, palette, view, layer);
}

/*
 * WHAT IT DOES: The same with the line's middle at a place.
 */
void PanelWriteMiddle(const SpriteSheet *letters, const char *text, s32 middle, s32 y, u8 glow, u8 palette, u8 view, u8 layer) {
    PanelWrite(letters, text, middle - PanelTextWide(text) / 2, y, 320, glow, palette, view, layer);
}

/*
 * WHAT IT DOES: Writes a line in the small letters, of which there are only capitals.
 * Entry: the text, its place, how many letters at most, the palette, the view, the layer. Exit: nothing.
 */
void PanelWriteSmall(const char *text, s32 x, s32 y, s32 most, u16 palette, s32 view, s32 layer) {
    char line[TEXT_MOST];
    s32 i;

    for (i = 0; text[i] != 0 && i < most && i < TEXT_MOST - 1; i++) {
        line[i] = text[i] >= 'a' && text[i] <= 'z' ? text[i] - 'a' + 'A' : text[i];
        if (line[i] < ' ' || line[i] > '_') {
            line[i] = ' ';
        }
    }
    line[i] = 0;
    SmallLettersShow(x, y, palette, line, view, layer);
}

/*
 * WHAT IT DOES: The same with the line's middle in the middle of the view.
 */
void PanelWriteSmallMiddle(const char *text, s32 y, u16 palette, s32 view, s32 layer) {
    PanelWriteSmall(text, -(s32)strlen(text) * 4, y, TEXT_MOST, palette, view, layer);
}

/*
 * WHAT IT DOES: Draws a picture at its own size, more or less bright.
 * Entry: the sheet, the picture, its left upper corner, 1 for turned over, how bright, the view, the layer. Exit: nothing.
 */
void PanelPicture(const SpriteSheet *sheet, s32 frame, s32 x, s32 y, u8 flip, u8 bright, u8 view, u8 layer) {
    LitSprite *sprite;

    sprite = NodeAllocAny(sizeof(LitSprite));
    if (sprite != NULL) {
        memset(sprite, 0, sizeof(LitSprite));
        sprite->x = x;
        sprite->y = y;
        sprite->sheet = sheet;
        sprite->frame = frame;
        sprite->bright = bright;
        sprite->flip = flip;
        sprite->alpha = 0xFF;
        DrawAdd(view, layer, SheetSpriteDrawLit, sprite);
    }
}

/*
 * WHAT IT DOES: Draws a picture at any size about its middle.
 * Entry: the sheet, the picture, its middle, its size (0x100 for its own), how bright, the view, the layer. Exit: nothing.
 */
void PanelPictureSized(const SpriteSheet *sheet, s32 frame, s32 x, s32 y, s32 size, u8 bright, u8 view, u8 layer) {
    ScaledSprite *sprite;

    sprite = NodeAllocAny(sizeof(ScaledSprite));
    if (sprite != NULL) {
        memset(sprite, 0, sizeof(ScaledSprite));
        sprite->x = x;
        sprite->y = y;
        sprite->sheet = sheet;
        sprite->frame = frame;
        sprite->scale_x = OWN_SIZE * 0x100 / size;
        sprite->scale_y = OWN_SIZE * 0x100 / size;
        sprite->bright = bright;
        sprite->alpha = 0xFF;
        DrawAdd(view, layer, SheetSpriteDrawScaledLit, sprite);
    }
}

/*
 * WHAT IT DOES: Draws one of the options' boxes with a word in it, as the options screen does.
 * HOW: Picture 0 of its sheet is the long one, 1 the short. It glows white as its word does.
 * Entry: the boxes' sheet, the letters, the box, its left upper corner, its palette from 1, 0 for its own, the word, how it
 *   glows, the view, the layer. Exit: nothing.
 */
void PanelBox(const SpriteSheet *boxes, const SpriteSheet *letters, s32 box, s32 x, s32 y, u8 palette, const char *word, u8 glow, u8 view,
              u8 layer) {
    LitSprite *sprite;

    sprite = NodeAllocAny(sizeof(LitSprite));
    if (sprite != NULL) {
        memset(sprite, 0, sizeof(LitSprite));
        sprite->x = x;
        sprite->y = y;
        sprite->sheet = boxes;
        sprite->frame = box;
        sprite->bright = glow;
        sprite->palette = palette;
        DrawAdd(view, layer, SheetSpriteDrawFlash, sprite);
    }
    PanelWriteMiddle(letters, word, x + boxes->pictures[box].width / 2, y + 2, glow, 5, view, layer + 1);
}

/*
 * WHAT IT DOES: Fills a rectangle with a colour.
 * Entry: its left upper corner, its size, the colour as 0xRRGGBB, the view, the layer. Exit: nothing.
 */
void PanelFill(s32 x, s32 y, s32 width, s32 height, u32 colour, u8 view, u8 layer) {
    FillRect *rect;

    rect = NodeAllocAny(sizeof(FillRect));
    if (rect != NULL) {
        rect->x = x;
        rect->y = y;
        rect->width = width;
        rect->height = height;
        rect->red = colour >> 16;
        rect->green = colour >> 8;
        rect->blue = colour;
        DrawAdd(view, layer, RectFill, rect);
    }
}

/*
 * WHAT IT DOES: Tells how white the thing under a cursor glows, by a clock that counts steps.
 */
u8 PanelGlow(s32 clock) {
    clock &= 31;
    return clock < 16 ? clock * 10 : (32 - clock) * 10;
}
