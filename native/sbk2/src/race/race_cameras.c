/* The cameras of the race: the one behind a rider, the one that turns round
 * the start, and the ones that follow a list of places in a demo. */
#include "sbk2.h"

/* the camera behind a rider */
typedef struct Chase {
    /* 0x00 */ Vec3i eye;
    /* 0x0C */ u8 player;
    /* 0x0D */ u8 view;
    /* 0x10 */ s32 far;        /* how far from the rider it may be */
    /* 0x14 */ s32 near;       /* and how near, seen from above */
    /* 0x18 */ s32 lift;       /* how far it moves along its own upward line */
    /* 0x1C */ Vec3i drift;    /* how it moves once the race is over */
    /* 0x28 */ Xform look;
    u8 looks_back;             /* it is turned round to what comes behind the rider */
} Chase;

/* the one that turns round the start */
typedef struct Orbit {
    /* 0x0 */ s16 angle;
} Orbit;

/* a place to be reached in so many steps; the list of a shot. As on the cartridge. */
typedef struct Key {
    /* 0x0 */ u16 frames;
    /* 0x4 */ Vec3i at;
} Key; /* 0x10 */

typedef struct DemoShot {
    /* 0x0 */ u16 eye_mode;
    /* 0x2 */ u16 aim_mode;
    /* 0x4 */ Key *eye;
    /* 0x8 */ Key *aim;
} DemoShot; /* 0xC */

enum { AIM_FIRST = 0, AIM_KEYS = 1, AIM_THIRD = 2, AIM_SECOND = 3 };

/* a camera that follows a shot */
typedef struct ShotCamera {
    /* 0x00 */ Vec3i eye;
    /* 0x0C */ Vec3i aim;
    /* 0x18 */ Key *eye_key;
    /* 0x1C */ Key *aim_key;
    /* 0x20 */ s16 eye_left;
    /* 0x22 */ s16 aim_left;
    /* 0x24 */ s8 eye_mode;
    /* 0x25 */ s8 aim_mode;
    /* 0x26 */ s8 shot;
} ShotCamera;
TASK_FITS(Chase);
TASK_FITS(Orbit);
TASK_FITS(ShotCamera);

extern Vec3i start_camera_aim_offset;
extern DemoShot demo_shots[];

/* The camera of a view jumps in this tick: nothing is blended with where it was. */
static void CameraJump(s32 view) {
    Race *race;

    race = SceneMemory();
    if (view < race->view_count) {
        DrawCut(&race->worlds[view]);
        DrawCut(&race->skies[view]);
    }
}

/* Puts the camera 0x40 units behind its rider, seen along an angle. */
static void ChasePutBehind(Chase *cam, const Player *p, s32 angle) {
    Vec3i back;
    Vec3i turned;
    Xform turn;

    back.x = back.y = 0;
    back.z = -0x400000;
    TurnY(&turn, angle);
    PointTurn(&back, &turn, &turned);
    cam->eye.x = p->place.x + turned.x;
    cam->eye.y = p->place.y + turned.y;
    cam->eye.z = p->place.z + turned.z;
    CameraJump(cam->view);
}

/* A way of at most so much to either side. */
static s32 StepWithin(s32 way, s32 most) {
    if (way > most) {
        return most;
    }
    if (way < -most) {
        return -most;
    }
    return way;
}

/* Looks at the rider, and moves up along the camera's own upward line. */
static void ChaseLook(Chase *cam, Player *p) {
    XformLookAt(&cam->eye, &p->place, &cam->look);
    cam->look.t.x += (s64)cam->look.m[1][0] * cam->lift / 0x2000;
    cam->look.t.y += (s64)cam->look.m[1][1] * cam->lift / 0x2000;
    cam->look.t.z += (s64)cam->look.m[1][2] * cam->lift / 0x2000;
}

/* Puts the eye on the line to the rider, at so much of its distance. */
static void ChaseScale(Chase *cam, const Player *p, s32 wanted, s32 distance) {
    cam->eye.x = (s32)((s64)(cam->eye.x - p->place.x) * wanted / distance) + p->place.x;
    cam->eye.y = (s32)((s64)(cam->eye.y - p->place.y) * wanted / distance) + p->place.y;
    cam->eye.z = (s32)((s64)(cam->eye.z - p->place.z) * wanted / distance) + p->place.z;
}

