/* A rider's shadow: nine points on the snow around him with a picture over them. */
#include "sbk2.h"

#define SHADOW_POINTS 9
#define SHADOW_DARK 0x50
#define SEARCH_HEIGHT 0x100000
#define VIEWS 4
#define SQUASHED 0x800000 /* rider_flags: he is drawn out of shape and throws no shadow */
#define G_IM_FMT_I 4
/* the corners, middles and ends of the picture, half a dot inside it */
#define NEAR_EDGE -0x20
#define MIDDLE 0x3E0
#define FAR_EDGE 0x7E0

/* the scene of the race, as far as it is used here */
typedef struct Race {
    /* 0x00 */ u8 pad00[0x30];
    /* 0x30 */ s32 ground[5];
} Race;

/* a picture out of a sheet */
typedef struct Picture {
    /* 0x00 */ void *dots;
    /* 0x04 */ void *colors;
    /* 0x08 */ u16 width;
    /* 0x0A */ u16 height;
} Picture;

/* a rider's record again, with the shadow's points, which player.h leaves out */
typedef struct RiderShadow {
    /* 0x000 */ u8 pad000[0xA10];
    /* 0xA10 */ Vec3i shadow[SHADOW_POINTS]; /* the first is the one under him */
} RiderShadow;
#define SHADOW(p) (((RiderShadow *)(p))->shadow)
#define CORNERS(p) ((Vtx *)(p)->shadow_vertices)

extern Gfx *draw_list_end;    /* where the next drawing command goes */
extern s16 drawn_last;     /* which kind of drawing is set up */
extern Xform unturned_place;
extern Gfx race_data[];
extern Vec3i shadow_offsets[SHADOW_POINTS]; /* the points, seen from the rider */

void *PictureAlloc();
void MatrixFromXformSmall();
void SheetFindPicture();
s32 GroundFindCell();
s32 GroundHeightGet();
void DrawAdd(u16 view, s32 priority, void (*draw)(), void *of);

/*
 * @routine 820B9500 RiderShadowDraw
 * WHAT IT DOES: Draws a rider's shadow in one view.
 * HOW: The first view of the frame makes the points, seen from the first of them, and the matrix; the others use the same. A soft round
 *   picture of 32 by 32 dots is laid over four squares.
 * Entry: the rider. Exit: nothing; shadow_is_new is 0 when the points are made.
 */
void RiderShadowDraw(Player *p) {
    Picture picture;
    s32 i;

    if (p->shadow_is_new != 0) {
        p->shadow_vertices = (s32)PictureAlloc(SHADOW_POINTS * sizeof(Vtx));
        if (p->shadow_vertices != 0) {
            for (i = 0; i < SHADOW_POINTS; i++) {
                CORNERS(p)[i].v.ob[0] = (SHADOW(p)[i].x - SHADOW(p)[0].x) >> 14;
                CORNERS(p)[i].v.ob[1] = (SHADOW(p)[i].y - SHADOW(p)[0].y) >> 14;
                CORNERS(p)[i].v.ob[2] = (SHADOW(p)[i].z - SHADOW(p)[0].z) >> 14;
                CORNERS(p)[i].v.cn[0] = 0;
                CORNERS(p)[i].v.cn[1] = 0;
                CORNERS(p)[i].v.cn[2] = 0;
                CORNERS(p)[i].v.cn[3] = SHADOW_DARK;
            }
            CORNERS(p)[0].v.tc[0] = NEAR_EDGE;
            CORNERS(p)[0].v.tc[1] = NEAR_EDGE;
            CORNERS(p)[1].v.tc[0] = MIDDLE;
            CORNERS(p)[1].v.tc[1] = NEAR_EDGE;
            CORNERS(p)[2].v.tc[0] = FAR_EDGE;
            CORNERS(p)[2].v.tc[1] = NEAR_EDGE;
            CORNERS(p)[3].v.tc[0] = NEAR_EDGE;
            CORNERS(p)[3].v.tc[1] = MIDDLE;
            CORNERS(p)[4].v.tc[0] = MIDDLE;
            CORNERS(p)[4].v.tc[1] = MIDDLE;
            CORNERS(p)[5].v.tc[0] = FAR_EDGE;
            CORNERS(p)[5].v.tc[1] = MIDDLE;
            CORNERS(p)[6].v.tc[0] = NEAR_EDGE;
            CORNERS(p)[6].v.tc[1] = FAR_EDGE;
            CORNERS(p)[7].v.tc[0] = MIDDLE;
            CORNERS(p)[7].v.tc[1] = FAR_EDGE;
            CORNERS(p)[8].v.tc[0] = FAR_EDGE;
            CORNERS(p)[8].v.tc[1] = FAR_EDGE;
        }
        p->shadow_matrix = (s32)PictureAlloc(sizeof(Mtx));
        if (p->shadow_matrix != 0) {
            unturned_place.t = SHADOW(p)[0];
            MatrixFromXformSmall(&unturned_place, p->shadow_matrix);
        }
        p->shadow_is_new = 0;
    }
    if (p->shadow_vertices != 0 && p->shadow_matrix != 0) {
        gSPMatrix(draw_list_end++, p->shadow_matrix, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        gSPDisplayList(draw_list_end++, race_data);
        drawn_last = -1;
        SheetFindPicture(p->effect_pictures, 0, &picture);
        gDPLoadTextureBlock_4b(draw_list_end++, picture.dots, G_IM_FMT_I, 32, 32, 0, G_TX_CLAMP, G_TX_CLAMP, 5, 5, 0, 0);
        gSPVertex(draw_list_end++, p->shadow_vertices, SHADOW_POINTS, 0);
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
    s32 segment;
    s32 i;

    race = SceneMemory();
    for (i = 0; i < SHADOW_POINTS; i++) {
        SHADOW(p)[i].x = p->drawn_place_x + shadow_offsets[i].x;
        SHADOW(p)[i].z = p->drawn_place_z + shadow_offsets[i].z;
        segment = GroundFindCell(p, race->ground, p->ground_cell, &SHADOW(p)[i]);
        SHADOW(p)[i].y = GroundHeightGet(race->ground, segment, &SHADOW(p)[i], SEARCH_HEIGHT);
    }
    p->shadow_is_new = 1;
    if (!(p->rider_flags & SQUASHED)) {
        for (i = 0; i < VIEWS; i++) {
            DrawAdd(i, 1, RiderShadowDraw, p);
        }
    }
}
