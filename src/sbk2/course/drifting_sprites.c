/* Moving pictures of course 9: one that flies past every few seconds
 * and five that rise and fall in the riders' way. */
#include "sbk2.h"

/* a flat picture turned to the view, as the drawing routines take it */
typedef struct Sprite {
    /* 0x00 */ Vtx *corners;
    /* 0x04 */ Vec3i at;
    /* 0x10 */ void *image;
    /* 0x14 */ void *palette;
    /* 0x18 */ u8 size[2];
    /* 0x1A */ u8 alpha;
    /* 0x1B */ u8 pad1B[5];
} Sprite; /* 0x20 */

typedef struct Race {
    /* 0x00 */ u8 pad00[0x76];
    /* 0x76 */ u8 paused;
} Race;

typedef struct PassingSprite {
    /* 0x00 */ void *pictures;
    /* 0x04 */ Sprite sprite;
    /* 0x24 */ s32 rise;    /* how much higher than its line it flies */
    /* 0x28 */ s16 frames;  /* how long it still flies */
} PassingSprite;

typedef struct PassingMaker {
    s16 wait;
} PassingMaker;

typedef struct BobbingSprite {
    /* 0x00 */ void *pictures;
    /* 0x04 */ Sprite sprite;
    /* 0x24 */ s16 which;
    /* 0x26 */ s16 angle;
} BobbingSprite;

extern Vtx passing_sprite_corners[];
extern Vec3i passing_sprite_from;     /* where the passing one starts */
extern Vec3i passing_sprite_to;     /* and where it goes */
extern Vtx drifting_corners_first[];
extern Vtx drifting_corners_second[];
extern Vec3i bobbing_sprite_places[];   /* the places of the five */
extern s16 bobbing_sprite_pictures[];     /* their pictures */
extern s16 bobbing_sprite_heights[];     /* how far they rise and fall */
extern u16 bobbing_sprite_speeds[];     /* and how fast */

void *TaskStart();
void TaskSetStep();
void TaskRunStep();
void TaskSetEnd();
void TaskEnd(void);
void *CourseLoadSecondFile(s32 course);
void TouchHitByPost(Vec3i *at, s32 radius, s32 height);
void WorldPictureSetFrame();
void WorldPictureShow();
u8 RandomNext(void);
s32 Sine(s32 angle);
void PassingSpriteEnd(PassingSprite *o);
void PassingSpriteFly(PassingSprite *o);
void PassingSpriteMakerRun(PassingMaker *o);
void BobbingSpriteRun(BobbingSprite *o);
void BobbingSpriteEnd(BobbingSprite *o);

/*
 * @routine 8B0BBC64 PassingSpriteStart
 * WHAT IT DOES: Starts a picture that flies past.
 * HOW: Its line has fixed ends; it starts higher by what its maker chose. The flight takes 180 frames.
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
 * HOW: Each frame it goes what is left divided by the frames left. The rise is added to where it is,
 *   not to the end, so a higher one comes down lower than the line's end.
 * Entry: the task. Exit: nothing.
 */
void PassingSpriteFly(PassingSprite *o) {
    Race *race;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        o->frames--;
        if (o->frames == 0) {
            TaskEnd();
            return;
        }
        o->sprite.at.x += (passing_sprite_to.x - o->sprite.at.x) / o->frames;
        o->sprite.at.y += (passing_sprite_to.y - (o->sprite.at.y + o->rise)) / o->frames;
        o->sprite.at.z += (passing_sprite_to.z - o->sprite.at.z) / o->frames;
    }
    WorldPictureSetFrame(&o->sprite, o->pictures, 5);
    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, &o->sprite);
    }
}

/*
 * @routine 8B0BBE84 PassingSpriteMakerStart
 * WHAT IT DOES: Starts the task that sends the pictures past.
 * HOW: The first comes after 180 frames.
 * Entry: the task. Exit: nothing.
 */
void PassingSpriteMakerStart(PassingMaker *o) {
    o->wait = 180;
    TaskSetStep(PassingSpriteMakerRun);
}

/*
 * @routine 8B0BBEAC PassingSpriteMakerRun
 * WHAT IT DOES: Sends a picture past every 180 to 211 frames.
 * HOW: Chance chooses its height and the next wait.
 * Entry: the task. Exit: nothing.
 */
void PassingSpriteMakerRun(PassingMaker *o) {
    Race *race;
    PassingSprite *sprite;

    race = SceneMemory();
    if (race->paused == 0) {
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
        o->angle += bobbing_sprite_speeds[o->which];
    }
    o->sprite.at = bobbing_sprite_places[o->which];
    o->sprite.at.y += Sine(o->angle) * bobbing_sprite_heights[o->which];
    WorldPictureSetFrame(&o->sprite, o->pictures, bobbing_sprite_pictures[o->which]);
    TouchHitByPost(&o->sprite.at, 0x140000, 0x300000);
    for (i = 0; i < 4; i++) {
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
