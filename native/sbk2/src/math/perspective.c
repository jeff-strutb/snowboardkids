/* The lens a view is seen through, and the directions of what mirrors. */
#include <math.h>
#include "sbk2.h"

extern f64 D_8009EBC0;
#define radians_in_degree D_8009EBC0

/*
 * @library 80075C80 guPerspective
 * WHAT IT DOES: Makes the matrix of a lens.
 * HOW: As the console's library: in 32-bit floats, one step after the other in its
 *   order, then cut to 16.16. What the window shows beside the console's screen widens
 *   it: the same place still comes to the same dot, for the viewport is widened alike.
 * Entry: the matrix to set; the height of what is seen, in degrees; its width over
 *   its height; the nearest and the farthest that is seen; how many times as wide and
 *   as high the view is. Exit: nothing.
 */
void PerspectiveMake(Mtx *out, f32 height, f32 aspect, f32 nearest, f32 farthest, f32 wide, f32 tall) {
    f32 half;
    f32 slope;

    height = (f32)(height * radians_in_degree);
    half = height / 2.0f;
    slope = CosineOf(half) / SineOf(half);
    memset(out, 0, sizeof(*out));
    out->m[0][0] = (s32)(slope / aspect / wide * 65536.0f);
    out->m[1][1] = (s32)(slope / tall * 65536.0f);
    out->m[2][2] = (s32)((nearest + farthest) / (nearest - farthest) * 65536.0f);
    out->m[2][3] = -MTX_ONE;
    out->m[3][2] = (s32)(2.0f * nearest * farthest / (nearest - farthest) * 65536.0f);
}

/*
 * WHAT IT DOES: Makes a line as long as asked, 1 or -1.
 */
static void LineSetLength(f32 line[3], f64 length) {
    f32 by;

    by = (f32)(length / sqrtf(line[0] * line[0] + line[1] * line[1] + line[2] * line[2]));
    line[0] *= by;
    line[1] *= by;
    line[2] *= by;
}

/*
 * WHAT IT DOES: The line that stands on two others.
 */
static void LineAcross(const f32 a[3], const f32 b[3], f32 out[3]) {
    out[0] = a[1] * b[2] - a[2] * b[1];
    out[1] = a[2] * b[0] - a[0] * b[2];
    out[2] = a[0] * b[1] - a[1] * b[0];
}

/*
 * WHAT IT DOES: Writes a line of length 1 as a light's direction.
 */
static void DirectionSet(Light *to, const f32 line[3]) {
    s32 i;
    f32 part;

    memset(to, 0, sizeof(*to));
    for (i = 0; i < 3; i++) {
        part = line[i] * 128.0f;
        to->direction[i] = part < 127.0f ? (s32)part : 127;
    }
}

/*
 * @library 800757D8 guLookAtReflect
 * WHAT IT DOES: Makes the two directions a mirroring surface needs of where one looks.
 * HOW: From an eye at 0: what is right of it, and what is up.
 * Entry: the two directions to set, the place looked at, which way is up. Exit: they are set.
 */
void LookAtMake(LookAt *look, f32 at_x, f32 at_y, f32 at_z, f32 up_x, f32 up_y, f32 up_z) {
    f32 back[3] = { at_x, at_y, at_z };
    f32 up[3] = { up_x, up_y, up_z };
    f32 right[3];

    LineSetLength(back, -1.0);
    LineAcross(up, back, right);
    LineSetLength(right, 1.0);
    LineAcross(back, right, up);
    LineSetLength(up, 1.0);
    DirectionSet(&look->x, right);
    DirectionSet(&look->y, up);
    look->y.colour[1] = 0x80;
    look->y.colour_copy[1] = 0x80;
}
