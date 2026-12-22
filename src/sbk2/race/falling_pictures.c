/* Small pictures that fall over a rider's view: they swing from side to side
 * or drift, one new one every other frame. */
#include "sbk2.h"

/* A picture on the screen. */
typedef struct {
    /* 0x0 */ s16 x, y;
    /* 0x4 */ void *sheet;
    /* 0x8 */ u16 frame;
    /* 0xA */ u8 shade;
    /* 0xB */ u8 padB;
} Sprite; /* 0xC */

typedef struct {
    /* 0x00 */ Sprite sprite;
    /* 0x0C */ s16 view;
    /* 0x0E */ s16 is_small;
    /* 0x10 */ s16 step;
    /* 0x12 */ s16 x, y; /* its place in sixteenths of a point */
    /* 0x16 */ s16 reach; /* swinging: how far */
    /* 0x18 */ s16 drift; /* drifting: how fast to the side */
    /* 0x1A */ s16 fall;
    /* 0x1C */ s16 turn; /* swinging: the swing's turn; drifting: the side, not negative or negative */
    /* 0x1E */ s16 hold; /* drifting: frames until it turns back */
} Flake;

typedef struct {
    /* 0x0 */ s16 view;
    /* 0x2 */ s16 is_small;
} FlakeMaker;

typedef struct {
    /* 0x00 */ u8 pad00[0x5C];
    /* 0x5C */ u8 course;
} RaceScene;

#define TOP (-0x780)
#define BOTTOM 0x6E0

/* the routine the running task goes on with */
#define NEXT(routine) do { TaskSetStep(routine); } while (0)

extern u16 frame_counter; /* the frames, as the race counts them */

void SheetSpriteDrawPalette();
void SheetSpriteDrawHalfPalette();
void *CourseThingsLoadLargeFile(void);
void *TaskStart(void (*update)(), u8 kind, u8 id, u8 priority);
void TaskSetStep();
void TaskSetEnd();
void TaskEnd(void);
s32 Sine(s16 turn);
void DrawAdd(u16 layer, s32 order, void (*draw)(), void *data);
u32 RandomNext(void);

void FallingPictureDrift(Flake *flake);
void FallingPictureSwing(Flake *flake);
void FallingPictureDrawFull(Flake *flake);
void FallingPictureDrawHalf(Flake *flake);
void FallingPictureEnd(Flake *flake);

/*
 * @routine 8004E134 FallingPictureInit
 * WHAT IT DOES: Starts one of the small pictures that fall.
 * HOW: Draws lots for whether it swings or drifts, where it starts at the top, how fast it falls and which of five palettes it has.
 * Entry: the picture, its view and size already set. Exit: nothing.
 */
void FallingPictureInit(Flake *flake) {
    flake->sprite.sheet = CourseThingsLoadLargeFile();
    switch (RandomNext() & 1) {
    case 0:
        flake->x = ((RandomNext() & 0xFF) - 0x80) * 16;
        flake->y = TOP;
        flake->reach = RandomNext() & 0xF;
        flake->turn = (RandomNext() & 0xFF) * 16;
        if (RandomNext() & 1) {
            flake->fall = (RandomNext() & 7) | 0x40;
        } else {
            flake->fall = (RandomNext() & 7) | 0x20;
        }
        NEXT(FallingPictureSwing);
        break;
    case 1:
        flake->x = ((RandomNext() & 0xFF) - 0x80) * 16;
        flake->y = TOP;
        if (RandomNext() & 1) {
            flake->fall = (RandomNext() & 7) + 0x3C;
        } else {
            flake->fall = (RandomNext() & 7) + 0x22;
        }
        flake->turn = (RandomNext() & 1) - 1;
        flake->drift = -((RandomNext() & 0xFF) * 8) & 0xF;
        flake->hold = RandomNext() & 0xF;
        NEXT(FallingPictureDrift);
        break;
    }
    flake->sprite.shade = (RandomNext() & 0xFF) % 5 + 12;
    TaskSetEnd(FallingPictureEnd);
}

/*
 * @routine 8004E2D8 FallingPictureDrift
 * WHAT IT DOES: Moves a small picture that drifts.
 * HOW: It gets faster to one side, then slower until it stands, and goes to the other side for a time drawn by lots. Below the screen it ends.
 * Entry: the picture. Exit: nothing.
 */
