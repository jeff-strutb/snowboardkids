/* The small pictures that shots and riders leave in the air: a shot's trail,
 * what a board throws up, the stars round a rider, the puff where a shot ends,
 * and the flash over an item box. */
#include "sbk2.h"

typedef struct TrailPuff {
    /* 0x00 */ const SpriteSheet *sheet;
    /* 0x04 */ WorldPicture picture;
    /* 0x24 */ Vec3i speed;
    /* 0x30 */ s32 frame;
    /* 0x34 */ s32 age;
} TrailPuff;

typedef struct Spray {
    /* 0x00 */ const SpriteSheet *sheet;
    /* 0x04 */ WorldPicture pictures[2];
    /* 0x44 */ Vec3i speed;
    /* 0x50 */ s16 age;
    /* 0x52 */ s16 side;
    /* 0x54 */ s16 frame;
} Spray;

typedef struct RiderPuff {
    /* 0x00 */ const SpriteSheet *sheet;
    /* 0x04 */ WorldPicture picture;
    /* 0x24 */ s16 frame;
    /* 0x26 */ s16 age;
    /* 0x28 */ Vec3i speed;
    /* 0x34 */ Player *rider;
    /* 0x38 */ s16 from; /* not negative: at the rider's middle, negative: at his feet */
} RiderPuff;

typedef struct EndPuff {
    /* 0x00 */ const SpriteSheet *sheet;
    /* 0x04 */ WorldPicture picture;
    /* 0x24 */ s32 frame;
    /* 0x28 */ s32 age;
} EndPuff;

typedef struct BoxFlash {
    /* 0x00 */ Sprite sprite;
    /* 0x10 */ s32 age;
    /* 0x14 */ u16 layer;
    /* 0x16 */ s16 is_small;
} BoxFlash;

TASK_FITS(TrailPuff);
TASK_FITS(Spray);
TASK_FITS(RiderPuff);
TASK_FITS(EndPuff);
TASK_FITS(BoxFlash);

#define NOTHING 0xFF
#define CORNERS(race, size) (&(race)->corners[(size) * 4]) /* the four corners of a size */

extern u16 frame_counter;   /* the steps, as the race counts them */
extern u8 ground_spray_pictures[];  /* the first picture of what each kind of ground throws up */

/* Moves a picture by this tick's part of a speed. */
static void PictureMove(WorldPicture *picture, const Vec3i *speed) {
    picture->at.x += TickPart(speed->x);
    picture->at.y += TickPart(speed->y);
    picture->at.z += TickPart(speed->z);
}

/*
 * @routine 80050460 ShotTrailInit
 * WHAT IT DOES: Starts one puff of a shot's trail.
 * HOW: Loads the sheet.
 * Entry: the puff, its place, speed and picture already set. Exit: nothing.
 */
void ShotTrailInit(TrailPuff *puff) {
    puff->sheet = EffectPicturesLoad();
    TaskSetEnd(ShotTrailEnd);
    TaskRunStep(ShotTrailSetUp);
}

/*
 * @routine 800504A0 ShotTrailSetUp
 * WHAT IT DOES: Sets a trail's puff up when its sheet is there.
 * HOW: Finds its picture and takes the first size.
 * Entry: the puff. Exit: nothing.
 */
void ShotTrailSetUp(TrailPuff *puff) {
    Race *race;

    race = SceneMemory();
    WorldPictureSetFrame(&puff->picture, puff->sheet, puff->frame);
    puff->picture.alpha = 0xE0;
    puff->picture.corners = CORNERS(race, 63);
    puff->age = 0;
    TaskRunStep(ShotTrailRun);
}

/*
 * @routine 80050504 ShotTrailRun
 * WHAT IT DOES: Moves and draws a trail's puff.
 * HOW: Each step it takes the next size, moves on and is seen less. In its fourth step it ends without being drawn.
 * Entry: the puff. Exit: nothing.
 */
void ShotTrailRun(TrailPuff *puff) {
    Race *race;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        if (TickWhole()) {
            puff->picture.corners = CORNERS(race, puff->age + 63);
            puff->age++;
            if (puff->age == 4) {
                TaskEnd();
                return;
            }
        }
        puff->picture.alpha -= TickPart(0x30);
        PictureMove(&puff->picture, &puff->speed);
    }
    for (i = 0; i < 4; i++) {
        FadedPictureShow(i, &puff->picture);
    }
}

