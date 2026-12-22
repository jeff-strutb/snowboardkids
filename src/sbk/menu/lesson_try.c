/* The lessons that are tried: nine runs, one after another, with the player on
 * pad one. After each the player goes on, tries again or leaves. lesson_tried is
 * the lesson, 1 to 9. */
#include "sbk.h"

#define WIDE 1.3333334f
#define WINDOW_ASPECT 2.2857144f
#define OPEN_FRAMES 16
#define LAST_LESSON 9
#define DIMMED 0x80

enum {
    GO_ON = 1,
    TRY_AGAIN,
    LEAVE
};

typedef struct Task {
    u8 pad00[0x18];
    s32 time; /* 0x18 frames, or how far a view has opened or faded */
} Task;

typedef struct View {
    u8 pad00[0xAC];
    s8 shown; /* 0xAC */
    u8 padAD[3];
} View; /* 0xB0 */

typedef struct Screen {
    u8 pad00[8];
    s16 fade; /* how black it is, 0 to 255 */
    u8 pad0A[0xA6];
} Screen; /* 0xB0 */

extern u8 big_letters_file[];
extern u8 narrow_letters_file[];
extern u8 message_window_file[];
extern u8 message_window_file_end[];

extern u8 draw_wait_length;
extern s16 screen_dark;
extern u8 rumble_on;
extern u8 menu_mode;
extern u8 menu_answer;
extern View cameras[4];
extern Screen views[4];
extern s16 course;
extern s16 lap_count;
extern s8 rider_count;
extern u8 player_count;
extern u8 race_paused;
extern u8 replay_on;
extern u8 opening_scene_on;
extern u8 lesson_tried;
extern u8 lesson_shown;
extern s16 lift_turn_next;
extern u8 skill_game;
extern u8 result_kind;
extern s32 scene_signal;
extern Task *current_task;
extern u8 frames_free;
extern u8 drawing_off;

void LessonTryNext(void);
void LessonTryInit(void);
void LessonTryFadeIn(void);
void LessonTryText(void);
void LessonTryOpen(void);
void LessonTryRun(void);
void LessonTryDim(void);
void LessonTryAsk(void);
void LessonTryFadeOut(void);
void LessonTryAnswer(void);
void LessonTryLeave(void);
void LessonCloseFadeIn(void);
void LessonCloseText(void);
void LessonCloseFadeOut(void);
void LessonCloseEnd(void);
void LessonTryEnd(void);
void LessonAnswersInit(Object *o);
void LessonTextInit(Object *o);
void LessonTextEndInit(Object *o);
void LessonNameInit(Object *o);
void CornerMarksInit(Object *o);
void FileLoadPacked(u8 *start, u8 *end, s32 slot);
void CourseLoadFiles(void);
void CourseLoadRiders(void);
void CourseMakeObjects(void);
void DataSlotsFreeScene(void);
void CameraResetAll(void);
void CameraRunAll(void);
void ViewsReset(void);
void ViewOpen(s32 view, s32 x, s32 y, u16 clip_width, s32 clip_height, s32 width, s32 height, f32 aspect);
void ObjectListInit(s32 mode);
void ObjectsRun(void);
void ObjectsRunFirstHalf(s32 last);
void ObjectsRunSecondHalf(void);
Object *ObjectMake(void (*update)(Object *), u16 pool, s32 priority);
void SongPlay(s32 tune);
void SongStop(s32 frames);
void SoundsSilence(void);
void PanelInit(void);
void PanelStep(void);
void RidersSetUp(void);
void RidersStep(void);
void RidersFinishFrame(void);
void TaskEnd(s32 priority);
void TaskSetStep(void (*update)(void), s32 which);
void TaskResume(s32 id);

/*
 * @routine 8003FFD0 LessonTryStart
 * WHAT IT DOES: Starts the tried lessons at the first.
 * HOW: Sets lesson_tried and goes on to LessonTryNext.
 * Entry: nothing. Exit: lesson_tried is 1.
 */
void LessonTryStart(void) {
    lesson_tried = 1;
    TaskSetStep(LessonTryNext, 0);
}

/*
 * @routine 80040004 LessonTryNext
 * WHAT IT DOES: Lets a frame pass before the next lesson is set up.
 * HOW: Goes on to LessonTryInit.
 * Entry: nothing. Exit: nothing.
 */
void LessonTryNext(void) {
    TaskSetStep(LessonTryInit, 0);
}

/*
 * @routine 8004002C LessonTryInit
 * WHAT IT DOES: Sets a tried lesson up in a small window, its text under it.
 * HOW: Lessons 1 to 6 are on course 0, the rest on course 9. The player is alone but in
 *   lessons 7 and 8, which have all four riders.
 * Entry: nothing. Exit: the race's globals are set, scene_signal is 1, the screen is dark.
 */
