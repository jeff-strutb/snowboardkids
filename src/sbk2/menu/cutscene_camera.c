/* The camera of a cutscene. Each of its values goes to a new one within a
 * number of frames, slowing down over the last sixteen. */
#include "sbk2.h"

/* A view: a part of the screen with its own list of things to draw. */
typedef struct View {
    /* 0x00 */ u8 pad00[0x16];
    /* 0x16 */ s16 number;
    /* 0x18 */ u8 pad18[0xC2];
    /* 0xDA */ u16 light;
} View;

/* A figure of a cutscene, animated and drawn from its parts. */
typedef struct Figure {
    /* 0x00 */ struct Part *parts;
    /* 0x04 */ u8 pad04[0xC];
    /* 0x10 */ View *view;
    /* 0x14 */ s16 pad14;
    /* 0x16 */ s16 pad16;
    /* 0x18 */ Xform m;
} Figure;

#define ANGLES 0x1FFF        /* a full turn is 0x2000 */
#define HALF_TURN 0x1000
#define EASE_FRAMES 16       /* the last frames of a move are eased */
#define PAD_Z 0x2000
#define PAD_R 0x10
#define PAD_L 0x20

enum { CAMERA_MOVE = 0, CAMERA_ROTATE = 1, CAMERA_REST = 2 };

typedef struct Camera {
    /* 0x00 */ Xform m;
    /* 0x20 */ s16 turn;
    /* 0x22 */ s16 tilt;
    /* 0x24 */ s16 turn_to;
    /* 0x26 */ s16 tilt_to;
    /* 0x28 */ s16 turn_step;
    /* 0x2A */ s16 tilt_step;
    /* 0x2C */ s16 turn_frames;
    /* 0x2E */ s16 tilt_frames;
    /* 0x30 */ s16 turn_left;
    /* 0x32 */ s16 tilt_left;
    /* 0x34 */ s32 x;
    /* 0x38 */ s32 y;
    /* 0x3C */ s32 z;
    /* 0x40 */ s32 x_to;
    /* 0x44 */ s32 y_to;
    /* 0x48 */ s32 z_to;
    /* 0x4C */ s32 x_step;
    /* 0x50 */ s32 y_step;
    /* 0x54 */ s32 z_step;
    /* 0x58 */ s16 x_frames;
    /* 0x5A */ s16 y_frames;
    /* 0x5C */ s16 z_frames;
    /* 0x5E */ s16 x_left;
    /* 0x60 */ s16 y_left;
    /* 0x62 */ s16 z_left;
    /* 0x64 */ s32 shake;
    /* 0x68 */ s32 shake_size;
    /* 0x6C */ s16 shake_left;
    /* 0x6E */ u16 view;
    /* 0x70 */ s8 mode;
    /* 0x71 */ s8 locked;  /* 1: its height is fixed */
    /* 0x72 */ s16 pad72;
} Camera; /* 0x74 */

extern Xform unturned_place;
extern u16 frame_counter;      /* counts frames */
extern s8 pads_stick_y[4];    /* the sticks, up and down */
extern s8 pads_stick_x[4];    /* the sticks, left and right */
extern s32 pads_held[4];
extern s32 pads_pressed[4];

void SoundAddEar();
void TurnX(Xform *to, u16 angle);
void TurnY(Xform *to, u16 angle);
void XformJoin(Xform *a, Xform *b, Xform *to);
void ViewGroupSetCamera(u16 view, Xform *m);
void CutsceneCameraInit(Camera *camera, u16 view);

/*
 * @routine 860B5B30 CutsceneCameraLock
 * WHAT IT DOES: Fixes the camera's height or lets it go.
 * HOW: Sets the mark.
 * Entry: the camera, 1 or 0. Exit: nothing.
 */
void CutsceneCameraLock(Camera *camera, s8 locked) {
    camera->locked = locked;
}

/*
 * @routine 860B5B38 CutsceneCameraMake
 * WHAT IT DOES: Makes a camera.
 * HOW: Takes memory for it and clears it.
 * Entry: the view it is for. Exit: the camera.
 */
Camera *CutsceneCameraMake(u16 view) {
    Camera *camera;

    camera = TaskGetBlock(sizeof(Camera));
    CutsceneCameraInit(camera, view);
    return camera;
}

/*
 * @routine 860B5B7C CutsceneCameraInit
 * WHAT IT DOES: Clears a camera.
 * HOW: Sets all to 0 but the view; the matrix is left.
 * Entry: the camera, the view. Exit: nothing.
 */
void CutsceneCameraInit(Camera *camera, u16 view) {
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
}

/*
 * @routine 860B5BFC CutsceneCameraFree
 * WHAT IT DOES: Gives a camera's memory back.
 * HOW: Frees it.
 * Entry: the camera. Exit: nothing.
 */
void CutsceneCameraFree(Camera *camera) {
    BlockFree(camera);
}

