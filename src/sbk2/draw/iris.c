/* The iris: a view that is black but for an opening in a shape of its own. The
 * shape is drawn as a model into the depth buffer, then black is laid over the
 * view at a depth at which only the outside takes it. The opening can grow,
 * shrink and move, and one of the two shapes turns. */
#include "sbk2.h"

#define SCREEN_WIDTH 320
#define SCREEN_HEIGHT 240
#define FULL_SIZE 0x10000

#define G_MDSFT_ZSRCSEL 2
#define G_ZS_PIXEL (0 << G_MDSFT_ZSRCSEL)
#define G_ZS_PRIM (1 << G_MDSFT_ZSRCSEL)
#define gDPSetDepthSource(pkt, src) \
    gSPSetOtherMode(pkt, G_SETOTHERMODE_L, G_MDSFT_ZSRCSEL, 1, src)

enum { IRIS_STILL = 0, IRIS_TURNING = 1 };
enum { IRIS_SHOWN = 1 };

typedef struct Light {
    u8 red, green, blue, pad3;
    s8 x, y, z, pad7;
} Light;

typedef struct Ambient {
    u8 red, green, blue, pad3;
} Ambient;

typedef struct Iris {
    /* 0x000 */ u8 pad000[0x16];
    /* 0x016 */ u16 number;      /* the view's */
    /* 0x018 */ u8 pad018[0x98];
    /* 0x0B0 */ s16 left;        /* the part of the screen it covers */
    /* 0x0B2 */ s16 top;
    /* 0x0B4 */ s16 right;
    /* 0x0B6 */ s16 bottom;
    /* 0x0B8 */ u8 pad0B8[0x22];
    /* 0x0DA */ u16 id;
    /* 0x0DC */ u8 pad0DC[0x44];
    /* 0x120 */ Xform camera;
    /* 0x140 */ u8 pad140[0x98];
    /* 0x1D8 */ Light light;
    /* 0x1E0 */ Ambient ambient;
    /* 0x1E4 */ Vec3i place;     /* of the opening, and its way there */
    /* 0x1F0 */ Vec3i place_step;
    /* 0x1FC */ Vec3s place_time;
    /* 0x204 */ s32 size;
    /* 0x208 */ s32 size_step;
    /* 0x20C */ s16 size_time;
    /* 0x20E */ u16 angle;
    /* 0x210 */ s32 flags;
    /* 0x214 */ u8 red;          /* set, but not looked at here */
    /* 0x215 */ u8 green;
    /* 0x216 */ u8 blue;
    /* 0x217 */ u8 pad217;
    /* 0x218 */ s8 shape;
} Iris;

typedef struct Model {
    /* 0x00 */ Xform place;
    /* 0x20 */ void *lists;
    /* 0x24 */ void *vertices;
    /* 0x28 */ void *pictures;
    /* 0x2C */ void *palettes;
    /* 0x30 */ Mtx *mtx;
    /* 0x34 */ s32 pad34[2];
} Model;

typedef struct IrisTask {
    /* 0x00 */ Iris *iris;
    /* 0x04 */ Model still;
    /* 0x40 */ Model turning;
} IrisTask;

typedef struct IrisFile {
    u8 *vertices;               /* in the ROM */
    u8 *vertices_end;
    u8 *pictures;
    u8 *pictures_end;
    u16 size;                   /* of the pictures, unpacked */
    void *lists;
} IrisFile;

extern IrisFile iris_files[2];
extern Gfx iris_black_setup_list[];
extern Xform identity_matrix;  /* a turn of nothing */
extern s32 framebuffer_now;    /* the picture being drawn */
extern Gfx *draw_list_end;   /* where the display list has got to */
extern u16 depth_buffer[];  /* the depth buffer */
extern u16 framebuffers[][SCREEN_WIDTH * SCREEN_HEIGHT];

void ModelShow(s32 view, Model *model);
void *TaskStart(void (*update)(), u8 kind, u8 id, u8 priority);
void TaskSetStep();
void TaskSetEnd();
void TurnZ(Xform *to, u16 angle);
void TurnScale(Xform *turn, s16 x, s16 y, s16 z);
void XformJoin(Xform *a, Xform *b, Xform *to);
void ViewSetPlace(Iris *view, s32 x, s32 y, s32 left, s32 top, s32 right, s32 bottom);
void ViewSetScale(Iris *view, f32 x, f32 y);
void ViewSetLens(Iris *view, f32 angle, f32 aspect, f32 near, f32 far);
void ViewAdd(Iris *view, void *parent, u16 number, u8 priority, u8 kind);
void ViewGroupSetLights(u16 id, u16 count, Light *lights, Ambient *ambient);
void ViewClearDepth(Iris *view);
void ViewSetGroup(Iris *view, u16 id);
void ViewRemove(Iris *view);
void DrawAdd(u16 view, s32 priority, void (*draw)(), void *work);

