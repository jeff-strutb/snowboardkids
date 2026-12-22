/* The rock a rider leaves behind him: it lies on the course and trips
 * whoever runs into it. */
#include "sbk2.h"

/* a list of drawings for a model: solid, cut out, see-through */
typedef struct ModelParts {
    s32 pad00;
    Gfx *solid;
    Gfx *cut_out;
    Gfx *clear;
} ModelParts; /* 0x10 */

/* one piece of a model, as the drawing routines take it */
typedef struct Model {
    /* 0x00 */ Xform at;
    /* 0x20 */ ModelParts *parts;
    /* 0x24 */ void *shapes;
    /* 0x28 */ void *pictures;
    /* 0x2C */ s32 pad2C;
    /* 0x30 */ Mtx *mtx;
    /* 0x34 */ u8 pad34[8];
} Model; /* 0x3C */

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

typedef struct LaidRock {
    /* 0x00 */ void *pictures;
    /* 0x04 */ Sprite sprite;
    /* 0x24 */ Vec3i speed;
    /* 0x30 */ Player *rider;   /* who laid it */
    /* 0x34 */ u16 cell;        /* the piece of ground it is on */
    /* 0x36 */ s16 wait;
    /* 0x38 */ s16 owner;       /* his number: it does not trip him while it flies */
    /* 0x3A */ s16 fresh;       /* 1 in its first frame */
} LaidRock;

/* the pieces of a rider's model stand in his record from 0x38 on */
#define RIDER_PIECE(rider, n) (((Model *)(rider)->pad038)[n])

extern s32 frame_made;       /* counts the frames that are drawn */

void *TaskStart();
void TaskSetStep();
void TaskRunStep();
void TaskSetEnd();
void TaskEnd(void);
void *EffectPicturesLoad(void);
void ShotEndPuffMake(Vec3i *at);
void SoundAt(Vec3i *at, s32 sound);
void HitAskLight(Player *rider);
Player *TouchFindRider(Vec3i *at, s32 owner, s32 radius);
s32 GroundCellFind(void *ground, u16 cell, Vec3i *at);
void GroundWallsPush(void *ground, u16 cell, Vec3i *at, s32 radius, Vec3i *push);
s32 GroundFloorHeight(void *ground, u16 cell, Vec3i *at);
void WorldPictureSetFrame();
void WorldPictureShow();
void LaidRockBegin(LaidRock *o);
void LaidRockFall(LaidRock *o);
void LaidRockLie(LaidRock *o);
void LaidRockEnd(LaidRock *o);

/*
 * @routine 8004AA50 LaidRockLoad
 * WHAT IT DOES: Loads the rock's picture.
 * HOW: It comes from the file of the weapons' pictures.
 * Entry: the task. Exit: nothing.
 */
void LaidRockLoad(LaidRock *o) {
    o->pictures = EffectPicturesLoad();
    TaskSetEnd(LaidRockEnd);
    TaskRunStep(LaidRockBegin);
}

/*
 * @routine 8004AA90 LaidRockBegin
 * WHAT IT DOES: The rock leaves the rider who lays it.
 * HOW: Starts at the thirteenth piece of his model with his speed and a push upward.
 * Entry: the task. Exit: nothing.
 */
void LaidRockBegin(LaidRock *o) {
    Vec3i unused;
    Race *race;
    Model *piece;

    race = SceneMemory();
    o->sprite.corners = &race->corners[0xEC];
    WorldPictureSetFrame(&o->sprite, o->pictures, 0x3F);
    piece = &RIDER_PIECE(o->rider, 12);
    memcpy(&o->sprite.at, &piece->at.t, sizeof(Vec3i));
    o->cell = o->rider->ground_cell;
    o->owner = o->rider->rider_number;
    memcpy(&o->speed, &o->rider->speed_x, sizeof(Vec3i));
    o->fresh = 1;
    o->speed.y += 0x28000;
    SoundAt(&o->sprite.at, 0x17);
    TaskRunStep(LaidRockFall);
}

