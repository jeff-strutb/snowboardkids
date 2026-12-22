/* What stands before the course menu's pictures: the cursor, the heading, the
 * course's facts, the prizes, the board and the text about the course. */
#include "sbk.h"

#define SPRITES MemoryAddress(loaded_blocks[0x21])         /* the menu's sprite sheet */
#define ICON_SPRITES MemoryAddress(loaded_blocks[0x24])
#define PLAYERS 4

typedef struct CourseCursor {
    OBJECT_HEAD(CourseCursor);
    s16 x;      /* 0x18 */
    s16 y;      /* 0x1A: on the first name */
    s16 alpha;  /* 0x1C: 0x100 is solid */
    u8 state;   /* 0x1E */
    u8 phase;   /* 0x1F: of its pulse, 0 to 0x1F */
    u8 step;    /* 0x20: from one name to the next */
} CourseCursor;

/* The heading and the facts. */
typedef struct CoursePart {
    OBJECT_HEAD(CoursePart);
    s16 x;      /* 0x18 */
    s16 y;      /* 0x1A */
    s16 alpha;  /* 0x1C */
    u8 state;   /* 0x1E */
} CoursePart;

/* The prizes and the boards. */
typedef struct CourseBoard {
    OBJECT_HEAD(CourseBoard);
    s16 x;      /* 0x18 */
    s16 y;      /* 0x1A */
    u8 state;   /* 0x1C */
} CourseBoard;

typedef struct CourseText {
    OBJECT_HEAD(CourseText);
    s16 x;      /* 0x18 */
    s16 y;      /* 0x1A */
    s16 alpha;  /* 0x1C */
    u8 state;   /* 0x1E */
    u8 phase;   /* 0x1F */
} CourseText;

/* What the parts of the course menu tell each other. */
typedef struct CourseMenu {
    u8 cursor;          /* 0: the cursor's state */
    u8 confirm;         /* 1: the course text's */
    u8 picture;         /* 2: the first picture's */
    s16 cursor_alpha;   /* 4 */
    u8 cursor_phase;    /* 6 */
    u8 confirm_phase;   /* 7 */
} CourseMenu;

extern s16 loaded_blocks[];        /* what each loaded file is known by */
extern s16 course_lists[][11];    /* the courses in the list's order, by how many are open */
extern u16 course_lengths[];        /* each course's length */
extern u8 course_difficulty[];         /* how hard it is, in half marks */
extern u16 course_prizes[];     /* the prizes for the first three */
extern u16 course_texts[][74];    /* the text about each */
extern u8 skill_course_menu;           /* 1: the course menu of a skill game */
extern s32 save_prize_records[];        /* a figure the save holds for each course */
extern Object *menu_object_b;      /* the text of the course chosen */
extern u8 extra_courses;           /* how many courses are open beyond the six */
extern u16 course_count;          /* how many courses the list has */
extern CourseMenu course_menu;
extern s16 course;          /* the entry the cursor is on */
extern u8 player_count;           /* how many play */
extern void *front_draw_list;        /* the list of things to draw */

void SheetSpriteDraw(s16 x, s16 y, void *sprites, u16 frame, s32 scaleX, s32 scaleY, s32 flip, s32 colour);
void SheetSpriteDrawLit(s16 x, s16 y, void *sprites, u16 frame, s32 scaleX, s32 scaleY, s32 flip, s32 alpha, s32 colour);
void TextDrawColour(s16 x, s16 y, u16 *text, s32 narrow, s32 alpha, s32 colour);
void AsciiTextDraw(s16 x, s16 y, char *text, u16 colour, s32 alpha);
void MenuShadeBoxDraw(s16 x, s16 y, u16 scaleX, u16 scaleY);
void *MemoryAddress(s32 file);
Object *ObjectMake();
void ObjectSetUpdate();
void ObjectFree();
void DrawQueueAdd();
int sprintf(char *out, const char *format, ...);
void SkillCaptionInit();
void SkillLevelTextInit();

