/* The screen where the number of players is chosen: the numbers that drop in and
 * the signs around them. */
#include "sbk2.h"
#include "menu.h"

#define HALVES 2               /* a number is two pictures, one over the other */
#define SCALE_FULL 0x400
#define SCALE_SMALL 0x500      /* a number not pointed at is drawn smaller */
#define HEIGHT_AT(scale) (0x20 * SCALE_FULL / (scale))
#define FIRST_PICTURE 8
#define PICTURES_EACH 6
#define CORNERS 4
#define ALPHA_FULL 0xFF
#define ALPHA_HALF 0x80
#define FALL_STEPS 8           /* a number falls for so long */
#define FALL_FROM (-0x9C)
#define FALL_TO (-0x1C)

enum { VIEW_SPRITES = 8 };
enum { TAP_A = 0x8000, NUMBER_SIZE = 0x40, SIGN_WIDTH = 88, SIGN_HEIGHT = 40, LINE_WIDTH = 160, LINE_TALL = 32 };
/* CountScene.state */
enum { STATE_CHOOSING = 0, STATE_CHOSEN = 1, STATE_ASKED = 2, STATE_MARKED = 10 };
/* CountNumber.step */
enum { NUMBER_FALLS = 0, NUMBER_WAITS_FOR_VIEW = 1, NUMBER_RESTS = 2, NUMBER_TURNS = 3, NUMBER_CHOSEN = 4 };

typedef struct Spot {
    s16 x;
    s16 y;
} Spot;

typedef struct CountCorners {
    LitSprite corners[CORNERS];
} CountCorners;

TASK_FITS(CountNumber);
TASK_FITS(CountCorners);

extern u16 count_number_frames[];  /* the pictures a number turns through */
extern s16 count_corner_places[]; /* where the four corners lie */
extern Spot count_sign_places[]; /* where the sign for each number lies */

/*
 * @routine 840B00C0 CountNumberStart
 * WHAT IT DOES: Makes one of the numbers, above its place.
 * HOW: Two pictures one over the other, 0x40 dots from number to number. In a window that is higher they begin
 *   higher and fall faster. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the task, with the number. Exit: nothing.
 */
void CountNumberStart(CountNumber *work) {
    CountScene *scene;
    const SpriteSheet *sheet;
    s32 higher;
    s32 i;

    if (!TickLast()) {
        return;
    }
    scene = SceneMemory();
    sheet = LoadPacked(FILE_PLAYER_COUNT_PICTURES);
    TaskSetEnd(CountNumberEnd);
    higher = FALL_FROM - ViewFromTop(VIEW_SPRITES, FALL_FROM);
    if (higher < 0) {
        higher = 0;
    }
    higher = (higher + FALL_STEPS - 1) / FALL_STEPS * FALL_STEPS;
    work->fall = (FALL_TO - FALL_FROM + higher) / FALL_STEPS;
    for (i = 0; i < HALVES; i++) {
        work->halves[i].x = work->number * 0x40 - 0x60;
        work->halves[i].y = i * 0x20 + FALL_FROM - higher;
        work->halves[i].frame = i + FIRST_PICTURE + work->number * PICTURES_EACH;
        work->halves[i].scale_x = SCALE_FULL;
        work->halves[i].scale_y = SCALE_FULL;
        work->halves[i].bright = ALPHA_FULL;
        work->halves[i].turn = 0;
        work->halves[i].palette = 0;
        work->halves[i].flip = 0;
        work->halves[i].sheet = sheet;
    }
    work->step = NUMBER_FALLS;
    work->wait = 0;
    work->pointed_last = scene->count;
    work->frame = 0;
    work->timer = 0;
    TaskSetStep(CountNumberUpdate);
}

/*
 * WHAT IT DOES: Draws a number's two halves, and names it as what can be tapped while the number is chosen.
 * Entry: the task. Exit: nothing.
 */
