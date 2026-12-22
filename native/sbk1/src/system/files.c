/* Loading the game's files. They were made into native records when the game was
 * built and lie in its pack: to load one is to put its record in a slot. */
#include "sbk.h"
#include "pack.h"

/*
 * WHAT IT DOES: Finds a file's record.
 * Entry: which file. Exit: the record, or NULL for a file the game has not.
 */
const void *FileRecord(s32 file) {
    if (file <= FILE_NONE || file >= FILES) {
        return NULL;
    }
    return sbk_pack_root((u32)file);
}

/*
 * WHAT IT DOES: Loads a file.
 * Entry: which file; the slot in loaded_blocks that is to hold its block. Exit:
 *   nothing. What the slot held before is not given back: the scenes do that.
 */
void FileLoad(s32 file, s32 slot) {
    loaded_blocks[slot] = MemoryHold(FileRecord(file));
}
