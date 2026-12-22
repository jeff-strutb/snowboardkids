/* The title screen, and the two menus it opens itself: one that starts one of
 * two tasks, and one with three switches. */
#include "sbk.h"

#define PRESS_UP 0x10800      /* the cross or the stick */
#define PRESS_DOWN 0x20400
#define PRESS_RIGHT 0x40100
#define PRESS_LEFT 0x80200
#define STICK_UP 0x10000
#define STICK_DOWN 0x20000
#define BTN_A 0x8000
#define BTN_B 0x4000
#define BTN_Z 0x2000
#define BTN_START 0x1000
#define CROSS_UP 0x800
#define CROSS_DOWN 0x400
#define CROSS_LEFT 0x200
#define CROSS_RIGHT 0x100
#define BTN_L 0x20
#define BTN_R 0x10
#define C_UP 8
#define C_DOWN 4
#define C_LEFT 2
#define C_RIGHT 1

#define SND_OK 0x18
#define SND_MOVE 0x19
#define SND_CODE 0x26
#define SND_TITLE 0x4A
#define VOLUME 50

#define BLACK 255
#define CODE_WRONG 255        /* until the title is set up again */
#define UNIT(n) ((n) * 0x1000)

/* one of the game's tasks: a screen that runs once a frame, and what a menu
 * keeps while it is up */
typedef struct Task {
    struct Task *prev;
    struct Task *next;
    void (*step[3])(void);
    u8 priority;
    u8 id;
    u16 state;
    s32 fade;     /* 0 clear, 255 black */
    s32 cursor;
    s32 wait;
    s32 timeout;
} Task;

/* pictures in the ROM, each from its own start to the next one's */
extern u8 title_scenery_model_file[];
extern u8 course_things_model_file[];
extern u8 title_scenery_pictures_file[];
extern u8 reward_words_file[];
extern u8 option_labels_file[];
extern u8 rider_0_motions_file[];
extern u8 big_letters_file[];
extern u8 narrow_letters_file[];
extern u8 title_sprites_file[];
extern u8 title_background_file[];
extern u8 pak_notes_sprites_file[];
extern u8 message_window_file[];
extern u8 message_window_file_end[];

extern u8 title_second_demo;     /* which demo the title gives way to */
extern u8 title_code_entered;     /* the code was entered: everything is open */
extern u8 title_code_step;     /* how far the code is entered */
extern u8 draw_wait_length;
extern u8 screen_fades_white;
extern s16 screen_dark;    /* how dark the picture is, 0 to 255 */
extern u8 controller_count;     /* how many controllers there are */
extern u8 menu_answer;     /* a choice was made */
extern s16 first_view_fade;
extern s32 scene_signal;    /* the line chosen */
extern Task *current_task;  /* the task being run */
extern u8 frames_free;     /* 2 once the last frame is off the screen */
extern u8 drawing_off;     /* stop drawing: the screen is to change */
extern s32 buttons_held[4]; /* the buttons held */
extern s32 buttons_pressed[4]; /* the buttons just pressed */
extern u8 laps_choosable;
extern u8 course_boxes_off;
extern u8 course_coins_off;

void RumbleFind(u16 pad);
s32 ScreenDarkStep(s32 level, s16 step, u8 darker);
void FigureLoadOtherMotions(void);
void FigureInit(s32 slot, s32 model);
void FigureStartMotion(s32 slot, s32 motion);
void FigurePlayLoop(s32 slot);
void FigurePlace(s32 slot, s32 x, s32 y, s32 z);
void FigureTurn(s32 slot, s32 x, s32 y, s32 z);
void FigureShow(s32 slot);
void FigureShowAgain(s32 slot);
void FileLoadPacked(u8 *start, u8 *end, s32 slot);
void FileLoad(u8 *start, u8 *end, s32 slot);
void DataSlotsFreeScene(void);
void CameraSetMode(u16 view, u16 background);
void CameraResetAll(void);
void CameraRunOne(s32 view);
void ViewsReset(void);
void ViewOpenFar(s32 view, s32 x, s32 y, u16 clip_w, u16 clip_h, u16 width, u16 height, f32 aspect);
void ObjectListInit(s32 mode);
void ObjectsRun(void);
Object *ObjectMake();
Object *ObjectMakeWithArg();
void SongPlay(s32 song);
void SongStop(s32 frames);
s32 SoundPlay(s16 sound, s16 volume);
void TaskStart(s32 id, void (*step)(void), s32 priority);
void TaskEnd(s32 id);
void TaskSetStep(void (*step)(void), s32 which);
void TaskPause(s32 id);
void FogSetThin(s32 red, s32 green, s32 blue);

