/* What is seen on a rider for a moment: the light at the ends of his board
 * when he leaves a jump, the light on his back, and the ring that goes up
 * round him. */
#include "sbk2.h"

/* The four corners of a picture that stands in the world. */
typedef struct {
    struct {
        s16 at[3];
        u16 flag;
        s16 texture[2];
        u8 color[4];
    } corner[4];
} Corners; /* 0x40 */

/* A picture that stands in the world and always faces the camera. */
typedef struct {
    /* 0x00 */ Corners *corners;
    /* 0x04 */ Vec3i pos;
    /* 0x10 */ void *picture;
    /* 0x14 */ void *palette;
    /* 0x18 */ u8 width, height;
    /* 0x1A */ u8 alpha;
    /* 0x1C */ s32 pad1C;
} Billboard; /* 0x20 */

typedef struct {
    /* 0x00 */ u8 pad00[0x44];
    /* 0x44 */ Corners *corners;
    /* 0x48 */ u8 pad48[0x2E];
    /* 0x76 */ u8 paused;
} RaceScene;

typedef struct {
    /* 0x00 */ Player *rider;
    /* 0x04 */ void *sheet;
    /* 0x08 */ Billboard pictures[2];
    /* 0x48 */ Vec3i offsets[2];
    /* 0x60 */ s16 age;
    /* 0x62 */ s16 palette;
} BoardLights;

typedef struct {
    /* 0x00 */ Player *rider;
    /* 0x04 */ void *sheet;
    /* 0x08 */ Billboard picture;
} BackLight;

typedef struct {
    /* 0x00 */ Billboard pictures[6];
    /* 0xC0 */ void *sheet;
    /* 0xC4 */ Player *rider;
    /* 0xC8 */ Vec3i offset;
    /* 0xD4 */ s8 frame;
    /* 0xD5 */ s8 age;
    /* 0xD6 */ u8 is_ground; /* 0: a ring of light, 1: a ring of what he came down on */
} Ring;

#define NOTHING 0xFF

extern u8 ground_spray_pictures[];    /* the first picture of what each kind of ground throws up */
extern Vec3i board_ends_backwards[2]; /* the board's ends, riding backwards */
extern Vec3i board_ends[2]; /* the board's ends */
extern Vec3i back_light_place;    /* the place on the rider's back */
extern Corners back_light_corners;
extern Corners rider_ring_corners;
extern Vec3i ring_growth;    /* how the ring of light starts, and how it grows */
extern Vec3i ground_ring_start;    /* how the other starts */

void *EffectPicturesLoad(void);
void WorldPictureShow();
void FadedPictureShow();
void SmallFadedPictureShow();
void WorldPictureSetFrame();
void *TaskStart(void (*update)(), u8 kind, u8 id, u8 priority);
void TaskRunStep();
void TaskSetEnd();
void TaskEnd(void);

void WorldPictureSetFrameColours();
void TurnY(Xform *to, u16 turn);
void PointThroughXform(Vec3i *from, Xform *by, Vec3i *to);
void PointTurn(Vec3i *from, Xform *by, Vec3i *to);
void TurnJoin(Xform *first, Xform *second, Xform *to);

void BoardLightsRun(BoardLights *lights);
void BoardLightsEnd(BoardLights *lights);
void BackLightRun(BackLight *light);
void BackLightEnd(BackLight *light);
void RiderRingSetUp(Ring *ring);
void RiderRingRun(Ring *ring);
void RiderRingEnd(Ring *ring);

/*
 * @routine 80051348 BoardLightsInit
 * WHAT IT DOES: Starts the lights at the two ends of a rider's board.
 * HOW: Keeps both places as offsets from the rider, so the lights go with him but do not turn. The number of tricks marked on the rider picks the palette.
 * Entry: the lights, their rider already set. Exit: nothing.
 */
void BoardLightsInit(BoardLights *lights) {
    RaceScene *race;
    s32 i;

    race = SceneMemory();
    lights->sheet = EffectPicturesLoad();
    lights->pictures[0].corners = &race->corners[79];
    lights->pictures[0].alpha = 0xFF;
    lights->pictures[1].corners = lights->pictures[0].corners;
    lights->pictures[1].alpha = (s16)lights->pictures[0].alpha;
    if (!(!(2 & lights->rider->rider_flags))) {
        i = 0;
        do {
            PointThroughXform(&board_ends_backwards[i], (Xform *)((u8 *)lights->rider + 0x3F8), &lights->offsets[i]);
            lights->offsets[i].x -= lights->rider->place_x;
            lights->offsets[i].y -= lights->rider->place_y;
            lights->offsets[i].z -= lights->rider->place_z;
            i++;
        } while (i < 2);
    } else {
        for (i = 0; i < 2; i++) {
            PointThroughXform(&board_ends[i], (Xform *)((u8 *)lights->rider + 0x3F8), &lights->offsets[i]);
            lights->offsets[i].x -= lights->rider->place_x;
            lights->offsets[i].y -= lights->rider->place_y;
            lights->offsets[i].z -= lights->rider->place_z;
        }
    }
    lights->age = 0;
    lights->palette = -1;
    i = 0;
    do {
        if (((s16)lights->rider->jump_spins >> i) & 1) {
            lights->palette++;
        }
        i++;
    } while (i < 8);
    lights->palette += 21;
    TaskSetEnd(BoardLightsEnd);
    TaskRunStep(BoardLightsRun);
}

