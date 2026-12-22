/* The skill menu: three kinds of skill game and the way back. This file loads
 * it, moves its cursor and leaves it; the objects it starts draw it. */
#include "sbk.h"

#define ENTRIES 4
#define ENTRY_BACK 3        /* the last entry: return to the game menu */

/* buttons, the stick counted as the pad's arrows */
#define BUTTON_A 0x8000
#define BUTTON_B 0x4000
#define BUTTON_START 0x1000
#define BUTTON_UP 0x10800
#define BUTTON_DOWN 0x20400

/* held arrows: frames before the first repeat, frames between repeats, and
 * where the counter restarts before it would wrap */
#define REPEAT_WAIT 9
#define REPEAT_EVERY 3
#define REPEAT_AGAIN 12

#define BLACK 0xFF
#define FADE_STEP 0x24
#define LEAVE_FRAMES 8

#define COURSE_SPECIAL 7
#define COURSE_FIRST_SKILL 9

#define SOUND_PICK 0x18
#define SOUND_MOVE 0x19
#define VOLUME 0x32

enum { CURSOR_FADE_IN, CURSOR_GLOW, CURSOR_PICKED };

/* riders[0].menu_stage: what the menu and its objects tell each other */
enum { MENU_OPEN, MENU_CLOSING, MENU_CLOSED };

/* the part of the running screen's record that is used here */
typedef struct Scene {
    u8 pad00[0x18];
    s32 fade;               /* 0x18: 0 clear, 255 black */
    s32 count;              /* 0x1C */
} Scene;

extern Scene *current_task;
extern s32 scene_signal;      /* how many of the menu's objects are ready; then the screen's result */
extern u8 draw_wait_length;
extern s16 screen_dark;      /* the fade as drawn */
extern u8 choice_blink;       /* frames since something was picked */
extern u8 skill_course_menu;
extern Object *menu_object_a;
extern u16 menu_hold_frames[4];   /* how long an arrow has been held */
extern u8 menu_cancelled;       /* 1 when the menu was cancelled */
extern struct {
    s16 bright;
    u8 state;
} skill_menu_cursor_brightness;               /* the cursor's glow and what it is doing */
extern s16 course;      /* the course */
extern u8 skill_game;       /* the entry the cursor is on */
extern u8 frames_free;
extern u8 drawing_off;
extern s32 buttons_held[4];   /* the buttons held */
extern s32 buttons_pressed[4];   /* the buttons just pressed */

/* where the pictures' sheets lie in the ROM */
extern u8 panel_sprites_file[];
extern u8 opening_scene_inputs_file[];
extern u8 big_letters_file[];
extern u8 narrow_letters_file[];
extern u8 menu_windows_file[];
extern u8 menu_background_file[];
extern u8 menu_background_file_end[];
extern u8 main_menu_sprites_file[];
extern u8 main_menu_sprites_file_end[];
extern u8 skill_menu_pictures_file[];
extern u8 shop_sprites_file[];

void CourseSelectReturn(void);
void SkillMenuRun(void);
void SkillMenuLeave(void);
void SkillMenuFadeOut(void);
s32 ScreenDarkStep(s16 fade, s16 step, u8 out);
void MenuBackgroundInit(Object *o);
void SkillMenuEntriesInit(Object *o);
void FileLoadPacked(u8 *start, u8 *end, s32 place);
void DataSlotsFreeScene(void);
void ViewsReset(void);
void ViewOpen(s32 view, s32 x, s32 y, u16 width, s32 height, s32 full_width, s32 full_height, f32 aspect);
void ObjectListInit(s32 mode);
void ObjectsRun(void);
Object *ObjectMake(void (*update)(Object *), u16 pool, s32 priority);
void SongPlay(s32 song);
void SongStop(s32 frames);
s32 SoundPlay(s16 sound, s16 volume);
void TaskEnd(s32 result);
void TaskSetStep(void (*routine)(void), s32 when);
void TaskResume(s32 slot);

/*
 * @routine 80008620 SkillMenuReturn
 * WHAT IT DOES: Opens the skill menu again when the player backs out of the
 *   screen after it; everything is still loaded.
 * HOW: Resets the menu's state and starts one step from clear. The special
 *   course becomes the first skill course and the way back is not left chosen.
 * Entry: nothing. Exit: the menu runs from the next frame on.
 */
