/* The matrices the display list points at: a heap for each of the two frames in
 * turn, and the makers of a matrix in it from a turn and a place. A matrix is in
 * 16.16, a turn in 4.12. */
#include "sbk.h"

#define HEAP_SIZE 0x80000

static _Alignas(16) u8 heaps[2][HEAP_SIZE];
static u8 *heap = heaps[0];
static u32 heap_used;

/*
 * WHAT IT DOES: Empties a frame's heap and takes from it from now on.
 * Entry: which frame, 0 or 1. Exit: nothing.
 */
void MatrixHeapBegin(s32 frame) {
    heap = heaps[frame & 1];
    heap_used = 0;
}

/*
 * WHAT IT DOES: Takes room from the frame's heap, for what its display list points
 *   at: matrices, vertices, palettes.
 * Entry: the bytes wanted. Exit: the room, or NULL when it is full.
 */
void *MatrixHeapAlloc(u32 size) {
    u8 *start;

    size = (size + 15) & ~15u;
    if (size > HEAP_SIZE - heap_used) {
        return NULL;
    }
    start = heap + heap_used;
    heap_used += size;
    return start;
}

/*
 * WHAT IT DOES: Copies a matrix into the frame's heap.
 * Entry: the matrix. Exit: the copy, or NULL.
 */
Mtx *MatrixCopy(const Mtx *from) {
    Mtx *out;

    out = MatrixHeapAlloc(sizeof(Mtx));
    if (out != NULL) {
        *out = *from;
    }
    return out;
}

/*
 * WHAT IT DOES: Sets a matrix's place, and leaves its turn.
 * Entry: the matrix; the place. Exit: nothing.
 */
void MatrixSetPlace(Mtx *out, const Vec3i *at) {
    out->m[3][0] = at->x;
    out->m[3][1] = at->y;
    out->m[3][2] = at->z;
    out->m[3][3] = MTX_ONE;
}

/*
 * WHAT IT DOES: Sets a matrix's turn, and leaves its place.
 * HOW: 4.12 to 16.16.
 * Entry: the matrix; the turn. Exit: nothing.
 */
void MatrixSetTurn(Mtx *out, const Xform *from) {
    s32 i;
    s32 j;

    for (i = 0; i < 3; i++) {
        for (j = 0; j < 3; j++) out->m[i][j] = from->m[i][j] * 16;
        out->m[i][3] = 0;
    }
}

/*
 * WHAT IT DOES: The same as MatrixSetPlace, with the place of a turn and a place.
 */
void MatrixSetPlaceFromXform(const Xform *from, Mtx *out) {
    out->m[3][0] = from->x;
    out->m[3][1] = from->y;
    out->m[3][2] = from->z;
    out->m[3][3] = MTX_ONE;
}

/*
 * WHAT IT DOES: Makes a matrix of a turn and a place.
 * Entry: the turn and the place; where to. Exit: nothing.
 */
void MatrixFromXform(const Xform *from, Mtx *out) {
    MatrixSetTurn(out, from);
    MatrixSetPlaceFromXform(from, out);
}

/*
 * WHAT IT DOES: MatrixFromXform into the frame's heap.
 * Exit: the matrix, or NULL when the heap is full.
 */
Mtx *MatrixMake(const Xform *from) {
    Mtx *out;

    out = MatrixHeapAlloc(sizeof(Mtx));
    if (out != NULL) {
        MatrixFromXform(from, out);
    }
    return out;
}

/*
 * WHAT IT DOES: The same with the turn alone, at no place.
 */
Mtx *MatrixMakeTurn(const Xform *from) {
    Mtx *out;

    out = MatrixHeapAlloc(sizeof(Mtx));
    if (out != NULL) {
        *out = mtx_identity;
        MatrixSetTurn(out, from);
    }
    return out;
}

/*
 * WHAT IT DOES: The same with the place alone, not turned.
 */
Mtx *MatrixMakePlace(const Xform *from) {
    Mtx *out;

    out = MatrixHeapAlloc(sizeof(Mtx));
    if (out != NULL) {
        *out = mtx_identity;
        MatrixSetPlaceFromXform(from, out);
    }
    return out;
}

/*
 * WHAT IT DOES: Makes a turn a quarter as large.
 */
void XformQuarter(Xform *at) {
    s32 i;
    s32 j;

    for (i = 0; i < 3; i++) {
        for (j = 0; j < 3; j++) at->m[i][j] /= 4;
    }
}
