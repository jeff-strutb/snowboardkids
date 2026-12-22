/* The little window that asks for how many laps a course is raced. */
#include "sbk2.h"

#define COURSE_CONFIRM 2 /* the scene's states */
#define COURSE_LAPS 3
#define TEXT_END 0xFFFF

typedef struct View {
    /* 0x000 */ u8 pad000[0xDA];
    /* 0x0DA */ u16 id;
    /* 0x0DC */ u8 pad0DC[0xFC];
} View; /* 0x1D8 */

/* the course scene, as far as it is read here */
typedef struct CourseSelect {
    /* 0x000 */ View views[6];
    /* 0xB10 */ u8 padB10[0x1C];
    /* 0xB2C */ s8 cursor;
    /* 0xB2D */ u8 padB2D[2];
    /* 0xB2F */ u8 state;
    /* 0xB30 */ u8 course;
    /* 0xB31 */ u8 old_course;
    /* 0xB32 */ u8 direction;
    /* 0xB33 */ u8 courses[16];
    /* 0xB43 */ u8 padB43[2];
    /* 0xB45 */ u8 single;    /* only one course, with a page about it */
    /* 0xB46 */ u8 laps;
    /* 0xB47 */ u8 pose;      /* what the rider on the page shall do */
} CourseSelect;

typedef struct FadedSprite {
    /* 0x0 */ s16 x;
    /* 0x2 */ s16 y;
    /* 0x4 */ void *sheet;
    /* 0x8 */ u16 frame;
    /* 0xA */ u16 alpha;
    /* 0xC */ u8 unkC;
    /* 0xD */ u8 unkD;
} FadedSprite; /* 0x10 */

typedef struct TextBox {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ u16 *text;
    /* 0x08 */ void *letters;
    /* 0x0C */ u16 light;
    /* 0x0E */ u16 alpha;
    /* 0x10 */ u8 palette;
} TextBox; /* 0x14 */

typedef struct LapsWindow {
    /* 0x00 */ FadedSprite arrows[2];
    /* 0x20 */ u8 pad20[0xC];
    /* 0x2C */ TextBox title;
    /* 0x40 */ TextBox number;
    /* 0x54 */ void *frame;
    /* 0x58 */ u16 digits[4];
    /* 0x60 */ u8 blink;
} LapsWindow;

extern u16 laps_window_title[]; /* the window's title */
extern u8 shop_letters_sheet[], shop_letters_sheet_end[];

s16 MessageWidth(u16 *text);
void SheetSpriteDrawLit();
void LettersDrawLine();
void *LettersLoad();
void *CourseThingsLoadFirstSmall();
void TaskSetStep();
void TaskSetEnd();
void WindowFrameDraw(void *frame, s16 x, s16 y, s16 width, s16 height, u8 shade, u8 light, u8 alpha, u8 view, u8 order);
void DrawAdd(u16 view, s32 order, void (*draw)(), void *what);
void LapsWindowDraw(LapsWindow *self);
void LapsWindowEnd(LapsWindow *self);

/*
 * @routine 800218AC LapsWindowInit
 * WHAT IT DOES: Sets the window up.
 * HOW: The title stands in the middle by its width; the number is a text of one digit between two arrows.
 * Entry: the task's work. Exit: nothing.
 */
void LapsWindowInit(LapsWindow *self) {
    CourseSelect *scene;
    void *letters;
    void *sheet;
    s32 i;

    scene = SceneMemory();
    letters = LettersLoad(1);
    self->frame = CourseThingsLoadFirstSmall();
    sheet = LoadPacked(shop_letters_sheet, shop_letters_sheet_end, 0x8A08);
    TaskSetEnd(LapsWindowEnd);
    self->blink = 0;
    self->title.x = (288 - MessageWidth(laps_window_title)) / 2 - 144;
    self->title.y = -8;
    self->title.light = 0xFF;
    self->title.alpha = 0xFF;
    self->title.letters = letters;
    self->title.text = laps_window_title;
    self->title.palette = 5;
    for (i = 0; i < 2; i++) {
        self->arrows[i].x = i * 64 - 40;
        self->arrows[i].y = 28;
        self->arrows[i].sheet = sheet;
        self->arrows[i].frame = i;
        self->arrows[i].alpha = 0xFF;
        self->arrows[i].unkD = 0;
        self->arrows[i].unkC = 0;
    }
    self->digits[0] = scene->laps;
    self->digits[1] = TEXT_END;
    self->number.x = -6;
    self->number.y = self->arrows[0].y + 2;
    self->number.text = self->digits;
    self->number.light = 0xFF;
    self->number.alpha = 0xFF;
    self->number.letters = letters;
    self->number.palette = 5;
    TaskSetStep(LapsWindowDraw);
}

/*
 * @routine 80021A20 LapsWindowDraw
 * WHAT IT DOES: Draws the window while the laps are asked for and until the course is confirmed.
 * HOW: The arrows fade in and out as long as the number can be changed.
 * Entry: the task's work. Exit: nothing.
 */
void LapsWindowDraw(LapsWindow *self) {
    CourseSelect *scene;
    s32 i;

    scene = SceneMemory();
    if (scene->state == COURSE_LAPS) {
        self->blink++;
        if (self->blink < 17) {
            self->arrows[0].alpha -= 8;
            self->arrows[1].alpha -= 8;
        } else {
            self->arrows[0].alpha += 8;
            self->arrows[1].alpha += 8;
        }
        if (self->blink == 32) {
            self->blink = 0;
            self->arrows[0].alpha = 0xFF;
            self->arrows[1].alpha = 0xFF;
        }
    } else {
        self->blink = 0;
        self->arrows[0].alpha = 0xFF;
        self->arrows[1].alpha = 0xFF;
    }
    if (scene->state == COURSE_CONFIRM || scene->state == COURSE_LAPS) {
        WindowFrameDraw(self->frame, -64, -8, 8, 4, 0, 96, 192, 8, 0);
        DrawAdd(8, 1, LettersDrawLine, &self->title);
        for (i = 0; i < 2; i++) {
            DrawAdd(8, 1, SheetSpriteDrawLit, &self->arrows[i]);
        }
        self->digits[0] = scene->laps;
        DrawAdd(8, 1, LettersDrawLine, &self->number);
    }
}

/*
 * @routine 80021B88 LapsWindowEnd
 * WHAT IT DOES: Gives the window's files back.
 * HOW: The letters, the frame and the arrows' sheet.
 * Entry: the task's work. Exit: nothing.
 */
void LapsWindowEnd(LapsWindow *self) {
    self->title.letters = BlockFree(self->title.letters);
    self->frame = BlockFree(self->frame);
    self->arrows[0].sheet = BlockFree(self->arrows[0].sheet);
}
