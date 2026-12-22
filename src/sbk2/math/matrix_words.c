/* Transforms as the graphics chip wants them: matrices of 16.16, the whole parts first and the fractions behind. */
#include "sbk2.h"

#define HIGH 0xFFFF0000
#define LOW 0xFFFF

/* two places of the turn, moved up so that they are 16.16: their whole parts, and their fractions */
#define WHOLES(a, b, up) ((((a) << (up)) & HIGH) + (((b) >> (16 - (up))) & LOW))
#define FRACTIONS(a, b, up) (((((a) << (up)) << 16) & HIGH) + (((b) << (up)) & LOW))
/* one place with a 0 behind it */
#define WHOLE(a, up) (((a) << (up)) & HIGH)
#define FRACTION(a, up) ((((a) << (up)) << 16) & HIGH)

#define MATRIX(from, to, up) \
    (to)->m[0] = WHOLES((from)->m[0][0], (from)->m[0][1], up); \
    (to)->m[1] = WHOLE((from)->m[0][2], up); \
    (to)->m[2] = WHOLES((from)->m[1][0], (from)->m[1][1], up); \
    (to)->m[3] = WHOLE((from)->m[1][2], up); \
    (to)->m[4] = WHOLES((from)->m[2][0], (from)->m[2][1], up); \
    (to)->m[5] = WHOLE((from)->m[2][2], up); \
    (to)->m[6] = ((from)->t.x & HIGH) + (((from)->t.y >> 16) & LOW); \
    (to)->m[7] = ((from)->t.z & HIGH) + 1; \
    (to)->m[8] = FRACTIONS((from)->m[0][0], (from)->m[0][1], up); \
    (to)->m[9] = FRACTION((from)->m[0][2], up); \
    (to)->m[10] = FRACTIONS((from)->m[1][0], (from)->m[1][1], up); \
    (to)->m[11] = FRACTION((from)->m[1][2], up); \
    (to)->m[12] = FRACTIONS((from)->m[2][0], (from)->m[2][1], up); \
    (to)->m[13] = FRACTION((from)->m[2][2], up); \
    (to)->m[14] = ((from)->t.x << 16) + ((from)->t.y & LOW); \
    (to)->m[15] = (from)->t.z << 16

/*
 * @routine 8006BFB8 MatrixFromXform
 * WHAT IT DOES: Makes a transform into a matrix for the graphics chip.
 * HOW: The turn goes from 3.13 to 16.16 by three places; the move is 16.16 already.
 * Entry: the transform, the matrix. Exit: the matrix is set.
 */
void MatrixFromXform(Xform *from, Mtx *to) {
    MATRIX(from, to, 3);
}

/*
 * @routine 8006C130 MatrixFromXformSmall
 * WHAT IT DOES: Makes a transform into a matrix that also makes things four times smaller.
 * HOW: As MatrixFromXform, with the turn moved up two places less.
 * Entry: the transform, the matrix. Exit: the matrix is set.
 */
void MatrixFromXformSmall(Xform *from, Mtx *to) {
    MATRIX(from, to, 1);
}

/*
 * @routine 8006C2A8 MatrixFromXformSmallest
 * WHAT IT DOES: Makes a transform into a matrix that also makes things eight times smaller. Nothing is known to reach it.
 * HOW: As MatrixFromXform, with the turn taken as it is.
 * Entry: the transform, the matrix. Exit: the matrix is set.
 */
void MatrixFromXformSmallest(Xform *from, Mtx *to) {
    MATRIX(from, to, 0);
}
