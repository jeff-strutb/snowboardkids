/* The rocks the third boss throws about. */
#include "sbk2.h"

#define LIE_STEPS 240

typedef struct BossRock {
    /* 0x00 */ const SpriteSheet *pictures;
    /* 0x04 */ WorldPicture sprite;
    /* 0x24 */ Player *rider;   /* the boss who threw it */
    /* 0x28 */ Vec3i speed;
    /* 0x34 */ u16 cell;        /* the piece of ground it is on */
    /* 0x36 */ s16 wait;
    /* 0x38 */ s16 owner;       /* the boss's number */
} BossRock;

extern Vec3i boss_rock_throw;    /* the throw, before it is turned; its z is drawn by lot */
extern Vec3i boss_rock_offset;   /* where on his model it starts */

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
    Race *race;
    s32 turn;

    race = SceneMemory();
    o->sprite.corners = &race->corners[0xEC];
    WorldPictureSetFrame(&o->sprite, o->pictures, 0x3F);
    o->cell = o->rider->ground_cell;
    PointThroughXform(&boss_rock_offset, &o->rider->parts[5].at, &o->sprite.at);
    o->owner = o->rider->rider_number;
    turn = RandomNext() * 32;
    turn += o->rider->turn;
    boss_rock_throw.z = RandomNext() * 0x580;
    PointTurnY(&boss_rock_throw, turn, &o->speed);
    o->speed.x += o->rider->speed.x;
    o->speed.y += o->rider->speed.y + RandomNext() * 0x600;
    o->speed.z += o->rider->speed.z;
    SoundAt(&o->sprite.at, 0x17);
    TaskRunStep(BossRockFly);
}

/*
 * @routine 8004BE40 BossRockFly
 * WHAT IT DOES: The third boss's rock flies until it lands or hits another rider.
 * HOW: Falls by 0x4000 more each step. Once it lies it stays for 240 steps.
 * Entry: the task. Exit: the state of a rider who is hit.
 */
void BossRockFly(BossRock *o) {
    Race *race;
    s32 floor;

    race = SceneMemory();
    if (race->paused == 0) {
        o->speed.y -= TickPart(0x4000);
        floor = LooseThingMove(&o->sprite, &o->speed, &o->cell);
        if (LooseThingTrip(&o->sprite, o->owner, 0)) {
            TaskEnd();
            return;
        }
        if (o->sprite.at.y < floor) {
            o->sprite.at.y = floor;
            o->wait = LIE_STEPS;
            TaskSetStep(BossRockLie);
        }
    }
    LooseThingShow(&o->sprite);
}

/*
 * @routine 8004BFBC BossRockLie
 * WHAT IT DOES: The third boss's rock lies on the course and trips the rider who runs into it.
 * HOW: The boss himself is spared. It blinks for its last 30 steps.
 * Entry: the task. Exit: the state of a rider who is hit.
 */
void BossRockLie(BossRock *o) {
    LooseThingCount(&o->wait);
    if (LooseThingTrip(&o->sprite, o->owner, 0xA0000)) {
        TaskEnd();
        return;
    }
    LooseThingShowLying(&o->sprite, o->wait);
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