void SkillMenuReturn(void) {
    SongPlay(4);
    choice_blink = 0;
    riders[0].menu_stage = MENU_OPEN;
    menu_object_a = NULL;
    current_task->fade = 1;
    current_task->count = 0;
    menu_cancelled = 0;
    menu_hold_frames[0] = 0;
    if (course == COURSE_SPECIAL) {
        course = COURSE_FIRST_SKILL;
    }
    screen_dark = current_task->fade;
    if (skill_game == ENTRY_BACK) {
        skill_game = 0;
    }
    TaskSetStep(SkillMenuRun, 0);
    ObjectsRun();
    skill_menu_cursor_brightness.state = CURSOR_FADE_IN;
    skill_menu_cursor_brightness.bright = 0;
}

/*
 * @routine 800086EC SkillMenuOpen
 * WHAT IT DOES: Opens the skill menu from the game menu.
 * HOW: Sets the view, loads the sheets, empties the object list, starts the
 *   backdrop and then resets the menu as SkillMenuReturn does, from black.
 * Entry: nothing. Exit: the menu runs from the next frame on.
 */
void SkillMenuOpen(void) {
    SongPlay(4);
    ViewsReset();
    ViewOpen(0, 160, 120, 288, 208, 320, 240, 1.3333334f);
    draw_wait_length = 0;
    current_task->fade = BLACK;
    FileLoadPacked(main_menu_sprites_file, main_menu_sprites_file_end, 33);
    FileLoadPacked(big_letters_file, narrow_letters_file, 34);
    FileLoadPacked(narrow_letters_file, menu_windows_file, 35);
    FileLoadPacked(menu_windows_file, menu_background_file, 36);
    FileLoadPacked(menu_background_file, menu_background_file_end, 38);
    FileLoadPacked(skill_menu_pictures_file, shop_sprites_file, 37);
    FileLoadPacked(panel_sprites_file, opening_scene_inputs_file, 31);
    ObjectListInit(0);
    ObjectMake(MenuBackgroundInit, 0, 94);
    choice_blink = 0;
    riders[0].menu_stage = MENU_OPEN;
    menu_object_a = NULL;
    current_task->count = 0;
    menu_cancelled = 0;
    menu_hold_frames[0] = 0;
    if (course == COURSE_SPECIAL) {
        course = COURSE_FIRST_SKILL;
    }
    screen_dark = current_task->fade;
    if (skill_game == ENTRY_BACK) {
        skill_game = 0;
    }
    TaskSetStep(SkillMenuRun, 0);
    ObjectsRun();
    skill_menu_cursor_brightness.state = CURSOR_FADE_IN;
    skill_menu_cursor_brightness.bright = 0;
}

/*
 * @routine 800088C8 SkillMenuRun
 * WHAT IT DOES: The skill menu's frame: fades in, moves the cursor, and lets
 *   the player pick or go back.
 * HOW: An arrow moves at once, then every third frame once it was held nine.
 *   Start always picks; A and B wait until all four entries are in place. Eight
 *   frames after the pick the objects are told to leave, and when they
 *   answer the menu goes on to SkillMenuLeave. The objects count themselves in
 *   anew each frame. last, the count B is held against, can be read before it
 *   is set: when B is pressed while the cursor does not glow yet. Then it is
 *   whatever the register held.
 * Entry: nothing. Exit: menu_cancelled is 1 when B was pressed.
 */
