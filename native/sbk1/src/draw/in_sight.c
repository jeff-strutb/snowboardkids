/* Whether a point of the course is near enough to a view to matter. */
#include <math.h>
#include "sbk.h"

#define VIEWS 4
#define NEAR 0x6000000          /* a thing nearer than this keeps moving */
#define DRAWN 0xBA00000         /* and nearer than this is drawn */
#define DRAWN_UNITS 2976        /* the same in the course's units */
#define FARTHEST 2800.0f        /* where a view's scene ends */
#define HALF_UP 0.7002f         /* how far up a view sees at a distance of 1: 70 degrees from top to bottom */
#define MOST_UNITS 16000.0f     /* (a course is smaller, and it still fits in 32 bits) */
#define ALWAYS_NEAR 2           /* the value of menu_mode that skips the test */

extern u8 menu_mode;
extern u8 view_number;           /* the view being drawn */

/*
 * @routine 80048E60 ViewAnyNear
 * WHAT IT DOES: Tells whether a point is near any of the views, for things that
 *   rest while nobody is about.
 * HOW: Compares x and z with each view in use, a square of 0x6000000 each way.
 * Entry: the point. Exit: 1 near, 0 not.
 */
s32 ViewAnyNear(Vec3i *at) {
    s32 i;
    s32 dx;
    s32 dz;

    if (menu_mode == ALWAYS_NEAR) {
        return 1;
    }
    for (i = 0; i < 4; i++) {
        if (views[i].active != 0) {
            dx = cameras[i].eye.x - at->x;
            dz = cameras[i].eye.z - at->z;
            if (dx < NEAR && dx > -NEAR && dz < NEAR && dz > -NEAR) {
                return 1;
            }
        }
    }
    return 0;
}

/*
 * @routine 80049000 ViewDrawsPoint
 * WHAT IT DOES: Tells whether a point is near enough to the view being drawn to
 *   be drawn in it.
 * HOW: Compares x and z with the eye, a square of 0xBA00000 each way. The view
 *   keeps the eye with its signs turned. In a window that shows more than the
 *   console did the square reaches as far as the view's farthest corner. Only
 *   what draws asks this, so the game goes on the same in every window. It asks for
 *   each thing in turn, so what follows is marked as that thing's (gxMarkPart).
 * Entry: the point. Exit: 1 near, 0 not.
 */
s32 ViewDrawsPoint(Vec3i *at) {
    s32 dx;
    s32 dz;
    f32 across;
    f32 up;
    f32 units;
    s32 far;

    if (gx_fills) {
        MachineViewOpens(&across, &up);
        across *= HALF_UP * views[view_number].viewport.vp.vscale[0] / views[view_number].viewport.vp.vscale[1];
        up *= HALF_UP;
        units = FARTHEST * sqrtf(1.0f + across * across + up * up);
        if (units > MOST_UNITS) {
            units = MOST_UNITS;
        }
        far = units > DRAWN_UNITS ? (s32)units << 16 : DRAWN;
        dx = -cameras[view_number].look.x - at->x;
        dz = -cameras[view_number].look.z - at->z;
        if (dx < far && dx > -far && dz < far && dz > -far) {
            gxMarkPart(gfx_next++, 0, at);
            return 1;
        }
        return 0;
    }
    dx = -cameras[view_number].look.x - at->x;
    dz = -cameras[view_number].look.z - at->z;
    if (dx < DRAWN && dx > -DRAWN && dz < DRAWN && dz > -DRAWN) {
        return 1;
    }
    return 0;
}