/*
 * @routine 8004AB50 LaidRockFall
 * WHAT IT DOES: The rock falls until it lands or hits another rider.
 * HOW: Loses an eighth of its speed over the ground each frame. Once it lies it stays for 5400 frames.
 * Entry: the task. Exit: the state of a rider who is hit.
 */
void LaidRockFall(LaidRock *o) {
    Vec3i push;
    Race *race;
    Player *hit;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        if (o->fresh != 0) {
            o->fresh = 0;
        } else {
            o->speed.x -= o->speed.x / 8;
            o->speed.y -= 0x3000;
            o->speed.z -= o->speed.z / 8;
            o->sprite.at.x += o->speed.x;
            o->sprite.at.y += o->speed.y;
            o->sprite.at.z += o->speed.z;
        }
        o->cell = GroundCellFind(race->ground, o->cell, &o->sprite.at);
        GroundWallsPush(race->ground, o->cell, &o->sprite.at, 0x100000, &push);
        o->sprite.at.x += push.x;
        o->sprite.at.z += push.z;
        push.y = GroundFloorHeight(race->ground, o->cell, &o->sprite.at);
        hit = TouchFindRider(&o->sprite.at, o->owner, 0xA0000);
        if (hit != NULL) {
            ShotEndPuffMake(&o->sprite.at);
            SoundAt(&o->sprite.at, 13);
            HitAskLight(hit);
            TaskEnd();
            return;
        }
        if (o->sprite.at.y < push.y) {
            o->sprite.at.y = push.y;
            o->wait = 5400;
            TaskSetStep(LaidRockLie);
        }
    }
    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, &o->sprite);
    }
}

/*
 * @routine 8004AD18 LaidRockLie
 * WHAT IT DOES: The rock lies on the course and trips the rider who runs into it.
 * HOW: Its owner is not spared any more. When fewer than 10 places for loose things are free, a rock that has lain for 900 frames or more goes at once. It blinks for its last 30 frames.
 * Entry: the task. Exit: the state of a rider who is hit.
 */
void LaidRockLie(LaidRock *o) {
    Vec3i at;
    Race *race;
    Player *hit;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        if (race->free_slots < 10 && o->wait < 4500) {
            if (o->wait > 30) {
                o->wait = 30;
            }
        }
        o->wait--;
    }
    if (o->wait == 0) {
        TaskEnd();
    }
    hit = TouchFindRider(&o->sprite.at, -1, 0xA0000);
    if (hit != NULL) {
        at = o->sprite.at;
        at.y += 0xA0000;
        ShotEndPuffMake(&at);
        SoundAt(&at, 13);
        HitAskLight(hit);
        TaskEnd();
        return;
    }
    if (o->wait > 30 || (frame_made & 1)) {
        for (i = 0; i < 4; i++) {
            WorldPictureShow(i, &o->sprite);
        }
    }
}

/*
 * @routine 8004AE58 LaidRockEnd
 * WHAT IT DOES: Ends a rock.
 * HOW: Gives back its place among the loose things and its pictures.
 * Entry: the task. Exit: the race's free places.
 */
void LaidRockEnd(LaidRock *o) {
    Race *race;

    race = SceneMemory();
    race->free_slots++;
    o->pictures = BlockFree(o->pictures);
}

/*
 * @routine 8004AE94 LaidRockMake
 * WHAT IT DOES: A rider lays a rock.
 * HOW: Makes its task. The place among the loose things was taken when he got the item.
 * Entry: the rider. Exit: nothing.
 */
void LaidRockMake(Player *rider) {
    Race *race;
    LaidRock *o;

    race = SceneMemory();
    o = TaskStart(LaidRockLoad, 3, 0, 0xEF);
    if (o != NULL) {
        o->rider = rider;
    }
}
