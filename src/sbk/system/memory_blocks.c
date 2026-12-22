/* Memory for loaded files and tables: blocks cut from the 1.75 MB behind the
 * game's own variables, in the order of their addresses. A block is known by a
 * number, so it could be moved together with its neighbours. */
#include "sbk.h"

#define BLOCKS 80
#define POOL_BYTES 0x1C0000
#define ROUNDED(size) ((((size) + 15) >> 4) << 4)

enum {
    FREE,
    MOVABLE,
    FIXED
};

typedef struct Block {
    struct Block *prev;
    struct Block *next;
    u8 *start;
    u32 size;
    u8 number; /* 0x10 its place in block_records */
    u8 state;  /* 0x11 */
} Block; /* 0x14 */

extern Block block_list;           /* the list's head: its next is the lowest block */
extern Block block_records[BLOCKS];
extern Block *block_record_stack[BLOCKS];  /* the records, those in use first */
extern u16 blocks_used;             /* how many are in use */
extern u8 *blocks_end;             /* the end of the highest block */
extern u8 memory_pool[];            /* the pool */

void MemoryFindEnd(void);

/*
 * @routine 80042BC0 MemoryFindEnd
 * WHAT IT DOES: Finds again where the highest block ends.
 * HOW: Walks to the list's last block; with no block it is the pool's start.
 * Entry: nothing. Exit: blocks_end is set.
 */
void MemoryFindEnd(void) {
    Block *block;

    block = block_list.next;
    if (block == NULL) {
        blocks_end = memory_pool;
    } else {
        while (block->next != NULL) {
            block = block->next;
        }
        blocks_end = block->start + block->size;
    }
}

/*
 * @routine 80042C20 MemoryNothing
 * WHAT IT DOES: Nothing.
 * HOW: Returns; the race's set up calls it all the same.
 * Entry: nothing. Exit: nothing.
 */
void MemoryNothing(void) {
}

/*
 * @routine 80042C28 MemoryInit
 * WHAT IT DOES: Empties the pool, once when the game starts.
 * HOW: Numbers the 80 records, marks them free and clears the list.
 * Entry: nothing. Exit: nothing.
 */
void MemoryInit(void) {
    s32 i;

    for (i = 0; i < BLOCKS; i++) {
        block_record_stack[i] = &block_records[i];
        block_records[i].number = i;
        block_records[i].state = FREE;
    }
    blocks_used = 0;
    block_list.next = NULL;
    MemoryFindEnd();
}

/*
 * @routine 80042CDC MemoryTakeRecord
 * WHAT IT DOES: Takes a free block record.
 * HOW: The next of block_record_stack, marked movable.
 * Entry: nothing. Exit: the record, or NULL when all 80 are in use.
 */
Block *MemoryTakeRecord(void) {
    Block *block;

    if (blocks_used >= BLOCKS) {
        return NULL;
    }
    block = block_record_stack[blocks_used];
    block->state = MOVABLE;
    blocks_used++;
    return block;
}

/*
 * @routine 80042D28 MemoryGiveRecord
 * WHAT IT DOES: Gives a block record back.
 * HOW: Puts it on top of block_record_stack and marks it free.
 * Entry: the record. Exit: nothing.
 */
void MemoryGiveRecord(Block *block) {
    blocks_used--;
    block_record_stack[blocks_used] = block;
    block->state = FREE;
}

/*
 * @routine 80042D58 MemoryTake
 * WHAT IT DOES: Takes a block of memory.
 * HOW: Rounds the size up to 16 bytes and takes the first gap between two blocks
 *   that holds it, or the space after the last while the pool has room.
 * Entry: the size in bytes. Exit: the block's number, or -1 when the pool or the
 *   records are used up.
 */
s32 MemoryTake(u32 size) {
    Block *at;
    Block *block;
    Block *next;
    u32 gap;

    at = block_list.next;
    while (at != NULL) {
        next = at->next;
        if (next == NULL) {
            break;
        }
        gap = next->start - at->start - at->size;
        if (gap >= ROUNDED(size)) {
            block = MemoryTakeRecord();
            if (block == NULL) {
                return -1;
            }
            block->prev = at;
            block->next = at->next;
            next = at->next;
            if (next != NULL) {
                next->prev = block;
            }
            at->next = block;
            block->start = at->start + at->size;
            block->size = ROUNDED(size);
            return block->number;
        }
        at = next;
    }
    gap = (u32)blocks_end + ROUNDED(size) - (u32)memory_pool;
    if (gap > POOL_BYTES) {
        return -1;
    }
    if (at == NULL) {
        at = &block_list;
    }
    block = MemoryTakeRecord();
    if (block == NULL) {
        return -1;
    }
    block->prev = at;
    block->next = at->next;
    next = at->next;
    if (next != NULL) {
        next->prev = block;
    }
    at->next = block;
    block->start = blocks_end;
    block->size = ROUNDED(size);
    MemoryFindEnd();
    return block->number;
}

/*
 * @routine 80042EE4 MemoryGive
 * WHAT IT DOES: Gives a block of memory back.
 * HOW: Unlinks it, gives its record back and finds the pool's end again. A number
 *   of -1 or of a free block does nothing.
 * Entry: the block's number. Exit: -1 always, for the caller to keep in its place.
 */
s32 MemoryGive(s32 number) {
    Block *block;

    if (number == -1) {
        return -1;
    }
    block = &block_records[number];
    if (block->state != FREE) {
        if (block->next == NULL) {
            blocks_end -= block->size;
        }
        block->prev->next = block->next;
        if (block->next != NULL) {
            block->next->prev = block->prev;
        }
        MemoryGiveRecord(block);
        MemoryFindEnd();
    }
    return -1;
}

/*
 * @routine 80042FA0 MemoryCloseGaps
 * WHAT IT DOES: Closes the gaps between the blocks. Nothing is known to reach it.
 * HOW: From the lowest on, copies each block down to the end of the one before it;
 *   a FIXED block stays, and the next goes on from its end.
 * Entry: nothing. Exit: blocks_end is set again.
 */
void MemoryCloseGaps(void) {
    Block *block;
    u8 *to;
    u8 *from;
    u8 *copy;
    u32 i;

    block = block_list.next;
    to = memory_pool;
    while (block != NULL) {
        i = block->start - to;
        if (block->state != FIXED && i != 0) {
            from = block->start;
            copy = to;
            for (i = 0; i < block->size; i++) {
                copy[i] = from[i];
            }
            block->start = to;
        }
        to = block->start + block->size;
        block = block->next;
    }
    MemoryFindEnd();
}

/*
 * @routine 80043040 MemoryAddress
 * WHAT IT DOES: Finds where a block lies.
 * HOW: Reads its record.
 * Entry: the block's number. Exit: its address.
 */
u8 *MemoryAddress(s32 number) {
    return block_records[number].start;
}

/*
 * @routine 80043060 MemoryFix
 * WHAT IT DOES: Keeps a block from being moved.
 * HOW: Marks it FIXED, unless it is free.
 * Entry: the block's number. Exit: nothing.
 */
void MemoryFix(s32 number) {
    if (block_records[number].state != FREE) {
        block_records[number].state = FIXED;
    }
}

/*
 * @routine 80043094 MemoryUnfix
 * WHAT IT DOES: Lets a block be moved again. Nothing is known to reach it.
 * HOW: Marks it MOVABLE, unless it is free.
 * Entry: the block's number. Exit: nothing.
 */
void MemoryUnfix(s32 number) {
    if (block_records[number].state != FREE) {
        block_records[number].state = MOVABLE;
    }
}
