/* The screen where the number of players is chosen: the numbers that drop in and
 * the signs around them. */
#include "sbk2.h"

#define HALVES 2               /* a number is two pictures, one over the other */
#define SCALE_FULL 0x400
#define SCALE_SMALL 0x500      /* a number not pointed at is drawn smaller */
#define HEIGHT_AT(scale) (0x20 * SCALE_FULL / (scale))
#define FIRST_PICTURE 8
#define PICTURES_EACH 6
#define CORNERS 4
#define ALPHA_FULL 0xFF
#define ALPHA_HALF 0x80

enum { VIEW_SPRITES = 8 };
/* CountScene.state */
enum { STATE_CHOOSING = 0, STATE_CHOSEN = 1, STATE_ASKED = 2, STATE_MARKED = 10 };
/* CountNumber.step */
enum { NUMBER_FALLS = 0, NUMBER_WAITS_FOR_VIEW = 1, NUMBER_RESTS = 2, NUMBER_TURNS = 3, NUMBER_CHOSEN = 4 };

/* the memory of the scene, as far as it is used here */
typedef struct CountScene {
    /* 0x000 */ u8 pad000[0x1E0];
    /* 0x1E0 */ u16 blink;
    /* 0x1E2 */ u16 pointed; /* the number pointed at, from 0 */
    /* 0x1E4 */ u8 pad1E4[2];
    /* 0x1E6 */ u8 state;
} CountScene;

/* a picture on the screen */
typedef struct Sprite {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ void *sheet;
    /* 0x08 */ u16 picture;
    /* 0x0A */ s16 alpha;
    /* 0x0C */ u8 flip;
    /* 0x0D */ u8 palette;
} Sprite; /* 0x10 */

/* the same with a size and a turn; twice the scale is half the size */
typedef struct ScaledSprite {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ void *sheet;
    /* 0x08 */ u16 picture;
    /* 0x0A */ u16 scale_x;
    /* 0x0C */ u16 scale_y;
    /* 0x0E */ s16 turn;
    /* 0x10 */ s16 alpha;
    /* 0x12 */ u8 flip;
    /* 0x13 */ u8 palette;
} ScaledSprite; /* 0x14 */

/* the task of one of the numbers */
typedef struct CountNumber {
    /* 0x00 */ ScaledSprite halves[HALVES];
    /* 0x28 */ u8 frame;
    /* 0x29 */ u8 timer;
    /* 0x2A */ u8 pointed_last;
    /* 0x2B */ u8 number;
    /* 0x2C */ u8 step;
    /* 0x2D */ u8 wait;
} CountNumber;

typedef struct Spot {
    s16 x;
    s16 y;
} Spot;

extern u16 count_number_frames[];  /* the pictures a number turns through */
extern s16 count_corner_places[]; /* where the four corners lie */
extern Spot count_sign_places[]; /* where the sign for each number lies */
extern u8 player_count_pictures_file[], player_count_pictures_file_end[], window_marks_sheet[], window_marks_sheet_end[]; /* files in the ROM */

void DrawAdd(u16 view, s32 priority, void (*draw)(), void *of);
s32 ViewFadeLeft();
void SheetSpriteDraw();
void SheetSpriteDrawScaledLit();
void SheetSpriteDrawLit();
void CountNumberUpdate();
void CountNumberEnd();
void CountCornersDraw();
void CountCornersEnd();
void CountLineDraw();
void CountSignEnd();
void CountSignDraw();
void CountAskedSignDraw();
void CountAskedSignEnd();

/*
 * @routine 840B00C0 CountNumberStart
 * WHAT IT DOES: Makes one of the numbers, above its place.
 * HOW: Two pictures one over the other, 0x40 dots from number to number.
 * Entry: the task, with the number. Exit: nothing.
 */