void TitleBackdropInit(Object *o);
void TitleChoicesInit(Object *o);
void TitleMarkInit(Object *o);
void ThreeChoiceInit(Object *o);
void VersusSettingsInit(Object *o);
void StartPromptUpdate(Object *o);
void TitleTwinkleInit(Object *o);
void MenuSceneryInit(Object *o);

void TitleToDemo(void);
void TitleSetup(void);
void TitleRun(void);
void TitleLeave(void);
void TitleSecondMenuSetup(void);
void TitleSecondMenuRun(void);
void TitleSecondMenuFade(void);
void TitleSecondMenuLeave(void);
void OptionsSetup(void);
void OptionsRun(void);
void OptionsFade(void);
void OptionsLeave(void);
s32 TitleCodeListen(void);
void DemoRaceInit(void);
void DemoSceneInit(void);
void LessonMenuStart(void);
void LessonTryStart(void);
void MenuFlowNewGame(void);

/*
 * @routine 80001C30 TitleToDemo
 * WHAT IT DOES: Leaves the title for the first of its two demos.
 * HOW: Notes that the other demo is next, has the title start afresh when it
 *   comes back and starts the demo's task.
 * Entry: nothing. Exit: nothing; title_second_demo is 1.
 */
void TitleToDemo(void) {
    title_second_demo = 1;
    TaskSetStep(TitleSetup, 0);
    TaskStart(4, DemoSceneInit, 100);
    TaskPause(3);
}

/*
 * @routine 80001C80 TitleSetup
 * WHAT IT DOES: Sets the title screen up.
 * HOW: Loads its pictures, makes its objects, puts five models in the
 *   background and has all four pads looked over for a Rumble Pak. Without a
 *   controller another object takes the menu's place.
 * Entry: nothing. Exit: nothing; the next frame runs TitleRun.
 */
void TitleSetup(void) {
    title_code_entered = 0;
    title_code_step = 0;
    ViewsReset();
    ViewOpenFar(0, 160, 120, 288, 208, 320, 240, 1.3333334f);
    draw_wait_length = 0;
    FileLoadPacked(title_sprites_file, title_background_file, 33);
    FileLoadPacked(title_background_file, pak_notes_sprites_file, 37);
    FileLoadPacked(big_letters_file, narrow_letters_file, 34);
    FileLoad(title_scenery_model_file, course_things_model_file, 8);
    FileLoadPacked(title_scenery_pictures_file, reward_words_file, 9);
    current_task->fade = BLACK;
    current_task->cursor = 0;
    current_task->wait = 50;
    current_task->timeout = 1200;
    ObjectListInit(0);
    if (controller_count != 0) {
        ObjectMake(TitleMarkInit, 0, 100);
    } else {
        ObjectMake(StartPromptUpdate, 0, 100);
    }
    ObjectMake(TitleChoicesInit, 0, 100);
    ObjectMake(TitleBackdropInit, 0, 100);
    ObjectMakeWithArg(TitleTwinkleInit, 0, 100, 0);
    ObjectMakeWithArg(MenuSceneryInit, 0, 100, 0);
    FogSetThin(32, 64, 80);
    FigureLoadOtherMotions();
    FigureInit(0, 0);
    FigureStartMotion(0, 0);
    FigurePlace(0, UNIT(131), 0, UNIT(-703));
    FigureTurn(0, 0, 0x30, 0);
    FigureInit(1, 1);
    FigureStartMotion(1, 4);
    FigurePlace(1, UNIT(1380), 0, UNIT(140));
    FigureTurn(1, 0, 0xDD0, 0);
    FigureInit(2, 2);
    FigureStartMotion(2, 3);
    FigurePlace(2, UNIT(-1517), 0, UNIT(968));
    FigureTurn(2, 0, 0x2D0, 0);
    FigureInit(3, 3);
    FigureStartMotion(3, 1);
    FigurePlace(3, UNIT(-1216), 0, UNIT(-71));
    FigureTurn(3, 0, 0x1B0, 0);
    FigureInit(4, 4);
    FigureStartMotion(4, 5);
    FigurePlace(4, UNIT(1755), 0, UNIT(1257));
    FigureTurn(4, 0, 0xDD0, 0);
    CameraResetAll();
    CameraSetMode(0, 31);
    screen_dark = current_task->fade;
    screen_fades_white = 1;
    SoundPlay(SND_TITLE, VOLUME);
    TaskSetStep(TitleRun, 0);
    RumbleFind(0);
    RumbleFind(1);
    RumbleFind(2);
    RumbleFind(3);
}

