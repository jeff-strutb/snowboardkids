/* The little window that asks for how many laps a course is raced. */
#include "sbk2.h"
#include "menu.h"

#define COURSE_CONFIRM 2 /* the scene's states */
#define COURSE_LAPS 3
#define TEXT_END 0xFFFF
#define BLINK 32         /* steps in which the arrows fade out and in */

enum { TAP_A = 0x8000, TAP_LEFT = 0x200, TAP_RIGHT = 0x100 };

typedef struct LapsWindow {
    LitSprite arrows[2];
    Letters title;
    Letters number;
    const SpriteSheet *frame;
    u16 digits[4];
    u8 blink;
} LapsWindow;

TASK_FITS(LapsWindow);

extern u16 laps_window_title[]; /* the window's title */

/*
 * @routine 800218AC LapsWindowInit
 * WHAT IT DOES: Sets the window up.
 * HOW: The title stands in the middle by its width; the number is a text of one digit between two arrows. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the task's work. Exit: nothing.
 */
void LapsWindowInit(LapsWindow *self) {
    CourseSelect *scene;
    const SpriteSheet *letters;
    const SpriteSheet *sheet;
    s32 i;

    if (!TickLast()) {
        return;
    }
    scene = SceneMemory();
    letters = LettersLoad(1);
    self->frame = CourseThingsLoadFirstSmall();
    sheet = LoadPacked(FILE_SHOP_LETTERS);
    TaskSetEnd(LapsWindowEnd);
    self->blink = 0;
    self->title.x = (288 - MessageWidth(laps_window_title)) / 2 - 144;
    self->title.y = -8;
    self->title.bright = 0xFF;
    self->title.alpha = 0xFF;
    self->title.sheet = letters;
    self->title.text = laps_window_title;
    self->title.palette = 5;
    for (i = 0; i < 2; i++) {
        self->arrows[i].x = i * 64 - 40;
        self->arrows[i].y = 28;
        self->arrows[i].sheet = sheet;
        self->arrows[i].frame = i;
        self->arrows[i].bright = 0xFF;
        self->arrows[i].palette = 0;
        self->arrows[i].flip = 0;
    }
    self->digits[0] = scene->laps;
    self->digits[1] = TEXT_END;
    self->number.x = -6;
    self->number.y = self->arrows[0].y + 2;
    self->number.text = self->digits;
    self->number.bright = 0xFF;
    self->number.alpha = 0xFF;
    self->number.sheet = letters;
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
        if (TickWhole()) {
            self->blink = (self->blink + 1) & (BLINK - 1);
        }
        for (i = 0; i < 2; i++) {
            self->arrows[i].bright = MenuBlink(self->arrows[i].bright, self->blink);
        }
    } else {
        self->blink = 0;
        self->arrows[0].bright = 0xFF;
        self->arrows[1].bright = 0xFF;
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
    if (scene->state == COURSE_LAPS) {
        TapButton(8, self->arrows[0].x - 24, self->arrows[0].y - 12, 44, 40, TAP_LEFT);
        TapButton(8, self->arrows[1].x - 4, self->arrows[1].y - 12, 44, 40, TAP_RIGHT);
        TapButton(8, self->arrows[0].x + 20, self->arrows[0].y - 12, 40, 40, TAP_A);
    }
}

/*
 * @routine 80021B88 LapsWindowEnd
 * WHAT IT DOES: Gives the window's files back.
 * HOW: The letters, the frame and the arrows' sheet.
 * Entry: the task's work. Exit: nothing.
 */
void LapsWindowEnd(LapsWindow *self) {
    self->title.sheet = BlockFree(self->title.sheet);
    self->frame = BlockFree(self->frame);
    self->arrows[0].sheet = BlockFree(self->arrows[0].sheet);
}
