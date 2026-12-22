/* A mark that grows at one of a figure's bones, turning with it, shines while
 * it is there, and drops away at the end. */
#include "sbk2.h"

#define FULL_SIZE 0x2000
#define SIZE_STEP 0x200
#define BONE 16                 /* the bone it goes with */
#define USUAL_PRIORITY 100

typedef struct Model {
    /* 0x00 */ Xform place;
    /* 0x20 */ void *lists;
    /* 0x24 */ void *vertices;
    /* 0x28 */ void *pictures;
    /* 0x2C */ void *palettes;
    /* 0x30 */ Mtx *mtx;
    /* 0x34 */ s32 pad34[2];
} Model;

typedef struct Figure {
    Model *bones;
} Figure;

typedef struct GrowingMark {
    /* 0x00 */ Model mark;
    /* 0x3C */ Model shine;
    /* 0x78 */ Figure *figure;
    /* 0x7C */ s32 speed;       /* upwards, when it goes */
    /* 0x80 */ s16 angle;
    /* 0x82 */ s16 size;
    /* 0x84 */ s16 time;
} GrowingMark;

extern u8 growing_mark_lists[];   /* the mark's display lists */
extern u8 mark_shine_lists_odd[];   /* the shine's, for every other frame */
extern u8 mark_shine_lists_even[];
extern Xform unturned_place;  /* a turn of nothing whose place is set as needed */
extern Xform turn_scratch;  /* a turn that is made as needed */
extern s32 frame_made;    /* frames */
extern u8 growing_mark_vertices_file[], growing_mark_vertices_file_end[]; /* the vertices in the ROM */
extern u8 growing_mark_pictures_file[], growing_mark_pictures_file_end[]; /* the pictures in the ROM */

void ModelShow(s32 view, Model *model);
void *TaskStart(void (*update)(), u8 kind, u8 id, u8 priority);
void TaskSetStep();
void TaskRunStep();
void TaskSetEnd();
void TaskEnd();
void TurnY(Xform *to, u16 angle);
void TurnScale(Xform *turn, s16 x, s16 y, s16 z);
void XformJoin(Xform *a, Xform *b, Xform *to);

void GrowingMarkUpdate(GrowingMark *work);
void GrowingMarkFall(GrowingMark *work);
void GrowingMarkEnd(GrowingMark *work);
void GrowingMarkShowAs(Figure *figure, s16 time, u8 kind, u8 id, u8 priority);

/*
 * @routine 8000B970 GrowingMarkLoad
 * WHAT IT DOES: Loads the mark.
 * HOW: The shine uses the mark's files. It begins at a sixteenth of its size.
 * Entry: the task's work. Exit: nothing.
 */
void GrowingMarkLoad(GrowingMark *work) {
    work->mark.lists = growing_mark_lists;
    work->mark.vertices = LoadPlain(growing_mark_vertices_file, growing_mark_vertices_file_end);
    work->mark.pictures = LoadPacked(growing_mark_pictures_file, growing_mark_pictures_file_end, 0xE90);
    work->mark.palettes = NULL;
    work->shine.vertices = work->mark.vertices;
    work->shine.pictures = work->mark.pictures;
    work->shine.palettes = NULL;
    work->size = SIZE_STEP;
    TaskSetEnd(GrowingMarkEnd);
    TaskRunStep(GrowingMarkUpdate);
}

/*
 * @routine 8000BA08 GrowingMarkUpdate
 * WHAT IT DOES: Lets the mark grow and stay for its time.
 * HOW: Turned by its angle, it is set to the figure's bone. The shine is seen at full size only, by turns with two lists.
 * Entry: the task's work. Exit: nothing.
 */
void GrowingMarkUpdate(GrowingMark *work) {
    Xform unused;

    TurnY(&turn_scratch, work->angle);
    XformJoin(&turn_scratch, &work->figure->bones[BONE].place, &work->mark.place);
    TurnScale(&work->mark.place, work->size, work->size, work->size);
    unturned_place.t.x = 0;
    unturned_place.t.y = 0x9CCCC;
    unturned_place.t.z = -0x1BB333;
    XformJoin(&unturned_place, &work->mark.place, &work->shine.place);
    if (frame_made & 1) {
        work->shine.lists = mark_shine_lists_odd;
    } else {
        work->shine.lists = mark_shine_lists_even;
    }
    ModelShow(0, &work->mark);
    if (work->size == FULL_SIZE) {
        ModelShow(0, &work->shine);
    }
    if (work->time != 0) {
        if (work->size == FULL_SIZE) {
            work->time--;
        } else {
            work->size += SIZE_STEP;
        }
    } else {
        work->speed = 0x40000;
        TaskSetStep(GrowingMarkFall);
    }
}

/*
 * @routine 8000BB48 GrowingMarkFall
 * WHAT IT DOES: Lets the mark fly up and fall away.
 * HOW: Its speed goes down by a fixed step; at a certain speed it ends.
 * Entry: the task's work. Exit: nothing.
 */
void GrowingMarkFall(GrowingMark *work) {
    Xform unused;

    work->speed += -0x8000;
    if (work->speed <= -0x80000) {
        TaskEnd();
    }
    work->mark.place.t.y += work->speed;
    ModelShow(0, &work->mark);
}

/*
 * @routine 8000BBA8 GrowingMarkEnd
 * WHAT IT DOES: Gives back the mark's files.
 * HOW: The vertices, then the pictures.
 * Entry: the task's work. Exit: nothing.
 */
void GrowingMarkEnd(GrowingMark *work) {
    work->mark.vertices = BlockFree(work->mark.vertices);
    work->mark.pictures = BlockFree(work->mark.pictures);
}

/*
 * @routine 8000BBE0 GrowingMarkShow
 * WHAT IT DOES: Shows the mark at a figure for a time.
 * HOW: GrowingMarkShowAs with task kind 1, id 0 and priority 100.
 * Entry: the figure, the frames it stays at full size. Exit: nothing.
 */
void GrowingMarkShow(Figure *figure, s16 time) {
    GrowingMarkShowAs(figure, time, 1, 0, USUAL_PRIORITY);
}

/*
 * @routine 8000BC10 GrowingMarkShowAs
 * WHAT IT DOES: Shows the mark at a figure for a time, as a task of the caller's choice.
 * HOW: Makes the task; without one left nothing happens.
 * Entry: the figure, the frames, the task's kind, id and priority. Exit: nothing.
 */
void GrowingMarkShowAs(Figure *figure, s16 time, u8 kind, u8 id, u8 priority) {
    GrowingMark *work;

    work = TaskStart(GrowingMarkLoad, kind, id, priority);
    if (work != NULL) {
        work->figure = figure;
        work->angle = 0;
        work->time = time;
    }
}
