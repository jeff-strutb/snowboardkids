/* The shot or item a rider loses when he is hit: it flies off him and can be
 * picked up by anyone. */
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

typedef struct DroppedItem {
    /* 0x00 */ void *pictures;
    /* 0x04 */ Sprite sprite;
    /* 0x24 */ Vec3i speed;
    /* 0x30 */ u16 cell;     /* the piece of ground it is on */
    /* 0x32 */ s16 picture;
    /* 0x34 */ s16 wait;
    /* 0x36 */ s16 item;
    /* 0x38 */ s16 kind;     /* 0 a shot, 1 an item */
} DroppedItem;

extern Vec3i dropped_throw;     /* how it is thrown, before it is turned */
extern u8 shots_and_items_large_file[];      /* the item pictures in the cartridge */
extern u8 shots_and_items_large_file_end[];
extern s32 frame_made;       /* counts the frames that are drawn */

void *TaskStart();
void TaskSetStep();
void TaskRunStep();
void TaskSetEnd();
void TaskEnd(void);
u8 RandomNext(void);
Player *TouchFindRider(Vec3i *at, s32 owner, s32 radius);
void SoundAt(Vec3i *at, s32 sound);
s32 GroundCellFind(void *ground, u16 cell, Vec3i *at);
void GroundWallsPush(void *ground, u16 cell, Vec3i *at, s32 radius, Vec3i *push);
s32 GroundFloorHeight(void *ground, u16 cell, Vec3i *at);
void PointTurnY(Vec3i *v, s16 turn, Vec3i *to);
void WorldPictureSetFrame();
void WorldPictureShow();
void DroppedItemThrow(DroppedItem *o);
void DroppedItemFly(DroppedItem *o);
void DroppedItemLie(DroppedItem *o);
void DroppedItemEnd(DroppedItem *o);

/*
 * @routine 8004AED8 DroppedItemLoad
 * WHAT IT DOES: Loads the pictures of a dropped item.
 * HOW: They are those of the items that lie on the courses.
 * Entry: the task. Exit: nothing.
 */
void DroppedItemLoad(DroppedItem *o) {
    o->pictures = LoadPacked(shots_and_items_large_file, shots_and_items_large_file_end, 0x2608);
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
        o->picture = o->item + 7;
    }
    o->sprite.corners = &race->corners[0xF8];
    WorldPictureSetFrame(&o->sprite, o->pictures, o->picture);
    PointTurnY(&dropped_throw, RandomNext() << 5, &step);
    o->speed.x += step.x;
    o->speed.y += step.y;
    o->speed.z += step.z;
    SoundAt(&o->sprite.at, 0x17);
    TaskRunStep(DroppedItemFly);
}

/*
 * @routine 8004AFF8 DroppedItemFly
 * WHAT IT DOES: A dropped item flies until it lands.
 * HOW: Moves it, keeps it inside the course's walls and ends when it is below the ground; then it lies for 90 frames.
 * Entry: the task. Exit: nothing.
 */
void DroppedItemFly(DroppedItem *o) {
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
            TaskSetStep(DroppedItemLie);
        }
    }
    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, &o->sprite);
    }
}

/*
 * @routine 8004B130 DroppedItemLie
 * WHAT IT DOES: A dropped item lies on the snow and goes to the rider who touches it.
 * HOW: A shot comes three times. It blinks for its last 30 frames. Item 7 that nobody takes counts once more against
 *   the free places, which makes up for the one its end gives back.
 * Entry: the task. Exit: what the rider holds, the race's free places.
 */
void DroppedItemLie(DroppedItem *o) {
    Race *race;
    Player *rider;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        o->wait--;
    }
    if (o->wait == 0) {
        if (o->kind == 1 && o->item == 7) {
            race->free_slots--;
        }
        TaskEnd();
        return;
    }
    rider = TouchFindRider(&o->sprite.at, -1, 0x100000);
    if (rider != NULL) {
        if (o->kind == 0) {
            rider->weapon = o->item;
            rider->weapon_shots = 3;
            rider->just_given[0] |= 1;
        } else {
            rider->item = o->item;
            rider->just_given[0] |= 2;
        }
        SoundAt(&o->sprite.at, 8);
        TaskEnd();
    }
    if (o->wait > 30 || (frame_made & 1)) {
        for (i = 0; i < 4; i++) {
            WorldPictureShow(i, &o->sprite);
        }
    }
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
 * HOW: Makes its task when there is a free place among the loose things. Without one the result was never set: it is
 *   whatever the register held.
 * Entry: where, on which piece of ground, the speed it starts with, 0 for a shot or 1 for an item, which one. Exit: the
 *   task's work or NULL, and the race's free places.
 */
DroppedItem *DroppedItemMake(Vec3i *at, s32 cell, Vec3i *speed, s32 kind, s32 item) {
    Race *race;
    DroppedItem *o;

    race = SceneMemory();
    if (race->free_slots != 0) {
        o = TaskStart(DroppedItemLoad, 3, 0, 0xEF);
        if (o != NULL) {
            race->free_slots--;
            o->sprite.at = *at;
            o->speed = *speed;
            o->cell = cell;
            o->kind = kind;
            o->item = item;
        }
    }
    return o;
}
