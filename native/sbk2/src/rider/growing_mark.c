/* A mark that grows at one of a figure's bones, turning with it, shines while
 * it is there, and drops away at the end. */
#include "sbk2.h"

#define FULL_SIZE 0x2000
#define SIZE_STEP 0x200
#define USUAL_PRIORITY 100

typedef struct GrowingMark {
    /* 0x00 */ Model mark;
    /* 0x3C */ Model shine;
    /* 0x78 */ Actor *figure;
    /* 0x7C */ s32 speed;       /* upwards, when it goes */
    /* 0x80 */ s16 angle;
    /* 0x82 */ s16 size;
    /* 0x84 */ s16 time;
} GrowingMark;
TASK_FITS(GrowingMark);

extern ModelLists growing_mark_lists;
extern ModelLists mark_shine_lists_odd;     /* the shine's, for every other step */
extern ModelLists mark_shine_lists_even;
extern Xform unturned_place;  /* a turn of nothing whose place is set as needed */
extern Xform turn_scratch;  /* a turn that is made as needed */
extern u16 frame_counter;   /* the steps */

/*
 * @routine 8000B970 GrowingMarkLoad
 * WHAT IT DOES: Loads the mark.
 * HOW: The shine uses the mark's files. It begins at a sixteenth of its size.
 * Entry: the task's work. Exit: nothing.
 */
void GrowingMarkLoad(GrowingMark *work) {
    work->mark.lists = &growing_mark_lists;
    work->mark.shapes = LoadPlain(FILE_GROWING_MARK_SHAPES);
    work->mark.pictures = LoadPacked(FILE_GROWING_MARK_PICTURES);
    work->mark.paint = NULL;
    work->shine.shapes = work->mark.shapes;
    work->shine.pictures = work->mark.pictures;
    work->shine.paint = NULL;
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
    TurnY(&turn_scratch, work->angle);
    XformJoin(&turn_scratch, &work->figure->parts[PART_BOARD].at, &work->mark.at);
    TurnScale(&work->mark.at, work->size, work->size, work->size);
    unturned_place.t.x = 0;
    unturned_place.t.y = 0x9CCCC;
    unturned_place.t.z = -0x1BB333;
    XformJoin(&unturned_place, &work->mark.at, &work->shine.at);
    if (frame_counter & 1) {
        work->shine.lists = &mark_shine_lists_odd;
    } else {
        work->shine.lists = &mark_shine_lists_even;
    }
    ModelShow(0, &work->mark);
    if (work->size == FULL_SIZE) {
        ModelShow(0, &work->shine);
    }
    if (work->time != 0) {
        if (work->size != FULL_SIZE) {
            work->size += TickPart(SIZE_STEP);
        } else if (TickLast()) {
            work->time--;
        }
    } else if (TickLast()) {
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
    if (TickWhole()) {
        work->speed -= 0x8000;
    }
    if (TickLast() && work->speed <= -0x80000) {
        TaskEnd();
    }
    work->mark.at.t.y += TickPart(work->speed);
    ModelShow(0, &work->mark);
}

/*
 * @routine 8000BBA8 GrowingMarkEnd
 * WHAT IT DOES: Gives back the mark's files.
 * HOW: The vertices, then the pictures.
 * Entry: the task's work. Exit: nothing.
 */
void GrowingMarkEnd(GrowingMark *work) {
    work->mark.shapes = BlockFree(work->mark.shapes);
    work->mark.pictures = BlockFree(work->mark.pictures);
}

/*
 * @routine 8000BBE0 GrowingMarkShow
 * WHAT IT DOES: Shows the mark at a figure for a time.
 * HOW: GrowingMarkShowAs with task kind 1, id 0 and priority 100.
 * Entry: the figure, the steps it stays at full size. Exit: nothing.
 */
void GrowingMarkShow(Actor *figure, s16 time) {
    GrowingMarkShowAs(figure, time, 1, 0, USUAL_PRIORITY);
}

/*
 * @routine 8000BC10 GrowingMarkShowAs
 * WHAT IT DOES: Shows the mark at a figure for a time, as a task of the caller's choice.
 * HOW: Makes the task; without one left nothing happens.
 * Entry: the figure, the steps, the task's kind, id and priority. Exit: nothing.
 */
void GrowingMarkShowAs(Actor *figure, s16 time, u8 kind, u8 id, u8 priority) {
    GrowingMark *work;

    work = TaskStart(GrowingMarkLoad, kind, id, priority);
    if (work != NULL) {
        work->figure = figure;
        work->angle = 0;
        work->time = time;
    }
}
