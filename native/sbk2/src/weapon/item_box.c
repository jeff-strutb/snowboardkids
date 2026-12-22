/* The item boxes of a course. A rider with 100 coins who touches one gets a
 * shot or an item, picked by chance and by his place in the race. */
#include "sbk2.h"

#define PRICE 100
#define ITEM_SPECIAL_CHANCES 0x1000000  /* in rider_flags */

enum { BOX_CLOSED = 0, BOX_OPENING = 1, BOX_OPEN = 2, BOX_CLOSING = 3 };
enum { KIND_SHOTS = 0, KIND_ITEMS = 1 };
enum { ITEM_ROCK = 7, ITEM_WORN_MODEL = 10 };
enum { SOUND_SOLD = 8, SOUND_NO_COINS = 9 };

typedef struct ItemBox {
    /* 0x00 */ Model sign;
    /* 0x3C */ Model box;
    /* 0x78 */ s32 height;   /* of the ground it stands on */
    /* 0x7C */ s16 turn;     /* the sign's */
    /* 0x7E */ s16 wait;
    /* 0x80 */ s8 state;
    /* 0x81 */ s8 kind;
} ItemBox;

typedef struct ItemBoxes {
    /* 0x00 */ const void *shapes;
    /* 0x04 */ const void *pictures;
    /* 0x08 */ ItemBox *boxes;
    /* 0x0C */ const ItemBoxesFile *file;
    /* 0x14 */ s16 set;
    /* 0x16 */ s16 count;
    /* four walks through the table of random numbers, one for each place in the race */
    /* 0x18 */ u8 item_way[4];    /* 0 to 3: on 1, back 1, on 3, back 3 */
    /* 0x1C */ u8 shot_way[4];
    /* 0x20 */ u8 item_at[4];
    /* 0x24 */ u8 shot_at[4];
} ItemBoxes;

extern u8 shot_chances[][5];   /* which shot, by place in the race: the highest number for each */
extern u8 item_chances[][9];   /* which item, likewise */
extern u8 item_chances_special[];      /* which item for a rider with bit 24 of his flags */
extern PackedFile item_box_files[];
extern ModelLists shot_box_model; /* a box of shots, a box of items, and their signs */
extern ModelLists item_box_model;
extern ModelLists shot_sign_model;
extern ModelLists item_sign_model;
extern u16 frame_counter;       /* counts the steps */

/*
 * @routine 800488A0 ItemBoxPickShot
 * WHAT IT DOES: Picks the shot a box gives.
 * HOW: Draws a number at the walk of the rider's place in the race and finds the first limit in the table that is not
 *   below it; then the walk goes on by its own step.
 * Entry: the rider, the boxes. Exit: the shot, 1 to 6.
 */
s32 ItemBoxPickShot(Player *rider, ItemBoxes *o) {
    s32 place;
    s32 i;
    s32 roll;

    roll = RandomAt(o->shot_at[rider->rank]);
    place = rider->rank;
    for (i = 0; i < 5; i++) {
        if (roll <= shot_chances[place][i]) {
            break;
        }
    }
    switch (o->shot_way[place]) {
    case 0:
        o->shot_at[place]++;
        break;
    case 1:
        o->shot_at[place]--;
        break;
    case 2:
        o->shot_at[place] += 3;
        break;
    case 3:
        o->shot_at[place] -= 3;
        break;
    }
    return i + 1;
}

/*
 * @routine 8004899C ItemBoxPickItem
 * WHAT IT DOES: Picks the item a box gives.
 * HOW: As ItemBoxPickShot with a table of its own. A rider with bit 24 of his flags gets a number from the common walk
 *   and a table that does not look at his place.
 * Entry: the rider, the boxes. Exit: the item, 1 to 10.
 */
s32 ItemBoxPickItem(Player *rider, ItemBoxes *o) {
    s32 place;
    s32 i;
    s32 roll;

    if (rider->rider_flags & ITEM_SPECIAL_CHANCES) {
        roll = RandomNextSecond();
        for (i = 0; i < 9; i++) {
            if (roll <= item_chances_special[i]) {
                break;
            }
        }
        return i + 1;
    }
    roll = RandomAt(o->item_at[rider->rank]);
    place = rider->rank;
    for (i = 0; i < 9; i++) {
        if (roll <= item_chances[place][i]) {
            break;
        }
    }
    switch (o->item_way[place]) {
    case 0:
        o->item_at[place]++;
        break;
    case 1:
        o->item_at[place]--;
        break;
    case 2:
        o->item_at[place] += 3;
        break;
    case 3:
        o->item_at[place] -= 3;
        break;
    }
    return i + 1;
}

