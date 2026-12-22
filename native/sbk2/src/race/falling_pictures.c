/* Small pictures that fall over a rider's view: they swing from side to side
 * or drift, one new one every other step. */
#include "panels.h"

typedef struct Flake {
    /* 0x00 */ Sprite sprite;
    /* 0x0C */ s16 view;
    /* 0x0E */ s16 is_small;
    /* 0x10 */ s16 step;
    /* 0x12 */ s32 x, y;    /* its place in sixteenths of a dot, or of half a dot for a small one */
    /* 0x16 */ s16 reach;   /* swinging: how far */
    /* 0x18 */ s16 drift;   /* to the side in this step */
    /* 0x1A */ s16 fall;    /* and down */
    /* 0x1C */ s16 turn;    /* swinging: the swing's turn; drifting: the side, not negative or negative */
    /* 0x1E */ s16 hold;    /* drifting: steps until it turns back */
} Flake;

typedef struct FlakeMaker {
    /* 0x0 */ s16 view;
    /* 0x2 */ s16 is_small;
} FlakeMaker;
TASK_FITS(Flake);
TASK_FITS(FlakeMaker);

#define TOP 0x780       /* over the middle, */
#define BOTTOM 0x6E0    /* and under it: the console's screen */

extern u16 frame_counter; /* the steps, as the race counts them */

/* Where a new picture starts, from side to side: anywhere in the middle four fifths of the
 * console's screen, and as much of a wider view. */
static s32 FlakeStart(Flake *flake) {
    s32 x;
    s32 half;

    x = ((RandomNext() & 0xFF) - 0x80) * 16;
    half = NetRaceOn() ? 160 : PanelHalfWide(flake->view) << (flake->is_small != 0);
    if (half > 160) {
        x = x * half / 160;
    }
    return x;
}

/* A height in the flakes' measure, moved out by what the view reaches further than the console's. */
static s32 FlakeHigh(Flake *flake, s32 own) {
    s32 high;

    high = NetRaceOn() ? TOP : PanelHalfHigh(flake->view) << (flake->is_small != 0 ? 5 : 4);
    return high > TOP ? own + high - TOP : own;
}

/* What both kinds do in every tick: a part of the step's way, the end, the drawing. */
static void FlakeMove(Flake *flake) {
    flake->x += TickPart(flake->drift);
    flake->y += TickPart(flake->fall);
    if (flake->y > FlakeHigh(flake, BOTTOM)) {
        TaskEnd();
    }
    if (flake->is_small != 0) {
        FallingPictureDrawHalf(flake);
    } else {
        FallingPictureDrawFull(flake);
    }
}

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
        flake->x = FlakeStart(flake);
        flake->y = -FlakeHigh(flake, TOP);
        flake->drift = 0;
        flake->reach = RandomNext() & 0xF;
        flake->turn = (RandomNext() & 0xFF) * 16;
        if (RandomNext() & 1) {
            flake->fall = (RandomNext() & 7) | 0x40;
        } else {
            flake->fall = (RandomNext() & 7) | 0x20;
        }
        TaskSetStep(FallingPictureSwing);
        break;
    case 1:
        flake->x = FlakeStart(flake);
        flake->y = -FlakeHigh(flake, TOP);
        if (RandomNext() & 1) {
            flake->fall = (RandomNext() & 7) + 0x3C;
        } else {
            flake->fall = (RandomNext() & 7) + 0x22;
        }
        flake->turn = (RandomNext() & 1) - 1;
        flake->drift = -((RandomNext() & 0xFF) * 8) & 0xF;
        flake->hold = RandomNext() & 0xF;
        TaskSetStep(FallingPictureDrift);
        break;
    }
    flake->sprite.palette = (RandomNext() & 0xFF) % 5 + 12;
    TaskSetEnd(FallingPictureEnd);
}

/*
 * @routine 8004E2D8 FallingPictureDrift
 * WHAT IT DOES: Moves a small picture that drifts.
 * HOW: It gets faster to one side, then slower until it stands, and goes to the other side for a time drawn by lots. Below the screen it ends.
 * Entry: the picture. Exit: nothing.
 */
void FallingPictureDrift(Flake *flake) {
    if (TickWhole()) {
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
    }
    FlakeMove(flake);
}

/*
 * @routine 8004E410 FallingPictureSwing
 * WHAT IT DOES: Moves a small picture that swings.
 * HOW: The sine of its turn moves it to the side; at each end of the swing the reach is drawn by lots again. Below the screen it ends.
 * Entry: the picture. Exit: nothing.
 */
void FallingPictureSwing(Flake *flake) {
    if (TickWhole()) {
        flake->turn = (flake->turn + 0x20) & 0x1FFF;
        flake->drift = Sine(flake->turn) * (flake->reach + 0x30) / 0x2000;
        if (flake->turn == 0 || flake->turn == 0x1000) {
            flake->reach = RandomNext() & 0xF;
        }
    }
    FlakeMove(flake);
}

/*
 * @routine 8004E4EC FallingPictureDrawFull
 * WHAT IT DOES: Draws a small picture that falls, in full size.
 * HOW: Four pictures follow each other; courses 3 and 8 have others.
 * Entry: the picture. Exit: nothing.
 */
void FallingPictureDrawFull(Flake *flake) {
    Race *race;

    race = SceneMemory();
    if (TickWhole()) {
        flake->step = (flake->step + 1) & 3;
    }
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
    if (NetRaceOn()) {
        /* it falls alike at every machine, on the console's screen, and is spread over the window here */
        flake->sprite.x = flake->sprite.x * PanelHalfWide(flake->view) / 160;
        flake->sprite.y = flake->sprite.y * PanelHalfHigh(flake->view) / 120;
    }
    DrawAdd(flake->view + VIEW_PANELS, 0, SheetSpriteDrawPalette, &flake->sprite);
}

/*
 * @routine 8004E580 FallingPictureDrawHalf
 * WHAT IT DOES: Draws a small picture that falls, in half size.
 * HOW: As FallingPictureDrawFull, with half the way and the drawer for half size.
 * Entry: the picture. Exit: nothing.
 */
void FallingPictureDrawHalf(Flake *flake) {
    Race *race;

    race = SceneMemory();
    if (TickWhole()) {
        flake->step = (flake->step + 1) & 3;
    }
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
    DrawAdd(flake->view + VIEW_PANELS, 0, SheetSpriteDrawHalfPalette, &flake->sprite);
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
 * WHAT IT DOES: Makes a new falling picture every other step.
 * HOW: Hands its view and size on.
 * Entry: the maker. Exit: nothing.
 */
void FallingPictureMakerRun(FlakeMaker *maker) {
    Flake *flake;

    if (TickWhole() && (frame_counter & 1)) {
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
