/* What the walker bumps into in the town: two round things that stand there
 * and the people. */
#include "sbk2.h"
#include "town.h"

typedef struct Obstacle { s16 x, z, radius; } Obstacle;

#define OBSTACLE_COUNT 2

extern Obstacle town_obstacles[OBSTACLE_COUNT];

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

    for (i = 0; i < OBSTACLE_COUNT; i++) {
        dx = x - (town_obstacles[i].x << 16);
        dz = z - (town_obstacles[i].z << 16);
        if (SquareRootLong((s64)dx * dx + (s64)dz * dz) < (town_obstacles[i].radius + body_radius) << 16) {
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

    hit--;
    turn = DirectionBetween(town_obstacles[hit].x << 16, town_obstacles[hit].z << 16, at->x, at->z);
    radius = (town_obstacles[hit].radius + body_radius) << 16;
    x = Sine(turn) * -(radius >> 8) / 0x2000 * 0x100;
    z = Cosine(turn) * -(radius >> 8) / 0x2000 * 0x100;
    x += town_obstacles[hit].x << 16;
    z += town_obstacles[hit].z << 16;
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
