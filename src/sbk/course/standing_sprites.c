/* The flat pictures that stand at fixed places of a course and stop riders. */
#include "sbk.h"

typedef struct {
    s8 kind;      /* the picture too; -1 ends the list */
    Vec3i at;     /* 0x4 */
} StandingPlace; /* 0x10 */

typedef struct StandingSprites {
    OBJECT_HEAD(StandingSprites);
    Mtx *mtx;     /* 0x18: one for each place */
} StandingSprites;

extern s16 loaded_blocks[];              /* handles of the loaded files */
extern s16 course;                /* the course */
extern Gfx *gfx_next;               /* where the display list goes on */
extern void *scene_draw_list_5;
extern Mtx *billboard_mtx;               /* turns flat things to the view */
extern Vtx standing_sprite_corners[];              /* four corners for each kind */
extern Gfx flat_drawing_begin[];              /* set up for flat pictures */
extern Gfx flat_drawing_end[];              /* and back again */
extern StandingPlace *standing_sprite_lists[];   /* the places of each course */
extern Mtx mtx_identity;                /* the identity */

void osWritebackDCache(void *vaddr, s32 nbytes);
s32 MemoryTake(s32 size);
void *MemoryAddress(s32 handle);
void SpriteFindSized(void *bank, u16 index, void **image, void **palette, s16 *width, s16 *height);
void DrawQueueAdd(void **list, void (*draw)(), void *o);
void MatrixSetPlace(Mtx *mtx, Vec3i *at);
s32 ViewDrawsPoint(Vec3i *at);
void ObjectSetUpdate(void *o, void (*update)());
void TouchPushRiders(Vec3i *at, s32 radius, s32 height, u16 how);
void TouchPushSlowRiders(Vec3i *at, s32 radius, s32 height, s32 push, s16 how);

/*
 * @routine 8006A894 StandingSpritesDraw
 * WHAT IT DOES: Draws the standing pictures that can be seen.
 * HOW: The kind is the number in the sprite bank. Picture and palette are
 *   loaded only when they differ from the last one's, in the size the bank
 *   gives; each kind has its own four corners.
 * Entry: the object. Exit: nothing.
 */
void StandingSpritesDraw(StandingSprites *o) {
    StandingPlace *place;
    s32 i;
    void *image;
    void *palette;
    s16 width;
    s16 height;
    s16 last;
    s32 unused[2];

    last = -1;
    gSPDisplayList(gfx_next++, flat_drawing_begin);
    place = standing_sprite_lists[course];
    for (i = 0; place->kind != -1; place++, i++) {
        if (ViewDrawsPoint(&place->at)) {
            if (last != place->kind) {
                last = place->kind;
                SpriteFindSized(MemoryAddress(loaded_blocks[28]), last, &image, &palette, &width, &height);
                gDPLoadTextureBlock_4b(gfx_next++, image, G_IM_FMT_CI, width, height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
                gDPLoadTLUT_pal16(gfx_next++, 0, palette);
            }
            gSPMatrix(gfx_next++, &o->mtx[i], G_MTX_LOAD);
            gSPMatrix(gfx_next++, billboard_mtx, G_MTX_MUL);
            gSPVertex(gfx_next++, &standing_sprite_corners[place->kind * 4], 4, 0);
            gSP1Quadrangle(gfx_next++, 3, 2, 1, 0);
        }
    }
    gSPDisplayList(gfx_next++, flat_drawing_end);
}

/*
 * @routine 8006ACE8 StandingSpritesUpdate
 * WHAT IT DOES: Lets the standing pictures act on the riders.
 * HOW: Kinds 0 and 1 are broad and block, kind 2 is a thin post. The rest
 *   is only looked at. All are tried, near a view or not.
 * Entry: the object. Exit: nothing.
 */
void StandingSpritesUpdate(StandingSprites *o) {
    StandingPlace *place;

    for (place = standing_sprite_lists[course]; place->kind != -1; place++) {
        switch (place->kind) {
        case 0:
        case 1:
            TouchPushRiders(&place->at, 0xC0000, 0x600000, 2);
            break;
        case 2:
            TouchPushSlowRiders(&place->at, 0x20000, 0x40000, 0x30000, 4);
            break;
        }
    }
    DrawQueueAdd(&scene_draw_list_5, StandingSpritesDraw, o);
}

/*
 * @routine 8006AE00 StandingSpritesInit
 * WHAT IT DOES: Sets up the standing pictures of the course.
 * HOW: Counts the list, takes memory for one matrix each and makes them, the
 *   identity moved to the place.
 * Entry: the object. Exit: nothing.
 */
void StandingSpritesInit(Object *arg) {
    StandingSprites *o = (StandingSprites *)arg;
    StandingPlace *list;
    StandingPlace *place;
    s32 i;
    s32 count;

    list = standing_sprite_lists[course];
    count = 0;
    place = list;
    while (place->kind != -1) {
        count++;
        place++;
    }
    if (count != 0) {
        place = list;
        loaded_blocks[33] = MemoryTake(count * sizeof(Mtx));
        o->mtx = MemoryAddress(loaded_blocks[33]);
        for (i = 0; i < count; i++) {
            o->mtx[i] = mtx_identity;
            MatrixSetPlace(&o->mtx[i], &place->at);
            place++;
        }
        osWritebackDCache(o->mtx, count * sizeof(Mtx));
    }
    ObjectSetUpdate(o, StandingSpritesUpdate);
}