/*
 * @routine 80002024 TitleRun
 * WHAT IT DOES: Runs the title screen: fades it in, then takes the choice of
 *   one of its three lines.
 * HOW: Music starts after 50 frames; after 1200 frames without a choice the
 *   screen leaves for a demo. The code of TitleCodeListen is listened for all
 *   the while. Two of the five models are drawn by FigureShowAgain but for the
 *   first step of the fade.
 * Entry: nothing. Exit: nothing.
 */
void TitleRun(void) {
    s32 unused[2];
    s32 leave;

    leave = FALSE;
    if (current_task->fade != 0) {
        current_task->fade = ScreenDarkStep((s16)current_task->fade, 16, 0);
        if (current_task->fade == 0) {
            screen_fades_white = 0;
        }
    } else {
        if (current_task->wait != 0) {
            current_task->wait--;
            if (current_task->wait == 0) {
                SongPlay(0);
            }
        }
        if ((buttons_pressed[0] & PRESS_UP) && current_task->cursor != 0) {
            current_task->cursor--;
            SoundPlay(SND_MOVE, VOLUME);
        }
        if ((buttons_pressed[0] & PRESS_DOWN) && current_task->cursor != 2) {
            current_task->cursor++;
            SoundPlay(SND_MOVE, VOLUME);
        }
        if ((buttons_pressed[0] & BTN_START) || (buttons_pressed[0] & BTN_A)) {
            leave = TRUE;
            SoundPlay(1, VOLUME);
        }
        if (!leave) {
            current_task->timeout--;
            if (current_task->timeout == 0) {
                leave = TRUE;
            }
        }
        if (leave) {
            TaskSetStep(TitleLeave, 0);
            SongStop(12);
        }
    }
    CameraRunOne(0);
    if (TitleCodeListen() != 0) {
        title_code_entered = 1;
        SoundPlay(SND_CODE, VOLUME);
    }
    FigurePlayLoop(0);
    FigurePlayLoop(1);
    FigurePlayLoop(2);
    FigurePlayLoop(3);
    FigurePlayLoop(4);
    if (current_task->fade == BLACK - 16) {
        FigureShow(0);
        FigureShow(1);
        FigureShow(2);
        FigureShow(3);
        FigureShow(4);
    } else {
        FigureShowAgain(0);
        FigureShow(1);
        FigureShow(2);
        FigureShowAgain(3);
        FigureShow(4);
    }
    ObjectsRun();
}

/*
 * @routine 800022B8 TitleLeave
 * WHAT IT DOES: Fades the title out and goes where the choice says.
 * HOW: Once the last frame is off the screen: the game, one of the two
 *   menus, or, when time ran out, the two demos in turn.
 * Entry: nothing. Exit: nothing.
 */
void TitleLeave(void) {
    if (current_task->fade != BLACK) {
        current_task->fade = ScreenDarkStep((s16)current_task->fade, 40, 1);
        if (current_task->fade == BLACK) {
            drawing_off = 1;
        } else {
            CameraRunOne(0);
            FigurePlayLoop(0);
            FigurePlayLoop(1);
            FigurePlayLoop(2);
            FigurePlayLoop(3);
            FigurePlayLoop(4);
            FigureShow(0);
            FigureShow(1);
            FigureShow(2);
            FigureShow(3);
            FigureShow(4);
            ObjectsRun();
        }
    } else if (frames_free == 2) {
        DataSlotsFreeScene();
        drawing_off = 0;
        draw_wait_length = 0;
        if (current_task->timeout != 0) {
            if (current_task->cursor == 0) {
                TaskStart(2, MenuFlowNewGame, 100);
                TaskEnd(3);
            } else if (current_task->cursor == 1) {
                TaskSetStep(TitleSecondMenuSetup, 0);
            } else {
                TaskSetStep(OptionsSetup, 0);
            }
        } else {
            if (title_second_demo == 0) {
                TaskSetStep(TitleToDemo, 0);
            } else {
                title_second_demo = 0;
                TaskSetStep(TitleSetup, 0);
                TaskStart(4, DemoRaceInit, 100);
                TaskPause(3);
            }
        }
    }
}

