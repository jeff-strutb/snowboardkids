/* The banner that slides in with how far a run is from the best time. */
#include "sbk.h"
#include "save.h"

typedef struct RecordBanner {
    OBJECT_HEAD(RecordBanner);
    u16 wait;        /* 0x18 */
    u16 pad1A;
    s32 x;           /* 0x1C */
    s32 y;           /* 0x20 */
    s32 pad24;
    s32 step;        /* 0x28 */
    RaceTime apart;  /* 0x2C */
    s8 faster;       /* 0x30 */
} RecordBanner;

#define DISPLAY_IMAGES 31 /* in the list of loaded files */
#define FASTER_IMAGE 152
#define SLOWER_IMAGE 151

extern s16 course;                    /* the course being raced */
extern u8 view_number;                     /* the view being drawn */
extern s16 loaded_blocks[];                  /* memory handles of the loaded files */
extern void *view_front_draw_list;                  /* draw list, the display over the picture */
extern RaceTime clock_up;               /* the run's time */

void *MemoryAddress(s16 handle);
void SpriteDraw(s16 x, s16 y, void *file, u16 index);
void DrawQueueAdd(void *list, void (*draw)(), void *o);
void LapScreenDrawTime(void *time, s32 x, s32 y, s32 palette);
void ObjectFree(void *o);
void ObjectSetUpdate(void *o, void (*update)());
s32 TimeCompare(RaceTime *a, RaceTime *b, RaceTime *apart);

/*
 * @routine 80064F4C RecordBannerDraw
 * WHAT IT DOES: Draws the banner, in the first view only.
 * HOW: A plate and a colour of figures for faster, others for slower.
 * Entry: the banner. Exit: nothing.
 */
void RecordBannerDraw(RecordBanner *o) {
    if (view_number == 0) {
        if (o->faster != 0) {
            SpriteDraw(o->x - 102, o->y, MemoryAddress(loaded_blocks[DISPLAY_IMAGES]), FASTER_IMAGE);
            LapScreenDrawTime(&o->apart, o->x + 38, o->y, 12);
        } else {
            SpriteDraw(o->x - 98, o->y, MemoryAddress(loaded_blocks[DISPLAY_IMAGES]), SLOWER_IMAGE);
            LapScreenDrawTime(&o->apart, o->x + 34, o->y, 16);
        }
    }
}

/*
 * @routine 8006501C RecordBannerSlideOut
 * WHAT IT DOES: Slides the banner out to the left, then is done.
 * HOW: Four faster each frame, until the step is 56.
 * Entry: the banner. Exit: nothing.
 */
void RecordBannerSlideOut(RecordBanner *o) {
    o->x -= o->step;
    o->step += 4;
    if (o->step == 56) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&view_front_draw_list, RecordBannerDraw, o);
    }
}

/*
 * @routine 8006507C RecordBannerStand
 * WHAT IT DOES: Lets the banner stand.
 * HOW: Counts wait down, then slides it out.
 * Entry: the banner. Exit: nothing.
 */
void RecordBannerStand(RecordBanner *o) {
    o->wait--;
    if (o->wait == 0) {
        ObjectSetUpdate(o, RecordBannerSlideOut);
    }
    DrawQueueAdd(&view_front_draw_list, RecordBannerDraw, o);
}

/*
 * @routine 800650D8 RecordBannerSlideIn
 * WHAT IT DOES: Slides the banner in from the right.
 * HOW: Four slower each frame; at rest it stands for 90 frames.
 * Entry: the banner. Exit: nothing.
 */
void RecordBannerSlideIn(RecordBanner *o) {
    o->x -= o->step;
    o->step -= 4;
    if (o->step == 0) {
        o->wait = 90;
        ObjectSetUpdate(o, RecordBannerStand);
    }
    DrawQueueAdd(&view_front_draw_list, RecordBannerDraw, o);
}

/*
 * @routine 80065144 RecordBannerInit
 * WHAT IT DOES: Sets the banner up.
 * HOW: Takes the run's time and the saved one of the course apart.
 * Entry: the banner. Exit: nothing.
 */
void RecordBannerInit(RecordBanner *o) {
    o->y = -44;
    o->x = 420;
    o->step = 56;
    o->faster = TimeCompare(&clock_up, &save_records[0].lap_times[course], &o->apart);
    ObjectSetUpdate(o, RecordBannerSlideIn);
}
