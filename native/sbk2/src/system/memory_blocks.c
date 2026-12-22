/* Memory for the scenes, the tasks and what they hold. The blocks are the host's, as many
 * and as large as are asked for. One that is given back stays as it is until the last
 * picture that may be drawn from it is gone. */
#include <stdlib.h>
#include "sbk2.h"
#include "pack.h"

#define TICKS_KEPT 4            /* the display draws from the last two ticks' lists */

/* what lies in front of a block */
typedef struct Block {
    _Alignas(16) struct Block *prev;
    struct Block *next;
    u32 size;
    u32 freed_at;               /* the tick it was given back in */
    u8 used;
} Block;

static Block *block_first;      /* the one taken last */
static u32 block_ticks;         /* ticks run */

/* the block with this memory, or NULL */
static Block *BlockFind(const void *memory) {
    Block *b;

    for (b = block_first; b != NULL; b = b->next) {
        if (b + 1 == memory) {
            return b;
        }
    }
    return NULL;
}

static void BlockDrop(Block *b) {
    if (b->prev != NULL) {
        b->prev->next = b->next;
    } else {
        block_first = b->next;
    }
    if (b->next != NULL) {
        b->next->prev = b->prev;
    }
    free(b);
}

/*
 * @routine 8006A220 BlockReset
 * WHAT IT DOES: Gives all memory back, once when the game starts.
 * HOW: Drops every block at once.
 * Entry: nothing. Exit: nothing.
 */
void BlockReset(void) {
    while (block_first != NULL) {
        BlockDrop(block_first);
    }
    block_ticks = 0;
}

/*
 * WHAT IT DOES: Gives every block back, as BlockRelease does.
 * Entry: nothing. Exit: nothing.
 */
void BlockReleaseAll(void) {
    Block *b;

    for (b = block_first; b != NULL; b = b->next) {
        if (b->used) {
            b->used = FALSE;
            b->freed_at = block_ticks;
        }
    }
}

/*
 * @routine 8006A258 BlockGet
 * WHAT IT DOES: Gives a block of memory.
 * HOW: Takes it from the host, cleared. The run ends when the host has none left.
 * Entry: the size. Exit: the block, aligned to 16.
 */
void *BlockGet(s32 size) {
    Block *b;

    b = calloc(1, sizeof(Block) + (size > 0 ? size : 0));
    if (b == NULL) {
        fprintf(stderr, "sbk2: no memory for a block of %d bytes\n", size);
        exit(1);
    }
    b->size = size;
    b->used = TRUE;
    b->next = block_first;
    if (block_first != NULL) {
        block_first->prev = b;
    }
    block_first = b;
    return b + 1;
}

/*
 * @routine 8006A3FC BlockRelease
 * WHAT IT DOES: Gives a block of memory or a loaded file back.
 * HOW: A block is marked with the tick, and BlockSweep gives it to the host later. A file has
 *   one user less.
 * Entry: the block or file, or NULL. Exit: NULL, to be stored in its place.
 */
void *BlockRelease(const void *memory) {
    Block *b;

    if (memory == NULL) {
        return NULL;
    }
    if (sbk_pack_has(memory)) {
        FileRelease(memory);
        return NULL;
    }
    b = BlockFind(memory);
    if (b != NULL && b->used) {
        b->used = FALSE;
        b->freed_at = block_ticks;
    }
    return NULL;
}

/*
 * @routine 8006A428 BlockSweep
 * WHAT IT DOES: Drops the blocks that nothing uses any more, once a tick.
 * HOW: A block goes when it was given back long enough ago for every picture drawn from it to
 *   be gone.
 * Entry: nothing. Exit: nothing.
 */
void BlockSweep(void) {
    Block *b;
    Block *next;

    block_ticks++;
    for (b = block_first; b != NULL; b = next) {
        next = b->next;
        if (!b->used && block_ticks - b->freed_at >= TICKS_KEPT) {
            BlockDrop(b);
        }
    }
}

/*
 * WHAT IT DOES: Finds the blocks that are in use, one by one.
 * Entry: how many come before it. Exit: the block and its size, or NULL when there are no more.
 */
const void *BlockTaken(s32 number, u32 *size) {
    Block *b;

    for (b = block_first; b != NULL; b = b->next) {
        if (b->used && number-- == 0) {
            *size = b->size;
            return b + 1;
        }
    }
    return NULL;
}
