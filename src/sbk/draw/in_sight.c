/* Whether a point of the course is near enough to a view to matter. */
#include "sbk.h"

#define VIEWS 4
#define NEAR 0x6000000          /* a thing nearer than this keeps moving */
#define DRAWN 0xBA00000         /* and nearer than this is drawn */
#define ALWAYS_NEAR 2           /* the value of menu_mode that skips the test */

typedef struct View {
    u8 pad00[0x18];
    s32 x;                      /* 0x18 */
    s32 y;
    s32 z;
    u8 pad24[0x20];
    s32 back_x;                 /* 0x44, the eye's place, all signs turned */
    s32 back_y;
    s32 back_z;
    u8 pad50[0x60];
} View; /* 0xB0 */

typedef struct ViewState {
    s8 active;
    u8 pad01[0xAF];
} ViewState; /* 0xB0 */

extern u8 menu_mode;
extern View cameras[VIEWS];
extern ViewState views[VIEWS];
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
            dx = cameras[i].x - at->x;
            dz = cameras[i].z - at->z;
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
 *   keeps the eye with its signs turned.
 * Entry: the point. Exit: 1 near, 0 not.
 */
s32 ViewDrawsPoint(Vec3i *at) {
    s32 dx;
    s32 dz;

    dx = -cameras[view_number].back_x - at->x;
    dz = -cameras[view_number].back_z - at->z;
    if (dx < DRAWN && dx > -DRAWN && dz < DRAWN && dz > -DRAWN) {
        return 1;
    }
    return 0;
}
