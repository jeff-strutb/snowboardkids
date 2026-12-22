/* The cameras of the race: the one behind a rider, the one that turns round
 * the start, and the ones that follow a list of places in a demo. */
#include "sbk2.h"

/* a view of the frame: what part of the screen it covers and what is drawn into it */
typedef struct View {
    s32 pad000[0x76];
} View; /* 0x1D8 */

/* the memory of the race's scene */
typedef struct Race {
    /* 0x00 */ View *screen;       /* the whole screen */
    /* 0x04 */ View *panels;       /* one view for each person playing: the display, */
    /* 0x08 */ View *worlds;       /* the course, */
    /* 0x0C */ View *skies;        /* and what lies behind it */
    /* 0x10 */ Player *players;
    /* 0x14 */ u8 *snapshots;      /* the demo's riders as they were at its cuts */
    /* 0x18 */ void *pad18;
    /* 0x1C */ void *pad1C;
    /* 0x20 */ void *pad20;
    /* 0x24 */ s32 pad24;
    /* 0x28 */ u8 *pad28;
    /* 0x2C */ s32 pad2C;
    /* 0x30 */ void *ground[5];
    /* 0x44 */ u8 *pad44;
    /* 0x48 */ u8 *pad48;
    /* 0x4C */ s32 timer;
    /* 0x50 */ u32 frame;
    /* 0x54 */ s32 pad54;
    /* 0x58 */ s16 pad58;
    /* 0x5A */ u8 targets_hit;
    /* 0x5B */ u8 pad5B;
    /* 0x5C */ u8 course;
    /* 0x5D */ u8 view_count;
    /* 0x5E */ u8 rider_count;
    /* 0x5F */ u8 human_count;
    /* 0x60 */ u8 pad60;
    /* 0x61 */ u8 demo_ends;
    /* 0x62 */ u8 pad62;
    /* 0x63 */ u8 pad63;
    /* 0x64 */ u8 order[4];
    /* 0x68 */ u8 pad68[0xC];
    /* 0x74 */ u8 last_lap;
    /* 0x75 */ u8 pad75;
    /* 0x76 */ u8 paused;
    /* 0x77 */ u8 choice;
    /* 0x78 */ s8 pad78;
    /* 0x79 */ u8 waiting;
    /* 0x7A */ u8 mode;
    /* 0x7B */ u8 over;
    /* 0x7C */ u8 results;
    /* 0x7D */ u8 lost;
    /* 0x7E */ u8 pad7E;
    /* 0x7F */ u8 demo;
    /* 0x80 */ u8 pad80[2];
    /* 0x82 */ u8 snapshot;
    /* 0x83 */ u8 pad83;
    /* 0x84 */ u8 pad84;
    /* 0x85 */ u8 shot;
    /* 0x86 */ u8 boss;
    /* 0x87 */ u8 pad87;
} Race; /* 0x88 */

enum { WORLD_VIEW = 0x64 }; /* the first of the views the course is drawn into */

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
} Chase;

/* the one that turns round the start */
typedef struct Orbit {
    /* 0x0 */ s16 angle;
} Orbit;

/* a place to be reached in so many frames; the list of a shot */
typedef struct Key {
    /* 0x0 */ u16 frames;
    /* 0x4 */ Vec3i at;
} Key; /* 0x10 */

typedef struct Shot {
    /* 0x0 */ u16 eye_mode;
    /* 0x2 */ u16 aim_mode;
    /* 0x4 */ Key *eye;
    /* 0x8 */ Key *aim;
} Shot; /* 0xC */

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

#define BODY(p) ((Xform *)((u8 *)(p) + 0x950)) /* where the rider's figure is and how it is turned */

extern Vec3i start_camera_aim_offset;
extern Shot demo_shots[];
extern Xform identity_matrix; /* no turn and no move */

void *TaskStart();
void TaskSetStep();
void TaskRunStep();
void TaskEnd(void);
s32 SquareRootLong(s64 square);
void SoundPutEar(void *look, s8 view);
void SoundPutEarWithEcho(void *look, s32 share, s8 view);
u16 GroundFindCell(Player *p, void *ground, u16 cell, Vec3i *at);
s32 GroundHeightGet(void *ground, u16 cell, Vec3i *at, s32 above);
void TurnY(Xform *turn, u16 angle);
void XformJoin(void *a, void *b, void *both);
void PointTurn(void *v, void *turn, Vec3i *turned);
void XformLookAt(Vec3i *eye, void *aim, Xform *look);
void ViewGroupSetCamera(u16 view, Xform *look);
void ViewFade();
void ViewSetFadeColour();
void ChaseCameraFollow(Chase *cam);
void StartCameraTurn(Orbit *cam);
void DemoShotMove(ShotCamera *cam);

