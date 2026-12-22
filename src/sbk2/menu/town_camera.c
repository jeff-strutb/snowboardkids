/* The town's camera: it stands in the middle and turns after the walker. */
#include "sbk2.h"

typedef struct Camera {
    /* 0x00 */ s32 pad00;
    /* 0x04 */ u8 pad04[0xD6];
    /* 0xDA */ u16 id;
    /* 0xDC */ u8 padDC[0xFC];
} Camera; /* 0x1D8 */
/* the town's own memory */
typedef struct Town {
    /* 0x000 */ Camera camera;
    /* 0x1D8 */ Camera front;     /* for what is drawn over it */
    /* 0x3B0 */ Xform figure;     /* where the walker stands and how he is turned */
    /* 0x3D0 */ Vec3i figure_at;
    /* 0x3DC */ void *letters;
    /* 0x3E0 */ void *window;
    /* 0x3E4 */ void *pad3E4;
    /* 0x3E8 */ s16 pad3E8;
    /* 0x3EC */ s32 x;
    /* 0x3F0 */ s32 z;
    /* 0x3F4 */ s16 turn;         /* the way round the town, seen from its middle */
    /* 0x3F8 */ s32 radius;       /* and how far from it */
    /* 0x3FC */ u16 face;
    /* 0x3FE */ s16 body_radius;
    /* 0x400 */ u8 motion;
    /* 0x401 */ u8 motion_done;
    /* 0x402 */ u8 pad402;
    /* 0x403 */ u8 look;
    /* 0x404 */ u8 turning;       /* he turns about on the spot */
    /* 0x405 */ u8 pad405[3];
    /* 0x408 */ s32 person_x[2];  /* the people who stand in the way */
    /* 0x410 */ s32 person_z[2];
    /* 0x418 */ s16 person_radius[2];
    /* 0x41C */ s32 person_count;
    /* 0x420 */ u8 pad420[4];
    /* 0x424 */ u8 at_door;
    /* 0x425 */ u8 door;
    /* 0x426 */ u8 speed;
    /* 0x427 */ u8 leaving;       /* the door and 1, 0xFF for out at one of the two ends */
    /* 0x428 */ u8 pad428;
    /* 0x429 */ u8 wait;
    /* 0x42A */ u8 pad42A;
    /* 0x42B */ u8 talks_to;
    /* 0x42C */ u8 pad42C[2];
    /* 0x42E */ u8 pad42E;
} Town; /* 0x430 */

typedef struct TownCamera {
    /* 0x00 */ Xform back;   /* how far it stands off */
    /* 0x20 */ s32 x;
    /* 0x24 */ s32 y;
    /* 0x28 */ s32 z;
    /* 0x2C */ s32 turn_x;
    /* 0x30 */ s16 turn_y;
    /* 0x32 */ s16 turn;     /* round the town */
    /* 0x34 */ u8 pad34[4];
    /* 0x38 */ s16 text_x;
    /* 0x3A */ s16 text_y;
    /* 0x3C */ s16 text_palette;
    /* 0x40 */ char *text;
    /* 0x44 */ char text_room[4];
} TownCamera;

#define FULL_TURN 0x2000
#define TURN_STEP 0x100
#define TURN_MOST 0x65F

extern Xform identity_matrix; /* not turned, at the middle */

void TownCameraUpdate(TownCamera *camera);
s32 NumberSize(s32 value);
void SoundAddEar();
void TaskSetStep();
void XformJoin();
void XformOrbit();
void ViewGroupSetCamera(u16 camera, void *view);

/*
 * @routine 80018A90 TownCameraStart
 * WHAT IT DOES: Sets the town's camera up.
 * HOW: Turned to where the walker is, with a turn between minus and plus half a round.
 * Entry: the task's work. Exit: nothing.
 */
void TownCameraStart(TownCamera *camera) {
    Xform turned;
    Xform view;
    Town *town = SceneMemory();

    camera->x = 0;
    camera->y = 0x200000;
    camera->z = 0;
    camera->back = identity_matrix;
    camera->back.t.x = 0;
    camera->back.t.y = 0;
    camera->back.t.z = 0x280000;
    camera->turn_x = 0;
    camera->turn_y = 0;
    camera->turn = town->turn;
    if (camera->turn > FULL_TURN / 2) {
        camera->turn -= FULL_TURN;
    }
    camera->text_x = -136;
    camera->text_y = -96;
    camera->text_palette = 0;
    camera->text = camera->text_room;
    XformOrbit(&turned, camera->x, camera->y, camera->z, camera->turn_x, camera->turn_y, camera->turn);
    XformJoin(&camera->back, &turned, &view);
    ViewGroupSetCamera(town->camera.id, &view);
    TaskSetStep(TownCameraUpdate);
}

/*
 * @routine 80018B90 TownCameraUpdate
 * WHAT IT DOES: Turns the town's camera after the walker.
 * HOW: A 32nd of a round each frame while he is that far off, and never past the two ends of the town. The sounds hear from there too.
 * Entry: the task's work. Exit: nothing.
 */
void TownCameraUpdate(TownCamera *camera) {
    Xform turned;
    Xform view;
    Town *town = SceneMemory();
    s16 turn;
    s16 apart;

    turn = town->turn;
    if (turn > FULL_TURN / 2) {
        turn -= FULL_TURN;
    }
    apart = NumberSize(turn - camera->turn);
    if (apart >= TURN_STEP) {
        if (turn >= camera->turn) {
            camera->turn = turn - TURN_STEP;
        } else {
            camera->turn = turn + TURN_STEP;
        }
    }
    if (camera->turn > TURN_MOST) {
        camera->turn = TURN_MOST;
    } else if (camera->turn < -TURN_MOST) {
        camera->turn = -TURN_MOST;
    }
    XformOrbit(&turned, camera->x, camera->y, camera->z, camera->turn_x, camera->turn_y, camera->turn);
    XformJoin(&camera->back, &turned, &view);
    SoundAddEar(&view);
    ViewGroupSetCamera(town->camera.id, &view);
}

/*
 * @routine 80018C9C TownCameraNothing
 * WHAT IT DOES: Nothing. Nothing is known to reach it.
 * HOW: Empty.
 * Entry: nothing. Exit: nothing.
 */
void TownCameraNothing(void) {
}
