/* What the first boss throws behind him. */
#include "sbk2.h"

#define LIE_STEPS 480

typedef struct BossBomb {
    /* 0x00 */ const SpriteSheet *pictures;
    /* 0x04 */ WorldPicture sprite;
    /* 0x24 */ Player *rider;   /* the boss who threw it */
    /* 0x28 */ Vec3i speed;
    /* 0x34 */ u16 cell;        /* the piece of ground it is on */
    /* 0x36 */ s16 wait;
    /* 0x38 */ s16 owner;       /* the boss's number */
} BossBomb;

extern Vec3i boss_bomb_throw;    /* the throw, before it is turned */

/*
 * @routine 8004B36C BossBombLoad
 * WHAT IT DOES: Loads the picture of what the first boss throws.
 * HOW: It is in the ninth of the picture files.
 * Entry: the task. Exit: nothing.
 */
void BossBombLoad(BossBomb *o) {
    o->pictures = TaskFileLoad(9);
    TaskSetEnd(BossBombEnd);
    TaskRunStep(BossBombThrow);
}

/*
 * @routine 8004B3B0 BossBombThrow
 * WHAT IT DOES: The first boss throws.
 * HOW: Starts under a piece of his model; the throw goes backward, turned a little by chance, and his own speed is added.
 * Entry: the task. Exit: nothing.
 */
void BossBombThrow(BossBomb *o) {
    Race *race;

    race = SceneMemory();
    o->sprite.corners = &race->corners[0x130];
    WorldPictureSetFrame(&o->sprite, o->pictures, 3);
    o->sprite.at = o->rider->parts[13].at.t;
    o->sprite.at.y -= 0xF0000;
    o->cell = o->rider->ground_cell;
    o->owner = o->rider->rider_number;
    PointTurnY(&boss_bomb_throw, (RandomNext() - 0x80) * 6 + 0x1000 + o->rider->turn, &o->speed);
    o->speed.x += o->rider->speed.x;
    o->speed.y += o->rider->speed.y;
    o->speed.z += o->rider->speed.z;
    SoundAt(&o->sprite.at, 0x1F);
    TaskRunStep(BossBombFly);
}

/*
 * @routine 8004B4CC BossBombFly
 * WHAT IT DOES: The first boss's bomb flies until it lands or hits another rider.
 * HOW: Falls by 0x4000 more each step. Once it lies it stays for 480 steps.
 * Entry: the task. Exit: the state of a rider who is hit.
 */
void BossBombFly(BossBomb *o) {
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
            TaskSetStep(BossBombLie);
        }
    }
    LooseThingShow(&o->sprite);
}

/*
 * @routine 8004B648 BossBombLie
 * WHAT IT DOES: The first boss's bomb lies on the course and trips the rider who runs into it.
 * HOW: The boss is not spared any more. It blinks for its last 30 steps.
 * Entry: the task. Exit: the state of a rider who is hit.
 */
void BossBombLie(BossBomb *o) {
    LooseThingCount(&o->wait);
    if (LooseThingTrip(&o->sprite, -1, 0xA0000)) {
        TaskEnd();
        return;
    }
    LooseThingShowLying(&o->sprite, o->wait);
}

/*
 * @routine 8004B758 BossBombEnd
 * WHAT IT DOES: Ends one of the first boss's bombs.
 * HOW: Gives back its place among the loose things and its pictures.
 * Entry: the task. Exit: the race's free places.
 */
void BossBombEnd(BossBomb *o) {
    Race *race;

    race = SceneMemory();
    race->free_slots++;
    o->pictures = BlockFree(o->pictures);
}

/*
 * @routine 8004B794 BossBombMake
 * WHAT IT DOES: The first boss throws a bomb behind him.
 * HOW: Makes its task and takes a place among the loose things, without asking whether one is free.
 * Entry: the boss. Exit: the race's free places.
 */
void BossBombMake(Player *boss) {
    Race *race;
    BossBomb *o;

    race = SceneMemory();
    o = TaskStart(BossBombLoad, 3, 0, 0xEF);
    if (o != NULL) {
        o->rider = boss;
        race->free_slots--;
    }
}
