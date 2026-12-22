/* The rock a rider leaves behind him: it lies on the course and trips
 * whoever runs into it. */
#include "sbk2.h"

#define LIE_STEPS 5400
#define SURE_STEPS 900          /* it lies so long at least when places are short */
#define FEW_PLACES 10
#define LAST_STEPS 30

typedef struct LaidRock {
    /* 0x00 */ const SpriteSheet *pictures;
    /* 0x04 */ WorldPicture sprite;
    /* 0x24 */ Vec3i speed;
    /* 0x30 */ Player *rider;   /* who laid it */
    /* 0x34 */ u16 cell;        /* the piece of ground it is on */
    /* 0x36 */ s16 wait;
    /* 0x38 */ s16 owner;       /* his number: it does not trip him while it flies */
    /* 0x3A */ s16 fresh;       /* 1 in its first step, in which it stays where it is */
} LaidRock;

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
    Race *race;

    race = SceneMemory();
    o->sprite.corners = &race->corners[0xEC];
    WorldPictureSetFrame(&o->sprite, o->pictures, 0x3F);
    o->sprite.at = o->rider->parts[12].at.t;
    o->cell = o->rider->ground_cell;
    o->owner = o->rider->rider_number;
    o->speed = o->rider->speed;
    o->fresh = 1;
    o->speed.y += 0x28000;
    SoundAt(&o->sprite.at, 0x17);
    TaskRunStep(LaidRockFall);
}

/*
 * @routine 8004AB50 LaidRockFall
 * WHAT IT DOES: The rock falls until it lands or hits another rider.
 * HOW: Loses an eighth of its speed over the ground each step. Once it lies it stays for 5400 steps.
 * Entry: the task. Exit: the state of a rider who is hit.
 */
void LaidRockFall(LaidRock *o) {
    Race *race;
    s32 floor;

    race = SceneMemory();
    if (race->paused == 0) {
        if (o->fresh != 0) {
            if (TickLast()) {
                o->fresh = 0;
            }
            floor = LooseThingHold(&o->sprite, &o->cell);
        } else {
            o->speed.x -= TickEase(o->speed.x, 8);
            o->speed.y -= TickPart(0x3000);
            o->speed.z -= TickEase(o->speed.z, 8);
            floor = LooseThingMove(&o->sprite, &o->speed, &o->cell);
        }
        if (LooseThingTrip(&o->sprite, o->owner, 0)) {
            TaskEnd();
            return;
        }
        if (o->sprite.at.y < floor) {
            o->sprite.at.y = floor;
            o->wait = LIE_STEPS;
            TaskSetStep(LaidRockLie);
        }
    }
    LooseThingShow(&o->sprite);
}

/*
 * @routine 8004AD18 LaidRockLie
 * WHAT IT DOES: The rock lies on the course and trips the rider who runs into it.
 * HOW: Its owner is not spared any more. When fewer than 10 places for loose things are free, a rock that has lain for 900 steps or more goes at once. It blinks for its last 30 steps.
 * Entry: the task. Exit: the state of a rider who is hit.
 */
void LaidRockLie(LaidRock *o) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0 && TickWhole() && race->free_slots < FEW_PLACES && o->wait < LIE_STEPS - SURE_STEPS
        && o->wait > LAST_STEPS) {
        o->wait = LAST_STEPS;
    }
    LooseThingCount(&o->wait);
    if (LooseThingTrip(&o->sprite, -1, 0xA0000)) {
        TaskEnd();
        return;
    }
    LooseThingShowLying(&o->sprite, o->wait);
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
 * Entry: the rider. Exit: the rock, or NULL when there is no task left for it.
 */
LaidRock *LaidRockMake(Player *rider) {
    LaidRock *o;

    o = TaskStart(LaidRockLoad, 3, 0, 0xEF);
    if (o != NULL) {
        o->rider = rider;
    }
    return o;
}
