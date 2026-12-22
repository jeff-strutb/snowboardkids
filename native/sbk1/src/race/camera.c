/* The four cameras: choosing a mode, running them, and working out what a
 * camera sees from where it is and what it looks at. */
#include "sbk.h"

extern s8 rider_count;                  /* how many ride */
extern u8 replay_on;                  /* the replay is running */
extern void (*camera_mode_starts[])(void);     /* what starts each mode */

/*
 * @routine 8006D520 CameraSetMode
 * WHAT IT DOES: Gives a camera a new mode, but not during a replay.
 * HOW: Sets the mode and the routine that starts it, run with the next frame.
 * Entry: the camera, the mode. Exit: nothing.
 */
void CameraSetMode(u16 view, u16 mode) {
    if (replay_on == 0) {
        cameras[view].mode = mode;
        cameras[view].update = camera_mode_starts[mode];
    }
}

/*
 * @routine 8006D580 CameraForceMode
 * WHAT IT DOES: Gives a camera a new mode, in a replay too.
 * HOW: Sets the mode and the routine that starts it.
 * Entry: the camera, the mode. Exit: nothing.
 */
void CameraForceMode(u16 view, u16 mode) {
    cameras[view].mode = mode;
    cameras[view].update = camera_mode_starts[mode];
}

/*
 * @routine 8006D5CC CameraResetAll
 * WHAT IT DOES: Clears the cameras: mode 0, one for each rider.
 * HOW: Clears the first and copies it over the other three. During a replay
 *   the mode is left as it is, since CameraSetMode does nothing then.
 * Entry: nothing. Exit: nothing.
 */
void CameraResetAll(void) {
    CameraSetMode(0, 0);
    cameras[0].shown = 0;
    cameras[0].pitch = 0;
    cameras[0].yaw = 0;
    cameras[0].roll = 0;
    cameras[0].eye.x = 0;
    cameras[0].eye.y = 0;
    cameras[0].eye.z = 0;
    cameras[0].nearer = 0;
    cameras[0].raise = 0;
    cameras[1] = cameras[0];
    cameras[2] = cameras[0];
    cameras[3] = cameras[0];
    cameras[0].rider = 0;
    cameras[1].rider = 1;
    cameras[2].rider = 2;
    cameras[3].rider = 3;
}

/*
 * @routine 8006D700 CameraRunAll
 * WHAT IT DOES: Runs the cameras of all who ride.
 * HOW: Each routine finds its camera in current_camera. The rider's place is
 *   then kept for the next tick.
 * Entry: nothing. Exit: nothing.
 */
void CameraRunAll(void) {
    s32 i;

    for (i = 0; i < rider_count; i++) {
        CameraRunOne(i);
    }
}

/*
 * @routine 8006D780 CameraRunOne
 * WHAT IT DOES: Runs one camera.
 * HOW: Puts it in current_camera and calls its routine, then keeps the place
 *   of its rider for the next tick.
 * Entry: the camera's number. Exit: nothing.
 */
void CameraRunOne(s32 view) {
    current_camera = &cameras[view];
    current_camera->update();
    current_camera->seen = riders[current_camera->rider].above;
}

/*
 * @routine 8006D7D4 CameraViewByAngles
 * WHAT IT DOES: Works out the view of a camera that knows its pitch and yaw.
 * HOW: The view turns by minus both angles; its place is the eye, moved
 *   forward by nearer along the way it looks, taken negative. The forward
 *   turn also gives the matrix for flat things.
 * Entry: the camera in current_camera. Exit: nothing.
 */
void CameraViewByAngles(void) {
    Vec3i in;
    Vec3i out;
    Xform m;

    TurnYX(&current_camera->look, -current_camera->pitch, -current_camera->yaw);
    in.x = 0;
    in.y = 0;
    in.z = -current_camera->nearer;
    TurnXY(&m, current_camera->pitch, current_camera->yaw);
    TurnPoint(&m, &in, &out);
    current_camera->look.x = out.x - current_camera->eye.x;
    current_camera->look.y = out.y - current_camera->eye.y;
    current_camera->look.z = out.z - current_camera->eye.z;
    m.x = 0;
    m.y = 0;
    m.z = 0;
    MatrixFromXform(&m, &current_camera->facing);
}

/*
 * @routine 8006D8B4 CameraViewByTarget
 * WHAT IT DOES: Works out the view of a camera that looks at its target.
 * HOW: Takes sine and cosine straight from the distances, 0x40000 above the
 *   target, and multiplies the two turns. With the signs of the sines changed
 *   the same turns make the way back, whose middle row is the camera's up:
 *   the eye is moved along it by raise. The matrix for flat things is a turn
 *   without a place.
 * Entry: the camera in current_camera. Exit: nothing; its pitch and yaw are set.
 */