/* Sells a rider what a box holds. */
void ItemBoxSell(ItemBox *box, ItemBoxes *o, Player *rider) {
    Race *race;

    race = SceneMemory();
    PurseAddCoins(rider, -PRICE);
    if (box->kind != KIND_SHOTS) {
        if (rider->item == ITEM_ROCK) {
            race->free_slots++;
        }
        rider->item = ItemBoxPickItem(rider, o);
        if (race->free_slots < 6 && rider->item == ITEM_ROCK) {
            rider->item = ITEM_WORN_MODEL;
        }
        if (rider->item == ITEM_ROCK) {
            race->free_slots--;
        }
        rider->goods_new |= GOODS_NEW_ITEM;
    } else {
        rider->weapon = ItemBoxPickShot(rider, o);
        rider->weapon_shots = 3;
        rider->goods_new |= GOODS_NEW_SHOT;
    }
}

/*
 * @routine 80048AE8 ItemBoxRun
 * WHAT IT DOES: Runs one item box: sells, opens, and comes back.
 * HOW: A rider touches it a little above the ground. One without the coins only hears a sound, unless is_computer lets him
 *   have it for what he has. Item 7 leaves a thing on the course: when too few places for those are free it is
 *   turned into item 10. While nobody buys, one number of the common walk is used up each step. The sign turns
 *   half round, the box is gone; then it turns back and the box falls into place from above. The sign bobs up and
 *   down all the time.
 * Entry: the box, all boxes. Exit: what the rider holds, the race's free places.
 */
void ItemBoxRun(ItemBox *box, ItemBoxes *o) {
    Vec3i at;
    Race *race;
    Player *rider;
    s32 i;

    race = SceneMemory();
    switch (box->state) {
    case BOX_CLOSED:
        if (race->paused == 0) {
            at = box->box.at.t;
            at.y += 0x100000;
            rider = TouchFindRider(&at, -1, 0x100000);
            if (rider != NULL) {
                box->state++;
                BoxBurstMake(&box->box.at, box->kind);
                if (rider->coins >= PRICE || rider->is_computer != 0) {
                    ItemBoxSell(box, o, rider);
                    SoundAt(&box->box.at.t, SOUND_SOLD);
                } else {
                    SoundAt(&box->box.at.t, SOUND_NO_COINS);
                }
            } else if (race->waiting == 0 && TickWhole()) {
                RandomNextSecond();
            }
        }
        break;
    case BOX_OPENING:
        if (box->turn != 0x1000) {
            if (race->paused == 0) {
                box->turn = (box->turn + TickPart(0x100)) & 0x1FFF;
            }
            TurnY(&box->sign.at, box->turn);
        } else {
            box->state++;
            box->wait = 4;
        }
        break;
    case BOX_OPEN:
        if (race->paused == 0 && TickWhole()) {
            box->wait--;
        }
        if (box->wait == 0) {
            box->state++;
        }
        break;
    case BOX_CLOSING:
        if (box->turn != 0) {
            if (race->paused == 0) {
                box->turn = (box->turn + TickPart(0x100)) & 0x1FFF;
            }
            TurnY(&box->sign.at, box->turn);
        } else {
            box->state = BOX_CLOSED;
            box->box.at.t.y = box->height + 0x300000;
        }
        break;
    }
    if (box->state == BOX_CLOSED) {
        if (race->paused == 0 && box->box.at.t.y > box->height) {
            box->box.at.t.y -= TickPart(0x60000);
        }
        for (i = 0; i < 4; i++) {
            SeenModelShow(i, &box->box);
        }
    }
    box->sign.at.t.y = box->height;
    box->sign.at.t.y += Sine(((frame_counter << 8) + 0x100 * tick_part / tick_rate) & 0x1FFF) * 32 + 0x200000;
    for (i = 0; i < 4; i++) {
        FacingModelShow(i, &box->sign);
    }
}

