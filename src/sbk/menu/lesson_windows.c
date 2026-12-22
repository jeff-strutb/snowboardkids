/* What a lesson the player tries shows over the course: the window that asks
 * what to do next, the window that tells about the trick, and the lesson's name.
 * Their answer goes to the lesson through menu_answer. */
#include "sbk.h"

#define BUTTON_A 0x8000
#define BUTTON_START 0x1000
#define BUTTON_UP 0x10800
#define BUTTON_DOWN 0x20400

#define SOUND_PICK 1
#define SOUND_MOVE 0x19
#define VOLUME 0x32

#define FULL_SIZE 0x20      /* a tile's width and height at its own size */
#define TILE 16
#define BRIGHT 0x100
#define DIM 0x60
#define LAST_LESSON 9       /* there is no going on from it */
#define ALPHABET 0x29

#define SHEET MemoryAddress(loaded_blocks[42])

/* the answers, one less than menu_answer holds */
enum { ANSWER_GO_ON, ANSWER_TRY_AGAIN, ANSWER_LEAVE, ANSWERS };

/* the windows' tiles */
enum {
    ARROW,
    ARROW_BLINK,
    TOP_LEFT,
    TOP,
    TOP_RIGHT,
    LEFT,
    RIGHT,
    BOTTOM_LEFT,
    BOTTOM,
    BOTTOM_RIGHT,
    CURSOR,
    MIDDLE,
    LESSON_NUMBER = 11,     /* and the lesson's number */
    LESSON_WORD = 21,
    ANSWER_WORDS
};

/* codes in a text; everything below TEXT_CODES is a letter */
enum {
    TEXT_CODES = 0xFF01,
    TEXT_PAGE = 0xFFFB,     /* wait for a button, then a new page */
    TEXT_COLOUR,            /* the letter after it is the colour */
    TEXT_LINE,
    TEXT_BLANK,
    TEXT_END
};

/* what the text window is doing */
enum { SAYING, SAID_ALL, SAID_PAGE };

#define LETTER_FRAMES 4

typedef struct AnswerWindow {
    OBJECT_HEAD(AnswerWindow);
    s16 x;                  /* 0x18 */
    s16 y;                  /* 0x1A */
    s16 cursor_x;           /* 0x1C */
    s16 cursor_y;           /* 0x1E */
    s16 glow;               /* 0x20: the cursor's */
    u16 timer;              /* 0x22: of the glow, 32 frames long */
    u16 choice;             /* 0x24 */
} AnswerWindow;

typedef struct TextWindow {
    OBJECT_HEAD(TextWindow);
    s16 x;                  /* 0x18 */
    s16 y;                  /* 0x1A */
    u16 *text;              /* 0x1C: the page's first letter */
    s32 pad20;
    u8 shown;               /* 0x24: letters, counted from the page's first */
    u8 pad25;
    u16 colour;             /* 0x26 */
    u16 timer;              /* 0x28 */
    u8 state;               /* 0x2A */
    u8 blink;               /* 0x2B: of the arrow, 16 frames long */
    u8 stays;               /* 0x2C: 1 when it does not slide away */
} TextWindow;

typedef struct LessonName {
    OBJECT_HEAD(LessonName);
    s16 x;                  /* 0x18 */
    s16 y;                  /* 0x1A */
    s32 wait; /* 120, frames by its look; set and never read */
} LessonName;

extern s16 loaded_blocks[];    /* the loaded files, by number */
extern u16 lesson_texts[LAST_LESSON][380]; /* what is told about each lesson */
extern u16 lesson_end_text[];    /* what is told after the last one */
extern u16 lesson_number_text[];    /* "TRAINING" and the number, which is put in */
extern u16 lesson_names[LAST_LESSON][20]; /* the lessons' names */
extern s16 lesson_name_x[];    /* where each name stands, from lesson 1 at place 1 */
extern u8 menu_answer;       /* 0 until the player has answered */
extern u8 lesson_tried;       /* the lesson, 1 to 9 */
extern s32 buttons_pressed[4];   /* the buttons just pressed */
extern void *front_draw_list;    /* the frame's list of things to draw */

