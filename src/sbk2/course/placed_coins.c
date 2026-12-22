/* The coins that float in rows over a course. */
#include "sbk2.h"

typedef struct Coin {
    /* 0x0 */ s8 shown;  /* below 0 ends the list */
    /* 0x1 */ s8 seen;   /* bit 1: in no view since the last frame */
    /* 0x2 */ s16 wait;  /* before a taken one may come back */
    /* 0x4 */ Vec3i at;
} Coin; /* 0x10 */

typedef struct Image {
    void *image;
    void *palette;
    u16 width;
    u16 height;
} Image; /* 0xC */

typedef struct Race {
    /* 0x00 */ u8 pad00[0x44];
    /* 0x44 */ Vtx *corners;       /* the corners of all flat pictures, four each */
} Race;

/* a course's list in the cartridge: where it starts and ends, and its size when unpacked */
typedef struct PackedFile {
    s32 start;
    s32 end;
    s32 size;
} PackedFile;

typedef struct Coins {
    /* 0x00 */ Mtx *mtx;
    /* 0x04 */ Vtx *corners;
    /* 0x08 */ Coin *coins;
    /* 0x0C */ void *pictures;
    /* 0x10 */ s32 *file;    /* starts with the list's offset */
    /* 0x14 */ s16 set;
    /* 0x16 */ s16 count;
    /* 0x18 */ s16 frame;    /* of the spin, 0 to 5 */
} Coins;

extern PackedFile coin_files[];
extern u8 coin_file[];      /* the coin's pictures in the cartridge */
extern u8 coin_file_end[];
extern Xform unturned_place;     /* not turned, to be moved to a place */
extern u16 frame_counter;       /* counts the frames */
extern Gfx picture_setup[];     /* set up for flat pictures */
extern Gfx *draw_list_end;      /* where the display list goes on */
extern Mtx *view_turn_matrix;      /* turns flat things to the view */
extern s16 drawn_last;       /* the last picture loaded */

/* a coin by its number; the number comes first in the sum, as in the original */
#define COIN_AT(list, i) ((Coin *)((i) * sizeof(Coin) + (u32)(list)))

void *TaskStart();
void TaskSetStep();
void TaskSetEnd();
Player *TouchFindRider(Vec3i *at, s32 owner, s32 radius);
void SoundAt(Vec3i *at, s32 sound);
void PurseAddCoins(Player *rider, s32 coins);
void MatrixFromXform(Xform *from, Mtx *to);
void DrawAdd(u16 view, s32 list, void (*draw)(), void *o);
void SheetFindPicture(void *bank, u16 index, Image *found);
s32 PlaceTooFar(Vec3i *at);
void PlacedCoinsSetOut(Coins *o);
void PlacedCoinsRun(Coins *o);
void PlacedCoinsFree(Coins *o);
void PlacedCoinsDraw(Coins *o);

/*
 * @routine 80047750 PlacedCoinsLoad
 * WHAT IT DOES: Starts the loading of the coins: their pictures and the list of this course.
 * HOW: Both are packed in the cartridge; the lists stand in a table.
 * Entry: the task, its set filled in. Exit: nothing.
 */
void PlacedCoinsLoad(Coins *o) {
    o->pictures = LoadPacked(coin_file, coin_file_end, 0x388);
    o->file = LoadPacked(coin_files[o->set].start, coin_files[o->set].end, coin_files[o->set].size);
    o->mtx = NULL;
    TaskSetEnd(PlacedCoinsFree);
    TaskSetStep(PlacedCoinsSetOut);
}

/*
 * @routine 800477E4 PlacedCoinsSetOut
 * WHAT IT DOES: Sets out the coins once their list is loaded.
 * HOW: Counts it, shows all of them and makes a matrix for each place.
 * Entry: the task. Exit: nothing.
 */