/*
 * @routine 800505D8 ShotTrailEnd
 * WHAT IT DOES: Ends a trail's puff.
 * HOW: Gives its sheet back.
 * Entry: the puff. Exit: nothing.
 */
void ShotTrailEnd(TrailPuff *puff) {
    puff->sheet = BlockFree(puff->sheet);
}

/*
 * @routine 80050604 ShotTrailMake
 * WHAT IT DOES: Leaves a puff of a shot's trail in the air.
 * HOW: Makes its task; the puff goes half as fast as the shot.
 * Entry: the place, the shot's speed, the picture. Exit: nothing.
 */
void ShotTrailMake(const Vec3i *pos, const Vec3i *speed, s32 frame) {
    TrailPuff *puff;

    puff = TaskStart(ShotTrailInit, 2, 0, 0xDC);
    if (puff != NULL) {
        puff->picture.at = *pos;
        puff->frame = frame;
        puff->speed.x = speed->x / 2;
        puff->speed.y = speed->y / 2;
        puff->speed.z = speed->z / 2;
    }
}

/*
 * @routine 800506B4 BoardSprayInit
 * WHAT IT DOES: Starts what a board throws up at its two ends.
 * HOW: The side picks the size; how much of it is seen is drawn by lots.
 * Entry: the spray, its places, speed, side and picture already set. Exit: nothing.
 */
void BoardSprayInit(Spray *spray) {
    Race *race;

    race = SceneMemory();
    spray->sheet = EffectPicturesLoad();
    spray->pictures[0].corners = CORNERS(race, spray->side + 66);
    spray->pictures[0].alpha = (RandomNext() & 0x1F) + 0x70;
    spray->age = 0;
    spray->pictures[1].corners = spray->pictures[0].corners;
    spray->pictures[1].alpha = spray->pictures[0].alpha;
    TaskSetEnd(BoardSprayEnd);
    TaskRunStep(BoardSprayRun);
}

/*
 * @routine 80050740 BoardSprayRun
 * WHAT IT DOES: Draws and moves what a board throws up.
 * HOW: Both pictures are the same one; five follow each other, and then it ends. It starts to move in its second step.
 * Entry: the spray. Exit: nothing.
 */
void BoardSprayRun(Spray *spray) {
    Race *race;
    s32 i;

    race = SceneMemory();
    WorldPictureSetFrame(&spray->pictures[0], spray->sheet, spray->frame + spray->age);
    spray->pictures[1].image = spray->pictures[0].image;
    spray->pictures[1].palette = spray->pictures[0].palette;
    spray->pictures[1].width = spray->pictures[0].width;
    spray->pictures[1].height = spray->pictures[0].height;
    for (i = 0; i < 4; i++) {
        SmallFadedPictureShow(i, &spray->pictures[0]);
        SmallFadedPictureShow(i, &spray->pictures[1]);
    }
    if (race->paused == 0) {
        if (spray->age != 0) {
            PictureMove(&spray->pictures[0], &spray->speed);
            PictureMove(&spray->pictures[1], &spray->speed);
        }
        if (TickLast()) {
            spray->age++;
            if (spray->age == 5) {
                TaskEnd();
            }
        }
    }
}

/*
 * @routine 80050864 BoardSprayEnd
 * WHAT IT DOES: Ends what a board throws up.
 * HOW: Gives its sheet back.
 * Entry: the spray. Exit: nothing.
 */
void BoardSprayEnd(Spray *spray) {
    spray->sheet = BlockFree(spray->sheet);
}

/*
 * @routine 80050890 BoardSprayMake
 * WHAT IT DOES: Lets a board throw up what it rides on.
 * HOW: Some kinds of ground throw nothing up. Else makes the task; the spray goes half as fast as the board.
 * Entry: the places of the board's two ends, its speed, the side, the kind of ground. Exit: nothing.
 */
void BoardSprayMake(const Vec3i *front, const Vec3i *back, const Vec3i *speed, s32 side, s32 ground) {
    Spray *spray;

    if (ground_spray_pictures[ground] != NOTHING) {
        spray = TaskStart(BoardSprayInit, 2, 0, 0xDD);
        if (spray != NULL) {
            spray->pictures[0].at = *front;
            spray->pictures[1].at = *back;
            spray->frame = ground_spray_pictures[ground];
            spray->side = side;
            spray->speed.x = speed->x / 2;
            spray->speed.y = speed->y / 2;
            spray->speed.z = speed->z / 2;
        }
    }
}

