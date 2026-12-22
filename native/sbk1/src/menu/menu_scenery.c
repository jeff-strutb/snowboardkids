/* The two models behind the title and the menus. */
#include "sbk.h"

typedef struct MenuScenery {
    OBJECT_HEAD(MenuScenery);
    s16 turn;                 /* of the nearer model */
} MenuScenery;
OBJECT_FITS(MenuScenery);

extern u8 view_number;         /* the view being drawn */

/*
 * @routine 80055410 MenuSceneryDrawNear
 * WHAT IT DOES: Draws the nearer model, turned, in the first view only.
 * HOW: Calls the model's list.
 * Entry: the scenery. Exit: nothing.
 */
void MenuSceneryDrawNear(MenuScenery *o) {
    Xform place;
    Mtx *mtx;

    if (view_number == 0) {
        TurnY(&place, o->turn);
        place.x = 0;
        place.y = 0;
        place.z = 0;
        mtx = MatrixMake(&place);
        if (mtx != NULL) {
            gDPPipeSync(gfx_next++);
            gSPMatrix(gfx_next++, mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
            gSPDisplayList(gfx_next++, title_slope_dl);
        }
    }
}

/*
 * @routine 80055530 MenuSceneryDrawBack
 * WHAT IT DOES: Draws the model behind, in the first view only.
 * HOW: Calls the model's list.
 * Entry: the scenery, not used. Exit: nothing.
 */
void MenuSceneryDrawBack(MenuScenery *o) {
    if (view_number == 0) {
        gDPPipeSync(gfx_next++);
        gSPMatrix(gfx_next++, &mtx_identity, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        gxSkyList(gfx_next++, title_sky_dl);
    }
}

/*
 * @routine 8005562C MenuSceneryUpdate
 * WHAT IT DOES: Runs the scenery. It does not move.
 * HOW: Asks for both models to be drawn, each on its layer.
 * Entry: the scenery. Exit: nothing.
 */
void MenuSceneryUpdate(MenuScenery *o) {
    DrawQueueAdd(&background_draw_list, MenuSceneryDrawBack, o);
    DrawQueueAdd(&scene_draw_list_1, MenuSceneryDrawNear, o);
}

/*
 * @routine 80055678 MenuSceneryInit
 * WHAT IT DOES: Starts the scenery.
 * HOW: The nearer model is turned by about a fifth of a full turn.
 * Entry: the scenery. Exit: nothing.
 */
void MenuSceneryInit(MenuScenery *o) {
    o->turn = 0x360;
    ObjectSetUpdate(o, MenuSceneryUpdate);
}
