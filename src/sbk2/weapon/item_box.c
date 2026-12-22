/* The item boxes of a course. A rider with 100 coins who touches one gets a
 * shot or an item, picked by chance and by his place in the race. */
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
    /* 0x2C */ s32 more_pictures;
    /* 0x30 */ Mtx *mtx;
    /* 0x34 */ u8 pad34[8];
} Model; /* 0x3C */

typedef struct ItemBoxPlace {
    /* 0x0 */ s16 kind;  /* 0 sells shots, 1 items; -1 ends the list */
    /* 0x2 */ u16 turn;
    /* 0x4 */ Vec3i at;
} ItemBoxPlace; /* 0x10 */

enum { BOX_CLOSED = 0, BOX_OPENING = 1, BOX_OPEN = 2, BOX_CLOSING = 3 };

typedef struct ItemBox {
    /* 0x00 */ Model sign;
    /* 0x3C */ Model box;
    /* 0x78 */ s32 height;   /* of the ground it stands on */
    /* 0x7C */ s16 turn;     /* the sign's */
    /* 0x7E */ s16 wait;
    /* 0x80 */ s8 state;
    /* 0x81 */ s8 kind;
} ItemBox; /* 0x84 */

typedef struct Race {
    /* 0x00 */ u8 pad00[0x5B];
    /* 0x5B */ u8 free_slots;     /* how many more loose things may lie about */
    /* 0x5C */ u8 pad5C[0x1A];
    /* 0x76 */ u8 paused;
    /* 0x77 */ u8 pad77[0x2];
    /* 0x79 */ u8 signals;        /* start signals that still count */
} Race;

/* a course's list in the cartridge: where it starts and ends, and its size when unpacked */
typedef struct PackedFile {
    s32 start;
    s32 end;
    s32 size;
} PackedFile;

