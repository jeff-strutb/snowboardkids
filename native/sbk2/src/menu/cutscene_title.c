/* The title a cutscene may begin with: a picture of six strips and one or two
 * lines of small print, faded in, held and faded out. */
#include "sbk2.h"

#define TITLES 16
#define STRIPS 6
#define FADE_STEP 10

enum { TITLE_FADE_IN = 0, TITLE_HOLD = 1, TITLE_FADE_OUT = 2 };

typedef struct TitleFile {
    PackedFile file;        /* its pictures; none: there is no such title */
    s8 lines;               /* 0: one line below the strips, 1: two */
} TitleFile;

typedef struct Title {
    s8 state;
    s8 number;
    s16 hold;               /* steps it is still held */
    s32 view;
    const SpriteSheet *sheet;
    ScaledSprite sprites[STRIPS + 2];
    s16 alpha;
} Title;
TASK_FITS(Title);

extern const TitleFile cutscene_titles[TITLES];

/*
 * @routine 860B4680 CutsceneTitleLoad
 * WHAT IT DOES: Loads the pictures of a title. Nothing is known to reach it.
 * HOW: Looks the file up in the table and unpacks it.
 * Entry: the title's number. Exit: the pictures, or NULL when there are none.
 */
const SpriteSheet *CutsceneTitleLoad(s8 number) {
    if (number < TITLES && cutscene_titles[number].file.file != FILE_NONE) {
        return LoadPacked(cutscene_titles[number].file.file);
    }
    return NULL;
}

/*
 * @routine 860B46E0 CutsceneTitleShow
 * WHAT IT DOES: Shows a title over a cutscene.
 * HOW: Makes the task when there is a title of that number and time to show it.
 * Entry: the view, the title's number, how many steps to hold it. Exit: nothing.
 */
void CutsceneTitleShow(s32 view, s8 number, s16 hold) {
    Title *title;

    if (hold == 0) {
        return;
    }
    if (number < TITLES && cutscene_titles[number].file.file != FILE_NONE) {
        title = TaskStart(CutsceneTitleInit, 1, 0, 0x64);
        if (title != NULL) {
            title->state = TITLE_FADE_IN;
            title->number = number;
            title->hold = hold;
            title->view = view;
            title->alpha = 0xFF;
        }
    }
}

/*
 * WHAT IT DOES: Makes one picture of a title.
 * Entry: the title, the picture, its height. Exit: nothing.
 */
static void PicturePlace(Title *title, s32 number, s16 y) {
    ScaledSprite *sprite;

    sprite = &title->sprites[number];
    sprite->x = 0;
    sprite->y = y;
    sprite->sheet = title->sheet;
    sprite->frame = number;
    sprite->scale_x = 0x400;
    sprite->scale_y = 0x400;
    sprite->turn = 0;
    sprite->bright = 0xFF;
    sprite->flip = 0;
    sprite->palette = 0;
    sprite->alpha = 0;
}

/*
 * @routine 860B477C CutsceneTitleInit
 * WHAT IT DOES: Sets a title up: loads its pictures and places them.
 * HOW: Six strips one over the other, and one or two more below as the table says.
 * Entry: the title. Exit: nothing.
 */
void CutsceneTitleInit(Title *title) {
    const TitleFile *file;
    s32 i;

    file = &cutscene_titles[title->number];
    title->sheet = LoadPacked(file->file.file);
    for (i = 0; i < STRIPS; i++) {
        PicturePlace(title, i, i * 16 - 0x50);
    }
    switch (file->lines) {
    case 0:
        PicturePlace(title, STRIPS, -0x20);
        break;
    case 1:
        PicturePlace(title, STRIPS, -0x28);
        PicturePlace(title, STRIPS + 1, -0x16);
        break;
    }
    title->alpha = 0;
    TaskSetEnd(CutsceneTitleFree);
    TaskSetStep(CutsceneTitleUpdate);
}

/*
 * WHAT IT DOES: Draws one picture of a title as faded as the title is.
 * Entry: the title, the picture. Exit: nothing.
 */
static void PictureDraw(Title *title, s32 number) {
    title->sprites[number].alpha = title->alpha;
    DrawAdd(title->view, 0, SheetSpriteDrawScaledFaded, &title->sprites[number]);
}

/*
 * @routine 860B4914 CutsceneTitleUpdate
 * WHAT IT DOES: Fades a title in, holds it, fades it out, and draws it.
 * HOW: Its alpha goes up and down by 10 a step. The task ends when it is out.
 * Entry: the title. Exit: nothing.
 */
void CutsceneTitleUpdate(Title *title) {
    s32 i;

    switch (title->state) {
    case TITLE_FADE_IN:
        title->alpha += TickPart(FADE_STEP);
        if (title->alpha >= 0xFF) {
            title->alpha = 0xFF;
            if (TickLast()) {
                title->state = TITLE_HOLD;
            }
        }
        break;
    case TITLE_HOLD:
        if (TickLast()) {
            title->hold--;
            if (title->hold < 0) {
                title->state = TITLE_FADE_OUT;
            }
        }
        break;
    case TITLE_FADE_OUT:
        title->alpha -= TickPart(FADE_STEP);
        if (title->alpha <= 0) {
            TaskEnd();
            return;
        }
        break;
    }
    switch (cutscene_titles[title->number].lines) {
    case 0:
        PictureDraw(title, STRIPS);
        break;
    case 1:
        PictureDraw(title, STRIPS);
        PictureDraw(title, STRIPS + 1);
        break;
    }
    for (i = 0; i < STRIPS; i++) {
        PictureDraw(title, i);
    }
}

/*
 * @routine 860B4ACC CutsceneTitleFree
 * WHAT IT DOES: Gives a title's pictures back when its task ends.
 * HOW: Frees the sheet.
 * Entry: the title. Exit: nothing.
 */
void CutsceneTitleFree(Title *title) {
    BlockFree(title->sheet);
}
