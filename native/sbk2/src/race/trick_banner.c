/* The banner with the points of one trick, which slides across the screen. */
#include "panels.h"

typedef struct TrickBanner {
    /* 0x00 */ Sprite sprite;
    /* 0x0C */ const SpriteSheet *letters;
    /* 0x10 */ char text[8];
    /* 0x18 */ s32 points;
    /* 0x1C */ s16 x;
    /* 0x1E */ s16 wait;
    /* 0x20 */ s16 turn;
} TrickBanner;
TASK_FITS(TrickBanner);

#define PICTURE_HALF 0x28  /* the picture begins so far left of its middle */
#define TURN_STEP 0x80
#define QUARTER_TURN 0x800 /* the banner stands in the middle */
#define HALF_TURN 0x1000   /* it is out again */

/*
 * @routine 8004FA20 TrickBannerInit
 * WHAT IT DOES: Starts the banner with the points of one trick.
 * HOW: Loads its picture and the numbers and writes the points.
 * Entry: the banner, its points already set. Exit: nothing.
 */
void TrickBannerInit(TrickBanner *banner) {
    SceneMemory();
    banner->sprite.sheet = CourseThingsLoadFourthSmall();
    banner->sprite.y = -0x20;
    banner->sprite.frame = 2;
    banner->letters = LoadPacked(FILE_NUMBER_LETTERS);
    sprintf(banner->text, "\004%d", banner->points);
    banner->turn = 0;
    banner->wait = 30;
    TaskSetEnd(TrickBannerEnd);
    TaskSetStep(TrickBannerSlideIn);
}

/*
 * @routine 8004FAB4 TrickBannerDraw
 * WHAT IT DOES: Draws the banner with the points of one trick.
 * HOW: The picture goes right and the number left by four points for each letter, so the two stand in the middle together.
 * Entry: the banner. Exit: nothing.
 */
void TrickBannerDraw(TrickBanner *banner) {
    s32 aside; /* how far from the middle both stand */

    aside = (s32)strlen(banner->text) * 4 + 0x10;
    banner->sprite.x = banner->x - PICTURE_HALF + aside;
    DrawAdd(VIEW_PANELS, 6, SheetSpriteDraw, &banner->sprite);
    MarkTextDraw(banner->text, banner->x - aside, banner->sprite.y, 0xFF, banner->letters, VIEW_PANELS, 6);
}

/*
 * @routine 8004FB64 TrickBannerSlideIn
 * WHAT IT DOES: Slides the trick's banner in from the right.
 * HOW: Its way is one less the sine of a turn that grows, so it slows down as it comes to the middle.
 * Entry: the banner. Exit: nothing.
 */
void TrickBannerSlideIn(TrickBanner *banner) {
    banner->turn += TickPart(TURN_STEP);
    banner->x = PanelSlide(0, banner->turn);
    if (banner->turn == QUARTER_TURN) {
        TaskSetStep(TrickBannerStand);
    }
    TrickBannerDraw(banner);
}

/*
 * @routine 8004FBE8 TrickBannerStand
 * WHAT IT DOES: Keeps the trick's banner in the middle for a while.
 * HOW: Counts the steps.
 * Entry: the banner. Exit: nothing.
 */
void TrickBannerStand(TrickBanner *banner) {
    if (TickWhole()) {
        banner->wait--;
        if (banner->wait == 0) {
            TaskSetStep(TrickBannerSlideOut);
        }
    }
    TrickBannerDraw(banner);
}

/*
 * @routine 8004FC34 TrickBannerSlideOut
 * WHAT IT DOES: Slides the trick's banner out to the left and ends it.
 * HOW: As TrickBannerSlideIn, the other way round.
 * Entry: the banner. Exit: nothing.
 */
void TrickBannerSlideOut(TrickBanner *banner) {
    banner->turn += TickPart(TURN_STEP);
    banner->x = -PanelSlide(0, banner->turn);
    if (banner->turn == HALF_TURN) {
        TaskEnd();
    }
    TrickBannerDraw(banner);
}

/*
 * @routine 8004FCB8 TrickBannerEnd
 * WHAT IT DOES: Ends the trick's banner.
 * HOW: Gives its picture and the numbers back.
 * Entry: the banner. Exit: nothing.
 */
void TrickBannerEnd(TrickBanner *banner) {
    banner->sprite.sheet = BlockFree(banner->sprite.sheet);
    banner->letters = BlockFree(banner->letters);
}

/*
 * @routine 8004FCF0 TrickBannerMake
 * WHAT IT DOES: Shows the points of one trick.
 * HOW: Makes the banner's task.
 * Entry: the points. Exit: nothing.
 */
void TrickBannerMake(s32 points) {
    TrickBanner *banner;

    banner = TaskStart(TrickBannerInit, 0, 0, 0xE6);
    if (banner != NULL) {
        banner->points = points;
    }
}