typedef struct ItemBoxes {
    /* 0x00 */ void *shapes;
    /* 0x04 */ void *pictures;
    /* 0x08 */ ItemBox *boxes;
    /* 0x0C */ s32 *file;         /* starts with the list's offset */
    /* 0x10 */ ItemBoxPlace *places;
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
extern Xform identity_matrix;     /* the identity */
extern ModelParts shot_box_model; /* a box of shots, a box of items, and their signs */
extern ModelParts item_box_model;
extern ModelParts shot_sign_model;
extern ModelParts item_sign_model;
extern u16 frame_counter;       /* counts the frames */

/* a box and a place by number; the number comes first in the sum, as in the original */
#define BOX_AT(list, i) ((ItemBox *)((i) * sizeof(ItemBox) + (u32)(list)))
#define PLACE_AT(list, i) ((ItemBoxPlace *)((i) * sizeof(ItemBoxPlace) + (u32)(list)))

void *TaskStart();
void TaskSetStep();
void TaskSetEnd();
void *CommonLoadPlainFile(void);
void *CommonLoadPackedFile(void);
u8 RandomNext(void);
u8 RandomNextSecond(void);
u8 RandomAt(u8 at);
Player *TouchFindRider(Vec3i *at, s32 owner, s32 radius);
void SoundAt(Vec3i *at, s32 sound);
void PurseAddCoins(Player *rider, s32 coins);
s32 Sine(s32 angle);
void TurnY(void *m, u16 turn);
void SeenModelShow();
void FacingModelShow();
void BoxBurstMake(Xform *at, s32 kind);
void ItemBoxesSetOut(ItemBoxes *o);
void ItemBoxesRun(ItemBoxes *o);
void ItemBoxesFree(ItemBoxes *o);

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

    if (rider->rider_flags & 0x1000000) {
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

/*
 * @routine 80048AE8 ItemBoxRun
 * WHAT IT DOES: Runs one item box: sells, opens, and comes back.
 * HOW: A rider touches it a little &at the ground. One without the coins only hears a sound, unless is_computer lets him
 *   have it for what he has. Item 7 leaves a thing on the course: when too few places for those are free it is
 *   turned into item 10. While nobody buys, one number of the common walk is used up each frame. The sign turns
 *   half round, the box is gone; then it turns back and the box falls into place from &at. The sign bobs up and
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
                if (rider->coins >= 100 || rider->is_computer != 0) {
                    PurseAddCoins(rider, -100);
                    if (box->kind != 0) {
                        if (rider->item == 7) {
                            race->free_slots++;
                        }
                        rider->item = ItemBoxPickItem(rider, o);
                        if (race->free_slots < 6 && rider->item == 7) {
                            rider->item = 10;
                        }
                        if (rider->item == 7) {
                            race->free_slots--;
                        }
                        rider->just_given[0] |= 2;
                    } else {
                        rider->weapon = ItemBoxPickShot(rider, o);
                        rider->weapon_shots = 3;
                        rider->just_given[0] |= 1;
                    }
                    SoundAt(&box->box.at.t, 8);
                } else {
                    SoundAt(&box->box.at.t, 9);
                }
            } else if (race->signals == 0) {
                RandomNextSecond();
            }
        }
        break;
    case BOX_OPENING:
        if (box->turn != 0x1000) {
            if (race->paused == 0) {
                box->turn = (box->turn + 0x100) & 0x1FFF;
            }
            TurnY(&box->sign.at, box->turn);
        } else {
            box->state++;
            box->wait = 4;
        }
        break;
    case BOX_OPEN:
        if (race->paused == 0) {
            box->wait--;
        }
        if (box->wait == 0) {
            box->state++;
        }
        break;
    case BOX_CLOSING:
        if (box->turn != 0) {
            if (race->paused == 0) {
                box->turn = (box->turn + 0x100) & 0x1FFF;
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
            box->box.at.t.y -= 0x60000;
        }
        for (i = 0; i < 4; i++) {
            SeenModelShow(i, &box->box);
        }
    }
    box->sign.at.t.y = box->height;
    box->sign.at.t.y += Sine((frame_counter << 8) & 0x1F00) * 32 + 0x200000;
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
    o->file = LoadPacked(item_box_files[o->set].start, item_box_files[o->set].end, item_box_files[o->set].size);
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
    o->boxes[i].height = o->places[i].at.y;
    BOX_AT(o->boxes, i)->sign.at = identity_matrix;
    BOX_AT(o->boxes, i)->sign.at.t = PLACE_AT(o->places, i)->at;
    if (o->places[i].kind == 0) {
        o->boxes[i].sign.parts = &shot_sign_model;
    } else {
        o->boxes[i].sign.parts = &item_sign_model;
    }
    o->boxes[i].sign.shapes = o->shapes;
    o->boxes[i].sign.pictures = o->pictures;
    o->boxes[i].sign.more_pictures = 0;
    TurnY(&o->boxes[i].box.at, o->places[i].turn);
    BOX_AT(o->boxes, i)->box.at.t = PLACE_AT(o->places, i)->at;
    if (o->places[i].kind == 0) {
        o->boxes[i].box.parts = &shot_box_model;
    } else {
        o->boxes[i].box.parts = &item_box_model;
    }
    o->boxes[i].box.shapes = o->shapes;
    o->boxes[i].box.pictures = o->pictures;
    o->boxes[i].box.more_pictures = 0;
    o->boxes[i].state = BOX_CLOSED;
    o->boxes[i].turn = 0;
    o->boxes[i].kind = o->places[i].kind;
}

/*
 * @routine 80049104 ItemBoxesSetOut
 * WHAT IT DOES: Sets out the item boxes once their list is loaded.
 * HOW: Counts the list, takes memory for that many and sets up each.
 * Entry: the task. Exit: nothing.
 */
void ItemBoxesSetOut(ItemBoxes *o) {
    s32 i;

    o->places = (ItemBoxPlace *)((u8 *)o->file + *o->file);
    o->count = 0;
    while (o->places[o->count].kind != -1) {
        o->count++;
    }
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