/*
 * @routine 80048E34 ItemBoxesLoad
 * WHAT IT DOES: Starts the loading of the item boxes and sets up their luck.
 * HOW: The model files are common ones, the list belongs to the course. The walks through the random numbers get a
 *   start and a step for each place in the race.
 * Entry: the task, its set filled in. Exit: nothing.
 */
void ItemBoxesLoad(ItemBoxes *o) {
    s32 i;

    o->shapes = CommonLoadPlainFile();
    o->pictures = CommonLoadPackedFile();
    o->file = LoadPacked(item_box_files[o->set].file);
    o->boxes = NULL;
    TaskSetEnd(ItemBoxesFree);
    for (i = 0; i < 4; i++) {
        o->item_way[i] = RandomNext() & 3;
        o->shot_way[i] = RandomNext() & 3;
        o->item_at[i] = RandomNext();
        o->shot_at[i] = RandomNext();
    }
    TaskSetStep(ItemBoxesSetOut);
}

/*
 * @routine 80048F0C ItemBoxPlaceOne
 * WHAT IT DOES: Sets up one item box in its place.
 * HOW: The sign is not turned, the box faces as the list says; both have a model for each kind.
 * Entry: all boxes, which one. Exit: nothing.
 */
void ItemBoxPlaceOne(ItemBoxes *o, s32 i) {
    const ItemBoxPlace *place;
    ItemBox *box;

    place = &o->file->places[i];
    box = &o->boxes[i];
    box->height = place->at.y;
    box->sign.at = identity_matrix;
    box->sign.at.t = place->at;
    box->sign.lists = place->kind == KIND_SHOTS ? &shot_sign_model : &item_sign_model;
    box->sign.shapes = o->shapes;
    box->sign.pictures = o->pictures;
    box->sign.paint = NULL;
    TurnY(&box->box.at, place->turn);
    box->box.at.t = place->at;
    box->box.lists = place->kind == KIND_SHOTS ? &shot_box_model : &item_box_model;
    box->box.shapes = o->shapes;
    box->box.pictures = o->pictures;
    box->box.paint = NULL;
    box->state = BOX_CLOSED;
    box->turn = 0;
    box->kind = place->kind;
}

/*
 * @routine 80049104 ItemBoxesSetOut
 * WHAT IT DOES: Sets out the item boxes once their list is loaded.
 * HOW: Takes memory for as many as the list has and sets up each.
 * Entry: the task. Exit: nothing.
 */
void ItemBoxesSetOut(ItemBoxes *o) {
    s32 i;

    o->count = o->file->count;
    o->boxes = TaskGetBlock(o->count * sizeof(ItemBox));
    for (i = 0; i < o->count; i++) {
        ItemBoxPlaceOne(o, i);
    }
    TaskSetStep(ItemBoxesRun);
}

/*
 * @routine 800491CC ItemBoxesRun
 * WHAT IT DOES: Runs all item boxes.
 * HOW: One after the other.
 * Entry: the task. Exit: nothing.
 */
void ItemBoxesRun(ItemBoxes *o) {
    s32 i;

    for (i = 0; i < o->count; i++) {
        ItemBoxRun(&o->boxes[i], o);
    }
}

/*
 * @routine 80049230 ItemBoxesFree
 * WHAT IT DOES: Gives back the memory of the item boxes.
 * HOW: Frees the two model files, the boxes and the list.
 * Entry: the task. Exit: nothing.
 */
void ItemBoxesFree(ItemBoxes *o) {
    o->shapes = BlockFree(o->shapes);
    o->pictures = BlockFree(o->pictures);
    o->boxes = BlockFree(o->boxes);
    o->file = BlockFree(o->file);
}

/*
 * @routine 80049280 ItemBoxesMake
 * WHAT IT DOES: Puts a set of item boxes on the course.
 * HOW: Makes their task.
 * Entry: which set. Exit: nothing.
 */
void ItemBoxesMake(s32 set) {
    ItemBoxes *o;

    o = TaskStart(ItemBoxesLoad, 0, 0, 0xEA);
    if (o != NULL) {
        o->set = set;
    }
}
