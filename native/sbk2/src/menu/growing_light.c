/* A light in a cutscene that grows to its size, stays, and fades. */
#include "sbk2.h"

typedef struct GrowingLight {
    /* 0x00 */ SlidingPart slide;
    /* 0x54 */ Xform at;
    /* 0x74 */ u16 view;
    /* 0x76 */ s16 frames;
    /* 0x78 */ s32 size;
    /* 0x7C */ s32 full_size;
    /* 0x80 */ s32 fade;
    /* 0x84 */ s8 state;
} GrowingLight;
TASK_FITS(GrowingLight);

enum { LIGHT_GROW = 0, LIGHT_STAY = 1, LIGHT_FADE = 2 };

extern const ModelLists light_spot_flat_lists;

/*
 * @routine 860B5500 GrowingLightMake
 * WHAT IT DOES: Makes a light that grows at a place.
 * HOW: Makes its task and copies the place and turn.
 * Entry: the view, the place and turn, how many steps it lasts, its full size. Exit: nothing.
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
    light->slide.part.shapes = LoadPlain(FILE_GROWING_LIGHT_SHAPES);
    light->slide.part.pictures = LoadPacked(FILE_GROWING_LIGHT_PICTURES);
    light->slide.part.lists = &light_spot_flat_lists;
    light->slide.part.paint = NULL;
    light->slide.palette = 1;
    light->fade = 0x800000;
    light->slide.part.alpha = 0x80;
    light->slide.pictures = LoadPacked(FILE_GROWING_LIGHT_SHEET);
    light->slide.s = 0;
    light->slide.t = 0;
    light->slide.step_s = 0;
    light->slide.step_t = 0x10;
    light->slide.picture = 0;
    light->slide.is_8bit = 0;
    TaskSetStep(GrowingLightUpdate);
}

/*
 * @routine 860B5660 GrowingLightUpdate
 * WHAT IT DOES: Grows a light, holds it until its steps are over, and fades it.
 * HOW: Only its height grows. Its steps are counted from the start, so they may be over before it is full.
 * Entry: the light. Exit: nothing.
 */
void GrowingLightUpdate(GrowingLight *light) {
    switch (light->state) {
    case LIGHT_GROW:
        light->size += TickPart(0x222);
        if (light->size > light->full_size) {
            light->size = light->full_size;
            if (TickLast()) {
                light->state = LIGHT_STAY;
            }
        }
        break;
    case LIGHT_STAY:
        if (light->frames == 0 && TickLast()) {
            light->state = LIGHT_FADE;
        }
        break;
    case LIGHT_FADE:
        light->fade -= TickPart(0x60000);
        light->slide.part.alpha = light->fade >> 16;
        if (light->fade < 0) {
            light->fade = 0;
            TaskEnd();
            return;
        }
        break;
    }
    light->slide.s += TickPart(light->slide.step_s);
    light->slide.t += TickPart(light->slide.step_t);
    light->slide.s &= 0xFF;
    light->slide.t &= 0xFF;
    light->slide.part.at = light->at;
    TurnScale(&light->slide.part.at, 0x2000, light->size, 0x2000);
    SlidingFadedAdd(light->view, &light->slide);
    if (light->frames > 0 && TickLast()) {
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
    light->slide.pictures = BlockFree(light->slide.pictures);
    light->slide.part.pictures = BlockFree(light->slide.part.pictures);
    light->slide.part.shapes = BlockFree(light->slide.part.shapes);
}
