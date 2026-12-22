/* Memory for loaded files, scenes and tasks: blocks cut from 2 MB behind the game's own variables, in the order of their
 * addresses. A block that is given back stays until the last frame that may have used it is drawn. */
#include "sbk2.h"

#define POOL_BYTES 0x200000
#define FRAME_BITS 0xFFFFFFF     /* the count of frames goes round at these */
#define NOT_USED -1              /* no frame uses the block any more */

/* what lies in front of a block */
typedef struct Block {
    /* 0x00 */ struct Block *prev;
    /* 0x04 */ struct Block *next;
    /* 0x08 */ s32 owner;        /* blocks of one owner are shared; 0 for none */
    /* 0x0C */ s32 users;
    /* 0x10 */ u32 size;         /* with this head */
    /* 0x14 */ s32 loading;      /* something is on its way into it */
    /* 0x18 */ s32 freed_at;     /* the frame it was given back in */
    /* 0x1C */ u32 load_order;
} Block; /* 0x20 */

#define HEAD(block) (((Block *)(block))[-1])
#define FIRST ((Block *)block_pool)

extern u8 block_pool[POOL_BYTES]; /* the pool */
extern s32 frame_made;            /* the frame being made */
extern s32 frame_drawn;            /* the frame drawn last */
extern Block *block_first;         /* the lowest block */

OSIntMask osSetIntMask(OSIntMask mask);

/*
 * @routine 8006A220 BlockReset
 * WHAT IT DOES: Empties the pool, once when the game starts.
 * HOW: Drops the list and clears every byte.
 * Entry: nothing. Exit: block_first is NULL.
 */
void BlockReset(void) {
    u8 *at;
    s32 i;

    block_first = NULL;
    at = block_pool;
    for (i = 0; i < POOL_BYTES; i++) {
        *at++ = 0;
    }
}

/*
 * @routine 8006A258 BlockGet
 * WHAT IT DOES: Gives a block of memory, or the one its owner has already.
 * HOW: A block of the same owner is shared; if its size is another one the result is NULL, though the user is counted.
 *   Else it takes the first gap between two blocks that is wide enough, or the room behind the last.
 * Entry: the owner or 0, the size, where to say whether the block was there before. Exit: the block, or NULL when there
 *   is no room.
 */
void *BlockGet(s32 owner, u32 size, u8 *found) {
    Block *b;
    Block *new;
    u32 room;

    *found = 0;
    size = ((size + 15) >> 4 << 4) + sizeof(Block);
    if (owner != 0) {
        for (b = block_first; b != NULL; b = b->next) {
            if (b->owner == owner) {
                b->users++;
                if (b->size != size) {
                    return NULL;
                }
                *found = 1;
                return b + 1;
            }
        }
    }
    if (block_first == NULL) {
        if (size > POOL_BYTES) {
            return NULL;
        }
        block_first = FIRST;
        FIRST->prev = NULL;
        FIRST->next = NULL;
        FIRST->owner = owner;
        FIRST->users = 1;
        FIRST->size = size;
        FIRST->loading = 0;
        FIRST->freed_at = NOT_USED;
        return FIRST + 1;
    }
    b = block_first;
    while (b->next != NULL) {
        room = (u32)b->next - (u32)b;
        if (room >= size + b->size) {
            new = (Block *)((u8 *)b + b->size);
            new->prev = b;
            new->next = b->next;
            new->owner = owner;
            new->users = 1;
            new->size = size;
            new->loading = 0;
            new->freed_at = NOT_USED;
            b->next = new;
            new->next->prev = new;
            return new + 1;
        }
        b = b->next;
    }
    room = (u32)(block_pool + POOL_BYTES) - (u32)b;
    if (room >= size + b->size) {
        new = (Block *)((u8 *)b + b->size);
        new->prev = b;
        new->next = NULL;
        new->owner = owner;
        new->users = 1;
        new->size = size;
        new->loading = 0;
        new->freed_at = NOT_USED;
        b->next = new;
        return new + 1;
    }
    return NULL;
}

/*
 * @routine 8006A3FC BlockRelease
 * WHAT IT DOES: Gives a block of memory back.
 * HOW: Counts one user less and notes the frame; BlockSweep takes it off the list later.
 * Entry: the block, or NULL. Exit: NULL, to be stored in its place.
 */
void *BlockRelease(void *block) {
    if (block == NULL) {
        return NULL;
    }
    HEAD(block).users--;
    HEAD(block).freed_at = frame_made;
    return NULL;
}

/*
 * @routine 8006A428 BlockSweep
 * WHAT IT DOES: Makes room: drops the blocks that nothing uses any more.
 * HOW: A block goes when it has no user, no load is on its way into it and the frame it was given back in is drawn.
 * Entry: nothing. Exit: nothing.
 */
void BlockSweep(void) {
    Block *b;

    for (b = block_first; b != NULL; b = b->next) {
        if (((frame_drawn - b->freed_at) & FRAME_BITS) < 0x8000000) {
            b->freed_at = NOT_USED;
        }
        if (b->users == 0 && b->loading == 0 && b->freed_at < 0) {
            if (b->prev != NULL) {
                b->prev->next = b->next;
            } else {
                block_first = b->next;
            }
            if (b->next != NULL) {
                b->next->prev = b->prev;
            }
        }
    }
}

/*
 * @routine 8006A4DC BlockSetLoading
 * WHAT IT DOES: Notes that something is on its way into a block.
 * HOW: Sets the mark in its head.
 * Entry: the block. Exit: nothing.
 */
void BlockSetLoading(void *block) {
    HEAD(block).loading = 1;
}

/*
 * @routine 8006A4E8 BlockSetLoaded
 * WHAT IT DOES: Notes that a block's load is there.
 * HOW: Clears the mark in its head with interrupts off; the loading thread calls it.
 * Entry: the block. Exit: nothing.
 */
void BlockSetLoaded(void *block) {
    OSIntMask mask;

    mask = osSetIntMask(1);
    HEAD(block).loading = 0;
    osSetIntMask(mask);
}

/*
 * @routine 8006A51C BlockIsLoading
 * WHAT IT DOES: Tells whether something is still on its way into a block.
 * HOW: Reads the mark in its head.
 * Entry: the block. Exit: 1 or 0.
 */
s32 BlockIsLoading(void *block) {
    return HEAD(block).loading;
}

/*
 * @routine 8006A524 BlockSetLoadOrder
 * WHAT IT DOES: Gives a block's load its number.
 * HOW: Stores it in its head; later loads have higher numbers.
 * Entry: the block, the number. Exit: nothing.
 */
void BlockSetLoadOrder(void *block, u32 order) {
    HEAD(block).load_order = order;
}

/*
 * @routine 8006A52C BlockLoadOrder
 * WHAT IT DOES: Tells the number of a block's load.
 * HOW: Reads it from its head.
 * Entry: the block. Exit: the number.
 */
u32 BlockLoadOrder(void *block) {
    return HEAD(block).load_order;
}