/*
 * @routine 800024A8 TitleSecondMenuSetup
 * WHAT IT DOES: Sets up the menu behind the title's second line.
 * HOW: Its pictures, the text and backdrop objects and one model.
 * Entry: nothing. Exit: nothing; the next frame runs TitleSecondMenuRun.
 */
void TitleSecondMenuSetup(void) {
    ViewsReset();
    first_view_fade = 128;
    draw_wait_length = 0;
    ViewOpenFar(0, 160, 120, 288, 208, 320, 240, 1.3333334f);
    FileLoad(title_scenery_model_file, course_things_model_file, 8);
    FileLoadPacked(title_scenery_pictures_file, reward_words_file, 9);
    FileLoadPacked(option_labels_file, rider_0_motions_file, 40);
    CameraResetAll();
    CameraSetMode(0, 31);
    ObjectListInit(0);
    ObjectMakeWithArg(MenuSceneryInit, 0, 100, 0);
    scene_signal = 0;
    menu_answer = 0;
    ObjectMakeWithArg(ThreeChoiceInit, 0, 100, 0);
    FogSetThin(32, 64, 80);
    FigureLoadOtherMotions();
    FigureInit(4, 4);
    FigureStartMotion(4, 5);
    FigurePlace(4, UNIT(-512), 0, UNIT(1289));
    FigureTurn(4, 0, 0x100, 0);
    TaskSetStep(TitleSecondMenuRun, 0);
    SongPlay(7);
}

/*
 * @routine 8000262C TitleSecondMenuRun
 * WHAT IT DOES: Runs that menu: three lines, the last of them the way back.
 * HOW: Fades in first. B chooses the last line.
 * Entry: nothing. Exit: nothing; scene_signal the line chosen.
 */
void TitleSecondMenuRun(void) {
    screen_dark -= 16;
    if (screen_dark < 0) {
        screen_dark = 0;
        if ((buttons_pressed[0] & PRESS_UP) && scene_signal != 0) {
            SoundPlay(SND_MOVE, VOLUME);
            scene_signal--;
        }
        if ((buttons_pressed[0] & PRESS_DOWN) && scene_signal != 2) {
            SoundPlay(SND_MOVE, VOLUME);
            scene_signal++;
        }
        if (buttons_pressed[0] & (BTN_A | BTN_B | BTN_START)) {
            SoundPlay(SND_OK, VOLUME);
            if (buttons_pressed[0] & BTN_B) {
                scene_signal = 2;
            }
            menu_answer = 1;
            if (scene_signal == 2) {
                SongStop(60);
            }
            TaskSetStep(TitleSecondMenuFade, 0);
        }
    }
    CameraRunOne(0);
    FigurePlayLoop(4);
    FigureShow(4);
    ObjectsRun();
}

/*
 * @routine 80002794 TitleSecondMenuFade
 * WHAT IT DOES: Fades that menu out.
 * HOW: 16 steps, then asks for the screen to stop.
 * Entry: nothing. Exit: nothing.
 */
void TitleSecondMenuFade(void) {
    screen_dark += 16;
    if (screen_dark >= 256) {
        screen_dark = BLACK;
        drawing_off = 1;
        TaskSetStep(TitleSecondMenuLeave, 0);
    }
    CameraRunOne(0);
    FigurePlayLoop(4);
    FigureShow(4);
    ObjectsRun();
}

/*
 * @routine 80002810 TitleSecondMenuLeave
 * WHAT IT DOES: Goes where that menu's choice says.
 * HOW: The title is next in any case; the first two lines put a task of their
 *   own on top of it.
 * Entry: nothing. Exit: nothing.
 */
void TitleSecondMenuLeave(void) {
    if (frames_free == 2) {
        DataSlotsFreeScene();
        drawing_off = 0;
        draw_wait_length = 0;
        TaskSetStep(TitleSetup, 0);
        if (scene_signal == 0) {
            TaskStart(4, LessonTryStart, 100);
            TaskPause(3);
        } else if (scene_signal == 1) {
            TaskStart(4, LessonMenuStart, 100);
            TaskPause(3);
        }
    }
}

/*
 * @routine 800028B4 OptionsSetup
 * WHAT IT DOES: Sets up the menu behind the title's third line, three switches.
 * HOW: Its pictures and the text and backdrop objects.
 * Entry: nothing. Exit: nothing; the next frame runs OptionsRun.
 */