void FallingPictureDrift(Flake *flake) {
    if (flake->turn >= 0) {
        if (flake->hold != 0) {
            flake->drift += 3;
            flake->hold--;
        } else {
            flake->drift -= 3;
            if (flake->drift == 0) {
                flake->hold = (RandomNext() & 0x1F) + 0x10;
                flake->turn = -1;
            }
        }
    } else {
        if (flake->hold != 0) {
            flake->drift -= 3;
            flake->hold--;
        } else {
            flake->drift += 3;
            if (flake->drift == 0) {
                flake->hold = (RandomNext() & 0x1F) + 0x10;
                flake->turn = 1;
            }
        }
    }
    flake->x += flake->drift;
    flake->y += flake->fall;
    if (flake->y > BOTTOM) {
        TaskEnd();
    }
    if (flake->is_small != 0) {
        FallingPictureDrawHalf(flake);
    } else {
        FallingPictureDrawFull(flake);
    }
}

/*
 * @routine 8004E410 FallingPictureSwing
 * WHAT IT DOES: Moves a small picture that swings.
 * HOW: The sine of its turn moves it to the side; at each end of the swing the reach is drawn by lots again. Below the screen it ends.
 * Entry: the picture. Exit: nothing.
 */
void FallingPictureSwing(Flake *flake) {
    s32 turn;

    flake->y += flake->fall;
    flake->turn = (flake->turn + 0x20) & 0x1FFF;
    flake->x += Sine(flake->turn) * (flake->reach + 0x30) / 0x2000;
    turn = flake->turn;
    if (turn == 0 || turn == 0x1000) {
        flake->reach = RandomNext() & 0xF;
    }
    if (flake->y > BOTTOM) {
        TaskEnd();
    }
    if (flake->is_small != 0) {
        FallingPictureDrawHalf(flake);
    } else {
        FallingPictureDrawFull(flake);
    }
}

/*
 * @routine 8004E4EC FallingPictureDrawFull
 * WHAT IT DOES: Draws a small picture that falls, in full size.
 * HOW: Four pictures follow each other; courses 3 and 8 have others.
 * Entry: the picture. Exit: nothing.
 */
void FallingPictureDrawFull(Flake *flake) {
    RaceScene *race;

    race = SceneMemory();
    flake->step = (flake->step + 1) & 3;
    switch (race->course) {
    case 3:
    case 8:
        flake->sprite.frame = flake->step + 38;
        break;
    default:
        flake->sprite.frame = flake->step + 23;
        break;
    }
    flake->sprite.x = flake->x >> 4;
    flake->sprite.y = flake->y >> 4;
    DrawAdd(flake->view + 8, 0, SheetSpriteDrawPalette, flake);
}

/*
 * @routine 8004E580 FallingPictureDrawHalf
 * WHAT IT DOES: Draws a small picture that falls, in half size.
 * HOW: As FallingPictureDrawFull, with half the way and the drawer for half size.
 * Entry: the picture. Exit: nothing.
 */
void FallingPictureDrawHalf(Flake *flake) {
    RaceScene *race;

    race = SceneMemory();
    flake->step = (flake->step + 1) & 3;
    switch (race->course) {
    case 3:
    case 8:
        flake->sprite.frame = flake->step + 38;
        break;
    default:
        flake->sprite.frame = flake->step + 23;
        break;
    }
    flake->sprite.x = flake->x >> 5;
    flake->sprite.y = flake->y >> 5;
    DrawAdd(flake->view + 8, 0, SheetSpriteDrawHalfPalette, flake);
}

/*
 * @routine 8004E614 FallingPictureEnd
 * WHAT IT DOES: Ends one of the small pictures that fall.
 * HOW: Gives its sheet back.
 * Entry: the picture. Exit: nothing.
 */
void FallingPictureEnd(Flake *flake) {
    flake->sprite.sheet = BlockFree(flake->sprite.sheet);
}

/*
 * @routine 8004E640 FallingPictureMakerRun
 * WHAT IT DOES: Makes a new falling picture every other frame.
 * HOW: Hands its view and size on.
 * Entry: the maker. Exit: nothing.
 */
void FallingPictureMakerRun(FlakeMaker *maker) {
    Flake *flake;

    if (frame_counter & 1) {
        flake = TaskStart(FallingPictureInit, 2, 0, 0xE6);
        if (flake != NULL) {
            flake->view = maker->view;
            flake->is_small = maker->is_small;
        }
    }
}

/*
 * @routine 8004E6A4 FallingPictureMakerMake
 * WHAT IT DOES: Lets small pictures fall over a rider's view.
 * HOW: Makes the task that makes them.
 * Entry: the view, whether they are half size. Exit: nothing.
 */
void FallingPictureMakerMake(s32 view, s32 is_small) {
    FlakeMaker *maker;

    maker = TaskStart(FallingPictureMakerRun, 1, 0, 0xE5);
    if (maker != NULL) {
        maker->view = view;
        maker->is_small = is_small;
    }
}