/*
 * @routine 80020AE0 CourseCursorDraw
 * WHAT IT DOES: Draws the course menu's cursor behind the name it is on.
 * HOW: One sprite with its own alpha; none once a course has been taken.
 * Entry: the cursor. Exit: nothing.
 */
void CourseCursorDraw(CourseCursor *o) {
    if (o->state < 3) {
        SheetSpriteDrawLit(o->x, o->y + course * o->step, SPRITES, 0x12, 0x20, 0x20, 0, o->alpha, 0);
    }
}

/*
 * @routine 80020B70 CourseCursorUpdate
 * WHAT IT DOES: Runs the course menu's cursor: fades it in, pulses it, holds
 *   it when a course is chosen and hides it when the names move.
 * HOW: Others may set state, alpha and phase through course_menu; the cursor
 *   leaves its state there each frame. The pulse takes 9 from alpha for 16
 *   frames and gives it back for 16.
 * Entry: the cursor. Exit: nothing; it frees itself when the menu is left.
 */
void CourseCursorUpdate(Object *arg) {
    CourseCursor *o = (CourseCursor *)arg;

    if (course_menu.cursor != o->state) {
        o->state = course_menu.cursor;
        o->alpha = course_menu.cursor_alpha;
        o->phase = course_menu.cursor_phase;
    }
    switch (o->state) {
    case 0:
        o->alpha += 0x26;
        if (o->alpha >= 0x100) {
            o->alpha = 0x100;
            o->state = 1;
        }
        break;
    case 1:
        if (o->phase < 0x10) {
            o->alpha -= 9;
        } else {
            o->alpha += 9;
        }
        o->phase = (o->phase + 1) & 0x1F;
        break;
    case 2:
        if (riders[0].menu_stage == 1) {
            o->state = 3;
        }
        break;
    case 3:
        break;
    }
    course_menu.cursor = o->state;
    if (riders[0].menu_stage == 7) {
        ObjectFree(arg);
    } else {
        DrawQueueAdd(&front_draw_list, CourseCursorDraw, arg);
    }
}

/*
 * @routine 80020CEC CourseCursorInit
 * WHAT IT DOES: Sets up the course menu's cursor on the first name, unseen.
 * HOW: Its place and step are those the list of names was given.
 * Entry: the cursor. Exit: nothing.
 */
void CourseCursorInit(CourseCursor *o) {
    s32 step;
    s32 top;

    if (extra_courses == 0) {
        step = 0x18;
        top = -0x50;
    } else if (extra_courses == 1) {
        step = 0x16;
        top = -0x54;
    } else if (extra_courses == 2) {
        step = 0x16;
        top = -0x60;
    } else {
        step = 0x13;
        top = -0x60;
    }
    if (skill_course_menu != 0) {
        top = -0x58;
        step = 0x18;
    }
    o->x = -0x7C;
    o->y = top;
    o->step = step;
    o->alpha = 0;
    o->state = 0;
    o->phase = 0;
    ObjectSetUpdate(o, CourseCursorUpdate);
}

/*
 * @routine 80020D88 CourseHeadingDraw
 * WHAT IT DOES: Draws the course menu's heading.
 * HOW: The sheet's second sprite with its own alpha.
 * Entry: the heading. Exit: nothing.
 */
void CourseHeadingDraw(CoursePart *o) {
    SheetSpriteDrawLit(o->x, o->y, SPRITES, 1, 0x20, 0x20, 0, o->alpha, 0);
}

/*
 * @routine 80020DEC CourseHeadingUpdate
 * WHAT IT DOES: Fades the course menu's heading in, and slides it out to the
 *   right when the menu is left.
 * HOW: States: 0 fades, 1 stands, 2 a course is being confirmed, 3 slides, 4
 *   gone.
 * Entry: the heading. Exit: nothing; it frees itself when it is gone.
 */
