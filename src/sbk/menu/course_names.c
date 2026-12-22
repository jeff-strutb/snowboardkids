/* The course menu's list: the names of the courses that are open, and the way
 * back as the last entry. The race's and the time attack's. */
#include "sbk.h"

#define ENTRIES 11
#define SPRITES MemoryAddress(loaded_blocks[0x21])         /* the menu's sprite sheet */
#define PLACE_SPRITES MemoryAddress(loaded_blocks[0x24])   /* first, second, third */
#define X_HIDDEN (-0x104)
#define X_SHOWN (-0x7C)
#define Y_CHOSEN (-0x60)

typedef struct CourseNames {
    OBJECT_HEAD(CourseNames);
    s16 x[ENTRIES]; /* 0x18: each name slides in by itself */
    s16 y[ENTRIES]; /* 0x2E */
    s16 top;        /* 0x44: y of the first */
    u8 state;       /* 0x46 */
    u8 timer;       /* 0x47 */
    u8 count;       /* 0x48: how many names have been let in */
    u8 step;        /* 0x49: from one name to the next */
} CourseNames;

enum { SLIDE_IN, WAIT, CLEAR, LIFT, CONFIRM, LOWER, REFILL, LEAVE };

extern s16 loaded_blocks[];        /* what each loaded file is known by */
extern s16 course_lists[][ENTRIES];  /* the courses in the list's order, by how many are open */
extern s16 skill_course_list[];        /* the same for the skill games */
extern s16 trick_course_list[];
extern u8 choice_blink;           /* the blink after a choice, 1 to 7 */
extern u8 menu_mode;           /* the mode chosen in the main menu */
extern u8 best_places[];         /* the best place on each course, 0 none yet */
extern Object *menu_object_b;      /* the text of the course chosen */
extern Object *menu_object_c;      /* the first course's picture */
extern u8 extra_courses;           /* how many courses are open beyond the six */
extern u16 course_count;          /* how many courses the list has */
extern s16 course;          /* the entry the cursor is on */
extern u8 player_count;           /* how many play */
extern u8 skill_game;           /* which skill game */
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
void CoursePictureFourthInit();
void CoursePictureFifthInit();
void CoursePictureSixthInit();
void CoursePictureSeventhInit();
void CoursePictureEighthInit();
void CoursePictureNinthInit();
void CoursePictureReturnInit();
void CoursePrizesInit();
void CourseBoardInit();
void RecordPanelInit();
void StartSignInit();

/*
 * @routine 8001BD70 CourseNamesDraw
 * WHAT IT DOES: Draws the names in the course menu, each with its number or
 *   the place the player once took there.
 * HOW: The first and the last name have sprites of their own. The chosen one
 *   blinks after A was pressed. The place shows for one player only and is
 *   coloured by it. The skill games' lists are looked up here too, though
 *   another object draws those, and with other bounds than the menu's.
 * Entry: the list. Exit: nothing.
 */
void CourseNamesDraw(Object *object) {
    CourseNames *o = (CourseNames *)object;
    s16 *courses;
    s32 i;
    u16 colour;

    if (menu_mode == 0 || menu_mode == 2) {
        courses = course_lists[extra_courses];
    } else if (skill_game >= 3) {
        courses = skill_course_list;
    } else {
        courses = trick_course_list;
    }
    for (i = 0; i < o->count; i++) {
        colour = 0;
        if (i == 0) {
            if (i == course && choice_blink > 0 && choice_blink < 8 && (choice_blink & 1)) {
                colour = 0xFF;
            }
            SheetSpriteDraw(o->x[i], o->y[i], SPRITES, 0x1C, 0x20, 0x20, 0, colour);
        } else if (i == course_count) {
            if (course == course_count&& choice_blink > 0 && choice_blink < 8 && (choice_blink & 1)) {
                colour = 0xFF;
            }
            if (player_count == 1) {
                SheetSpriteDraw(o->x[i], o->y[i], SPRITES, 0x1B, 0x20, 0x20, 0, colour);
            } else {
                SheetSpriteDraw(o->x[i], o->y[i], SPRITES, 0x1E, 0x20, 0x20, 0, colour);
            }
        } else {
            if (i == course && choice_blink > 0 && choice_blink < 8 && (choice_blink & 1)) {
                colour = 0xFF;
            }
            SheetSpriteDraw(o->x[i], o->y[i], SPRITES, i + 0x12, 0x20, 0x20, 0, colour);
        }
        if (i != course_count) {
            if (player_count == 1 && best_places[courses[i]] != 0) {
                SheetSpriteDraw(o->x[i] - 0x10, o->y[i], PLACE_SPRITES, i + 0x1A, 0x20, 0x20, 0, best_places[courses[i]] + 6);
            } else {
                SheetSpriteDraw(o->x[i] - 0x10, o->y[i], SPRITES, i + 0x29, 0x20, 0x20, 0, 0);
            }
        }
    }
}

