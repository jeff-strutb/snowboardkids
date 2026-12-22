/* The shot or item a rider loses when he is hit: it flies off him and can be
 * picked up by anyone. */
#include "sbk2.h"

#define LIE_STEPS 90
#define ITEM_PICTURES 7         /* the pictures of the items stand after those of the shots */
#define ROCK 7                  /* the item that is laid behind a rider */

enum { SOUND_DROPPED = 0x17, SOUND_TAKEN = 8 };

typedef struct DroppedItem {
    /* 0x00 */ const SpriteSheet *pictures;
    /* 0x04 */ WorldPicture sprite;
    /* 0x24 */ Vec3i speed;
    /* 0x30 */ u16 cell;     /* the piece of ground it is on */
    /* 0x32 */ s16 picture;
    /* 0x34 */ s16 wait;
    /* 0x36 */ s16 item;
    /* 0x38 */ s16 kind;     /* 0 a shot, 1 an item */
} DroppedItem;

extern Vec3i dropped_throw;     /* how it is thrown, before it is turned */

/*
 * @routine 8004AED8 DroppedItemLoad
 * WHAT IT DOES: Loads the pictures of a dropped item.
 * HOW: They are those of the items that lie on the courses.
 * Entry: the task. Exit: nothing.
 */
void DroppedItemLoad(DroppedItem *o) {
    o->pictures = LoadPacked(FILE_ITEM_PICTURES_LARGE);
    TaskSetEnd(DroppedItemEnd);
    TaskRunStep(DroppedItemThrow);
}

/*
 * @routine 8004AF2C DroppedItemThrow
 * WHAT IT DOES: Throws a dropped item up in a random direction.
 * HOW: Its picture is its number, the items after the 7 shots. Adds a fixed throw, turned by chance, to the speed it was given.
 * Entry: the task. Exit: nothing.
 */
void DroppedItemThrow(DroppedItem *o) {
    Vec3i step;
    Race *race;

    race = SceneMemory();
    if (o->kind == 0) {
        o->picture = o->item;
    } else {
        o->picture = o->item + ITEM_PICTURES;
    }
    o->sprite.corners = &race->corners[0xF8];
    WorldPictureSetFrame(&o->sprite, o->pictures, o->picture);
    PointTurnY(&dropped_throw, RandomNext() << 5, &step);
    o->speed.x += step.x;
    o->speed.y += step.y;
    o->speed.z += step.z;
    SoundAt(&o->sprite.at, SOUND_DROPPED);
    TaskRunStep(DroppedItemFly);
}

/*
 * @routine 8004AFF8 DroppedItemFly
 * WHAT IT DOES: A dropped item flies until it lands.
 * HOW: Moves it, keeps it inside the course's walls and ends when it is below the ground; then it lies for 90 steps.
 * Entry: the task. Exit: nothing.
 */
void DroppedItemFly(DroppedItem *o) {
    Race *race;
    s32 floor;

    race = SceneMemory();
    if (race->paused == 0) {
        floor = LooseThingMove(&o->sprite, &o->speed, &o->cell);
        o->speed.y -= TickPart(0x10000);
        if (o->sprite.at.y < floor) {
            o->sprite.at.y = floor;
            o->wait = LIE_STEPS;
            TaskSetStep(DroppedItemLie);
        }
    }
    LooseThingShow(&o->sprite);
}

/*
 * @routine 8004B130 DroppedItemLie
 * WHAT IT DOES: A dropped item lies on the snow and goes to the rider who touches it.
 * HOW: A shot comes three times. It blinks for its last 30 steps. Item 7 that nobody takes counts once more against
 *   the free places, which makes up for the one its end gives back.
 * Entry: the task. Exit: what the rider holds, the race's free places.
 */
void DroppedItemLie(DroppedItem *o) {
    Race *race;
    Player *rider;

    race = SceneMemory();
    LooseThingCount(&o->wait);
    if (o->wait == 0) {
        if (o->kind == 1 && o->item == ROCK) {
            race->free_slots--;
        }
        return;
    }
    rider = TouchFindRider(&o->sprite.at, -1, 0x100000);
    if (rider != NULL) {
        if (o->kind == 0) {
            rider->weapon = o->item;
            rider->weapon_shots = 3;
            rider->goods_new |= GOODS_NEW_SHOT;
        } else {
            rider->item = o->item;
            rider->goods_new |= GOODS_NEW_ITEM;
        }
        SoundAt(&o->sprite.at, SOUND_TAKEN);
        TaskEnd();
    }
    LooseThingShowLying(&o->sprite, o->wait);
}

/*
 * @routine 8004B264 DroppedItemEnd
 * WHAT IT DOES: Ends a dropped item.
 * HOW: Gives back its place among the loose things and its pictures.
 * Entry: the task. Exit: the race's free places.
 */
void DroppedItemEnd(DroppedItem *o) {
    Race *race;

    race = SceneMemory();
    race->free_slots++;
    o->pictures = BlockFree(o->pictures);
}

/*
 * @routine 8004B2A0 DroppedItemMake
 * WHAT IT DOES: Drops a rider's shot or item.
 * HOW: Makes its task when there is a free place among the loose things. Without one he loses it all the same, and
 *   nothing falls.
 * Entry: where, on which piece of ground, the speed it starts with, 0 for a shot or 1 for an item, which one. Exit:
 *   whether he has lost it: not when there is no task left for it; and the race's free places.
 */
s32 DroppedItemMake(Vec3i *at, s32 cell, Vec3i *speed, s32 kind, s32 item) {
    Race *race;
    DroppedItem *o;

    race = SceneMemory();
    if (race->free_slots == 0) {
        return 1;
    }
    o = TaskStart(DroppedItemLoad, 3, 0, 0xEF);
    if (o == NULL) {
        return 0;
    }
    race->free_slots--;
    o->sprite.at = *at;
    o->speed = *speed;
    o->cell = cell;
    o->kind = kind;
    o->item = item;
    return 1;
}
