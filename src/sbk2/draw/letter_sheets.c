/* Loading the game's own letters. */
#include "sbk2.h"

/* packed pictures in the cartridge, each from its start to its end */
extern u8 small_letter_sheet[];
extern u8 small_letter_sheet_end[];
extern u8 number_letters_file[];
extern u8 number_letters_file_end[];

/*
 * @routine 80035F80 LettersLoad
 * WHAT IT DOES: Loads the letters or the short set of them.
 * HOW: Unpacks one of two sheets of pictures from the cartridge.
 * Entry: 1 for all letters, anything else for the short set. Exit: the sheet, for BlockFree to free.
 */
void *LettersLoad(u8 which) {
    void *sheet;

    if (which == 1) {
        sheet = LoadPacked(small_letter_sheet, small_letter_sheet_end, 0x22E8);
    } else {
        sheet = LoadPacked(number_letters_file, number_letters_file_end, 0x508);
    }
    return sheet;
}