/*
 * @routine 8005098C RiderPuffInit
 * WHAT IT DOES: Starts a puff at a rider.
 * HOW: Loads the sheet.
 * Entry: the puff, its rider and picture already set. Exit: nothing.
 */
void RiderPuffInit(RiderPuff *puff) {
    puff->sheet = EffectPicturesLoad();
    TaskSetEnd(RiderPuffEnd);
    TaskRunStep(RiderPuffSetUp);
}

/*
 * @routine 800509CC RiderPuffSetUp
 * WHAT IT DOES: Sets a rider's puff to its place, when its sheet is there.
 * HOW: Takes the rider's middle or a little over his feet, and moves it to the side by lots.
 * Entry: the puff. Exit: nothing.
 */
void RiderPuffSetUp(RiderPuff *puff) {
    SceneMemory();
    if (puff->from >= 0) {
        puff->picture.at = puff->rider->parts[0].at.t;
    } else {
        puff->picture.at = puff->rider->place;
        puff->picture.at.y += 0x80000;
    }
    puff->picture.at.x += (((RandomNext() & 0xFF) - 0x80) << 9) * 10;
    puff->picture.at.z += (((RandomNext() & 0xFF) - 0x80) << 9) * 10;
    puff->age = 0;
    WorldPictureSetFrame(&puff->picture, puff->sheet, puff->frame);
    TaskRunStep(RiderPuffRun);
}

/*
 * @routine 80050AA8 RiderPuffRun
 * WHAT IT DOES: Moves and draws a rider's puff.
 * HOW: Every third step its picture is set, though the picture's number goes up every fourth, so some stay longer than others. After fifteen steps it ends. One that can be seen through goes to another drawer.
 * Entry: the puff. Exit: nothing.
 */
void RiderPuffRun(RiderPuff *puff) {
    Race *race;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        if (TickWhole()) {
            if (puff->age % 3 == 0) {
                WorldPictureSetFrame(&puff->picture, puff->sheet, puff->frame + (puff->age >> 2));
            }
            puff->age++;
        }
        if (TickLast() && puff->age >= 15) {
            TaskEnd();
        }
        PictureMove(&puff->picture, &puff->speed);
    }
    if (puff->picture.alpha == 0xFF) {
        for (i = 0; i < 4; i++) {
            WorldPictureShow(i, &puff->picture);
        }
    } else {
        for (i = 0; i < 4; i++) {
            FadedPictureShow(i, &puff->picture);
        }
    }
}

/*
 * @routine 80050BD4 RiderPuffEnd
 * WHAT IT DOES: Ends a rider's puff.
 * HOW: Gives its sheet back.
 * Entry: the puff. Exit: nothing.
 */
void RiderPuffEnd(RiderPuff *puff) {
    puff->sheet = BlockFree(puff->sheet);
}

/*
 * @routine 80050C00 RiderPuffMakeStar
 * WHAT IT DOES: Puts a star near a rider's middle.
 * HOW: Makes a puff that stands still and cannot be seen through.
 * Entry: the rider. Exit: nothing.
 */
void RiderPuffMakeStar(Player *rider) {
    Race *race;
    RiderPuff *puff;

    race = SceneMemory();
    puff = TaskStart(RiderPuffInit, 2, 0, 0xEA);
    if (puff != NULL) {
        puff->frame = 0x35;
        puff->rider = rider;
        puff->picture.alpha = 0xFF;
        puff->speed.x = 0;
        puff->speed.y = 0;
        puff->speed.z = 0;
        puff->from = 0;
        puff->picture.corners = CORNERS(race, 63);
    }
}

/*
 * @routine 80050C80 RiderPuffMakeGround
 * WHAT IT DOES: Lets a rider whirl up what he slides over.
 * HOW: Every other step, where the ground throws anything up, makes a puff that goes half as fast as he.
 * Entry: the rider, the kind of ground. Exit: nothing.
 */
