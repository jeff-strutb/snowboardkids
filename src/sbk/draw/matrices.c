/* The matrices the display list points at: a heap for each of the two frames in
 * the works, and the turns and places of the game made into the machine's form.
 *
 * The machine wants 16.16 numbers in rows of four, all the whole parts first,
 * then all the fractions. The game's turns are 4.12, so they go up by four bits;
 * its places are 16.16 already. */
#include "sbk.h"

#define SLOT_HEAP_0 1
#define SLOT_HEAP_1 2
#define HEAP_SIZE 0x8000

extern s16 loaded_blocks[64];      /* the numbers of the loaded data blocks */
extern s32 *matrix_heap_next;         /* the first free word of this frame's heap */
extern s32 *matrix_heap_start;         /* its start */
extern s32 matrix_heap_used;          /* bytes of it in use */

s32 MemoryTake(u32 size);
s32 *MemoryAddress(s32 block);
void osWritebackDCache(void *start, s32 size);

/*
 * @routine 800484F0 MatrixHeapInit
 * WHAT IT DOES: Sets the two matrix heaps aside, when the game starts.
 * HOW: 32 KB each, in data slots 1 and 2.
 * Entry: nothing. Exit: the two slots.
 */
void MatrixHeapInit(void) {
    loaded_blocks[SLOT_HEAP_0] = MemoryTake(HEAP_SIZE);
    loaded_blocks[SLOT_HEAP_1] = MemoryTake(HEAP_SIZE);
}

/*
 * @routine 80048524 MatrixHeapBegin
 * WHAT IT DOES: Empties one of the matrix heaps and makes it the current one.
 * HOW: Finds the block; its start is its first free word.
 * Entry: which of the two frames. Exit: matrix_heap_start, matrix_heap_next, matrix_heap_used.
 */
void MatrixHeapBegin(s32 frame) {
    matrix_heap_used = 0;
    if (frame == 0) {
        matrix_heap_next = matrix_heap_start = MemoryAddress(loaded_blocks[SLOT_HEAP_0]);
    } else {
        matrix_heap_next = matrix_heap_start = MemoryAddress(loaded_blocks[SLOT_HEAP_1]);
    }
}

/*
 * @routine 80048594 MatrixHeapAlloc
 * WHAT IT DOES: Takes room from the current matrix heap.
 * HOW: Rounds up to whole words, and keeps the bytes in use for the cache's
 *   sake.
 * Entry: the bytes wanted. Exit: the room, or NULL when it is full.
 */
s32 *MatrixHeapAlloc(u32 size) {
    s32 *start;
    u32 bytes;
    u32 used;

    start = matrix_heap_next;
    bytes = (size + 3) / 4 * 4;
    used = (u32)matrix_heap_next + bytes - (u32)matrix_heap_start;
    if (used >= HEAP_SIZE) {
        return NULL;
    }
    matrix_heap_next = (s32 *)((u32)matrix_heap_next + bytes);
    matrix_heap_used = used;
    return start;
}

/*
 * @routine 800485E8 MatrixHeapFlush
 * WHAT IT DOES: Writes a matrix heap back from the cache, for the machine to
 *   see. Nothing is known to reach it.
 * HOW: Only the bytes in use.
 * Entry: which of the two frames. Exit: nothing.
 */
void MatrixHeapFlush(s32 frame) {
    s32 *start;

    if (frame == 0) {
        start = MemoryAddress(loaded_blocks[SLOT_HEAP_0]);
        osWritebackDCache(start, matrix_heap_used);
    } else {
        start = MemoryAddress(loaded_blocks[SLOT_HEAP_1]);
        osWritebackDCache(start, matrix_heap_used);
    }
}

/*
 * @routine 8004864C MatrixCopy
 * WHAT IT DOES: Puts a copy of a finished matrix on the heap. Nothing is known
 *   to reach it.
 * HOW: Takes room for one and copies it.
 * Entry: the matrix. Exit: the copy, or NULL.
 */
Mtx *MatrixCopy(Mtx *from) {
    Mtx *out;

    out = (Mtx *)MatrixHeapAlloc(sizeof(Mtx));
    if (out == NULL) {
        return NULL;
    }
    *out = *from;
    return out;
}

/*
 * @routine 800486BC MatrixFromXform
 * WHAT IT DOES: Makes a turn and a place into the machine's matrix.
 * HOW: Two numbers to a word: the whole parts in the first eight words, the
 *   fractions in the last eight.
 * Entry: the turn and place, the matrix to fill. Exit: the matrix.
 */
