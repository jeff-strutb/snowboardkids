/* The screen where the course is chosen. */
#include "menu.h"

#define PRESS_UP 0x10800      /* the cross or the stick */
#define PRESS_DOWN 0x20400
#define PRESS_RIGHT 0x40100
#define PRESS_LEFT 0x80200
#define BTN_A 0x8000
#define BTN_B 0x4000
#define BTN_START 0x1000

#define SND_CHOOSE 1
#define SND_OK 0x18
#define SND_MOVE 0x19
#define VOLUME 50

#define BLACK 255
#define FADE_STEP 36

#define COURSES 11
#define PLACES 5
#define NO_COURSE (-1)        /* ends a list of courses */

/* the question's step: which of its two answers is lit */
#define ANSWER_1 3
#define ANSWER_2 4

extern u8 draw_wait_length;
extern s16 screen_dark;        /* how dark the picture is, 0 to 255 */
extern u8 choice_blink;         /* ticks since the choice was made */
extern u8 menu_mode;         /* the game chosen */
extern s16 menu_question_step[4];     /* each player's step through a question */
extern u8 skill_course_menu;
extern u16 menu_hold_frames[4];     /* how long the cross has been held, in ticks */
extern u8 menu_cancelled;         /* the player is on the way back */
extern u8 extra_courses;         /* the furthest any player has come */
extern u16 course_count;        /* how many courses are on the list */
extern s16 *course_list;       /* the list of courses */
extern s16 course;        /* the course, on this screen its place on the list */
extern u8 player_count;         /* how many players */
extern u8 skill_game;
extern s32 scene_signal;        /* the line chosen */
extern MenuTask *current_task;      /* the task being run */
extern u8 frames_free;         /* 2 once the last frame is off the screen */
extern u8 drawing_off;         /* stop drawing: the screen is to change */
extern s32 buttons_held[4];     /* the buttons held */
extern s32 buttons_pressed[4];     /* the buttons just pressed */

/*
 * @routine 80005C70 CourseSelectReturn
 * WHAT IT DOES: Goes on to the choosing of the course from a screen that has
 *   the pictures loaded.
 * HOW: Finds the highest rank among the players, takes the list of courses it
 *   opens, or the short lists of the game skill_course_menu marks, and turns the
 *   course in course into its place on the list.
 * Entry: nothing. Exit: nothing; the next tick runs CourseSelectRun. course_list
 *   the list, course_count its length.
 */
void CourseSelectReturn(void) {
    s32 i;
    s32 j;

    current_task->fade = 0;
    SongPlay(2);
    ObjectMake(SkillCourseNamesInit, 0, 99);
    current_task->cursor = 0;
    choice_blink = 0;
    menu_cancelled = 0;
    riders[0].menu_stage = 0;
    menu_hold_frames[0] = 0;
    menu_question_step[0] = 0;
    screen_dark = current_task->fade;
    for (i = 0; i < player_count; i++) {
        if (extra_courses < save_records[i].courses_open) {
            extra_courses = save_records[i].courses_open;
        }
    }
    menu_object_a = NULL;
    menu_object_b = NULL;
    menu_object_c = NULL;
    TaskSetStep(CourseSelectRun, 0);
    ObjectsRun();
    if (skill_course_menu == 1) {
        if (skill_game < 2) {
            course_list = skill_course_list;
            if (course != 9 && course != 0 && course != 1) {
                course = 9;
            }
        } else {
            course_list = trick_course_list;
            course = 7;
        }
    } else {
        course_list = course_lists[extra_courses];
        if (course == NO_COURSE) {
            course = 9;
        }
    }
    for (i = 0; i < 10; i++) {
        if (course == course_list[i]) {
            course = i;
            break;
        }
    }
    course_count = 0;
    for (j = 0; j < 10; j++) {
        if (course_list[j] == NO_COURSE) {
            break;
        }
        course_count++;
    }
    course_menu.cursor = 0;
    course_menu.confirm = 0;
    course_menu.picture = 0;
    course_menu.cursor_alpha = 0;
    course_menu.cursor_phase = 0;
    course_menu.confirm_phase = 0;
}

/*
 * @routine 80005F18 CourseSelectSetup
 * WHAT IT DOES: Sets up the choosing of the course from nothing.
 * HOW: Loads the pictures and makes the backdrop's object; the second game has
 *   one picture and one object more and does not fade in. The rest as
 *   CourseSelectReturn.
 * Entry: nothing. Exit: nothing; the next tick runs CourseSelectRun.
 */