void RiderPuffMakeGround(Player *rider, s32 ground) {
    Race *race;
    RiderPuff *puff;

    race = SceneMemory();
    if (ground_spray_pictures[ground] != NOTHING && !(frame_counter & 1)) {
        puff = TaskStart(RiderPuffInit, 2, 0, 0xEA);
        if (puff != NULL) {
            puff->rider = rider;
            puff->frame = ground_spray_pictures[ground];
            puff->picture.alpha = 0x80;
            puff->speed.x = rider->speed.x / 2;
            puff->speed.y = rider->speed.y / 2;
            puff->speed.z = rider->speed.z / 2;
            puff->from = -1;
            puff->picture.corners = CORNERS(race, 81);
        }
    }
}

/*
 * @routine 80050D70 ShotEndPuffInit
 * WHAT IT DOES: Starts the puff where a shot ends.
 * HOW: Loads the sheet.
 * Entry: the puff, its place already set. Exit: nothing.
 */
void ShotEndPuffInit(EndPuff *puff) {
    puff->sheet = EffectPicturesLoad();
    TaskSetEnd(ShotEndPuffEnd);
    TaskRunStep(ShotEndPuffSetUp);
}

/*
 * @routine 80050DB0 ShotEndPuffSetUp
 * WHAT IT DOES: Sets a shot's last puff up when its sheet is there.
 * HOW: Finds its first picture and its size.
 * Entry: the puff. Exit: nothing.
 */
void ShotEndPuffSetUp(EndPuff *puff) {
    Race *race;

    race = SceneMemory();
    puff->picture.corners = CORNERS(race, 75);
    puff->frame = 0x40;
    puff->age = 0;
    WorldPictureSetFrame(&puff->picture, puff->sheet, puff->frame);
    TaskRunStep(ShotEndPuffRun);
}

/*
 * @routine 80050E08 ShotEndPuffRun
 * WHAT IT DOES: Draws a shot's last puff.
 * HOW: Five pictures of two steps each, then it ends.
 * Entry: the puff. Exit: nothing.
 */
void ShotEndPuffRun(EndPuff *puff) {
    Race *race;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        if (TickWhole()) {
            if (!(puff->age & 1)) {
                WorldPictureSetFrame(&puff->picture, puff->sheet, puff->frame + (puff->age >> 1));
            }
            puff->age++;
        }
        if (TickLast() && puff->age >= 10) {
            TaskEnd();
        }
    }
    for (i = 0; i < 4; i++) {
        WorldPictureShow(i, &puff->picture);
    }
}

/*
 * @routine 80050EA0 ShotEndPuffEnd
 * WHAT IT DOES: Ends a shot's last puff.
 * HOW: Gives its sheet back.
 * Entry: the puff. Exit: nothing.
 */
void ShotEndPuffEnd(EndPuff *puff) {
    puff->sheet = BlockFree(puff->sheet);
}

/*
 * @routine 80050ECC ShotEndPuffMake
 * WHAT IT DOES: Shows a puff where a shot ends.
 * HOW: Makes its task.
 * Entry: the place. Exit: nothing.
 */
void ShotEndPuffMake(const Vec3i *pos) {
    EndPuff *puff;

    puff = TaskStart(ShotEndPuffInit, 2, 0, 0xFA);
    if (puff != NULL) {
        puff->picture.at = *pos;
    }
}

/*
 * @routine 80050F18 BoxFlashInit
 * WHAT IT DOES: Starts the flash over the box of a thing just given.
 * HOW: Loads the sheet and takes the first picture.
 * Entry: the flash, its place, palette, view and size already set. Exit: nothing.
 */
void BoxFlashInit(BoxFlash *flash) {
    flash->sprite.sheet = EffectPicturesLoad();
    flash->sprite.frame = 0x45;
    flash->age = 0;
    TaskSetEnd(BoxFlashEnd);
    TaskRunStep(BoxFlashRun);
}

/*
 * @routine 80050F64 BoxFlashRun
 * WHAT IT DOES: Draws the flash over a box.
 * HOW: Eight pictures of two steps each, then it ends.
 * Entry: the flash. Exit: nothing.
 */
void BoxFlashRun(BoxFlash *flash) {
    if (TickWhole()) {
        flash->sprite.frame = (flash->age >> 1) + 0x45;
        flash->age++;
    }
    if (TickLast() && flash->age == 16) {
        TaskEnd();
    }
    if (flash->is_small == 0) {
        DrawAdd(flash->layer, 1, SheetSpriteDrawPalette, &flash->sprite);
    } else {
        DrawAdd(flash->layer, 1, SheetSpriteDrawHalfPalette, &flash->sprite);
    }
}