/*
 * @routine 8005152C BoardLightsRun
 * WHAT IT DOES: Draws the lights at the ends of a rider's board.
 * HOW: Eight pictures, one a frame, that are seen less and less; both lights show the same one.
 * Entry: the lights. Exit: nothing.
 */
void BoardLightsRun(BoardLights *lights) {
    RaceScene *race;
    s32 i;

    race = SceneMemory();
    WorldPictureSetFrameColours(&lights->pictures[0], lights->sheet, lights->age + 0x61, lights->palette);
    lights->pictures[1].picture = lights->pictures[0].picture;
    lights->pictures[1].palette = lights->pictures[0].palette;
    lights->pictures[1].width = lights->pictures[0].width;
    lights->pictures[1].height = lights->pictures[0].height;
    lights->pictures[0].pos.x = lights->offsets[0].x + lights->rider->place_x;
    lights->pictures[0].pos.y = lights->offsets[0].y + lights->rider->place_y;
    lights->pictures[0].pos.z = lights->offsets[0].z + lights->rider->place_z;
    lights->pictures[1].pos.x = lights->offsets[1].x + lights->rider->place_x;
    lights->pictures[1].pos.y = lights->offsets[1].y + lights->rider->place_y;
    lights->pictures[1].pos.z = lights->offsets[1].z + lights->rider->place_z;
    for (i = 0; i < 4; i++) {
        SmallFadedPictureShow(i, &lights->pictures[0]);
        SmallFadedPictureShow(i, &lights->pictures[1]);
    }
    if (race->paused == 0) {
        lights->pictures[0].alpha -= 0x14;
        lights->pictures[1].alpha -= 0x14;
        lights->age++;
        if (lights->age == 8) {
            TaskEnd();
        }
    }
}

/*
 * @routine 80051688 BoardLightsEnd
 * WHAT IT DOES: Ends the lights at the ends of a rider's board.
 * HOW: Gives their sheet back.
 * Entry: the lights. Exit: nothing.
 */
void BoardLightsEnd(BoardLights *lights) {
    lights->sheet = BlockFree(lights->sheet);
}

/*
 * @routine 800516B4 BoardLightsMake
 * WHAT IT DOES: Shows lights at the ends of a rider's board.
 * HOW: Makes their task.
 * Entry: the rider. Exit: nothing.
 */
void BoardLightsMake(Player *rider) {
    BoardLights *lights;

    lights = TaskStart(BoardLightsInit, 2, 0, 0xDD);
    if (lights != NULL) {
        lights->rider = rider;
    }
}

/*
 * @routine 800516F4 BackLightInit
 * WHAT IT DOES: Starts the light on a rider's back.
 * HOW: Has a size of its own, not one of the race's.
 * Entry: the light, its rider already set. Exit: nothing.
 */
void BackLightInit(BackLight *light) {
    SceneMemory();
    light->sheet = EffectPicturesLoad();
    light->picture.corners = &back_light_corners;
    light->picture.alpha = 0xFF;
    WorldPictureSetFrame(&light->picture, light->sheet, 0x6A);
    TaskSetEnd(BackLightEnd);
    TaskRunStep(BackLightRun);
}

/*
 * @routine 80051760 BackLightRun
 * WHAT IT DOES: Draws the light on a rider's back.
 * HOW: Finds the place on the turned part each frame; it is seen less and less and ends when a quarter is left.
 * Entry: the light. Exit: nothing.
 */
void BackLightRun(BackLight *light) {
    RaceScene *race;
    s32 i;

    race = SceneMemory();
    PointThroughXform(&back_light_place, (Xform *)((u8 *)light->rider + 0x164), &light->picture.pos);
    for (i = 0; i < 4; i++) {
        SmallFadedPictureShow(i, &light->picture);
    }
    if (race->paused == 0) {
        light->picture.alpha -= 0x10;
        if (light->picture.alpha < 0x40) {
            TaskEnd();
        }
    }
}

/*
 * @routine 80051800 BackLightEnd
 * WHAT IT DOES: Ends the light on a rider's back.
 * HOW: Gives its sheet back.
 * Entry: the light. Exit: nothing.
 */
void BackLightEnd(BackLight *light) {
    light->sheet = BlockFree(light->sheet);
}

/*
 * @routine 8005182C BackLightMake
 * WHAT IT DOES: Shows a light on a rider's back.
 * HOW: Makes its task.
 * Entry: the rider. Exit: nothing.
 */
void BackLightMake(Player *rider) {
    BackLight *light;

    light = TaskStart(BackLightInit, 2, 0, 0xDD);
    if (light != NULL) {
        light->rider = rider;
    }
}

