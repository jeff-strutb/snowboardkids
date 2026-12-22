/* What the walker bumps into in the town: two round things that stand there
 * and the people. */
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

typedef struct TownWalk {
    /* 0x00 */ u8 pad00[0x4C];
    /* 0x4C */ s32 radius; /* how far he is from the town's middle */
} TownWalk;

typedef struct Obstacle { s16 x, z, radius; } Obstacle;

#define OBSTACLE_COUNT 2

extern Obstacle town_obstacles[OBSTACLE_COUNT];

s32 Sine();
s32 Cosine();
s32 SquareRootLong(s64 square);
s32 LengthFlat();
s32 DirectionBetween();

/*
 * @routine 80019510 TownObstacleFind
 * WHAT IT DOES: Tells whether a place in the town is inside one of the things that stand there.
 * HOW: Compares its distance from each one's middle with both radii together.
 * Entry: the place, the radius of who stands on it. Exit: the thing's number from 1 on, or 0.
 */
s32 TownObstacleFind(s32 x, s32 z, s16 body_radius) {
    s32 i;
    s32 dx;
    s32 dz;

    SceneMemory();
    for (i = 0; i < OBSTACLE_COUNT; i++) {
        dx = x - (*&town_obstacles[i].x << 16);
        dz = z - (*&town_obstacles[i].z << 16);
        if (SquareRootLong((s64)dx * dx + (s64)dz * dz) < (*&town_obstacles[i].radius + body_radius) << 16) {
            return i + 1;
        }
    }
    return 0;
}

/*
 * @routine 8001960C TownObstaclePush
 * WHAT IT DOES: Pushes a place out of the thing it is inside of.
 * HOW: To the thing's edge, along the line from its middle.
 * Entry: the place, the radius of who stands on it, the thing's number from 1 on. Exit: nothing.
 */
void TownObstaclePush(Vec3i *at, s16 body_radius, s32 hit) {
    s16 turn;
    s32 radius;
    s32 x;
    s32 z;

    SceneMemory();
    hit--;
    turn = DirectionBetween(*&town_obstacles[hit].x << 16, *&town_obstacles[hit].z << 16, at->x, at->z);
    radius = (*&town_obstacles[hit].radius + body_radius) << 16;
    x = Sine(turn) * -(radius >> 8) / 0x2000 * 0x100;
    z = Cosine(turn) * -(radius >> 8) / 0x2000 * 0x100;
    x += *&town_obstacles[hit].x << 16;
    z += *&town_obstacles[hit].z << 16;
    at->x = x;
    at->z = z;
}

/*
 * @routine 8001974C TownPersonFind
 * WHAT IT DOES: Tells whether a place in the town is inside one of the people.
 * HOW: Compares the distance with both radii together.
 * Entry: the place, which person. Exit: the person's number from 1 on, or 0.
 */
s32 TownPersonFind(s32 x, s32 z, s32 person) {
    Town *town = SceneMemory();

    if (LengthFlat(x - town->person_x[person], z - town->person_z[person]) >= (town->body_radius + town->person_radius[person]) << 16) {
        return 0;
    }
    return person + 1;
}

/*
 * @routine 800197D8 TownPersonPush
 * WHAT IT DOES: Pushes the walker out of a person.
 * HOW: To the person's edge, along the line from his middle, and takes the new distance from the town's middle.
 * Entry: the walker, the place, the person's number from 1 on. Exit: nothing.
 */
void TownPersonPush(TownWalk *walk, Vec3i *at, s32 hit) {
    Town *town = SceneMemory();
    s16 turn;
    s32 radius;
    s32 x;
    s32 z;

    hit--;
    turn = DirectionBetween(town->person_x[hit], town->person_z[hit], at->x, at->z);
    radius = (town->person_radius[hit] + town->body_radius) << 16;
    x = Sine(turn) * -(radius >> 8) / 0x2000 << 8;
    z = Cosine(turn) * -(radius >> 8) / 0x2000 * 0x100;
    z += town->person_z[hit];
    x += town->person_x[hit];
    at->x = x;
    at->z = z;
    walk->radius = LengthFlat(at->x, at->z);
}

/*
 * @routine 800198F0 TownPersonMeets
 * WHAT IT DOES: Tells whether a person would run into the walker.
 * HOW: Compares the distance with both radii together.
 * Entry: the place, which person. Exit: 1 or 0.
 */
s32 TownPersonMeets(s32 x, s32 z, u8 person) {
    Town *town = SceneMemory();

    return LengthFlat(x - town->x, z - town->z) < (town->body_radius + town->person_radius[person]) << 16;
}
