/* The town's camera: it stands in the middle and turns after the walker. */
#include "sbk2.h"
#include "town.h"

typedef struct TownCamera {
    /* 0x00 */ Xform back;   /* how far it stands off */
    /* 0x20 */ s32 x;
    /* 0x24 */ s32 y;
    /* 0x28 */ s32 z;
    /* 0x2C */ s32 turn_x;
    /* 0x30 */ s16 turn_y;
    /* 0x32 */ s16 turn;     /* round the town */
    /* 0x38 */ s16 text_x;
    /* 0x3A */ s16 text_y;
    /* 0x3C */ s16 text_palette;
    /* 0x40 */ char *text;
    /* 0x44 */ char text_room[4];
} TownCamera;
TASK_FITS(TownCamera);

#define FULL_TURN 0x2000
#define TURN_STEP 0x100
#define TURN_MOST 0x65F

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
    ViewGroupSetCamera(town->camera.group, &view);
    DrawCut(&town->camera);
    TaskSetStep(TownCameraUpdate);
}

/*
 * @routine 80018B90 TownCameraUpdate
 * WHAT IT DOES: Turns the town's camera after the walker.
 * HOW: It stays at most a 32nd of a round behind him, and never goes past the two ends of the town. The sounds hear from there too.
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
    ViewGroupSetCamera(town->camera.group, &view);
}

/*
 * @routine 80018C9C TownCameraNothing
 * WHAT IT DOES: Nothing. Nothing is known to reach it.
 * HOW: Empty.
 * Entry: nothing. Exit: nothing.
 */
void TownCameraNothing(void) {
}