void CourseSelectSetup(void) {
    s32 i;
    s32 j;

    SongPlay(2);
    ViewsReset();
    ViewOpen(0, 160, 120, 288, 208, 320, 240, 1.3333334f);
    draw_wait_length = 0;
    FileLoad(FILE_MAIN_MENU_SPRITES, 33);
    FileLoad(FILE_BIG_LETTERS, 34);
    FileLoad(FILE_NARROW_LETTERS, 35);
    FileLoad(FILE_MENU_WINDOWS, 36);
    FileLoad(FILE_MENU_BACKGROUND, 38);
    FileLoad(FILE_PANEL_SPRITES, 31);
    ObjectListInit(0);
    ObjectMake(MenuBackgroundInit, 0, 94);
    if (menu_mode == 1) {
        FileLoad(FILE_SKILL_MENU_PICTURES, 37);
        ObjectMake(SkillCourseNamesInit, 0, 99);
        current_task->fade = 0;
    } else {
        current_task->fade = BLACK;
    }
    current_task->cursor = 0;
    choice_blink = 0;
    menu_cancelled = 0;
    scene_signal = 0;
    riders[0].menu_stage = 0;
    menu_hold_frames[0] = 0;
    menu_question_step[0] = 0;
    screen_dark = current_task->fade;
    for (i = 0; i < player_count; i++) {
        if (extra_courses < save_records[i].courses_open) {
            extra_courses = save_records[i].courses_open;
        }
    }
    menu_object_a = NULL;
    menu_object_b = NULL;
    menu_object_c = NULL;
    TaskSetStep(CourseSelectRun, 0);
    if (skill_course_menu == 1) {
        if (skill_game < 2) {
            course_list = skill_course_list;
            if (course != 9 && course != 0 && course != 1) {
                course = 9;
            }
        } else {
            course_list = trick_course_list;
            course = 7;
        }
    } else {
        course_list = course_lists[extra_courses];
        if (course == NO_COURSE) {
            course = 9;
        }
    }
    for (i = 0; i < 10; i++) {
        if (course == course_list[i]) {
            course = i;
            break;
        }
    }
    course_count = 0;
    for (j = 0; j < 10; j++) {
        if (course_list[j] == NO_COURSE) {
            break;
        }
        course_count++;
    }
    course_menu.cursor = 0;
    course_menu.confirm = 0;
    course_menu.picture = 0;
    course_menu.cursor_alpha = 0;
    course_menu.cursor_phase = 0;
    course_menu.confirm_phase = 0;
    ObjectsRun();
}

/*
 * @routine 800062F8 CourseSelectFromGame
 * WHAT IT DOES: Sets up the choosing of the course after the choosing of the
 *   game.
 * HOW: With one player the pictures are there already and only the objects are
 *   made; with more they are loaded. The rest as CourseSelectReturn.
 * Entry: nothing. Exit: nothing; the next tick runs CourseSelectRun.
 */
void CourseSelectFromGame(void) {
    s32 i;
    s32 j;

    SongPlay(2);
    if (player_count >= 2) {
        ViewsReset();
        ViewOpen(0, 160, 120, 288, 208, 320, 240, 1.3333334f);
        draw_wait_length = 0;
        FileLoad(FILE_MAIN_MENU_SPRITES, 33);
        FileLoad(FILE_BIG_LETTERS, 34);
        FileLoad(FILE_NARROW_LETTERS, 35);
        FileLoad(FILE_MENU_WINDOWS, 36);
        FileLoad(FILE_MENU_BACKGROUND, 38);
        FileLoad(FILE_PANEL_SPRITES, 31);
        ObjectListInit(0);
        ObjectMake(MenuBackgroundInit, 0, 94);
        current_task->fade = BLACK;
    } else {
        current_task->fade = 0;
        ObjectMake(CourseNamesInit, 0, 99);
    }
    current_task->cursor = 0;
    choice_blink = 0;
    menu_cancelled = 0;
    scene_signal = 0;
    riders[0].menu_stage = 0;
    menu_hold_frames[0] = 0;
    menu_question_step[0] = 0;
    screen_dark = current_task->fade;
    menu_object_a = NULL;
    menu_object_b = NULL;
    menu_object_c = NULL;
    for (i = 0; i < player_count; i++) {
        if (extra_courses < save_records[i].courses_open) {
            extra_courses = save_records[i].courses_open;
        }
    }
    TaskSetStep(CourseSelectRun, 0);
    if (skill_course_menu == 1) {
        if (skill_game < 2) {
            course_list = skill_course_list;
            if (course != 9 && course != 0 && course != 1) {
                course = 9;
            }
        } else {
            course_list = trick_course_list;
            course = 7;
        }
    } else {
        course_list = course_lists[extra_courses];
        if (course == NO_COURSE) {
            course = 9;
        }
    }
    for (i = 0; i < 10; i++) {
        if (course == course_list[i]) {
            course = i;
            break;
        }
    }
    course_count = 0;
    for (j = 0; j < 10; j++) {
        if (course_list[j] == NO_COURSE) {
            break;
        }
        course_count++;
    }
    course_menu.cursor = 0;
    course_menu.confirm = 0;
    course_menu.picture = 0;
    course_menu.cursor_alpha = 0;
    course_menu.cursor_phase = 0;
    course_menu.confirm_phase = 0;
    ObjectsRun();
}