/*
 * @routine 8003C170 ChaseCameraInit
 * WHAT IT DOES: Starts the camera behind a rider.
 * HOW: Puts it 0x40 units behind the rider's direction and goes on with ChaseCameraFollow in the same frame.
 * Entry: its work, with the rider and the view. Exit: nothing.
 */
void ChaseCameraInit(Chase *cam) {
    Race *race;
    Vec3i back;
    Vec3i turned;
    Xform turn;

    race = SceneMemory();
    back.x = back.y = 0;
    back.z = -0x400000;
    TurnY(&turn, race->players[cam->player].turn);
    PointTurn(&back, &turn, &turned);
    cam->eye.x = race->players[cam->player].place_x + turned.x;
    cam->eye.y = race->players[cam->player].place_y + turned.y;
    cam->eye.z = race->players[cam->player].place_z + turned.z;
    cam->far = 0x600000;
    cam->drift.x = 0x20000;
    cam->lift = 0x2C0000;
    cam->drift.y = 0;
    cam->drift.z = 0;
    cam->near = 0x1E0000;
    TaskRunStep(ChaseCameraFollow);
}

/*
 * @routine 8003C2BC ChaseCameraFollow
 * WHAT IT DOES: Moves the camera behind a rider for a frame and looks through it.
 * HOW: Follows the rider's height by at most 0x4000 a frame, keeps its distance between near and far by scaling the line
 *   to the rider, and moves up along its own upward line so that the rider stands low in the picture. It stays 0xA0000
 *   above the ground, and turns round for a rider who looks back. After the goal it draws away sideways.
 * Entry: its work. Exit: nothing.
 */
