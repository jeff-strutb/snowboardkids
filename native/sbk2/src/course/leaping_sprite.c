/* A small moving picture with a place of its own on seven of the courses. On
 * the first course it leaps away when a rider comes near. */
#include "course_things.h"

typedef struct LeapingSprite {
    /* 0x00 */ const SpriteSheet *pictures;
    /* 0x04 */ WorldPicture sprite;
    /* 0x24 */ u16 clock;
    /* 0x28 */ s32 rise;     /* its speed upward */
} LeapingSprite;
TASK_FITS(LeapingSprite);

/* its places among the race's spots, by course */
enum {
    SPOT_COURSE_0 = 3, SPOT_COURSE_1 = 41, SPOT_COURSE_2 = 42, SPOT_COURSE_5 = 43, SPOT_COURSE_6 = 38,
    SPOT_COURSE_8 = 47, SPOT_COURSE_9 = 48
};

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
        o->sprite.at = race->spots[SPOT_COURSE_0];
        TaskSetStep(LeapingSpriteWait);
        break;
    case 6:
        o->sprite.at = race->spots[SPOT_COURSE_6];
        TaskSetStep(LeapingSpriteDraw);
        break;
    case 1:
        o->sprite.at = race->spots[SPOT_COURSE_1];
        TaskSetStep(LeapingSpriteDraw);
        break;
    case 2:
        o->sprite.at = race->spots[SPOT_COURSE_2];
        TaskSetStep(LeapingSpriteDraw);
        break;
    case 5:
        o->sprite.at = race->spots[SPOT_COURSE_5];
        TaskSetStep(LeapingSpriteDraw);
        break;
    case 8:
        o->sprite.at = race->spots[SPOT_COURSE_8];
        TaskSetStep(LeapingSpriteDraw);
        break;
    case 9:
        o->sprite.at = race->spots[SPOT_COURSE_9];
        TaskSetStep(LeapingSpriteDraw);
        break;
    }
}

/*
 * @routine 800463F4 LeapingSpriteDraw
 * WHAT IT DOES: Moves the sprite in its place and draws it.
 * HOW: Two pictures take turns, about 8 steps each. The picture is set again in every step but the first of the
 *   eight, so each comes one step late.
 * Entry: the task. Exit: nothing.
 */
void LeapingSpriteDraw(LeapingSprite *o) {
    s32 i;

    if (TickWhole()) {
        o->clock = (o->clock + 1) & 0xF;
        if ((o->clock & 7) != 0) {
            WorldPictureSetFrame(&o->sprite, o->pictures, o->clock >> 3);
        }
    }
    for (i = 0; i < VIEWS; i++) {
        WorldPictureShow(i, &o->sprite);
    }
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
    if (!TickLast()) {      /* a leap begins with a whole step */
        return;
    }
    for (i = 0; i < race->human_count; i++) {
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
    if (TickWhole()) {
        o->rise -= 0x18000;
    }
    o->sprite.at.x += TickPart(0x27D76);
    o->sprite.at.z += TickPart(0x44DDE);
    o->sprite.at.y += TickPart(o->rise);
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