/*
 * @routine 8003C170 ChaseCameraInit
 * WHAT IT DOES: Starts the camera behind a rider.
 * HOW: Puts it 0x40 units behind the rider's direction and goes on with ChaseCameraFollow in the same frame.
 * Entry: its work, with the rider and the view. Exit: nothing.
 */
void ChaseCameraInit(Chase *cam) {
    Race *race;

    race = SceneMemory();
    ChasePutBehind(cam, &race->riders[cam->player], race->riders[cam->player].turn);
    cam->far = 0x600000;
    cam->lift = 0x2C0000;
    cam->drift.x = 0x20000;
    cam->drift.y = 0;
    cam->drift.z = 0;
    cam->near = 0x1E0000;
    cam->looks_back = 0;
    TaskRunStep(ChaseCameraFollow);
}

/*
 * @routine 8003C2BC ChaseCameraFollow
 * WHAT IT DOES: Moves the camera behind a rider for a tick and looks through it.
 * HOW: Follows the rider's height by at most 0x4000 a step, keeps its distance between near and far by scaling the line
 *   to the rider, and moves up along its own upward line so that the rider stands low in the picture. It stays 0xA0000
 *   above the ground, and turns round for a rider who looks back. After the goal it draws away sideways.
 * Entry: its work. Exit: nothing.
 */
void ChaseCameraFollow(Chase *cam) {
    Race *race;
    Player *p;
    Vec3i way;
    s32 dx;
    s32 dy;
    s32 dz;
    s32 distance;
    s32 limit; /* the far distance and a little more */
    s32 floor;
    u16 cell;
    u8 looks_back;

    race = SceneMemory();
    if (race->paused != PAUSE_NONE) {
        return;
    }
    p = &race->riders[cam->player];
    if (p->camera_reset != 0) {
        ChasePutBehind(cam, p, p->camera_reset == 2 ? 0x1000 : p->turn);
        p->camera_reset = 0;
    }
    cam->eye.y += StepWithin(p->place.y - cam->eye.y, TickPart(0x4000));
    if (race->results != 0) {
        if (cam->drift.x < 0x20000) {
            cam->drift.x += TickPart(0x1000);
        }
        cam->far += TickEase(0x960000 - cam->far, 32);
        cam->near += TickEase(0x600000 - cam->near, 32);
        PointTurn(&cam->drift, &cam->look, &way);
        cam->eye.x += TickPart(way.x);
        cam->eye.z += TickPart(way.z);
        if (cam->lift != 0x400000) {
            cam->lift += TickEase(0x400000 - cam->lift, 32);
        }
    } else {
        cam->far += TickEase(0x600000 - cam->far, 32);
        if (p->rider_flags & 0x1000) {
            cam->lift += StepWithin(0x1A0000 - cam->lift, TickPart(0x6000));
        } else {
            cam->lift += StepWithin(0x2C0000 - cam->lift, TickPart(0x3000));
        }
    }
    dx = cam->eye.x - p->place.x;
    dz = cam->eye.z - p->place.z;
    distance = SquareRootLong((s64)dx * dx + (s64)dz * dz);
    if (distance < cam->near) {
        if (distance == 0) {
            dz = 1;
            distance = 1;
        }
        cam->eye.x = (s32)((s64)dx * cam->near / distance) + p->place.x;
        cam->eye.z = (s32)((s64)dz * cam->near / distance) + p->place.z;
    }
    dx = cam->eye.x - p->place.x;
    dy = cam->eye.y - p->place.y;
    dz = cam->eye.z - p->place.z;
    distance = SquareRootLong((s64)dx * dx + (s64)dy * dy + (s64)dz * dz);
    limit = cam->far + 0x10000;
    if (limit < distance) {
        ChaseScale(cam, p, limit, distance);
    }
    if (distance < cam->far) {
        ChaseScale(cam, p, cam->far, distance);
    }
    ChaseLook(cam, p);
    if (!(p->rider_flags & 0x200)) {
        cell = GroundFindCell(p, &race->ground, p->ground_cell, &cam->eye);
        floor = GroundHeightGet(&race->ground, cell, &cam->look.t) + 0xA0000;
        if (cam->look.t.y < floor) {
            cam->eye.y += floor - cam->look.t.y;
            ChaseLook(cam, p);
        }
    }
    looks_back = (p->buttons_held & 0x10) && !(p->rider_flags & 0x100);
    if (looks_back) {
        cam->look.m[0][0] = -cam->look.m[0][0];
        cam->look.m[0][1] = -cam->look.m[0][1];
        cam->look.m[0][2] = -cam->look.m[0][2];
        cam->look.m[2][0] = -cam->look.m[2][0];
        cam->look.m[2][1] = -cam->look.m[2][1];
        cam->look.m[2][2] = -cam->look.m[2][2];
        cam->look.t.x = p->place.x;
        cam->look.t.y = p->place.y + 0x300000;
        cam->look.t.z = p->place.z;
    }
    if (looks_back != cam->looks_back) {
        cam->looks_back = looks_back;
        CameraJump(cam->view);
    }
    ViewGroupSetCamera(cam->view + VIEW_GROUP, &cam->look);
    if (NetRaceOn() && cam->view != NetMe()) {
        /* he hears it at his own machine */
    } else if (race->riders[cam->view].in_tunnel == 0) {
        SoundPutEar(&cam->look, cam->view);
    } else {
        SoundPutEarWithEcho(&cam->look, 0x30, cam->view);
    }
}