void IrisLoad(IrisTask *work);
void IrisUpdate(IrisTask *work);
void IrisEnd(IrisTask *work);

/* the opening's size as a model's scale */
#define SCALE_OF(size) ((s64)((size) >> 8) * 0x2000 >> 8)

/*
 * @routine 8000BFA0 IrisShapeBegin
 * WHAT IT DOES: Turns the drawing to the depth buffer, for the shape.
 * HOW: Makes it the colour image.
 * Entry: nothing. Exit: nothing.
 */
void IrisShapeBegin(void) {
    gDPSetColorImage(draw_list_end++, G_IM_FMT_RGBA, G_IM_SIZ_16b, SCREEN_WIDTH, depth_buffer);
}

/*
 * @routine 8000BFD0 IrisBlackDraw
 * WHAT IT DOES: Turns the drawing back to the picture and blackens what lies outside of the shape.
 * HOW: A black rectangle over the view with one depth for all of it.
 * Entry: the task's work. Exit: nothing.
 */
void IrisBlackDraw(IrisTask *work) {
    Iris *iris;

    iris = work->iris;
    gDPSetColorImage(draw_list_end++, G_IM_FMT_RGBA, G_IM_SIZ_16b, SCREEN_WIDTH, framebuffers[framebuffer_now]);
    gSPDisplayList(draw_list_end++, iris_black_setup_list);
    gDPSetScissor(draw_list_end++, G_SC_NON_INTERLACE, iris->left, iris->top, iris->right, iris->bottom);
    gDPSetPrimColor(draw_list_end++, 0, 0, 0, 0, 0, 0xFF);
    gDPSetPrimDepth(draw_list_end++, 0xFFFC, 0);
    gDPSetDepthSource(draw_list_end++, G_ZS_PRIM);
    gSPTextureRectangle(draw_list_end++, iris->left << 2, iris->top << 2, iris->right << 2, iris->bottom << 2, G_TX_RENDERTILE, 0, 0,
                        1 << 10, 1 << 10);
    gDPSetDepthSource(draw_list_end++, G_ZS_PIXEL);
}

/*
 * @routine 8000C208 IrisAddBlack
 * WHAT IT DOES: Has the black laid over the view in this frame.
 * HOW: Puts IrisBlackDraw on the view's list, last.
 * Entry: the task's work. Exit: nothing.
 */
void IrisAddBlack(IrisTask *work) {
    DrawAdd(work->iris->number, 7, IrisBlackDraw, work);
}

/*
 * @routine 8000C238 IrisAddShape
 * WHAT IT DOES: Has the shape drawn into the depth buffer in this frame.
 * HOW: Puts IrisShapeBegin on the view's list, first.
 * Entry: the task's work. Exit: nothing.
 */
