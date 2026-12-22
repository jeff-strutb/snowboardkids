/* The items that lie about on a course, free for whoever comes first. */
#include "sbk2.h"

#define ITEM_PICTURES 7         /* the pictures of the items stand after those of the shots */

typedef struct LyingItems {
    /* 0x00 */ Mtx *mtx;                /* a place for each */
    /* 0x04 */ Vtx *corners;
    /* 0x08 */ LyingItemPlace *items;   /* the file's, with what is taken noted */
    /* 0x0C */ const SpriteSheet *pictures;
    /* 0x10 */ const LyingItemsFile *file;
    /* 0x14 */ s16 set;
    /* 0x16 */ s16 count;
} LyingItems;

extern PackedFile lying_item_files[];
extern Gfx picture_setup[];     /* set up for flat pictures */

/*
 * @routine 80044D1C LyingItemsLoad
 * WHAT IT DOES: Starts the loading of the lying items: their pictures and the list of this course.
 * HOW: Both are packed in the cartridge; the lists stand in a table.
 * Entry: the task, its set filled in. Exit: nothing.
 */
void LyingItemsLoad(LyingItems *o) {
    o->pictures = LoadPacked(FILE_ITEM_PICTURES_LARGE);
    o->file = LoadPacked(lying_item_files[o->set].file);
    o->items = NULL;
    o->mtx = NULL;
    TaskSetEnd(LyingItemsFree);
    TaskSetStep(LyingItemsSetOut);
}

/*
 * @routine 80044DB0 LyingItemsSetOut
 * WHAT IT DOES: Sets out the lying items once their list is loaded.
 * HOW: Copies it, shows all of them and makes a matrix for each place.
 * Entry: the task. Exit: nothing.
 */
void LyingItemsSetOut(LyingItems *o) {
    Race *race;
    s32 i;

    race = SceneMemory();
    o->corners = &race->corners[0xF8];
    o->count = o->file->count;
    o->items = TaskGetBlock(o->count * sizeof(LyingItemPlace));
    o->mtx = TaskGetBlock(o->count * sizeof(Mtx));
    for (i = 0; i < o->count; i++) {
        o->items[i] = o->file->places[i];
        o->items[i].shown = 1;
        unturned_place.t = o->items[i].at;
        MatrixFromXform(&unturned_place, &o->mtx[i]);
    }
    TaskSetStep(LyingItemsRun);
}

/*
 * @routine 80044EC4 LyingItemsRun
 * WHAT IT DOES: Gives a lying item to the rider who touches it.
 * HOW: A shot comes three times, or nine against the boss of course 11; one that is taken stays away.
 * Entry: the task. Exit: what the rider holds.
 */
void LyingItemsRun(LyingItems *o) {
    Race *race;
    Player *rider;
    s32 i;

    race = SceneMemory();
    for (i = 0; i < o->count; i++) {
        if (o->items[i].shown != 0) {
            rider = TouchFindRider(&o->items[i].at, -1, 0x100000);
            if (rider != NULL && rider->boss == KIND_RIDER) {
                if (o->items[i].kind == 0) {
                    rider->weapon = o->items[i].item;
                    rider->weapon_shots = 3;
                    if (race->mode == MODE_BOSS_11) {
                        rider->weapon_shots = 9;
                    }
                    rider->goods_new |= GOODS_NEW_SHOT;
                } else {
                    rider->item = o->items[i].item;
                    rider->goods_new |= GOODS_NEW_ITEM;
                }
                o->items[i].shown = 0;
                SoundAt(&o->items[i].at, 8);
            }
        }
    }
    for (i = 0; i < 4; i++) {
        DrawAdd(i, 4, LyingItemsDraw, o);
    }
}

/*
 * @routine 80045010 LyingItemsFree
 * WHAT IT DOES: Gives back the memory of the lying items.
 * HOW: Frees the matrices, the pictures, the list and its copy.
 * Entry: the task. Exit: nothing.
 */
void LyingItemsFree(LyingItems *o) {
    o->mtx = BlockFree(o->mtx);
    o->items = BlockFree(o->items);
    o->pictures = BlockFree(o->pictures);
    o->file = BlockFree(o->file);
}

/*
 * @routine 80045054 LyingItemsDraw
 * WHAT IT DOES: Draws the lying items one view can see.
 * HOW: Pictures 0 to 6 are the shots, the items follow; a picture is loaded only when it differs from the last one.
 * Entry: the task. Exit: nothing.
 */
void LyingItemsDraw(LyingItems *o) {
    FoundPicture found;
    s32 last;
    s32 picture;
    s32 i;

    last = -1;
    gSPDisplayList(draw_list_end++, picture_setup);
    drawn_last = -1;
    for (i = 0; i < o->count; i++) {
        if (PlaceTooFar(&o->items[i].at) == 0 && o->items[i].shown != 0) {
            picture = o->items[i].item;
            if (o->items[i].kind != 0) {
                picture += ITEM_PICTURES;
            }
            if (picture != last) {
                SheetFindPicture(o->pictures, picture, &found);
                gDPLoadTextureBlock_4b(draw_list_end++, found.image, G_IM_FMT_CI, found.width, found.height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
                gDPLoadTLUT_pal16(draw_list_end++, 0, found.palette);
                last = picture;
            }
            gSPMatrixOf(draw_list_end++, &o->mtx[i], G_MTX_LOAD, o, i);
            gSPMatrixFacing(draw_list_end++);
            gSPVertex(draw_list_end++, o->corners, 4, 0);
            gSP2Triangles(draw_list_end++, 0, 3, 2, 2, 1, 0);
        }
    }
}

/*
 * @routine 80045434 LyingItemsMake
 * WHAT IT DOES: Puts a set of lying items on the course.
 * HOW: Makes their task.
 * Entry: which set. Exit: nothing.
 */
void LyingItemsMake(s32 set) {
    LyingItems *o;

    o = TaskStart(LyingItemsLoad, 0, 0, 0xD3);
    if (o != NULL) {
        o->set = set;
    }
}