/*
 * @routine 8003CEC4 ChaseCameraMake
 * WHAT IT DOES: Makes the camera behind a rider.
 * HOW: A task of kind 1 that runs after the riders have moved; the view has the rider's number.
 * Entry: the rider. Exit: nothing.
 */
void ChaseCameraMake(s32 player) {
    Chase *cam;

    cam = TaskStart(ChaseCameraInit, 1, 0, 0xD2);
    if (cam != NULL) {
        cam->player = player;
        cam->view = player;
    }
}

/*
 * @routine 8003CF0C StartCameraInit
 * WHAT IT DOES: Starts the camera that turns round the start.
 * HOW: Clears its angle.
 * Entry: its work. Exit: nothing.
 */
void StartCameraInit(Orbit *cam) {
    cam->angle = 0;
    CameraJump(0);
    TaskRunStep(StartCameraTurn);
}

/*
 * @routine 8003CF40 StartCameraTurn
 * WHAT IT DOES: Turns round the first rider before the start, and ends in a flash of white.
 * HOW: Turns 0x58 a step; the screen goes white at 0x12E8 and comes back at 0x1EF0, when the task ends and the race goes on.
 * Entry: its work. Exit: nothing.
 */
void StartCameraTurn(Orbit *cam) {
    Xform look;
    Xform turn;
    Xform both;
    Vec3i moved;
    Race *race;

    race = SceneMemory();
    look = identity_matrix;
    look.t.y = 0x1E0000;
    look.t.z = 0x870000;
    cam->angle += TickPart(0x58);
    if (cam->angle == 0x12E8) {
        ViewSetFadeColour(race->screen, 0xFF, 0xFF, 0xFF);
        ViewFade(race->screen, 0xFF, 0x20);
    }
    if (cam->angle == 0x1EF0) {
        race->waiting--;
        TaskEnd();
        ViewFade(race->screen, 0, 0x10);
    } else {
        TurnY(&turn, cam->angle + 0x1000);
        turn.t = identity_matrix.t;
        XformJoin(&look, &turn, &both);
        XformJoin(&both, &race->riders->whole, &look);
        PointTurn(&start_camera_aim_offset, &race->riders->whole, &moved);
        look.t.x += moved.x;
        look.t.y += moved.y;
        look.t.z += moved.z;
        ViewGroupSetCamera(VIEW_GROUP, &look);
    }
}

