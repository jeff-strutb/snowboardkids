/* The banners that come in over a rider's view: the one that slides across it,
 * the still ones with a sound of their own, and the coins he is given. */
#include "panels.h"

typedef struct Banner {
    /* 0x00 */ Sprite sprite;
    /* 0x0C */ s32 view;
    /* 0x10 */ s32 wait;
    /* 0x14 */ s32 turn;
} Banner;

typedef struct CoinBanner {
    /* 0x00 */ Sprite sprite;
    /* 0x0C */ const SpriteSheet *letters;
    /* 0x10 */ char text[8];
    /* 0x18 */ s32 amount;
    /* 0x1C */ Label line;
    /* 0x28 */ s16 view;
    /* 0x2A */ s16 wait;
    /* 0x2C */ s16 turn;
    /* 0x2E */ s16 is_small;
} CoinBanner;
TASK_FITS(Banner);
TASK_FITS(CoinBanner);

#define TURN_STEP 0x80
#define QUARTER_TURN 0x800 /* the banner stands in the middle */
#define HALF_TURN 0x1000   /* it is out again */

extern u8 still_banner_pictures[4]; /* the still banners' pictures */

/*
 * @routine 8004D134 SlidingBannerInit
 * WHAT IT DOES: Starts the banner that slides across a rider's view.
 * HOW: Loads its picture, plays its sound and sets how long it stands in the middle.
 * Entry: the banner, its view already set. Exit: nothing.
 */
void SlidingBannerInit(Banner *banner) {
    banner->sprite.sheet = CourseThingsLoadLargeFile();
    banner->sprite.frame = 13;
    SoundOnceFullEcho(0x11B, 6);
    banner->wait = 45;
    banner->turn = 0;
    banner->sprite.y = -8;
    TaskSetEnd(SlidingBannerEnd);
    TaskSetStep(SlidingBannerSlideIn);
}

/*
 * @routine 8004D19C SlidingBannerSlideIn
 * WHAT IT DOES: Slides the banner in from the right.
 * HOW: Its way is one less the sine of a turn that grows, so it slows down as it comes to the middle.
 * Entry: the banner. Exit: nothing.
 */
void SlidingBannerSlideIn(Banner *banner) {
    banner->turn += TickPart(TURN_STEP);
    banner->sprite.x = PanelSlide(banner->view, banner->turn) - 0x38;
    if (banner->turn == QUARTER_TURN) {
        TaskSetStep(SlidingBannerStand);
    }
    DrawAdd(banner->view + VIEW_PANELS, 6, SheetSpriteDraw, &banner->sprite);
}

/*
 * @routine 8004D23C SlidingBannerStand
 * WHAT IT DOES: Keeps the banner in the middle for a while.
 * HOW: Counts the steps.
 * Entry: the banner. Exit: nothing.
 */
void SlidingBannerStand(Banner *banner) {
    if (TickWhole()) {
        banner->wait--;
        if (banner->wait == 0) {
            TaskSetStep(SlidingBannerSlideOut);
        }
    }
    DrawAdd(banner->view + VIEW_PANELS, 6, SheetSpriteDraw, &banner->sprite);
}

/*
 * @routine 8004D298 SlidingBannerSlideOut
 * WHAT IT DOES: Slides the banner out to the left and ends it.
 * HOW: As SlidingBannerSlideIn, the other way round.
 * Entry: the banner. Exit: nothing.
 */
void SlidingBannerSlideOut(Banner *banner) {
    banner->turn += TickPart(TURN_STEP);
    banner->sprite.x = -PanelSlide(banner->view, banner->turn) - 0x38;
    if (banner->turn == HALF_TURN) {
        TaskEnd();
    }
    DrawAdd(banner->view + VIEW_PANELS, 6, SheetSpriteDraw, &banner->sprite);
}

/*
 * @routine 8004D338 SlidingBannerEnd
 * WHAT IT DOES: Ends the sliding banner.
 * HOW: Gives its picture back.
 * Entry: the banner. Exit: nothing.
 */
void SlidingBannerEnd(Banner *banner) {
    banner->sprite.sheet = BlockFree(banner->sprite.sheet);
}

/*
 * @routine 8004D364 SlidingBannerMake
 * WHAT IT DOES: Shows the banner that slides across a rider's view.
 * HOW: Makes its task.
 * Entry: the view. Exit: nothing.
 */
void SlidingBannerMake(s32 view) {
    Banner *banner;

    banner = TaskStart(SlidingBannerInit, 0, 0, 0xE6);
    if (banner != NULL) {
        banner->view = view;
    }
}

/*
 * @routine 8004D3A4 StillBannerInit
 * WHAT IT DOES: Starts a still banner.
 * HOW: Loads its picture.
 * Entry: the banner, its view and picture already set. Exit: nothing.
 */
void StillBannerInit(Banner *banner) {
    banner->sprite.sheet = CourseThingsLoadLargeFile();
    TaskSetEnd(StillBannerEnd);
    TaskSetStep(StillBannerShow);
}

/*
 * @routine 8004D3E4 StillBannerShow
 * WHAT IT DOES: Shows a still banner in the middle of a rider's view.
 * HOW: Asks for the picture's size and puts it half of that to the left and up.
 * Entry: the banner. Exit: nothing.
 */
void StillBannerShow(Banner *banner) {
    FoundPicture info;

    SheetFindPicture(banner->sprite.sheet, banner->sprite.frame, &info);
    banner->sprite.x = -info.width / 2;
    banner->sprite.y = -info.height / 2;
    DrawAdd(banner->view + VIEW_PANELS, 6, SheetSpriteDraw, &banner->sprite);
}

/*
 * @routine 8004D464 StillBannerEnd
 * WHAT IT DOES: Ends a still banner.
 * HOW: Gives its picture back.
 * Entry: the banner. Exit: nothing.
 */