void ChaseCameraFollow(Chase *cam) {
    Race *race;
    Xform turn;
    Vec3i back;
    Vec3i turned;
    s32 dx;
    s32 dy;
    s32 dz;
    s32 near;
    s32 limit; /* the far distance and a little more */
    s32 far;
    s32 distance;
    s32 floor;
    s32 step;
    u16 cell;

    race = SceneMemory();
    if (race->paused == 0) {
        if ((u8)race->players[cam->player].camera_reset != 0) {
            back.x = back.y = 0;
            back.z = -0x400000;
            if ((u8)race->players[cam->player].camera_reset == 2) {
                TurnY(&turn, 0x1000);
            } else {
                TurnY(&turn, race->players[cam->player].turn);
            }
            PointTurn(&back, &turn, &turned);
            cam->eye.x = race->players[cam->player].place_x + turned.x;
            cam->eye.y = race->players[cam->player].place_y + turned.y;
            cam->eye.z = race->players[cam->player].place_z + turned.z;
            race->players[cam->player].camera_reset = 0;
        }
        dy = race->players[cam->player].place_y - cam->eye.y;
        if (dy > 0x4000) {
            dy = 0x4000;
        }
        if (dy < -0x4000) {
            dy = -0x4000;
        }
        cam->eye.y += dy;
        if (race->results != 0) {
            if (cam->drift.x < 0x20000) {
                cam->drift.x += 0x1000;
            }
            cam->far += (0x960000 - cam->far) / 32;
            cam->near += (0x600000 - cam->near) / 32;
            PointTurn(&cam->drift, &cam->look, &back);
            cam->eye.x += back.x;
            cam->eye.z += back.z;
            if (cam->lift != 0x400000) {
                cam->lift += (0x400000 - cam->lift) / 32;
            }
        } else {
            cam->far += (0x600000 - cam->far) / 32;
            if (race->players[cam->player].rider_flags & 0x1000) {
                step = 0x1A0000 - cam->lift;
                if (step > 0x6000) {
                    step = 0x6000;
                }
                if (step < -0x6000) {
                    step = -0x6000;
                }
                cam->lift += step;
            } else {
                step = 0x2C0000 - cam->lift;
                if (step > 0x3000) {
                    step = 0x3000;
                }
                if (step < -0x3000) {
                    step = -0x3000;
                }
                cam->lift += step;
            }
        }
        dx = cam->eye.x - race->players[cam->player].place_x;
        dz = cam->eye.z - race->players[cam->player].place_z;
        distance = SquareRootLong((s64)dx * dx + (s64)dz * dz);
        near = cam->near;
        if (distance < near) {
            if (distance == 0) {
                dz = 1;
                distance = 1;
            }
            dx = (s64)dx * near / distance;
            dz = (s64)dz * near / distance;
            cam->eye.x = dx + race->players[cam->player].place_x;
            cam->eye.z = dz + race->players[cam->player].place_z;
        }
        dx = cam->eye.x - race->players[cam->player].place_x;
        dy = cam->eye.y - race->players[cam->player].place_y;
        dz = cam->eye.z - race->players[cam->player].place_z;
        distance = SquareRootLong((s64)dx * dx + (s64)dy * dy + (s64)dz * dz);
        limit = cam->far + 0x10000;
        if (limit < distance) {
            dx = (s64)dx * limit / distance;
            dy = (s64)dy * limit / distance;
            dz = (s64)dz * limit / distance;
            cam->eye.x = dx + race->players[cam->player].place_x;
            cam->eye.y = dy + race->players[cam->player].place_y;
            cam->eye.z = dz + race->players[cam->player].place_z;
        }
        far = cam->far;
        if (distance < far) {
            dx = (s64)dx * far / distance;
            dy = (s64)dy * far / distance;
            dz = (s64)dz * far / distance;
            cam->eye.x = dx + race->players[cam->player].place_x;
            cam->eye.y = dy + race->players[cam->player].place_y;
            cam->eye.z = dz + race->players[cam->player].place_z;
        }
        XformLookAt(&cam->eye, &race->players[cam->player].place_x, &cam->look);
        dx = (s64)cam->look.m[1][0] * cam->lift / 0x2000;
        dy = (s64)cam->look.m[1][1] * cam->lift / 0x2000;
        dz = (s64)cam->look.m[1][2] * cam->lift / 0x2000;
        cam->look.t.x += dx;
        cam->look.t.y += dy;
        cam->look.t.z += dz;
        if (!(race->players[cam->player].rider_flags & 0x200)) {
            cell = GroundFindCell(&race->players[cam->player], race->ground, race->players[cam->player].ground_cell, &cam->eye);
            floor = GroundHeightGet(race->ground, cell, &cam->look.t, 0x100000) + 0xA0000;
            if (cam->look.t.y < floor) {
                cam->eye.y += floor - cam->look.t.y;
                XformLookAt(&cam->eye, &race->players[cam->player].place_x, &cam->look);
                dx = (s64)cam->look.m[1][0] * cam->lift / 0x2000;
                dy = (s64)cam->look.m[1][1] * cam->lift / 0x2000;
                dz = (s64)cam->look.m[1][2] * cam->lift / 0x2000;
                cam->look.t.x += dx;
                cam->look.t.y += dy;
                cam->look.t.z += dz;
            }
        }
        if ((race->players[cam->player].buttons_held & 0x10) && !(race->players[cam->player].rider_flags & 0x100)) {
            cam->look.m[0][0] = -cam->look.m[0][0];
            cam->look.m[0][1] = -cam->look.m[0][1];
            cam->look.m[0][2] = -cam->look.m[0][2];
            cam->look.m[2][0] = -cam->look.m[2][0];
            cam->look.m[2][1] = -cam->look.m[2][1];
            cam->look.m[2][2] = -cam->look.m[2][2];
            cam->look.t.x = race->players[cam->player].place_x;
            cam->look.t.y = race->players[cam->player].place_y + 0x300000;
            cam->look.t.z = race->players[cam->player].place_z;
        }
        ViewGroupSetCamera(cam->view + WORLD_VIEW, &cam->look);
        turn.t = *(Vec3i *)&race->players[cam->player].place_x;
        if ((u8)race->players[cam->view].ground_echo == 0) {
            SoundPutEar(&cam->look, cam->view);
        } else {
            SoundPutEarWithEcho(&cam->look, 0x30, cam->view);
        }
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
    SceneMemory();
    cam->angle = 0;
    TaskRunStep(StartCameraTurn);
}

/*
 * @routine 8003CF40 StartCameraTurn
 * WHAT IT DOES: Turns round the first rider before the start, and ends in a flash of white.
 * HOW: Turns 0x58 a frame; the screen goes white at 0x12E8 and comes back at 0x1EF0, when the task ends and the race goes on.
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
    cam->angle += 0x58;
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
        XformJoin(&both, BODY(race->players), &look);
        PointTurn(&start_camera_aim_offset, BODY(race->players), &moved);
        look.t.x += moved.x;
        look.t.y += moved.y;
        look.t.z += moved.z;
        ViewGroupSetCamera(WORLD_VIEW, &look);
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
    TaskRunStep(DemoShotMove);
}

/*
 * @routine 8003D210 DemoShotMove
 * WHAT IT DOES: Moves the camera of a demo's shot for a frame and looks through it.
 * HOW: Goes the part of the way to the next place that the frames left give. The aim goes along its own list or follows one of the first three riders.
 * Entry: its work. Exit: nothing.
 */
void DemoShotMove(ShotCamera *cam) {
    Race *race;
    Xform look;
    Vec3i spare; /* never used */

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
        memcpy(&cam->aim, &race->players[0].place_x, sizeof(Vec3i));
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
        memcpy(&cam->aim, &race->players[2].place_x, sizeof(Vec3i));
        cam->aim.y += 0x200000;
        break;
    case AIM_SECOND:
        memcpy(&cam->aim, &race->players[1].place_x, sizeof(Vec3i));
        cam->aim.y += 0x200000;
        break;
    }
    XformLookAt(&cam->eye, &cam->aim, &look);
    ViewGroupSetCamera(WORLD_VIEW, &look);
    if ((u8)race->players->ground_echo == 0) {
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
