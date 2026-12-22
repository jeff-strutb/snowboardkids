/* The course menu's list as the skill games have it: three courses for the
 * speed and the shoot game, one for the trick game, and the way back. */
#include "sbk.h"

#define ENTRIES 4
#define TRICK_GAME 2
#define SPRITES MemoryAddress(loaded_blocks[0x21])   /* the menu's sprite sheet */
#define X_HIDDEN (-0x104)
#define X_SHOWN (-0x7C)
#define Y_CHOSEN (-0x58)

/* The same record as the other course list's, which has room for 11 names. */
typedef struct SkillGameNames {
    OBJECT_HEAD(SkillGameNames);
    s16 x[11];      /* 0x18: each name slides in by itself */
    s16 y[11];      /* 0x2E */
    s16 top;        /* 0x44: y of the first */
    u8 state;       /* 0x46 */
    u8 timer;       /* 0x47 */
    u8 count;       /* 0x48: how many names have been let in */
    u8 step;        /* 0x49: from one name to the next */
} SkillGameNames;

enum { SLIDE_IN, WAIT, CLEAR, LIFT, CONFIRM, LOWER, REFILL, LEAVE, OUT, GONE, LEAVE_CHOSEN };

extern s16 loaded_blocks[];        /* what each loaded file is known by */
extern u8 choice_blink;           /* the blink after a choice, 1 to 7 */
extern Object *menu_object_b;      /* the text of the course chosen */
extern Object *menu_object_c;      /* the first course's picture */
extern s16 course;          /* the entry the cursor is on */
extern u8 skill_game;           /* which skill game: 0 speed, 1 shoot, 2 trick */
extern void *front_draw_list;        /* the list of things to draw */

void SheetSpriteDraw(s16 x, s16 y, void *sprites, u16 frame, s32 scaleX, s32 scaleY, s32 flip, s32 colour);
void *MemoryAddress(s32 file);
Object *ObjectMake();
void ObjectSetUpdate();
void ObjectFree();
void DrawQueueAdd();
void CoursePictureFirstInit();
void CoursePictureSecondInit();
void CoursePictureThirdInit();
void CoursePictureReturnInit();
void SkillCourseBoardInit();
void RecordPanelInit();
void StartSignInit();

/*
 * @routine 8001C96C SkillCourseNamesDraw
 * WHAT IT DOES: Draws the names in a skill game's course menu, each with its
 *   number.
 * HOW: The first name is another one in the trick game, and the last is the
 *   way back, without a number. The chosen one blinks after A was pressed.
 * Entry: the list. Exit: nothing.
 */
void SkillCourseNamesDraw(Object *object) {
    SkillGameNames *o = (SkillGameNames *)object;
    s32 i;
    u16 colour;
    u16 frame;
    u16 more;

    if (skill_game < TRICK_GAME) {
        more = 2;
    } else {
        more = 0;
    }
    for (i = 0; i < o->count; i++) {
        colour = 0;
        if (i == 0) {
            if (skill_game == TRICK_GAME) {
                frame = 0x1D;
            } else {
                frame = 0x1C;
            }
            if (i == course && choice_blink > 0 && choice_blink < 8 && (choice_blink & 1)) {
                colour = 0xFF;
            }
            SheetSpriteDraw(o->x[i], o->y[i], SPRITES, frame, 0x20, 0x20, 0, colour);
        } else if (i == more + 1) {
            if (i == course && choice_blink > 0 && choice_blink < 8 && (choice_blink & 1)) {
                colour = 0xFF;
            }
            SheetSpriteDraw(o->x[i], o->y[i], SPRITES, 0x20, 0x20, 0x20, 0, colour);
        } else {
            if (i == course && choice_blink > 0 && choice_blink < 8 && (choice_blink & 1)) {
                colour = 0xFF;
            }
            SheetSpriteDraw(o->x[i], o->y[i], SPRITES, i + 0x12, 0x20, 0x20, 0, colour);
        }
        if (i != more + 1) {
            SheetSpriteDraw(o->x[i] - 0x10, o->y[i], SPRITES, i + 0x29, 0x20, 0x20, 0, 0);
        }
    }
}

/*
 * @routine 8001CC10 SkillCourseNamesUpdate
 * WHAT IT DOES: Runs the names in a skill game's course menu, as
 *   CourseNamesUpdate does the race's.
 * HOW: When the last name is let in it makes the pictures and the board. When
 *   the menu is left while a course is being confirmed, only the chosen name
 *   is there to slide out.
 * Entry: the list. Exit: nothing; it frees itself when the names are gone.
 */
