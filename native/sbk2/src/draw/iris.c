/* The iris: a view that is black but for an opening in a shape of its own. The
 * shape is drawn as a model into the depth alone, then black is laid over the
 * rest of the view. The opening can grow, shrink and move, and one of the two
 * shapes turns. */
#include "sbk2.h"

#define FULL_SIZE 0x10000

enum { IRIS_STILL = 0, IRIS_TURNING = 1 };
enum { IRIS_SHOWN = 1 };

typedef struct IrisTask {
    /* 0x00 */ Iris *iris;
    /* 0x04 */ Model still;
    /* 0x40 */ Model turning;
} IrisTask;
TASK_FITS(IrisTask);

typedef struct IrisFile {
    RawFile shapes;
    RawFile pictures;           /* packed: its size has only half a word */
    u16 size;
    const ModelLists *lists;
} IrisFile;

extern IrisFile iris_files[2];
extern Gfx iris_black_setup_list[];

/* the opening's size as a model's scale */
#define SCALE_OF(size) ((s64)((size) >> 8) * 0x2000 >> 8)

/*
 * WHAT IT DOES: Gives a shape the opening's size.
 * HOW: At full size the opening shows the whole screen, so in a view that sees more to the sides
 *   or above than the lens it has to be larger: by all of it at full size, by less the smaller the
 *   opening is.
 * Entry: the iris, the shape's model. Exit: its turn, scaled.
 */
static void IrisScale(const Iris *iris, Model *model) {
    s32 scale;
    s32 part;
    f32 more;

    scale = SCALE_OF(iris->size);
    more = iris->view.wide > iris->view.tall ? iris->view.wide : iris->view.tall;
    if (more > 1.0f) {
        part = iris->size > FULL_SIZE ? FULL_SIZE : iris->size;
        scale = (s32)(scale * (1.0f + (more - 1.0f) * part / FULL_SIZE));
    }
    TurnScale(&model->at, scale, scale, scale);
}

/*
 * WHAT IT DOES: Moves one value of the iris on, while its time runs.
 * HOW: At the end it stands where the console's steps would have brought it, whichever tick of a
 *   step it set out in.
 * Entry: the value, what a step adds, where it ends, its time in steps. Exit: the value, the time.
 */
static void IrisAdvance(s32 *value, s32 step, s32 end, s16 *time) {
    if (*time > 0) {
        *value += TickPart(step);
        if (TickLast()) {
            (*time)--;
            if (*time == 0) {
                *value = end;
            }
        }
    }
}

/*
 * @routine 8000BFA0 IrisShapeBegin
 * WHAT IT DOES: Has only the depth drawn, for the shape.
 * HOW: What follows leaves no colour.
 * Entry: the task's work. Exit: nothing.
 */
void IrisShapeBegin(IrisTask *work) {
    gxDepthOnly(draw_list_end++, 1);
}

/*
 * @routine 8000BFD0 IrisBlackDraw
 * WHAT IT DOES: Has colours drawn again and blackens what lies outside of the shape.
 * HOW: Black over the whole view but for where the shape lies.
 * Entry: the task's work. Exit: nothing.
 */
void IrisBlackDraw(IrisTask *work) {
    gxDepthOnly(draw_list_end++, 0);
    gSPDisplayList(draw_list_end++, iris_black_setup_list);
    drawn_last = -1;
    gDPSetScissor(draw_list_end++, G_SC_NON_INTERLACE, clip_edges.left, clip_edges.top, clip_edges.right, clip_edges.bottom);
    gDPSetPrimColor(draw_list_end++, 0, 0, 0, 0, 0, 0xFF);
    gxFillRest(draw_list_end++, clip_edges.left, clip_edges.top, clip_edges.right, clip_edges.bottom);
}

/*
 * @routine 8000C208 IrisAddBlack
 * WHAT IT DOES: Has the black laid over the view in this tick.
 * HOW: Puts IrisBlackDraw on the view's list, last.
 * Entry: the task's work. Exit: nothing.
 */
void IrisAddBlack(IrisTask *work) {
    DrawAdd(work->iris->view.number, 7, IrisBlackDraw, work);
}

/*
 * @routine 8000C238 IrisAddShape
 * WHAT IT DOES: Has the shape drawn into the depth in this tick.
 * HOW: Puts IrisShapeBegin on the view's list, first.
 * Entry: the task's work. Exit: nothing.
 */
void IrisAddShape(IrisTask *work) {
    DrawAdd(work->iris->view.number, 0, IrisShapeBegin, work);
}

/*
 * @routine 8000C268 IrisTurnOn
 * WHAT IT DOES: Turns the iris on.
 * HOW: Sets its mark.
 * Entry: the iris. Exit: nothing.
 */
void IrisTurnOn(Iris *iris) {
    iris->flags |= IRIS_SHOWN;
}

