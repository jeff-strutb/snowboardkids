/* The Ghost item that circles a rider: it grows, twinkles through four pictures and
 * fades out at the end of its life. */
#include "sbk.h"

extern u8 race_paused;            /* the race is paused */
extern s16 frame_counter;           /* counts ticks */
extern u8 first_view_of_frame;            /* set while matrices are to be made anew */
extern Vtx circling_ghost_corners[4];
extern Gfx circling_ghost_setup_dl[];
extern Vec3i circling_star_place[];       /* where on its circle it starts */
extern Xform xform_identity;         /* the identity */

/*
 * @routine 8005E6D0 CirclingGhostDraw
 * WHAT IT DOES: Draws the Ghost.
 * HOW: When it has moved makes its matrix, the identity scaled by its size at its
 *   place. The picture is the present one of its four, drawn through its alpha.
 * Entry: the object. Exit: nothing.
 */
void CirclingGhostDraw(CirclingGhost *o) {
    s32 i;
    s32 j;
    Xform place;

    if (first_view_of_frame != 0) {
        o->moved = 1;
    }
    if (o->moved != 0) {
        o->moved = 0;
        place = xform_identity;
        for (i = 0; i < 3; i++) {
            for (j = 0; j < 3; j++) {
                place.m[i][j] = place.m[i][j] * o->size / 0x1000;
            }
        }
        place.x = o->pos.x;
        place.y = o->pos.y;
        place.z = o->pos.z;
        o->mtx = MatrixMake(&place);
    }
    if (o->mtx != NULL) {
        gSPDisplayList(gfx_next++, circling_ghost_setup_dl);
        gDPSetPrimColor(gfx_next++, 0, 0, 0xFF, 0xFF, 0xFF, o->alpha);
        gDPLoadTextureBlock_4b(gfx_next++, o->texels[o->frame], G_IM_FMT_CI, 32, 32, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
        gDPLoadTLUT_pal16(gfx_next++, 0, o->palettes[o->frame]);
        gSPMatrix(gfx_next++, o->mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        gSPMatrix(gfx_next++, billboard_mtx, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);
        gSPVertex(gfx_next++, circling_ghost_corners, 4, 0);
        gSP2Triangles(gfx_next++, 3, 2, 1, 3, 1, 0);
    }
}

/*
 * @routine 8005EA4C CirclingGhostUpdate
 * WHAT IT DOES: Moves the Ghost round its rider and ends it when its life is over.
 * HOW: Unless paused, it grows to full size, changes picture 15 times a second and
 *   lets its alpha swing between 0x40 and 0xE0; with no life left it fades out,
 *   tells the rider there is one Ghost less and goes. Its place is a point
 *   turned by its angle, then by the slope the rider is on.
 * Entry: the object. Exit: nothing.
 */
void CirclingGhostUpdate(CirclingGhost *o) {
    Xform turn;
    Vec3i at;
    s32 facing;

    if (race_paused == 0) {
        o->size += TickStep(0x100);
        if (o->size > 0x1000) {
            o->size = 0x1000;
        }
        if (TICK_WHOLE && (FRAMES(frame_counter) & 1)) {
            o->frame = (o->frame + 1) & 3;
        }
        if (o->life != 0) {
            o->life--;
            o->alpha += TickStep(o->alpha_step);
            if (o->alpha >= 0xE0) {
                o->alpha_step = -0x10;
            }
            if (o->alpha <= 0x40) {
                o->alpha_step = 0x10;
            }
        } else {
            o->alpha -= TickStep(0x10);
            if (o->alpha <= 0) {
                riders[o->player].ghost_count--;
                ObjectFree(o);
                return;
            }
        }
        o->angle += TickStep(0x60);
        facing = o->angle - riders[o->player].heading;
        TurnY(&turn, facing);
        TurnPoint(&turn, circling_star_place, &at);
        TurnXY(&turn, riders[o->player].pitch, riders[o->player].heading);
        TurnPoint(&turn, &at, &o->pos);
        o->pos.x += riders[o->player].drawn_pos.x;
        o->pos.y += riders[o->player].drawn_pos.y;
        o->pos.z += riders[o->player].drawn_pos.z;
    }
    DrawQueueAdd(&scene_draw_list_7, CirclingGhostDraw, o);
}