/*
 * @routine 8003D0C8 StartCameraMake
 * WHAT IT DOES: Makes the camera that turns round the start.
 * HOW: A task of kind 1.
 * Entry: nothing. Exit: nothing.
 */
void StartCameraMake(void) {
    TaskStart(StartCameraInit, 1, 0, 0xF0);
}

/*
 * @routine 8003D0F4 DemoShotInit
 * WHAT IT DOES: Starts a shot of a demo.
 * HOW: Takes the shot's two lists, puts the eye and the aim at their first places, and passes over a first place that has no frames.
 * Entry: its work, with the shot's number. Exit: nothing.
 */
void DemoShotInit(ShotCamera *cam) {
    cam->eye_key = demo_shots[cam->shot].eye;
    cam->aim_key = demo_shots[cam->shot].aim;
    cam->eye_mode = demo_shots[cam->shot].eye_mode;
    cam->aim_mode = demo_shots[cam->shot].aim_mode;
    cam->eye = cam->eye_key->at;
    cam->eye_left = cam->eye_key->frames;
    if (cam->eye_left == 0) {
        cam->eye_key++;
        cam->eye_left = cam->eye_key->frames;
    }
    if (cam->aim_key != NULL) {
        cam->aim = cam->aim_key->at;
        cam->aim_left = cam->aim_key->frames;
        if (cam->aim_left == 0) {
            cam->aim_key++;
            cam->aim_left = cam->aim_key->frames;
        }
    }
    CameraJump(0);
    TaskRunStep(DemoShotMove);
}

/*
 * @routine 8003D210 DemoShotMove
 * WHAT IT DOES: Moves the camera of a demo's shot for a step and looks through it.
 * HOW: A demo runs at one tick a step. Goes the part of the way to the next place that the frames left give. The aim goes along its own list or follows one of the first three riders.
 * Entry: its work. Exit: nothing.
 */
void DemoShotMove(ShotCamera *cam) {
    Race *race;
    Xform look;

    race = SceneMemory();
    if (cam->eye_mode == 0) {
        cam->eye.x += (cam->eye_key->at.x - cam->eye.x) / cam->eye_left;
        cam->eye.y += (cam->eye_key->at.y - cam->eye.y) / cam->eye_left;
        cam->eye.z += (cam->eye_key->at.z - cam->eye.z) / cam->eye_left;
        if (--cam->eye_left == 0) {
            cam->eye_key++;
            cam->eye_left = cam->eye_key->frames;
        }
    }
    switch (cam->aim_mode) {
    case AIM_FIRST:
        cam->aim = race->riders[0].place;
        cam->aim.y += 0x200000;
        break;
    case AIM_KEYS:
        cam->aim.x += (cam->aim_key->at.x - cam->aim.x) / cam->aim_left;
        cam->aim.y += (cam->aim_key->at.y - cam->aim.y) / cam->aim_left;
        cam->aim.z += (cam->aim_key->at.z - cam->aim.z) / cam->aim_left;
        if (--cam->aim_left == 0) {
            cam->aim_key++;
            cam->aim_left = cam->aim_key->frames;
        }
        break;
    case AIM_THIRD:
        cam->aim = race->riders[2].place;
        cam->aim.y += 0x200000;
        break;
    case AIM_SECOND:
        cam->aim = race->riders[1].place;
        cam->aim.y += 0x200000;
        break;
    }
    XformLookAt(&cam->eye, &cam->aim, &look);
    ViewGroupSetCamera(VIEW_GROUP, &look);
    if (race->riders->in_tunnel == 0) {
        SoundPutEar(&look, 0);
    } else {
        SoundPutEarWithEcho(&look, 0x30, 0);
    }
}

/*
 * @routine 8003D51C DemoShotMake
 * WHAT IT DOES: Makes the camera for a shot of a demo.
 * HOW: A task of kind 0 with the id 2, by which the last one is ended.
 * Entry: the shot's number. Exit: nothing.
 */
void DemoShotMake(s32 shot) {
    ShotCamera *cam;

    cam = TaskStart(DemoShotInit, 0, 2, 0xF0);
    if (cam != NULL) {
        cam->shot = shot;
    }
}
