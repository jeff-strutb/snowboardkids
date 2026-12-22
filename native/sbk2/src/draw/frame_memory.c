/* The memory a picture is built in: a block of each sort for each of the pictures that
 * are used by turns, given out from the front and taken back all at once. */
#include "sbk2.h"

#define PICTURE_MEMORY 0x200000  /* matrices, lights and vertices of a picture */
#define LIST_COMMANDS 0x10000    /* the commands of a display list */
#define NODE_MEMORY 0x40000      /* what is to be drawn */
#define LIST_RESERVE 0xD80       /* commands of a display list that are kept for what must be drawn */

extern Gfx *draw_list_limit;       /* the end of the display list's memory */
extern u8 *picture_memory[PICTURES];
extern u8 *picture_memory_free;       /* what is free of the current one */
extern u8 *picture_memory_limit;       /* its end */
extern u8 *node_memory;       /* the nodes' memory */
extern u8 *node_memory_free;       /* what is free of it */
extern u8 *node_memory_limit;       /* its end */

/*
 * @routine 8006F504 PictureMemoryTake
 * WHAT IT DOES: Takes the blocks for the matrices, lights and vertices of
 *   a picture.
 * HOW: One is filled while the pictures in the others are shown.
 * Entry: nothing. Exit: picture_memory.
 */
void PictureMemoryTake(void) {
    s32 i;

    for (i = 0; i < PICTURES; i++) {
        picture_memory[i] = BlockGet(PICTURE_MEMORY);
    }
}

/*
 * @routine 8006F550 PictureMemoryEmpty
 * WHAT IT DOES: Empties one of the pictures' blocks and has it filled from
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

    size = (size + 0xF) & ~0xF;
    if (size > picture_memory_limit - picture_memory_free) {
        return NULL;
    }
    place = picture_memory_free;
    picture_memory_free += size;
    return place;
}

/*
 * @routine 8006F5C0 NodeMemoryTake
 * WHAT IT DOES: Takes the block for the records of what is to be drawn.
 * HOW: One is enough: they are used up when the display list is built.
 * Entry: nothing. Exit: node_memory.
 */
void NodeMemoryTake(void) {
    node_memory = BlockGet(NODE_MEMORY);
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
 * HOW: From the front of the block, in steps of 16 bytes, for there may be pointers in it.
 * Entry: the size. Exit: the memory, or NULL when the block is full.
 */
void *NodeAlloc(u32 size) {
    u8 *place;

    size = (size + 0xF) & ~0xF;
    if (size > node_memory_limit - node_memory_free) {
        return NULL;
    }
    place = node_memory_free;
    node_memory_free += size;
    return place;
}

/*
 * @routine 8006F644 NodeAllocAny
 * WHAT IT DOES: Gives memory of any size that lasts until the display list is
 *   built.
 * HOW: NodeAlloc takes any size.
 * Entry: the size. Exit: the memory, or NULL when the block is full.
 */
void *NodeAllocAny(u32 size) {
    return NodeAlloc(size);
}

/*
 * WHAT IT DOES: Whether something lies in the memory NodeAlloc gives out: it is another
 *   thing in every tick.
 * Entry: the place. Exit: 1 or 0.
 */
s32 NodeMemoryHas(const void *place) {
    return (const u8 *)place >= node_memory && (const u8 *)place < node_memory + NODE_MEMORY;
}

/*
 * WHAT IT DOES: Whose a drawn thing's matrices and rectangles are (gbi.h), for the pictures
 *   between two ticks.
 * HOW: The record's own, which is the same one in the tick before, or nobody's when it lies in
 *   NodeAlloc's memory.
 * Entry: the record. Exit: the owner, or NULL.
 */
const void *DrawOwner(const void *record) {
    return NodeMemoryHas(record) ? NULL : record;
}

/*
 * @routine 8006F668 DrawListMemoryTake
 * WHAT IT DOES: Takes the blocks for the display lists.
 * HOW: One is filled while the others are shown.
 * Entry: nothing. Exit: draw_list_memory.
 */
void DrawListMemoryTake(void) {
    s32 i;

    for (i = 0; i < PICTURES; i++) {
        draw_list_memory[i] = BlockGet(LIST_COMMANDS * sizeof(Gfx));
    }
}

/*
 * @routine 8006F6AC DrawListBegin
 * WHAT IT DOES: Begins a new display list in one of the blocks.
 * HOW: Sets where the next command goes and the end.
 * Entry: which. Exit: draw_list_end, draw_list_limit.
 */
void DrawListBegin(s32 which) {
    draw_list_end = draw_list_memory[which];
    draw_list_limit = draw_list_end + LIST_COMMANDS;
}

/*
 * @routine 8006F6D8 DrawListFull
 * WHAT IT DOES: Whether the display list is nearly full.
 * HOW: What is left then is for the ends of the lists.
 * Entry: nothing. Exit: 1 when nothing more should be drawn.
 */
s32 DrawListFull(void) {
    return draw_list_limit - draw_list_end <= LIST_RESERVE;
}