static void CountNumberDraw(CountNumber *work) {
    CountScene *scene;
    s32 i;

    scene = SceneMemory();
    for (i = 0; i < HALVES; i++) {
        DrawAdd(VIEW_SPRITES, 0, SheetSpriteDrawScaledLit, &work->halves[i]);
    }
    if (scene->state == STATE_CHOOSING && work->number < scene->pads) {
        if (TapColumn(VIEW_SPRITES, work->halves[0].x - NUMBER_SIZE / 2, -0xC - NUMBER_SIZE / 2, NUMBER_SIZE, NUMBER_SIZE, work->number,
                      scene->count, TAP_A)) {
            scene->count = work->number;
        }
    }
}

/*
 * WHAT IT DOES: Puts a sign in a place at once.
 * Entry: the sign, the place. Exit: nothing.
 */
static void CountSignPut(Sprite *sign, s16 x, s16 y) {
    if (sign->x != x || sign->y != y) {
        sign->x = x;
        sign->y = y;
        DrawCut(sign);
    }
}

/*
 * @routine 840B01B8 CountNumberUpdate
 * WHAT IT DOES: Moves and draws one of the numbers.
 * HOW: It falls to its place, waits for the view and three steps more. From then on the number pointed at turns at full size and the others
 *   are small and half seen through; when it is chosen its colours change by the scene's counter.
 *   On the choice the console's game set back a picture behind the two halves, which nothing looks at: a mistake that is left out.
 * Entry: the task. Exit: nothing.
 */
void CountNumberUpdate(CountNumber *work) {
    CountScene *scene;
    s32 i;
    s16 height;

    scene = SceneMemory();
    if (work->step == NUMBER_FALLS) {
        for (i = 0; i < HALVES; i++) {
            work->halves[i].y += TickPart(work->fall);
        }
        if (TickLast() && work->halves[0].y == FALL_TO) {
            work->step = NUMBER_WAITS_FOR_VIEW;
        }
        CountNumberDraw(work);
        return;
    }
    if (!TickWhole()) {
        CountNumberDraw(work);
        return;
    }
    switch (work->step) {
    case NUMBER_WAITS_FOR_VIEW:
        if (ViewFadeLeft(&scene->view) == 0) {
            work->step = NUMBER_RESTS;
        }
        break;
    case NUMBER_RESTS:
        work->wait++;
        if (work->wait == 3) {
            work->step = NUMBER_TURNS;
        }
        break;
    case NUMBER_TURNS:
        if (scene->count != work->pointed_last) {
            work->pointed_last = scene->count;
            work->frame = 0;
            work->timer = 0;
            for (i = 0; i < HALVES; i++) {
                DrawCut(&work->halves[i]);
            }
        } else {
            work->timer = (work->timer + 1) & 3;
            if (work->timer == 0) {
                work->frame = (work->frame + 1) & 3;
            }
        }
        if (scene->count != work->number) {
            for (i = 0; i < HALVES; i++) {
                work->halves[i].scale_x = SCALE_SMALL;
                work->halves[i].scale_y = SCALE_SMALL;
                work->halves[i].bright = ALPHA_HALF;
                height = HEIGHT_AT(work->halves[i].scale_y);
                work->halves[i].y = i * height - 0xC;
                work->halves[i].y -= height / 2;
                work->halves[i].frame = i + FIRST_PICTURE + work->number * PICTURES_EACH;
            }
        } else {
            for (i = 0; i < HALVES; i++) {
                work->halves[i].scale_x = SCALE_FULL;
                work->halves[i].scale_y = SCALE_FULL;
                work->halves[i].bright = ALPHA_FULL;
                height = HEIGHT_AT(work->halves[i].scale_y);
                work->halves[i].y = i * height - 0xC;
                work->halves[i].y -= height / 2;
                work->halves[i].frame = i + FIRST_PICTURE + work->number * PICTURES_EACH;
                work->halves[i].frame += count_number_frames[work->frame] * 2;
            }
        }
        if (scene->state == STATE_CHOSEN) {
            work->step = NUMBER_CHOSEN;
            if (work->number == (u8)scene->count) {
                work->frame = 0;
                work->timer = 0;
            }
        }
        break;
    case NUMBER_CHOSEN:
        if (work->number == scene->count) {
            for (i = 0; i < HALVES; i++) {
                if (scene->timer & 1) {
                    work->halves[i].palette = 0xFF;
                } else {
                    work->halves[i].palette = 0;
                }
            }
        }
        if (scene->state == STATE_CHOOSING) {
            work->step = NUMBER_TURNS;
        }
        break;
    }
    CountNumberDraw(work);
}