void SkillMenuRun(void) {
    s32 unused;
    u8 old;
    u16 last;

    if (current_task->fade != 0) {
        current_task->fade = ScreenDarkStep(current_task->fade, FADE_STEP, 0);
        if (current_task->fade == 0) {
            ObjectMake(SkillMenuEntriesInit, 0, 98);
        }
    } else {
        if (riders[0].menu_stage == MENU_OPEN) {
            if (choice_blink == 0) {
                if (skill_menu_cursor_brightness.state == CURSOR_GLOW) {
                    last = ENTRIES - 1;
                    old = skill_game;
                    if (!(buttons_held[0] & BUTTON_UP) && !(buttons_held[0] & BUTTON_DOWN)) {
                        menu_hold_frames[0] = 0;
                    }
                    if ((buttons_pressed[0] & BUTTON_UP) || ((buttons_held[0] & BUTTON_UP) && menu_hold_frames[0] >= REPEAT_WAIT && menu_hold_frames[0] % REPEAT_EVERY == 0)) {
                        if (menu_hold_frames[0] == 0) {
                            menu_hold_frames[0]++;
                        }
                        if (skill_game > 0) {
                            skill_game--;
                        }
                    } else if ((buttons_pressed[0] & BUTTON_DOWN) || ((buttons_held[0] & BUTTON_DOWN) && menu_hold_frames[0] >= REPEAT_WAIT && menu_hold_frames[0] % REPEAT_EVERY == 0)) {
                        if (menu_hold_frames[0] == 0) {
                            menu_hold_frames[0]++;
                        }
                        if (skill_game < ENTRIES - 1) {
                            skill_game++;
                        }
                    }
                    if (menu_hold_frames[0]) {
                        menu_hold_frames[0]++;
                        if (menu_hold_frames[0] == 0xFFFF) {
                            menu_hold_frames[0] = REPEAT_AGAIN;
                        }
                    }
                    if (old != skill_game) {
                        SoundPlay(SOUND_MOVE, VOLUME);
                        course = COURSE_FIRST_SKILL;
                    }
                    if ((buttons_pressed[0] & BUTTON_START) || ((buttons_pressed[0] & BUTTON_A) && scene_signal == ENTRIES)) {
                        SoundPlay(SOUND_PICK, VOLUME);
                        choice_blink = 1;
                        skill_menu_cursor_brightness.state = CURSOR_PICKED;
                        skill_menu_cursor_brightness.bright = 0x100;
                        menu_cancelled = 0;
                    }
                }
            } else {
                choice_blink++;
            }
        }
        if (choice_blink == LEAVE_FRAMES) {
            riders[0].menu_stage = MENU_CLOSING;
            choice_blink++;
        }
        if (choice_blink == 0 && (buttons_pressed[0] & BUTTON_B) && scene_signal == last + 1) {
            SoundPlay(SOUND_PICK, VOLUME);
            skill_menu_cursor_brightness.state = CURSOR_PICKED;
            skill_menu_cursor_brightness.bright = 0x100;
            choice_blink = 1;
            menu_cancelled = 1;
        }
        if (riders[0].menu_stage == MENU_CLOSED) {
            TaskSetStep(SkillMenuLeave, 0);
            SongStop(4);
        }
    }
    scene_signal = 0;
    ObjectsRun();
}

/*
 * @routine 80008C04 SkillMenuLeave
 * WHAT IT DOES: Decides where the skill menu leads: on to choosing a rider, or
 *   back to the game menu.
 * HOW: B and the last entry both go back.
 * Entry: nothing. Exit: the next routine is set.
 */
void SkillMenuLeave(void) {
    if (skill_game < ENTRY_BACK && menu_cancelled == 0) {
        TaskSetStep(CourseSelectReturn, 0);
        skill_course_menu = 1;
    } else {
        TaskSetStep(SkillMenuFadeOut, 0);
        SongStop(8);
        skill_course_menu = 1;
    }
    ObjectsRun();
}

/*
 * @routine 80008C84 SkillMenuFadeOut
 * WHAT IT DOES: Fades the skill menu out and ends it.
 * HOW: When the screen is black it asks for the drawing to stop, waits until
 *   it has, frees what was loaded and ends the screen with the result 1.
 * Entry: nothing. Exit: scene_signal is 1.
 */
void SkillMenuFadeOut(void) {
    if (current_task->fade != BLACK) {
        current_task->fade = ScreenDarkStep(current_task->fade, FADE_STEP, 1);
        if (current_task->fade == BLACK) {
            drawing_off = 1;
        } else {
            ObjectsRun();
        }
    } else if (frames_free == 2) {
        DataSlotsFreeScene();
        drawing_off = 0;
        draw_wait_length = 0;
        scene_signal = 1;
        TaskResume(2);
        TaskEnd(4);
    }
}