void SkillCourseNamesUpdate(Object *object) {
    SkillGameNames *o = (SkillGameNames *)object;
    s32 i;
    s32 moving;
    u8 more;

    if (skill_game < TRICK_GAME) {
        more = 2;
    } else {
        more = 0;
    }
    switch (o->state) {
    case SLIDE_IN:
        moving = 0;
        for (i = 0; i < o->count; i++) {
            if (o->x[i] < X_SHOWN) {
                o->x[i] += 0x10;
                moving++;
                if (o->x[i] >= X_SHOWN) {
                    o->x[i] = X_SHOWN;
                }
            }
        }
        o->timer++;
        if ((o->timer & 1) == 0 && o->count < more + 2) {
            o->count++;
            if (o->count == more + 2) {
                menu_object_c = ObjectMake(CoursePictureFirstInit, 0, 0x59);
                if (skill_game < TRICK_GAME) {
                    ObjectMake(CoursePictureSecondInit, 0, 0x5A);
                    ObjectMake(CoursePictureThirdInit, 0, 0x5B);
                }
                ObjectMake(CoursePictureReturnInit, 0, 0x5C);
                ObjectMake(SkillCourseBoardInit, 0, 0x62);
            }
        }
        if (moving == 0) {
            o->state = WAIT;
        }
        break;
    case WAIT:
        if (riders[0].menu_stage == 7) {
            o->state = LEAVE;
        }
        if (riders[0].menu_stage == 1) {
            o->state = CLEAR;
        }
        break;
    case CLEAR:
        for (i = 0; i < o->count; i++) {
            if (i != course) {
                o->x[i] -= 0x20;
            }
        }
        if (course != 0) {
            if (o->x[0] < -0x103) {
                o->state = LIFT;
            }
        } else {
            if (o->x[1] < -0x103) {
                o->state = LIFT;
            }
        }
        break;
    case LIFT:
        o->y[course] -= o->step;
        if (o->y[course] < Y_CHOSEN + 1) {
            o->y[course] = Y_CHOSEN;
            o->state = CONFIRM;
            ObjectMake(RecordPanelInit, 0, 0x62);
            menu_object_b = ObjectMake(StartSignInit, 0, 0x63);
        }
        break;
    case CONFIRM:
        if (riders[0].menu_stage == 4) {
            o->state = LOWER;
        }
        if (riders[0].menu_stage == 7) {
            o->state = LEAVE_CHOSEN;
        }
        break;
    case LOWER:
        o->y[course] += o->step;
        if (o->y[course] >= o->top + course * o->step) {
            o->y[course] = o->top + course * o->step;
            o->state = REFILL;
        }
        break;
    case REFILL:
        for (i = 0; i < more + 2; i++) {
            if (i != course) {
                o->x[i] += 0x20;
            }
        }
        if (course != 0) {
            if (o->x[0] >= X_SHOWN) {
                o->state = WAIT;
            }
        } else {
            if (o->x[1] >= X_SHOWN) {
                o->state = WAIT;
            }
        }
        if (o->state == WAIT) {
            riders[0].menu_stage = 5;
        }
        break;
    case LEAVE:
        for (i = 0; i < o->count; i++) {
            o->x[i] -= 0x20;
        }
        if (o->x[0] < -0x103) {
            o->state = OUT;
        }
        break;
    case OUT:
        o->state = GONE;
        break;
    case LEAVE_CHOSEN:
        o->x[course] -= 0x20;
        if (o->x[course] < -0x103) {
            o->state = OUT;
        }
        break;
    case GONE:
        break;
    }
    if (o->state == GONE) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, SkillCourseNamesDraw, o);
    }
}

/*
 * @routine 8001D254 SkillCourseNamesInit
 * WHAT IT DOES: Sets up the list of names in a skill game's course menu, all
 *   off the screen.
 * HOW: Four entries, 0x18 apart.
 * Entry: the list. Exit: nothing.
 */
void SkillCourseNamesInit(SkillGameNames *o) {
    s32 i;

    o->top = -0x58;
    o->step = 0x18;
    for (i = 0; i < ENTRIES; i++) {
        o->x[i] = X_HIDDEN;
        o->y[i] = o->top + i * o->step;
    }
    o->timer = 0;
    o->count = 1;
    o->state = SLIDE_IN;
    ObjectSetUpdate(o, SkillCourseNamesUpdate);
}