void CourseHeadingUpdate(CoursePart *o) {
    switch (o->state) {
    case 0:
        o->alpha += 0x26;
        if (o->alpha >= 0x100) {
            o->alpha = 0x100;
            o->state = 1;
        }
        break;
    case 1:
        if (riders[0].menu_stage == 1) {
            o->state = 2;
        }
        if (riders[0].menu_stage == 7) {
            o->state = 3;
        }
        break;
    case 2:
        if (riders[0].menu_stage == 5) {
            o->state = 1;
        }
        if (riders[0].menu_stage == 7) {
            o->state = 3;
        }
        break;
    case 3:
        o->x += 0x20;
        if (o->x >= 0x94) {
            o->state = 4;
        }
        break;
    }
    if (o->state == 4) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, CourseHeadingDraw, o);
    }
}

/*
 * @routine 80020F44 CourseHeadingInit
 * WHAT IT DOES: Sets up the course menu's heading, unseen.
 * HOW: Its place and state, then on as CourseHeadingUpdate.
 * Entry: the heading. Exit: nothing.
 */
void CourseHeadingInit(CoursePart *o) {
    o->x = -8;
    o->y = -0x5C;
    o->alpha = 0;
    o->state = 0;
    ObjectSetUpdate(o, CourseHeadingUpdate);
}

/*
 * @routine 80020F80 CourseFactsDraw
 * WHAT IT DOES: Draws the facts of the course under the cursor: its length and
 *   how hard it is. None for the way back.
 * HOW: A dark box; the length from course_lengths with its label and unit; a row
 *   of marks from course_difficulty, a half one last when the number is odd.
 * Entry: the facts. Exit: nothing.
 */
void CourseFactsDraw(CoursePart *o) {
    char text[16];
    s32 i;
    s32 x;

    if (course != course_count) {
        MenuShadeBoxDraw(o->x, o->y, 0x3800, 0x5800);
        SheetSpriteDrawLit(o->x + 4, o->y + 4, SPRITES, 0x23, 0x20, 0x20, 0, o->alpha, 0);
        sprintf(text, "%4d", course_lengths[course]);
        AsciiTextDraw(o->x + 8, o->y + 0xC, text, 0, o->alpha);
        SheetSpriteDrawLit(o->x + 0x28, o->y + 0xC, SPRITES, 0x24, 0x20, 0x20, 0, o->alpha, 0);
        SheetSpriteDrawLit(o->x, o->y + 0x14, SPRITES, 0x25, 0x20, 0x20, 0, o->alpha, 0);
        x = 0;
        for (i = 0; i < course_difficulty[course] / 2; i++) {
            SheetSpriteDrawLit(o->x + x + 4, o->y + 0x1C, ICON_SPRITES, 0x25, 0x20, 0x20, 0, o->alpha, 0);
            x += 12;
        }
        if (course_difficulty[course] & 1) {
            SheetSpriteDrawLit(o->x + x + 4, o->y + 0x1C, ICON_SPRITES, 0x26, 0x20, 0x20, 0, o->alpha, 0);
        }
    }
}

/*
 * @routine 8002127C CourseFactsUpdate
 * WHAT IT DOES: Fades the course's facts in, and slides them out to the right
 *   when the menu is left.
 * HOW: The states of CourseHeadingUpdate.
 * Entry: the facts. Exit: nothing; they free themselves when they are gone.
 */
void CourseFactsUpdate(CoursePart *o) {
    switch (o->state) {
    case 0:
        o->alpha += 0x26;
        if (o->alpha >= 0x100) {
            o->alpha = 0x100;
            o->state = 1;
        }
        break;
    case 1:
        if (riders[0].menu_stage == 1) {
            o->state = 2;
        }
        if (riders[0].menu_stage == 7) {
            o->state = 3;
        }
        break;
    case 2:
        if (riders[0].menu_stage == 5) {
            o->state = 1;
        }
        if (riders[0].menu_stage == 7) {
            o->state = 3;
        }
        break;
    case 3:
        o->x += 0x20;
        if (o->x >= 0x94) {
            o->state = 4;
        }
        break;
    }
    if (o->state == 4) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, CourseFactsDraw, o);
    }
}