void MatrixFromXform(Xform *from, s32 *out) {
    out[0] = ((from->m[0][0] << 4) & 0xFFFF0000) | ((from->m[0][1] >> 12) & 0xFFFF);
    out[1] = (from->m[0][2] << 4) & 0xFFFF0000;
    out[2] = ((from->m[1][0] << 4) & 0xFFFF0000) | ((from->m[1][1] >> 12) & 0xFFFF);
    out[3] = (from->m[1][2] << 4) & 0xFFFF0000;
    out[4] = ((from->m[2][0] << 4) & 0xFFFF0000) | ((from->m[2][1] >> 12) & 0xFFFF);
    out[5] = (from->m[2][2] << 4) & 0xFFFF0000;
    out[6] = ((from->y >> 16) & 0xFFFF) | (from->x & 0xFFFF0000);
    out[7] = (from->z & 0xFFFF0000) | 1;
    out[8] = ((from->m[0][0] << 20) & 0xFFFF0000) | ((from->m[0][1] << 4) & 0xFFFF);
    out[9] = (from->m[0][2] << 20) & 0xFFFF0000;
    out[10] = ((from->m[1][0] << 20) & 0xFFFF0000) | ((from->m[1][1] << 4) & 0xFFFF);
    out[11] = (from->m[1][2] << 20) & 0xFFFF0000;
    out[12] = ((from->m[2][0] << 20) & 0xFFFF0000) | ((from->m[2][1] << 4) & 0xFFFF);
    out[13] = (from->m[2][2] << 20) & 0xFFFF0000;
    out[14] = (from->y & 0xFFFF) | ((from->x << 16) & 0xFFFF0000);
    out[15] = (from->z << 16) & 0xFFFF0000;
}

/*
 * @routine 8004885C MatrixMake
 * WHAT IT DOES: Makes a turn and a place into a matrix on the heap, the way
 *   nearly all that is drawn gets its own.
 * HOW: Takes room for it, then as MatrixFromXform.
 * Entry: the turn and place. Exit: the matrix, or NULL when the heap is full.
 */
Mtx *MatrixMake(Xform *from) {
    s32 *out;

    out = MatrixHeapAlloc(sizeof(Mtx));
    if (out == NULL) {
        return NULL;
    }
    out[0] = ((from->m[0][0] << 4) & 0xFFFF0000) | ((from->m[0][1] >> 12) & 0xFFFF);
    out[1] = (from->m[0][2] << 4) & 0xFFFF0000;
    out[2] = ((from->m[1][0] << 4) & 0xFFFF0000) | ((from->m[1][1] >> 12) & 0xFFFF);
    out[3] = (from->m[1][2] << 4) & 0xFFFF0000;
    out[4] = ((from->m[2][0] << 4) & 0xFFFF0000) | ((from->m[2][1] >> 12) & 0xFFFF);
    out[5] = (from->m[2][2] << 4) & 0xFFFF0000;
    out[6] = ((from->y >> 16) & 0xFFFF) | (from->x & 0xFFFF0000);
    out[7] = (from->z & 0xFFFF0000) | 1;
    out[8] = ((from->m[0][0] << 20) & 0xFFFF0000) | ((from->m[0][1] << 4) & 0xFFFF);
    out[9] = (from->m[0][2] << 20) & 0xFFFF0000;
    out[10] = ((from->m[1][0] << 20) & 0xFFFF0000) | ((from->m[1][1] << 4) & 0xFFFF);
    out[11] = (from->m[1][2] << 20) & 0xFFFF0000;
    out[12] = ((from->m[2][0] << 20) & 0xFFFF0000) | ((from->m[2][1] << 4) & 0xFFFF);
    out[13] = (from->m[2][2] << 20) & 0xFFFF0000;
    out[14] = (from->y & 0xFFFF) | ((from->x << 16) & 0xFFFF0000);
    out[15] = (from->z << 16) & 0xFFFF0000;
    return (Mtx *)out;
}

/*
 * @routine 80048A38 MatrixMakeTurn
 * WHAT IT DOES: Makes only the turn into a matrix on the heap. Nothing is known
 *   to reach it.
 * HOW: As MatrixMake, with no place.
 * Entry: the turn. Exit: the matrix, or NULL.
 */
