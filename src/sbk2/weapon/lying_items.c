/* The items that lie about on a course, free for whoever comes first. */
#include "sbk2.h"

typedef struct LyingItem {
    /* 0x0 */ s8 shown;  /* below 0 ends the list */
    /* 0x1 */ s8 kind;   /* 0 a shot, else an item */
    /* 0x2 */ s16 item;
    /* 0x4 */ Vec3i at;
} LyingItem; /* 0x10 */

typedef struct Image {
    void *image;
    void *palette;
    u16 width;
    u16 height;
} Image; /* 0xC */

typedef struct Race {
    /* 0x00 */ u8 pad00[0x44];
    /* 0x44 */ Vtx *corners;       /* the corners of all flat pictures, four each */
    /* 0x48 */ u8 pad48[0x32];
    /* 0x7A */ u8 mode;
} Race;

/* a course's list in the cartridge: where it starts and ends, and its size when unpacked */
typedef struct PackedFile {
    s32 start;
    s32 end;
    s32 size;
} PackedFile;

typedef struct LyingItems {
    /* 0x00 */ Mtx *mtx;
    /* 0x04 */ Vtx *corners;
    /* 0x08 */ LyingItem *items;
    /* 0x0C */ void *pictures;
    /* 0x10 */ s32 *file;        /* starts with the list's offset */
    /* 0x14 */ s16 set;
    /* 0x16 */ s16 count;
} LyingItems;

extern PackedFile lying_item_files[];
extern u8 shots_and_items_large_file[];      /* the item pictures in the cartridge */
extern u8 shots_and_items_large_file_end[];
extern Xform unturned_place;     /* not turned, to be moved to a place */
extern Gfx picture_setup[];     /* set up for flat pictures */
extern Gfx *draw_list_end;      /* where the display list goes on */
extern Mtx *view_turn_matrix;      /* turns flat things to the view */
extern s16 drawn_last;       /* the last picture loaded */

/* an item by its number; the number comes first in the sum, as in the original */
#define ITEM_AT(list, i) ((LyingItem *)((i) * sizeof(LyingItem) + (u32)(list)))

void *TaskStart();
void TaskSetStep();
void TaskSetEnd();
Player *TouchFindRider(Vec3i *at, s32 owner, s32 radius);
void SoundAt(Vec3i *at, s32 sound);
void MatrixFromXform(Xform *from, Mtx *to);
void DrawAdd(u16 view, s32 list, void (*draw)(), void *o);
void SheetFindPicture(void *bank, u16 index, Image *found);
s32 PlaceTooFar(Vec3i *at);
void LyingItemsSetOut(LyingItems *o);
void LyingItemsRun(LyingItems *o);
void LyingItemsFree(LyingItems *o);
void LyingItemsDraw(LyingItems *o);

/*
 * @routine 80044D1C LyingItemsLoad
 * WHAT IT DOES: Starts the loading of the lying items: their pictures and the list of this course.
 * HOW: Both are packed in the cartridge; the lists stand in a table.
 * Entry: the task, its set filled in. Exit: nothing.
 */
void LyingItemsLoad(LyingItems *o) {
    o->pictures = LoadPacked(shots_and_items_large_file, shots_and_items_large_file_end, 0x2608);
    o->file = LoadPacked(lying_item_files[o->set].start, lying_item_files[o->set].end, lying_item_files[o->set].size);
    o->mtx = NULL;
    TaskSetEnd(LyingItemsFree);
    TaskSetStep(LyingItemsSetOut);
}

/*
 * @routine 80044DB0 LyingItemsSetOut
 * WHAT IT DOES: Sets out the lying items once their list is loaded.
 * HOW: Counts it, shows all of them and makes a matrix for each place.
 * Entry: the task. Exit: nothing.
 */
void LyingItemsSetOut(LyingItems *o) {
    Race *race;
    s32 i;

    race = SceneMemory();
    o->corners = &race->corners[0xF8];
    o->items = (LyingItem *)((u8 *)o->file + *o->file);
    o->count = 0;
    while (o->items[o->count].shown >= 0) {
        o->count++;
    }
    o->mtx = TaskGetBlock(o->count * sizeof(Mtx));
    for (i = 0; i < o->count; i++) {
        o->items[i].shown = 1;
        unturned_place.t = ITEM_AT(o->items, i)->at;
        MatrixFromXform(&unturned_place, &o->mtx[i]);
    }
    TaskSetStep(LyingItemsRun);
}

/*
 * @routine 80044EC4 LyingItemsRun
 * WHAT IT DOES: Gives a lying item to the rider who touches it.
 * HOW: A shot comes three times, or nine in mode 3; one that is taken stays away.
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
            if (rider != NULL && rider->boss == 0) {
                if (o->items[i].kind == 0) {
                    rider->weapon = o->items[i].item;
                    rider->weapon_shots = 3;
                    if (race->mode == 3) {
                        rider->weapon_shots = 9;
                    }
                    rider->just_given[0] |= 1;
                } else {
                    rider->item = o->items[i].item;
                    rider->just_given[0] |= 2;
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
 * HOW: Frees the matrices, the pictures and the list.
 * Entry: the task. Exit: nothing.
 */
void LyingItemsFree(LyingItems *o) {
    o->mtx = BlockFree(o->mtx);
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
    Image image;
    s32 last;
    s32 picture;
    s32 i;

    last = -1;
    gSPDisplayList(draw_list_end++, picture_setup);
    drawn_last = -1;
    for (i = 0; i < o->count; i++) {
        if (PlaceTooFar(&o->items[i].at) == 0 && o->items[i].shown != 0) {
            if (o->items[i].kind == 0) {
                picture = o->items[i].item;
            } else {
                picture = o->items[i].item + 7;
            }
            if (picture != last) {
                SheetFindPicture(o->pictures, picture, &image);
                gDPLoadTextureBlock_4b(draw_list_end++, image.image, G_IM_FMT_CI, image.width, image.height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
                gDPLoadTLUT_pal16(draw_list_end++, 0, image.palette);
                last = picture;
            }
            gSPMatrix(draw_list_end++, &o->mtx[i], G_MTX_LOAD);
            gSPMatrix(draw_list_end++, view_turn_matrix, G_MTX_MUL);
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