/*
 * @routine 800213D4 CourseFactsInit
 * WHAT IT DOES: Sets up the course's facts, unseen.
 * HOW: Their place and state, then on as CourseFactsUpdate.
 * Entry: the facts. Exit: nothing.
 */
void CourseFactsInit(CoursePart *o) {
    o->x = 0x48;
    o->y = 0x34;
    o->alpha = 0;
    o->state = 0;
    ObjectSetUpdate(o, CourseFactsUpdate);
}

/*
 * @routine 80021410 CoursePrizesDraw
 * WHAT IT DOES: Draws what there is to win on the course chosen: for one
 *   player the three prizes and the figure his save holds for the course, for
 *   more each player's own number (races_won).
 * HOW: Two sprites with the labels, the numbers over them in lines of 8.
 * Entry: the prizes. Exit: nothing.
 */
void CoursePrizesDraw(CourseBoard *o) {
    s32 i;
    s16 *courses;
    char text[12];

    courses = course_lists[extra_courses];
    if (player_count == 1) {
        SheetSpriteDraw(o->x, o->y, SPRITES, 0x21, 0x20, 0x20, 0, 0);
        SheetSpriteDraw(o->x + 0x30, o->y, SPRITES, 0x22, 0x20, 0x20, 0, 0);
        sprintf(text, "%5d", save_prize_records[courses[course]]);
        AsciiTextDraw(o->x + 0x14, o->y + 0x2A, text, 0, 0x100);
        for (i = 0; i < 3; i++) {
            sprintf(text, "%5d", course_prizes[course * 3 + i]);
            AsciiTextDraw(o->x + 0x28, o->y + i * 8 + 9, text, 0, 0x100);
        }
    } else {
        SheetSpriteDraw(o->x, o->y, SPRITES, 0x26, 0x20, 0x20, 0, 0);
        SheetSpriteDraw(o->x, o->y + 0x10, SPRITES, 0x27, 0x20, 0x20, 0, 0);
        for (i = 0; i < PLAYERS; i++) {
            sprintf(text, "%2d", riders[i].races_won);
            AsciiTextDraw(o->x + 0x40, o->y + i * 8 + 0x10, text, 0, 0x100);
        }
    }
}

/*
 * @routine 8002172C CoursePrizesUpdate
 * WHAT IT DOES: Slides the prizes in from the left, and out again when the
 *   course is refused or taken.
 * HOW: For one player they stop 8 further in. When a refused course's are out
 *   the menu's stage goes from 3 to 4, which lets the names come back.
 * Entry: the prizes. Exit: nothing; they free themselves when they are gone.
 */
void CoursePrizesUpdate(CourseBoard *o) {
    s32 stop;

    switch (o->state) {
    case 0:
        if (player_count == 1) {
            stop = -0x78;
        } else {
            stop = -0x80;
        }
        o->x += 0x20;
        if (o->x >= stop) {
            o->x = stop;
            o->state = 1;
        }
        break;
    case 1:
        if (riders[0].menu_stage == 3 || riders[0].menu_stage == 7) {
            o->state = 2;
        }
        break;
    case 2:
        o->x -= 0x20;
        if (o->x < -0x107) {
            o->state = 3;
        }
        break;
    case 3:
        break;
    }
    if (o->state == 3) {
        ObjectFree(o);
        if (riders[0].menu_stage == 3) {
            riders[0].menu_stage = 4;
        }
    } else {
        DrawQueueAdd(&front_draw_list, CoursePrizesDraw, o);
    }
}

/*
 * @routine 8002186C CoursePrizesInit
 * WHAT IT DOES: Sets up the prizes, left of the screen.
 * HOW: Their place and state, then on as CoursePrizesUpdate.
 * Entry: the prizes. Exit: nothing.
 */
void CoursePrizesInit(CourseBoard *o) {
    o->x = -0x108;
    o->y = -0x50;
    o->state = 0;
    ObjectSetUpdate(o, CoursePrizesUpdate);
}

