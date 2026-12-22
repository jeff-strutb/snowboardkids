/* The coins that float in rows over a course. */
#include "course_things.h"

typedef struct Coins {
    /* 0x00 */ Mtx *matrices;          /* one for each coin */
    /* 0x04 */ const Vtx *corners;
    /* 0x08 */ CoinPlace *coins;       /* the course's list, to write in; seen has bit 1: in no view since the last tick */
    /* 0x0C */ const SpriteSheet *pictures;
    /* 0x10 */ const CoinsFile *file;      /* the list as it is loaded, until the coins are set out */
    /* 0x14 */ s16 set;
    /* 0x16 */ s16 count;
    /* 0x18 */ s16 frame;    /* of the spin, 0 to 5 */
} Coins;
TASK_FITS(Coins);

extern PackedFile coin_files[];
extern u16 frame_counter;       /* the steps */
extern Gfx picture_setup[];     /* set up for flat pictures */

/*
 * @routine 80047750 PlacedCoinsLoad
 * WHAT IT DOES: Loads the pictures of the coins and the list of this course.
 * HOW: The pictures are one file for all courses; the lists stand in a table.
 * Entry: the task, its set filled in. Exit: nothing.
 */
void PlacedCoinsLoad(Coins *o) {
    o->pictures = LoadPacked(FILE_COIN_PICTURE);
    o->file = LoadPacked(coin_files[o->set].file);
    o->matrices = NULL;
    o->coins = NULL;
    TaskSetEnd(PlacedCoinsFree);
    TaskSetStep(PlacedCoinsSetOut);
}

/*
 * @routine 800477E4 PlacedCoinsSetOut
 * WHAT IT DOES: Sets out the coins of this course.
 * HOW: Copies the list, for it is written in, shows all of them and makes a matrix for each place.
 * Entry: the task. Exit: nothing.
 */
void PlacedCoinsSetOut(Coins *o) {
    Race *race;
    s32 i;

    race = SceneMemory();
    o->corners = &race->corners[8];
    o->frame = 0;
    o->count = o->file->count;
    o->coins = TaskGetBlock(o->count * sizeof(CoinPlace));
    o->matrices = TaskGetBlock(o->count * sizeof(Mtx));
    for (i = 0; i < o->count; i++) {
        o->coins[i] = o->file->places[i];
        o->coins[i].shown = 1;
        unturned_place.t = o->coins[i].at;
        MatrixFromXform(&unturned_place, &o->matrices[i]);
    }
    o->file = BlockFree(o->file);
    TaskSetStep(PlacedCoinsRun);
}

/*
 * @routine 800478FC PlacedCoinsRun
 * WHAT IT DOES: Spins the coins and gives 100 to the rider who touches one.
 * HOW: The spin goes on every second step. A taken coin stays away for 30 steps and then until no view has it in sight.
 * Entry: the task. Exit: nothing.
 */
void PlacedCoinsRun(Coins *o) {
    CoinPlace *coin;
    Player *rider;
    s32 i;

    if (TickWhole()) {
        if (frame_counter & 1) {
            o->frame++;
        }
        if (o->frame >= 6) {
            o->frame = 0;
        }
    }
    for (i = 0; i < o->count; i++) {
        coin = &o->coins[i];
        if (coin->shown == 0) {
            if (TickWhole()) {
                if (coin->wait != 0) {
                    coin->wait--;
                } else if (coin->seen == 0) {
                    coin->shown = 1;
                }
            }
        } else {
            rider = TouchFindRider(&coin->at, -1, 0x100000);
            if (rider != NULL) {
                SoundAt(&coin->at, 7);
                coin->shown = 0;
                coin->wait = 30;
                PurseAddCoins(rider, 100);
            }
        }
        coin->seen = 2;
    }
    for (i = 0; i < VIEWS; i++) {
        DrawAdd(i, 4, PlacedCoinsDraw, o);
        ViewLook(i, PlacedCoinsLook, o);
    }
}

/*
 * @routine 80047A64 PlacedCoinsFree
 * WHAT IT DOES: Gives back the memory of the coins.
 * HOW: Frees the matrices, the pictures, the list and its copy.
 * Entry: the task. Exit: nothing.
 */
void PlacedCoinsFree(Coins *o) {
    o->matrices = BlockFree(o->matrices);
    o->pictures = BlockFree(o->pictures);
    o->file = BlockFree(o->file);
    o->coins = BlockFree(o->coins);
}

/*
 * WHAT IT DOES: Notes for each coin whether a view has it in sight, taken or not.
 * HOW: What counts is how far the console showed things: whether a coin comes back must not hang on how far one sees
 *   here. The console noted it while it drew them; here a view that is not drawn looks too (ViewLook).
 * Entry: the task. Exit: nothing.
 */
void PlacedCoinsLook(void *task) {
    Coins *o;
    CoinPlace *coin;
    s32 i;

    o = task;
    for (i = 0; i < o->count; i++) {
        coin = &o->coins[i];
        if (PlaceWasTooFar(&coin->at) == 0) {
            coin->seen = 1;
        } else {
            coin->seen &= 1;
        }
    }
}

/*
 * @routine 80047AA8 PlacedCoinsDraw
 * WHAT IT DOES: Draws the coins one view can see.
 * HOW: All show the same picture, loaded once.
 * Entry: the task. Exit: nothing.
 */
void PlacedCoinsDraw(Coins *o) {
    CoinPlace *coin;
    FoundPicture image;
    s32 i;

    gSPDisplayList(draw_list_end++, picture_setup);
    drawn_last = -1;
    SheetFindPicture(o->pictures, o->frame, &image);
    gDPLoadTextureBlock_4b(draw_list_end++, image.image, G_IM_FMT_CI, image.width, image.height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
    gDPLoadTLUT_pal16(draw_list_end++, 0, image.palette);
    for (i = 0; i < o->count; i++) {
        coin = &o->coins[i];
        if (coin->shown != 0 && PlaceTooFar(&coin->at) == 0) {
            gSPMatrixOf(draw_list_end++, &o->matrices[i], G_MTX_LOAD, &o->matrices[i], 0);
            gSPMatrixFacing(draw_list_end++);
            gSPVertex(draw_list_end++, o->corners, 4, 0);
            gSP2Triangles(draw_list_end++, 0, 3, 2, 2, 1, 0);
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
