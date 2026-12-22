/* A camera that goes round a point: from two angles, a distance and the point
 * it makes the view's place and turn. */
#include "sbk.h"

extern Vec3i orbit_view_shift; /* how far the camera stands off the axis; z is not used */

/*
 * @routine 8003DDD0 OrbitViewPlace
 * WHAT IT DOES: Sets the view on its circle round the point looked at.
 * HOW: The turn is the two angles taken backwards. The distance, straight back,
 *   is turned by the angles, and the point is taken from it.
 * Entry: nothing; the view is view_now. Exit: the view's look.
 */
void OrbitViewPlace(void) {
    Vec3i back;
    Vec3i place;
    Xform turn;

    TurnYX(&view_now->look, -view_now->pitch, -view_now->yaw);
    back.x = 0;
    back.y = 0;
    back.z = -view_now->nearer;
    TurnXY(&turn, view_now->pitch, view_now->yaw);
    TurnPoint(&turn, &back, &place);
    view_now->look.x = place.x - view_now->eye.x;
    view_now->look.y = place.y - view_now->eye.y;
    view_now->look.z = place.z - view_now->eye.z;
}

/*
 * @routine 8003DEA8 OrbitViewRun
 * WHAT IT DOES: The view's routine for each tick: goes round the point.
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
 * Entry: nothing; the view is view_now. Exit: the view's look.
 */
void OrbitViewPlaceShifted(void) {
    Vec3i back;
    Vec3i place;
    Xform turn;

    TurnYX(&view_now->look, -view_now->pitch, -view_now->yaw);
    back.x = orbit_view_shift.x;
    back.y = orbit_view_shift.y;
    back.z = -view_now->nearer;
    TurnXY(&turn, view_now->pitch, view_now->yaw);
    TurnPoint(&turn, &back, &place);
    view_now->look.x = place.x - view_now->eye.x;
    view_now->look.y = place.y - view_now->eye.y;
    view_now->look.z = place.z - view_now->eye.z;
}

/*
 * @routine 8003DFB0 OrbitViewRunShifted
 * WHAT IT DOES: The ending view's routine for each tick.
 * HOW: Hands on to OrbitViewPlaceShifted.
 * Entry: nothing. Exit: nothing.
 */
void OrbitViewRunShifted(void) {
    OrbitViewPlaceShifted();
}
