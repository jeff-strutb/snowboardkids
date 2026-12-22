/* The page about a special course: a pattern that slides by and the text on it. */
#include "sbk2.h"
#include "menu.h"

#define COURSE_PAGE 8     /* the scene's state while the page is read */
#define FIRST_SPECIAL 12

extern const u16 *const course_page_texts[]; /* what the page says */

/* the pattern's task */
typedef struct Pattern {
    TileMap map;
    const TileMapFile *file;
} Pattern;
TASK_FITS(Pattern);
TASK_FITS(Letters);

/*
 * @routine 80021658 CoursePagePatternInit
 * WHAT IT DOES: Starts the pattern behind the page.
 * HOW: Asks for its file.
 * Entry: the task's work. Exit: nothing.
 */
void CoursePagePatternInit(Pattern *self) {
    self->file = LoadPacked(FILE_CHOICE_BACKGROUND);
    TaskSetEnd(CoursePagePatternEnd);
    TaskSetStep(CoursePagePatternStart);
}

/*
 * @routine 800216AC CoursePagePatternStart
 * WHAT IT DOES: Gets the pattern ready to be drawn once it is loaded.
 * HOW: Runs once.
 * Entry: the task's work. Exit: nothing.
 */
void CoursePagePatternStart(Pattern *self) {
    TileMapInit(&self->map, self->file);
    TaskSetStep(CoursePagePatternSlide);
}

/*
 * @routine 800216D4 CoursePagePatternSlide
 * WHAT IT DOES: Slides the pattern and draws it while the page is read.
 * HOW: By one dot a step both ways, round after 1024.
 * Entry: the task's work. Exit: nothing.
 */
void CoursePagePatternSlide(Pattern *self) {
    CourseSelect *scene;

    scene = SceneMemory();
    if (scene->state == COURSE_PAGE) {
        if (TickWhole()) {
            self->map.x = (self->map.x + 1) & 0x3FF;
            self->map.y = (self->map.y + 1) & 0x3FF;
        }
        DrawAdd(11, 0, TileMapDraw, &self->map);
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
void CoursePageTextInit(Letters *self) {
    TaskSetEnd(CoursePageTextEnd);
    self->palette = 5;
    self->x = -80;
    self->y = -16;
    self->bright = 0xFF;
    self->alpha = 0xFF;
    self->sheet = LettersLoad(1);
    self->text = course_page_texts[session->course - FIRST_SPECIAL];
    TaskSetStep(CoursePageTextDraw);
}

/*
 * @routine 80021810 CoursePageTextDraw
 * WHAT IT DOES: Draws the text while the page is read.
 * HOW: By the scene's state.
 * Entry: the task's work. Exit: nothing.
 */
void CoursePageTextDraw(Letters *self) {
    CourseSelect *scene;

    scene = SceneMemory();
    if (scene->state == COURSE_PAGE) {
        LettersWrite(self->sheet, self->text, self->x, self->y, self->bright, self->alpha, self->palette, 11, 1);
    }
}

/*
 * @routine 80021880 CoursePageTextEnd
 * WHAT IT DOES: Gives the letters back.
 * HOW: Nothing else to clear up.
 * Entry: the task's work. Exit: nothing.
 */
void CoursePageTextEnd(Letters *self) {
    self->sheet = BlockFree(self->sheet);
}
