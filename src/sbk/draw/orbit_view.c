/* A camera that goes round a point: from two angles, a distance and the point
 * it makes the view's place and turn. */
#include "sbk.h"

typedef struct View {
    s16 pad00;
    u16 pad02;
    s16 pitch; /* 0x04 */
    s16 yaw;
    s16 pad08;
    s32 pad0C;
    s32 pad10;
    s32 pad14;
    s32 x; /* 0x18: the point looked at */
    s32 y;
    s32 z;
    s32 nearer; /* 0x24 */
    s32 pad28;
    void (*update)(void); /* 0x2C */
    Xform form;           /* 0x30 */
} View;

extern View *view_now; /* the view being worked on */
extern Vec3i orbit_view_shift; /* how far the camera stands off the axis; z is not used */

void TurnXY(Xform *form, s16 turn_x, s16 turn_y);
void TurnPoint(Xform *form, Vec3i *in, Vec3i *out);
void TurnYX(Xform *form, s16 turn_x, s16 turn_y);

/*
 * @routine 8003DDD0 OrbitViewPlace
 * WHAT IT DOES: Sets the view on its circle round the point looked at.
 * HOW: The turn is the two angles taken backwards. The distance, straight back,
 *   is turned by the angles, and the point is taken from it.
 * Entry: nothing; the view is view_now. Exit: the view's form.
 */
void OrbitViewPlace(void) {
    Vec3i back;
    Vec3i place;
    Xform turn;

    TurnYX(&view_now->form, -view_now->pitch, -view_now->yaw);
    back.x = 0;
    back.y = 0;
    back.z = -view_now->nearer;
    TurnXY(&turn, view_now->pitch, view_now->yaw);
    TurnPoint(&turn, &back, &place);
    view_now->form.x = place.x - view_now->x;
    view_now->form.y = place.y - view_now->y;
    view_now->form.z = place.z - view_now->z;
}

/*
 * @routine 8003DEA8 OrbitViewRun
 * WHAT IT DOES: The view's routine for each frame: goes round the point.
 * HOW: Hands on to OrbitViewPlace.
 * Entry: nothing. Exit: nothing.
 */
void OrbitViewRun(void) {
    OrbitViewPlace();
}

/*
 * @routine 8003DEC8 OrbitViewPlaceShifted
 * WHAT IT DOES: Sets the view on its circle, shifted sideways and up.
 * HOW: As OrbitViewPlace, but the camera stands off the axis by the first two
 *   of orbit_view_shift.
 * Entry: nothing; the view is view_now. Exit: the view's form.
 */
void OrbitViewPlaceShifted(void) {
    Vec3i back;
    Vec3i place;
    Xform turn;

    TurnYX(&view_now->form, -view_now->pitch, -view_now->yaw);
    back.x = orbit_view_shift.x;
    back.y = orbit_view_shift.y;
    back.z = -view_now->nearer;
    TurnXY(&turn, view_now->pitch, view_now->yaw);
    TurnPoint(&turn, &back, &place);
    view_now->form.x = place.x - view_now->x;
    view_now->form.y = place.y - view_now->y;
    view_now->form.z = place.z - view_now->z;
}

/*
 * @routine 8003DFB0 OrbitViewRunShifted
 * WHAT IT DOES: The ending view's routine for each frame.
 * HOW: Hands on to OrbitViewPlaceShifted.
 * Entry: nothing. Exit: nothing.
 */
void OrbitViewRunShifted(void) {
    OrbitViewPlaceShifted();
}
