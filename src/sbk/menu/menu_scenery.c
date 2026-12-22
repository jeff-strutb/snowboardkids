/* The two models behind the title and the menus. */
#include "sbk.h"

#define FILE_SHAPES 8
#define FILE_IMAGES 9

typedef struct MenuScenery {
    OBJECT_HEAD(MenuScenery);
    s16 turn;                 /* of the nearer model */
} MenuScenery;

extern Gfx *gfx_next;       /* where the frame's next drawing command goes */
extern Mtx mtx_identity;        /* changes nothing */
extern s16 loaded_blocks[];      /* the loaded files' handles */
extern u8 view_number;         /* the view being drawn */
extern Gfx title_slope_dl[];      /* in the file of shapes: the nearer model */
extern Gfx title_sky_dl[];      /* the one behind */
extern void *scene_draw_list_1;
extern void *background_draw_list;

void *MemoryAddress(s32 handle);
void DrawQueueAdd(void **layer, void (*draw)(), void *o);
Mtx *MatrixMake(Xform *place);
void ObjectSetUpdate(void *o, void (*update)());
void TurnY(Xform *place, s16 turn);

/*
 * @routine 80055410 MenuSceneryDrawNear
 * WHAT IT DOES: Draws the nearer model, turned, in the first view only.
 * HOW: Segment 2 is set to the file with the shapes, 3 to the images.
 * Entry: the scenery. Exit: nothing.
 */
void MenuSceneryDrawNear(MenuScenery *o) {
    s32 unused;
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
            gSPSegment(gfx_next++, 2, MemoryAddress(loaded_blocks[FILE_SHAPES]));
            gSPSegment(gfx_next++, 3, MemoryAddress(loaded_blocks[FILE_IMAGES]));
            gSPMatrix(gfx_next++, mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
            gSPDisplayList(gfx_next++, title_slope_dl);
        }
    }
}

/*
 * @routine 80055530 MenuSceneryDrawBack
 * WHAT IT DOES: Draws the model behind, in the first view only.
 * HOW: Segment 2 is set to the file with the shapes, 3 to the images.
 * Entry: the scenery, not used. Exit: nothing.
 */
void MenuSceneryDrawBack(MenuScenery *o) {
    if (view_number == 0) {
        gDPPipeSync(gfx_next++);
        gSPSegment(gfx_next++, 2, MemoryAddress(loaded_blocks[FILE_SHAPES]));
        gSPSegment(gfx_next++, 3, MemoryAddress(loaded_blocks[FILE_IMAGES]));
        gSPMatrix(gfx_next++, &mtx_identity, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        gSPDisplayList(gfx_next++, title_sky_dl);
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
