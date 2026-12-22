/* The signs round the course under the cursor: its number, the mark of a course that
 * is won, the arrows, the question whether it shall be this one, and the map behind. */
#include "sbk2.h"

#define COURSE_CHOOSE 0 /* the scene's states */
#define COURSE_CONFIRM 2
#define COURSE_LOOK_ENDS 6
#define SOLO 0
#define BATTLE 1
#define NOT_BEGUN 5     /* the state of the first course until it is won */
#define WON 1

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

typedef struct Game {
    /* 0x00 */ s32 money;
    /* 0x04 */ u8 mode; /* 0 alone, 1 several players */
    /* 0x05 */ u8 pad05[2];
    /* 0x07 */ u8 course;
} Game;

typedef struct SaveData {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ u8 courses[16];
} SaveData;

typedef struct Sprite {
    /* 0x0 */ s16 x;
    /* 0x2 */ s16 y;
    /* 0x4 */ void *sheet;
    /* 0x8 */ u16 frame;
} Sprite; /* 0xC */

typedef struct FadedSprite {
    /* 0x0 */ s16 x;
    /* 0x2 */ s16 y;
    /* 0x4 */ void *sheet;
    /* 0x8 */ u16 frame;
    /* 0xA */ u16 alpha;
    /* 0xC */ u8 unkC;
    /* 0xD */ u8 unkD;
} FadedSprite; /* 0x10 */

typedef struct Label {
    /* 0x0 */ s16 x;
    /* 0x2 */ s16 y;
    /* 0x4 */ s16 palette;
    /* 0x8 */ char *text;
} Label; /* 0xC */

typedef struct CourseSigns {
    /* 0x00 */ Sprite signs[10];
    /* 0x78 */ Sprite special;      /* on every fourth course */
    /* 0x84 */ Sprite page;         /* on a special one, until its page opens */
    /* 0x90 */ Sprite won;
    /* 0x9C */ Sprite won_special;  /* in place of the number, from the tenth on */
    /* 0xA8 */ FadedSprite arrows[4];
    /* 0xE8 */ Label number;
    /* 0xF4 */ char text[2];
    /* 0xF6 */ u16 alpha;
    /* 0xF8 */ u8 blink;
} CourseSigns;

typedef struct CourseMap {
    /* 0x00 */ u8 pad00[0x2C];
    /* 0x2C */ void *file;
    /* 0x30 */ Sprite here; /* points at the first course */
} CourseMap;

extern s16 course_sign_places[]; /* where the ten signs stand, across and down */
extern SaveData *saved_game;
extern u16 frame_counter;      /* counts frames */
extern Game *session;
extern u8 window_marks_sheet[], window_marks_sheet_end[], course_picture_file[], course_picture_next_file[], course_picture_file_end[], course_picture_next_file_end[], course_marks_file[], course_marks_file_end[];

int sprintf(char *to, const char *format, ...);
void SheetSpriteDraw();
void SheetSpriteDrawLit();
void TileMapDraw();
void TileMapInit(CourseMap *map, void *file);
void SmallLettersDraw();
void TaskSetStep();
void TaskSetEnd();
void DrawAdd(u16 view, s32 order, void (*draw)(), void *what);
void CourseSignsDraw(CourseSigns *self);
void CourseSignsEnd(CourseSigns *self);
void CourseQuestionDraw(Sprite *self);
void CourseQuestionEnd(Sprite *self);
void CourseMapStart(CourseMap *self);
void CourseMapDraw(CourseMap *self);
void CourseMapEnd(CourseMap *self);

/*
 * @routine 80020B44 CourseSignsInit
 * WHAT IT DOES: Sets the signs up.
 * HOW: Ten stand where a table says; the marks, the number and the four arrows in the corners have their places here.
 * Entry: the task's work. Exit: nothing.
 */
void CourseSignsInit(CourseSigns *self) {
    void *sheet;
    void *marks;
    s32 i;

    sheet = LoadPacked(course_picture_file, course_picture_file_end, 0xB198);
    marks = LoadPacked(course_marks_file, course_marks_file_end, 0x2278);
    TaskSetEnd(CourseSignsEnd);
    for (i = 0; i < 10; i++) {
        self->signs[i].x = course_sign_places[i * 2];
        self->signs[i].y = course_sign_places[i * 2 + 1];
        if (i == 9) {
            self->signs[i].frame = 9;
        } else {
            self->signs[i].frame = i;
        }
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
        self->arrows[i].alpha = 0xFF;
        self->arrows[i].unkC = 0;
        self->arrows[i].unkD = 0;
    }
    self->blink = 0;
    self->alpha = 0xFF;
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
            self->blink++;
            if (self->blink < 17) {
                self->alpha -= 8;
            } else {
                self->alpha += 8;
            }
            if (self->blink == 32) {
                self->blink = 0;
                self->alpha = 0xFF;
            }
        } else {
            self->blink = 0;
            self->alpha = 0xFF;
        }
        for (i = 0; i < 4; i++) {
            self->arrows[i].alpha = self->alpha;
            DrawAdd(8, 7, SheetSpriteDrawLit, &self->arrows[i]);
        }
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
 * HOW: One sprite.
 * Entry: the task's work. Exit: nothing.
 */
void CourseQuestionInit(Sprite *self) {
    void *sheet;

    sheet = LoadPacked(window_marks_sheet, window_marks_sheet_end, 0x1B48);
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
 * HOW: Asks for the map and for the sheet with the sprite that points at the first course.
 * Entry: the task's work. Exit: nothing.
 */
void CourseMapInit(CourseMap *self) {
    void *sheet;

    self->file = LoadPacked(course_picture_next_file, course_picture_next_file_end, 0x14010);
    sheet = LoadPacked(course_marks_file, course_marks_file_end, 0x2278);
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
 * HOW: Runs for one frame.
 * Entry: the task's work. Exit: nothing.
 */
void CourseMapStart(CourseMap *self) {
    TileMapInit(self, self->file);
    TaskSetStep(CourseMapDraw);
}

/*
 * @routine 80021184 CourseMapDraw
 * WHAT IT DOES: Draws the map.
 * HOW: As long as the first course is not won the sprite is drawn too, its two pictures taking turns every eight frames.
 * Entry: the task's work. Exit: nothing.
 */
void CourseMapDraw(CourseMap *self) {
    DrawAdd(10, 0, TileMapDraw, self);
    if (session->mode == SOLO && saved_game->courses[0] == NOT_BEGUN) {
        if ((frame_counter & 7) == 0) {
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
