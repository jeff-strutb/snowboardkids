/* The last of the camera's modes: planned shots that slide from one place to
 * another, the ride past the riders, and two views that stand still. Each mode
 * has a routine that sets it up; it runs the mode's own routine at once and
 * leaves it in the camera to be run from the next frame on. */
#include "sbk.h"

#define FIRST_SHOT_MODE 16

typedef struct Shot {
    s16 rider;   /* the one it looks at */
    s16 frames;  /* how long it moves, in the console's frames */
    Vec3i from;
    Vec3i to;
} Shot; /* 0x1C */

extern Shot camera_shots[];    /* one for each mode from FIRST_SHOT_MODE on */

/*
 * @routine 8006FDC0 CameraStillInit
 * WHAT IT DOES: Starts the camera mode CameraSlideRun runs.
 * HOW: Clears the tilt and the clock, sets the routine and runs it once.
 * Entry: the camera in current_camera. Exit: nothing.
 */
void CameraStillInit(void) {
    current_camera->roll = 0;
    current_camera->nearer = 0;
    current_camera->update = CameraSlideRun;
    current_camera->timer = 0;
    current_camera->update();
}

/*
 * @routine 8006FE24 CameraShotInit
 * WHAT IT DOES: Starts a planned shot.
 * HOW: Clears the clock, sets CameraShotRun and runs it once. The mode's number
 *   says which shot.
 * Entry: the camera in current_camera. Exit: nothing.
 */
void CameraShotInit(void) {
    current_camera->nearer = 0;
    current_camera->raise = 0;
    current_camera->timer = 0;
    current_camera->update = CameraShotRun;
    current_camera->update();
}

/*
 * @routine 8006FE88 CameraShotRun
 * WHAT IT DOES: Moves the camera along a planned shot, looking at its rider.
 * HOW: The eye goes in a straight line from one end to the other in the shot's
 *   frames, by 64 bit products, and stays there. The place of listening goes
 *   with it. The clock, in ticks, runs on after the end.
 * Entry: the camera in current_camera. Exit: nothing.
 */
void CameraShotRun(void) {
    s16 time;
    s32 frames;

    frames = TICKS(camera_shots[current_camera->mode - FIRST_SHOT_MODE].frames);
    time = current_camera->timer;
    if (frames < time) {
        time = frames;
    }
    current_camera->eye.x = ((s64)(camera_shots[current_camera->mode - FIRST_SHOT_MODE].to.x - camera_shots[current_camera->mode - FIRST_SHOT_MODE].from.x) * time / frames) + camera_shots[current_camera->mode - FIRST_SHOT_MODE].from.x;
    current_camera->eye.y = ((s64)(camera_shots[current_camera->mode - FIRST_SHOT_MODE].to.y - camera_shots[current_camera->mode - FIRST_SHOT_MODE].from.y) * time / frames) + camera_shots[current_camera->mode - FIRST_SHOT_MODE].from.y;
    current_camera->eye.z = ((s64)(camera_shots[current_camera->mode - FIRST_SHOT_MODE].to.z - camera_shots[current_camera->mode - FIRST_SHOT_MODE].from.z) * time / frames) + camera_shots[current_camera->mode - FIRST_SHOT_MODE].from.z;
    current_camera->target.x = riders[camera_shots[current_camera->mode - FIRST_SHOT_MODE].rider].above.x;
    current_camera->target.y = riders[camera_shots[current_camera->mode - FIRST_SHOT_MODE].rider].above.y;
    current_camera->target.z = riders[camera_shots[current_camera->mode - FIRST_SHOT_MODE].rider].above.z;
    current_camera->ear.x = current_camera->eye.x;
    current_camera->ear.y = current_camera->eye.y;
    current_camera->ear.z = current_camera->eye.z;
    if (tick_hz == 30 || current_camera->timer < 0x7FFF) { /* the console's comes round after 18 minutes */
        current_camera->timer++;
    }
    CameraViewByTarget();
}