void LessonTextStay(TextWindow *o);
void SheetSpriteDraw(s16 x, s16 y, void *sheet, u16 tile, s32 scale_x, s32 scale_y, s32 flip, s32 palette);
void SheetSpriteDrawLit(s16 x, s16 y, void *sheet, u16 tile, s32 scale_x, s32 scale_y, s32 flip, s32 bright, s32 palette);
void TextDrawAlphabetColour(s16 x, s16 y, u16 *text, u8 small, s32 bright, s32 palette, s32 alphabet);
void *MemoryAddress(s32 file);
void DrawQueueAdd();
void ObjectFree();
void ObjectSetUpdate();
s32 SoundPlay(s16 sound, s16 volume);

/*
 * @routine 8000D7F0 LessonAnswersDraw
 * WHAT IT DOES: Draws the window that asks what to do after a lesson.
 * HOW: The frame tile by tile, the lesson's number, then the answers, the chosen
 *   one bright. After the last lesson the first answer is left out and the other
 *   two stand half a line lower.
 * Entry: o, the window. Exit: nothing.
 */
void LessonAnswersDraw(Object *arg) {
    AnswerWindow *o = (AnswerWindow *)arg;
    s32 i;
    s32 j;
    s32 bright;

    SheetSpriteDraw(o->x, o->y, SHEET, TOP_LEFT, FULL_SIZE, FULL_SIZE, 0, 0);
    SheetSpriteDraw(o->x + 0x50, o->y, SHEET, TOP_RIGHT, FULL_SIZE, FULL_SIZE, 0, 0);
    for (i = 0; i < 4; i++) {
        SheetSpriteDraw(o->x + i * TILE + 0x10, o->y, SHEET, TOP, FULL_SIZE, FULL_SIZE, 0, 0);
        SheetSpriteDraw(o->x + i * TILE + 0x10, o->y + 0x40, SHEET, BOTTOM, FULL_SIZE, FULL_SIZE, 0, 0);
    }
    SheetSpriteDraw(o->x, o->y + 0x40, SHEET, BOTTOM_LEFT, FULL_SIZE, FULL_SIZE, 0, 0);
    SheetSpriteDraw(o->x + 0x50, o->y + 0x40, SHEET, BOTTOM_RIGHT, FULL_SIZE, FULL_SIZE, 0, 0);
    for (i = 0; i < 3; i++) {
        SheetSpriteDraw(o->x, o->y + i * TILE + 0x10, SHEET, LEFT, FULL_SIZE, FULL_SIZE, 0, 0);
        SheetSpriteDraw(o->x + 0x50, o->y + i * TILE + 0x10, SHEET, RIGHT, FULL_SIZE, FULL_SIZE, 0, 0);
        for (j = 0; j < 0x40; j += TILE) {
            SheetSpriteDraw(o->x + j + 0x10, o->y + i * TILE + 0x10, SHEET, MIDDLE, FULL_SIZE, FULL_SIZE, 0, 0);
        }
    }
    SheetSpriteDraw(o->x + 8, o->y + 4, SHEET, LESSON_WORD, FULL_SIZE, FULL_SIZE, 0, 0);
    SheetSpriteDraw(o->x + 0x44, o->y + 4, SHEET, lesson_tried + LESSON_NUMBER, FULL_SIZE, FULL_SIZE, 0, 0);
    if (lesson_tried != LAST_LESSON) {
        for (i = 0; i < ANSWERS; i++) {
            if (i == o->choice) {
                bright = BRIGHT;
            } else {
                bright = DIM;
            }
            SheetSpriteDrawLit(o->x + 8, o->y + i * TILE + 0x18, SHEET, i + ANSWER_WORDS, FULL_SIZE, FULL_SIZE, 0, bright, 0);
        }
    } else {
        for (i = 0; i < ANSWERS - 1; i++) {
            if (i + 1 == o->choice) {
                bright = BRIGHT;
            } else {
                bright = DIM;
            }
            SheetSpriteDrawLit(o->x + 8, o->y + i * TILE + 0x20, SHEET, i + ANSWER_WORDS + 1, FULL_SIZE, FULL_SIZE, 0, bright, 0);
        }
    }
    if (lesson_tried != LAST_LESSON) {
        j = o->choice;
    } else {
        j = o->choice - 1;
    }
    SheetSpriteDrawLit(o->cursor_x, o->cursor_y + j * TILE, SHEET, CURSOR, FULL_SIZE, FULL_SIZE, 0, o->glow, 0);
}

