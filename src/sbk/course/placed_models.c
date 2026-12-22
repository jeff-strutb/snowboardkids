/* Models that stand at fixed places of a course (trees, posts, houses): one
 * object holds a whole list of them. */
#include "sbk.h"

typedef struct {
    s16 model;    /* -1 ends the list */
    Vec3i at;     /* 0x4 */
    s16 turn;     /* 0x10 */
} PlacedModel; /* 0x14 */

typedef struct PlacedModels {
    OBJECT_HEAD(PlacedModels);
    Mtx *mtx;     /* 0x18: one for each model */
} PlacedModels;

extern s16 loaded_blocks[];             /* handles of the loaded files */
extern Gfx *gfx_next;              /* where the display list goes on */
extern void *scene_draw_list_2;
extern PlacedModel *placed_model_lists[];    /* the lists */
extern Gfx *thing_models[];            /* the display list of each model */

void osWritebackDCache(void *vaddr, s32 nbytes);
s32 MemoryTake(s32 size);
void *MemoryAddress(s32 handle);
void DrawQueueAdd(void **list, void (*draw)(), void *o);
void MatrixFromXform(Xform *from, Mtx *to);
s32 ViewAnyNear(Vec3i *at);
s32 ViewDrawsPoint(Vec3i *at);
void ObjectSetUpdate(void *o, void (*update)());
void TouchPushRiders(Vec3i *at, s32 radius, s32 height, s32 how);
void TurnY(Xform *m, s16 turn);
void PlacedModelsUpdate(PlacedModels *o);

/*
 * @routine 80066760 PlacedModelsDraw
 * WHAT IT DOES: Draws the models of a list that can be seen.
 * HOW: Walks the list up to model -1 and skips what is outside the view. The
 *   segments of the things' files are set only before the first model drawn.
 * Entry: the object. Exit: nothing.
 */
void PlacedModelsDraw(PlacedModels *o) {
    PlacedModel *place;
    s32 i;
    s32 first;

    place = placed_model_lists[o->arg];
    first = 1;
    for (i = 0; place->model != -1; place++, i++) {
        if (ViewDrawsPoint(&place->at)) {
            if (first) {
                gDPPipeSync(gfx_next++);
                gSPSegment(gfx_next++, 2, MemoryAddress(loaded_blocks[10]));
                gSPSegment(gfx_next++, 3, MemoryAddress(loaded_blocks[11]));
                first = 0;
            }
            gSPMatrix(gfx_next++, &o->mtx[i], G_MTX_LOAD);
            gSPDisplayList(gfx_next++, thing_models[place->model]);
        }
    }
}

/*
 * @routine 800668EC PlacedModelsUpdate
 * WHAT IT DOES: Keeps the riders out of the models and has them drawn.
 * HOW: Each model near a view pushes riders away with a radius of 0x1C0000
 *   and a height of 0x480000.
 * Entry: the object. Exit: nothing.
 */
void PlacedModelsUpdate(PlacedModels *o) {
    PlacedModel *place;

    for (place = placed_model_lists[o->arg]; place->model != -1; place++) {
        if (ViewAnyNear(&place->at)) {
            TouchPushRiders(&place->at, 0x1C0000, 0x480000, 2);
        }
    }
    DrawQueueAdd(&scene_draw_list_2, PlacedModelsDraw, o);
}

/*
 * @routine 800669A0 PlacedModelsInit
 * WHAT IT DOES: Sets up a list of standing models.
 * HOW: Counts the list, takes memory for one matrix each and works them out
 *   once, for the models never move.
 * Entry: the object; its arg is the number of the list. Exit: nothing.
 */
void PlacedModelsInit(PlacedModels *o) {
    PlacedModel *list;
    PlacedModel *place;
    s32 i;
    s32 count;
    Xform turn;
    s32 unused;

    list = placed_model_lists[o->arg];
    count = 0;
    place = list;
    while (place->model != -1) {
        count++;
        place++;
    }
    if (count != 0) {
        place = list;
        loaded_blocks[35] = MemoryTake(count * sizeof(Mtx));
        o->mtx = MemoryAddress(loaded_blocks[35]);
        for (i = 0; i < count; i++) {
            TurnY(&turn, place->turn);
            turn.x = place->at.x;
            turn.y = place->at.y;
            turn.z = place->at.z;
            MatrixFromXform(&turn, &o->mtx[i]);
            place++;
        }
        osWritebackDCache(o->mtx, count * sizeof(Mtx));
    }
    ObjectSetUpdate(o, PlacedModelsUpdate);
}
