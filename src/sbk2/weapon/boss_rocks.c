/* The rocks the third boss throws about. */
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

typedef struct BossRock {
    /* 0x00 */ void *pictures;
    /* 0x04 */ Sprite sprite;
    /* 0x24 */ Player *rider;   /* the boss who threw it */
    /* 0x28 */ Vec3i speed;
    /* 0x34 */ u16 cell;        /* the piece of ground it is on */
    /* 0x36 */ s16 wait;
    /* 0x38 */ s16 owner;       /* the boss's number */
} BossRock;

/* the pieces of a rider's model stand in his record from 0x38 on */
#define RIDER_PIECE(rider, n) (((Model *)(rider)->pad038)[n])

extern Vec3i boss_rock_throw;     /* the throw, before it is turned */
extern Vec3i boss_rock_offset;     /* where on his model it starts */
extern s32 frame_made;       /* counts the frames that are drawn */

void *TaskStart();
void TaskSetStep();
void TaskRunStep();
void TaskSetEnd();
void TaskEnd(void);
void *EffectPicturesLoad(void);
void PointThroughXform(Vec3i *v, Xform *m, Vec3i *to);
u8 RandomNext(void);
void PointTurnY(Vec3i *v, s16 turn, Vec3i *to);
void ShotEndPuffMake(Vec3i *at);
void SoundAt(Vec3i *at, s32 sound);
void HitAskLight(Player *rider);
Player *TouchFindRider(Vec3i *at, s32 owner, s32 radius);
s32 GroundCellFind(void *ground, u16 cell, Vec3i *at);
void GroundWallsPush(void *ground, u16 cell, Vec3i *at, s32 radius, Vec3i *push);
s32 GroundFloorHeight(void *ground, u16 cell, Vec3i *at);
void WorldPictureSetFrame();
void WorldPictureShow();
void BossRockThrow(BossRock *o);
void BossRockFly(BossRock *o);
void BossRockLie(BossRock *o);
void BossRockEnd(BossRock *o);

/*
 * @routine 8004BCBC BossRockLoad
 * WHAT IT DOES: Loads the picture of the third boss's rocks.
 * HOW: It comes from the file of the weapons' pictures.
 * Entry: the task. Exit: nothing.
 */
void BossRockLoad(BossRock *o) {
    o->pictures = EffectPicturesLoad();
    TaskSetEnd(BossRockEnd);
    TaskRunStep(BossRockThrow);
}

/*
 * @routine 8004BCFC BossRockThrow
 * WHAT IT DOES: The third boss throws a rock.
 * HOW: Starts at a fixed point of a piece of his model, in a random direction with a random throw forward and upward, and his own speed. The random part of the throw is stored in the table itself.
 * Entry: the task. Exit: nothing.
 */
void BossRockThrow(BossRock *o) {
    Vec3i unused;
    Race *race;
    s32 turn;

    race = SceneMemory();
    o->sprite.corners = &race->corners[0xEC];
    WorldPictureSetFrame(&o->sprite, o->pictures, 0x3F);
    o->cell = o->rider->ground_cell;
    PointThroughXform(&boss_rock_offset, &RIDER_PIECE(o->rider, 5).at, &o->sprite.at);
    o->owner = o->rider->rider_number;
    turn = RandomNext() * 32;
    turn += o->rider->turn;
    boss_rock_throw.z = RandomNext() * 0x580;
    PointTurnY(&boss_rock_throw, turn, &o->speed);
    o->speed.x += o->rider->speed_x;
    o->speed.y += o->rider->speed_y + RandomNext() * 0x600;
    o->speed.z += o->rider->speed_z;
    SoundAt(&o->sprite.at, 0x17);
    TaskRunStep(BossRockFly);
}

/*
 * @routine 8004BE40 BossRockFly
 * WHAT IT DOES: The third boss's rock flies until it lands or hits another rider.
 * HOW: Falls by 0x4000 more each frame. Once it lies it stays for 240 frames.
 * Entry: the task. Exit: the state of a rider who is hit.
 */
void BossRockFly(BossRock *o) {
    Vec3i push;
    Race *race;
    Player *hit;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        o->speed.y -= 0x4000;
        o->sprite.at.x += o->speed.x;
        o->sprite.at.y += o->speed.y;
        o->sprite.at.z += o->speed.z;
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
            o->wait = 240;
            TaskSetStep(BossRockLie);
        }
    }
    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, &o->sprite);
    }
}

/*
 * @routine 8004BFBC BossRockLie
 * WHAT IT DOES: The third boss's rock lies on the course and trips the rider who runs into it.
 * HOW: The boss himself is spared. It blinks for its last 30 frames.
 * Entry: the task. Exit: the state of a rider who is hit.
 */
void BossRockLie(BossRock *o) {
    Vec3i at;
    Race *race;
    Player *hit;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        o->wait--;
    }
    if (o->wait == 0) {
        TaskEnd();
    }
    hit = TouchFindRider(&o->sprite.at, o->owner, 0xA0000);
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
 * @routine 8004C0D0 BossRockEnd
 * WHAT IT DOES: Ends one of the third boss's rocks.
 * HOW: Gives back its place among the loose things and its pictures.
 * Entry: the task. Exit: the race's free places.
 */
void BossRockEnd(BossRock *o) {
    Race *race;

    race = SceneMemory();
    race->free_slots++;
    o->pictures = BlockFree(o->pictures);
}

/*
 * @routine 8004C10C BossRockMake
 * WHAT IT DOES: The third boss throws a rock.
 * HOW: Makes its task and takes a place among the loose things, without asking whether one is free.
 * Entry: the boss. Exit: the race's free places.
 */
void BossRockMake(Player *boss) {
    Race *race;
    BossRock *o;

    race = SceneMemory();
    o = TaskStart(BossRockLoad, 3, 0, 0xEF);
    if (o != NULL) {
        o->rider = boss;
        race->free_slots--;
    }
}
