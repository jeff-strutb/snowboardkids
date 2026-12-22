/* The perspective a view is seen in. */
#include "sbk.h"

extern f64 D_800E1AF0;
#define radians_in_degree D_800E1AF0

/*
 * @library 800A3B30 guPerspective
 * WHAT IT DOES: Makes the matrix of a perspective.
 * HOW: As the console's library: in 32-bit floats, one step after the other in its
 *   order, then cut to 16.16.
 * Entry: the matrix to set; the height of what is seen, in degrees; its width over
 *   its height; the nearest and the farthest that is seen; what all of it is
 *   multiplied by. Exit: nothing.
 */
void PerspectiveMake(Mtx *out, f32 height, f32 aspect, f32 nearest, f32 farthest, f32 scale) {
    f32 m[4][4];
    f32 half;
    f32 slope;
    s32 i;
    s32 j;

    memset(m, 0, sizeof(m));
    height = (f32)(height * radians_in_degree);
    half = height / 2.0f;
    slope = CosineOf(half) / SineOf(half);
    m[0][0] = slope / aspect;
    m[1][1] = slope;
    m[2][2] = (nearest + farthest) / (nearest - farthest);
    m[2][3] = -1.0f;
    m[3][2] = 2.0f * nearest * farthest / (nearest - farthest);
    for (i = 0; i < 4; i++) {
        for (j = 0; j < 4; j++) {
            m[i][j] *= scale;
            out->m[i][j] = (s32)(m[i][j] * 65536.0f);
        }
    }
}
