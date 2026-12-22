/* The camera of a cutscene. Each of its values goes to a new one within a
 * number of frames, slowing down over the last sixteen. */
#include "sbk2.h"
#include "cutscene.h"

#define ANGLES 0x1FFF        /* a full turn is 0x2000 */
#define HALF_TURN 0x1000
#define EASE_FRAMES 16       /* the last frames of a move are eased */
#define PAD_Z 0x2000
#define PAD_R 0x10
#define PAD_L 0x20

enum { CAMERA_MOVE = 0, CAMERA_ROTATE = 1, CAMERA_REST = 2 };

extern Xform unturned_place;
extern u16 frame_counter;      /* counts whole steps */
extern s8 pads_stick_y[4];    /* the sticks, up and down */
extern s8 pads_stick_x[4];    /* the sticks, left and right */
extern s32 pads_held[4];
extern s32 pads_pressed[4];

/*
 * @routine 860B5B30 CutsceneCameraLock
 * WHAT IT DOES: Fixes the camera's height or lets it go.
 * HOW: Sets the mark.
 * Entry: the camera, 1 or 0. Exit: nothing.
 */
void CutsceneCameraLock(CutsceneCamera *camera, s8 locked) {
    camera->locked = locked;
}

/*
 * @routine 860B5B38 CutsceneCameraMake
 * WHAT IT DOES: Makes a camera.
 * HOW: Takes memory for it and clears it.
 * Entry: the group of views it is for. Exit: the camera.
 */
CutsceneCamera *CutsceneCameraMake(u16 view) {
    CutsceneCamera *camera;

    camera = TaskGetBlock(sizeof(CutsceneCamera));
    CutsceneCameraInit(camera, view);
    return camera;
}

/*
 * @routine 860B5B7C CutsceneCameraInit
 * WHAT IT DOES: Clears a camera.
 * HOW: Sets all to 0 but the group of views; the matrix is left.
 * Entry: the camera, the group of views. Exit: nothing.
 */
void CutsceneCameraInit(CutsceneCamera *camera, u16 view) {
    camera->turn = 0;
    camera->tilt = 0;
    camera->turn_to = 0;
    camera->tilt_to = 0;
    camera->turn_step = 0;
    camera->tilt_step = 0;
    camera->turn_frames = 0;
    camera->tilt_frames = 0;
    camera->turn_left = 0;
    camera->tilt_left = 0;
    camera->x = 0;
    camera->y = 0;
    camera->z = 0;
    camera->x_to = 0;
    camera->y_to = 0;
    camera->z_to = 0;
    camera->x_step = 0;
    camera->y_step = 0;
    camera->z_step = 0;
    camera->x_frames = 0;
    camera->y_frames = 0;
    camera->z_frames = 0;
    camera->x_left = 0;
    camera->y_left = 0;
    camera->z_left = 0;
    camera->shake = 0;
    camera->shake_size = 0;
    camera->shake_left = 0;
    camera->view = view;
    camera->mode = CAMERA_MOVE;
    camera->locked = 0;
    camera->turn_move = 0;
    camera->tilt_move = 0;
    camera->x_move = 0;
    camera->y_move = 0;
    camera->z_move = 0;
}

/*
 * @routine 860B5BFC CutsceneCameraFree
 * WHAT IT DOES: Gives a camera's memory back.
 * HOW: Frees it.
 * Entry: the camera. Exit: nothing.
 */
void CutsceneCameraFree(CutsceneCamera *camera) {
    BlockFree(camera);
}

/*
 * @routine 860B5C18 CutsceneCameraApply
 * WHAT IT DOES: Works out the camera's matrix and gives it to its views and to the sounds.
 * HOW: Its place first, with the shaking added, then the tilt, then the turn.
 * Entry: the camera. Exit: nothing.
 */
void CutsceneCameraApply(CutsceneCamera *camera) {
    Xform out;
    Xform tilted;
    Xform turn;
    Xform tilt;

    unturned_place.t.x = camera->x;
    unturned_place.t.y = camera->y + camera->shake;
    unturned_place.t.z = camera->z;
    TurnY(&tilt, camera->tilt);
    tilt.t.x = 0;
    tilt.t.y = 0;
    tilt.t.z = 0;
    XformJoin(&unturned_place, &tilt, &tilted);
    TurnX(&turn, camera->turn);
    turn.t.x = 0;
    turn.t.y = 0;
    turn.t.z = 0;
    XformJoin(&turn, &tilted, &out);
    camera->m = out;
    SoundAddEar(&out);
    ViewGroupSetCamera(camera->view, &out);
}

