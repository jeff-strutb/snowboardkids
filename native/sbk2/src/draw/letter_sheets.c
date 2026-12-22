/* Loading the game's own letters. */
#include "sbk2.h"

/*
 * @routine 80035F80 LettersLoad
 * WHAT IT DOES: Loads the letters or the short set of them.
 * HOW: One of two sheets of pictures.
 * Entry: 1 for all letters, anything else for the short set. Exit: the sheet, for BlockFree to free.
 */
const SpriteSheet *LettersLoad(u8 which) {
    return LoadPacked(which == 1 ? FILE_SMALL_LETTERS : FILE_NUMBER_LETTERS);
}