void CountNumberStart(CountNumber *work) {
    CountScene *scene;
    void *sheet;
    s32 i;

    scene = SceneMemory();
    sheet = LoadPacked(player_count_pictures_file, player_count_pictures_file_end, 0xEEE8);
    TaskSetEnd(CountNumberEnd);
    for (i = 0; i < HALVES; i++) {
        work->halves[i].x = work->number * 0x40 - 0x60;
        work->halves[i].y = i * 0x20 - 0x9C;
        work->halves[i].picture = i + FIRST_PICTURE + work->number * PICTURES_EACH;
        work->halves[i].scale_x = SCALE_FULL;
        work->halves[i].scale_y = SCALE_FULL;
        work->halves[i].alpha = ALPHA_FULL;
        work->halves[i].turn = 0;
        work->halves[i].palette = 0;
        work->halves[i].flip = 0;
        work->halves[i].sheet = sheet;
    }
    work->step = NUMBER_FALLS;
    work->wait = 0;
    work->pointed_last = scene->pointed;
    work->frame = 0;
    work->timer = 0;
    TaskSetStep(CountNumberUpdate);
}

/*
 * @routine 840B01B8 CountNumberUpdate
 * WHAT IT DOES: Moves and draws one of the numbers.
 * HOW: It falls to its place, waits for the view and three frames more. From then on the number pointed at turns at full size and the others
 *   are small and half seen through; when it is chosen its colours change by the scene's counter. On the choice the picture of the
 *   pointed number is set back with the loop's counter already past the end, so that the store lands behind the two halves: a mistake
 *   of the original.
 * Entry: the task. Exit: nothing.
 */