/*
 * @routine 860B5CFC CutsceneCameraSteer
 * WHAT IT DOES: Moves the camera with the sticks of controllers 1 and 4, for whoever made the scenes. Nothing is known to reach it.
 * HOW: R, Z and L on the first choose what its stick moves; the fourth, pushed left or right, moves it sideways, and Z there puts it back in the middle. With the height fixed there is less to choose.
 * Entry: the camera. Exit: nothing.
 */
void CutsceneCameraSteer(CutsceneCamera *camera) {
    switch (camera->locked) {
    case 0:
        if (pads_pressed[3] & PAD_Z) {
            camera->x = 0;
        } else {
            camera->x += TickPart(pads_stick_x[3] << 12);
        }
        if (pads_held[0] & PAD_R) {
            camera->y += TickPart(pads_stick_y[0] << 12);
        } else if (pads_held[0] & PAD_Z) {
            camera->z -= TickPart(pads_stick_y[0] << 12);
        } else if (pads_held[0] & PAD_L) {
            camera->turn = (camera->turn - TickPart(pads_stick_y[0])) & ANGLES;
        } else {
            camera->tilt = (camera->tilt - TickPart(pads_stick_x[0])) & ANGLES;
        }
        break;
    case 1:
        if (pads_pressed[3] & PAD_Z) {
            camera->x = 0;
        } else if (pads_held[3] & PAD_R) {
            camera->x += TickPart(pads_stick_x[3] << 16);
        } else {
            camera->x += TickPart(pads_stick_x[3] << 12);
        }
        if (pads_held[0] & PAD_R) {
            camera->y += TickPart(pads_stick_y[0] << 12);
        }
        break;
    }
}

/*
 * @routine 860B5E64 CutsceneCameraPlace
 * WHAT IT DOES: Puts the camera somewhere at once, all but its place from left to right.
 * HOW: Sets each value and where it goes to alike, and clears the moves.
 * Entry: the camera, its turn, its tilt, its height, its distance. Exit: nothing.
 */
void CutsceneCameraPlace(CutsceneCamera *camera, s16 turn, s16 tilt, s32 y, s32 z) {
    camera->turn = turn;
    camera->tilt = tilt;
    camera->turn_to = turn;
    camera->tilt_to = tilt;
    camera->turn_step = 0;
    camera->tilt_step = 0;
    camera->turn_frames = 0;
    camera->tilt_frames = 0;
    camera->turn_left = 0;
    camera->tilt_left = 0;
    camera->y = y;
    camera->z = z;
    camera->y_to = y;
    camera->z_to = z;
    camera->x_step = 0;
    camera->y_step = 0;
    camera->z_step = 0;
    camera->y_frames = 0;
    camera->z_frames = 0;
    camera->y_left = 0;
    camera->z_left = 0;
    camera->mode = CAMERA_MOVE;
}

/*
 * @routine 860B5EC4 CutsceneCameraReset
 * WHAT IT DOES: Puts the camera somewhere at once.
 * HOW: Uses CutsceneCameraPlace and sets the place from left to right.
 * Entry: the camera, its turn, its tilt, its height, its distance, its side. Exit: nothing.
 */
void CutsceneCameraReset(CutsceneCamera *camera, s16 turn, s16 tilt, s32 y, s32 z, s32 x) {
    CutsceneCameraPlace(camera, turn, tilt, y, z);
    camera->x = x;
    camera->x_to = x;
    camera->x_step = 0;
    camera->x_frames = 0;
    camera->x_left = 0;
}

/*
 * @routine 860B5F20 CutsceneCameraFollow
 * WHAT IT DOES: Puts the camera level with an actor from left to right. Nothing is known to reach it.
 * HOW: Copies the actor's x.
 * Entry: the camera, the actor. Exit: nothing.
 */
void CutsceneCameraFollow(CutsceneCamera *camera, Actor *actor) {
    camera->x = actor->at.t.x;
}

/*
 * WHAT IT DOES: Tells how far one angle is from another, the shorter way round.
 * Entry: the angle to come to, the one now. Exit: the way, below 0 for the other side.
 */
