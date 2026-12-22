/* Eight pictures along course 9 that light up two by two as the riders
 * come nearer, and the sound that goes with it. */
#include "course_things.h"

typedef struct WakingLights {
    /* 0x00 */ Mtx *matrices;
    /* 0x04 */ const SpriteSheet *pictures;
    /* 0x08 */ u8 picture[8];
} WakingLights;
TASK_FITS(WakingLights);

typedef struct WakingSound {
    s16 lap;    /* the lap it is played in next */
} WakingSound;
TASK_FITS(WakingSound);

extern Vec3i waking_light_places[];   /* where the lights are */
extern Vtx waking_light_corners[];
extern Gfx picture_setup[];     /* set up for flat pictures */

/*
 * @routine 8B0BC13C WakingLightsLoad
 * WHAT IT DOES: Loads the pictures of the lights.
 * HOW: They are in the course's own file.
 * Entry: the task. Exit: nothing.
 */
void WakingLightsLoad(WakingLights *o) {
    o->pictures = CourseLoadSecondFile(9);
    o->matrices = NULL;
    TaskSetEnd(WakingLightsEnd);
    TaskSetStep(WakingLightsPlace);
}

/*
 * @routine 8B0BC184 WakingLightsPlace
 * WHAT IT DOES: Puts the eight lights in their places.
 * HOW: Makes a matrix for each.
 * Entry: the task. Exit: nothing.
 */
void WakingLightsPlace(WakingLights *o) {
    s32 i;

    o->matrices = TaskGetBlock(8 * sizeof(Mtx));
    for (i = 0; i < 8; i++) {
        unturned_place.t = waking_light_places[i];
        MatrixFromXform(&unturned_place, &o->matrices[i]);
    }
    TaskSetStep(WakingLightsRun);
}

/*
 * @routine 8B0BC220 WakingLightsRun
 * WHAT IT DOES: Lights as many as the riders have come to and has them drawn.
 * HOW: Of the riders on the pieces of ground 7 to 11 the furthest counts: 7 lights two, 8 four, 9 six, 10 and 11 all.
 * Entry: the task. Exit: nothing.
 */
void WakingLightsRun(WakingLights *o) {
    Race *race;
    s32 furthest;
    s32 lit;
    s32 i;

    race = SceneMemory();
    furthest = 0;
    for (i = 0; i < race->rider_count; i++) {
        if (race->riders[i].ground_cell >= 7 && race->riders[i].ground_cell <= 11) {
            if (race->riders[i].ground_cell > furthest) {
                furthest = race->riders[i].ground_cell;
            }
        }
    }
    lit = 0;
    if (furthest >= 7) {
        lit = 2;
    }
    if (furthest >= 8) {
        lit = 4;
    }
    if (furthest >= 9) {
        lit = 6;
    }
    if (furthest >= 10) {
        lit = 8;
    }
    for (i = 0; i < lit; i++) {
        o->picture[i] = 8;
    }
    for (i = lit; i < 8; i++) {
        o->picture[i] = 9;
    }
    for (i = 0; i < VIEWS; i++) {
        DrawAdd(i, 4, WakingLightsDraw, o);
    }
}

/*
 * @routine 8B0BC340 WakingLightsEnd
 * WHAT IT DOES: Gives back the memory of the lights.
 * HOW: Frees the matrices and the pictures.
 * Entry: the task. Exit: nothing.
 */
void WakingLightsEnd(WakingLights *o) {
    o->matrices = BlockFree(o->matrices);
    o->pictures = BlockFree(o->pictures);
}

/*
 * @routine 8B0BC378 WakingLightsDraw
 * WHAT IT DOES: Draws the lights one view can see.
 * HOW: A picture is loaded only when it differs from the one before.
 * Entry: the task. Exit: nothing.
 */
void WakingLightsDraw(WakingLights *o) {
    FoundPicture image;
    s32 last;
    s32 i;

    last = -1;
    gSPDisplayList(draw_list_end++, picture_setup);
    drawn_last = -1;
    for (i = 0; i < 8; i++) {
        if (PlaceTooFar(&waking_light_places[i]) == 0) {
            if (o->picture[i] != last) {
                last = o->picture[i];
                SheetFindPicture(o->pictures, last, &image);
                gDPLoadTextureBlock_4b(draw_list_end++, image.image, G_IM_FMT_CI, image.width, image.height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
                gDPLoadTLUT_pal16(draw_list_end++, 0, image.palette);
            }
            gSPMatrixOf(draw_list_end++, &o->matrices[i], G_MTX_LOAD, &o->matrices[i], 0);
            gSPMatrixFacing(draw_list_end++);
            gSPVertex(draw_list_end++, waking_light_corners, 4, 0);
            gSP2Triangles(draw_list_end++, 0, 3, 2, 2, 1, 0);
        }
    }
}

/*
 * @routine 8B0BC72C WakingLightsSoundStart
 * WHAT IT DOES: Starts the task that plays the sound of the lights.
 * HOW: Waits for the first lap.
 * Entry: the task. Exit: nothing.
 */
void WakingLightsSoundStart(WakingSound *o) {
    o->lap = 0;
    TaskSetStep(WakingLightsSoundRun);
}

/*
 * @routine 8B0BC750 WakingLightsSoundRun
 * WHAT IT DOES: Plays a sound when the first player of a lap comes to the lights.
 * HOW: The pieces of ground 7 to 10 count; once a lap.
 * Entry: the task. Exit: nothing.
 */
void WakingLightsSoundRun(WakingSound *o) {
    Race *race;
    s32 i;

    race = SceneMemory();
    for (i = 0; i < race->human_count; i++) {
        if (race->riders[i].lap == o->lap && race->riders[i].ground_cell >= 7 && race->riders[i].ground_cell <= 10) {
            o->lap++;
            SoundOnceFullEcho(12, 6);
        }
    }
}