/*
 * @routine 860B5C18 CutsceneCameraApply
 * WHAT IT DOES: Works out the camera's matrix and gives it to its view and to the sounds.
 * HOW: Its place first, with the shaking added, then the tilt, then the turn.
 * Entry: the camera. Exit: nothing.
 */
void CutsceneCameraApply(Camera *camera) {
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
void CutsceneCameraSteer(Camera *camera) {
    switch (camera->locked) {
    case 0:
        if (pads_pressed[3] & PAD_Z) {
            camera->x = 0;
        } else {
            camera->x += pads_stick_x[3] << 12;
        }
        if (pads_held[0] & PAD_R) {
            camera->y += pads_stick_y[0] << 12;
        } else if (pads_held[0] & PAD_Z) {
            camera->z -= pads_stick_y[0] << 12;
        } else if (pads_held[0] & PAD_L) {
            camera->turn = (camera->turn - pads_stick_y[0]) & ANGLES;
        } else {
            camera->tilt = (camera->tilt - pads_stick_x[0]) & ANGLES;
        }
        break;
    case 1:
        if (pads_pressed[3] & PAD_Z) {
            camera->x = 0;
        } else if (pads_held[3] & PAD_R) {
            camera->x += pads_stick_x[3] << 16;
        } else {
            camera->x += pads_stick_x[3] << 12;
        }
        if (pads_held[0] & PAD_R) {
            camera->y += pads_stick_y[0] << 12;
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
void CutsceneCameraPlace(Camera *camera, s16 turn, s16 tilt, s32 y, s32 z) {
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
void CutsceneCameraReset(Camera *camera, s16 turn, s16 tilt, s32 y, s32 z, s32 x) {
    CutsceneCameraPlace(camera, turn, tilt, y, z);
    camera->x = x;
    camera->x_to = x;
    camera->x_step = 0;
    camera->x_frames = 0;
    camera->x_left = 0;
}

/*
 * @routine 860B5F20 CutsceneCameraFollow
 * WHAT IT DOES: Puts the camera level with a figure from left to right. Nothing is known to reach it.
 * HOW: Copies the figure's x.
 * Entry: the camera, the figure. Exit: nothing.
 */
void CutsceneCameraFollow(Camera *camera, Figure *figure) {
    camera->x = figure->m.t.x;
}

/*
 * @routine 860B5F2C CutsceneCameraTurn
 * WHAT IT DOES: Starts turning the camera.
 * HOW: Goes the shorter way round.
 * Entry: the camera, the angle, the frames. Exit: nothing.
 */
void CutsceneCameraTurn(Camera *camera, s16 turn, s16 frames) {
    s32 now;
    s32 way;
    s32 from;

    camera->turn &= ANGLES;
    turn &= ANGLES;
    camera->mode = CAMERA_MOVE;
    camera->turn_to = turn;
    now = camera->turn;
    way = turn - now;
    if (way > HALF_TURN) {
        from = now + 0x2000;
        way = turn - from;
    } else if (way < -HALF_TURN) {
        from = now - 0x2000;
        way = turn - from;
    }
    camera->turn_step = way / frames;
    camera->turn_frames = frames;
    camera->turn_left = frames;
}

/*
 * @routine 860B5FB0 CutsceneCameraTilt
 * WHAT IT DOES: Starts tilting the camera.
 * HOW: Goes the shorter way round.
 * Entry: the camera, the angle, the frames. Exit: nothing.
 */
void CutsceneCameraTilt(Camera *camera, s16 tilt, s16 frames) {
    s32 now;
    s32 way;
    s32 from;

    camera->tilt &= ANGLES;
    tilt &= ANGLES;
    camera->mode = CAMERA_MOVE;
    camera->tilt_to = tilt;
    now = camera->tilt;
    way = tilt - now;
    if (way > HALF_TURN) {
        from = now + 0x2000;
        way = tilt - from;
    } else if (way < -HALF_TURN) {
        from = now - 0x2000;
        way = tilt - from;
    }
    camera->tilt_step = way / frames;
    camera->tilt_frames = frames;
    camera->tilt_left = frames;
}

/*
 * @routine 860B6034 CutsceneCameraMoveX
 * WHAT IT DOES: Starts moving the camera from left to right.
 * HOW: Works out the step.
 * Entry: the camera, the place, the frames. Exit: nothing.
 */
void CutsceneCameraMoveX(Camera *camera, s32 x, s16 frames) {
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
void CutsceneCameraMoveY(Camera *camera, s32 y, s16 frames) {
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
void CutsceneCameraMoveZ(Camera *camera, s32 z, s16 frames) {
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
void CutsceneCameraRotate(Camera *camera, s16 speed, s16 frames) {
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
void CutsceneCameraShake(Camera *camera, s32 size, s16 frames) {
    camera->mode = CAMERA_MOVE;
    camera->shake_size = size;
    camera->shake_left = frames;
}

/*
 * @routine 860B6190 CutsceneCameraMoveUpdate
 * WHAT IT DOES: Moves the camera on for a frame.
 * HOW: Each value takes its step; in its last sixteen frames it goes a part of the way that is left instead, an eighth for the angles and a sixth for the places, and never more than its step. An angle stops when that part is under a thirty-second of its step. The shaking puts the camera up in one frame and down in the next.
 * Entry: the camera. Exit: 1 while it moves, else 0.
 */
s32 CutsceneCameraMoveUpdate(Camera *camera) {
    s32 moving = 0;

    if (camera->turn_left > EASE_FRAMES) {
        camera->turn += camera->turn_step;
    } else {
        s32 to = camera->turn_to;
        s32 now = camera->turn;
        s32 way = to - now;
        s32 turned;
        s32 step;

        if (way > HALF_TURN) {
            turned = now + 0x2000;
            way = to - turned;
        } else if (way < -HALF_TURN) {
            turned = now - 0x2000;
            way = to - turned;
        }
        way /= 8;
        step = camera->turn_step;
        if (__builtin_abs(way) > __builtin_abs(step)) {
            way = step;
        }
        if (__builtin_abs(way) >= __builtin_abs(step / 32)) {
            camera->turn += way;
        }
    }
    if (camera->tilt_left > EASE_FRAMES) {
        camera->tilt += camera->tilt_step;
    } else {
        s32 to = camera->tilt_to;
        s32 now = camera->tilt;
        s32 way = to - now;
        s32 turned;
        s32 step;

        if (way > HALF_TURN) {
            turned = now + 0x2000;
            way = to - turned;
        } else if (way < -HALF_TURN) {
            turned = now - 0x2000;
            way = to - turned;
        }
        way /= 8;
        step = camera->tilt_step;
        if (__builtin_abs(way) > __builtin_abs(step)) {
            way = step;
        }
        if (__builtin_abs(way) >= __builtin_abs(step / 32)) {
            camera->tilt += way;
        }
    }
    if (camera->x_left > EASE_FRAMES) {
        camera->x += camera->x_step;
    } else {
        s32 to = camera->x_to;
        s32 now = camera->x;
        s32 way = (to - now) / 6;
        s32 step = camera->x_step;

        if (__builtin_abs(way) > __builtin_abs(step)) {
            way = step;
        }
        camera->x = now + way;
    }
    if (camera->y_left > EASE_FRAMES) {
        camera->y += camera->y_step;
    } else {
        s32 to = camera->y_to;
        s32 now = camera->y;
        s32 way = (to - now) / 6;
        s32 step = camera->y_step;

        if (__builtin_abs(way) > __builtin_abs(step)) {
            way = step;
        }
        camera->y = now + way;
    }
    if (camera->z_left > EASE_FRAMES) {
        camera->z += camera->z_step;
    } else {
        s32 to = camera->z_to;
        s32 now = camera->z;
        s32 way = (to - now) / 6;
        s32 step = camera->z_step;

        if (__builtin_abs(way) > __builtin_abs(step)) {
            way = step;
        }
        camera->z = now + way;
    }
    if (camera->turn_left > 0) {
        camera->turn_left--;
        moving = 1;
    }
    if (camera->tilt_left > 0) {
        camera->tilt_left--;
        moving = 1;
    }
    if (camera->x_left > 0) {
        camera->x_left--;
        moving = 1;
    }
    if (camera->y_left > 0) {
        camera->y_left--;
        moving = 1;
    }
    if (camera->z_left > 0) {
        camera->z_left--;
        moving = 1;
    }
    if (camera->shake_left > 0) {
        if (frame_counter & 1) {
            camera->shake = camera->shake_size;
        } else {
            camera->shake = -camera->shake_size;
        }
        camera->shake_left--;
        moving = 1;
    } else {
        camera->shake = 0;
    }
    return moving;
}

/*
 * @routine 860B6544 CutsceneCameraRotateUpdate
 * WHAT IT DOES: Tilts the camera on at its even speed for a frame.
 * HOW: When the frames are over it rests.
 * Entry: the camera. Exit: 0.
 */
s32 CutsceneCameraRotateUpdate(Camera *camera) {
    if (camera->tilt_left != 0) {
        camera->tilt += camera->tilt_step;
        if (camera->tilt_left > 0) {
            camera->tilt_left--;
        }
    } else {
        camera->mode = CAMERA_REST;
    }
    return 0;
}

/*
 * @routine 860B6590 CutsceneCameraUpdate
 * WHAT IT DOES: Runs the camera for one frame.
 * HOW: By its mode. With its height fixed, that is set again first.
 * Entry: the camera. Exit: 1 while it moves, else 0.
 */
s16 CutsceneCameraUpdate(Camera *camera) {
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
