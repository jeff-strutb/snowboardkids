/* Turns that make something look at a place. */
#include "sbk2.h"

#define ONE 0x2000               /* 1.0 */
#define TOO_FAR 0x10000000

extern Xform identity_matrix;         /* no turn, no move */

void TurnJoin(Xform *a, Xform *b, Xform *out);
s32 SquareRootLong(u64 number);

/*
 * @routine 8006C654 XformLookAt
 * WHAT IT DOES: Places a camera at one point so that it looks at another.
 * HOW: The sines and cosines of slope and heading are the line's sides over its length, so no angle is needed; the turn is
 *   the one about x, then y. A line without length, or one straight up, leaves what cannot be told unturned.
 * Entry: where it stands, what it looks at, out. Exit: out is set.
 */
void XformLookAt(Vec3i *from, Vec3i *to, Xform *out) {
    Vec3i d;
    s32 flat;
    s32 length;
    s32 sin_x;
    s32 cos_x;
    s32 sin_y;
    s32 cos_y;

    d.x = to->x - from->x;
    d.y = to->y - from->y;
    d.z = to->z - from->z;
    flat = SquareRootLong((s64)d.x * d.x + (s64)d.z * d.z);
    sin_x = 0;
    cos_x = ONE;
    sin_y = 0;
    cos_y = ONE;
    length = SquareRootLong((s64)d.y * d.y + (s64)flat * flat);
    if (length != 0) {
        sin_x = (s64)d.y * ONE / length;
        cos_x = (s64)flat * ONE / length;
    }
    if (flat != 0) {
        sin_y = -(s64)d.x * ONE / flat;
        cos_y = -(s64)d.z * ONE / flat;
    }
    out->m[0][0] = cos_y;
    out->m[0][1] = 0;
    out->m[0][2] = -sin_y;
    out->m[1][0] = sin_x * sin_y / ONE;
    out->m[1][1] = cos_x;
    out->m[1][2] = sin_x * cos_y / ONE;
    out->m[2][0] = cos_x * sin_y / ONE;
    out->m[2][1] = -sin_x;
    out->m[2][2] = cos_x * cos_y / ONE;
    out->t = *from;
}

/*
 * @routine 8006C8FC MirrorDirections
 * WHAT IT DOES: Finds what a shiny model mirrors: which way it lies from the eye, and which way is up there.
 * HOW: Turns the line from the model to the eye into the eye's own directions and makes a turn along it from its sides over
 *   its length, as XformLookAt does. The two rows that come out, 0x2000 long, are what guLookAtReflect takes. Too far
 *   away it is straight ahead.
 * Entry: the eye, the model, where the six numbers go. Exit: they are set.
 */
void MirrorDirections(Xform *eye, Xform *model, f32 *at_x, f32 *at_y, f32 *at_z, f32 *up_x, f32 *up_y, f32 *up_z) {
    Xform slope;
    Xform heading;
    Xform both;
    Vec3i d;
    Vec3i line;
    u32 flat;
    u32 length;
    Xform *turn;

    d.x = eye->t.x - model->t.x;
    d.y = eye->t.y - model->t.y;
    d.z = eye->t.z - model->t.z;
    if (d.x < -TOO_FAR || d.x > TOO_FAR || d.y < -TOO_FAR || d.y > TOO_FAR || d.z < -TOO_FAR || d.z > TOO_FAR) {
        *up_x = 0.0f;
        *up_y = 256.0f;
        *up_z = 0.0f;
        *at_x = 0.0f;
        *at_y = 0.0f;
        *at_z = -256.0f;
    } else {
        line.x = (s64)eye->m[0][0] * d.x / ONE + (s64)eye->m[0][1] * d.y / ONE + (s64)eye->m[0][2] * d.z / ONE;
        line.y = (s64)eye->m[1][0] * d.x / ONE + (s64)eye->m[1][1] * d.y / ONE + (s64)eye->m[1][2] * d.z / ONE;
        line.z = (s64)eye->m[2][0] * d.x / ONE + (s64)eye->m[2][1] * d.y / ONE + (s64)eye->m[2][2] * d.z / ONE;
        flat = SquareRootLong((s64)line.x * line.x + (s64)line.z * line.z);
        length = SquareRootLong((s64)flat * flat + (s64)line.y * line.y);
        turn = &slope;
        *turn = identity_matrix;
        if (length != 0) {
            slope.m[2][1] = (s64)line.y * ONE / length;
            slope.m[1][2] = -slope.m[2][1];
            slope.m[1][1] = slope.m[2][2] = (s64)flat * ONE / length;
        }
        heading = identity_matrix;
        if (flat != 0) {
            heading.m[2][0] = (s64)line.x * ONE / flat;
            heading.m[0][2] = -heading.m[2][0];
            heading.m[0][0] = heading.m[2][2] = (s64)line.z * ONE / flat;
        }
        TurnJoin(turn, &heading, &both);
        TurnJoin(eye, &both, turn);
        *at_x = slope.m[2][0];
        *at_y = slope.m[2][1];
        *at_z = slope.m[2][2];
        *up_x = slope.m[1][0];
        *up_y = slope.m[1][1];
        *up_z = slope.m[1][2];
    }
}
