/* The banner with the points of one trick, which slides across the screen. */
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
    /* 0x0C */ void *letters;
    /* 0x10 */ u8 text[8];
    /* 0x18 */ s32 points;
    /* 0x1C */ s16 x;
    /* 0x1E */ s16 wait;
    /* 0x20 */ s16 turn;
} TrickBanner;

#define TURN_STEP 0x80
#define QUARTER_TURN 0x800 /* the banner stands in the middle */
#define HALF_TURN 0x1000   /* it is out again */
#define UNIT 0x2000        /* one, as the sine gives it */

extern u8 number_letters_file[]; /* the numbers' file in the ROM */
extern u8 number_letters_file_end[];

int sprintf(void *to, const char *format, ...);
void SheetSpriteDraw();
void MarkTextDraw(void *text, s16 x, s16 y, s16 shade, void *letters, s16 layer, s16 order);
void *CourseThingsLoadFourthSmall(void);
void *TaskStart(void (*update)(), u8 kind, u8 id, u8 priority);
void TaskSetStep();
void TaskSetEnd();
void TaskEnd(void);
s32 Sine(s16 turn);
void DrawAdd(u16 layer, s32 order, void (*draw)(), void *data);

void TrickBannerSlideIn(TrickBanner *banner);
void TrickBannerStand(TrickBanner *banner);
void TrickBannerSlideOut(TrickBanner *banner);
void TrickBannerEnd(TrickBanner *banner);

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
    banner->letters = LoadPacked(number_letters_file, number_letters_file_end, 0x508);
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
    s32 length;
    s32 x;
    s32 half; /* the picture begins so far left of x */

    for (length = 0; banner->text[length] != 0; length++) {
    }
    x = length * 4;
    x += 0x10;
    half = 0x28;
    banner->sprite.x = x + (banner->x - half);
    x = banner->x - x;
    DrawAdd(8, 6, SheetSpriteDraw, banner);
    MarkTextDraw(banner->text, x, banner->sprite.y, 0xFF, banner->letters, 8, 6);
}

/*
 * @routine 8004FB64 TrickBannerSlideIn
 * WHAT IT DOES: Slides the trick's banner in from the right.
 * HOW: Its way is one less the sine of a turn that grows, so it slows down as it comes to the middle.
 * Entry: the banner. Exit: nothing.
 */
void TrickBannerSlideIn(TrickBanner *banner) {
    banner->turn += TURN_STEP;
    banner->x = (UNIT - Sine(banner->turn)) / 20;
    if (banner->turn == QUARTER_TURN) {
        TaskSetStep(TrickBannerStand);
    }
    TrickBannerDraw(banner);
}

/*
 * @routine 8004FBE8 TrickBannerStand
 * WHAT IT DOES: Keeps the trick's banner in the middle for a while.
 * HOW: Counts the frames.
 * Entry: the banner. Exit: nothing.
 */
void TrickBannerStand(TrickBanner *banner) {
    banner->wait--;
    if (banner->wait == 0) {
        TaskSetStep(TrickBannerSlideOut);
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
    banner->turn += TURN_STEP;
    banner->x = -((UNIT - Sine(banner->turn)) / 20);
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