void IrisAddShape(IrisTask *work) {
    DrawAdd(work->iris->number, 0, IrisShapeBegin, work);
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
void IrisSetPlace(Iris *iris, Vec3i *place) {
    iris->place = *place;
}

/*
 * @routine 8000C2AC IrisSetSize
 * WHAT IT DOES: Sets the opening's size. Nothing is known to reach it.
 * HOW: Stores it.
 * Entry: the iris, the size. Exit: nothing.
 */
void IrisSetSize(Iris *iris, s32 size) {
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
 * HOW: Works out the step for a frame; in no time it is there at once.
 * Entry: the iris, the size, the frames. Exit: nothing.
 */
void IrisSizeTo(Iris *iris, s32 size, s16 time) {
    if (time == 0) {
        iris->size_time = 0;
        iris->size_step = 0;
        iris->size = size;
    } else {
        iris->size_time = time;
        iris->size_step = (size - iris->size) / time;
    }
}

/*
 * @routine 8000C334 IrisMoveTo
 * WHAT IT DOES: Lets the opening come to a place in a time.
 * HOW: Works out the steps for a frame; in no time it is there at once.
 * Entry: the iris, the place, the frames. Exit: nothing.
 */
void IrisMoveTo(Iris *iris, Vec3i *place, s16 time) {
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
        iris->place_step.y = (place->y - iris->place.y) / time;
        iris->place_step.z = (place->z - iris->place.z) / time;
    }
}

/*
 * @routine 8000C440 IrisOpen
 * WHAT IT DOES: Opens the iris's view and starts its task.
 * HOW: The view covers the whole screen, with one light from the front above. The iris is off at first.
 * Entry: the iris, the view's number and priority, its id, the shape, the task's kind and id. Exit: nothing.
 */
void IrisOpen(Iris *iris, u16 number, u8 priority, u16 id, u8 shape, u16 kind, u16 task_id) {
    Xform unused;
    IrisTask *work;

    ViewAdd(iris, NULL, number, priority, 1);
    ViewSetScale(iris, 1.0f, 1.0f);
    ViewSetGroup(iris, id);
    ViewSetPlace(iris, 0, 0, -160, -120, 159, 119);
    ViewSetLens(iris, 40.0f, 1.3333334f, 10.0f, 10000.0f);
    iris->light.x = 0;
    iris->light.y = 0x7F;
    iris->light.z = 0x7F;
    iris->light.red = 0;
    iris->light.green = 0;
    iris->light.blue = 0;
    iris->ambient.red = 0;
    iris->ambient.green = 0;
    iris->ambient.blue = 0;
    ViewGroupSetLights(iris->id, 1, &iris->light, &iris->ambient);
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
    ViewRemove(iris);
}

/*
 * @routine 8000C5AC IrisLoad
 * WHAT IT DOES: Loads the two shapes.
 * HOW: The opening is at full size and at rest.
 * Entry: the task's work. Exit: nothing.
 */
void IrisLoad(IrisTask *work) {
    IrisFile *file;
    s32 scale;

    work->still.vertices = work->still.pictures = work->still.palettes = NULL;
    work->turning.vertices = work->turning.pictures = work->turning.palettes = NULL;
    work->iris->size = FULL_SIZE;
    work->iris->size_step = 0;
    work->iris->size_time = 0;
    work->iris->angle = 0;
    work->still.place = identity_matrix;
    work->turning.place = identity_matrix;
    work->iris->place_time.x = work->iris->place_time.y = work->iris->place_time.z = 0;
    work->iris->place_step.x = work->iris->place_step.y = work->iris->place_step.z = 0;
    file = iris_files;
    work->still.vertices = LoadPlain(file->vertices, file->vertices_end);
    work->still.pictures = LoadPacked(file->pictures, file->pictures_end, file->size);
    work->still.palettes = NULL;
    work->still.lists = file->lists;
    scale = SCALE_OF(work->iris->size);
    TurnScale(&work->still.place, scale, scale, scale);
    file++;
    work->turning.vertices = LoadPlain(file->vertices, file->vertices_end);
    work->turning.pictures = LoadPacked(file->pictures, file->pictures_end, file->size);
    work->turning.palettes = NULL;
    work->turning.lists = file->lists;
    scale = SCALE_OF(work->iris->size);
    TurnScale(&work->turning.place, scale, scale, scale);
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
    s32 scale;

    if (work->iris->flags & IRIS_SHOWN) {
        turn = identity_matrix;
        camera = identity_matrix;
        ViewClearDepth(work->iris);
        IrisAddBlack(work);
        switch (work->iris->shape) {
        case IRIS_STILL:
            work->iris->angle = 0;
            work->still.place = work->iris->camera;
            work->still.place.t = work->iris->place;
            scale = SCALE_OF(work->iris->size);
            TurnScale(&work->still.place, scale, scale, scale);
            ModelShow(work->iris->number, &work->still);
            break;
        case IRIS_TURNING:
            TurnZ(&turn, work->iris->angle);
            camera = work->iris->camera;
            XformJoin(&turn, &camera, &work->turning.place);
            work->turning.place.t = work->iris->place;
            scale = SCALE_OF(work->iris->size);
            TurnScale(&work->turning.place, scale, scale, scale);
            ModelShow(work->iris->number, &work->turning);
            if (work->iris->size_time != 0) {
                work->iris->angle += 0xB6;
            }
            break;
        }
        IrisAddShape(work);
        if (work->iris->size_time > 0) {
            work->iris->size += work->iris->size_step;
            work->iris->size_time--;
        }
        if (work->iris->place_time.x > 0) {
            work->iris->place.x += work->iris->place_step.x;
            work->iris->place_time.x--;
        }
        if (work->iris->place_time.y > 0) {
            work->iris->place.y += work->iris->place_step.y;
            work->iris->place_time.y--;
        }
        if (work->iris->place_time.z > 0) {
            work->iris->place.z += work->iris->place_step.z;
            work->iris->place_time.z--;
        }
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
    work->still.palettes = BlockFree(work->still.palettes);
    work->still.pictures = BlockFree(work->still.pictures);
    work->still.vertices = BlockFree(work->still.vertices);
    work->turning.palettes = BlockFree(work->turning.palettes);
    work->turning.pictures = BlockFree(work->turning.pictures);
    work->turning.vertices = BlockFree(work->turning.vertices);
}
