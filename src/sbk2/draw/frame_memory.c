/* The memory a picture is built in: two blocks of each sort, or one, given out
 * from the front and taken back all at once. */
#include "sbk2.h"

#define PICTURE_MEMORY 0x18000   /* matrices, lights and vertices, one block for each of two pictures */
#define LIST_MEMORY 0x10000      /* display lists, the same */
#define NODE_MEMORY 0x10000      /* what is to be drawn */
#define LIST_RESERVE 0x1AE0      /* bytes of display list that are kept for what must be drawn */

extern u8 *draw_list_limit;       /* the end of the display list's memory */
extern u8 *picture_memory[2];    /* the pictures' memory */
extern u8 *picture_memory_free;       /* what is free of the current one */
extern u8 *picture_memory_limit;       /* its end */
extern u8 *node_memory;       /* the nodes' memory */
extern u8 *node_memory_free;       /* what is free of it */
extern u8 *node_memory_limit;       /* its end */
extern u8 *draw_list_memory[2];    /* the display lists' memory */
extern Gfx *draw_list_end;      /* the end of the display list being built */

void *BlockGet(s32 owner, u32 size, s32 *found);
void *NodeAlloc(u32 size);

/*
 * @routine 8006F504 PictureMemoryTake
 * WHAT IT DOES: Takes the two blocks for the matrices, lights and vertices of
 *   a picture.
 * HOW: One is filled while the other is drawn from.
 * Entry: nothing. Exit: picture_memory.
 */
void PictureMemoryTake(void) {
    s32 found;

    picture_memory[0] = BlockGet(0, PICTURE_MEMORY, &found);
    picture_memory[1] = BlockGet(0, PICTURE_MEMORY, &found);
}

/*
 * @routine 8006F550 PictureMemoryEmpty
 * WHAT IT DOES: Empties one of a picture's two blocks and has it filled from
 *   now on.
 * HOW: Sets what is free and the end.
 * Entry: which. Exit: picture_memory_free, picture_memory_limit.
 */
void PictureMemoryEmpty(s32 which) {
    picture_memory_free = picture_memory[which];
    picture_memory_limit = picture_memory_free + PICTURE_MEMORY;
}

/*
 * @routine 8006F580 PictureAlloc
 * WHAT IT DOES: Gives memory that lasts until the picture is drawn.
 * HOW: From the front of the current block, in steps of 16 bytes.
 * Entry: the size. Exit: the memory, or NULL when the block is full.
 */
void *PictureAlloc(u32 size) {
    u8 *place;
    u8 *end;

    size = (size + 0xF) & ~0xF;
    place = picture_memory_free;
    end = place + size;
    if (end > picture_memory_limit) {
        return NULL;
    }
    picture_memory_free = end;
    return place;
}

/*
 * @routine 8006F5C0 NodeMemoryTake
 * WHAT IT DOES: Takes the block for the records of what is to be drawn.
 * HOW: One is enough: they are used up when the display list is built.
 * Entry: nothing. Exit: node_memory.
 */
void NodeMemoryTake(void) {
    s32 found;

    node_memory = BlockGet(0, NODE_MEMORY, &found);
}

/*
 * @routine 8006F5EC NodeMemoryEmpty
 * WHAT IT DOES: Empties the block of what is to be drawn.
 * HOW: Sets what is free and the end.
 * Entry: nothing. Exit: node_memory_free, node_memory_limit.
 */
void NodeMemoryEmpty(void) {
    node_memory_free = node_memory;
    node_memory_limit = node_memory_free + NODE_MEMORY;
}

/*
 * @routine 8006F610 NodeAlloc
 * WHAT IT DOES: Gives memory that lasts until the display list is built.
 * HOW: From the front of the block; the size is taken as it is.
 * Entry: the size, a multiple of 4. Exit: the memory, or NULL when the block
 *   is full.
 */
void *NodeAlloc(u32 size) {
    u8 *place;
    u8 *end;

    place = node_memory_free;
    end = place + size;
    if (end > node_memory_limit) {
        return NULL;
    }
    node_memory_free = end;
    return place;
}

/*
 * @routine 8006F644 NodeAllocAny
 * WHAT IT DOES: Gives memory of any size that lasts until the display list is
 *   built.
 * HOW: Makes the size a multiple of 8.
 * Entry: the size. Exit: the memory, or NULL when the block is full.
 */
void *NodeAllocAny(u32 size) {
    return NodeAlloc((size + 7) & ~7);
}

/*
 * @routine 8006F668 DrawListMemoryTake
 * WHAT IT DOES: Takes the two blocks for the display lists.
 * HOW: One is filled while the other is drawn from.
 * Entry: nothing. Exit: draw_list_memory.
 */
void DrawListMemoryTake(void) {
    s32 found;

    draw_list_memory[0] = BlockGet(0, LIST_MEMORY, &found);
    draw_list_memory[1] = BlockGet(0, LIST_MEMORY, &found);
}

/*
 * @routine 8006F6AC DrawListBegin
 * WHAT IT DOES: Begins a new display list in one of the two blocks.
 * HOW: Sets where the next command goes and the end.
 * Entry: which. Exit: draw_list_end, draw_list_limit.
 */
void DrawListBegin(s32 which) {
    draw_list_end = (Gfx *)draw_list_memory[which];
    draw_list_limit = (u8 *)draw_list_end + LIST_MEMORY;
}

/*
 * @routine 8006F6D8 DrawListFull
 * WHAT IT DOES: Whether the display list is nearly full.
 * HOW: Fewer than 860 commands of room count as full; what is left is for the
 *   ends of the lists.
 * Entry: nothing. Exit: 1 when nothing more should be drawn.
 */
s32 DrawListFull(void) {
    return (u32)(draw_list_limit - (u8 *)draw_list_end) <= LIST_RESERVE;
}