/*
 * @routine 800218A4 CourseBoardDraw
 * WHAT IT DOES: Draws the board under the text about a race's course.
 * HOW: Four sprites, 0x40 apart.
 * Entry: the board. Exit: nothing.
 */
void CourseBoardDraw(CourseBoard *o) {
    SheetSpriteDraw(o->x, o->y, SPRITES, 3, 0x20, 0x20, 0, 0);
    SheetSpriteDraw(o->x + 0x40, o->y, SPRITES, 4, 0x20, 0x20, 0, 0);
    SheetSpriteDraw(o->x, o->y + 0x40, SPRITES, 5, 0x20, 0x20, 0, 0);
    SheetSpriteDraw(o->x + 0x40, o->y + 0x40, SPRITES, 6, 0x20, 0x20, 0, 0);
}

/*
 * @routine 800219E4 CourseBoardUpdate
 * WHAT IT DOES: Slides the race's board in from the left, makes the text on
 *   it, and slides it out when the course is refused or taken.
 * HOW: 0x20 a frame both ways. The text is kept in menu_object_b.
 * Entry: the board. Exit: nothing; it frees itself when it is gone.
 */
void CourseBoardUpdate(CourseBoard *o) {
    switch (o->state) {
    case 0:
        o->x += 0x20;
        if (o->x >= -0x88) {
            o->x = -0x88;
            o->state = 1;
            menu_object_b = ObjectMake(SkillCaptionInit, 0, 0x63);
        }
        break;
    case 1:
        if (riders[0].menu_stage == 3 || riders[0].menu_stage == 7) {
            o->state = 2;
        }
        break;
    case 2:
        o->x -= 0x20;
        if (o->x < -0x107) {
            o->state = 3;
        }
        break;
    case 3:
        o->state = 4;
        break;
    }
    if (o->state == 4) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, CourseBoardDraw, o);
    }
}

/*
 * @routine 80021B20 CourseBoardInit
 * WHAT IT DOES: Sets up the race's board, left of the screen.
 * HOW: Its place and state, then on as CourseBoardUpdate.
 * Entry: the board. Exit: nothing.
 */
void CourseBoardInit(CourseBoard *o) {
    o->x = -0x108;
    o->y = -0x18;
    o->state = 0;
    ObjectSetUpdate(o, CourseBoardUpdate);
}

/*
 * @routine 80021B58 SkillCourseBoardDraw
 * WHAT IT DOES: Draws the board under the text about a skill game's course.
 * HOW: Four sprites, 0x40 apart.
 * Entry: the board. Exit: nothing.
 */
void SkillCourseBoardDraw(CourseBoard *o) {
    SheetSpriteDraw(o->x, o->y, SPRITES, 3, 0x20, 0x20, 0, 0);
    SheetSpriteDraw(o->x + 0x40, o->y, SPRITES, 4, 0x20, 0x20, 0, 0);
    SheetSpriteDraw(o->x, o->y + 0x40, SPRITES, 5, 0x20, 0x20, 0, 0);
    SheetSpriteDraw(o->x + 0x40, o->y + 0x40, SPRITES, 6, 0x20, 0x20, 0, 0);
}

/*
 * @routine 80021C98 SkillCourseBoardUpdate
 * WHAT IT DOES: Slides the skill game's board in from the left with the list,
 *   out while a course is being confirmed, and in again if it is refused.
 * HOW: States: 0 the first way in, 1 stands, 2 out, 3 waits for the names, 4
 *   in again, 5 out for good, 6 a frame more, 7 gone. The text is made once.
 * Entry: the board. Exit: nothing; it frees itself when it is gone.
 */
