/* The bar at the edge of the screen on which small heads show how far each
 * rider has come. */
#include "panels.h"

/* A rider's head on the bar. */
typedef struct Head {
    /* 0x00 */ Sprite sprite;
    /* 0x0C */ s8 pose;     /* which picture: the head falls over in two steps */
    /* 0x0D */ s8 state;    /* HEAD_ below */
    /* 0x0E */ s8 cleared_at_start; /* not looked at */
    /* 0x10 */ s16 at;      /* how far down the bar */
} Head; /* 0x14 */

typedef struct ProgressBar {
    /* 0x00 */ Sprite bar;
    /* 0x0C */ Head heads[4];
} ProgressBar;
TASK_FITS(ProgressBar);

enum { HEAD_UP = 0, HEAD_FALLS = 1, HEAD_DOWN = 2, HEAD_RISES = 3 };
enum { RIDER_IS_DOWN = 0x10 };

#define BAR_LONG 140  /* the bar, in dots */
#define COURSE_LONG 0x2000 /* the way to the goal, as course_left counts it */
#define HEAD_FASTEST 4 /* dots in a step */

/*
 * @routine 8004CDC0 ProgressBarInit
 * WHAT IT DOES: Starts the bar that shows how far each rider has come.
 * HOW: Loads a head for each rider.
 * Entry: the bar. Exit: nothing.
 */
void ProgressBarInit(ProgressBar *bar) {
    Race *race;
    s32 i;

    race = SceneMemory();
    bar->bar.sheet = EffectPicturesLoad();
    bar->bar.frame = 1;
    bar->bar.y = -0x48;
    for (i = 3; i >= 0; i--) {
        bar->heads[i].sprite.sheet = NULL;
    }
    for (i = 0; i < race->rider_count; i++) {
        bar->heads[i].sprite.sheet = TaskFileLoad(race->riders[i].body_kind);
        bar->heads[i].pose = 0;
        bar->heads[i].state = HEAD_UP;
        bar->heads[i].cleared_at_start = 0;
        bar->heads[i].at = 0;
    }
    TaskSetEnd(ProgressBarEnd);
    TaskSetStep(ProgressBarRun);
}

/* Lets a head fall over, or get up again, by one picture a step. */
static void HeadPose(Head *head, s32 is_down) {
    if (head->state == HEAD_UP && is_down) {
        head->state = HEAD_FALLS;
    } else if (head->state == HEAD_DOWN && !is_down) {
        head->state = HEAD_RISES;
    }
    if (head->state == HEAD_FALLS) {
        head->pose++;
        if (head->pose == 2) {
            head->state = HEAD_DOWN;
        }
    } else if (head->state == HEAD_RISES) {
        head->pose--;
        if (head->pose == 0) {
            head->state = HEAD_UP;
        }
    }
}

/*
 * @routine 8004CEC4 ProgressBarRun
 * WHAT IT DOES: Moves the heads down the bar and draws them.
 * HOW: The bar stands at the right edge of the screen, or in the middle when there are more than two views. A head goes to where its rider is by at most four dots a step. When the rider falls the head falls over in two steps, and gets up again the same way.
 * Entry: the bar. Exit: nothing.
 */
void ProgressBarRun(ProgressBar *bar) {
    Race *race;
    Player *rider;
    Head *head;
    s32 move;
    s32 most;
    s32 i;

    race = SceneMemory();
    if (race->human_count < 3) {
        bar->bar.x = PanelX(PANEL_SCREEN, PANEL_RIGHT, 0x78);
    } else {
        bar->bar.x = -4;
    }
    most = TickPart(HEAD_FASTEST);
    for (i = 0; i < race->rider_count; i++) {
        rider = &race->riders[race->order[i]];
        head = &bar->heads[race->order[i]];
        move = (COURSE_LONG - rider->course_left) * BAR_LONG / COURSE_LONG - head->at;
        if (move < -most) {
            move = -most;
        }
        if (move > most) {
            move = most;
        }
        head->at += move;
        if (TickWhole()) {
            HeadPose(head, rider->hurt_flags & RIDER_IS_DOWN);
        }
        head->sprite.x = bar->bar.x - 4;
        head->sprite.y = head->at + bar->bar.y - 4;
        head->sprite.frame = head->pose;
        if (rider->ghost_count != 0) {
            head->sprite.palette = 1;
        } else {
            head->sprite.palette = 0;
        }
        DrawAdd(VIEW_SCREEN, 0, SheetSpriteDrawPalette, &head->sprite);
    }
    DrawAdd(VIEW_SCREEN, 0, SheetSpriteDraw, &bar->bar);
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
