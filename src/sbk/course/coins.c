/* The coins of a course: the ones that float in rows over the snow. */
#include "sbk.h"

typedef struct {
    s16 shown;    /* 0 while it is taken */
    s16 frame;    /* where in the spin it starts, -1 ends the list */
    Vec3i at;     /* 0x4 */
} Coin; /* 0x10 */

typedef struct Coins {
    OBJECT_HEAD(Coins);
    Mtx *mtx;     /* 0x18: one for each coin */
    s16 frame;    /* 0x1C: of the spin, 0 to 5 */
    s16 count;    /* 0x1E */
} Coins;

extern s16 loaded_blocks[];         /* handles of the loaded files */
extern s16 course;           /* the course */
extern s16 frame_counter;           /* counts the frames */
extern Gfx *gfx_next;          /* where the display list goes on */
extern void *scene_draw_list_5;
extern Mtx *billboard_mtx;          /* turns flat things to the view */
extern Coin *coin_lists[];       /* the coins of each course */
extern Vtx coin_corners[];         /* the corners of a coin */
extern Gfx flat_drawing_begin[];         /* set up for flat pictures */
extern Gfx flat_drawing_end[];         /* and back again */
extern Mtx mtx_identity;           /* the identity */

void osWritebackDCache(void *vaddr, s32 nbytes);
s32 MemoryTake(s32 size);
void *MemoryAddress(s32 handle);
void SpriteFind(void *bank, u16 index, void **image, void **palette);
void DrawQueueAdd(void **list, void (*draw)(), void *o);
void MatrixSetPlace(Mtx *mtx, Vec3i *at);
s32 ViewAnyNear(Vec3i *at);
s32 ViewDrawsPoint(Vec3i *at);
void ObjectSetUpdate(void *o, void (*update)());
void SoundRequestOnce(s16 sound, Vec3i *at, s16 volume, s16 priority);
s32 TouchTestRider(Vec3i *at, s32 radius, s32 height, s16 player);
void RiderEarnMoney(Player *player, s32 coins);
void CoinsReset(Coins *o);

/*
 * @routine 80066ABC CoinsDraw
 * WHAT IT DOES: Draws the coins that can be seen.
 * HOW: Skips taken coins and those outside the view. A coin's picture is its
 *   own frame plus the common one, 4 on in the bank; picture and palette are
 *   loaded only when they differ from the last coin's.
 * Entry: the object. Exit: nothing.
 */
void CoinsDraw(Object *arg) {
    Coins *o = (Coins *)arg;
    Coin *coin;
    s32 i;
    s32 unused[2];
    void *image;
    void *palette;
    s16 last;

    last = -1;
    gSPDisplayList(gfx_next++, flat_drawing_begin);
    coin = coin_lists[course];
    for (i = 0; coin->frame != -1; coin++, i++) {
        if (coin->shown != 0 && ViewDrawsPoint(&coin->at)) {
            if (last != coin->frame + o->frame) {
                last = coin->frame + o->frame;
                SpriteFind(MemoryAddress(loaded_blocks[28]), last + 4, &image, &palette);
                gDPLoadTextureBlock_4b(gfx_next++, image, G_IM_FMT_CI, 16, 16, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
                gDPLoadTLUT_pal16(gfx_next++, 0, palette);
            }
            gSPMatrix(gfx_next++, &o->mtx[i], G_MTX_LOAD);
            gSPMatrix(gfx_next++, billboard_mtx, G_MTX_MUL);
            gSPVertex(gfx_next++, coin_corners, 4, 0);
            gSP1Quadrangle(gfx_next++, 3, 2, 1, 0);
        }
    }
    gSPDisplayList(gfx_next++, flat_drawing_end);
}

/*
 * @routine 80066E10 CoinsUpdate
 * WHAT IT DOES: Spins the coins and gives 100 to the rider who touches one.
 * HOW: The frame goes on every second frame. Only coins near a view are
 *   looked at; the riders are tried in order and the first one takes it. A
 *   taken coin comes back as soon as no view is near.
 * Entry: the object. Exit: nothing.
 */
void CoinsUpdate(Coins *o) {
    Coin *coin;

    coin = coin_lists[course];
    if ((frame_counter & 1) != 0) {
        o->frame++;
    }
    if (o->frame >= 6) {
        o->frame = 0;
    }
    for (; coin->frame != -1; coin++) {
        if (ViewAnyNear(&coin->at)) {
            if (coin->shown != 0) {
                if (TouchTestRider(&coin->at, 0x68000, 0xC0000, 0)) {
                    RiderEarnMoney(&riders[0], 100);
                    coin->shown = 0;
                    SoundRequestOnce(0x1A, &coin->at, 0x7F, 0x32);
                    continue;
                }
                if (TouchTestRider(&coin->at, 0x68000, 0xC0000, 1)) {
                    RiderEarnMoney(&riders[1], 100);
                    coin->shown = 0;
                    SoundRequestOnce(0x1A, &coin->at, 0x7F, 0x32);
                    continue;
                }
                if (TouchTestRider(&coin->at, 0x68000, 0xC0000, 2)) {
                    RiderEarnMoney(&riders[2], 100);
                    coin->shown = 0;
                    SoundRequestOnce(0x1A, &coin->at, 0x7F, 0x32);
                    continue;
                }
                if (TouchTestRider(&coin->at, 0x68000, 0xC0000, 3)) {
                    RiderEarnMoney(&riders[3], 100);
                    coin->shown = 0;
                    SoundRequestOnce(0x1A, &coin->at, 0x7F, 0x32);
                    continue;
                }
            }
        } else {
            coin->shown = 1;
        }
    }
    DrawQueueAdd(&scene_draw_list_5, CoinsDraw, o);
}

/*
 * @routine 80067034 CoinsReset
 * WHAT IT DOES: Puts every coin of the course back in its place.
 * HOW: Marks each as shown and makes its matrix, the identity moved to where
 *   the coin floats.
 * Entry: the object. Exit: nothing.
 */
void CoinsReset(Coins *o) {
    Coins *list = o;
    Coin *coin;
    s32 i;

    coin = coin_lists[course];
    for (i = 0; i < list->count; i++) {
        coin->shown = 1;
        o->mtx[i] = mtx_identity;
        MatrixSetPlace(&o->mtx[i], &coin->at);
        coin++;
    }
    osWritebackDCache(o->mtx, o->count * sizeof(Mtx));
}

/*
 * @routine 8006713C CoinsInit
 * WHAT IT DOES: Sets up the coins of the course.
 * HOW: Counts the list and takes memory for one matrix each. A course without
 *   coins leaves the object as it is.
 * Entry: the object. Exit: nothing.
 */
void CoinsInit(Object *arg) {
    Coins *o = (Coins *)arg;
    Coin *coin;

    o->count = 0;
    for (coin = coin_lists[course]; coin->frame != -1; coin++) {
        o->count++;
    }
    if (o->count != 0) {
        loaded_blocks[36] = MemoryTake(o->count * sizeof(Mtx));
        o->mtx = MemoryAddress(loaded_blocks[36]);
        CoinsReset(o);
        ObjectSetUpdate(arg, CoinsUpdate);
    }
}