void OptionsSetup(void) {
    ViewsReset();
    ViewOpenFar(0, 160, 120, 288, 208, 320, 240, 1.3333334f);
    first_view_fade = 128;
    draw_wait_length = 0;
    FileLoadPacked(big_letters_file, narrow_letters_file, 41);
    FileLoadPacked(option_labels_file, rider_0_motions_file, 40);
    FileLoadPacked(message_window_file, message_window_file_end, 42);
    FileLoad(title_scenery_model_file, course_things_model_file, 8);
    FileLoadPacked(title_scenery_pictures_file, reward_words_file, 9);
    CameraResetAll();
    CameraSetMode(0, 31);
    ObjectListInit(0);
    scene_signal = 0;
    menu_answer = 0;
    ObjectMakeWithArg(VersusSettingsInit, 0, 100, 0);
    ObjectMakeWithArg(MenuSceneryInit, 0, 100, 0);
    FogSetThin(32, 64, 80);
    TaskSetStep(OptionsRun, 0);
    SongPlay(7);
}

/*
 * @routine 80002A1C OptionsRun
 * WHAT IT DOES: Runs the menu of switches: three of them and the way back.
 * HOW: Up and down choose a line, right and left turn its switch; B goes to
 *   the last line, which any button then takes. The first switch counts the
 *   other way from the two below it.
 * Entry: nothing. Exit: nothing; laps_choosable, course_boxes_off and course_coins_off.
 */
void OptionsRun(void) {
    screen_dark -= 16;
    if (screen_dark < 0) {
        screen_dark = 0;
        if ((buttons_pressed[0] & PRESS_UP) && scene_signal != 0) {
            scene_signal--;
            SoundPlay(SND_MOVE, VOLUME);
        }
        if ((buttons_pressed[0] & PRESS_DOWN) && scene_signal != 3) {
            scene_signal++;
            SoundPlay(SND_MOVE, VOLUME);
        }
        if (buttons_pressed[0] & BTN_B) {
            scene_signal = 3;
        }
        if (buttons_pressed[0] & PRESS_RIGHT) {
            switch (scene_signal) {
            case 0:
                if (laps_choosable != 0) {
                    laps_choosable--;
                    SoundPlay(SND_MOVE, VOLUME);
                }
                break;
            case 1:
                if (course_boxes_off != 1) {
                    course_boxes_off++;
                    SoundPlay(SND_MOVE, VOLUME);
                }
                break;
            case 2:
                if (course_coins_off != 1) {
                    course_coins_off++;
                    SoundPlay(SND_MOVE, VOLUME);
                }
                break;
            }
        }
        if (buttons_pressed[0] & PRESS_LEFT) {
            switch (scene_signal) {
            case 0:
                if (laps_choosable != 1) {
                    laps_choosable++;
                    SoundPlay(SND_MOVE, VOLUME);
                }
                break;
            case 1:
                if (course_boxes_off != 0) {
                    course_boxes_off--;
                    SoundPlay(SND_MOVE, VOLUME);
                }
                break;
            case 2:
                if (course_coins_off != 0) {
                    course_coins_off--;
                    SoundPlay(SND_MOVE, VOLUME);
                }
                break;
            }
        }
        if ((buttons_pressed[0] & (BTN_A | BTN_B | BTN_START)) && scene_signal == 3) {
            SongStop(60);
            SoundPlay(SND_OK, VOLUME);
            TaskSetStep(OptionsFade, 0);
        }
    }
    CameraRunOne(0);
    ObjectsRun();
}

/*
 * @routine 80002CE4 OptionsFade
 * WHAT IT DOES: Fades the menu of switches out.
 * HOW: 16 steps, then asks for the screen to stop.
 * Entry: nothing. Exit: nothing.
 */
void OptionsFade(void) {
    screen_dark += 16;
    if (screen_dark >= 256) {
        screen_dark = BLACK;
        drawing_off = 1;
        TaskSetStep(OptionsLeave, 0);
    }
    CameraRunOne(0);
    ObjectsRun();
}

/*
 * @routine 80002D50 OptionsLeave
 * WHAT IT DOES: Goes from the switches back to the title.
 * HOW: Once the last frame is off the screen.
 * Entry: nothing. Exit: nothing.
 */
void OptionsLeave(void) {
    if (frames_free == 2) {
        DataSlotsFreeScene();
        drawing_off = 0;
        draw_wait_length = 0;
        TaskSetStep(TitleSetup, 0);
    }
}