static s32 WayRound(s32 to, s32 now) {
    s32 way;

    way = to - now;
    if (way > HALF_TURN) {
        way -= 0x2000;
    } else if (way < -HALF_TURN) {
        way += 0x2000;
    }
    return way;
}

/*
 * @routine 860B5F2C CutsceneCameraTurn
 * WHAT IT DOES: Starts turning the camera.
 * HOW: Goes the shorter way round.
 * Entry: the camera, the angle, the frames. Exit: nothing.
 */
void CutsceneCameraTurn(CutsceneCamera *camera, s16 turn, s16 frames) {
    camera->turn &= ANGLES;
    turn &= ANGLES;
    camera->mode = CAMERA_MOVE;
    camera->turn_to = turn;
    camera->turn_step = WayRound(turn, camera->turn) / frames;
    camera->turn_frames = frames;
    camera->turn_left = frames;
}

/*
 * @routine 860B5FB0 CutsceneCameraTilt
 * WHAT IT DOES: Starts tilting the camera.
 * HOW: Goes the shorter way round.
 * Entry: the camera, the angle, the frames. Exit: nothing.
 */
void CutsceneCameraTilt(CutsceneCamera *camera, s16 tilt, s16 frames) {
    camera->tilt &= ANGLES;
    tilt &= ANGLES;
    camera->mode = CAMERA_MOVE;
    camera->tilt_to = tilt;
    camera->tilt_step = WayRound(tilt, camera->tilt) / frames;
    camera->tilt_frames = frames;
    camera->tilt_left = frames;
}

/*
 * @routine 860B6034 CutsceneCameraMoveX
 * WHAT IT DOES: Starts moving the camera from left to right.
 * HOW: Works out the step.
 * Entry: the camera, the place, the frames. Exit: nothing.
 */
void CutsceneCameraMoveX(CutsceneCamera *camera, s32 x, s16 frames) {
    camera->mode = CAMERA_MOVE;
    camera->x_to = x;
    camera->x_step = (x - camera->x) / frames;
    camera->x_frames = frames;
    camera->x_left = frames;
}

/*
 * @routine 860B6088 CutsceneCameraMoveY
 * WHAT IT DOES: Starts moving the camera up or down.
 * HOW: Works out the step.
 * Entry: the camera, the height, the frames. Exit: nothing.
 */
void CutsceneCameraMoveY(CutsceneCamera *camera, s32 y, s16 frames) {
    camera->mode = CAMERA_MOVE;
    camera->y_to = y;
    camera->y_step = (y - camera->y) / frames;
    camera->y_frames = frames;
    camera->y_left = frames;
}

/*
 * @routine 860B60DC CutsceneCameraMoveZ
 * WHAT IT DOES: Starts moving the camera nearer or away.
 * HOW: Works out the step.
 * Entry: the camera, the distance, the frames. Exit: nothing.
 */
void CutsceneCameraMoveZ(CutsceneCamera *camera, s32 z, s16 frames) {
    camera->mode = CAMERA_MOVE;
    camera->z_to = z;
    camera->z_step = (z - camera->z) / frames;
    camera->z_frames = frames;
    camera->z_left = frames;
}

/*
 * @routine 860B6130 CutsceneCameraRotate
 * WHAT IT DOES: Tilts the camera on at an even speed for some frames.
 * HOW: Without a speed or frames it goes back to plain moving.
 * Entry: the camera, the speed, the frames. Exit: nothing.
 */
void CutsceneCameraRotate(CutsceneCamera *camera, s16 speed, s16 frames) {
    if (speed == 0 || frames == 0) {
        camera->mode = CAMERA_MOVE;
        camera->tilt_step = 0;
        camera->tilt_frames = 0;
        camera->tilt_left = 0;
    } else {
        camera->mode = CAMERA_ROTATE;
        camera->tilt_step = speed;
        camera->tilt_frames = frames;
        camera->tilt_left = frames;
    }
}

/*
 * @routine 860B6180 CutsceneCameraShake
 * WHAT IT DOES: Starts shaking the camera.
 * HOW: Notes how far and how long.
 * Entry: the camera, how far, the frames. Exit: nothing.
 */
void CutsceneCameraShake(CutsceneCamera *camera, s32 size, s16 frames) {
    camera->mode = CAMERA_MOVE;
    camera->shake_size = size;
    camera->shake_left = frames;
}

