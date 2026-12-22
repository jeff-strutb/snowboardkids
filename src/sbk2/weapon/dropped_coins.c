/* The coins a rider drops when he is hit: they roll over the snow and can be
 * picked up again. */
#include "sbk2.h"

/* a flat picture turned to the view, as the drawing routines take it */
typedef struct Sprite {
    /* 0x00 */ Vtx *corners;
    /* 0x04 */ Vec3i at;
    /* 0x10 */ void *image;
    /* 0x14 */ void *palette;
    /* 0x18 */ u8 size[8];
} Sprite; /* 0x20 */

typedef struct Race {
    /* 0x00 */ u8 pad00[0x30];
    /* 0x30 */ u8 ground[0x14];    /* what the ground routines work on */
    /* 0x44 */ Vtx *corners;       /* the corners of all flat pictures, four each */
    /* 0x48 */ u8 pad48[0x13];
    /* 0x5B */ u8 free_slots;     /* how many more loose things may lie about */
    /* 0x5C */ u8 pad5C[0x1A];
    /* 0x76 */ u8 paused;
} Race;

typedef struct DroppedCoin {
    /* 0x00 */ void *pictures;
    /* 0x04 */ Sprite sprite;
    /* 0x24 */ u16 cell;     /* the piece of ground it is on */
    /* 0x26 */ s16 frame;    /* of the spin, 0 to 5 */
    /* 0x28 */ s16 wait;
    /* 0x2C */ Vec3i speed;
} DroppedCoin;

extern Vec3i dropped_throw;     /* how it is thrown, before it is turned */
extern u8 coin_file[];      /* the coin's pictures in the cartridge */
extern u8 coin_file_end[];
extern u16 frame_counter;       /* counts the frames */
extern s32 frame_made;       /* counts the frames that are drawn */

void *TaskStart();
void TaskSetStep();
void TaskRunStep();
void TaskSetEnd();
void TaskEnd(void);
u8 RandomNext(void);
Player *TouchFindRider(Vec3i *at, s32 owner, s32 radius);
void SoundAt(Vec3i *at, s32 sound);
void PurseAddCoins(Player *rider, s32 coins);
s32 GroundCellFind(void *ground, u16 cell, Vec3i *at);
void GroundWallsPush(void *ground, u16 cell, Vec3i *at, s32 radius, Vec3i *push);
s32 GroundFloorHeight(void *ground, u16 cell, Vec3i *at);
void PointTurnY(Vec3i *v, s16 turn, Vec3i *to);
void WorldPictureSetFrame();
void WorldPictureShow();
void DroppedCoinThrow(DroppedCoin *o);
void DroppedCoinFly(DroppedCoin *o);
void DroppedCoinLie(DroppedCoin *o);
void DroppedCoinEnd(DroppedCoin *o);

/*
 * @routine 8004A5E0 DroppedCoinLoad
 * WHAT IT DOES: Loads the pictures of a dropped coin.
 * HOW: They are those of the coins on the course.
 * Entry: the task. Exit: nothing.
 */
void DroppedCoinLoad(DroppedCoin *o) {
    o->pictures = LoadPacked(coin_file, coin_file_end, 0x388);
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
 * HOW: Moves it, keeps it inside the course's walls and ends when it is below the ground; then it lies for 90 frames.
 * Entry: the task. Exit: nothing.
 */
void DroppedCoinFly(DroppedCoin *o) {
    Vec3i push;
    Race *race;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        o->sprite.at.x += o->speed.x;
        o->sprite.at.y += o->speed.y;
        o->sprite.at.z += o->speed.z;
        o->speed.y -= 0x10000;
        o->cell = GroundCellFind(race->ground, o->cell, &o->sprite.at);
        GroundWallsPush(race->ground, o->cell, &o->sprite.at, 0x100000, &push);
        o->sprite.at.x += push.x;
        o->sprite.at.z += push.z;
        push.y = GroundFloorHeight(race->ground, o->cell, &o->sprite.at);
        if (o->sprite.at.y < push.y) {
            o->sprite.at.y = push.y;
            o->wait = 90;
            TaskSetStep(DroppedCoinLie);
        }
        if (frame_counter & 1) {
            o->frame++;
            if (o->frame >= 6) {
                o->frame = 0;
            }
            WorldPictureSetFrame(&o->sprite, o->pictures, o->frame);
        }
    }
    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, &o->sprite);
    }
}

/*
 * @routine 8004A850 DroppedCoinLie
 * WHAT IT DOES: A dropped coin lies on the snow and gives 100 to the rider who touches it.
 * HOW: It spins on, in a pause too, and blinks for its last 30 frames.
 * Entry: the task. Exit: nothing.
 */
void DroppedCoinLie(DroppedCoin *o) {
    Race *race;
    Player *rider;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        o->wait--;
    }
    if (o->wait == 0) {
        TaskEnd();
    }
    rider = TouchFindRider(&o->sprite.at, -1, 0x100000);
    if (rider != NULL) {
        SoundAt(&o->sprite.at, 7);
        PurseAddCoins(rider, 100);
        TaskEnd();
    }
    if (frame_counter & 1) {
        o->frame++;
        if (o->frame >= 6) {
            o->frame = 0;
        }
        WorldPictureSetFrame(&o->sprite, o->pictures, o->frame);
    }
    if (o->wait > 30 || (frame_made & 1)) {
        for (i = 0; i < 4; i++) {
            WorldPictureShow(i, &o->sprite);
        }
    }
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
