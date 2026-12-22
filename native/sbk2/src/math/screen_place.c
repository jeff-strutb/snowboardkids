/* Where a place in the world stands on the screen. */
#include "sbk2.h"

#define ONE 8192.0f            /* 1 in the camera's matrix */
#define HALF_VIEW 0.43633232f  /* 25 degrees: half of what the camera sees */

/*
 * WHAT IT DOES: Cuts a number to a whole one.
 * HOW: What has no whole number of 32 bits, as a place at the camera's own depth, gives
 *   the largest, as on the console.
 */
static s32 Whole(f32 number) {
    return number > -2147483648.0f && number < 2147483648.0f ? (s32)number : 0x7FFFFFFF;
}

/*
 * @routine 80035FE0 ScreenPlaceFind
 * WHAT IT DOES: Finds the dot of the screen where a place in the world is seen.
 * HOW: Turns the place into the camera's directions, then divides by its distance times the tangent of
 *      half the view. The tangent is worked out as a sine and a cosine. Both ways use the same 25
 *      degrees, across for 160 dots and down for 120. A window of another shape shows more around
 *      them, but no dot moves.
 * Entry: where to put the column and the row, the place. Exit: both are written.
 */
void ScreenPlaceFind(s32 *column, s32 *row, const Vec3i *place) {
    const View *scene;     /* the scene's memory begins with its view */
    f32 xx, xy, xz;
    f32 yx, yy, yz;
    f32 zx, zy, zz;
    f32 dx, dy, dz;
    s32 x, y, z;
    f32 depth;
    f32 half;
    f32 ratio;
    s32 across;
    s32 up;
    s32 away;
    f32 screen_x;
    f32 screen_y;

    scene = SceneMemory();
    x = place->x;
    y = place->y;
    z = place->z;
    x -= scene->camera.t.x;
    y -= scene->camera.t.y;
    z -= scene->camera.t.z;
    dx = x;
    dy = y;
    dz = z;
    xx = scene->camera.m[0][0] / ONE;
    xy = scene->camera.m[0][1] / ONE;
    xz = scene->camera.m[0][2] / ONE;
    yx = scene->camera.m[1][0] / ONE;
    yy = scene->camera.m[1][1] / ONE;
    yz = scene->camera.m[1][2] / ONE;
    zx = scene->camera.m[2][0] / ONE;
    zy = scene->camera.m[2][1] / ONE;
    zz = scene->camera.m[2][2] / ONE;
    across = Whole(dx * xx + dy * xy + dz * xz);
    up = Whole(dx * yx + dy * yy + dz * yz);
    away = Whole(dx * zx + dy * zy + dz * zz);
    depth = away;
    half = depth * SineOf(HALF_VIEW);
    half = half / CosineOf(HALF_VIEW);
    ratio = (f32)-up / half;
    screen_y = ratio * 120.0f;
    ratio = (f32)across / half;
    screen_x = ratio * 160.0f;
    *row = -Whole(screen_y) + 120;
    *column = -Whole(screen_x) + 160;
}
