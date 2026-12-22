/* A light in a cutscene that stands still, its picture flowing over it, for a
 * number of steps. */
#include "sbk2.h"

typedef struct LightSpot {
    /* 0x00 */ SlidingPart slide;
    /* 0x54 */ u16 view;
    /* 0x56 */ s16 frames;
    /* 0x58 */ s16 kind;
} LightSpot;
TASK_FITS(LightSpot);

extern const ModelLists light_spot_lists;
extern const ModelLists light_spot_flat_lists;

/*
 * @routine 860B5290 LightSpotMake
 * WHAT IT DOES: Makes a light at a place.
 * HOW: Makes its task and copies the place and turn.
 * Entry: the view, the place and turn, how many steps it lasts, its kind. Exit: nothing.
 */
void LightSpotMake(u16 view, Xform *at, s16 frames, s16 kind) {
    LightSpot *light;

    light = TaskStart(LightSpotInit, 1, 0, 0);
    if (light != NULL) {
        light->view = view;
        light->slide.part.at = *at;
        light->frames = frames;
        light->kind = kind;
    }
}

/*
 * @routine 860B5318 LightSpotInit
 * WHAT IT DOES: Sets a light up: loads its shape, by its kind, and its pictures.
 * HOW: The picture flows along one side only.
 * Entry: the light. Exit: nothing.
 */
void LightSpotInit(LightSpot *light) {
    TaskSetEnd(LightSpotFree);
    switch (light->kind) {
    case 0:
    default:
        light->slide.part.shapes = LoadPlain(FILE_LIGHT_SPOT_SHAPES);
        light->slide.part.pictures = LoadPacked(FILE_LIGHT_SPOT_PICTURES);
        light->slide.part.paint = NULL;
        light->slide.part.lists = &light_spot_lists;
        light->slide.palette = 0;
        break;
    case 1:
        light->slide.part.shapes = LoadPlain(FILE_GROWING_LIGHT_SHAPES);
        light->slide.part.pictures = LoadPacked(FILE_GROWING_LIGHT_PICTURES);
        light->slide.part.paint = NULL;
        light->slide.part.lists = &light_spot_flat_lists;
        light->slide.palette = 1;
        break;
    }
    light->slide.pictures = LoadPacked(FILE_GROWING_LIGHT_SHEET);
    light->slide.s = 0;
    light->slide.t = 0;
    light->slide.step_s = 0;
    light->slide.step_t = 0x10;
    light->slide.picture = 0;
    light->slide.is_8bit = 0;
    TaskSetStep(LightSpotUpdate);
}

/*
 * @routine 860B5438 LightSpotUpdate
 * WHAT IT DOES: Draws a light and lets its picture flow, until its steps are over.
 * HOW: The picture's place goes round at 256.
 * Entry: the light. Exit: nothing.
 */
void LightSpotUpdate(LightSpot *light) {
    if (light->frames == 0 && TickLast()) {
        TaskEnd();
    }
    light->slide.s += TickPart(light->slide.step_s);
    light->slide.t += TickPart(light->slide.step_t);
    light->slide.s &= 0xFF;
    light->slide.t &= 0xFF;
    SlidingAdd(light->view, &light->slide);
    if (TickLast()) {
        light->frames--;
    }
}

/*
 * @routine 860B54B4 LightSpotFree
 * WHAT IT DOES: Gives a light's memory back when its task ends.
 * HOW: Frees the sheet, the pictures and the shapes.
 * Entry: the light. Exit: nothing.
 */
void LightSpotFree(LightSpot *light) {
    light->slide.pictures = BlockFree(light->slide.pictures);
    light->slide.part.pictures = BlockFree(light->slide.part.pictures);
    light->slide.part.shapes = BlockFree(light->slide.part.shapes);
}