/*
 * @routine 840B0520 CountNumberEnd
 * WHAT IT DOES: Gives a number's pictures back.
 * HOW: Called when the task ends.
 * Entry: the task. Exit: nothing.
 */
void CountNumberEnd(CountNumber *work) {
    work->halves[0].sheet = BlockFree(work->halves[0].sheet);
}

/*
 * @routine 840B054C CountCornersStart
 * WHAT IT DOES: Makes the four corners round the numbers.
 * HOW: Two pictures, each used twice, the second time turned about. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the task. Exit: nothing.
 */
void CountCornersStart(CountCorners *work) {
    const SpriteSheet *sheet;
    s32 i;

    if (!TickLast()) {
        return;
    }
    sheet = LoadPacked(FILE_PLAYER_COUNT_PICTURES);
    TaskSetEnd(CountCornersEnd);
    for (i = 0; i < CORNERS; i++) {
        work->corners[i].x = count_corner_places[i * 2];
        work->corners[i].y = count_corner_places[i * 2 + 1];
        work->corners[i].frame = i / 2;
        work->corners[i].palette = 0;
        work->corners[i].flip = i & 1;
        work->corners[i].bright = ALPHA_FULL;
        work->corners[i].sheet = sheet;
    }
    TaskSetStep(CountCornersDraw);
}

/*
 * @routine 840B0610 CountCornersDraw
 * WHAT IT DOES: Draws the four corners.
 * HOW: Puts each on the list of the sprites' view.
 * Entry: the task. Exit: nothing.
 */
void CountCornersDraw(CountCorners *work) {
    s32 i;

    for (i = 0; i < CORNERS; i++) {
        DrawAdd(VIEW_SPRITES, 0, SheetSpriteDrawLit, &work->corners[i]);
    }
}

/*
 * @routine 840B0664 CountCornersEnd
 * WHAT IT DOES: Gives the corners' pictures back.
 * HOW: Called when the task ends.
 * Entry: the task. Exit: nothing.
 */
void CountCornersEnd(CountCorners *work) {
    work->corners[0].sheet = BlockFree(work->corners[0].sheet);
}

/*
 * @routine 840B0690 CountLineStart
 * WHAT IT DOES: Makes the line over the numbers.
 * HOW: Picture 6 of the sheet; the steps after choose between it and 7. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the task. Exit: nothing.
 */
void CountLineStart(Sprite *work) {
    const SpriteSheet *sheet;

    if (!TickLast()) {
        return;
    }
    sheet = LoadPacked(FILE_PLAYER_COUNT_PICTURES);
    TaskSetEnd(CountSignEnd);
    work->x = -0x60;
    work->y = -0x50;
    work->frame = 6;
    work->sheet = sheet;
    TaskSetStep(CountLineDraw);
}

/*
 * @routine 840B070C CountLineDraw
 * WHAT IT DOES: Draws the line over the numbers.
 * HOW: The scene's state picks which of the two, and its place.
 * Entry: the task. Exit: nothing.
 */
