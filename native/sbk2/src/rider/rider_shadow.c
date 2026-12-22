/* A rider's shadow: nine points on the snow around him with a picture over them. */
#include "sbk2.h"

#define SHADOW_DARK 0x50
#define SHADOW_DOTS 32
#define VIEWS 4
#define SQUASHED 0x800000 /* rider_flags: he is drawn out of shape and throws no shadow */
/* the corners, middles and ends of the picture, half a dot inside it */
#define NEAR_EDGE -0x20
#define MIDDLE 0x3E0
#define FAR_EDGE 0x7E0

extern Gfx *draw_list_end;    /* where the next drawing command goes */
extern s16 drawn_last;     /* which kind of drawing is set up */
extern Xform unturned_place;
extern Gfx race_data[];
extern Vec3i shadow_offsets[SHADOW_POINTS]; /* the points, seen from the rider */

/*
 * @routine 820B9500 RiderShadowDraw
 * WHAT IT DOES: Draws a rider's shadow in one view.
 * HOW: The first view of the tick makes the points, seen from the first of them, and the matrix; the others use the same. A soft round
 *   picture is laid over four squares, and the shadow goes from tick to tick with its first point.
 * Entry: the rider. Exit: nothing; shadow_is_new is 0 when the points are made.
 */
void RiderShadowDraw(Player *p) {
    s32 i;

    if (p->shadow_is_new != 0) {
        p->shadow_corners = PictureAlloc(SHADOW_POINTS * sizeof(Vtx));
        if (p->shadow_corners != NULL) {
            for (i = 0; i < SHADOW_POINTS; i++) {
                p->shadow_corners[i].v.ob[0] = (p->shadow[i].x - p->shadow[0].x) >> 14;
                p->shadow_corners[i].v.ob[1] = (p->shadow[i].y - p->shadow[0].y) >> 14;
                p->shadow_corners[i].v.ob[2] = (p->shadow[i].z - p->shadow[0].z) >> 14;
                p->shadow_corners[i].v.cn[0] = 0;
                p->shadow_corners[i].v.cn[1] = 0;
                p->shadow_corners[i].v.cn[2] = 0;
                p->shadow_corners[i].v.cn[3] = SHADOW_DARK;
            }
            p->shadow_corners[0].v.tc[0] = NEAR_EDGE;
            p->shadow_corners[0].v.tc[1] = NEAR_EDGE;
            p->shadow_corners[1].v.tc[0] = MIDDLE;
            p->shadow_corners[1].v.tc[1] = NEAR_EDGE;
            p->shadow_corners[2].v.tc[0] = FAR_EDGE;
            p->shadow_corners[2].v.tc[1] = NEAR_EDGE;
            p->shadow_corners[3].v.tc[0] = NEAR_EDGE;
            p->shadow_corners[3].v.tc[1] = MIDDLE;
            p->shadow_corners[4].v.tc[0] = MIDDLE;
            p->shadow_corners[4].v.tc[1] = MIDDLE;
            p->shadow_corners[5].v.tc[0] = FAR_EDGE;
            p->shadow_corners[5].v.tc[1] = MIDDLE;
            p->shadow_corners[6].v.tc[0] = NEAR_EDGE;
            p->shadow_corners[6].v.tc[1] = FAR_EDGE;
            p->shadow_corners[7].v.tc[0] = MIDDLE;
            p->shadow_corners[7].v.tc[1] = FAR_EDGE;
            p->shadow_corners[8].v.tc[0] = FAR_EDGE;
            p->shadow_corners[8].v.tc[1] = FAR_EDGE;
        }
        p->shadow_matrix = PictureAlloc(sizeof(Mtx));
        if (p->shadow_matrix != NULL) {
            unturned_place.t = p->shadow[0];
            MatrixFromXformSmall(&unturned_place, p->shadow_matrix);
        }
        p->shadow_is_new = 0;
    }
    if (p->shadow_corners != NULL && p->shadow_matrix != NULL) {
        gSPMatrixOf(draw_list_end++, p->shadow_matrix, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW, p->shadow, 0);
        gSPDisplayList(draw_list_end++, race_data);
        drawn_last = -1;
        gDPLoadTextureBlock_4b(draw_list_end++, p->effect_pictures->shade, G_IM_FMT_I, SHADOW_DOTS, SHADOW_DOTS, 0, G_TX_CLAMP, G_TX_CLAMP, 5, 5, 0, 0);
        gSPVertex(draw_list_end++, p->shadow_corners, SHADOW_POINTS, 0);
        gSP2Triangles(draw_list_end++, 0, 1, 3, 1, 4, 3);
        gSP2Triangles(draw_list_end++, 1, 2, 5, 5, 4, 1);
        gSP2Triangles(draw_list_end++, 3, 4, 7, 7, 6, 3);
        gSP2Triangles(draw_list_end++, 4, 5, 7, 5, 8, 7);
    }
}

/*
 * @routine 820B98CC RiderShadowPlace
 * WHAT IT DOES: Lays a rider's shadow on the snow and has it drawn in every view.
 * HOW: Nine points around where he stands, each at the height of the ground under it. He throws none while he is drawn out of shape.
 * Entry: the rider. Exit: nothing; shadow_is_new tells the drawing that the points are new.
 */
void RiderShadowPlace(Player *p) {
    Race *race;
    s32 cell;
    s32 i;

    race = SceneMemory();
    for (i = 0; i < SHADOW_POINTS; i++) {
        p->shadow[i].x = p->heading.t.x + shadow_offsets[i].x;
        p->shadow[i].z = p->heading.t.z + shadow_offsets[i].z;
        cell = GroundFindCell(p, &race->ground, p->ground_cell, &p->shadow[i]);
        p->shadow[i].y = GroundHeightGet(&race->ground, cell, &p->shadow[i]);
    }
    p->shadow_is_new = 1;
    if (!(p->rider_flags & SQUASHED)) {
        for (i = 0; i < VIEWS; i++) {
            DrawAdd(i, 1, RiderShadowDraw, p);
        }
    }
}