/*
 * @routine 80070198 CameraCloseViewInit
 * WHAT IT DOES: Starts a view that stands still, level, close by.
 * HOW: Sets the turns, the eye and nearer, then CameraCloseViewRun, and runs it once.
 * Entry: the camera in current_camera. Exit: nothing.
 */
void CameraCloseViewInit(void) {
    current_camera->pitch = 0;
    current_camera->yaw = 0;
    current_camera->roll = 0;
    current_camera->eye.x = 0;
    current_camera->eye.y = 0x310000;
    current_camera->eye.z = 0x900000;
    current_camera->nearer = 0x670000;
    current_camera->update = CameraCloseViewRun;
    current_camera->update();
}

/*
 * @routine 8007022C CameraCloseViewRun
 * WHAT IT DOES: Runs the still view of CameraCloseViewInit.
 * HOW: CameraViewByAngles turns the eye and the turns into the view.
 * Entry: the camera in current_camera. Exit: nothing.
 */
void CameraCloseViewRun(void) {
    CameraViewByAngles();
}

/*
 * @routine 8007024C CameraSnowRideInit
 * WHAT IT DOES: Starts the ride over the snow that comes down to the first rider.
 * HOW: The eye begins at x 0, 0x1A00000 before the rider; the target is a little
 *   above him and stays there. Sets CameraSnowRideRun and runs it once.
 * Entry: the camera in current_camera. Exit: nothing.
 */
void CameraSnowRideInit(void) {
    current_camera->eye.x = 0;
    current_camera->eye.y = 0;
    current_camera->eye.z = riders[0].pos.z - 0x1A00000;
    current_camera->target.x = riders[0].pos.x;
    current_camera->target.y = riders[0].pos.y + 0xF0000;
    current_camera->target.z = riders[0].pos.z;
    current_camera->timer = 0;
    current_camera->nearer = 0;
    current_camera->raise = 0;
    current_camera->speed = 0x10000;
    current_camera->update = CameraSnowRideRun;
    current_camera->update();
}

/*
 * @routine 8007031C CameraSnowRideRun
 * WHAT IT DOES: Runs the ride over the snow: forward, faster and faster, down
 *   from a height to just above the ground.
 * HOW: The height falls by a quarter of a sine wave in 64 of the console's
 *   frames. The speed grows to 0x80000. The ground's height under the eye is
 *   added each tick.
 * Entry: the camera in current_camera. Exit: nothing.
 */
void CameraSnowRideRun(void) {
    s16 part;

    if (current_camera->timer < 0x400) {
        current_camera->timer += TickStep(0x10);
    }
    current_camera->height = -Sine(current_camera->timer) * 0xC00 + 0xC00000;
    if (current_camera->speed < 0x80000) {
        current_camera->speed += TickStep(0x8000);
        current_camera->eye.z += TickRest(0x8000);
    }
    current_camera->eye.z += TickStep(current_camera->speed);
    part = GroundCellFind(0, current_camera->eye.x, current_camera->eye.z);
    current_camera->eye.y = GroundHeight(part, current_camera->eye.x, current_camera->eye.z) + current_camera->height + 0xE0000;
    CameraViewByTarget();
}

/*
 * @routine 8007042C CameraHighViewInit
 * WHAT IT DOES: Starts a second view that stands still, higher and tilted down.
 * HOW: As CameraCloseViewInit with its own numbers, and CameraHighViewRun.
 * Entry: the camera in current_camera. Exit: nothing.
 */
void CameraHighViewInit(void) {
    current_camera->pitch = 0x70;
    current_camera->yaw = 0;
    current_camera->roll = 0;
    current_camera->eye.x = 0;
    current_camera->eye.y = 0x490000;
    current_camera->eye.z = 0x900000;
    current_camera->nearer = 0x500000;
    current_camera->update = CameraHighViewRun;
    current_camera->update();
}

/*
 * @routine 800704C4 CameraHighViewRun
 * WHAT IT DOES: Runs the still view of CameraHighViewInit.
 * HOW: CameraViewByAngles turns the eye and the turns into the view.
 * Entry: the camera in current_camera. Exit: nothing.
 */
void CameraHighViewRun(void) {
    CameraViewByAngles();
}