void CameraViewByTarget(void) {
    s32 dx;
    s32 dy;
    s32 dz;
    s32 flat;
    s32 distance;
    s32 cosine;
    s32 sine;
    Xform pitch;
    Xform yaw;
    Xform back;
    s32 i;
    s32 j;

    XformClear(&pitch);
    XformClear(&yaw);
    dx = current_camera->eye.x - current_camera->target.x;
    dy = current_camera->eye.y - current_camera->target.y + 0x40000;
    dz = current_camera->eye.z - current_camera->target.z;
    flat = SquareRoot((s64)dx * dx + (s64)dz * dz);
    distance = SquareRoot((s64)flat * flat + (s64)dy * dy);
    current_camera->pitch = DirectionBetween(0, 0, flat, -dy);
    if (distance != 0) {
        sine = (s64)dy * 0x1000 / distance;
        cosine = (s64)flat * 0x1000 / distance;
        pitch.m[1][1] = cosine;
        pitch.m[2][1] = -sine;
        pitch.m[2][2] = cosine;
        pitch.m[1][2] = sine;
    }
    current_camera->yaw = -DirectionBetween(0, 0, dx, dz);
    if (flat != 0) {
        sine = (s64)dx * 0x1000 / flat;
        cosine = (s64)dz * 0x1000 / flat;
        yaw.m[0][2] = sine;
        yaw.m[0][0] = cosine;
        yaw.m[2][0] = -sine;
        yaw.m[2][2] = cosine;
    }
    for (i = 0; i < 3; i++) {
        for (j = 0; j < 3; j++) {
            current_camera->look.m[i][j] = yaw.m[i][0] * pitch.m[0][j] / 0x1000 + yaw.m[i][1] * pitch.m[1][j] / 0x1000 + yaw.m[i][2] * pitch.m[2][j] / 0x1000;
        }
    }
    pitch.m[1][2] *= -1;
    pitch.m[2][1] *= -1;
    yaw.m[0][2] *= -1;
    yaw.m[2][0] *= -1;
    for (i = 0; i < 3; i++) {
        for (j = 0; j < 3; j++) {
            back.m[i][j] = pitch.m[i][0] * yaw.m[0][j] / 0x1000 + pitch.m[i][1] * yaw.m[1][j] / 0x1000 + pitch.m[i][2] * yaw.m[2][j] / 0x1000;
        }
    }
    current_camera->look.x = -((s64)back.m[1][0] * current_camera->raise / 0x10000 + current_camera->eye.x);
    current_camera->look.y = -((s64)back.m[1][1] * current_camera->raise / 0x10000 + current_camera->eye.y);
    current_camera->look.z = -((s64)back.m[1][2] * current_camera->raise / 0x10000 + current_camera->eye.z);
    back.x = 0;
    back.y = 0;
    back.z = 0;
    MatrixFromXform(&back, &current_camera->facing);
}

/*
 * @routine 8006DDB4 CameraViewByTargetChase
 * WHAT IT DOES: The same as CameraViewByTarget, for the camera behind a rider.
 * HOW: A copy of it, step for step.
 * Entry: the camera in current_camera. Exit: nothing; its pitch and yaw are set.
 */
void CameraViewByTargetChase(void) {
    s32 dx;
    s32 dy;
    s32 dz;
    s32 flat;
    s32 distance;
    s32 cosine;
    s32 sine;
    Xform pitch;
    Xform yaw;
    Xform back;
    s32 i;
    s32 j;

    XformClear(&pitch);
    XformClear(&yaw);
    dx = current_camera->eye.x - current_camera->target.x;
    dy = current_camera->eye.y - current_camera->target.y + 0x40000;
    dz = current_camera->eye.z - current_camera->target.z;
    flat = SquareRoot((s64)dx * dx + (s64)dz * dz);
    distance = SquareRoot((s64)flat * flat + (s64)dy * dy);
    current_camera->pitch = DirectionBetween(0, 0, flat, -dy);
    if (distance != 0) {
        sine = (s64)dy * 0x1000 / distance;
        cosine = (s64)flat * 0x1000 / distance;
        pitch.m[1][1] = cosine;
        pitch.m[2][1] = -sine;
        pitch.m[2][2] = cosine;
        pitch.m[1][2] = sine;
    }
    current_camera->yaw = -DirectionBetween(0, 0, dx, dz);
    if (flat != 0) {
        sine = (s64)dx * 0x1000 / flat;
        cosine = (s64)dz * 0x1000 / flat;
        yaw.m[0][2] = sine;
        yaw.m[0][0] = cosine;
        yaw.m[2][0] = -sine;
        yaw.m[2][2] = cosine;
    }
    for (i = 0; i < 3; i++) {
        for (j = 0; j < 3; j++) {
            current_camera->look.m[i][j] = yaw.m[i][0] * pitch.m[0][j] / 0x1000 + yaw.m[i][1] * pitch.m[1][j] / 0x1000 + yaw.m[i][2] * pitch.m[2][j] / 0x1000;
        }
    }
    pitch.m[1][2] *= -1;
    pitch.m[2][1] *= -1;
    yaw.m[0][2] *= -1;
    yaw.m[2][0] *= -1;
    for (i = 0; i < 3; i++) {
        for (j = 0; j < 3; j++) {
            back.m[i][j] = pitch.m[i][0] * yaw.m[0][j] / 0x1000 + pitch.m[i][1] * yaw.m[1][j] / 0x1000 + pitch.m[i][2] * yaw.m[2][j] / 0x1000;
        }
    }
    current_camera->look.x = -((s64)back.m[1][0] * current_camera->raise / 0x10000 + current_camera->eye.x);
    current_camera->look.y = -((s64)back.m[1][1] * current_camera->raise / 0x10000 + current_camera->eye.y);
    current_camera->look.z = -((s64)back.m[1][2] * current_camera->raise / 0x10000 + current_camera->eye.z);
    back.x = 0;
    back.y = 0;
    back.z = 0;
    MatrixFromXform(&back, &current_camera->facing);
}