void CountLineDraw(Sprite *work) {
    CountScene *scene;

    scene = SceneMemory();
    if (scene->state == STATE_MARKED) {
        CountSignPut(work, -0x50, work->y);
        work->frame = 7;
        TapButton(VIEW_SPRITES, work->x, work->y - 8, LINE_WIDTH, LINE_TALL, TAP_A);
    } else {
        CountSignPut(work, -0x60, work->y);
        work->frame = 6;
    }
    DrawAdd(VIEW_SPRITES, 0, SheetSpriteDraw, work);
}

/*
 * @routine 840B0774 CountSignEnd
 * WHAT IT DOES: Gives the picture of the line, or of the sign at the number, back.
 * HOW: Called when either task ends.
 * Entry: the task. Exit: nothing.
 */
void CountSignEnd(Sprite *work) {
    work->sheet = BlockFree(work->sheet);
}

/*
 * @routine 840B07A0 CountSignStart
 * WHAT IT DOES: Makes the sign that goes with the number pointed at.
 * HOW: Loads its pictures; the steps after place it. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the task. Exit: nothing.
 */
void CountSignStart(Sprite *work) {
    const SpriteSheet *sheet;

    if (!TickLast()) {
        return;
    }
    sheet = LoadPacked(FILE_PLAYER_COUNT_PICTURES);
    TaskSetEnd(CountSignEnd);
    work->sheet = sheet;
    TaskSetStep(CountSignDraw);
}

/*
 * @routine 840B0804 CountSignDraw
 * WHAT IT DOES: Draws the sign that goes with the number pointed at.
 * HOW: Each number has its place and its picture.
 * Entry: the task. Exit: nothing.
 */
void CountSignDraw(Sprite *work) {
    CountScene *scene;

    scene = SceneMemory();
    CountSignPut(work, count_sign_places[scene->count].x, count_sign_places[scene->count].y);
    work->frame = scene->count + 2;
    DrawAdd(VIEW_SPRITES, 7, SheetSpriteDraw, work);
}

/*
 * @routine 840B087C CountSpriteEndUnused
 * WHAT IT DOES: Gives a sprite's picture back. Nothing is known to reach it.
 * HOW: As the others of its kind.
 * Entry: the task. Exit: nothing.
 */
void CountSpriteEndUnused(Sprite *work) {
    work->sheet = BlockFree(work->sheet);
}

/*
 * @routine 840B08A8 CountAskedSignStart
 * WHAT IT DOES: Makes the sign shown while the scene is in STATE_ASKED.
 * HOW: Loads its picture, from the sheet the choice of the riders uses too. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the task. Exit: nothing.
 */
void CountAskedSignStart(Sprite *work) {
    const SpriteSheet *sheet;

    if (!TickLast()) {
        return;
    }
    sheet = LoadPacked(FILE_WINDOW_MARKS);
    TaskSetEnd(CountAskedSignEnd);
    work->x = -0x2C;
    work->y = -0x14;
    work->frame = 0xD;
    work->sheet = sheet;
    TaskSetStep(CountAskedSignDraw);
}

/*
 * @routine 840B0920 CountAskedSignDraw
 * WHAT IT DOES: Draws that sign.
 * HOW: Looks at the scene's state in each tick.
 * Entry: the task. Exit: nothing.
 */
void CountAskedSignDraw(Sprite *work) {
    CountScene *scene;

    scene = SceneMemory();
    if (scene->state == STATE_ASKED) {
        DrawAdd(VIEW_SPRITES, 7, SheetSpriteDraw, work);
        TapButton(VIEW_SPRITES, work->x, work->y, SIGN_WIDTH, SIGN_HEIGHT, TAP_A);
    }
}

/*
 * @routine 840B0968 CountAskedSignEnd
 * WHAT IT DOES: Gives that sign's picture back.
 * HOW: Called when the task ends.
 * Entry: the task. Exit: nothing.
 */
void CountAskedSignEnd(Sprite *work) {
    work->sheet = BlockFree(work->sheet);
}