void StillBannerEnd(Banner *banner) {
    banner->sprite.sheet = BlockFree(banner->sprite.sheet);
}

/*
 * @routine 8004D490 StillBannerMake
 * WHAT IT DOES: Shows one of four still banners in a rider's view.
 * HOW: Makes its task, takes the picture from a table and plays the sound that goes with it.
 * Entry: the view, which banner. Exit: nothing.
 */
void StillBannerMake(s32 view, s32 which) {
    Banner *banner;

    banner = TaskStart(StillBannerInit, 0, 1, 0xE6);
    if (banner != NULL) {
        banner->view = view;
        banner->sprite.frame = still_banner_pictures[which];
        switch (which) {
        case 0:
            SoundOnceFullEcho(0x118, 6);
            break;
        case 1:
            SoundOnceFullEcho(0x119, 6);
            break;
        case 2:
            SoundOnceFullEcho(0x11A, 6);
            break;
        case 3:
            SoundOnceFullEcho(0x134, 6);
            break;
        }
    }
}

/*
 * @routine 8004D544 CoinBannerInit
 * WHAT IT DOES: Starts the banner that shows how many coins a rider is given.
 * HOW: With one view it is large and writes with number pictures, else small letters do.
 * Entry: the banner, its view and amount already set. Exit: nothing.
 */
void CoinBannerInit(CoinBanner *banner) {
    Race *race;

    race = SceneMemory();
    if (race->human_count == 1) {
        banner->is_small = 0;
    } else {
        banner->is_small = 1;
    }
    banner->sprite.sheet = CourseThingsLoadLargeFile();
    if (banner->is_small == 0) {
        banner->sprite.y = -0x20;
        banner->sprite.frame = 15;
        banner->letters = LoadPacked(FILE_NUMBER_LETTERS);
        sprintf(banner->text, "\004%4dG", banner->amount);
    } else {
        banner->sprite.y = -0x18;
        banner->sprite.frame = 16;
        banner->letters = NULL;
        banner->line.y = banner->sprite.y;
        banner->line.palette = 4;
        banner->line.text = banner->text;
        sprintf(banner->text, "%4dG", banner->amount);
    }
    banner->turn = 0;
    banner->wait = 30;
    TaskSetEnd(CoinBannerEnd);
    TaskSetStep(CoinBannerSlideIn);
}

/*
 * @routine 8004D63C CoinBannerDraw
 * WHAT IT DOES: Draws the banner that shows how many coins a rider is given.
 * HOW: The amount stands 0x38 points right of the picture's edge.
 * Entry: the banner. Exit: nothing.
 */
void CoinBannerDraw(CoinBanner *banner) {
    DrawAdd(banner->view + VIEW_PANELS, 6, SheetSpriteDraw, &banner->sprite);
    if (banner->is_small == 0) {
        MarkTextDraw(banner->text, banner->sprite.x + 0x38, banner->sprite.y, 0xFF, banner->letters, banner->view + VIEW_PANELS, 6);
    } else {
        banner->line.x = banner->sprite.x + 0x38;
        DrawAdd(banner->view + VIEW_PANELS, 6, SmallLettersDraw, &banner->line);
    }
}

/*
 * @routine 8004D6FC CoinBannerSlideIn
 * WHAT IT DOES: Slides the coins' banner in from the right.
 * HOW: As SlidingBannerSlideIn.
 * Entry: the banner. Exit: nothing.
 */
void CoinBannerSlideIn(CoinBanner *banner) {
    banner->turn += TickPart(TURN_STEP);
    banner->sprite.x = PanelSlide(banner->view, banner->turn) - 0x30;
    if (banner->turn == QUARTER_TURN) {
        TaskSetStep(CoinBannerStand);
    }
    CoinBannerDraw(banner);
}

/*
 * @routine 8004D784 CoinBannerStand
 * WHAT IT DOES: Keeps the coins' banner in the middle for a while.
 * HOW: Counts the steps.
 * Entry: the banner. Exit: nothing.
 */
void CoinBannerStand(CoinBanner *banner) {
    if (TickWhole()) {
        banner->wait--;
        if (banner->wait == 0) {
            TaskSetStep(CoinBannerSlideOut);
        }
    }
    CoinBannerDraw(banner);
}

/*
 * @routine 8004D7D0 CoinBannerSlideOut
 * WHAT IT DOES: Slides the coins' banner out to the left and ends it.
 * HOW: As SlidingBannerSlideOut.
 * Entry: the banner. Exit: nothing.
 */
void CoinBannerSlideOut(CoinBanner *banner) {
    banner->turn += TickPart(TURN_STEP);
    banner->sprite.x = -PanelSlide(banner->view, banner->turn) - 0x30;
    if (banner->turn == HALF_TURN) {
        TaskEnd();
    }
    CoinBannerDraw(banner);
}

/*
 * @routine 8004D858 CoinBannerEnd
 * WHAT IT DOES: Ends the coins' banner.
 * HOW: Gives its picture and the letters back.
 * Entry: the banner. Exit: nothing.
 */
void CoinBannerEnd(CoinBanner *banner) {
    banner->sprite.sheet = BlockFree(banner->sprite.sheet);
    banner->letters = BlockFree(banner->letters);
}

/*
 * @routine 8004D890 CoinBannerMake
 * WHAT IT DOES: Shows how many coins a rider is given.
 * HOW: Makes the banner's task.
 * Entry: the view, the amount. Exit: nothing.
 */
void CoinBannerMake(s32 view, s32 amount) {
    CoinBanner *banner;

    banner = TaskStart(CoinBannerInit, 0, 0, 0xE6);
    if (banner != NULL) {
        banner->view = view;
        banner->amount = amount;
    }
}
