/* The coins a rider drops when he is hit: they roll over the snow and can be
 * picked up again. What all loose things on a course have in common stands
 * first. */
#include "sbk2.h"

#define LOOSE_WIDTH 0x100000 /* against walls */
#define TRIP_REACH 0xA0000   /* so near a thing that lies there trips a rider */
#define BLINK_STEPS 30       /* it blinks before it goes */
#define SPIN_PICTURES 6
#define LIE_STEPS 90

enum { SOUND_TRIPPED = 13, SOUND_COIN = 7 };

typedef struct DroppedCoin {
    /* 0x00 */ const SpriteSheet *pictures;
    /* 0x04 */ WorldPicture sprite;
    /* 0x24 */ u16 cell;     /* the piece of ground it is on */
    /* 0x26 */ s16 frame;    /* of the spin, 0 to 5 */
    /* 0x28 */ s16 wait;
    /* 0x2C */ Vec3i speed;
} DroppedCoin;

extern Vec3i dropped_throw;     /* how it is thrown, before it is turned */
extern u16 frame_counter;       /* counts the steps */

/* Keeps a loose thing inside the course's walls. Returns how high the ground is there. */
s32 LooseThingHold(WorldPicture *sprite, u16 *cell) {
    Vec3i push;
    Race *race;

    race = SceneMemory();
    *cell = GroundCellFind(&race->ground, *cell, &sprite->at);
    GroundWallsPush(&race->ground, *cell, &sprite->at, LOOSE_WIDTH, &push);
    sprite->at.x += push.x;
    sprite->at.z += push.z;
    return GroundFloorHeight(&race->ground, *cell, &sprite->at);
}

/* The same after it has moved by this tick's part of its speed. */
s32 LooseThingMove(WorldPicture *sprite, const Vec3i *speed, u16 *cell) {
    sprite->at.x += TickPart(speed->x);
    sprite->at.y += TickPart(speed->y);
    sprite->at.z += TickPart(speed->z);
    return LooseThingHold(sprite, cell);
}

/* Trips a rider who touches a loose thing, but not the one it spares, -1 for none. Returns
 * whether there was one; lift is how high over it the puff stands. */
s32 LooseThingTrip(const WorldPicture *sprite, s16 spared, s32 lift) {
    Vec3i at;
    Player *hit;

    at = sprite->at;
    hit = TouchFindRider(&at, spared, TRIP_REACH);
    if (hit == NULL) {
        return 0;
    }
    at.y += lift;
    ShotEndPuffMake(&at);
    SoundAt(&at, SOUND_TRIPPED);
    HitAskLight(hit);
    return 1;
}

/* Shows a loose thing in all views. */
void LooseThingShow(WorldPicture *sprite) {
    s32 i;

    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, sprite);
    }
}

/* Shows one that lies there; it blinks when it has few steps left. */
void LooseThingShowLying(WorldPicture *sprite, s16 wait) {
    if (wait > BLINK_STEPS || (frame_counter & 1)) {
        LooseThingShow(sprite);
    }
}

/* Counts the steps of a thing that lies there; it ends after the last one. */
void LooseThingCount(s16 *wait) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0 && TickWhole()) {
        (*wait)--;
    }
    if (*wait == 0) {
        TaskEnd();
    }
}

/* The coin's spin: a new picture in every second step. */
void DroppedCoinSpin(DroppedCoin *o) {
    if (TickWhole() && (frame_counter & 1)) {
        o->frame++;
        if (o->frame >= SPIN_PICTURES) {
            o->frame = 0;
        }
        WorldPictureSetFrame(&o->sprite, o->pictures, o->frame);
    }
}

/*
 * @routine 8004A5E0 DroppedCoinLoad
 * WHAT IT DOES: Loads the pictures of a dropped coin.
 * HOW: They are those of the coins on the course.
 * Entry: the task. Exit: nothing.
 */
void DroppedCoinLoad(DroppedCoin *o) {
    o->pictures = LoadPacked(FILE_COIN_PICTURE);
    TaskSetEnd(DroppedCoinEnd);
    TaskRunStep(DroppedCoinThrow);
}

/*
 * @routine 8004A634 DroppedCoinThrow
 * WHAT IT DOES: Throws a dropped coin up in a random direction.
 * HOW: Adds a fixed throw, turned by chance, to the speed it was given.
 * Entry: the task. Exit: nothing.
 */
void DroppedCoinThrow(DroppedCoin *o) {
    Vec3i step;
    Race *race;

    race = SceneMemory();
    o->frame = 0;
    o->sprite.corners = &race->corners[8];
    WorldPictureSetFrame(&o->sprite, o->pictures, o->frame);
    PointTurnY(&dropped_throw, RandomNext() << 5, &step);
    o->speed.x += step.x;
    o->speed.y += step.y;
    o->speed.z += step.z;
    TaskRunStep(DroppedCoinFly);
}

/*
 * @routine 8004A6D4 DroppedCoinFly
 * WHAT IT DOES: A dropped coin flies until it lands.
 * HOW: Moves it, keeps it inside the course's walls and ends when it is below the ground; then it lies for 90 steps.
 * Entry: the task. Exit: nothing.
 */
void DroppedCoinFly(DroppedCoin *o) {
    Race *race;
    s32 floor;

    race = SceneMemory();
    if (race->paused == 0) {
        floor = LooseThingMove(&o->sprite, &o->speed, &o->cell);
        o->speed.y -= TickPart(0x10000);
        if (o->sprite.at.y < floor) {
            o->sprite.at.y = floor;
            o->wait = LIE_STEPS;
            TaskSetStep(DroppedCoinLie);
        }
        DroppedCoinSpin(o);
    }
    LooseThingShow(&o->sprite);
}

/*
 * @routine 8004A850 DroppedCoinLie
 * WHAT IT DOES: A dropped coin lies on the snow and gives 100 to the rider who touches it.
 * HOW: It spins on, in a pause too, and blinks for its last 30 steps.
 * Entry: the task. Exit: nothing.
 */
void DroppedCoinLie(DroppedCoin *o) {
    Player *rider;

    LooseThingCount(&o->wait);
    rider = TouchFindRider(&o->sprite.at, -1, 0x100000);
    if (rider != NULL) {
        SoundAt(&o->sprite.at, SOUND_COIN);
        PurseAddCoins(rider, 100);
        TaskEnd();
    }
    DroppedCoinSpin(o);
    LooseThingShowLying(&o->sprite, o->wait);
}

/*
 * @routine 8004A96C DroppedCoinEnd
 * WHAT IT DOES: Ends a dropped coin.
 * HOW: Gives back its place among the loose things and its pictures.
 * Entry: the task. Exit: the race's free places.
 */
void DroppedCoinEnd(DroppedCoin *o) {
    Race *race;

    race = SceneMemory();
    race->free_slots++;
    o->pictures = BlockFree(o->pictures);
}

/*
 * @routine 8004A9A8 DroppedCoinMake
 * WHAT IT DOES: Drops a coin.
 * HOW: Makes its task when there is a free place among the loose things.
 * Entry: where, on which piece of ground, the speed it starts with. Exit: the race's free places.
 */
void DroppedCoinMake(Vec3i *at, s32 cell, Vec3i *speed) {
    Race *race;
    DroppedCoin *o;

    race = SceneMemory();
    if (race->free_slots != 0) {
        o = TaskStart(DroppedCoinLoad, 3, 0, 0xEF);
        if (o != NULL) {
            race->free_slots--;
            o->sprite.at = *at;
            o->speed = *speed;
            o->cell = cell;
        }
    }
}