/*
 * @routine 8001C158 CourseNamesUpdate
 * WHAT IT DOES: Runs the course menu's names: slides them in, clears all but
 *   the chosen one away and lifts that to the top while the player confirms,
 *   puts the list back if he does not, slides it out when the menu is left.
 * HOW: When the last name is let in the pictures are made, one for each open
 *   course and one for the way back. When the chosen name is at the top, the
 *   objects that show the course and ask the player are made; the time attack
 *   has others than the race. The menu's stage is 1 for chosen, 4 for refused,
 *   5 for the list being whole again, 7 for left.
 * Entry: the list. Exit: nothing; it frees itself when the names are gone.
 */
void CourseNamesUpdate(Object *object) {
    CourseNames *o = (CourseNames *)object;
    s32 i;
    s32 moving;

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
        if ((o->timer & 1) == 0 && o->count < course_count + 1) {
            o->count++;
            if (o->count == course_count + 1) {
                menu_object_c = ObjectMake(CoursePictureFirstInit, 0, 0x58);
                ObjectMake(CoursePictureSecondInit, 0, 0x59);
                ObjectMake(CoursePictureThirdInit, 0, 0x5A);
                ObjectMake(CoursePictureFourthInit, 0, 0x5B);
                ObjectMake(CoursePictureFifthInit, 0, 0x5C);
                ObjectMake(CoursePictureSixthInit, 0, 0x5D);
                if (extra_courses != 0) {
                    ObjectMake(CoursePictureSeventhInit, 0, 0x5E);
                    if (extra_courses >= 2) {
                        ObjectMake(CoursePictureEighthInit, 0, 0x5F);
                        if (extra_courses >= 3) {
                            ObjectMake(CoursePictureNinthInit, 0, 0x60);
                        }
                    }
                }
                ObjectMake(CoursePictureReturnInit, 0, 0x61);
            }
        }
        if (moving == 0) {
            o->state = WAIT;
        }
        break;
    case WAIT:
        if (riders[0].menu_stage == 1) {
            o->state = CLEAR;
        }
        if (riders[0].menu_stage == 7) {
            o->state = LEAVE;
        }
        break;
    case CLEAR:
        for (i = 0; i < ENTRIES; i++) {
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
            if (menu_mode == 2) {
                menu_object_b = ObjectMake(StartSignInit, 0, 0x62);
                ObjectMake(RecordPanelInit, 0, 0x63);
            } else {
                ObjectMake(CoursePrizesInit, 0, 0x61);
                ObjectMake(CourseBoardInit, 0, 0x62);
            }
        }
        break;
    case CONFIRM:
        if (riders[0].menu_stage == 4) {
            o->state = LOWER;
        }
        if (riders[0].menu_stage == 7) {
            o->state = LEAVE;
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
        for (i = 0; i < course_count + 1; i++) {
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
        for (i = 0; i < course_count + 1; i++) {
            o->x[i] -= 0x20;
        }
        break;
    }
    if (o->state == LEAVE && o->x[0] < -0x103) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, CourseNamesDraw, o);
    }
}

/*
 * @routine 8001C83C CourseNamesInit
 * WHAT IT DOES: Sets up the course menu's list of names, all off the screen.
 * HOW: The more courses are open, the higher the list starts and the closer
 *   the names stand.
 * Entry: the list. Exit: nothing.
 */
void CourseNamesInit(CourseNames *o) {
    u32 i;
    s32 top;
    u8 step;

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
    o->top = top;
    o->step = step;
    for (i = 0; i < ENTRIES; i++) {
        o->x[i] = X_HIDDEN;
        o->y[i] = top + i * step;
    }
    o->timer = 0;
    o->count = 1;
    o->state = SLIDE_IN;
    ObjectSetUpdate(o, CourseNamesUpdate);
}
