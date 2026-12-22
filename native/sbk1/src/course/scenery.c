/* The scenery around a course: the part that stands in it, and the sky, which
 * goes with the view. */
#include "sbk.h"

typedef struct Scenery {
    OBJECT_HEAD(Scenery);
    Mtx *mtx;     /* the sky's */
} Scenery;
OBJECT_FITS(Scenery);

extern s16 course;       /* the course */
extern u8 view_number;        /* the view being drawn */
extern Xform xform_identity;     /* the identity */

/*
 * @routine 80069BEC SceneryDrawGround
 * WHAT IT DOES: Draws the scenery that stands in the course.
 * HOW: Sets the identity, then calls the display list of the course. Numbers
 *   above 9 draw nothing.
 * Entry: the object, not used. Exit: nothing.
 */
void SceneryDrawGround(Scenery *o) {
    gDPPipeSync(gfx_next++);
    gSPMatrix(gfx_next++, &mtx_identity, G_MTX_LOAD);
    switch (course) {
    case 0:
        gSPDisplayList(gfx_next++, course_0_dl);
        break;
    case 1:
        gSPDisplayList(gfx_next++, course_1_dl);
        break;
    case 2:
        gSPDisplayList(gfx_next++, course_2_dl);
        break;
    case 3:
        gSPDisplayList(gfx_next++, course_3_dl);
        break;
    case 4:
        gSPDisplayList(gfx_next++, course_4_dl);
        break;
    case 5:
        gSPDisplayList(gfx_next++, course_5_dl);
        break;
    case 6:
        gSPDisplayList(gfx_next++, course_6_dl);
        break;
    case 7:
        gSPDisplayList(gfx_next++, course_7_dl);
        break;
    case 8:
        gSPDisplayList(gfx_next++, course_8_dl);
        break;
    case 9:
        gSPDisplayList(gfx_next++, course_9_dl);
        break;
    }
}

/*
 * @routine 80069E50 SceneryDrawSky
 * WHAT IT DOES: Draws the sky.
 * HOW: Its matrix undoes the movement of the view being drawn, so that it is
 *   always as far away; then the course's own one or two display lists.
 * Entry: the object. Exit: nothing.
 */
void SceneryDrawSky(Scenery *o) {
    Xform m;

    m = xform_identity;
    m.x = -cameras[view_number].look.x;
    m.y = -cameras[view_number].look.y;
    m.z = -cameras[view_number].look.z;
    o->mtx = MatrixMake(&m);
    if (o->mtx != NULL) {
        switch (course) {
        case 0:
            gDPPipeSync(gfx_next++);
            gSPMatrix(gfx_next++, o->mtx, G_MTX_LOAD);
            gxSkyList(gfx_next++, course_0_sky_dl);
            gSPDisplayList(gfx_next++, course_0_clouds_dl);
            break;
        case 1:
            gDPPipeSync(gfx_next++);
            gSPMatrix(gfx_next++, o->mtx, G_MTX_LOAD);
            gxSkyList(gfx_next++, course_1_sky_dl);
            break;
        case 2:
            gDPPipeSync(gfx_next++);
            gSPMatrix(gfx_next++, o->mtx, G_MTX_LOAD);
            gxSkyList(gfx_next++, course_2_sky_dl);
            break;
        case 3:
            gDPPipeSync(gfx_next++);
            gSPMatrix(gfx_next++, o->mtx, G_MTX_LOAD);
            gxSkyList(gfx_next++, course_3_sky_dl);
            break;
        case 4:
            gDPPipeSync(gfx_next++);
            gSPMatrix(gfx_next++, o->mtx, G_MTX_LOAD);
            gxSkyList(gfx_next++, course_4_sky_dl);
            break;
        case 5:
            gDPPipeSync(gfx_next++);
            gSPMatrix(gfx_next++, o->mtx, G_MTX_LOAD);
            gxSkyList(gfx_next++, course_5_sky_dl);
            gSPDisplayList(gfx_next++, course_5_suns_dl);
            break;
        case 6:
            gDPPipeSync(gfx_next++);
            gSPMatrix(gfx_next++, o->mtx, G_MTX_LOAD);
            gxSkyList(gfx_next++, course_6_sky_dl);
            break;
        case 7:
            gDPPipeSync(gfx_next++);
            gSPMatrix(gfx_next++, o->mtx, G_MTX_LOAD);
            gxSkyList(gfx_next++, course_7_sky_dl);
            break;
        case 8:
            gDPPipeSync(gfx_next++);
            gSPMatrix(gfx_next++, o->mtx, G_MTX_LOAD);
            gxSkyList(gfx_next++, course_8_sky_dl);
            break;
        case 9:
            gDPPipeSync(gfx_next++);
            gSPMatrix(gfx_next++, o->mtx, G_MTX_LOAD);
            gxSkyList(gfx_next++, course_9_sky_dl);
            break;
        }
    }
}

/*
 * @routine 8006A74C SceneryUpdate
 * WHAT IT DOES: Has the scenery and the sky drawn.
 * HOW: Puts each in its own list.
 * Entry: the object. Exit: nothing.
 */
void SceneryUpdate(Scenery *o) {
    DrawQueueAdd(&scene_draw_list_1, SceneryDrawGround, o);
    DrawQueueAdd(&background_draw_list, SceneryDrawSky, o);
}

/*
 * @routine 8006A798 SceneryInit
 * WHAT IT DOES: Sets up the scenery.
 * HOW: Nothing to prepare, only the update is changed.
 * Entry: the object. Exit: nothing.
 */
void SceneryInit(Scenery *o) {
    ObjectSetUpdate(o, SceneryUpdate);
}
