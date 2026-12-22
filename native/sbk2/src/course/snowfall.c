/* The snow that falls round each camera. */
#include "course_things.h"

enum { FALL_SIZE = 0x2000000, FALL_HALF = 0x1000000 }; /* the cube of snow, 512 units wide */
enum { CAMERA_JUMP = 0x400000 };    /* a way up or down that a camera does not go in a tick, but by a cut */

typedef struct Flake {
    /* 0x00 */ WorldPicture sprite;
    /* 0x20 */ Vec3i in_cube;
    /* 0x2C */ Vec3i speed;
} Flake; /* 0x38 */

typedef struct Snowfall {
    /* 0x00 */ const SpriteSheet *sheet;
    /* 0x04 */ Flake *flakes;
    /* 0x08 */ View *view;
    /* 0x0C */ Vec3i last_eye;
    /* 0x18 */ s16 view_id;
    /* 0x1A */ s16 count;
    /* 0x1C */ u8 pauses;
} Snowfall;
TASK_FITS(Snowfall);

extern Vtx snowflake_quad[4];

/*
 * @routine 80041010 SnowfallInit
 * WHAT IT DOES: Starts the snow of one view.
 * HOW: Loads the sheet of course 11 and takes memory for the flakes.
 * Entry: its work, with the count. Exit: nothing.
 */
void SnowfallInit(Snowfall *snow) {
    snow->sheet = CourseLoadSecondFile(0xB);
    snow->flakes = TaskGetBlock(snow->count * sizeof(Flake));
    TaskSetEnd(SnowfallFree);
    TaskRunStep(SnowfallStrew);
}

/*
 * @routine 8004106C SnowfallStrew
 * WHAT IT DOES: Strews the flakes about.
 * HOW: Each gets a place in the cube and a speed of its own down, by chance; all drift the same way.
 * Entry: its work. Exit: nothing.
 */
void SnowfallStrew(Snowfall *snow) {
    s32 i;

    for (i = 0; i < snow->count; i++) {
        snow->flakes[i].in_cube.x = RandomNext() << 17;
        snow->flakes[i].in_cube.y = RandomNext() << 17;
        snow->flakes[i].in_cube.z = RandomNext() << 17;
        snow->flakes[i].speed.x = 0x40000;
        snow->flakes[i].speed.y = -(RandomNext() << 8) - 0x40000;
        snow->flakes[i].speed.z = 0;
        WorldPictureSetFrame(&snow->flakes[i].sprite, snow->sheet, 0);
        snow->flakes[i].sprite.corners = snowflake_quad;
    }
    snow->last_eye = snow->view->camera.t;
    TaskRunStep(SnowfallRun);
}

/*
 * @routine 8004119C SnowfallRun
 * WHAT IT DOES: Lets the snow of one view fall and draws it.
 * HOW: The flakes live in a cube round the camera, so they are on every side of it, however wide the view is. The
 *   camera's own way is taken off their place, and the place is cut to the cube's size, so that a flake that leaves on
 *   one side comes back on the other. One that reaches the bottom starts again at the top elsewhere. Up and down the
 *   cube goes with the camera.
 * Entry: its work. Exit: nothing.
 */
void SnowfallRun(Snowfall *snow) {
    Flake *flake;
    Vec3i eye;
    s32 across;
    s32 along;
    s32 up;
    s32 moving;
    s32 i;

    moving = 1;
    if (snow->pauses != 0 && ((Race *)SceneMemory())->paused != 0) {
        moving = 0;
    }
    eye = snow->view->camera.t;
    up = eye.y - snow->last_eye.y;
    for (i = 0; i < snow->count; i++) {
        flake = &snow->flakes[i];
        if (moving) {
            flake->in_cube.x += TickPart(flake->speed.x);
            flake->in_cube.y += TickPart(flake->speed.y);
            if (TickLast() && flake->in_cube.y < 0) {
                flake->in_cube.x = RandomNext() << 17;
                flake->in_cube.y = FALL_SIZE;
                flake->in_cube.z = RandomNext() << 17;
                flake->speed.y = -0x40000 - (RandomNext() << 8);
                DrawCut(&flake->sprite);
            }
        }
        across = flake->in_cube.x - (eye.x - snow->last_eye.x);
        along = flake->in_cube.z - (eye.z - snow->last_eye.z);
        flake->in_cube.x = across & (FALL_SIZE - 1);
        flake->in_cube.z = along & (FALL_SIZE - 1);
        if (flake->in_cube.x != across || flake->in_cube.z != along || up > CAMERA_JUMP || up < -CAMERA_JUMP) {
            DrawCut(&flake->sprite);
        }
        flake->sprite.at.x = flake->in_cube.x - FALL_HALF + eye.x;
        flake->sprite.at.y = flake->in_cube.y - FALL_HALF + eye.y;
        flake->sprite.at.z = flake->in_cube.z - FALL_HALF + eye.z;
        WorldPictureShow(snow->view_id, &flake->sprite);
    }
    snow->last_eye = eye;
}

/*
 * @routine 800413E0 SnowfallFree
 * WHAT IT DOES: Gives the memory of a view's snow back when it ends.
 * HOW: The sheet and the flakes.
 * Entry: its work. Exit: nothing.
 */
void SnowfallFree(Snowfall *snow) {
    snow->sheet = BlockFree(snow->sheet);
    snow->flakes = BlockFree(snow->flakes);
}

/*
 * @routine 80041418 SnowfallMakeForRace
 * WHAT IT DOES: Makes the snow of a race, one task for each view.
 * HOW: 100 flakes for one view, 50 for each of two, 25 for each of more.
 * Entry: nothing. Exit: nothing.
 */
void SnowfallMakeForRace(void) {
    Race *race;
    Snowfall *snow;
    s32 i;

    race = SceneMemory();
    for (i = 0; i < race->view_count; i++) {
        snow = TaskStart(SnowfallInit, 0, 0, 0xF0);
        if (snow != NULL) {
            snow->view_id = i;
            snow->view = &race->worlds[i];
            snow->count = race->views_shown == 1 ? 100 : race->views_shown == 2 ? 50 : 25;
            snow->pauses = 1;
        }
    }
}

/*
 * @routine 80041518 SnowfallMakeForScene
 * WHAT IT DOES: Makes the snow of a scene that is no race.
 * HOW: 100 flakes that no pause stops, in view 0.
 * Entry: the view whose camera it falls round. Exit: nothing.
 */
void SnowfallMakeForScene(View *view) {
    Snowfall *snow;

    snow = TaskStart(SnowfallInit, 0, 0, 0xF0);
    if (snow != NULL) {
        snow->view_id = 0;
        snow->view = view;
        snow->count = 100;
        snow->pauses = 0;
    }
}
