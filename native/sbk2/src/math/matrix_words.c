/* Transforms as the drawer wants them: matrices of 16.16. */
#include "sbk2.h"

/*
 * WHAT IT DOES: Makes a transform into a matrix.
 * Entry: the transform, the matrix, how many places the turn goes up (3 for its own
 *   size). Exit: the matrix is set.
 */
static void MatrixMake(const Xform *from, Mtx *to, s32 up) {
    s32 i;
    s32 j;

    for (i = 0; i < 3; i++) {
        for (j = 0; j < 3; j++) {
            to->m[i][j] = from->m[i][j] << up;
        }
        to->m[i][3] = 0;
    }
    to->m[3][0] = from->t.x;
    to->m[3][1] = from->t.y;
    to->m[3][2] = from->t.z;
    to->m[3][3] = MTX_ONE;
}

/*
 * @routine 8006BFB8 MatrixFromXform
 * WHAT IT DOES: Makes a transform into a matrix for the drawer.
 * HOW: The turn goes from 3.13 to 16.16 by three places; the move is 16.16 already.
 * Entry: the transform, the matrix. Exit: the matrix is set.
 */
void MatrixFromXform(const Xform *from, Mtx *to) {
    MatrixMake(from, to, 3);
}

/*
 * @routine 8006C130 MatrixFromXformSmall
 * WHAT IT DOES: Makes a transform into a matrix that also makes things four times smaller.
 * HOW: As MatrixFromXform, with the turn moved up two places less.
 * Entry: the transform, the matrix. Exit: the matrix is set.
 */
void MatrixFromXformSmall(const Xform *from, Mtx *to) {
    MatrixMake(from, to, 1);
}

/*
 * @routine 8006C2A8 MatrixFromXformSmallest
 * WHAT IT DOES: Makes a transform into a matrix that also makes things eight times smaller. Nothing is known to reach it.
 * HOW: As MatrixFromXform, with the turn taken as it is.
 * Entry: the transform, the matrix. Exit: the matrix is set.
 */
void MatrixFromXformSmallest(const Xform *from, Mtx *to) {
    MatrixMake(from, to, 0);
}
