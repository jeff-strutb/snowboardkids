/* A small moving picture with a place of its own on seven of the courses. On
 * the first course it leaps away when a rider comes near. */
#include "sbk2.h"

/* a flat picture turned to the view, as the drawing routines take it */
typedef struct Sprite {
    /* 0x00 */ Vtx *corners;
    /* 0x04 */ Vec3i at;
    /* 0x10 */ void *image;
    /* 0x14 */ void *palette;
    /* 0x18 */ u8 size[8];
} Sprite; /* 0x20 */

typedef struct Race {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *riders;
    /* 0x14 */ u8 pad14[0x30];
    /* 0x44 */ Vtx *corners;       /* the corners of all flat pictures, four each */
    /* 0x48 */ Vec3i *spots;       /* places that belong to the courses */
    /* 0x4C */ u8 pad4C[0x10];
    /* 0x5C */ u8 course;
    /* 0x5D */ u8 pad5D[0x2];
    /* 0x5F */ u8 rider_count;
} Race;

typedef struct LeapingSprite {
    /* 0x00 */ void *pictures;
    /* 0x04 */ Sprite sprite;
    /* 0x24 */ u16 clock;
    /* 0x28 */ s32 rise;     /* its speed upward */
} LeapingSprite;

void TaskSetStep();
void TaskSetEnd();
void TaskEnd(void);
void *CourseThingsLoadLargeFile(void);
void WorldPictureSetFrame();
void WorldPictureShow();
void LeapingSpritePlace(LeapingSprite *o);
void LeapingSpriteDraw(LeapingSprite *o);
void LeapingSpriteWait(LeapingSprite *o);
void LeapingSpriteLeap(LeapingSprite *o);
void LeapingSpriteFree(LeapingSprite *o);

/*
 * @routine 80046298 LeapingSpriteLoad
 * WHAT IT DOES: Loads the pictures of the leaping sprite.
 * HOW: They come from the common picture file.
 * Entry: the task. Exit: nothing.
 */
void LeapingSpriteLoad(LeapingSprite *o) {
    o->pictures = CourseThingsLoadLargeFile();
    TaskSetEnd(LeapingSpriteFree);
    TaskSetStep(LeapingSpritePlace);
}

/*
 * @routine 800462D8 LeapingSpritePlace
 * WHAT IT DOES: Puts the sprite in its place on this course.
 * HOW: The place comes from the table of course spots. Courses without one never get past this routine.
 * Entry: the task. Exit: nothing.
 */
void LeapingSpritePlace(LeapingSprite *o) {
    Race *race;

    race = SceneMemory();
    WorldPictureSetFrame(&o->sprite, o->pictures, 0);
    o->sprite.corners = &race->corners[4];
    switch (race->course) {
    case 0:
        o->sprite.at = race->spots[3];
        TaskSetStep(LeapingSpriteWait);
        break;
    case 6:
        o->sprite.at = race->spots[38];
        TaskSetStep(LeapingSpriteDraw);
        break;
    case 1:
        o->sprite.at = race->spots[41];
        TaskSetStep(LeapingSpriteDraw);
        break;
    case 2:
        o->sprite.at = race->spots[42];
        TaskSetStep(LeapingSpriteDraw);
        break;
    case 5:
        o->sprite.at = race->spots[43];
        TaskSetStep(LeapingSpriteDraw);
        break;
    case 8:
        o->sprite.at = race->spots[47];
        TaskSetStep(LeapingSpriteDraw);
        break;
    case 9:
        o->sprite.at = race->spots[48];
        TaskSetStep(LeapingSpriteDraw);
        break;
    }
}

/*
 * @routine 800463F4 LeapingSpriteDraw
 * WHAT IT DOES: Moves the sprite in its place and draws it.
 * HOW: Two pictures take turns, about 8 frames each. The picture is set again in every frame but the first of the
 *   eight, so each comes one frame late.
 * Entry: the task. Exit: nothing.
 */
void LeapingSpriteDraw(LeapingSprite *o) {
    s32 i;

    o->clock = (o->clock + 1) & 0xF;
    if ((o->clock & 7) != 0) {
        WorldPictureSetFrame(&o->sprite, o->pictures, (s16)o->clock >> 3);
    }
    i = 0;
    do {
        WorldPictureShow(i, &o->sprite);
        i++;
    } while (3 >= i);
}

/*
 * @routine 80046464 LeapingSpriteWait
 * WHAT IT DOES: Waits for a rider to come near on the first course.
 * HOW: Near means a rider on one of the pieces of ground 6 to 10.
 * Entry: the task. Exit: nothing.
 */
void LeapingSpriteWait(LeapingSprite *o) {
    Race *race;
    s32 i;

    race = SceneMemory();
    LeapingSpriteDraw(o);
    for (i = 0; i < race->rider_count; i++) {
        if (race->riders[i].ground_cell >= 6 && race->riders[i].ground_cell <= 10) {
            o->rise = 0xC0000;
            TaskSetStep(LeapingSpriteLeap);
            break;
        }
    }
}

/*
 * @routine 800464F4 LeapingSpriteLeap
 * WHAT IT DOES: The sprite leaps away.
 * HOW: Moves at an even speed and falls back in a curve; it is gone below a fixed height.
 * Entry: the task. Exit: nothing.
 */
void LeapingSpriteLeap(LeapingSprite *o) {
    o->sprite.at.x += 0x27D76;
    o->sprite.at.z += 0x44DDE;
    o->rise -= 0x18000;
    o->sprite.at.y += o->rise;
    if (o->sprite.at.y <= 0x2C150614) {
        TaskEnd();
    }
    LeapingSpriteDraw(o);
}

/*
 * @routine 8004657C LeapingSpriteFree
 * WHAT IT DOES: Gives back the sprite's pictures.
 * HOW: Frees the file.
 * Entry: the task. Exit: nothing.
 */
void LeapingSpriteFree(LeapingSprite *o) {
    o->pictures = BlockFree(o->pictures);
}