/*
 * WHAT IT DOES: Works out how far a value of the camera goes in the step that begins.
 * HOW: Its step; in the last sixteen frames a share of the way that is left, but never more than the step.
 * Entry: the frames left, the step, the way left, the share: 8 or 6. Exit: how far.
 */
static s32 StepMove(s16 left, s32 step, s32 way, s32 share) {
    if (left > EASE_FRAMES) {
        return step;
    }
    way /= share;
    return __builtin_abs(way) > __builtin_abs(step) ? step : way;
}

/* the same for an angle, which stops when it would go less than a thirty-second of its step */
static s16 StepTurn(s16 left, s16 step, s16 to, s16 now) {
    s32 move;

    move = StepMove(left, step, WayRound(to, now), 8);
    return left > EASE_FRAMES || __builtin_abs(move) >= __builtin_abs(step / 32) ? move : 0;
}

/* counts a move's frames down; 1 while there were any */
static s32 FrameTake(s16 *left) {
    if (*left <= 0) {
        return 0;
    }
    if (TickLast()) {
        --*left;
    }
    return 1;
}

/*
 * @routine 860B6190 CutsceneCameraMoveUpdate
 * WHAT IT DOES: Moves the camera on for a tick.
 * HOW: What each value does in a step is worked out as the step begins, and shared out over its ticks. In
 *   its last sixteen frames a value goes a part of the way that is left, an eighth for the angles and a
 *   sixth for the places. The shaking puts the camera up in one step and down in the next.
 * Entry: the camera. Exit: 1 while it moves, else 0.
 */
s32 CutsceneCameraMoveUpdate(CutsceneCamera *camera) {
    s32 moving;

    if (TickWhole()) {
        camera->turn_move = StepTurn(camera->turn_left, camera->turn_step, camera->turn_to, camera->turn);
        camera->tilt_move = StepTurn(camera->tilt_left, camera->tilt_step, camera->tilt_to, camera->tilt);
        camera->x_move = StepMove(camera->x_left, camera->x_step, camera->x_to - camera->x, 6);
        camera->y_move = StepMove(camera->y_left, camera->y_step, camera->y_to - camera->y, 6);
        camera->z_move = StepMove(camera->z_left, camera->z_step, camera->z_to - camera->z, 6);
        camera->shake = 0;
        if (camera->shake_left > 0) {
            camera->shake = frame_counter & 1 ? camera->shake_size : -camera->shake_size;
        }
    }
    camera->turn += TickPart(camera->turn_move);
    camera->tilt += TickPart(camera->tilt_move);
    camera->x += TickPart(camera->x_move);
    camera->y += TickPart(camera->y_move);
    camera->z += TickPart(camera->z_move);
    moving = FrameTake(&camera->turn_left);
    moving |= FrameTake(&camera->tilt_left);
    moving |= FrameTake(&camera->x_left);
    moving |= FrameTake(&camera->y_left);
    moving |= FrameTake(&camera->z_left);
    moving |= FrameTake(&camera->shake_left);
    return moving;
}

/*
 * @routine 860B6544 CutsceneCameraRotateUpdate
 * WHAT IT DOES: Tilts the camera on at its even speed for a tick.
 * HOW: When the frames are over it rests.
 * Entry: the camera. Exit: 0.
 */
s32 CutsceneCameraRotateUpdate(CutsceneCamera *camera) {
    if (camera->tilt_left != 0) {
        camera->tilt += TickPart(camera->tilt_step);
        FrameTake(&camera->tilt_left);
    } else {
        camera->mode = CAMERA_REST;
    }
    return 0;
}

/*
 * @routine 860B6590 CutsceneCameraUpdate
 * WHAT IT DOES: Runs the camera for one tick.
 * HOW: By its mode. With its height fixed, that is set again first.
 * Entry: the camera. Exit: 1 while it moves, else 0.
 */
s16 CutsceneCameraUpdate(CutsceneCamera *camera) {
    s32 moving = 0;

    if (camera->locked == 1) {
        camera->y = camera->y_to = 0x166666;
    }
    switch (camera->mode) {
    case CAMERA_MOVE:
        moving = CutsceneCameraMoveUpdate(camera);
        break;
    case CAMERA_ROTATE:
        moving = CutsceneCameraRotateUpdate(camera);
        break;
    case CAMERA_REST:
        break;
    }
    return moving;
}
