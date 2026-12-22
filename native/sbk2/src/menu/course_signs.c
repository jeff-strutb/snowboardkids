/* The signs round the course under the cursor: its number, the mark of a course that
 * is won, the arrows, the question whether it shall be this one, and the map behind. */
#include "sbk2.h"
#include "menu.h"

#define COURSE_CHOOSE 0 /* the scene's states */
#define COURSE_CONFIRM 2
#define COURSE_LOOK_ENDS 6
#define SOLO 0
#define BATTLE 1
#define NOT_BEGUN 5     /* the state of the first course until it is won */
#define WON 1
#define BLINK 32        /* steps in which the arrows fade out and in */

enum { TAP_A = 0x8000, TAP_UP = 0x800, TAP_DOWN = 0x400 };

typedef struct CourseSigns {
    /* 0x00 */ Sprite signs[10];
    /* 0x78 */ Sprite special;      /* on every fourth course */
    /* 0x84 */ Sprite page;         /* on a special one, until its page opens */
    /* 0x90 */ Sprite won;
    /* 0x9C */ Sprite won_special;  /* in place of the number, from the tenth on */
    /* 0xA8 */ LitSprite arrows[4];
    /* 0xE8 */ Label number;
    /* 0xF4 */ char text[2];
    /* 0xF6 */ s16 bright;
    /* 0xF8 */ u8 blink;
} CourseSigns;

typedef struct CourseMap {
    /* 0x00 */ TileMap map;
    /* 0x2C */ const TileMapFile *file;
    /* 0x30 */ Sprite here; /* points at the first course */
} CourseMap;

TASK_FITS(CourseSigns);
TASK_FITS(CourseMap);

extern s16 course_sign_places[]; /* where the ten signs stand, across and down */
extern u16 frame_counter;      /* counts the steps */
/*
 * @routine 80020B44 CourseSignsInit
 * WHAT IT DOES: Sets the signs up.
 * HOW: Ten stand where a table says; the marks, the number and the four arrows in the corners have their places here. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the task's work. Exit: nothing.
 */
void CourseSignsInit(CourseSigns *self) {
    const SpriteSheet *sheet;
    const SpriteSheet *marks;
    s32 i;

    if (!TickLast()) {
        return;
    }
    sheet = LoadPacked(FILE_COURSE_PICTURES);
    marks = LoadPacked(FILE_COURSE_MARKS);
    TaskSetEnd(CourseSignsEnd);
    for (i = 0; i < 10; i++) {
        self->signs[i].x = course_sign_places[i * 2];
        self->signs[i].y = course_sign_places[i * 2 + 1];
        self->signs[i].frame = i;
        self->signs[i].sheet = sheet;
    }
    self->special.x = -36;
    self->special.y = 56;
    self->special.frame = 12;
    self->special.sheet = sheet;
    self->page.x = -36;
    self->page.y = 56;
    self->page.frame = 13;
    self->page.sheet = sheet;
    self->won.x = -16;
    self->won.y = -100;
    self->won.frame = 14;
    self->won.sheet = sheet;
    self->won_special.x = 0;
    self->won_special.y = -76;
    self->won_special.sheet = marks;
    self->number.x = 8;
    self->number.y = -76;
    self->number.palette = 0;
    self->number.text = self->text;
    for (i = 0; i < 4; i++) {
        self->arrows[i].x = (i & 1) * 232 - 124;
        self->arrows[i].y = i / 2 * 44 - 88;
        self->arrows[i].sheet = sheet;
        self->arrows[i].frame = i / 2 + 10;
        self->arrows[i].bright = 0xFF;
        self->arrows[i].flip = 0;
        self->arrows[i].palette = 0;
    }
    self->blink = 0;
    self->bright = 0xFF;
    TaskSetStep(CourseSignsDraw);
}

/*
 * @routine 80020D18 CourseSignsDraw
 * WHAT IT DOES: Draws the signs.
 * HOW: The ten always. Then what the course under the cursor asks for, a course that is won with its number, and the arrows, which fade in and out while there is something to choose.
 * Entry: the task's work. Exit: nothing.
 */
void CourseSignsDraw(CourseSigns *self) {
    CourseSelect *scene;
    s32 i;
    u8 course;
    u8 won;

    scene = SceneMemory();
    for (i = 0; i < 10; i++) {
        DrawAdd(8, 0, SheetSpriteDraw, &self->signs[i]);
    }
    if (session->mode == SOLO) {
        course = scene->courses[scene->cursor];
        if (course == 3 || course == 7 || course == 11) {
            DrawAdd(8, 0, SheetSpriteDraw, &self->special);
        } else if (course >= 12 && course < 15 && scene->state < COURSE_LOOK_ENDS) {
            DrawAdd(8, 0, SheetSpriteDraw, &self->page);
        }
    }
    if (saved_game->courses[scene->courses[scene->cursor]] == WON) {
        DrawAdd(8, 6, SheetSpriteDraw, &self->won);
        won = scene->courses[scene->cursor];
        if (won < 9) {
            sprintf(self->text, "%d", won + 1);
            DrawAdd(8, 7, SmallLettersDraw, &self->number);
        } else {
            self->won_special.frame = won + 4;
            DrawAdd(8, 7, SheetSpriteDraw, &self->won_special);
        }
    }
    if (scene->single == 0 && (session->mode == BATTLE || (session->mode == SOLO && saved_game->courses[0] != NOT_BEGUN))) {
        if (scene->state == COURSE_CHOOSE) {
            if (TickWhole()) {
                self->blink = (self->blink + 1) & (BLINK - 1);
            }
            self->bright = MenuBlink(self->bright, self->blink);
        } else {
            self->blink = 0;
            self->bright = 0xFF;
        }
        for (i = 0; i < 4; i++) {
            self->arrows[i].bright = self->bright;
            DrawAdd(8, 7, SheetSpriteDrawLit, &self->arrows[i]);
            if (scene->state == COURSE_CHOOSE) {
                TapButton(8, self->arrows[i].x - 14, self->arrows[i].y - 14, 44, 44, i < 2 ? TAP_UP : TAP_DOWN);
            }
        }
    }
    if (scene->state == COURSE_CHOOSE) {
        TapButton(8, -92, -72, 184, 160, TAP_A);        /* the course's name and its picture */
    }
}

