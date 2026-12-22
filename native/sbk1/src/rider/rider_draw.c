/* Drawing a rider: its shadow, its board with the design chosen for it, and the
 * thirteen parts of its body, solid or see-through. */
#include "sbk.h"

/* a board's design, of 64 by 64 in sixteen colours, clamped on both sides */
#define gDPLoadDesign(pkt, image, colours)                              \
{                                                                       \
    gDPLoadTextureBlock_4b(pkt, image, G_IM_FMT_CI, 64, 64, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0); \
    gDPLoadTLUT_pal16(pkt, 0, colours);                                 \
}

#define MODELS 6
#define BOARDS 15

#define DRAWN 0x80         /* flags: the matrices of the body are ready */
#define SHADOW_DRAWN 0x100 /* the shadow's are */
#define HIDDEN 0x400000    /* only the board is drawn */

#define DESIGN_SHEET 13    /* loaded_blocks: the boards' designs */

extern Gfx shadow_setup_dl[];
extern Gfx *board_dls[BOARDS];
extern Gfx *board_clear_dls[BOARDS];
extern Gfx *rider_hips_dls[MODELS];     /* the parts of the body, by model: solid */
extern Gfx *rider_right_thigh_dls[MODELS];
extern Gfx *rider_right_shin_dls[MODELS];
extern Gfx *rider_left_thigh_dls[MODELS];
extern Gfx *rider_left_shin_dls[MODELS];
extern Gfx *rider_torso_dls[MODELS];
extern Gfx *rider_head_dls[MODELS];
extern Gfx *rider_right_arm_dls[MODELS];
extern Gfx *rider_right_hand_dls[MODELS];
extern Gfx *rider_left_arm_dls[MODELS];
extern Gfx *rider_left_hand_dls[MODELS];
extern Gfx *rider_right_boot_dls[MODELS];
extern Gfx *rider_left_boot_dls[MODELS];
extern Gfx *rider_hips_clear_dls[MODELS];     /* see-through */
extern Gfx *rider_right_thigh_clear_dls[MODELS];
extern Gfx *rider_right_shin_clear_dls[MODELS];
extern Gfx *rider_left_thigh_clear_dls[MODELS];
extern Gfx *rider_left_shin_clear_dls[MODELS];
extern Gfx *rider_torso_clear_dls[MODELS];
extern Gfx *rider_head_clear_dls[MODELS];
extern Gfx *rider_right_arm_clear_dls[MODELS];
extern Gfx *rider_right_hand_clear_dls[MODELS];
extern Gfx *rider_left_arm_clear_dls[MODELS];
extern Gfx *rider_left_hand_clear_dls[MODELS];
extern Gfx *rider_right_boot_clear_dls[MODELS];
extern Gfx *rider_left_boot_clear_dls[MODELS];
extern Mtx unit_matrix;        /* the unit matrix */
extern u8 first_view_of_frame;         /* 1 the first time a frame's list is run through */
extern s16 frames_built;        /* counts ticks */

/*
 * @routine 8007BE80 RiderShadowDraw
 * WHAT IT DOES: Draws a rider's shadow on the ground.
 * HOW: The first time in a frame it makes four vertices, one for each corner the
 *   rider's code left, from the first corner on, and a matrix that moves them
 *   there and a little up.
 *   Drawn as two pairs of triangles, seen from both sides, if the place is in
 *   view.
 * Entry: the rider. Exit: bit 8 of flags, set when the shadow could be made.
 */
void RiderShadowDraw(Player *p) {
    Vec3i at;
    s32 i;

    if (first_view_of_frame != 0) {
        p->flags &= ~SHADOW_DRAWN;
        p->shadow_vertices = MatrixHeapAlloc(4 * sizeof(Vtx));
        if (p->shadow_vertices == NULL) {
            return;
        }
        for (i = 0; i < 4; i++) {
            p->shadow_vertices[i].v.ob[0] = (p->shadow_corners[i].x - p->shadow_corners[0].x) >> 14;
            p->shadow_vertices[i].v.ob[1] = (p->shadow_corners[i].y - p->shadow_corners[0].y) >> 14;
            p->shadow_vertices[i].v.ob[2] = (p->shadow_corners[i].z - p->shadow_corners[0].z) >> 14;
            p->shadow_vertices[i].v.flag = 0;
            p->shadow_vertices[i].v.cn[0] = 0;
            p->shadow_vertices[i].v.cn[1] = 0;
            p->shadow_vertices[i].v.cn[2] = 0;
            p->shadow_vertices[i].v.cn[3] = 0x30;
        }
        p->shadow_matrix = MatrixHeapAlloc(sizeof(Mtx));
        if (p->shadow_matrix == NULL) {
            return;
        }
        *p->shadow_matrix = unit_matrix;
        at = p->shadow_corners[0];
        at.y += 0xA000;
        MatrixSetPlace(p->shadow_matrix, &at);
        p->flags |= SHADOW_DRAWN;
    }
    if (ViewDrawsPoint(p->shadow_corners) != 0 && (p->flags & SHADOW_DRAWN)) {
        gSPDisplayList(gfx_next++, shadow_setup_dl);
        gSPMatrix(gfx_next++, p->shadow_matrix, G_MTX_LOAD);
        gSPVertex(gfx_next++, p->shadow_vertices, 4, 0);
        gSP2Triangles(gfx_next++, 1, 3, 2, 1, 2, 0);
        gSP2Triangles(gfx_next++, 2, 3, 1, 2, 1, 0);
    }
}

