/* The usual shadow of an actor: a dark square under it that lies flat at the
 * height 0 and fades as the actor rises. */
#include "sbk2.h"

#define SHADOW_SIDE 0x1CA00 /* from the middle to a side, for each step of size */
#define SHADOW_DARK 80      /* on the ground, of 256 */
#define SHADOW_STATE 0x200 /* what the drawing is set for while shadows are drawn */

extern Gfx actor_shadow_setup[];   /* sets the drawing for shadows */

/*
 * @routine 80002C70 ActorShadowDraw
 * WHAT IT DOES: Draws an actor's shadow.
 * HOW: Four corners around the middle, half as wide as the kind says; how dark they are goes down by a step for each unit the actor is above 0. Lies under the body, or under the actor when it has a board, sized as the actor is, at the height 0.
 * Entry: the actor. Exit: nothing.
 */
void ActorShadowDraw(Actor *a) {
    Xform at;
    Vtx *corners;
    Mtx *matrix;
    s32 height;
    s32 alpha;
    s32 corner;
    s32 i;

    if (a->shadow_size <= 0) {
        return;
    }
    height = a->at.t.y;
    if (height < 0) {
        height = 0;
    }
    alpha = SHADOW_DARK - (height >> 16);
    alpha = alpha * a->alpha >> 8;
    if (alpha < 2) {
        return;
    }
    corners = PictureAlloc(4 * sizeof(Vtx));
    matrix = PictureAlloc(sizeof(Mtx));
    if (corners == NULL || matrix == NULL) {
        return;
    }
    corner = a->shadow_size * SHADOW_SIDE;
    for (i = 0; i < 4; i++) {
        corners[i].v.ob[0] = (i < 2 ? -corner : corner) >> 14;
        corners[i].v.ob[1] = 0;
        corners[i].v.ob[2] = (i == 0 || i == 3 ? -corner : corner) >> 14;
        corners[i].v.tc[0] = i < 2 ? -0x20 : 0x3E0;
        corners[i].v.tc[1] = i == 0 || i == 3 ? -0x20 : 0x3E0;
        corners[i].v.cn[0] = 0;
        corners[i].v.cn[1] = 0;
        corners[i].v.cn[2] = 0;
        corners[i].v.cn[3] = alpha;
    }
    at = identity_matrix;
    TurnScale(&at, LengthOfLine(a->at.m[0][0], a->at.m[1][0], a->at.m[2][0]),
              LengthOfLine(a->at.m[0][1], a->at.m[1][1], a->at.m[2][1]),
              LengthOfLine(a->at.m[0][2], a->at.m[1][2], a->at.m[2][2]));
    if (a->parts != NULL && ActorHasBoard(a) == 0) {
        at.t = a->parts->at.t;
    } else {
        at.t = a->at.t;
    }
    at.t.y = 0;
    MatrixFromXformSmall(&at, matrix);
    gSPMatrixOf(draw_list_end++, matrix, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW, a, 0);
    if (drawn_last != SHADOW_STATE) {
        drawn_last = SHADOW_STATE;
        gSPDisplayList(draw_list_end++, actor_shadow_setup);
    }
    gSPVertex(draw_list_end++, corners, 4, 0);
    gSPQuad(draw_list_end++, 0, 1, 2, 3);
}
