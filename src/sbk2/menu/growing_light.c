/* A light in a cutscene that grows to its size, stays, and fades. */
#include "sbk2.h"

/* One drawn piece: where it stands and the lists that draw it. */
typedef struct Part {
    /* 0x00 */ Xform m;
    /* 0x20 */ void *lists;
    /* 0x24 */ void *shapes;
    /* 0x28 */ void *pictures;
    /* 0x2C */ s32 more_pictures;
    /* 0x30 */ u8 pad30[0xB];
    /* 0x3B */ u8 alpha;
} Part; /* 0x3C */

typedef struct GrowingLight {
    /* 0x00 */ Part part;
    /* 0x3C */ void *sheet;
    /* 0x40 */ s32 pad40;
    /* 0x44 */ u16 u;
    /* 0x46 */ u16 v;
    /* 0x48 */ u16 flow_u;
    /* 0x4A */ u16 flow_v;
    /* 0x4C */ u16 picture;
    /* 0x4E */ u16 is_8bit;
    /* 0x50 */ s16 palette;
    /* 0x52 */ s16 pad52;
    /* 0x54 */ Xform at;
    /* 0x74 */ u16 view;
    /* 0x76 */ s16 frames;
    /* 0x78 */ s32 size;
    /* 0x7C */ s32 full_size;
    /* 0x80 */ s32 fade;
    /* 0x84 */ s8 state;
} GrowingLight;

enum { LIGHT_GROW = 0, LIGHT_STAY = 1, LIGHT_FADE = 2 };

extern u8 growing_light_shapes_file[], growing_light_shapes_file_end[];  /* the shape in the ROM */
extern u8 growing_light_sheet_file[], growing_light_sheet_file_end[], growing_light_pictures_file[], growing_light_pictures_file_end[];  /* the pictures */
extern u8 light_spot_flat_lists[];

void SlidingFadedAdd();
void *TaskStart();
void TaskSetStep();
void TaskSetEnd();
void TaskEnd();
void TurnScale(Xform *m, s16 x, s16 y, s16 z);
void GrowingLightInit(GrowingLight *light);
void GrowingLightUpdate(GrowingLight *light);
void GrowingLightFree(GrowingLight *light);

/*
 * @routine 860B5500 GrowingLightMake
 * WHAT IT DOES: Makes a light that grows at a place.
 * HOW: Makes its task and copies the place and turn.
 * Entry: the view, the place and turn, how many frames it lasts, its full size. Exit: nothing.
 */
void GrowingLightMake(u16 view, Xform *at, s16 frames, s32 full_size) {
    GrowingLight *light;

    light = TaskStart(GrowingLightInit, 1, 0, 0);
    if (light != NULL) {
        light->view = view;
        light->at = *at;
        light->frames = frames;
        light->size = 0;
        light->full_size = full_size;
        light->state = LIGHT_GROW;
    }
}

/*
 * @routine 860B5590 GrowingLightInit
 * WHAT IT DOES: Sets a growing light up: loads its shape and pictures.
 * HOW: It is half clear from the start.
 * Entry: the light. Exit: nothing.
 */
void GrowingLightInit(GrowingLight *light) {
    TaskSetEnd(GrowingLightFree);
    light->part.shapes = LoadPlain(growing_light_shapes_file, growing_light_shapes_file_end);
    light->part.pictures = LoadPacked(growing_light_pictures_file, growing_light_pictures_file_end, 0x200);
    light->part.lists = light_spot_flat_lists;
    light->part.more_pictures = 0;
    light->palette = 1;
    light->fade = 0x800000;
    light->part.alpha = 0x80;
    light->sheet = LoadPacked(growing_light_sheet_file, growing_light_sheet_file_end, 0x858);
    light->u = 0;
    light->v = 0;
    light->flow_u = 0;
    light->flow_v = 0x10;
    light->picture = 0;
    light->is_8bit = 0;
    TaskSetStep(GrowingLightUpdate);
}

/*
 * @routine 860B5660 GrowingLightUpdate
 * WHAT IT DOES: Grows a light, holds it until its frames are over, and fades it.
 * HOW: Only its height grows. Its frames are counted from the start, so they may be over before it is full.
 * Entry: the light. Exit: nothing.
 */
void GrowingLightUpdate(GrowingLight *light) {
    switch (light->state) {
    case LIGHT_GROW:
        light->size += 0x222;
        if (light->size > light->full_size) {
            light->size = light->full_size;
            light->state = LIGHT_STAY;
        }
        break;
    case LIGHT_STAY:
        if (light->frames == 0) {
            light->state = LIGHT_FADE;
        }
        break;
    case LIGHT_FADE:
        light->fade -= 0x60000;
        light->part.alpha = light->fade >> 16;
        if (light->fade < 0) {
            light->fade = 0;
            TaskEnd();
            return;
        }
        break;
    }
    light->u += light->flow_u;
    light->v += light->flow_v;
    light->u &= 0xFF;
    light->v &= 0xFF;
    light->part.m = light->at;
    TurnScale(&light->part.m, 0x2000, light->size, 0x2000);
    SlidingFadedAdd(light->view, light);
    if (light->frames > 0) {
        light->frames--;
    }
}

/*
 * @routine 860B5794 GrowingLightFree
 * WHAT IT DOES: Gives a growing light's memory back when its task ends.
 * HOW: Frees the sheet, the pictures and the shapes.
 * Entry: the light. Exit: nothing.
 */
void GrowingLightFree(GrowingLight *light) {
    light->sheet = BlockFree(light->sheet);
    light->part.pictures = BlockFree(light->part.pictures);
    light->part.shapes = BlockFree(light->part.shapes);
}