void PlacedCoinsSetOut(Coins *o) {
    Race *race;
    s32 i;

    race = SceneMemory();
    o->corners = &race->corners[8];
    o->coins = (Coin *)((u8 *)o->file + *o->file);
    o->frame = 0;
    o->count = 0;
    while (o->coins[o->count].shown >= 0) {
        o->count++;
    }
    o->mtx = TaskGetBlock(o->count * sizeof(Mtx));
    for (i = 0; i < o->count; i++) {
        o->coins[i].shown = 1;
        unturned_place.t = COIN_AT(o->coins, i)->at;
        MatrixFromXform(&unturned_place, &o->mtx[i]);
    }
    TaskSetStep(PlacedCoinsRun);
}

/*
 * @routine 800478FC PlacedCoinsRun
 * WHAT IT DOES: Spins the coins and gives 100 to the rider who touches one.
 * HOW: The spin goes on every second frame. A taken coin stays away for 30 frames and then until no view has it in sight.
 * Entry: the task. Exit: nothing.
 */
void PlacedCoinsRun(Coins *o) {
    Player *rider;
    s32 i;

    if (frame_counter & 1) {
        o->frame++;
    }
    if (o->frame >= 6) {
        o->frame = 0;
    }
    for (i = 0; i < o->count; i++) {
        if (o->coins[i].shown == 0) {
            if (o->coins[i].wait != 0) {
                o->coins[i].wait--;
            } else if (o->coins[i].seen == 0) {
                o->coins[i].shown = 1;
            }
        } else {
            rider = TouchFindRider(&o->coins[i].at, -1, 0x100000);
            if (rider != NULL) {
                SoundAt(&o->coins[i].at, 7);
                o->coins[i].shown = 0;
                o->coins[i].wait = 30;
                PurseAddCoins(rider, 100);
            }
        }
        o->coins[i].seen = 2;
    }
    for (i = 0; i < 4; i++) {
        DrawAdd(i, 4, PlacedCoinsDraw, o);
    }
}

/*
 * @routine 80047A64 PlacedCoinsFree
 * WHAT IT DOES: Gives back the memory of the coins.
 * HOW: Frees the matrices, the pictures and the list.
 * Entry: the task. Exit: nothing.
 */
void PlacedCoinsFree(Coins *o) {
    o->mtx = BlockFree(o->mtx);
    o->pictures = BlockFree(o->pictures);
    o->file = BlockFree(o->file);
}

/*
 * @routine 80047AA8 PlacedCoinsDraw
 * WHAT IT DOES: Draws the coins one view can see.
 * HOW: All show the same picture, loaded once. Notes for each coin whether this view has it in sight, taken or not.
 * Entry: the task. Exit: nothing.
 */
void PlacedCoinsDraw(Coins *o) {
    Image image;
    s32 i;

    gSPDisplayList(draw_list_end++, picture_setup);
    drawn_last = -1;
    SheetFindPicture(o->pictures, o->frame, &image);
    gDPLoadTextureBlock_4b(draw_list_end++, image.image, G_IM_FMT_CI, image.width, image.height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
    gDPLoadTLUT_pal16(draw_list_end++, 0, image.palette);
    for (i = 0; i < o->count; i++) {
        if (PlaceTooFar(&o->coins[i].at) == 0) {
            o->coins[i].seen = 1;
            if (o->coins[i].shown != 0) {
                gSPMatrix(draw_list_end++, &o->mtx[i], G_MTX_LOAD);
                gSPMatrix(draw_list_end++, view_turn_matrix, G_MTX_MUL);
                gSPVertex(draw_list_end++, o->corners, 4, 0);
                gSP2Triangles(draw_list_end++, 0, 3, 2, 2, 1, 0);
            }
        } else {
            o->coins[i].seen &= 1;
        }
    }
}

/*
 * @routine 80047E7C PlacedCoinsMake
 * WHAT IT DOES: Puts a set of coins on the course.
 * HOW: Makes their task.
 * Entry: which set. Exit: nothing.
 */
void PlacedCoinsMake(s32 set) {
    Coins *o;

    o = TaskStart(PlacedCoinsLoad, 0, 0, 0xD3);
    if (o != NULL) {
        o->set = set;
    }
}