/*
 * @routine 8005186C RiderRingInit
 * WHAT IT DOES: Starts the ring round a rider.
 * HOW: Loads the sheet.
 * Entry: the ring, its rider, picture and kind already set. Exit: nothing.
 */
void RiderRingInit(Ring *ring) {
    ring->sheet = EffectPicturesLoad();
    TaskSetEnd(RiderRingEnd);
    TaskRunStep(RiderRingSetUp);
}

/*
 * @routine 800518AC RiderRingSetUp
 * WHAT IT DOES: Sets the ring up a frame after it was made.
 * HOW: Six pictures of one size. The two kinds start at different distances and are seen more or less.
 * Entry: the ring. Exit: nothing.
 */
void RiderRingSetUp(Ring *ring) {
    s32 i;

    for (i = 0; i < 6; i++) {
        WorldPictureSetFrame(&ring->pictures[i], ring->sheet, ring->frame);
        ring->pictures[i].corners = &rider_ring_corners;
        if (ring->is_ground == 0) {
            ring->offset = ring_growth;
            ring->pictures[i].alpha = 0x90;
        } else {
            ring->offset = ground_ring_start;
            ring->pictures[i].alpha = 0xF0;
        }
    }
    ring->age = 0;
    TaskRunStep(RiderRingRun);
}

/*
 * @routine 80051978 RiderRingRun
 * WHAT IT DOES: Makes the ring round a rider wider and draws it.
 * HOW: Turns the offset by a sixth of a turn for each picture, and by how the rider lies. The picture changes every four frames; the ring ends after ten.
 * Entry: the ring. Exit: nothing.
 */
void RiderRingRun(Ring *ring) {
    Vec3i turned;
    Xform turn;
    Xform both;
    RaceScene *race;
    s32 i;
    s32 j;

    race = SceneMemory();
    if (race->paused == 0) {
        ring->offset.x += ring_growth.x;
        ring->offset.y += ring_growth.y;
        ring->offset.z += ring_growth.z;
        for (i = 0; i < 6; i++) {
            TurnY(&turn, i * 0x555);
            TurnJoin(&turn, (Xform *)((u8 *)ring->rider + 0x9F0), &both);
            PointTurn(&ring->offset, &both, &turned);
            ring->pictures[i].pos.x = turned.x + ring->rider->place_x;
            ring->pictures[i].pos.y = turned.y + ring->rider->place_y + 0x80000;
            ring->pictures[i].pos.z = turned.z + ring->rider->place_z;
            if (ring->is_ground == 0) {
                ring->pictures[i].alpha -= 9;
            } else {
                ring->pictures[i].alpha -= 0x15;
            }
        }
        if (!(ring->age & 1)) {
            WorldPictureSetFrame(&ring->pictures[0], ring->sheet, ring->frame + (ring->age >> 2));
            for (i = 1; i < 6; i++) {
                ring->pictures[i].picture = ring->pictures[0].picture;
                ring->pictures[i].palette = ring->pictures[0].palette;
                ring->pictures[i].width = ring->pictures[0].width;
                ring->pictures[i].height = ring->pictures[0].height;
            }
        }
        ring->age++;
        if (ring->age == 10) {
            TaskEnd();
        }
    }
    for (i = 0; i < 4; i++) {
        for (j = 0; j < 6; j++) {
            FadedPictureShow(i, &ring->pictures[j]);
        }
    }
}

/*
 * @routine 80051B8C RiderRingEnd
 * WHAT IT DOES: Ends the ring round a rider.
 * HOW: Gives its sheet back.
 * Entry: the ring. Exit: nothing.
 */
void RiderRingEnd(Ring *ring) {
    ring->sheet = BlockFree(ring->sheet);
}

/*
 * @routine 80051BB8 RiderRingMakeLight
 * WHAT IT DOES: Shows a faint ring that goes up round a rider.
 * HOW: Makes its task.
 * Entry: the rider. Exit: nothing.
 */
void RiderRingMakeLight(Player *rider) {
    Ring *ring;

    ring = TaskStart(RiderRingInit, 2, 0, 0xE7);
    if (ring != NULL) {
        ring->rider = rider;
        ring->frame = 0x12;
        ring->is_ground = 0;
    }
}

/*
 * @routine 80051C08 RiderRingMakeGround
 * WHAT IT DOES: Shows a ring of what a rider hits with his board.
 * HOW: The kind of ground picks the picture; ground that throws nothing up gives snow.
 * Entry: the rider, the kind of ground. Exit: nothing.
 */
void RiderRingMakeGround(Player *rider, s32 ground) {
    Ring *ring;
    s32 frame;

    frame = ground_spray_pictures[ground];
    if (frame == NOTHING) {
        frame = 13;
    }
    ring = TaskStart(RiderRingInit, 2, 0, 0xE7);
    if (ring != NULL) {
        ring->rider = rider;
        ring->frame = frame;
        ring->is_ground = 1;
    }
}
