/* The gates over the course, at the start and at the goal. */
#include "sbk.h"

typedef struct Gate {
    OBJECT_HEAD(Gate); /* arg is 0 the first gate, 1 the second */
    Vec3i pos;       /* 0x18 */
    Xform turn;      /* 0x24 */
    Mtx *mtx;        /* 0x44 */
    Gfx *model[2];   /* 0x48: before and on the last lap */
    u8 redo;         /* 0x50 */
} Gate;

/* What the game knows of a course. */
typedef struct CourseInfo {
    s16 end_segment;
    u8 pad02[0x46];
} CourseInfo; /* 0x48 */

#define SCENERY_MODELS 8 /* in the list of loaded files */
#define SCENERY_TEXTURES 9

extern s16 course;                    /* the course being raced */
extern s16 lap_count;                    /* laps in the race */
extern u8 view_number;                     /* the view being drawn */
extern u8 first_view_of_frame;                     /* the frame's matrices have to be made */
extern Gfx *gfx_next;                   /* where the next display-list command goes */
extern s16 loaded_blocks[];                  /* memory handles of the loaded files */
extern void *scene_draw_list_4;                  /* draw list */
extern CourseInfo course_info[];
extern Gfx *goal_gate_models[];                 /* by course: two models of the first gate, two of the second */

void *MemoryAddress(s16 handle);
void DrawQueueAdd(void *list, void (*draw)(), void *o);
Mtx *MatrixMake(Xform *from);
s32 ViewDrawsPoint(Vec3i *pos);
void ObjectSetUpdate(void *o, void (*update)());
void SegmentCornerGet(s32 node, s32 *x, s32 *y, s32 *z, s16 *facing);
void TurnY(Xform *to, s16 angle);

/*
 * @routine 800640D8 GoalGateDraw
 * WHAT IT DOES: Draws a gate, when near the view.
 * HOW: Shows the last lap's model in the view of a rider who is on it.
 * Entry: the gate. Exit: nothing.
 */
void GoalGateDraw(Gate *o) {
    s32 unused;
    s32 last;

    if (first_view_of_frame != 0) {
        o->redo = 1;
    }
    if (ViewDrawsPoint(&o->pos)) {
        if (o->redo != 0) {
            o->redo = 0;
            o->mtx = MatrixMake(&o->turn);
        }
        if (o->mtx != NULL) {
            last = 0;
            if (riders[view_number].lap + 1 >= lap_count) {
                last = 1;
            }
            gDPPipeSync(gfx_next++);
            gSPSegment(gfx_next++, 2, MemoryAddress(loaded_blocks[SCENERY_MODELS]));
            gSPSegment(gfx_next++, 3, MemoryAddress(loaded_blocks[SCENERY_TEXTURES]));
            gSPMatrix(gfx_next++, o->mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
            gSPDisplayList(gfx_next++, o->model[last]);
        }
    }
}

/*
 * @routine 8006426C GoalGateUpdate
 * WHAT IT DOES: Has the gate drawn.
 * HOW: Puts it on the draw list each frame.
 * Entry: the gate. Exit: nothing.
 */
void GoalGateUpdate(Gate *o) {
    DrawQueueAdd(&scene_draw_list_4, GoalGateDraw, o);
}

/*
 * @routine 8006429C GoalGateInit
 * WHAT IT DOES: Puts a gate in its place.
 * HOW: Place and facing from the ground: piece 1 for the first gate, the
 *   course's own for the second. Its models from the course's row.
 * Entry: the gate. Exit: nothing.
 */
void GoalGateInit(Gate *o) {
    s32 unused;
    s16 facing;

    switch (o->arg) {
    case 0:
        SegmentCornerGet(1, &o->pos.x, &o->pos.y, &o->pos.z, &facing);
        break;
    case 1:
        SegmentCornerGet(course_info[course].end_segment, &o->pos.x, &o->pos.y, &o->pos.z, &facing);
        break;
    }
    TurnY(&o->turn, facing);
    o->turn.x = o->pos.x;
    o->turn.y = o->pos.y;
    o->turn.z = o->pos.z;
    o->model[0] = goal_gate_models[o->arg * 2 + course * 4];
    o->model[1] = goal_gate_models[o->arg * 2 + course * 4 + 1];
    ObjectSetUpdate(o, GoalGateUpdate);
}