/*
 * @routine 80002DA0 TitleCodeListen
 * WHAT IT DOES: Listens for the secret code at the title: stick down, stick up,
 *   cross down, cross up, C down, C up, L, R, Z, cross left, C right, stick up,
 *   B, cross right, C left, START.
 * HOW: Steps on when the next button is held; letting go or still holding the
 *   last one is fine, anything else loses the code until the title is set up
 *   again.
 * Entry: nothing. Exit: 1 in the frame the code is complete, else 0.
 */
s32 TitleCodeListen(void) {
    switch (title_code_step) {
    case 0:
        if (buttons_held[0] == STICK_DOWN) {
            title_code_step++;
        }
        break;
    case 1:
        if (buttons_held[0] != STICK_DOWN && buttons_held[0] != 0) {
            if (buttons_held[0] == STICK_UP) {
                title_code_step++;
            } else {
                title_code_step = CODE_WRONG;
            }
        }
        break;
    case 2:
        if (buttons_held[0] != STICK_UP && buttons_held[0] != 0) {
            if (buttons_held[0] == CROSS_DOWN) {
                title_code_step++;
            } else {
                title_code_step = CODE_WRONG;
            }
        }
        break;
    case 3:
        if (buttons_held[0] != CROSS_DOWN && buttons_held[0] != 0) {
            if (buttons_held[0] == CROSS_UP) {
                title_code_step++;
            } else {
                title_code_step = CODE_WRONG;
            }
        }
        break;
    case 4:
        if (buttons_held[0] != CROSS_UP && buttons_held[0] != 0) {
            if (buttons_held[0] == C_DOWN) {
                title_code_step++;
            } else {
                title_code_step = CODE_WRONG;
            }
        }
        break;
    case 5:
        if (buttons_held[0] != C_DOWN && buttons_held[0] != 0) {
            if (buttons_held[0] == C_UP) {
                title_code_step++;
            } else {
                title_code_step = CODE_WRONG;
            }
        }
        break;
    case 6:
        if (buttons_held[0] != C_UP && buttons_held[0] != 0) {
            if (buttons_held[0] == BTN_L) {
                title_code_step++;
            } else {
                title_code_step = CODE_WRONG;
            }
        }
        break;
    case 7:
        if (buttons_held[0] != BTN_L && buttons_held[0] != 0) {
            if (buttons_held[0] == BTN_R) {
                title_code_step++;
            } else {
                title_code_step = CODE_WRONG;
            }
        }
        break;
    case 8:
        if (buttons_held[0] != BTN_R && buttons_held[0] != 0) {
            if (buttons_held[0] == BTN_Z) {
                title_code_step++;
            } else {
                title_code_step = CODE_WRONG;
            }
        }
        break;
    case 9:
        if (buttons_held[0] != BTN_Z && buttons_held[0] != 0) {
            if (buttons_held[0] == CROSS_LEFT) {
                title_code_step++;
            } else {
                title_code_step = CODE_WRONG;
            }
        }
        break;
    case 10:
        if (buttons_held[0] != CROSS_LEFT && buttons_held[0] != 0) {
            if (buttons_held[0] == C_RIGHT) {
                title_code_step++;
            } else {
                title_code_step = CODE_WRONG;
            }
        }
        break;
    case 11:
        if (buttons_held[0] != C_RIGHT && buttons_held[0] != 0) {
            if (buttons_held[0] == STICK_UP) {
                title_code_step++;
            } else {
                title_code_step = CODE_WRONG;
            }
        }
        break;
    case 12:
        if (buttons_held[0] != STICK_UP && buttons_held[0] != 0) {
            if (buttons_held[0] == BTN_B) {
                title_code_step++;
            } else {
                title_code_step = CODE_WRONG;
            }
        }
        break;
    case 13:
        if (buttons_held[0] != BTN_B && buttons_held[0] != 0) {
            if (buttons_held[0] == CROSS_RIGHT) {
                title_code_step++;
            } else {
                title_code_step = CODE_WRONG;
            }
        }
        break;
    case 14:
        if (buttons_held[0] != CROSS_RIGHT && buttons_held[0] != 0) {
            if (buttons_held[0] == C_LEFT) {
                title_code_step++;
            } else {
                title_code_step = CODE_WRONG;
            }
        }
        break;
    case 15:
        if (buttons_held[0] != C_LEFT && buttons_held[0] != 0) {
            if (buttons_held[0] == BTN_START) {
                return TRUE;
            }
            title_code_step = CODE_WRONG;
        }
        break;
    }
    return FALSE;
}