/*
 * @routine 800066CC CourseSelectRun
 * WHAT IT DOES: Takes the choice of the course.
 * HOW: Up and down move along the list, whose end mark is one more line: the
 *   way back. A choice counts only when every line has been drawn, which the
 *   objects tell by scene_signal. The eighth frame after it tells the objects to
 *   leave.
 * Entry: nothing. Exit: nothing; course the place on the list.
 */
void CourseSelectRun(void) {
    s16 old;
    s32 i;

    i = 0;
    if (current_task->fade) {
        current_task->fade = ScreenDarkStep((s16)current_task->fade, FADE_STEP, 0);
        if (current_task->fade == 0) {
            ObjectMake(CourseNamesInit, 0, 99);
        }
    } else {
        if (riders[0].menu_stage == 0) {
            if (choice_blink == 0) {
                if (course_menu.cursor == 1) {
                    old = (s32)course;
                    if (!(buttons_held[i] & PRESS_UP) && !(buttons_held[i] & PRESS_DOWN)) {
                        menu_hold_frames[i] = 0;
                    }
                    if ((buttons_pressed[i] & PRESS_UP) || ((buttons_held[i] & PRESS_UP) && HELD_REPEATS(menu_hold_frames[i], 12, 3))) {
                        if (menu_hold_frames[i] == 0) {
                            menu_hold_frames[i] = TICKS(1);
                        }
                        if (course > 0) {
                            course--;
                        }
                    } else if ((buttons_pressed[i] & PRESS_DOWN) || ((buttons_held[i] & PRESS_DOWN) && HELD_REPEATS(menu_hold_frames[i], 12, 3))) {
                        if (menu_hold_frames[i] == 0) {
                            menu_hold_frames[i] = TICKS(1);
                        }
                        if (course_list[course] != NO_COURSE) {
                            course++;
                        }
                    }
                    if (menu_hold_frames[i]) {
                        menu_hold_frames[i]++;
                        if (menu_hold_frames[i] == 0xFFFF) {
                            menu_hold_frames[i] = TICKS(12);
                        }
                    }
                    if (old != course) {
                        SoundPlay(SND_MOVE, VOLUME);
                    }
                    if (((buttons_pressed[0] & BTN_START) || (buttons_pressed[0] & BTN_A)) && scene_signal == course_count + 1) {
                        SoundPlay(SND_CHOOSE, VOLUME);
                        if (course_list[course] != NO_COURSE) {
                            choice_blink = TICKS(1);
                            course_menu.cursor = 2;
                            course_menu.cursor_alpha = 0x100;
                        } else {
                            course_menu.cursor = 2;
                            course_menu.cursor_alpha = 0x100;
                            riders[0].menu_stage = 7;
                            TaskSetStep(CourseSelectBack, 0);
                            SongStop(8);
                        }
                    } else if ((buttons_pressed[0] & BTN_B) && scene_signal == course_count + 1) {
                        SoundPlay(SND_CHOOSE, VOLUME);
                        course_menu.cursor = 2;
                        course_menu.cursor_alpha = 0x100;
                        riders[0].menu_stage = 7;
                        TaskSetStep(CourseSelectBack, 0);
                        SongStop(8);
                    }
                }
            } else {
                choice_blink++;
            }
            if (choice_blink == TICKS(8)) {
                if (course_list[course] == NO_COURSE) {
                    riders[0].menu_stage = 2;
                    TaskSetStep(CourseSelectBack, 0);
                    SongStop(8);
                } else {
                    riders[0].menu_stage = 1;
                }
            }
        }
        if (course_menu.confirm >= 2) {
            TaskSetStep(CourseSelectConfirm, 0);
        }
    }
    scene_signal = 0;
    ObjectsRun();
}

