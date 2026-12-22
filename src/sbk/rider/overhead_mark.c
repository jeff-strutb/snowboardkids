/* The mark that opens over a rider while attack_coming is set, and turns with him. */
#include "sbk.h"

#define FILE_SHOTS 30
#define FIRST_IMAGE 0x24
#define LAST_STEP 5
#define RIDER_NO_MARK 0x2000  /* in flags: it is not shown */

typedef struct OverheadMark {
    OBJECT_HEAD(OverheadMark); /* arg: the rider */
    Vec3i pos;
    Mtx *mtx;
    u8 pad28[6];
    u8 step;                  /* its image */
    u8 moved;                 /* its matrix must be made again */
} OverheadMark;

extern Gfx *gfx_next;          /* where the frame's next drawing command goes */
extern Mtx *billboard_mtx;          /* the current view's matrix */
extern Xform xform_identity;         /* no turn, no move */
extern u8 first_view_of_frame;            /* the frame's first view is being drawn */
extern Gfx cutout_setup_dl[];                /* sets up: see-through sprites */
extern Vtx overhead_mark_square[];                /* the square it is drawn on */
extern s16 loaded_blocks[];                /* the loaded files' handles */
extern void *scene_draw_list_3;

void OverheadMarkAwait(OverheadMark *o);
void *MemoryAddress(s32 handle);
void SpriteFind(void *file, u16 index, void **image, void **palette);
void DrawQueueAdd(void **layer, void (*draw)(), void *o);
Mtx *MatrixMake(Xform *place);
void ObjectSetUpdate(void *o, void (*update)());
void TurnXY(Xform *place, s16 up, s16 around);
void TurnPoint(Xform *place, Vec3i *from, Vec3i *to);

/*
 * @routine 80054130 OverheadMarkDraw
 * WHAT IT DOES: Draws the mark into the current view.
 * HOW: The matrix is made on the frame's first view and kept for the others.
 * Entry: the mark. Exit: nothing.
 */
void OverheadMarkDraw(OverheadMark *o) {
    void *image;
    void *palette;
    s32 unused[3];
    Xform place;

    if (first_view_of_frame != 0) {
        o->moved = 1;
    }
    if (o->moved != 0) {
        o->moved = 0;
        place = xform_identity;
        place.x = o->pos.x;
        place.y = o->pos.y;
        place.z = o->pos.z;
        o->mtx = MatrixMake(&place);
    }
    if (o->mtx != NULL) {
        gSPDisplayList(gfx_next++, cutout_setup_dl);
        SpriteFind(MemoryAddress(loaded_blocks[FILE_SHOTS]), o->step + FIRST_IMAGE, &image, &palette);
        gDPLoadTextureBlock_4b(gfx_next++, image, G_IM_FMT_CI, 32, 32, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
        gDPLoadTLUT_pal16(gfx_next++, 0, palette);
        gSPMatrix(gfx_next++, o->mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        gSPMatrix(gfx_next++, billboard_mtx, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);
        gSPVertex(gfx_next++, overhead_mark_square, 4, 0);
        gSP2Triangles(gfx_next++, 3, 2, 1, 3, 1, 0);
    }
}

/*
 * @routine 80054460 OverheadMarkUpdate
 * WHAT IT DOES: Runs the mark while it is shown.
 * HOW: It opens in six images and stays at the last until attack_coming is 0. Its place
 *   is an offset turned as the rider is, added to where he stands.
 * Entry: the mark. Exit: nothing.
 */
void OverheadMarkUpdate(OverheadMark *o) {
    Xform turned;
    Vec3i offset;

    if (riders[o->arg].flags & RIDER_NO_MARK) {
        ObjectSetUpdate(o, OverheadMarkAwait);
    } else {
        if (o->step != LAST_STEP) {
            o->step++;
        } else if (riders[o->arg].attack_coming == 0) {
            ObjectSetUpdate(o, OverheadMarkAwait);
        }
        offset.x = 0x40000;
        offset.y = 0x180000;
        offset.z = 0;
        TurnXY(&turned, riders[o->arg].pitch, riders[o->arg].heading);
        TurnPoint(&turned, &offset, &o->pos);
        o->pos.x += riders[o->arg].drawn_pos.x;
        o->pos.y += riders[o->arg].drawn_pos.y;
        o->pos.z += riders[o->arg].drawn_pos.z;
        DrawQueueAdd(&scene_draw_list_3, OverheadMarkDraw, o);
    }
}

/*
 * @routine 800545D0 OverheadMarkAwait
 * WHAT IT DOES: Waits until the rider gets the mark.
 * HOW: The step is set to -1, which the first frame makes 0.
 * Entry: the mark. Exit: nothing.
 */
void OverheadMarkAwait(OverheadMark *o) {
    if (!(riders[o->arg].flags & RIDER_NO_MARK)) {
        if (riders[o->arg].attack_coming != 0) {
            o->step = 0xFF;
            ObjectSetUpdate(o, OverheadMarkUpdate);
        }
    }
}