void LessonTryInit(void) {
    s32 i;

    switch (lesson_tried) {
    case 1:
    case 2:
    case 3:
    case 4:
    case 5:
    case 6:
        course = 0;
        break;
    default:
        course = 9;
        break;
    }
    race_paused = 0;
    replay_on = 0;
    result_kind = 0;
    opening_scene_on = 0;
    lesson_shown = 0;
    menu_mode = 0;
    skill_game = 0;
    riders[0].by_computer = 0;
    riders[1].by_computer = 1;
    riders[2].by_computer = 1;
    riders[3].by_computer = 1;
    riders[0].character = 0;
    riders[1].character = 1;
    riders[2].character = 2;
    riders[3].character = 3;
    riders[0].board = 0;
    riders[1].board = 0;
    riders[2].board = 0;
    riders[3].board = 0;
    riders[0].board_design = 3;
    riders[1].board_design = 5;
    riders[2].board_design = 6;
    riders[3].board_design = 7;
    riders[0].rider_number = 0;
    riders[1].rider_number = 1;
    riders[2].rider_number = 2;
    riders[3].rider_number = 3;
    player_count = 1;
    switch (lesson_tried) {
    case 1:
    case 2:
    case 3:
    case 4:
    case 5:
    case 6:
    case 9:
        riders[0].takes_part = 1;
        riders[1].takes_part = 0;
        riders[2].takes_part = 0;
        riders[3].takes_part = 0;
        rider_count = 1;
        break;
    case 7:
    case 8:
    default:
        riders[0].takes_part = 1;
        riders[1].takes_part = 1;
        riders[2].takes_part = 1;
        riders[3].takes_part = 1;
        rider_count = 4;
        break;
    }
    lap_count = 5;
    lift_turn_next = 100;
    ObjectListInit(1);
    for (i = 0; i < 4; i++) {
        riders[i].run_recording = 0;
        riders[i].run_playing = 0;
        riders[i].is_ghost = 0;
    }
    CourseLoadFiles();
    CourseLoadRiders();
    CameraResetAll();
    ViewsReset();
    cameras[0].shown = 1;
    draw_wait_length = 0;
    RidersSetUp();
    PanelInit();
    ViewOpen(0, 160, 80, 264, 120, 320, 140, WINDOW_ASPECT);
    cameras[0].shown = 1;
    draw_wait_length = 0;
    CourseMakeObjects();
    screen_dark = 255;
    rumble_on = 0;
    scene_signal = 1;
    FileLoadPacked(big_letters_file, narrow_letters_file, 0x29);
    FileLoadPacked(message_window_file, message_window_file_end, 0x2A);
    menu_answer = 0;
    ObjectMake(LessonTextInit, 0, 100);
    ObjectMake(LessonNameInit, 0, 99);
    ObjectMake(CornerMarksInit, 0, 100);
    TaskSetStep(LessonTryFadeIn, 0);
    SongPlay(7);
}

/*
 * @routine 80040360 LessonTryFadeIn
 * WHAT IT DOES: Fades the lesson's window in.
 * HOW: Takes 16 off the fade each frame, goes on to LessonTryText when it falls below 0.
 *   The race runs meanwhile.
 * Entry: nothing. Exit: nothing.
 */
void LessonTryFadeIn(void) {
    screen_dark -= 16;
    if (screen_dark < 0) {
        screen_dark = 0;
        TaskSetStep(LessonTryText, 0);
    }
    RidersStep();
    ObjectsRunFirstHalf(99);
    RidersFinishFrame();
    ObjectsRunSecondHalf();
    CameraRunAll();
    views[0].fade = 0x80;
}

/*
 * @routine 800403D8 LessonTryText
 * WHAT IT DOES: Runs the lesson in its window until its text has been read.
 * HOW: The text's object sets menu_answer; then the music fades and LessonTryOpen opens
 *   the window.
 * Entry: nothing. Exit: nothing.
 */
void LessonTryText(void) {
    RidersStep();
    ObjectsRunFirstHalf(99);
    RidersFinishFrame();
    ObjectsRunSecondHalf();
    CameraRunAll();
    if (menu_answer != 0) {
        current_task->time = 0;
        SongStop(32);
        TaskSetStep(LessonTryOpen, 0);
    }
    views[0].fade = 0x80;
}

