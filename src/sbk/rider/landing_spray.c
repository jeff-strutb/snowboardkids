/* What a rider throws up on landing: sixteen specks that fly outwards. */
#include "sbk.h"

#define FILE_EFFECTS 28
#define SPECKS 16
#define GROUND_SILENT 4
#define SOUND_LAND 0x11
#define SOUND_LAND_OTHER 0x12

typedef struct Speck {
    OBJECT_HEAD(Speck); /* arg: what the ground is */
    Vec3i pos;
    Vec3i speed;
    s16 shown;
    s16 wait;
    Mtx *mtx;
    s16 alpha;
    void *image;
    void *palette;
    u8 pad44[9];
    u8 direction;
    u8 moved;    /* its matrix must be made again */
    u8 rider;
} Speck;

extern Gfx *gfx_next;          /* where the frame's next drawing command goes */
extern Mtx *billboard_mtx;          /* the current view's matrix */
extern Xform xform_identity;         /* no turn, no move */
extern u8 first_view_of_frame;            /* the frame's first view is being drawn */
extern Gfx puff_setup_dl[];                /* sets up: a sprite in one colour, see-through */
extern Vtx landing_speck_square[];                /* the square it is drawn on */
extern s16 speck_directions[SPECKS * 2];    /* up and around for each: two rings of eight */
extern Vec3i speck_start;                /* from the rider to where a speck starts */
extern Vec3i speck_speed;                /* its speed, both before turning */
extern u16 ground_images[];                /* the effect file's image for each kind of ground */
extern s16 loaded_blocks[];                /* the loaded files' handles */
extern u8 race_paused;                   /* the race is paused */
extern void *scene_draw_list_7;

s32 RandomDraw(void);
void *MemoryAddress(s32 handle);
void SpriteFind(void *file, u16 index, void **image, void **palette);
void DrawQueueAdd(void **layer, void (*draw)(), void *o);
void ObjectFree(void *o);
void ObjectSetUpdate(void *o, void (*update)());
Mtx *MatrixMake(Xform *place);
s32 ViewDrawsPoint(Vec3i *pos);
s32 GroundSprayKind(s32 ground);
void *ObjectMakeRawWithArg(void (*update)(), u16 pool, s32 priority, s32 arg);
void SoundRequestOnce(s16 sound, Vec3i *pos, s16 volume, s16 priority);
void TurnXY(Xform *place, s16 up, s16 around);
void TurnPoint(Xform *place, Vec3i *from, Vec3i *to);

/*
 * @routine 8004EFF8 LandingSpeckDraw
 * WHAT IT DOES: Draws a speck into the current view.
 * HOW: The matrix is made on the first view that sees it and kept for the others.
 * Entry: the speck. Exit: nothing.
 */
void LandingSpeckDraw(Speck *o) {
    s32 unused;
    Xform place;
    s32 unused2[4];

    if (first_view_of_frame != 0) {
        o->moved = 1;
    }
    if (ViewDrawsPoint(&o->pos)) {
        if (o->moved != 0) {
            o->moved = 0;
            place = xform_identity;
            place.x = o->pos.x;
            place.y = o->pos.y;
            place.z = o->pos.z;
            o->mtx = MatrixMake(&place);
        }
        if (o->mtx != NULL) {
            gSPDisplayList(gfx_next++, puff_setup_dl);
            gDPSetPrimColor(gfx_next++, 0, 0, 255, 255, 255, o->alpha);
            gDPLoadTextureBlock_4b(gfx_next++, o->image, G_IM_FMT_CI, 16, 16, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
            gDPLoadTLUT_pal16(gfx_next++, 0, o->palette);
            gSPMatrix(gfx_next++, o->mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
            gSPMatrix(gfx_next++, billboard_mtx, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);
            gSPVertex(gfx_next++, landing_speck_square, 4, 0);
            gSP2Triangles(gfx_next++, 3, 2, 1, 3, 1, 0);
        }
    }
}

/*
 * @routine 8004F33C LandingSpeckUpdate
 * WHAT IT DOES: Runs a speck: waits, flies, falls and fades.
 * HOW: Each frame a quarter less upward speed and 0x10 less alpha; gone at
 *   none.
 * Entry: the speck. Exit: nothing.
 */
void LandingSpeckUpdate(Speck *o) {
    if (race_paused == 0) {
        if (o->wait != 0) {
            o->wait--;
            return;
        }
        o->pos.x += o->speed.x;
        o->pos.y += o->speed.y;
        o->pos.z += o->speed.z;
        o->speed.y -= 0x4000;
        o->alpha -= 0x10;
        if (o->alpha <= 0) {
            ObjectFree(o);
            return;
        }
    }
    if (o->shown == 0) {
        o->shown++;
    }
    DrawQueueAdd(&scene_draw_list_7, LandingSpeckDraw, o);
}

/*
 * @routine 8004F3FC LandingSpeckInit
 * WHAT IT DOES: Starts a speck at its rider's feet.
 * HOW: Its number gives a direction, by which one start and one speed are
 *   turned. It waits up to three frames. On ground 0 it starts higher.
 * Entry: the speck. Exit: nothing.
 */
void LandingSpeckInit(Speck *o) {
    Player *rider;
    s32 unused[2];
    Xform turned;
    Vec3i start;
    s32 unused1;

    o->alpha = 0xFF;
    o->wait = RandomDraw() & 3;
    SpriteFind(MemoryAddress(loaded_blocks[FILE_EFFECTS]), ground_images[o->arg], &o->image, &o->palette);
    rider = &riders[o->rider];
    o->pos.x = rider->drawn_pos.x;
    o->pos.y = rider->drawn_pos.y;
    o->pos.z = rider->drawn_pos.z;
    TurnXY(&turned, speck_directions[o->direction * 2], speck_directions[o->direction * 2 + 1]);
    TurnPoint(&turned, &speck_start, &start);
    o->pos.x += start.x;
    o->pos.y += start.y;
    o->pos.z += start.z;
    TurnPoint(&turned, &speck_speed, &o->speed);
    if (o->arg == 0) {
        o->pos.y += 0x60000;
    }
    LandingSpeckUpdate(o);
    ObjectSetUpdate(o, LandingSpeckUpdate);
}

/*
 * @routine 8004F55C LandingSprayMake
 * WHAT IT DOES: Makes the spray and the sound of a landing.
 * HOW: Sixteen specks, one to each direction. Ground of kind 1 has a sound of
 *   its own, kind 4 makes nothing.
 * Entry: the rider's number, the ground's number. Exit: nothing.
 */
void LandingSprayMake(s16 rider, s16 ground) {
    s32 i;
    s32 kind;
    Speck *o;

    kind = GroundSprayKind(ground);
    if (kind != GROUND_SILENT) {
        if (kind == 1) {
            SoundRequestOnce(SOUND_LAND_OTHER, &riders[rider].pos, 0x7F, 0x32);
        } else {
            SoundRequestOnce(SOUND_LAND, &riders[rider].pos, 0x7F, 0x32);
        }
        for (i = 0; i < SPECKS; i++) {
            o = ObjectMakeRawWithArg(LandingSpeckInit, 5, 2, kind);
            if (o != NULL) {
                o->rider = rider;
                o->direction = i;
            }
        }
    }
}
