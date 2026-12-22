/* The game's files. They were made into native records when the game was built and lie in
 * its pack: to load one is to be given its record. What is counted here is who holds which,
 * for a file that nobody held is one the game waits a step for (scene_run.c). */
#include "sbk2.h"
#include "pack.h"

/* what is known of a file */
typedef struct FileUse {
    const void *record;
    s16 users;
    u8 held;            /* somebody has it, or had it in this step */
    u8 loading;         /* it was asked for in this step and held by nobody */
} FileUse;

static FileUse file_uses[FILES];
static s32 files_loading;       /* files that were asked for in this step and held by nobody */

/*
 * @routine 8003B5A0 RomLoadsInit
 * WHAT IT DOES: Sets loading up.
 * HOW: Nobody holds a file.
 * Entry: nothing. Exit: nothing.
 */
void RomLoadsInit(void) {
    s32 i;

    for (i = 0; i < FILES; i++) {
        file_uses[i].users = 0;
        file_uses[i].held = FALSE;
        file_uses[i].loading = FALSE;
    }
    files_loading = 0;
}

/*
 * WHAT IT DOES: Finds a file's record.
 * HOW: The pack has it. A file without a record is a mistake in the build, and is told.
 * Entry: which file. Exit: the record, or NULL.
 */
const void *FileRecord(s32 file) {
    const void *record;

    if (file <= FILE_NONE || file >= FILES) {
        return NULL;
    }
    record = file_uses[file].record;
    if (record == NULL) {
        record = file_uses[file].record = sbk_pack_root(file);
        if (record == NULL) {
            fprintf(stderr, "sbk2: the game's data has no file %d\n", file);
        }
    }
    return record;
}

/*
 * @routine 8003B8F0 RomLoadPlain
 * @routine 8003BA24 RomLoadPacked
 * WHAT IT DOES: Gives a file to one more user.
 * HOW: The original read it from the cartridge when no block held it. All who ask for it in that
 *   step wait for it, not the first alone.
 * Entry: which file, where to say whether it was there already. Exit: its record, or NULL.
 */
const void *FileHold(s32 file, s32 *held) {
    const void *record;

    *held = TRUE;
    record = FileRecord(file);
    if (record != NULL) {
        file_uses[file].users++;
        if (!file_uses[file].held) {
            file_uses[file].held = TRUE;
            file_uses[file].loading = TRUE;
            files_loading++;
        }
        *held = !file_uses[file].loading;
    }
    return record;
}

/*
 * WHAT IT DOES: Takes a file back from one of its users.
 * Entry: its record. Exit: nothing.
 */
void FileRelease(const void *record) {
    s32 i;

    for (i = 0; i < FILES; i++) {
        if (file_uses[i].users > 0 && file_uses[i].record == record) {
            file_uses[i].users--;
            return;
        }
    }
}

/*
 * WHAT IT DOES: Begins a step for the files.
 * HOW: What was asked for in the step before is there, and what nobody uses any more is gone.
 * Entry: nothing. Exit: nothing.
 */
void FileSweep(void) {
    s32 i;

    files_loading = 0;
    for (i = 0; i < FILES; i++) {
        file_uses[i].loading = FALSE;
        if (file_uses[i].users == 0) {
            file_uses[i].held = FALSE;
        }
    }
}

/*
 * @routine 8003BB5C RomLoadsLeft
 * WHAT IT DOES: Says how many files are still being loaded.
 * HOW: Those asked for in this step. Those of LoadPackedInto are not counted.
 * Entry: nothing. Exit: the count.
 */
s32 RomLoadsLeft(void) {
    return files_loading;
}