/*
 * @routine 8000C278 IrisTurnOff
 * WHAT IT DOES: Turns the iris off.
 * HOW: Clears its mark.
 * Entry: the iris. Exit: nothing.
 */
void IrisTurnOff(Iris *iris) {
    iris->flags &= ~IRIS_SHOWN;
}

/*
 * @routine 8000C28C IrisSetPlace
 * WHAT IT DOES: Puts the opening at a place. Nothing is known to reach it.
 * HOW: Copies the place.
 * Entry: the iris, the place. Exit: nothing.
 */
void IrisSetPlace(Iris *iris, const Vec3i *place) {
    iris->place_end.x += place->x - iris->place.x;
    iris->place_end.y += place->y - iris->place.y;
    iris->place_end.z += place->z - iris->place.z;
    iris->place = *place;
}

/*
 * @routine 8000C2AC IrisSetSize
 * WHAT IT DOES: Sets the opening's size. Nothing is known to reach it.
 * HOW: Stores it.
 * Entry: the iris, the size. Exit: nothing.
 */
void IrisSetSize(Iris *iris, s32 size) {
    iris->size_end += size - iris->size;
    iris->size = size;
}

/*
 * @routine 8000C2B4 IrisSetShape
 * WHAT IT DOES: Chooses the opening's shape.
 * HOW: Stores it.
 * Entry: the iris, the shape. Exit: nothing.
 */
void IrisSetShape(Iris *iris, s32 shape) {
    iris->shape = shape;
}

/*
 * @routine 8000C2BC IrisSetColor
 * WHAT IT DOES: Sets a colour with the iris; its drawing does not use it.
 * HOW: Stores the three parts.
 * Entry: the iris, red, green, blue. Exit: nothing.
 */
void IrisSetColor(Iris *iris, s32 red, s32 green, s32 blue) {
    iris->red = red;
    iris->green = green;
    iris->blue = blue;
}

/*
 * @routine 8000C2CC IrisSizeTo
 * WHAT IT DOES: Lets the opening come to a size in a time.
 * HOW: Works out the way of a step; in no time it is there at once.
 * Entry: the iris, the size, the steps. Exit: nothing.
 */
void IrisSizeTo(Iris *iris, s32 size, s16 time) {
    if (time == 0) {
        iris->size_time = 0;
        iris->size_step = 0;
        iris->size = size;
    } else {
        iris->size_time = time;
        iris->size_step = (size - iris->size) / time;
        iris->size_end = iris->size + iris->size_step * time;
    }
}

/*
 * @routine 8000C334 IrisMoveTo
 * WHAT IT DOES: Lets the opening come to a place in a time.
 * HOW: Works out the ways of a step; in no time it is there at once.
 * Entry: the iris, the place, the steps. Exit: nothing.
 */
void IrisMoveTo(Iris *iris, const Vec3i *place, s16 time) {
    if (time == 0) {
        iris->place_time.x = 0;
        iris->place_time.y = 0;
        iris->place_time.z = 0;
        iris->place_step.x = 0;
        iris->place_step.y = 0;
        iris->place_step.z = 0;
        iris->place.x = place->x;
        iris->place.y = place->y;
        iris->place.z = place->z;
    } else {
        iris->place_time.x = time;
        iris->place_time.y = time;
        iris->place_time.z = time;
        iris->place_step.x = (place->x - iris->place.x) / time;
        iris->place_end.x = iris->place.x + iris->place_step.x * time;
        iris->place_step.y = (place->y - iris->place.y) / time;
        iris->place_end.y = iris->place.y + iris->place_step.y * time;
        iris->place_step.z = (place->z - iris->place.z) / time;
        iris->place_end.z = iris->place.z + iris->place_step.z * time;
    }
}

/*
 * @routine 8000C440 IrisOpen
 * WHAT IT DOES: Opens the iris's view and starts its task.
 * HOW: The view covers the whole screen, with one light from the front above. The iris is off at first.
 * Entry: the iris, the view's number and priority, its id, the shape, the task's kind and id. Exit: nothing.
 */
void IrisOpen(Iris *iris, u16 number, u8 priority, u16 id, u8 shape, u16 kind, u16 task_id) {
    IrisTask *work;

    ViewAdd(&iris->view, NULL, number, priority, 1);
    ViewSetScale(&iris->view, 1.0f, 1.0f);
    ViewSetGroup(&iris->view, id);
    ViewSetPlace(&iris->view, 0, 0, -160, -120, 159, 119);
    ViewSetLens(&iris->view, 40.0f, 1.3333334f, 10.0f, 10000.0f);
    iris->light.direction[0] = 0;
    iris->light.direction[1] = 0x7F;
    iris->light.direction[2] = 0x7F;
    iris->light.colour[0] = 0;
    iris->light.colour[1] = 0;
    iris->light.colour[2] = 0;
    iris->ambient[0] = 0;
    iris->ambient[1] = 0;
    iris->ambient[2] = 0;
    ViewGroupSetLights(iris->view.group, 1, &iris->light, iris->ambient);
    iris->flags = 0;
    iris->shape = shape;
    work = TaskStart(IrisLoad, kind, task_id, 0);
    if (work != NULL) {
        work->iris = iris;
    }
}