/*
 * @routine 80050FE0 BoxFlashEnd
 * WHAT IT DOES: Ends the flash over a box.
 * HOW: Gives its sheet back.
 * Entry: the flash. Exit: nothing.
 */
void BoxFlashEnd(BoxFlash *flash) {
    flash->sprite.sheet = BlockFree(flash->sprite.sheet);
}

/*
 * @routine 8005100C BoxFlashMake
 * WHAT IT DOES: Shows a flash over the box of a thing just given.
 * HOW: Makes its task; items and shots have different palettes.
 * Entry: the place on the screen, whether it is an item, the layer, whether it is half size. Exit: nothing.
 */
void BoxFlashMake(s32 x, s32 y, s32 is_item, s32 layer, s32 is_small) {
    BoxFlash *flash;

    flash = TaskStart(BoxFlashInit, 2, 0, 0xE6);
    if (flash != NULL) {
        flash->sprite.x = x;
        flash->sprite.y = y;
        if (is_item != 0) {
            flash->sprite.palette = 17;
        } else {
            flash->sprite.palette = 16;
        }
        flash->layer = layer;
        flash->is_small = is_small;
    }
}

/*
 * @routine 800510A4 LongPuffsInit
 * WHAT IT DOES: Starts the two long puffs one of the bosses leaves.
 * HOW: As BoardSprayInit, with one size.
 * Entry: the spray, its places and speed already set. Exit: nothing.
 */
void LongPuffsInit(Spray *spray) {
    Race *race;

    race = SceneMemory();
    spray->sheet = EffectPicturesLoad();
    spray->pictures[0].corners = CORNERS(race, 77);
    spray->pictures[0].alpha = (RandomNext() & 0x1F) + 0x70;
    spray->age = 0;
    spray->pictures[1].corners = spray->pictures[0].corners;
    spray->pictures[1].alpha = spray->pictures[0].alpha;
    TaskSetEnd(LongPuffsEnd);
    TaskRunStep(LongPuffsRun);
}

/*
 * @routine 80051124 LongPuffsRun
 * WHAT IT DOES: Draws and moves the two long puffs.
 * HOW: As BoardSprayRun, with five pictures of four steps each.
 * Entry: the spray. Exit: nothing.
 */
void LongPuffsRun(Spray *spray) {
    Race *race;
    s32 i;

    race = SceneMemory();
    WorldPictureSetFrame(&spray->pictures[0], spray->sheet, spray->age / 4 + 8);
    spray->pictures[1].image = spray->pictures[0].image;
    spray->pictures[1].palette = spray->pictures[0].palette;
    spray->pictures[1].width = spray->pictures[0].width;
    spray->pictures[1].height = spray->pictures[0].height;
    for (i = 0; i < 4; i++) {
        SmallFadedPictureShow(i, &spray->pictures[0]);
        SmallFadedPictureShow(i, &spray->pictures[1]);
    }
    if (race->paused == 0) {
        if (spray->age != 0) {
            PictureMove(&spray->pictures[0], &spray->speed);
            PictureMove(&spray->pictures[1], &spray->speed);
        }
        if (TickLast()) {
            spray->age++;
            if (spray->age == 20) {
                TaskEnd();
            }
        }
    }
}

/*
 * @routine 80051250 LongPuffsEnd
 * WHAT IT DOES: Ends the two long puffs.
 * HOW: Gives their sheet back.
 * Entry: the spray. Exit: nothing.
 */
void LongPuffsEnd(Spray *spray) {
    spray->sheet = BlockFree(spray->sheet);
}

/*
 * @routine 8005127C LongPuffsMake
 * WHAT IT DOES: Leaves two long puffs in the air.
 * HOW: Makes their task; they go half as fast as what leaves them. The picture handed over is kept but not used.
 * Entry: the two places, the speed, the picture. Exit: nothing.
 */
void LongPuffsMake(const Vec3i *left, const Vec3i *right, const Vec3i *speed, s32 frame) {
    Spray *spray;

    spray = TaskStart(LongPuffsInit, 2, 0, 0xDD);
    if (spray != NULL) {
        spray->pictures[0].at = *left;
        spray->pictures[1].at = *right;
        spray->frame = frame;
        spray->speed.x = speed->x / 2;
        spray->speed.y = speed->y / 2;
        spray->speed.z = speed->z / 2;
    }
}
