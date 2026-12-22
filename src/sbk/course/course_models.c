/* The models that belong to a course and that nobody runs into: one object
 * holds the course's whole list. */
#include "sbk.h"

typedef struct {
    s16 model;    /* -1 ends the list */
    Vec3i at;     /* 0x4 */
    s16 turn;     /* 0x10 */
} CourseModel; /* 0x14 */

typedef struct CourseModels {
    OBJECT_HEAD(CourseModels);
    Mtx *mtx;     /* 0x18: one for each model */
} CourseModels;

extern s16 loaded_blocks[];             /* handles of the loaded files */
extern s16 course;               /* the course */
extern Gfx *gfx_next;              /* where the display list goes on */
extern void *scene_draw_list_2;
extern Gfx *thing_models[];            /* the display list of each model */
extern CourseModel *course_model_lists[];    /* the list of each course */

void osWritebackDCache(void *vaddr, s32 nbytes);
s32 MemoryTake(s32 size);
void *MemoryAddress(s32 handle);
void DrawQueueAdd(void **list, void (*draw)(), void *o);
void MatrixFromXform(Xform *from, Mtx *to);
s32 ViewDrawsPoint(Vec3i *at);
void ObjectSetUpdate(void *o, void (*update)());
void TurnY(Xform *m, s16 turn);
void CourseModelsUpdate(CourseModels *o);

/*
 * @routine 8006AF48 CourseModelsDraw
 * WHAT IT DOES: Draws the models of the course that can be seen.
 * HOW: Walks the list up to model -1 and skips what is outside the view. The
 *   segments of the things' files are set only before the first model drawn.
 * Entry: the object. Exit: nothing.
 */
void CourseModelsDraw(CourseModels *o) {
    CourseModel *place;
    s32 i;
    s32 first;

    place = course_model_lists[course];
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
 * @routine 8006B0D8 CourseModelsUpdate
 * WHAT IT DOES: Has the models drawn.
 * HOW: Puts the drawing in the list of the solid models.
 * Entry: the object. Exit: nothing.
 */
void CourseModelsUpdate(CourseModels *o) {
    DrawQueueAdd(&scene_draw_list_2, CourseModelsDraw, o);
}

/*
 * @routine 8006B108 CourseModelsInit
 * WHAT IT DOES: Sets up the models of the course.
 * HOW: Counts the list, takes memory for one matrix each and works them out
 *   once, for the models never move.
 * Entry: the object. Exit: nothing.
 */
void CourseModelsInit(CourseModels *o) {
    CourseModel *list;
    CourseModel *place;
    s32 i;
    s32 count;
    Xform turn;
    s32 size;

    list = course_model_lists[course];
    count = 0;
    place = list;
    while (place->model != -1) {
        count++;
        place++;
    }
    if (count != 0) {
        place = list;
        size = count * sizeof(Mtx);
        loaded_blocks[34] = MemoryTake(size);
        o->mtx = MemoryAddress(loaded_blocks[34]);
        for (i = 0; i < count; i++) {
            TurnY(&turn, place->turn);
            turn.x = place->at.x;
            turn.y = place->at.y;
            turn.z = place->at.z;
            MatrixFromXform(&turn, &o->mtx[i]);
            place++;
        }
        osWritebackDCache(o->mtx, size);
    }
    ObjectSetUpdate(o, CourseModelsUpdate);
}
