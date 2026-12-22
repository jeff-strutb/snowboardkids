/* The flash beside a rider who fires a shot. */
#include "sbk.h"

#define FILE_EFFECTS 28
#define FIRST_IMAGE 0x36
#define SOUND_SHOT 9
#define RIDER_REVERSED 0x400

typedef struct Flash {
    OBJECT_HEAD(Flash); /* arg: the rider */
    Vec3i pos;
    Vec3i offset; /* from the rider's body, turning with it */
    Mtx *mtx;
    u8 pad34;
    s8 moved;     /* its matrix must be made again */
    s8 age;
} Flash;

extern Gfx *gfx_next;          /* where the frame's next drawing command goes */
extern Mtx *billboard_mtx;          /* the current view's matrix */
extern Xform xform_identity;         /* no turn, no move */
extern u8 first_view_of_frame;            /* the frame's first view is being drawn */
extern Gfx flat_drawing_begin[];                /* sets up: see-through sprites */
extern Gfx flat_drawing_end[];                /* and back */
extern Vtx muzzle_flash_square[];                /* the square it is drawn on */
extern s16 loaded_blocks[];                /* the loaded files' handles */
extern u8 race_paused;                   /* the race is paused */
extern void *scene_draw_list_4;

void *MemoryAddress(s32 handle);
void SpriteFind(void *file, u16 index, void **image, void **palette);
void DrawQueueAdd(void **layer, void (*draw)(), void *o);
void ObjectFree(void *o);
void ObjectSetUpdate(void *o, void (*update)());
Mtx *MatrixMake(Xform *place);
s32 ViewDrawsPoint(Vec3i *pos);
void SoundRequestOnce(s16 sound, Vec3i *pos, s16 volume, s16 priority);
void TurnPoint(Xform *place, Vec3i *from, Vec3i *to);

/*
 * @routine 8004EAA8 MuzzleFlashDraw
 * WHAT IT DOES: Draws the flash into the current view.
 * HOW: The matrix is made on the first view that sees it and kept for the
 *   others. Two frames to an image, a 16 by 16 one.
 * Entry: the flash. Exit: nothing.
 */
void MuzzleFlashDraw(Flash *o) {
    Xform place;
    void *image;
    void *palette;
    s32 unused;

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
            SpriteFind(MemoryAddress(loaded_blocks[FILE_EFFECTS]), (o->age >> 1) + FIRST_IMAGE, &image, &palette);
            gSPDisplayList(gfx_next++, flat_drawing_begin);
            gDPLoadTextureBlock_4b(gfx_next++, image, G_IM_FMT_CI, 16, 16, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
            gDPLoadTLUT_pal16(gfx_next++, 0, palette);
            gSPMatrix(gfx_next++, o->mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
            gSPMatrix(gfx_next++, billboard_mtx, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);
            gSPVertex(gfx_next++, muzzle_flash_square, 4, 0);
            gSP2Triangles(gfx_next++, 3, 2, 1, 3, 1, 0);
            gSPDisplayList(gfx_next++, flat_drawing_end);
        }
    }
}

/*
 * @routine 8004EE0C MuzzleFlashUpdate
 * WHAT IT DOES: Runs the flash for six frames, staying with the rider.
 * HOW: The offset is turned by the matrix of the rider's first body part and
 *   added to that part's place.
 * Entry: the flash. Exit: nothing.
 */
void MuzzleFlashUpdate(Flash *o) {
    if (race_paused == 0) {
        o->age++;
        if (o->age == 6) {
            ObjectFree(o);
            return;
        }
    }
    if (o->age < 0) {
        o->age = 0;
    }
    TurnPoint(&riders[o->arg].part_places[0], &o->offset, &o->pos);
    o->pos.x += riders[o->arg].part_places[0].x;
    o->pos.y += riders[o->arg].part_places[0].y;
    o->pos.z += riders[o->arg].part_places[0].z;
    DrawQueueAdd(&scene_draw_list_4, MuzzleFlashDraw, o);
}

/*
 * @routine 8004EF24 MuzzleFlashInit
 * WHAT IT DOES: Starts the flash and plays the sound of the shot.
 * HOW: The flash is on the other side of a rider who stands the other way round.
 * Entry: the flash. Exit: nothing.
 */
void MuzzleFlashInit(Flash *o) {
    o->age = -1;
    o->offset.z = 0;
    o->offset.y = 0x280000;
    o->offset.x = 0x400000;
    if (riders[o->arg].flags & RIDER_REVERSED) {
        o->offset.x = -o->offset.x;
    }
    SoundRequestOnce(SOUND_SHOT, &riders[o->arg].pos, 0x7F, 0x32);
    MuzzleFlashUpdate(o);
    ObjectSetUpdate(o, MuzzleFlashUpdate);
}
