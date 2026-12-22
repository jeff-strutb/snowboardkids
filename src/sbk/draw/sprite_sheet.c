/* Sprite sheets: a count, a row of sprite records, their palettes of 16
 * colours, then the texels. Everything in a sheet is an offset from its start. */
#include "sbk.h"

#define PALETTE_BYTES 32
#define SEGMENT_OFFSET 0xFFFFFF

typedef struct Sprite {
    s32 texels;                 /* from the start of the sheet */
    u16 palette;
    u8 width;
    u8 height;
} Sprite;

typedef struct SpriteSheet {
    s32 pad0;
    s32 count;
    Sprite sprites[1];          /* count of them, then the palettes */
} SpriteSheet;

/*
 * @routine 8004597C SegmentAddress
 * WHAT IT DOES: Turns an address inside a segment into a real one.
 * HOW: Drops the segment's number and adds the offset to the base.
 * Entry: the segment's base, the address. Exit: the sum.
 */
s32 SegmentAddress(s32 base, s32 address) {
    address &= SEGMENT_OFFSET;
    return base + address;
}

/*
 * @routine 80045990 SpriteFind
 * WHAT IT DOES: Finds a sprite's texels and its palette.
 * HOW: The palettes begin where the sprite records end.
 * Entry: the sheet, the sprite's number, where to put the two addresses.
 * Exit: *texels, *palette.
 */
void SpriteFind(SpriteSheet *sheet, u16 index, s32 *texels, s32 *palette) {
    Sprite *sprite;
    s32 palettes;

    palettes = sheet->count * 8 + (s32)sheet + 8;
    sprite = (Sprite *)((s32)sheet + index * 8 + 8);
    *texels = sprite->texels + (s32)sheet;
    *palette = sprite->palette * PALETTE_BYTES + palettes;
}

/*
 * @routine 800459D4 SpriteFindRecoloured
 * WHAT IT DOES: Finds a sprite's texels and any palette of its sheet.
 * HOW: As SpriteFind, with the palette's number from the caller.
 * Entry: the sheet, the sprite, the palette, where to put the addresses.
 * Exit: *texels, *palette.
 */
void SpriteFindRecoloured(SpriteSheet *sheet, u16 index, u16 colours, s32 *texels, s32 *palette) {
    s32 palettes;

    palettes = sheet->count * 8 + (s32)sheet + 8;
    *texels = sheet->sprites[index].texels + (s32)sheet;
    *palette = colours * PALETTE_BYTES + palettes;
}

/*
 * @routine 80045A1C SpriteFindSized
 * WHAT IT DOES: Finds a sprite's texels and palette, and tells its size.
 * HOW: As SpriteFind, then copies width and height.
 * Entry: the sheet, the sprite, where to put the four values.
 * Exit: *texels, *palette, *width, *height.
 */
void SpriteFindSized(SpriteSheet *sheet, u16 index, s32 *texels, s32 *palette, s16 *width, s16 *height) {
    Sprite *sprite;
    s32 palettes;

    palettes = sheet->count * 8 + (s32)sheet + 8;
    sprite = (Sprite *)((s32)sheet + index * 8 + 8);
    *texels = sprite->texels + (s32)sheet;
    *palette = sprite->palette * PALETTE_BYTES + palettes;
    *width = sprite->width;
    *height = sprite->height;
}
