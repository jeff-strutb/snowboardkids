/* The page about a special course: a pattern that slides by and the text on it. */
#include "sbk2.h"

#define COURSE_PAGE 8     /* the scene's state while the page is read */
#define FIRST_SPECIAL 12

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

typedef struct TextBox {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ u16 *text;
    /* 0x08 */ void *letters;
    /* 0x0C */ u16 light;
    /* 0x0E */ u16 alpha;
    /* 0x10 */ u8 palette;
} TextBox; /* 0x14 */

typedef struct Pattern {
    /* 0x00 */ u16 x;
    /* 0x02 */ u16 y;
    /* 0x04 */ u8 pad04[0x28];
    /* 0x2C */ void *file;
} Pattern;

extern u16 *course_page_texts[]; /* what the page says */
extern Game *session;
extern u8 choice_background_file[], choice_background_file_end[];

void LettersWrite(void *letters, u16 *text, s16 x, s16 y, u8 light, u8 alpha, u8 palette, u8 view, u8 order);
void *LettersLoad();
void TileMapDraw();
void TileMapInit(Pattern *pattern, void *file);
void TaskSetStep();
void TaskSetEnd();
void DrawAdd(u16 view, s32 order, void (*draw)(), void *what);
void CoursePagePatternStart(Pattern *self);
void CoursePagePatternSlide(Pattern *self);
void CoursePagePatternEnd(Pattern *self);
void CoursePageTextDraw(TextBox *self);
void CoursePageTextEnd(TextBox *self);

/*
 * @routine 80021658 CoursePagePatternInit
 * WHAT IT DOES: Starts the pattern behind the page.
 * HOW: Asks for its file.
 * Entry: the task's work. Exit: nothing.
 */
void CoursePagePatternInit(Pattern *self) {
    self->file = LoadPacked(choice_background_file, choice_background_file_end, 0xAE0);
    TaskSetEnd(CoursePagePatternEnd);
    TaskSetStep(CoursePagePatternStart);
}

/*
 * @routine 800216AC CoursePagePatternStart
 * WHAT IT DOES: Gets the pattern ready to be drawn once it is loaded.
 * HOW: Runs for one frame.
 * Entry: the task's work. Exit: nothing.
 */
void CoursePagePatternStart(Pattern *self) {
    TileMapInit(self, self->file);
    TaskSetStep(CoursePagePatternSlide);
}

/*
 * @routine 800216D4 CoursePagePatternSlide
 * WHAT IT DOES: Slides the pattern and draws it while the page is read.
 * HOW: By one step a frame both ways, round after 1024.
 * Entry: the task's work. Exit: nothing.
 */
void CoursePagePatternSlide(Pattern *self) {
    CourseSelect *scene;

    scene = SceneMemory();
    if (scene->state == COURSE_PAGE) {
        self->x++;
        self->y++;
        self->x &= 0x3FF;
        self->y &= 0x3FF;
        DrawAdd(11, 0, TileMapDraw, self);
    }
}

/*
 * @routine 8002174C CoursePagePatternEnd
 * WHAT IT DOES: Gives the pattern's file back.
 * HOW: Nothing else to clear up.
 * Entry: the task's work. Exit: nothing.
 */
void CoursePagePatternEnd(Pattern *self) {
    self->file = BlockFree(self->file);
}

/*
 * @routine 80021778 CoursePageTextInit
 * WHAT IT DOES: Sets the text of the page up.
 * HOW: The course tells which one.
 * Entry: the task's work. Exit: nothing.
 */
void CoursePageTextInit(TextBox *self) {
    void *letters;
    s32 which;

    letters = LettersLoad(1);
    TaskSetEnd(CoursePageTextEnd);
    self->palette = 5;
    self->x = -80;
    self->y = -16;
    self->light = 0xFF;
    self->alpha = 0xFF;
    self->letters = letters;
    which = session->course - FIRST_SPECIAL;
    self->text = course_page_texts[which];
    TaskSetStep(CoursePageTextDraw);
}

/*
 * @routine 80021810 CoursePageTextDraw
 * WHAT IT DOES: Draws the text while the page is read.
 * HOW: By the scene's state.
 * Entry: the task's work. Exit: nothing.
 */
void CoursePageTextDraw(TextBox *self) {
    CourseSelect *scene;

    scene = SceneMemory();
    if (scene->state == COURSE_PAGE) {
        LettersWrite(self->letters, self->text, self->x, self->y, self->light, self->alpha, self->palette, 11, 1);
    }
}

/*
 * @routine 80021880 CoursePageTextEnd
 * WHAT IT DOES: Gives the letters back.
 * HOW: Nothing else to clear up.
 * Entry: the task's work. Exit: nothing.
 */
void CoursePageTextEnd(TextBox *self) {
    self->letters = BlockFree(self->letters);
}
