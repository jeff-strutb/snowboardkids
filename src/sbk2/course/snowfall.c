/* The snow that falls round each camera. */
#include "sbk2.h"

/* a view of the frame: what part of the screen it covers and what is drawn into it */
typedef struct View {
    /* 0x000 */ s32 pad000[0x4D];
    /* 0x134 */ Vec3i eye;
    /* 0x140 */ s32 pad140[0x26];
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

/* a picture that stands in the course: its corners, its place, and what part of which sheet it shows */
typedef struct Sprite {
    /* 0x00 */ void *quad;
    /* 0x04 */ Vec3i at;
    /* 0x10 */ s32 pad10;
    /* 0x14 */ s32 pad14;
    /* 0x18 */ u8 pad18;
    /* 0x19 */ u8 pad19;
    /* 0x1A */ u8 alpha;
    /* 0x1B */ u8 pad1B[5];
} Sprite; /* 0x20 */

enum { FALL_SIZE = 0x2000000, FALL_HALF = 0x1000000 }; /* the cube of snow, 512 units wide */

typedef struct Flake {
    /* 0x00 */ Sprite sprite;
    /* 0x20 */ Vec3i in_cube;
    /* 0x2C */ Vec3i speed;
} Flake; /* 0x38 */

typedef struct Snowfall {
    /* 0x00 */ void *sheet;
    /* 0x04 */ Flake *flakes;
    /* 0x08 */ View *view;
    /* 0x0C */ Vec3i last_eye;
    /* 0x18 */ s16 view_id;
    /* 0x1A */ s16 count;
    /* 0x1C */ u8 pauses;
} Snowfall;

extern u8 snowflake_quad[];

void *TaskStart();
void TaskRunStep();
void TaskSetEnd();
void *CourseLoadSecondFile();
void WorldPictureSetFrame();
void WorldPictureShow();
u8 RandomNext(void);
void SnowfallStrew(Snowfall *snow);
void SnowfallRun(Snowfall *snow);
void SnowfallFree(Snowfall *snow);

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
        snow->flakes[i].sprite.quad = snowflake_quad;
    }
    snow->last_eye = snow->view->eye;
    TaskRunStep(SnowfallRun);
}

/*
 * @routine 8004119C SnowfallRun
 * WHAT IT DOES: Lets the snow of one view fall for a frame and draws it.
 * HOW: The flakes live in a cube round the camera. The camera's own way is taken off their place, and the place is cut to the cube's size, so
 *   that a flake that leaves on one side comes back on the other. One that reaches the bottom starts again at the top elsewhere.
 * Entry: its work. Exit: nothing.
 */
void SnowfallRun(Snowfall *snow) {
    s32 i;
    s32 moving;

    moving = 1;
    for (i = 0; i < snow->count; i++) {
        if (snow->pauses != 0) {
            if (((Race *)SceneMemory())->paused != 0) {
                moving = 0;
            }
        }
        if (moving) {
            snow->flakes[i].in_cube.x += snow->flakes[i].speed.x;
            snow->flakes[i].in_cube.y += snow->flakes[i].speed.y;
            if (snow->flakes[i].in_cube.y < 0) {
                snow->flakes[i].in_cube.x = RandomNext() << 17;
                snow->flakes[i].in_cube.y = FALL_SIZE;
                snow->flakes[i].in_cube.z = RandomNext() << 17;
                snow->flakes[i].speed.y = -0x40000 - (RandomNext() << 8);
            }
        }
        snow->flakes[i].in_cube.x -= snow->view->eye.x - snow->last_eye.x;
        snow->flakes[i].in_cube.x &= FALL_SIZE - 1;
        snow->flakes[i].in_cube.z -= snow->view->eye.z - snow->last_eye.z;
        snow->flakes[i].in_cube.z &= FALL_SIZE - 1;
        snow->flakes[i].sprite.at.x = snow->flakes[i].in_cube.x - FALL_HALF + snow->view->eye.x;
        snow->flakes[i].sprite.at.y = snow->flakes[i].in_cube.y - FALL_HALF + snow->view->eye.y;
        snow->flakes[i].sprite.at.z = snow->flakes[i].in_cube.z - FALL_HALF + snow->view->eye.z;
        WorldPictureShow(snow->view_id, &snow->flakes[i].sprite);
    }
    snow->last_eye = snow->view->eye;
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
            snow->view = &race->worlds[snow->view_id];
            switch (race->view_count) {
            case 1:
                snow->count = 100;
                break;
            case 2:
                snow->count = 50;
                break;
            case 3:
            case 4:
            default:
                snow->count = 25;
                break;
            }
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