/*
 * @routine 8000C590 IrisClose
 * WHAT IT DOES: Closes the iris's view.
 * HOW: Hands it on.
 * Entry: the iris. Exit: nothing.
 */
void IrisClose(Iris *iris) {
    ViewRemove(&iris->view);
}

/*
 * @routine 8000C5AC IrisLoad
 * WHAT IT DOES: Loads the two shapes.
 * HOW: The opening is at full size and at rest.
 * Entry: the task's work. Exit: nothing.
 */
void IrisLoad(IrisTask *work) {
    IrisFile *file;

    work->still.shapes = work->still.pictures = work->still.paint = NULL;
    work->turning.shapes = work->turning.pictures = work->turning.paint = NULL;
    work->iris->size = FULL_SIZE;
    work->iris->size_step = 0;
    work->iris->size_end = FULL_SIZE;
    work->iris->size_time = 0;
    work->iris->angle = 0;
    work->iris->place_end = work->iris->place;
    work->still.at = identity_matrix;
    work->turning.at = identity_matrix;
    work->iris->place_time.x = work->iris->place_time.y = work->iris->place_time.z = 0;
    work->iris->place_step.x = work->iris->place_step.y = work->iris->place_step.z = 0;
    file = iris_files;
    work->still.shapes = LoadPlain(file->shapes.file);
    work->still.pictures = LoadPacked(file->pictures.file);
    work->still.paint = NULL;
    work->still.lists = file->lists;
    IrisScale(work->iris, &work->still);
    file++;
    work->turning.shapes = LoadPlain(file->shapes.file);
    work->turning.pictures = LoadPacked(file->pictures.file);
    work->turning.paint = NULL;
    work->turning.lists = file->lists;
    IrisScale(work->iris, &work->turning);
    TaskSetEnd(IrisEnd);
    TaskSetStep(IrisUpdate);
}

/*
 * @routine 8000C7A4 IrisUpdate
 * WHAT IT DOES: Draws the iris and moves it on.
 * HOW: The shape stands as the view's camera does, so that it is seen from the front. The second one turns, but only while
 *   its size changes. The size and each part of the place have a time of their own. While the iris is off its size is set back.
 * Entry: the task's work. Exit: nothing.
 */
void IrisUpdate(IrisTask *work) {
    Xform turn;
    Xform camera;

    if (work->iris->flags & IRIS_SHOWN) {
        turn = identity_matrix;
        camera = identity_matrix;
        ViewClearDepth(&work->iris->view);
        IrisAddBlack(work);
        switch (work->iris->shape) {
        case IRIS_STILL:
            work->iris->angle = 0;
            work->still.at = work->iris->view.camera;
            work->still.at.t = work->iris->place;
            IrisScale(work->iris, &work->still);
            ModelShow(work->iris->view.number, &work->still);
            break;
        case IRIS_TURNING:
            TurnZ(&turn, work->iris->angle);
            camera = work->iris->view.camera;
            XformJoin(&turn, &camera, &work->turning.at);
            work->turning.at.t = work->iris->place;
            IrisScale(work->iris, &work->turning);
            ModelShow(work->iris->view.number, &work->turning);
            if (work->iris->size_time != 0) {
                work->iris->angle += TickPart(0xB6);
            }
            break;
        }
        IrisAddShape(work);
        IrisAdvance(&work->iris->size, work->iris->size_step, work->iris->size_end, &work->iris->size_time);
        IrisAdvance(&work->iris->place.x, work->iris->place_step.x, work->iris->place_end.x, &work->iris->place_time.x);
        IrisAdvance(&work->iris->place.y, work->iris->place_step.y, work->iris->place_end.y, &work->iris->place_time.y);
        IrisAdvance(&work->iris->place.z, work->iris->place_step.z, work->iris->place_end.z, &work->iris->place_time.z);
    } else {
        work->iris->size = FULL_SIZE;
        work->iris->size_step = 0;
        work->iris->size_time = 0;
        work->iris->angle = 0;
    }
}

/*
 * @routine 8000CA80 IrisEnd
 * WHAT IT DOES: Gives back the two shapes' files.
 * HOW: From the last to the first.
 * Entry: the task's work. Exit: nothing.
 */
void IrisEnd(IrisTask *work) {
    work->still.paint = BlockFree(work->still.paint);
    work->still.pictures = BlockFree(work->still.pictures);
    work->still.shapes = BlockFree(work->still.shapes);
    work->turning.paint = BlockFree(work->turning.paint);
    work->turning.pictures = BlockFree(work->turning.pictures);
    work->turning.shapes = BlockFree(work->turning.shapes);
}
