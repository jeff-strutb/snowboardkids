/* Memory for loaded files and tables. A block is known by a number, which the
 * game keeps in loaded_blocks: one that MemoryTake made holds memory of its own,
 * one that MemoryHold made stands for a file's record, which is always there. */
#include <stdlib.h>
#include "sbk.h"

#define BLOCKS 80

typedef struct Block {
    void *start;            /* NULL while the number is free */
    u8 owned;               /* it is the host's memory, to be given back */
    u32 size;               /* then its bytes */
} Block;

static Block blocks[BLOCKS];

/*
 * WHAT IT DOES: Gives every block back, once when the game starts.
 */
void MemoryInit(void) {
    s32 i;

    for (i = 0; i < BLOCKS; i++) MemoryGive(i);
}

/*
 * WHAT IT DOES: Finds a free number for a block.
 * Exit: the number, or -1 when all are in use.
 */
static s32 BlockFree(void) {
    s32 i;

    for (i = 0; i < BLOCKS; i++) {
        if (blocks[i].start == NULL) {
            return i;
        }
    }
    return -1;
}

/*
 * WHAT IT DOES: Takes a block of memory, cleared.
 * Entry: the size in bytes. Exit: the block's number, or -1 when there is none.
 */
s32 MemoryTake(u32 size) {
    s32 number;

    number = BlockFree();
    if (number != -1) {
        blocks[number].start = calloc(1, size != 0 ? size : 1);
        if (blocks[number].start == NULL) {
            return -1;
        }
        blocks[number].owned = 1;
        blocks[number].size = size;
    }
    return number;
}

/*
 * WHAT IT DOES: Gives a number to a file's record.
 * Entry: the record. Exit: the block's number, or -1.
 */
s32 MemoryHold(const void *record) {
    s32 number;

    number = BlockFree();
    if (number != -1 && record != NULL) {
        blocks[number].start = (void *)record;
        blocks[number].owned = 0;
        return number;
    }
    return -1;
}

/*
 * WHAT IT DOES: Gives a block back.
 * HOW: A number of -1 or of a free block does nothing.
 * Entry: the block's number. Exit: -1 always, for the caller to keep in its place.
 */
s32 MemoryGive(s32 number) {
    if (number != -1 && blocks[number].start != NULL) {
        if (blocks[number].owned) {
            free(blocks[number].start);
        }
        blocks[number].start = NULL;
        blocks[number].owned = 0;
    }
    return -1;
}

/*
 * WHAT IT DOES: Finds what a block holds.
 * Entry: the block's number. Exit: its memory or its file's record; NULL for none.
 */
void *MemoryAddress(s32 number) {
    if (number < 0 || number >= BLOCKS) {
        return NULL;
    }
    return blocks[number].start;
}

/*
 * WHAT IT DOES: Finds the memory MemoryTake gave out under a number.
 * Entry: the number. Exit: the memory and its size; NULL when there is none.
 */
const void *MemoryBlockTaken(s32 number, u32 *size) {
    if (!blocks[number].owned) {
        return NULL;
    }
    *size = blocks[number].size;
    return blocks[number].start;
}