/*
 * @routine 80006AE8 CourseSelectConfirm
 * WHAT IT DOES: Shows the course chosen and asks whether it is the one.
 * HOW: A brings the question up, B goes back to the list. Of its two answers the
 *   first goes on; the second, or B, goes back. While the objects leave it
 *   waits for them, then starts the list again or ends the screen.
 * Entry: nothing. Exit: nothing.
 */
void CourseSelectConfirm(void) {
    if (riders[0].menu_stage < 3) {
        if (course_menu.confirm == 2) {
            MachineTapBack(1);
        }
        switch (course_menu.confirm) {
        case 2:
            if (buttons_pressed[0] & BTN_B) {
                riders[0].menu_stage = 3;
                SoundPlay(SND_CHOOSE, VOLUME);
            } else if ((buttons_pressed[0] & BTN_A) || (buttons_pressed[0] & BTN_START)) {
                SoundPlay(SND_CHOOSE, VOLUME);
                menu_question_step[0] = 1;
                course_menu.confirm = 3;
                ObjectMake(OptionDrawerInit, 0, 97);
            }
            break;
        case 3:
            if (menu_question_step[0] >= ANSWER_1) {
                if ((buttons_pressed[0] & PRESS_UP) && menu_question_step[0] != ANSWER_1) {
                    menu_question_step[0]--;
                    SoundPlay(SND_MOVE, VOLUME);
                } else if ((buttons_pressed[0] & PRESS_DOWN) && menu_question_step[0] != ANSWER_2) {
                    menu_question_step[0]++;
                    SoundPlay(SND_MOVE, VOLUME);
                }
                if ((buttons_pressed[0] & BTN_A) || (buttons_pressed[0] & BTN_START)) {
                    SoundPlay(SND_OK, VOLUME);
                    menu_question_step[0] += 2;
                    course_menu.confirm = 4;
                } else if (buttons_pressed[0] & BTN_B) {
                    SoundPlay(SND_CHOOSE, VOLUME);
                    menu_question_step[0] = ANSWER_2 + 2;
                    course_menu.confirm = 4;
                }
            }
            break;
        case 4:
            if (course_menu.confirm_phase == TICKS(4)) {
                if (menu_question_step[0] == ANSWER_2 + 2) {
                    riders[0].menu_stage = 3;
                } else {
                    riders[0].menu_stage = 7;
                }
                menu_question_step[0] = 0;
            }
            break;
        }
    } else {
        if (riders[0].menu_stage == 6) {
            riders[0].menu_stage = 0;
            choice_blink = 0;
            TaskSetStep(CourseSelectRun, 0);
            course_menu.cursor = 1;
            course_menu.cursor_alpha = 0x100;
            course_menu.cursor_phase = 0;
        }
        if (riders[0].menu_stage == 8) {
            TaskSetStep(CourseSelectLeave, 0);
        }
    }
    ObjectsRun();
}

/*
 * @routine 80006D70 CourseSelectBack
 * WHAT IT DOES: Goes back from the choosing of the course.
 * HOW: Waits for the objects to be gone. With one player straight to the
 *   choosing of the game (or SkillMenuReturn when skill_course_menu is set), with more
 *   by a fade.
 * Entry: nothing. Exit: nothing; for one player course is a course again.
 */
void CourseSelectBack(void) {
    if (riders[0].menu_stage == 8) {
        if (player_count >= 2) {
            TaskSetStep(CourseSelectLeave, 0);
            scene_signal = 1;
            menu_cancelled = 1;
        } else {
            if (skill_course_menu == 0) {
                TaskSetStep(GameSelectReturn, 0);
            } else {
                TaskSetStep(SkillMenuReturn, 0);
            }
            course = course_list[course];
            scene_signal = 0;
        }
    }
    ObjectsRun();
}

/*
 * @routine 80006E3C CourseSelectLeave
 * WHAT IT DOES: Leaves the choosing of the course.
 * HOW: Fades out; once the last frame is off the screen, wakes the task that
 *   set this one up and ends it. The place on
 *   the list becomes the course.
 * Entry: nothing. Exit: nothing; course the course, or -1 for the way back.
 */
void CourseSelectLeave(void) {
    if (current_task->fade != BLACK) {
        current_task->fade = ScreenDarkStep((s16)current_task->fade, FADE_STEP, 1);
        if (current_task->fade == BLACK) {
            drawing_off = 1;
        } else {
            ObjectsRun();
        }
    } else if (frames_free == 2) {
        DataSlotsFreeScene();
        drawing_off = 0;
        draw_wait_length = 0;
        course = course_list[course];
        TaskResume(2);
        TaskEnd(4);
    }
}