/*
 * @routine 8007C130 BoardDraw
 * WHAT IT DOES: Draws a board with the design asked for.
 * HOW: Binds the design, a picture of 64 by 64 in sixteen colours, then runs
 *   the board's own display list.
 * Entry: its matrix, which board, which design. Exit: nothing.
 */
void BoardDraw(Mtx *matrix, s16 board, u16 design) {
    const SbkImage *image;
    const SbkPalette *colours;

    gDPPipeSync(gfx_next++);
    gSPMatrix(gfx_next++, matrix, G_MTX_LOAD);
    SpriteFind(MemoryAddress(loaded_blocks[DESIGN_SHEET]), design, &image, &colours);
    gDPLoadDesign(gfx_next++, image, colours);
    gSPDisplayList(gfx_next++, board_dls[board]);
}

/*
 * @routine 8007C38C BoardClearDraw
 * WHAT IT DOES: Draws a board that can be seen through with the design asked for.
 * HOW: Binds the design, a picture of 64 by 64 in sixteen colours, then runs
 *   the board's own display list.
 * Entry: its matrix, which board, which design. Exit: nothing.
 */
void BoardClearDraw(Mtx *matrix, s16 board, u16 design) {
    const SbkImage *image;
    const SbkPalette *colours;

    gDPPipeSync(gfx_next++);
    gSPMatrix(gfx_next++, matrix, G_MTX_LOAD);
    SpriteFind(MemoryAddress(loaded_blocks[DESIGN_SHEET]), design, &image, &colours);
    gDPLoadDesign(gfx_next++, image, colours);
    gSPDisplayList(gfx_next++, board_clear_dls[board]);
}

/*
 * @routine 8007C5E8 RiderDraw
 * WHAT IT DOES: Draws a rider.
 * HOW: The first time in a frame it makes a matrix for each part; if one cannot
 *   be had the rider is not drawn. The board always, the thirteen parts of
 *   the body only while the rider is not hidden, and every other of the console's frames while flicker_timer runs
 *   out at either end, so that it flickers.
 * Entry: the rider. Exit: bit 7 of flags, set when the matrices were made.
 */
void RiderDraw(Player *rider) {
    Player *p;
    s32 i;

    p = rider;
    if (first_view_of_frame != 0) {
        rider->flags |= DRAWN;
        for (i = 0; i < p->part_count; i++) {
            p->part_matrices[i] = MatrixMake(&p->part_places[i]);
            if (p->part_matrices[i] == NULL) {
                rider->flags &= ~DRAWN;
            }
        }
    }
    if (rider->flags & DRAWN) {
        BoardDraw(rider->part_matrices[0], rider->board, rider->board_design);
        if (rider->flicker_timer == 0 || ((rider->flicker_timer >= TICKS(165) || rider->flicker_timer < TICKS(16)) && !(FRAMES(frames_built) & 1))) {
            if (!(rider->flags & HIDDEN)) {
                gDPPipeSync(gfx_next++);
                gSPMatrix(gfx_next++, rider->part_matrices[1], G_MTX_LOAD);
                gSPDisplayList(gfx_next++, rider_hips_dls[rider->character]);
                gSPMatrix(gfx_next++, rider->part_matrices[2], G_MTX_LOAD);
                gSPDisplayList(gfx_next++, rider_right_thigh_dls[rider->character]);
                gSPMatrix(gfx_next++, rider->part_matrices[3], G_MTX_LOAD);
                gSPDisplayList(gfx_next++, rider_right_shin_dls[rider->character]);
                gSPMatrix(gfx_next++, rider->part_matrices[4], G_MTX_LOAD);
                gSPDisplayList(gfx_next++, rider_left_thigh_dls[rider->character]);
                gSPMatrix(gfx_next++, rider->part_matrices[5], G_MTX_LOAD);
                gSPDisplayList(gfx_next++, rider_left_shin_dls[rider->character]);
                gSPMatrix(gfx_next++, rider->part_matrices[6], G_MTX_LOAD);
                gSPDisplayList(gfx_next++, rider_torso_dls[rider->character]);
                gSPMatrix(gfx_next++, rider->part_matrices[7], G_MTX_LOAD);
                gSPDisplayList(gfx_next++, rider_head_dls[rider->character]);
                gSPMatrix(gfx_next++, rider->part_matrices[8], G_MTX_LOAD);
                gSPDisplayList(gfx_next++, rider_right_arm_dls[rider->character]);
                gSPMatrix(gfx_next++, rider->part_matrices[9], G_MTX_LOAD);
                gSPDisplayList(gfx_next++, rider_right_hand_dls[rider->character]);
                gSPMatrix(gfx_next++, rider->part_matrices[10], G_MTX_LOAD);
                gSPDisplayList(gfx_next++, rider_left_arm_dls[rider->character]);
                gSPMatrix(gfx_next++, rider->part_matrices[11], G_MTX_LOAD);
                gSPDisplayList(gfx_next++, rider_left_hand_dls[rider->character]);
                gSPMatrix(gfx_next++, rider->part_matrices[12], G_MTX_LOAD);
                gSPDisplayList(gfx_next++, rider_right_boot_dls[rider->character]);
                gSPMatrix(gfx_next++, rider->part_matrices[13], G_MTX_LOAD);
                gSPDisplayList(gfx_next++, rider_left_boot_dls[rider->character]);
            }
        }
    }
}

