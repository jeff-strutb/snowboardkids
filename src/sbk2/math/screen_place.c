/* Where a place in the world stands on the screen. */
#include "sbk2.h"

#define ONE 8192.0f            /* 1 in the camera's matrix */
#define HALF_VIEW 0.43633232f  /* 25 degrees: half of what the camera sees */

typedef struct {
    /* 0x000 */ u8 pad000[0x120];
    /* 0x120 */ Xform camera;
} CameraScene;

f32 sinf(f32 angle);
f32 cosf(f32 angle);

/*
 * @routine 80035FE0 ScreenPlaceFind
 * WHAT IT DOES: Finds the dot of the screen where a place in the world is seen.
 * HOW: Turns the place into the camera's directions, then divides by its distance times the tangent of
 *      half the view. The tangent is worked out as a sine and a cosine. Both ways use the same 25
 *      degrees, across for 160 dots and down for 120.
 * Entry: where to put the column and the row, the place. Exit: both are written.
 */
void ScreenPlaceFind(s32 *column, s32 *row, Vec3i *place) {
    CameraScene *scene;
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
    across = dx * xx + dy * xy + dz * xz;
    up = dx * yx + dy * yy + dz * yz;
    away = dx * zx + dy * zy + dz * zz;
    depth = away;
    half = depth * sinf(HALF_VIEW);
    half = half / cosf(HALF_VIEW);
    ratio = (f32)-up / half;
    screen_y = ratio * 120.0f;
    ratio = (f32)across / half;
    screen_x = ratio * 160.0f;
    *row = -(s32)screen_y + 120;
    *column = -(s32)screen_x + 160;
}