void SkillCourseBoardUpdate(CourseBoard *o) {
    switch (o->state) {
    case 0:
        o->x += 0x20;
        if (o->x >= -0x88) {
            o->x = -0x88;
            o->state = 1;
            ObjectMake(SkillLevelTextInit, 0, 0x63);
        }
        break;
    case 1:
        if (riders[0].menu_stage == 7) {
            o->state = 5;
        }
        if (riders[0].menu_stage == 1) {
            o->state = 2;
        }
        break;
    case 2:
        o->x -= 0x20;
        if (o->x < -0x127) {
            o->state = 3;
            o->x = -0x128;
        }
        break;
    case 3:
        if (riders[0].menu_stage == 5) {
            o->state = 4;
        }
        break;
    case 4:
        o->x += 0x20;
        if (o->x >= -0x88) {
            o->x = -0x88;
            o->state = 1;
        }
        break;
    case 5:
        o->x -= 0x20;
        if (o->x < -0x107) {
            o->state = 6;
        }
        break;
    case 6:
        o->state = 7;
        break;
    }
    if (o->state == 7) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, SkillCourseBoardDraw, o);
    }
}

/*
 * @routine 80021E70 SkillCourseBoardInit
 * WHAT IT DOES: Sets up the skill game's board, left of the screen.
 * HOW: Its place and state, then on as SkillCourseBoardUpdate.
 * Entry: the board. Exit: nothing.
 */
void SkillCourseBoardInit(CourseBoard *o) {
    o->x = -0x128;
    o->y = 8;
    o->state = 0;
    ObjectSetUpdate(o, SkillCourseBoardUpdate);
}

/*
 * @routine 80021EA8 CourseTextDraw
 * WHAT IT DOES: Writes the text about the course chosen for a race, with a
 *   button that moves while the menu waits for the answer.
 * HOW: The text by the entry the cursor is on; the button's two frames take
 *   turns every 8 frames.
 * Entry: the text. Exit: nothing.
 */
void CourseTextDraw(CourseText *o) {
    u16 *text;

    text = course_texts[course];
    TextDrawColour(o->x, o->y, text, 1, o->alpha, 0);
    if (o->state == 2) {
        SheetSpriteDraw(o->x + 0x60, o->y + 0x40, ICON_SPRITES, (o->phase >= 8) + 5, 0x20, 0x20, 0, 0);
    }
}

/*
 * @routine 80021F80 CourseTextUpdate
 * WHAT IT DOES: Runs the text about the course chosen for a race: fades it in,
 *   waits for the answer, slides it out to the left.
 * HOW: Others may set its state and phase through course_menu; it leaves them
 *   there each frame and clears them when it goes. States: 0 a frame's wait, 1
 *   fades, 2 waits for a button, 3 the question is open, 4 it is answered, 5
 *   slides, 6 gone.
 * Entry: the text. Exit: nothing; it frees itself and empties menu_object_b.
 */
void CourseTextUpdate(Object *arg) {
    CourseText *o = (CourseText *)arg;

    if (course_menu.confirm != o->state) {
        o->state = course_menu.confirm;
        o->phase = course_menu.confirm_phase;
    }
    switch (o->state) {
    case 0:
        o->phase++;
        if (o->phase == 2) {
            o->state = 1;
            o->phase = 0;
        }
        break;
    case 1:
        o->alpha += 0x30;
        if (o->alpha >= 0x100) {
            o->alpha = 0x100;
            o->state = 2;
        }
        break;
    case 2:
        o->phase = (o->phase + 1) & 0xF;
        if (riders[0].menu_stage == 3) {
            o->state = 5;
        }
        break;
    case 3:
        o->phase = 0;
        break;
    case 4:
        o->phase++;
        if (riders[0].menu_stage == 3 || riders[0].menu_stage == 7) {
            o->state = 5;
        }
        break;
    case 5:
        o->x -= 0x20;
        if (o->x < -0xFF) {
            o->state = 6;
        }
        break;
    case 6:
        break;
    }
    course_menu.confirm = o->state;
    course_menu.confirm_phase = o->phase;
    if (o->state == 6) {
        ObjectFree(arg);
        menu_object_b = NULL;
        course_menu.confirm = 0;
        course_menu.confirm_phase = 0;
    } else {
        DrawQueueAdd(&front_draw_list, CourseTextDraw, arg);
    }
}