/*
 * @routine 8000DD74 LessonAnswersGone
 * WHAT IT DOES: The answered window: should go on drawing it.
 * HOW: An original mistake: it puts itself in the list of things to draw where
 *   LessonAnswersDraw was meant, so nothing draws the window any more.
 * Entry: o, the window. Exit: nothing.
 */
void LessonAnswersGone(AnswerWindow *o) {
    DrawQueueAdd(&front_draw_list, LessonAnswersGone, o);
}

/*
 * @routine 8000DDA4 LessonAnswersUpdate
 * WHAT IT DOES: The window's frame: moves the cursor and takes the answer.
 * HOW: The glow goes 16 frames down and 16 up. A or start answers.
 * Entry: o, the window. Exit: menu_answer is 1 to 3 once there is an answer.
 */
void LessonAnswersUpdate(AnswerWindow *o) {
    u16 old;

    old = o->choice;
    if (buttons_pressed[0] & BUTTON_UP) {
        if (lesson_tried != LAST_LESSON) {
            if (o->choice != ANSWER_GO_ON) {
                o->choice--;
            }
        } else {
            if (o->choice != ANSWER_TRY_AGAIN) {
                o->choice--;
            }
        }
    }
    if (buttons_pressed[0] & BUTTON_DOWN) {
        if (o->choice != ANSWER_LEAVE) {
            o->choice++;
        }
    }
    if (old != o->choice) {
        SoundPlay(SOUND_MOVE, VOLUME);
    }
    if (o->timer < 16) {
        o->glow -= 9;
    } else {
        o->glow += 9;
    }
    o->timer = (o->timer + 1) & 0x1F;
    if ((buttons_pressed[0] & BUTTON_A) || (buttons_pressed[0] & BUTTON_START)) {
        SoundPlay(SOUND_PICK, VOLUME);
        menu_answer = o->choice + 1;
        o->glow = BRIGHT;
        o->timer = 0;
        ObjectSetUpdate(o, LessonAnswersGone);
    }
    DrawQueueAdd(&front_draw_list, LessonAnswersDraw, o);
}

/*
 * @routine 8000DF28 LessonAnswersInit
 * WHAT IT DOES: Starts the window that asks what to do after a lesson.
 * HOW: The cursor starts on going on, after the last lesson on leaving.
 * Entry: o, the window. Exit: nothing.
 */
void LessonAnswersInit(AnswerWindow *o) {
    o->x = -0x30;
    o->y = -0x30;
    o->cursor_x = -0x2C;
    if (lesson_tried != LAST_LESSON) {
        o->cursor_y = -0x1A;
        o->choice = ANSWER_GO_ON;
    } else {
        o->cursor_y = -0x12;
        o->choice = ANSWER_LEAVE;
    }
    o->glow = BRIGHT;
    o->timer = 0;
    ObjectSetUpdate(o, LessonAnswersUpdate);
}

/*
 * @routine 8000DF9C LessonTextDraw
 * WHAT IT DOES: Draws the text window: its frame, the text as far as it is told,
 *   and the arrow that asks for a button.
 * HOW: Reads the page from its start each time: codes change the line and the
 *   colour or end the text, letters go through TextDrawAlphabetColour one by one. The
 *   colour is kept in the object, so it is set back first. Every fourth frame
 *   one letter more is told until the page or the text ends, so it is the
 *   drawing that moves the text on.
 * Entry: o, the window. Exit: its state says that the page or the text is out.
 */
