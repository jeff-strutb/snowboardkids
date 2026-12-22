/* Moving pictures of course 9: one that flies past every few seconds
 * and five that rise and fall in the riders' way. */
#include "course_things.h"

typedef struct PassingSprite {
    /* 0x00 */ const SpriteSheet *pictures;
    /* 0x04 */ WorldPicture sprite;
    /* 0x24 */ s32 rise;    /* how much higher than its line it flies */
    /* 0x28 */ s16 frames;  /* how many steps it still flies */
    Vec3i step;             /* its way in this step */
} PassingSprite;
TASK_FITS(PassingSprite);

typedef struct PassingMaker {
    s16 wait;
} PassingMaker;
TASK_FITS(PassingMaker);

typedef struct BobbingSprite {
    /* 0x00 */ const SpriteSheet *pictures;
    /* 0x04 */ WorldPicture sprite;
    /* 0x24 */ s16 which;
    /* 0x26 */ s16 angle;
} BobbingSprite;
TASK_FITS(BobbingSprite);

extern Vtx passing_sprite_corners[];
extern Vec3i passing_sprite_from;     /* where the passing one starts */
extern Vec3i passing_sprite_to;     /* and where it goes */
extern Vtx drifting_corners_first[];
extern Vtx drifting_corners_second[];
extern Vec3i bobbing_sprite_places[];   /* the places of the five */
extern s16 bobbing_sprite_pictures[];     /* their pictures */
extern s16 bobbing_sprite_heights[];     /* how far they rise and fall */
extern u16 bobbing_sprite_speeds[];     /* and how fast */

/*
 * @routine 8B0BBC64 PassingSpriteStart
 * WHAT IT DOES: Starts a picture that flies past.
 * HOW: Its line has fixed ends; it starts higher by what its maker chose. The flight takes 180 steps.
 * Entry: the task, its rise filled in. Exit: nothing.
 */
void PassingSpriteStart(PassingSprite *o) {
    o->pictures = CourseLoadSecondFile(9);
    o->sprite.corners = passing_sprite_corners;
    o->sprite.alpha = 0xFF;
    o->sprite.at = passing_sprite_from;
    o->sprite.at.y += o->rise;
    o->frames = 180;
    TaskSetEnd(PassingSpriteEnd);
    TaskRunStep(PassingSpriteFly);
}

/*
 * @routine 8B0BBCE8 PassingSpriteEnd
 * WHAT IT DOES: Gives back the pictures of the one that flies past.
 * HOW: Frees them.
 * Entry: the task. Exit: nothing.
 */
void PassingSpriteEnd(PassingSprite *o) {
    o->pictures = BlockFree(o->pictures);
}

/*
 * @routine 8B0BBD14 PassingSpriteFly
 * WHAT IT DOES: Flies the picture along its line and draws it.
 * HOW: Each step it goes what is left divided by the steps left. The rise is added to where it is,
 *   not to the end, so a higher one comes down lower than the line's end.
 * Entry: the task. Exit: nothing.
 */
void PassingSpriteFly(PassingSprite *o) {
    Race *race;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        if (TickWhole()) {
            o->frames--;
            if (o->frames == 0) {
                TaskEnd();
                return;
            }
            o->step.x = (passing_sprite_to.x - o->sprite.at.x) / o->frames;
            o->step.y = (passing_sprite_to.y - (o->sprite.at.y + o->rise)) / o->frames;
            o->step.z = (passing_sprite_to.z - o->sprite.at.z) / o->frames;
        }
        PlaceMove(&o->sprite.at, &o->step);
    }
    WorldPictureSetFrame(&o->sprite, o->pictures, 5);
    for (i = 0; i < VIEWS; i++) {
        WorldPictureShow(i, &o->sprite);
    }
}

/*
 * @routine 8B0BBE84 PassingSpriteMakerStart
 * WHAT IT DOES: Starts the task that sends the pictures past.
 * HOW: The first comes after 180 steps.
 * Entry: the task. Exit: nothing.
 */
void PassingSpriteMakerStart(PassingMaker *o) {
    o->wait = 180;
    TaskSetStep(PassingSpriteMakerRun);
}

/*
 * @routine 8B0BBEAC PassingSpriteMakerRun
 * WHAT IT DOES: Sends a picture past every 180 to 211 steps.
 * HOW: Chance chooses its height and the next wait.
 * Entry: the task. Exit: nothing.
 */
void PassingSpriteMakerRun(PassingMaker *o) {
    Race *race;
    PassingSprite *sprite;

    race = SceneMemory();
    if (race->paused == 0 && TickLast()) {
        o->wait--;
        if (o->wait == 0) {
            sprite = TaskStart(PassingSpriteStart, 0, 0, 0xC8);
            if (sprite != NULL) {
                sprite->rise = RandomNext() * 0xA000;
            }
            o->wait = (RandomNext() & 0x1F) + 180;
        }
    }
}

/*
 * @routine 8B0BBF4C BobbingSpriteStart
 * WHAT IT DOES: Starts one of the five pictures that rise and fall.
 * HOW: Picture 7 has corners of its own.
 * Entry: the task, which one filled in. Exit: nothing.
 */
void BobbingSpriteStart(BobbingSprite *o) {
    o->pictures = CourseLoadSecondFile(9);
    o->sprite.corners = drifting_corners_first;
    if (bobbing_sprite_pictures[o->which] == 7) {
        o->sprite.corners = drifting_corners_second;
    }
    TaskSetEnd(BobbingSpriteEnd);
    TaskSetStep(BobbingSpriteRun);
}

/*
 * @routine 8B0BBFC8 BobbingSpriteRun
 * WHAT IT DOES: Moves one of the five up and down, keeps riders out of it and draws it.
 * HOW: Place, picture, speed and height of the movement come from tables; two of them do not move.
 * Entry: the task. Exit: nothing.
 */
void BobbingSpriteRun(BobbingSprite *o) {
    Race *race;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        o->angle += TickPart((s16)bobbing_sprite_speeds[o->which]);
    }
    o->sprite.at = bobbing_sprite_places[o->which];
    o->sprite.at.y += Sine(o->angle) * bobbing_sprite_heights[o->which];
    WorldPictureSetFrame(&o->sprite, o->pictures, bobbing_sprite_pictures[o->which]);
    TouchHitByPost(&o->sprite.at, 0x140000, 0x300000);
    for (i = 0; i < VIEWS; i++) {
        WorldPictureShow(i, &o->sprite);
    }
}

/*
 * @routine 8B0BC0D0 BobbingSpriteEnd
 * WHAT IT DOES: Gives back the pictures of one of the five.
 * HOW: Frees them.
 * Entry: the task. Exit: nothing.
 */
void BobbingSpriteEnd(BobbingSprite *o) {
    o->pictures = BlockFree(o->pictures);
}

/*
 * @routine 8B0BC0FC BobbingSpritesMake
 * WHAT IT DOES: Makes one of the five pictures that rise and fall.
 * HOW: Makes the task and tells it its number.
 * Entry: which one, 0 to 4. Exit: nothing.
 */
void BobbingSpritesMake(s32 which) {
    BobbingSprite *sprite;

    sprite = TaskStart(BobbingSpriteStart, 0, 0, 0xC8);
    if (sprite != NULL) {
        sprite->which = which;
    }
}
