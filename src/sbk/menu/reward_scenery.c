/* The models around the riders in the reward scene: the stand with the cup and
 * the pass, and what is behind. */
#include "sbk.h"

#define FILE_STAND_SHAPES 8
#define FILE_STAND_IMAGES 9
#define FILE_BACK_SHAPES 14
#define FILE_BACK_IMAGES 18

extern Gfx *gfx_next;       /* where the frame's next drawing command goes */
extern Mtx mtx_identity;        /* changes nothing */
extern s16 loaded_blocks[];      /* the loaded files' handles */
extern u8 view_number;         /* the view being drawn */
extern Gfx copper_stand_dl[];      /* in the stand's file: the models for arg 0, 1, 2 */
extern Gfx silver_stand_dl[];
extern Gfx gold_stand_dl[];
extern Gfx course_9_sky_dl[];      /* in the background's file */
extern void *scene_draw_list_1;
extern void *background_draw_list;

void *MemoryAddress(s32 handle);
void DrawQueueAdd(void **layer, void (*draw)(), void *o);
void ObjectSetUpdate(void *o, void (*update)());

/*
 * @routine 80053B28 RewardSceneryDrawStand
 * WHAT IT DOES: Draws the stand, copper, silver or gold, in the first view only.
 * HOW: Segment 2 is set to the file with the shapes, 3 to the images.
 * Entry: the object, arg which model. Exit: nothing.
 */
void RewardSceneryDrawStand(Object *arg) {
    Object *o = arg;

    if (view_number == 0) {
        gDPPipeSync(gfx_next++);
        gSPSegment(gfx_next++, 2, MemoryAddress(loaded_blocks[FILE_STAND_SHAPES]));
        gSPSegment(gfx_next++, 3, MemoryAddress(loaded_blocks[FILE_STAND_IMAGES]));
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
 * HOW: Segment 2 is set to the file with the shapes, 3 to the images.
 * Entry: the object, not used. Exit: nothing.
 */
void RewardSceneryDrawBack(Object *o) {
    if (view_number == 0) {
        gDPPipeSync(gfx_next++);
        gSPSegment(gfx_next++, 2, MemoryAddress(loaded_blocks[FILE_BACK_SHAPES]));
        gSPSegment(gfx_next++, 3, MemoryAddress(loaded_blocks[FILE_BACK_IMAGES]));
        gSPMatrix(gfx_next++, &mtx_identity, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        gSPDisplayList(gfx_next++, course_9_sky_dl);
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