void CountNumberUpdate(CountNumber *work) {
    CountScene *scene;
    s32 i;
    s16 height;

    scene = SceneMemory();
    switch (work->step) {
    case NUMBER_FALLS:
        for (i = 0; i < HALVES; i++) {
            work->halves[i].y += 0x10;
        }
        if (work->halves[0].y == -0x1C) {
            work->step = NUMBER_WAITS_FOR_VIEW;
        }
        break;
    case NUMBER_WAITS_FOR_VIEW:
        if (ViewFadeLeft(scene) == 0) {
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
        if (scene->pointed != work->pointed_last) {
            work->pointed_last = scene->pointed;
            work->frame = 0;
            work->timer = 0;
        } else {
            work->timer = (work->timer + 1) & 3;
            if (work->timer == 0) {
                work->frame = (work->frame + 1) & 3;
            }
        }
        if (scene->pointed != work->number) {
            for (i = 0; i < HALVES; i++) {
                work->halves[i].scale_x = SCALE_SMALL;
                work->halves[i].scale_y = SCALE_SMALL;
                work->halves[i].alpha = ALPHA_HALF;
                height = HEIGHT_AT(work->halves[i].scale_y);
                work->halves[i].y = i * height - 0xC;
                work->halves[i].y -= height / 2;
                work->halves[i].picture = i + FIRST_PICTURE + work->number * PICTURES_EACH;
            }
        } else {
            for (i = 0; i < HALVES; i++) {
                work->halves[i].scale_x = SCALE_FULL;
                work->halves[i].scale_y = SCALE_FULL;
                work->halves[i].alpha = ALPHA_FULL;
                height = HEIGHT_AT(work->halves[i].scale_y);
                work->halves[i].y = i * height - 0xC;
                work->halves[i].y -= height / 2;
                work->halves[i].picture = i + FIRST_PICTURE + work->number * PICTURES_EACH;
                work->halves[i].picture += count_number_frames[work->frame] * 2;
            }
        }
        if (scene->state == STATE_CHOSEN) {
            work->step = NUMBER_CHOSEN;
            if (work->number == (u8)scene->pointed) {
                work->halves[i].picture = i + FIRST_PICTURE + work->number * PICTURES_EACH;
                work->frame = 0;
                work->timer = 0;
            }
        }
        break;
    case NUMBER_CHOSEN:
        if (work->number == scene->pointed) {
            for (i = 0; i < HALVES; i++) {
                if (scene->blink & 1) {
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
    for (i = 0; i < HALVES; i++) {
        DrawAdd(VIEW_SPRITES, 0, SheetSpriteDrawScaledLit, &work->halves[i]);
    }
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
 * WHAT IT DOES: Makes the four corners of the frame.
 * HOW: Two pictures, each used twice, the second time turned about.
 * Entry: the task. Exit: nothing.
 */
void CountCornersStart(Sprite *work) {
    void *sheet;
    s32 i;

    SceneMemory();
    sheet = LoadPacked(player_count_pictures_file, player_count_pictures_file_end, 0xEEE8);
    TaskSetEnd(CountCornersEnd);
    for (i = 0; i < CORNERS; i++) {
        work[i].x = count_corner_places[i * 2];
        work[i].y = count_corner_places[i * 2 + 1];
        work[i].picture = i / 2;
        work[i].palette = 0;
        work[i].flip = i & 1;
        work[i].alpha = ALPHA_FULL;
        work[i].sheet = sheet;
    }
    TaskSetStep(CountCornersDraw);
}

/*
 * @routine 840B0610 CountCornersDraw
 * WHAT IT DOES: Draws the four corners.
 * HOW: Puts each on the list of the sprites' view.
 * Entry: the task. Exit: nothing.
 */
void CountCornersDraw(Sprite *work) {
    s32 i;

    for (i = 0; i < CORNERS; i++) {
        DrawAdd(VIEW_SPRITES, 0, SheetSpriteDrawLit, &work[i]);
    }
}

/*
 * @routine 840B0664 CountCornersEnd
 * WHAT IT DOES: Gives the corners' pictures back.
 * HOW: Called when the task ends.
 * Entry: the task. Exit: nothing.
 */
void CountCornersEnd(Sprite *work) {
    work->sheet = BlockFree(work->sheet);
}

/*
 * @routine 840B0690 CountLineStart
 * WHAT IT DOES: Makes the line over the numbers.
 * HOW: Picture 6 of the sheet; the frames after choose between it and 7.
 * Entry: the task. Exit: nothing.
 */
void CountLineStart(Sprite *work) {
    void *sheet;

    SceneMemory();
    sheet = LoadPacked(player_count_pictures_file, player_count_pictures_file_end, 0xEEE8);
    TaskSetEnd(CountSignEnd);
    work->x = -0x60;
    work->y = -0x50;
    work->picture = 6;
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
        work->x = -0x50;
        work->picture = 7;
    } else {
        work->x = -0x60;
        work->picture = 6;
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
 * HOW: Loads its pictures; the frames after place it.
 * Entry: the task. Exit: nothing.
 */
void CountSignStart(Sprite *work) {
    void *sheet;

    SceneMemory();
    sheet = LoadPacked(player_count_pictures_file, player_count_pictures_file_end, 0xEEE8);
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
    Spot unused;
    CountScene *scene;

    scene = SceneMemory();
    work->x = count_sign_places[scene->pointed].x;
    work->y = count_sign_places[scene->pointed].y;
    work->picture = scene->pointed + 2;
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
 * HOW: Loads its picture, from the sheet the choice of the riders uses too.
 * Entry: the task. Exit: nothing.
 */
void CountAskedSignStart(Sprite *work) {
    void *sheet;

    sheet = LoadPacked(window_marks_sheet, window_marks_sheet_end, 0x1B48);
    TaskSetEnd(CountAskedSignEnd);
    work->x = -0x2C;
    work->y = -0x14;
    work->picture = 0xD;
    work->sheet = sheet;
    TaskSetStep(CountAskedSignDraw);
}

/*
 * @routine 840B0920 CountAskedSignDraw
 * WHAT IT DOES: Draws that sign.
 * HOW: Looks at the scene's state in each frame.
 * Entry: the task. Exit: nothing.
 */
void CountAskedSignDraw(Sprite *work) {
    CountScene *scene;

    scene = SceneMemory();
    if (scene->state == STATE_ASKED) {
        DrawAdd(VIEW_SPRITES, 7, SheetSpriteDraw, work);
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