void LessonTextDraw(Object *arg) {
    TextWindow *o = (TextWindow *)arg;
    u16 column;
    u16 line;
    s32 i;
    s32 j;
    u16 glyph[2];
    u16 done;
    u16 code;

    SheetSpriteDraw(o->x - 4, o->y + 0x14, SHEET, TOP_LEFT, FULL_SIZE, FULL_SIZE, 0, 0);
    SheetSpriteDraw(o->x + 0xF8, o->y + 0x14, SHEET, TOP_RIGHT, FULL_SIZE, FULL_SIZE, 0, 0);
    for (i = 0; i < 0xF0; i += TILE) {
        SheetSpriteDraw(o->x + i + 0xC, o->y + 0x14, SHEET, TOP, FULL_SIZE, FULL_SIZE, 0, 0);
        SheetSpriteDraw(o->x + i + 0xC, o->y + 0x4C, SHEET, BOTTOM, FULL_SIZE, FULL_SIZE, 0, 0);
    }
    SheetSpriteDraw(o->x - 4, o->y + 0x4C, SHEET, BOTTOM_LEFT, FULL_SIZE, FULL_SIZE, 0, 0);
    SheetSpriteDraw(o->x + 0xF8, o->y + 0x4C, SHEET, BOTTOM_RIGHT, FULL_SIZE, FULL_SIZE, 0, 0);
    for (i = 0; i < 0x30; i += TILE) {
        SheetSpriteDraw(o->x - 4, o->y + i + 0x24, SHEET, LEFT, FULL_SIZE, FULL_SIZE, 0, 0);
        SheetSpriteDraw(o->x + 0xF8, o->y + i + 0x24, SHEET, RIGHT, FULL_SIZE, FULL_SIZE, 0, 0);
    }
    o->colour = 7;
    glyph[1] = TEXT_END;
    i = 0;
    line = 0;
    done = FALSE;
    column = 0;
    for (j = 0; j < o->shown; j++) {
        while (o->text[i] >= TEXT_CODES && o->text[i] != TEXT_BLANK) {
            code = o->text[i];
            if (code == TEXT_END) {
                o->state = SAID_ALL;
                done = TRUE;
                break;
            } else if (code == TEXT_LINE) {
                line += 16;
                column = 0;
                i++;
            } else if (code == TEXT_COLOUR) {
                o->colour = o->text[i + 1];
                i += 2;
            } else if (code == TEXT_PAGE) {
                o->state = SAID_PAGE;
                done = TRUE;
                break;
            }
        }
        if (done == TRUE) {
            glyph[0] = TEXT_BLANK;
        } else {
            glyph[0] = o->text[i];
        }
        TextDrawAlphabetColour(o->x + column, o->y + line + 0x18, glyph, 0, BRIGHT, o->colour, ALPHABET);
        if (done != TRUE) {
            i++;
            column += 16;
        }
    }
    o->timer++;
    if (o->timer == LETTER_FRAMES) {
        o->timer = 0;
        if (done != TRUE) {
            o->shown++;
        }
    }
    if ((o->state == SAID_ALL || o->state == SAID_PAGE) && menu_answer == 0) {
        SheetSpriteDraw(o->x + 0xF4, o->y + 0x48, SHEET, o->blink >= 8, FULL_SIZE, FULL_SIZE, 0, 0);
    }
}

/*
 * @routine 8000E548 LessonTextLeave
 * WHAT IT DOES: Slides the text window down off the screen and ends it.
 * HOW: 16 dots a frame.
 * Entry: o, the window. Exit: nothing.
 */
void LessonTextLeave(TextWindow *o) {
    o->y += 16;
    if (o->y > 0x78) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, LessonTextDraw, o);
    }
}

/*
 * @routine 8000E5A0 LessonTextUpdate
 * WHAT IT DOES: The text window's frame: A or start tells the page at once,
 *   turns the page, or closes the window.
 * HOW: To tell it all it counts the page's letters up to its end. To turn the
 *   page it moves the text on behind the page's end and starts again at one
 *   letter.
 * Entry: o, the window. Exit: menu_answer is 1 when the last page was read.
 */
void LessonTextUpdate(TextWindow *o) {
    s32 more;
    u16 *p;
    u16 c;

    switch (o->state) {
    case SAYING:
        if ((buttons_pressed[0] & BUTTON_A) || (buttons_pressed[0] & BUTTON_START)) {
            more = TRUE;
            p = o->text;
            o->shown = 0;
            while (more) {
                c = *p;
                if (c < 0xFF00) {
                    p++;
                    o->shown++;
                } else {
                    if (c == TEXT_LINE) {
                        p++;
                    }
                    if (c == TEXT_BLANK) {
                        p++;
                        o->shown++;
                    }
                    if (c == TEXT_COLOUR) {
                        p += 2;
                    }
                    if (c == TEXT_PAGE) {
                        more = FALSE;
                    }
                    if (c == TEXT_END) {
                        more = FALSE;
                    }
                }
            }
        }
        break;
    case SAID_ALL:
        o->blink = (o->blink + 1) & 0xF;
        if ((buttons_pressed[0] & BUTTON_A) || (buttons_pressed[0] & BUTTON_START)) {
            SoundPlay(SOUND_PICK, VOLUME);
            o->blink = 0;
            menu_answer = 1;
            if (o->stays == 0) {
                ObjectSetUpdate(o, LessonTextLeave);
            } else {
                ObjectSetUpdate(o, LessonTextStay);
            }
        }
        break;
    case SAID_PAGE:
        o->blink = (o->blink + 1) & 0xF;
        if ((buttons_pressed[0] & BUTTON_A) || (buttons_pressed[0] & BUTTON_START)) {
            SoundPlay(SOUND_PICK, VOLUME);
            while (*o->text != TEXT_PAGE) {
                o->text++;
            }
            o->text++;
            o->state = SAYING;
            o->shown = 1;
            o->timer = 0;
            o->blink = 0;
        }
        break;
    }
    DrawQueueAdd(&front_draw_list, LessonTextDraw, o);
}

