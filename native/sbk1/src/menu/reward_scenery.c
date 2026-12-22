/* The models around the riders in the reward scene: the stand with the cup and
 * the pass, and what is behind. */
#include "sbk.h"

extern u8 view_number;         /* the view being drawn */

/*
 * @routine 80053B28 RewardSceneryDrawStand
 * WHAT IT DOES: Draws the stand, copper, silver or gold, in the first view only.
 * HOW: Calls the model's list.
 * Entry: the object, arg which model. Exit: nothing.
 */
void RewardSceneryDrawStand(Object *arg) {
    Object *o = arg;

    if (view_number == 0) {
        gDPPipeSync(gfx_next++);
        gSPMatrix(gfx_next++, &mtx_identity, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        if (o->arg == 0) {
            gSPDisplayList(gfx_next++, copper_stand_dl);
        }
        if (o->arg == 1) {
            gSPDisplayList(gfx_next++, silver_stand_dl);
        }
        if (o->arg == 2) {
            gSPDisplayList(gfx_next++, gold_stand_dl);
        }
    }
}

/*
 * @routine 80053C90 RewardSceneryDrawBack
 * WHAT IT DOES: Draws the background, in the first view only.
 * HOW: Calls the model's list.
 * Entry: the object, not used. Exit: nothing.
 */
void RewardSceneryDrawBack(Object *o) {
    if (view_number == 0) {
        gDPPipeSync(gfx_next++);
        gSPMatrix(gfx_next++, &mtx_identity, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        gxSkyList(gfx_next++, course_9_sky_dl);
    }
}

/*
 * @routine 80053D8C RewardSceneryUpdate
 * WHAT IT DOES: Runs the scenery.
 * HOW: Asks for the background and the stand to be drawn, each on its layer.
 * Entry: the object. Exit: nothing.
 */
void RewardSceneryUpdate(Object *o) {
    DrawQueueAdd(&background_draw_list, RewardSceneryDrawBack, o);
    DrawQueueAdd(&scene_draw_list_1, RewardSceneryDrawStand, o);
}

/*
 * @routine 80053DD8 RewardSceneryInit
 * WHAT IT DOES: Starts the scenery.
 * HOW: It runs from the next frame on.
 * Entry: the object. Exit: nothing.
 */
void RewardSceneryInit(Object *o) {
    ObjectSetUpdate(o, RewardSceneryUpdate);
}