/*
 * @routine 8007CBC0 RiderClearDraw
 * WHAT IT DOES: Draws a rider that can be seen through, fading in and out.
 * HOW: As RiderDraw with the parts' other display lists; the alpha goes up
 *   and down between 0x26 and 0x62 every TICKS(32).
 * Entry: the rider. Exit: bit 7 of flags, set when the matrices were made.
 */
void RiderClearDraw(Player *rider) {
    Player *p;
    s32 i;
    s32 alpha;

    p = rider;
    if (first_view_of_frame != 0) {
        rider->flags |= DRAWN;
        for (i = 0; i < p->part_count; i++) {
            rider->part_matrices[i] = MatrixMake(&p->part_places[i]);
            if (rider->part_matrices[i] == NULL) {
                rider->flags &= ~DRAWN;
            }
        }
    }
    if (rider->flags & DRAWN) {
        alpha = FRAMES(frames_built);
        alpha = alpha & 0x1F;
        if (alpha >= 16) {
            alpha = 31 - alpha;
        }
        alpha = alpha * 4 + 0x26;
        gDPSetPrimColor(gfx_next++, 0, 0, 0, 0, 0, alpha);
        BoardClearDraw(rider->part_matrices[0], rider->board, rider->board_design);
        if (!(rider->flags & HIDDEN)) {
            gDPPipeSync(gfx_next++);
            gSPMatrix(gfx_next++, rider->part_matrices[1], G_MTX_LOAD);
            gSPDisplayList(gfx_next++, rider_hips_clear_dls[rider->character]);
            gSPMatrix(gfx_next++, rider->part_matrices[2], G_MTX_LOAD);
            gSPDisplayList(gfx_next++, rider_right_thigh_clear_dls[rider->character]);
            gSPMatrix(gfx_next++, rider->part_matrices[3], G_MTX_LOAD);
            gSPDisplayList(gfx_next++, rider_right_shin_clear_dls[rider->character]);
            gSPMatrix(gfx_next++, rider->part_matrices[4], G_MTX_LOAD);
            gSPDisplayList(gfx_next++, rider_left_thigh_clear_dls[rider->character]);
            gSPMatrix(gfx_next++, rider->part_matrices[5], G_MTX_LOAD);
            gSPDisplayList(gfx_next++, rider_left_shin_clear_dls[rider->character]);
            gSPMatrix(gfx_next++, rider->part_matrices[6], G_MTX_LOAD);
            gSPDisplayList(gfx_next++, rider_torso_clear_dls[rider->character]);
            gSPMatrix(gfx_next++, rider->part_matrices[7], G_MTX_LOAD);
            gSPDisplayList(gfx_next++, rider_head_clear_dls[rider->character]);
            gSPMatrix(gfx_next++, rider->part_matrices[8], G_MTX_LOAD);
            gSPDisplayList(gfx_next++, rider_right_arm_clear_dls[rider->character]);
            gSPMatrix(gfx_next++, rider->part_matrices[9], G_MTX_LOAD);
            gSPDisplayList(gfx_next++, rider_right_hand_clear_dls[rider->character]);
            gSPMatrix(gfx_next++, rider->part_matrices[10], G_MTX_LOAD);
            gSPDisplayList(gfx_next++, rider_left_arm_clear_dls[rider->character]);
            gSPMatrix(gfx_next++, rider->part_matrices[11], G_MTX_LOAD);
            gSPDisplayList(gfx_next++, rider_left_hand_clear_dls[rider->character]);
            gSPMatrix(gfx_next++, rider->part_matrices[12], G_MTX_LOAD);
            gSPDisplayList(gfx_next++, rider_right_boot_clear_dls[rider->character]);
            gSPMatrix(gfx_next++, rider->part_matrices[13], G_MTX_LOAD);
            gSPDisplayList(gfx_next++, rider_left_boot_clear_dls[rider->character]);
        }
    }
}
