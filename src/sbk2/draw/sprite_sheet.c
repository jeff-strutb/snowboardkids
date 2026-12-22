/* Finding a picture in a sheet: a file of 16 color pictures with a table in
 * front and their palettes behind the table. */
#include "sbk2.h"

typedef struct SheetEntry {
    /* 0x00 */ s32 offset;    /* of the dots, from the sheet's start */
    /* 0x04 */ u16 palette;
    /* 0x06 */ u16 width;
    /* 0x08 */ u16 height;
    /* 0x0A */ u8 pad0A[6];
} SheetEntry; /* 0x10 */

typedef struct Sheet {
    /* 0x00 */ s32 pad00;
    /* 0x04 */ s32 count;
    /* 0x08 */ SheetEntry entry[1]; /* count of them, then the palettes */
} Sheet;

typedef struct SheetPicture {
    /* 0x00 */ u8 *dots;
    /* 0x04 */ u8 *palette;
    /* 0x08 */ u16 width;
    /* 0x0A */ u16 height;
} SheetPicture; /* 0x0C */

#define PALETTE_SIZE 32

/*
 * @routine 80019280 SheetFindPicture
 * WHAT IT DOES: Finds a picture in a sheet, with its own palette.
 * HOW: Reads the sheet's table; the palettes follow it.
 * Entry: the sheet, the picture's number, where to put what is found. Exit: nothing.
 */
void SheetFindPicture(Sheet *sheet, u16 number, SheetPicture *found) {
    SheetEntry *entry = sheet->entry;
    u8 *palettes = (u8 *)(entry + sheet->count);

    entry += number;
    found->dots = (u8 *)sheet + entry->offset;
    found->palette = palettes + entry->palette * PALETTE_SIZE;
    found->width = entry->width;
    found->height = entry->height;
}

/*
 * @routine 800192CC SheetFindRecolored
 * WHAT IT DOES: Finds a picture in a sheet, with a palette the caller chooses.
 * HOW: As SheetFindPicture.
 * Entry: the sheet, the picture's number, the palette's, where to put what is found. Exit: nothing.
 */
void SheetFindRecolored(Sheet *sheet, u16 number, u8 palette, SheetPicture *found) {
    SheetEntry *entry = sheet->entry;
    u8 *palettes = (u8 *)(entry + sheet->count);

    entry += number;
    found->dots = (u8 *)sheet + entry->offset;
    found->palette = palettes + palette * PALETTE_SIZE;
    found->width = entry->width;
    found->height = entry->height;
}