/*
 * @routine 80040450 LessonTryOpen
 * WHAT IT DOES: Opens the lesson's window to the full screen in 16 frames.
 * HOW: Moves the view's middle, size and aspect in a straight line from the window's to
 *   the screen's; at the end sets the screen's own, starts tune 15 and goes on to
 *   LessonTryRun.
 * Entry: nothing. Exit: nothing.
 */
void LessonTryOpen(void) {
    s16 clip_width;
    s16 y;
    s16 clip_height;
    s16 height;
    f32 aspect;

    current_task->time++;
    clip_width = current_task->time * 24 / OPEN_FRAMES + 264;
    y = current_task->time * 40 / OPEN_FRAMES + 80;
    clip_height = current_task->time * 88 / OPEN_FRAMES + 120;
    height = current_task->time * 100 / OPEN_FRAMES + 140;
    aspect = current_task->time * -0.9523809523809523 / OPEN_FRAMES + 2.2857142857142856;
    ViewOpen(0, 160, y, clip_width, clip_height, 320, height, aspect);
    if (current_task->time == OPEN_FRAMES) {
        SongPlay(15);
        ViewOpen(0, 160, 120, 288, 208, 320, 240, WIDE);
        TaskSetStep(LessonTryRun, 0);
    }
    RidersStep();
    ObjectsRunFirstHalf(99);
    RidersFinishFrame();
    ObjectsRunSecondHalf();
    CameraRunAll();
}

/*
 * @routine 80040638 LessonTryRun
 * WHAT IT DOES: Runs the lesson until the player comes to its end.
 * HOW: Each lesson ends at a place on the course: when the player's path_piece is the
 *   lesson's number the music fades and LessonTryDim stops the run.
 * Entry: nothing. Exit: scene_signal is 0.
 */
void LessonTryRun(void) {
    scene_signal = 0;
    RidersStep();
    ObjectsRunFirstHalf(99);
    RidersFinishFrame();
    ObjectsRunSecondHalf();
    CameraRunAll();
    PanelStep();
    current_task->time = 0;
    switch (lesson_tried) {
    case 1:
        if (riders[0].path_piece == 80) {
            TaskSetStep(LessonTryDim, 0);
            SongStop(64);
        }
        break;
    case 2:
    case 3:
    case 4:
    case 5:
        if (riders[0].path_piece == 156) {
            TaskSetStep(LessonTryDim, 0);
            SongStop(64);
        }
        break;
    case 6:
        if (riders[0].path_piece == 180) {
            TaskSetStep(LessonTryDim, 0);
            SongStop(64);
        }
        break;
    case 7:
    case 8:
        if (riders[0].path_piece == 22) {
            TaskSetStep(LessonTryDim, 0);
            SongStop(64);
        }
        break;
    case 9:
        if (riders[0].path_piece == 54) {
            TaskSetStep(LessonTryDim, 0);
            SongStop(64);
        }
        break;
    }
}

/*
 * @routine 800407AC LessonTryDim
 * WHAT IT DOES: Holds the riders and dims the lesson's view in 8 frames.
 * HOW: race_paused holds the riders. At full dimming makes the object that asks what to
 *   do next.
 * Entry: nothing. Exit: menu_answer is 0, no answer yet.
 */
void LessonTryDim(void) {
    race_paused = 1;
    menu_answer = 0;
    RidersStep();
    ObjectsRunFirstHalf(99);
    RidersFinishFrame();
    ObjectsRunSecondHalf();
    CameraRunAll();
    PanelStep();
    current_task->time += 16;
    if (current_task->time == DIMMED) {
        ObjectMake(LessonAnswersInit, 0, 100);
        TaskSetStep(LessonTryAsk, 0);
    }
    views[0].fade = current_task->time;
}

/*
 * @routine 8004086C LessonTryAsk
 * WHAT IT DOES: Keeps the held lesson on the screen until the player has answered.
 * HOW: The question's object sets menu_answer; then LessonTryFadeOut fades out.
 * Entry: nothing. Exit: nothing.
 */
void LessonTryAsk(void) {
    race_paused = 1;
    RidersStep();
    ObjectsRunFirstHalf(99);
    RidersFinishFrame();
    ObjectsRunSecondHalf();
    CameraRunAll();
    PanelStep();
    views[0].fade = DIMMED;
    if (menu_answer != 0) {
        TaskSetStep(LessonTryFadeOut, 0);
    }
}

/*
 * @routine 800408E4 LessonTryFadeOut
 * WHAT IT DOES: Fades the held lesson out.
 * HOW: Adds 16 to the fade each frame; from 255 on asks for the screen to be given up
 *   and goes on to LessonTryAnswer.
 * Entry: nothing. Exit: nothing.
 */
