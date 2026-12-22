/* The title a cutscene may begin with: a picture of six strips and one or two
 * lines of small print, faded in, held and faded out. */
#include "sbk2.h"

/* A picture of a sheet on the screen, as SheetSpriteDrawScaledFaded draws it. */
typedef struct Sprite {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ void *sheet;
    /* 0x08 */ s16 picture;
    /* 0x0A */ s16 scale_x;
    /* 0x0C */ s16 scale_y;
    /* 0x0E */ s16 turn;
    /* 0x10 */ s16 bright;
    /* 0x12 */ u8 flip;
    /* 0x13 */ u8 palette;
    /* 0x14 */ u8 alpha;
    /* 0x15 */ u8 pad15[3];
} Sprite; /* 0x18 */

#define TITLES 16
#define STRIPS 6
#define FADE_STEP 10

enum { TITLE_FADE_IN = 0, TITLE_HOLD = 1, TITLE_FADE_OUT = 2 };

typedef struct TitleFile {
    /* 0x0 */ s32 start;
    /* 0x4 */ s32 end;
    /* 0x8 */ s32 size;
    /* 0xC */ s8 lines;  /* 0: one line below the strips, 1: two */
} TitleFile;

typedef struct Title {
    /* 0x00 */ s8 state;
    /* 0x01 */ s8 number;
    /* 0x02 */ s16 hold;
    /* 0x04 */ s32 view;
    /* 0x08 */ void *sheet;
    /* 0x0C */ Sprite sprites[9];
    /* 0xE4 */ s16 alpha;
} Title;

extern TitleFile cutscene_titles[TITLES];

void SheetSpriteDrawScaledFaded();
void TaskSetStep();
void TaskSetEnd();
void TaskEnd();
void *TaskStart();
void DrawAdd(u16 view, s32 order, void (*draw)(), void *what);
void CutsceneTitleInit(Title *title);
void CutsceneTitleUpdate(Title *title);
void CutsceneTitleFree(Title *title);

/*
 * @routine 860B4680 CutsceneTitleLoad
 * WHAT IT DOES: Loads the pictures of a title. Nothing is known to reach it.
 * HOW: Looks the file up in the table and unpacks it.
 * Entry: the title's number. Exit: the pictures, or NULL when there are none.
 */
void *CutsceneTitleLoad(s8 number) {
    TitleFile *file;

    if (number < TITLES) {
        file = &cutscene_titles[number];
        if (cutscene_titles[number].start != 0) {
            return LoadPacked(file->start, file->end, file->size);
        }
    }
    return NULL;
}

/*
 * @routine 860B46E0 CutsceneTitleShow
 * WHAT IT DOES: Shows a title over a cutscene.
 * HOW: Makes the task when there is a title of that number and time to show it.
 * Entry: the view, the title's number, how many frames to hold it. Exit: nothing.
 */
void CutsceneTitleShow(s32 view, s8 number, s16 hold) {
    Title *title;

    if (hold == 0) {
        return;
    }
    if (number < TITLES && cutscene_titles[number].start != 0) {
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
 * @routine 860B477C CutsceneTitleInit
 * WHAT IT DOES: Sets a title up: loads its pictures and places them.
 * HOW: Six strips one over the other, and one or two more below as the table says.
 * Entry: the title. Exit: nothing.
 */
void CutsceneTitleInit(Title *title) {
    s32 i;
    TitleFile *file;

    file = &cutscene_titles[title->number];
    title->sheet = LoadPacked(file->start, file->end, file->size);
    for (i = 0; i < STRIPS; i++) {
        title->sprites[i].x = 0;
        title->sprites[i].y = i * 16 - 0x50;
        title->sprites[i].sheet = title->sheet;
        title->sprites[i].picture = i;
        title->sprites[i].scale_x = title->sprites[i].scale_y = 0x400;
        title->sprites[i].turn = 0;
        title->sprites[i].bright = 0xFF;
        title->sprites[i].flip = 0;
        title->sprites[i].palette = 0;
        title->sprites[i].alpha = 0;
    }
    switch (file->lines) {
    case 0:
        title->sprites[6].x = 0;
        title->sprites[6].y = -0x20;
        title->sprites[6].sheet = title->sheet;
        title->sprites[6].picture = 6;
        title->sprites[6].scale_x = title->sprites[6].scale_y = 0x400;
        title->sprites[6].turn = 0;
        title->sprites[6].bright = 0xFF;
        title->sprites[6].flip = 0;
        title->sprites[6].palette = 0;
        title->sprites[6].alpha = 0;
        break;
    case 1:
        title->sprites[6].x = 0;
        title->sprites[6].y = -0x28;
        title->sprites[6].sheet = title->sheet;
        title->sprites[6].picture = 6;
        title->sprites[6].scale_x = title->sprites[6].scale_y = 0x400;
        title->sprites[6].turn = 0;
        title->sprites[6].bright = 0xFF;
        title->sprites[6].flip = 0;
        title->sprites[6].palette = 0;
        title->sprites[6].alpha = 0;
        title->sprites[7].x = 0;
        title->sprites[7].y = -0x16;
        title->sprites[7].sheet = title->sheet;
        title->sprites[7].picture = 7;
        title->sprites[7].scale_x = title->sprites[7].scale_y = 0x400;
        title->sprites[7].turn = 0;
        title->sprites[7].bright = 0xFF;
        title->sprites[7].flip = 0;
        title->sprites[7].palette = 0;
        title->sprites[7].alpha = 0;
        break;
    }
    title->alpha = 0;
    TaskSetEnd(CutsceneTitleFree);
    TaskSetStep(CutsceneTitleUpdate);
}

/*
 * @routine 860B4914 CutsceneTitleUpdate
 * WHAT IT DOES: Fades a title in, holds it, fades it out, and draws it.
 * HOW: Its alpha goes up and down by 10 a frame. The task ends when it is out.
 * Entry: the title. Exit: nothing.
 */
void CutsceneTitleUpdate(Title *title) {
    s32 i;
    TitleFile *file;

    file = &cutscene_titles[title->number];
    switch (title->state) {
    case TITLE_FADE_IN:
        title->alpha += FADE_STEP;
        if (title->alpha >= 0xFF) {
            title->alpha = 0xFF;
            title->state = TITLE_HOLD;
        }
        break;
    case TITLE_HOLD:
        title->hold--;
        if (title->hold < 0) {
            title->state = TITLE_FADE_OUT;
        }
        break;
    case TITLE_FADE_OUT:
        title->alpha -= FADE_STEP;
        if (title->alpha <= 0) {
            TaskEnd();
            return;
        }
        break;
    }
    switch (file->lines) {
    case 0:
        title->sprites[6].alpha = title->alpha;
        DrawAdd(title->view, 0, SheetSpriteDrawScaledFaded, &title->sprites[6]);
        break;
    case 1:
        title->sprites[6].alpha = title->alpha;
        DrawAdd(title->view, 0, SheetSpriteDrawScaledFaded, &title->sprites[6]);
        title->sprites[7].alpha = title->alpha;
        DrawAdd(title->view, 0, SheetSpriteDrawScaledFaded, &title->sprites[7]);
        break;
    }
    for (i = 0; i < STRIPS; i++) {
        title->sprites[i].alpha = title->alpha;
        DrawAdd(title->view, 0, SheetSpriteDrawScaledFaded, &title->sprites[i]);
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
