/* The bar at the edge of the screen on which small heads show how far each
 * rider has come. */
#include "sbk2.h"

/* A picture on the screen. */
typedef struct {
    /* 0x0 */ s16 x, y;
    /* 0x4 */ void *sheet;
    /* 0x8 */ u16 frame;
    /* 0xA */ u8 shade;
    /* 0xB */ u8 padB;
} Sprite; /* 0xC */

/* A rider's head on the bar. */
typedef struct {
    /* 0x00 */ Sprite sprite;
    /* 0x0C */ s8 pose; /* which picture: the head falls over in two steps */
    /* 0x0D */ s8 state;
    /* 0x0E */ s8 cleared_at_start;
    /* 0x10 */ s16 at; /* how far down the bar */
} Head; /* 0x14 */

typedef struct {
    /* 0x00 */ Sprite bar;
    /* 0x0C */ Head heads[4];
} ProgressBar;

typedef struct {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *riders;
    /* 0x14 */ u8 pad14[0x4A];
    /* 0x5E */ u8 rider_count;
    /* 0x5F */ u8 views;
    /* 0x60 */ u8 pad60[4];
    /* 0x64 */ u8 order[4]; /* the riders as they are drawn, the first on top at the end */
} RaceScene;

enum { HEAD_UP = 0, HEAD_FALLS = 1, HEAD_DOWN = 2, HEAD_RISES = 3 };
enum { RIDER_IS_DOWN = 0x10 };

#define BAR_LONG 140  /* the bar, in points */
#define COURSE_LONG 0x2000 /* the way to the goal, as course_left counts it */

void SheetSpriteDraw();
void SheetSpriteDrawPalette();
void *EffectPicturesLoad(void);
void *TaskFileLoad(s32 character);
void TaskSetStep();
void TaskSetEnd();
void DrawAdd(u16 layer, s32 order, void (*draw)(), void *data);

void ProgressBarRun(ProgressBar *bar);
void ProgressBarEnd(ProgressBar *bar);

/*
 * @routine 8004CDC0 ProgressBarInit
 * WHAT IT DOES: Starts the bar that shows how far each rider has come.
 * HOW: Puts it at the edge, or in the middle when there are more than two views, and loads a head for each rider.
 * Entry: the bar. Exit: nothing.
 */
void ProgressBarInit(ProgressBar *bar) {
    RaceScene *race;
    s32 i;

    race = SceneMemory();
    bar->bar.sheet = EffectPicturesLoad();
    bar->bar.frame = 1;
    if (race->views < 3) {
        bar->bar.x = 0x78;
    } else {
        bar->bar.x = -4;
    }
    bar->bar.y = -0x48;
    for (i = 3; i >= 0; i--) {
        bar->heads[i].sprite.sheet = NULL;
    }
    for (i = 0; i < race->rider_count; i++) {
        bar->heads[i].sprite.sheet = TaskFileLoad(race->riders[i].body_kind);
        bar->heads[i].sprite.x = bar->bar.x - 4;
        bar->heads[i].pose = 0;
        bar->heads[i].state = HEAD_UP;
        bar->heads[i].cleared_at_start = 0;
        bar->heads[i].at = 0;
    }
    TaskSetEnd(ProgressBarEnd);
    TaskSetStep(ProgressBarRun);
}

/*
 * @routine 8004CEC4 ProgressBarRun
 * WHAT IT DOES: Moves the heads down the bar and draws them.
 * HOW: A head goes to where its rider is by at most four points a frame. When the rider falls the head falls over in two steps, and gets up again the same way.
 * Entry: the bar. Exit: nothing.
 */
void ProgressBarRun(ProgressBar *bar) {
    RaceScene *race;
    Player *rider;
    Head *head;
    s32 move;
    s32 i;

    race = SceneMemory();
    for (i = 0; i < race->rider_count; i++) {
        rider = &race->riders[race->order[i]];
        head = &bar->heads[race->order[i]];
        move = (COURSE_LONG - rider->course_left) * BAR_LONG / COURSE_LONG - head->at;
        if (move < -4) {
            move = -4;
        }
        if (move > 4) {
            move = 4;
        }
        head->at = head->at + move;
        switch (head->state) {
        case HEAD_UP:
            if (!(rider->hurt_flags & RIDER_IS_DOWN)) {
                break;
            }
            head->state++;
            /* falls through */
        case HEAD_FALLS:
            head->pose++;
            if (head->pose == 2) {
                head->state++;
            }
            break;
        case HEAD_DOWN:
            if (rider->hurt_flags & RIDER_IS_DOWN) {
                break;
            }
            head->state++;
            /* falls through */
        case HEAD_RISES:
            head->pose--;
            if (head->pose == 0) {
                head->state = HEAD_UP;
            }
            break;
        }
        head->sprite.y = head->at + bar->bar.y - 4;
        head->sprite.frame = head->pose;
        if (rider->ghost_count != 0) {
            head->sprite.shade = 1;
        } else {
            head->sprite.shade = 0;
        }
        DrawAdd(12, 0, SheetSpriteDrawPalette, head);
    }
    DrawAdd(12, 0, SheetSpriteDraw, bar);
}

/*
 * @routine 8004D0D0 ProgressBarEnd
 * WHAT IT DOES: Ends the bar that shows how far each rider has come.
 * HOW: Gives the heads and the bar's picture back.
 * Entry: the bar. Exit: nothing.
 */
void ProgressBarEnd(ProgressBar *bar) {
    s32 i;

    for (i = 0; i < 4; i++) {
        bar->heads[i].sprite.sheet = BlockFree(bar->heads[i].sprite.sheet);
    }
    bar->bar.sheet = BlockFree(bar->bar.sheet);
}