void LessonTryFadeOut(void) {
    race_paused = 1;
    RidersStep();
    ObjectsRunFirstHalf(99);
    RidersFinishFrame();
    ObjectsRunSecondHalf();
    CameraRunAll();
    PanelStep();
    views[0].fade = DIMMED;
    screen_dark += 16;
    if (screen_dark >= 255) {
        drawing_off = 1;
        TaskSetStep(LessonTryAnswer, 0);
    }
}

/*
 * @routine 8004097C LessonTryAnswer
 * WHAT IT DOES: Does what the player answered after a lesson.
 * HOW: Waits until frames_free is 2, gives the loaded files back, then sets the next
 *   lesson up, the same one, or leaves by LessonTryLeave.
 * Entry: nothing. Exit: lesson_tried is the lesson to come.
 */
void LessonTryAnswer(void) {
    if (frames_free == 2) {
        SoundsSilence();
        DataSlotsFreeScene();
        drawing_off = 0;
        draw_wait_length = 0;
        if (menu_answer == GO_ON) {
            if (lesson_tried < LAST_LESSON) {
                lesson_tried++;
            }
            TaskSetStep(LessonTryNext, 0);
        }
        if (menu_answer == TRY_AGAIN) {
            TaskSetStep(LessonTryInit, 0);
        }
        if (menu_answer == LEAVE) {
            TaskSetStep(LessonTryLeave, 0);
        }
    }
}

/*
 * @routine 80040A48 LessonTryLeave
 * WHAT IT DOES: Leaves the tried lessons; after the last one a closing text is shown
 *   first.
 * HOW: Any other lesson goes straight to LessonTryEnd. The last loads the text's
 *   pictures and makes its object.
 * Entry: nothing. Exit: nothing.
 */
void LessonTryLeave(void) {
    if (lesson_tried != LAST_LESSON) {
        TaskSetStep(LessonTryEnd, 0);
    } else {
        FileLoadPacked(big_letters_file, narrow_letters_file, 0x29);
        FileLoadPacked(message_window_file, message_window_file_end, 0x2A);
        menu_answer = 0;
        draw_wait_length = 0;
        screen_dark = 255;
        ViewsReset();
        ObjectListInit(0);
        ObjectMake(LessonTextEndInit, 0, 100);
        TaskSetStep(LessonCloseFadeIn, 0);
    }
}

/*
 * @routine 80040B04 LessonCloseFadeIn
 * WHAT IT DOES: Fades the closing text in.
 * HOW: Takes 16 off the fade each frame; at 0 goes on to LessonCloseText.
 * Entry: nothing. Exit: nothing.
 */
void LessonCloseFadeIn(void) {
    screen_dark -= 16;
    if (screen_dark <= 0) {
        screen_dark = 0;
        TaskSetStep(LessonCloseText, 0);
    }
    ObjectsRun();
}

/*
 * @routine 80040B54 LessonCloseText
 * WHAT IT DOES: Shows the closing text until it has been read.
 * HOW: Its object sets menu_answer.
 * Entry: nothing. Exit: nothing.
 */
void LessonCloseText(void) {
    if (menu_answer != 0) {
        TaskSetStep(LessonCloseFadeOut, 0);
    }
    ObjectsRun();
}

/*
 * @routine 80040B90 LessonCloseFadeOut
 * WHAT IT DOES: Fades the closing text out.
 * HOW: Adds 16 to the fade each frame; once dark asks for the screen to be given up and
 *   goes on to LessonCloseEnd.
 * Entry: nothing. Exit: nothing.
 */
void LessonCloseFadeOut(void) {
    screen_dark += 16;
    if (screen_dark >= 255) {
        screen_dark = 255;
        drawing_off = 1;
        TaskSetStep(LessonCloseEnd, 0);
    }
    ObjectsRun();
}

/*
 * @routine 80040BF4 LessonCloseEnd
 * WHAT IT DOES: Clears up after the closing text.
 * HOW: Waits until frames_free is 2 and gives the loaded files back.
 * Entry: nothing. Exit: nothing.
 */
void LessonCloseEnd(void) {
    if (frames_free == 2) {
        DataSlotsFreeScene();
        drawing_off = 0;
        draw_wait_length = 0;
        TaskSetStep(LessonTryEnd, 0);
    }
}

/*
 * @routine 80040C44 LessonTryEnd
 * WHAT IT DOES: Ends the tried lessons.
 * HOW: Wakes the task that waits for this one and ends its own.
 * Entry: nothing. Exit: scene_signal is 0.
 */
void LessonTryEnd(void) {
    scene_signal = 0;
    TaskResume(3);
    TaskEnd(4);
}