Mtx *MatrixMakeTurn(Xform *from) {
    s32 *out;

    out = MatrixHeapAlloc(sizeof(Mtx));
    if (out == NULL) {
        return NULL;
    }
    out[0] = ((from->m[0][0] << 4) & 0xFFFF0000) | ((from->m[0][1] >> 12) & 0xFFFF);
    out[1] = (from->m[0][2] << 4) & 0xFFFF0000;
    out[2] = ((from->m[1][0] << 4) & 0xFFFF0000) | ((from->m[1][1] >> 12) & 0xFFFF);
    out[3] = (from->m[1][2] << 4) & 0xFFFF0000;
    out[4] = ((from->m[2][0] << 4) & 0xFFFF0000) | ((from->m[2][1] >> 12) & 0xFFFF);
    out[5] = (from->m[2][2] << 4) & 0xFFFF0000;
    out[6] = 0;
    out[7] = 1;
    out[8] = ((from->m[0][0] << 20) & 0xFFFF0000) | ((from->m[0][1] << 4) & 0xFFFF);
    out[9] = (from->m[0][2] << 20) & 0xFFFF0000;
    out[10] = ((from->m[1][0] << 20) & 0xFFFF0000) | ((from->m[1][1] << 4) & 0xFFFF);
    out[11] = (from->m[1][2] << 20) & 0xFFFF0000;
    out[12] = ((from->m[2][0] << 20) & 0xFFFF0000) | ((from->m[2][1] << 4) & 0xFFFF);
    out[13] = (from->m[2][2] << 20) & 0xFFFF0000;
    out[14] = 0;
    out[15] = 0;
    return (Mtx *)out;
}

/*
 * @routine 80048BBC MatrixMakePlace
 * WHAT IT DOES: Makes only the place into a matrix on the heap. Nothing is known
 *   to reach it.
 * HOW: As MatrixMake, with no turn.
 * Entry: the place. Exit: the matrix, or NULL.
 */
Mtx *MatrixMakePlace(Xform *from) {
    s32 *out;

    out = MatrixHeapAlloc(sizeof(Mtx));
    if (out == NULL) {
        return NULL;
    }
    out[0] = 0x10000;
    out[1] = 0;
    out[2] = 1;
    out[3] = 0;
    out[4] = 0;
    out[5] = 0x10000;
    out[6] = ((from->y >> 16) & 0xFFFF) | (from->x & 0xFFFF0000);
    out[7] = (from->z & 0xFFFF0000) | 1;
    out[8] = 0;
    out[9] = 0;
    out[10] = 0;
    out[11] = 0;
    out[12] = 0;
    out[13] = 0;
    out[14] = (from->y & 0xFFFF) | ((from->x << 16) & 0xFFFF0000);
    out[15] = (from->z << 16) & 0xFFFF0000;
    return (Mtx *)out;
}

/*
 * @routine 80048C90 MatrixSetPlace
 * WHAT IT DOES: Puts a place into a finished matrix and leaves its turn alone.
 * HOW: Writes the four words that hold it.
 * Entry: the matrix, the place. Exit: the matrix.
 */
void MatrixSetPlace(s32 *out, Vec3i *at) {
    out[6] = (at->x & 0xFFFF0000) | ((at->y >> 16) & 0xFFFF);
    out[7] = (at->z & 0xFFFF0000) | 1;
    out[14] = ((at->x << 16) & 0xFFFF0000) | (at->y & 0xFFFF);
    out[15] = (at->z << 16) & 0xFFFF0000;
}

/*
 * @routine 80048CF8 MatrixSetPlaceFromXform
 * WHAT IT DOES: Puts the place of a turn and place into a finished matrix.
 *   Nothing is known to reach it.
 * HOW: Writes the four words that hold it.
 * Entry: the turn and place, the matrix. Exit: the matrix.
 */
void MatrixSetPlaceFromXform(Xform *from, s32 *out) {
    out[6] = ((from->y >> 16) & 0xFFFF) | (from->x & 0xFFFF0000);
    out[7] = (from->z & 0xFFFF0000) | 1;
    out[14] = (from->y & 0xFFFF) | ((from->x << 16) & 0xFFFF0000);
    out[15] = (from->z << 16) & 0xFFFF0000;
}

/*
 * @routine 80048D60 XformQuarter
 * WHAT IT DOES: Makes a turn a quarter as big, so what it turns is drawn small.
 * HOW: Divides its nine numbers by four.
 * Entry: the turn and place. Exit: the turn.
 */
void XformQuarter(Xform *at) {
    at->m[0][0] /= 4;
    at->m[0][1] /= 4;
    at->m[0][2] /= 4;
    at->m[1][0] /= 4;
    at->m[1][1] /= 4;
    at->m[1][2] /= 4;
    at->m[2][0] /= 4;
    at->m[2][1] /= 4;
    at->m[2][2] /= 4;
}

/*
 * @routine 80048E3C MatrixEmptyThree
 * WHAT IT DOES: Nothing. Nothing is known to reach it.
 * HOW: Returns.
 * Entry: three numbers, not looked at. Exit: nothing.
 */
void MatrixEmptyThree(s16 x, s16 y, s16 z) {
}

/*
 * @routine 80048E4C MatrixEmptyFour
 * WHAT IT DOES: Nothing. Nothing is known to reach it.
 * HOW: Returns.
 * Entry: four numbers, not looked at. Exit: nothing.
 */
void MatrixEmptyFour(s16 x, s16 y, s16 z, s16 w) {
}