/*
 * @routine 80020FA4 CourseSignsEnd
 * WHAT IT DOES: Gives the two sheets of the signs back.
 * HOW: The first is reached through the first sign, the second through the mark that uses it.
 * Entry: the task's work. Exit: nothing.
 */
void CourseSignsEnd(CourseSigns *self) {
    self->signs[0].sheet = BlockFree(self->signs[0].sheet);
    self->won_special.sheet = BlockFree(self->won_special.sheet);
}

/*
 * @routine 80020FDC CourseQuestionInit
 * WHAT IT DOES: Sets up the question whether it shall be this course.
 * HOW: One sprite. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the task's work. Exit: nothing.
 */
void CourseQuestionInit(Sprite *self) {
    const SpriteSheet *sheet;

    if (!TickLast()) {
        return;
    }
    sheet = LoadPacked(FILE_WINDOW_MARKS);
    TaskSetEnd(CourseQuestionEnd);
    self->x = -44;
    self->y = 4;
    self->frame = 13;
    self->sheet = sheet;
    TaskSetStep(CourseQuestionDraw);
}

/*
 * @routine 80021054 CourseQuestionDraw
 * WHAT IT DOES: Draws the question while the player is asked.
 * HOW: By the scene's state.
 * Entry: the task's work. Exit: nothing.
 */
void CourseQuestionDraw(Sprite *self) {
    CourseSelect *scene;

    scene = SceneMemory();
    if (scene->state == COURSE_CONFIRM) {
        DrawAdd(8, 7, SheetSpriteDraw, self);
        TapButton(8, self->x, self->y, 88, 40, TAP_A);
    }
}

/*
 * @routine 8002109C CourseQuestionEnd
 * WHAT IT DOES: Gives the question's sheet back.
 * HOW: Nothing else to clear up.
 * Entry: the task's work. Exit: nothing.
 */
void CourseQuestionEnd(Sprite *self) {
    self->sheet = BlockFree(self->sheet);
}

/*
 * @routine 800210C8 CourseMapInit
 * WHAT IT DOES: Sets up the map behind the choice.
 * HOW: Asks for the map and for the sheet with the sprite that points at the first course. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the task's work. Exit: nothing.
 */
void CourseMapInit(CourseMap *self) {
    const SpriteSheet *sheet;

    if (!TickLast()) {
        return;
    }
    self->file = LoadPacked(FILE_COURSE_SELECT_BACKDROP);
    sheet = LoadPacked(FILE_COURSE_MARKS);
    TaskSetEnd(CourseMapEnd);
    self->here.x = 64;
    self->here.y = 64;
    self->here.sheet = sheet;
    self->here.frame = 19;
    TaskSetStep(CourseMapStart);
}

/*
 * @routine 8002115C CourseMapStart
 * WHAT IT DOES: Gets the map ready to be drawn once it is loaded.
 * HOW: Runs for one step.
 * Entry: the task's work. Exit: nothing.
 */
void CourseMapStart(CourseMap *self) {
    if (!TickLast()) {
        return;
    }
    TileMapInit(&self->map, self->file);
    TaskSetStep(CourseMapDraw);
}

/*
 * @routine 80021184 CourseMapDraw
 * WHAT IT DOES: Draws the map, over the whole window.
 * HOW: As long as the first course is not won the sprite is drawn too, its two pictures taking turns every eight steps.
 * Entry: the task's work. Exit: nothing.
 */
void CourseMapDraw(CourseMap *self) {
    DrawAdd(10, 0, BackdropPictureDraw, &self->map);
    if (session->mode == SOLO && saved_game->courses[0] == NOT_BEGUN) {
        if (TickWhole() && (frame_counter & 7) == 0) {
            self->here.frame++;
            if (self->here.frame >= 21) {
                self->here.frame = 19;
            }
        }
        DrawAdd(8, 7, SheetSpriteDraw, &self->here);
    }
}

/*
 * @routine 80021238 CourseMapEnd
 * WHAT IT DOES: Gives the map and the sheet back.
 * HOW: Nothing else to clear up.
 * Entry: the task's work. Exit: nothing.
 */
void CourseMapEnd(CourseMap *self) {
    self->file = BlockFree(self->file);
    self->here.sheet = BlockFree(self->here.sheet);
}
