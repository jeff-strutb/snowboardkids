/* The glints of trick_glints.c for other tricks: the same but for the palette. */
#include "sbk.h"

#define FILE_EFFECTS 28
#define FIRST_IMAGE 0x39
#define PALETTE 0x12
#define RIDER_REVERSED 0x400

typedef struct Glints {
    OBJECT_HEAD(Glints); /* arg: the rider */
    Vec3i pos[2];
    Vec3i offset[2];     /* from the rider's feet */
    Mtx *mtx[2];
    s8 moved;            /* the matrices must be made again */
    s8 age;
} Glints;

extern Gfx *gfx_next;          /* where the frame's next drawing command goes */
extern Mtx *billboard_mtx;          /* the current view's matrix */
extern Xform xform_identity;         /* no turn, no move */
extern u8 first_view_of_frame;            /* the frame's first view is being drawn */
extern Gfx cutout_setup_dl[];                /* sets up: see-through sprites */
extern Vtx second_glint_square[];                /* the square they are drawn on */
extern s16 loaded_blocks[];                /* the loaded files' handles */
extern u8 race_paused;                   /* the race is paused */
extern void *scene_draw_list_4;

void *MemoryAddress(s32 handle);
void SpriteFindRecoloured(void *file, u16 index, u16 palette_index, void **image, void **palette);
void DrawQueueAdd(void **layer, void (*draw)(), void *o);
void ObjectFree(void *o);
void ObjectSetUpdate(void *o, void (*update)());
Mtx *MatrixMake(Xform *place);
s32 ViewDrawsPoint(Vec3i *pos);

/*
 * @routine 8005098C SecondGlintsDraw
 * WHAT IT DOES: Draws the two glints into the current view, with a palette of
 *   their own.
 * HOW: The matrices are made on the first view that sees the first glint and
 *   kept for the others. Four frames to an image, a 16 by 16 one.
 * Entry: the glints. Exit: nothing.
 */
void SecondGlintsDraw(Glints *o) {
    Xform place;
    void *image;
    void *palette;
    s32 unused[2];

    if (first_view_of_frame != 0) {
        o->moved = 1;
    }
    if (ViewDrawsPoint(&o->pos[0])) {
        if (o->moved != 0) {
            o->moved = 0;
            place = xform_identity;
            place.x = o->pos[0].x;
            place.y = o->pos[0].y;
            place.z = o->pos[0].z;
            o->mtx[0] = MatrixMake(&place);
            place.x = o->pos[1].x;
            place.y = o->pos[1].y;
            place.z = o->pos[1].z;
            o->mtx[1] = MatrixMake(&place);
        }
        if (o->mtx[1] != NULL) {
            SpriteFindRecoloured(MemoryAddress(loaded_blocks[FILE_EFFECTS]), (o->age >> 2) + FIRST_IMAGE, PALETTE, &image, &palette);
            gSPDisplayList(gfx_next++, cutout_setup_dl);
            gDPLoadTextureBlock_4b(gfx_next++, image, G_IM_FMT_CI, 16, 16, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
            gDPLoadTLUT_pal16(gfx_next++, 0, palette);
            gSPMatrix(gfx_next++, o->mtx[0], G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
            gSPMatrix(gfx_next++, billboard_mtx, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);
            gSPVertex(gfx_next++, second_glint_square, 4, 0);
            gSP2Triangles(gfx_next++, 3, 2, 1, 3, 1, 0);
            gSPMatrix(gfx_next++, o->mtx[1], G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
            gSPMatrix(gfx_next++, billboard_mtx, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);
            gSPVertex(gfx_next++, second_glint_square, 4, 0);
            gSP2Triangles(gfx_next++, 3, 2, 1, 3, 1, 0);
        }
    }
}

/*
 * @routine 80050D84 SecondGlintsUpdate
 * WHAT IT DOES: Runs the glints for 24 frames, moving with the rider.
 * HOW: Their offsets stay as they were at the start.
 * Entry: the glints. Exit: nothing.
 */
void SecondGlintsUpdate(Glints *o) {
    if (race_paused == 0) {
        o->age++;
        o->pos[0].x = riders[o->arg].drawn_pos.x + o->offset[0].x;
        o->pos[0].y = riders[o->arg].drawn_pos.y + o->offset[0].y;
        o->pos[0].z = riders[o->arg].drawn_pos.z + o->offset[0].z;
        o->pos[1].x = riders[o->arg].drawn_pos.x + o->offset[1].x;
        o->pos[1].y = riders[o->arg].drawn_pos.y + o->offset[1].y;
        o->pos[1].z = riders[o->arg].drawn_pos.z + o->offset[1].z;
        if (o->age == 24) {
            ObjectFree(o);
            return;
        }
    }
    if (o->age < 0) {
        o->age = 0;
    }
    DrawQueueAdd(&scene_draw_list_4, SecondGlintsDraw, o);
}

/*
 * @routine 80050E80 SecondGlintsInit
 * WHAT IT DOES: Starts the glints at the two ends of one edge of the board.
 * HOW: The edge depends on which way round the rider stands.
 * Entry: the glints. Exit: nothing.
 */
void SecondGlintsInit(Glints *o) {
    o->age = -1;
    if (riders[o->arg].flags & RIDER_REVERSED) {
        o->offset[0].x = riders[o->arg].board_corners[0].x - riders[o->arg].drawn_pos.x;
        o->offset[0].y = riders[o->arg].board_corners[0].y - riders[o->arg].drawn_pos.y;
        o->offset[0].z = riders[o->arg].board_corners[0].z - riders[o->arg].drawn_pos.z;
        o->offset[1].x = riders[o->arg].board_corners[2].x - riders[o->arg].drawn_pos.x;
        o->offset[1].y = riders[o->arg].board_corners[2].y - riders[o->arg].drawn_pos.y;
        o->offset[1].z = riders[o->arg].board_corners[2].z - riders[o->arg].drawn_pos.z;
    } else {
        o->offset[0].x = riders[o->arg].board_corners[1].x - riders[o->arg].drawn_pos.x;
        o->offset[0].y = riders[o->arg].board_corners[1].y - riders[o->arg].drawn_pos.y;
        o->offset[0].z = riders[o->arg].board_corners[1].z - riders[o->arg].drawn_pos.z;
        o->offset[1].x = riders[o->arg].board_corners[3].x - riders[o->arg].drawn_pos.x;
        o->offset[1].y = riders[o->arg].board_corners[3].y - riders[o->arg].drawn_pos.y;
        o->offset[1].z = riders[o->arg].board_corners[3].z - riders[o->arg].drawn_pos.z;
    }
    SecondGlintsUpdate(o);
    ObjectSetUpdate(o, SecondGlintsUpdate);
}
