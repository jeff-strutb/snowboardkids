/* Finding a picture in a sheet, for who draws it on something else than a sprite. */
#include "sbk2.h"

/*
 * @routine 80019280 SheetFindPicture
 * WHAT IT DOES: Finds a picture in a sheet, with its own palette.
 * HOW: Reads the sheet's table.
 * Entry: the sheet, the picture's number, where to put what is found. Exit: nothing.
 */
void SheetFindPicture(const SpriteSheet *sheet, u16 number, FoundPicture *found) {
    SheetFindRecolored(sheet, number, sheet->pictures[number].palette, found);
}

/*
 * @routine 800192CC SheetFindRecolored
 * WHAT IT DOES: Finds a picture in a sheet, with a palette the caller chooses.
 * HOW: As SheetFindPicture.
 * Entry: the sheet, the picture's number, the palette's, where to put what is found. Exit: nothing.
 */
void SheetFindRecolored(const SpriteSheet *sheet, u16 number, u8 palette, FoundPicture *found) {
    const SheetPicture *picture;

    picture = &sheet->pictures[number];
    found->image = picture->image;
    found->palette = SheetPalette(sheet, picture, palette);
    found->width = picture->width;
    found->height = picture->height;
}