/*
 * @routine 8000E7CC LessonTextInit
 * WHAT IT DOES: Starts the window that tells about the lesson's trick.
 * HOW: The text is the lesson's; the window slides away when it is read.
 * Entry: o, the window. Exit: nothing.
 */
void LessonTextInit(TextWindow *o) {
    o->x = -0x80;
    o->y = 4;
    o->state = SAYING;
    o->shown = 1;
    o->colour = 0;
    o->text = lesson_texts[lesson_tried - 1];
    o->stays = 0;
    ObjectSetUpdate(o, LessonTextUpdate);
}

/*
 * @routine 8000E844 LessonTextStay
 * WHAT IT DOES: Keeps the read text window on the screen.
 * HOW: Only puts it in the list of things to draw.
 * Entry: o, the window. Exit: nothing.
 */
void LessonTextStay(TextWindow *o) {
    DrawQueueAdd(&front_draw_list, LessonTextDraw, o);
}

/*
 * @routine 8000E874 LessonTextEndInit
 * WHAT IT DOES: Starts the text window that ends the lessons.
 * HOW: Higher on the screen, and it stays when it is read.
 * Entry: o, the window. Exit: nothing.
 */
void LessonTextEndInit(TextWindow *o) {
    o->x = -0x80;
    o->y = -0x24;
    o->state = SAYING;
    o->shown = 1;
    o->colour = 7;
    o->text = lesson_end_text;
    o->stays = 1;
    ObjectSetUpdate(o, LessonTextUpdate);
}

/*
 * @routine 8000E8CC LessonNameDraw
 * WHAT IT DOES: Draws the lesson's number and, below it, its name.
 * HOW: The number is put into the text as its tenth letter. Each name has a
 *   place of its own, so that it stands in the middle.
 * Entry: o, the object. Exit: nothing.
 */
void LessonNameDraw(LessonName *o) {
    lesson_number_text[9] = lesson_tried;
    TextDrawAlphabetColour(o->x - 0x10, o->y, lesson_number_text, 0, BRIGHT, 5, ALPHABET);
    TextDrawAlphabetColour(lesson_name_x[lesson_tried], o->y + 0x18, lesson_names[lesson_tried - 1], 0, BRIGHT, 4, ALPHABET);
}

/*
 * @routine 8000E99C LessonNameLeave
 * WHAT IT DOES: Slides the lesson's name up off the screen and ends it.
 * HOW: Ten dots a frame.
 * Entry: o, the object. Exit: nothing.
 */
void LessonNameLeave(LessonName *o) {
    o->y -= 10;
    if (o->y < -0xC7) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, LessonNameDraw, o);
    }
}

/*
 * @routine 8000E9F4 LessonNameWait
 * WHAT IT DOES: Keeps the lesson's name until the text has been read.
 * HOW: The text window sets menu_answer.
 * Entry: o, the object. Exit: nothing.
 */
void LessonNameWait(LessonName *o) {
    if (menu_answer == 1) {
        ObjectSetUpdate(o, LessonNameLeave);
    }
    DrawQueueAdd(&front_draw_list, LessonNameDraw, o);
}

/*
 * @routine 8000EA44 LessonNameInit
 * WHAT IT DOES: Starts the lesson's name.
 * HOW: wait is set and never read.
 * Entry: o, the object. Exit: nothing.
 */
void LessonNameInit(LessonName *o) {
    o->x = -0x48;
    o->y = -0x48;
    o->wait = 0x78;
    ObjectSetUpdate(o, LessonNameWait);
}
