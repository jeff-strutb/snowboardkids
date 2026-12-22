/* The start of a race: who rides, how many, the screen's views, and the first
 * look at the course before the start. */
#include "sbk.h"
#include "save.h"

#define COURSES 11
#define PLACES 5
#define RIDERS 4
#define DARK_COURSE 6  /* seen less far than the others */
#define NO_RUN_COURSE 7 /* no run is kept for it */

typedef struct Task {
    /* 0x00 */ u8 pad00[0x18];
    /* 0x18 */ s32 frames;
    /* 0x1C */ s32 step;
    /* 0x20 */ s32 hold;
} Task;

typedef struct Camera {
    /* 0x00 */ u8 pad00[0xAC];
    /* 0xAC */ s8 shown;
    /* 0xAD */ u8 padAD[3];
} Camera; /* 0xB0 */

typedef struct View {
    /* 0x00 */ u8 pad00[8];
    /* 0x08 */ s16 fade; /* how black it is, 0 to 255 */
    /* 0x0A */ u8 pad0A[0xA6];
} View; /* 0xB0 */

#define RUN_FRAMES 0x1194 /* 2 minutes 30 seconds */

/* A run as it is recorded, frame by frame. */
typedef struct Run {
    /* 0x00 */ s32 frame;
    /* 0x04 */ s32 length;
    /* 0x08 */ s8 good; /* 0 when the run did not fit */
    /* 0x09 */ s8 course;
    /* 0x0A */ s8 character;
    /* 0x0B */ s8 board;
    /* 0x0C */ s8 design;
    /* 0x000D */ s8 stick_x[RUN_FRAMES];
    /* 0x11A1 */ s8 stick_y[RUN_FRAMES];
    /* 0x2335 */ u8 buttons[RUN_FRAMES];
} Run; /* 0x34CC */

extern u8 last_course_won;
extern u8 computer_characters[];          /* the riders the computer takes, 4 for each course */
extern u8 *computer_boards[];         /* by course: the board and the design of each of them */
extern u8 computer_fire_chances[];
extern u8 draw_wait_length;            /* the screen is split */
extern u8 screen_fades_white;
extern s16 screen_dark;      /* how dark the screen is, 0 to 0xFF */
extern u8 rumble_on;
extern u8 menu_mode;            /* 0 battle, 1 skill, 2 time trial */
extern s16 loaded_blocks[];         /* the memory blocks things were loaded to */
extern Camera cameras[4];
extern View views[4];
extern s16 course;           /* the course */
extern s16 lap_count;           /* the laps */
extern s8 rider_count;            /* how many ride */
extern u8 player_count;            /* how many of them play */
extern u8 race_paused;            /* the race is paused */
extern u8 pause_choice;            /* what is chosen in the pause */
extern u8 replay_on;            /* this is the replay */
extern u8 opening_scene_on;
extern u8 lesson_tried;
extern u8 lesson_shown;
extern s16 lift_turn_next;
extern u8 result_kind;
extern s32 scene_signal;           /* what is over so far, by bits */
extern Task *current_task;         /* the task being run */

void RumbleFind(u16 controller);
void BestRunUnpack(void);
void MemoryNothing(void);
s32 MemoryTake(s32 size);
void *MemoryAddress(s16 block);
void RandomRestartCourse(void);
void CourseLoadFiles(void);
void CourseLoadRiders(void);
void CourseMakeObjects(void);
void CourseSignInit(Object *);
void StartSignalInit(Object *);
void StartSignsInit(Object *);
void CameraSetMode(u16 camera, u16 mode);
void CameraResetAll(void);
void ViewOpen(s32 number, s32 x, s32 y, u16 width, u16 height, u16 port_width, u16 port_height, f32 aspect);
void ViewOpenNear(s32 number, s32 x, s32 y, u16 width, u16 height, u16 port_width, u16 port_height, f32 aspect);
void ViewsReset(void);
void ObjectListInit(s32 mode);
Object *ObjectMake();
void SongPlay(s32 song);
void SongStop(s32 speed);
void SoundsSilence(void);
void ReplayMomentsInit(void);
void RaceFrameOutside(void);
void PanelInit(void);
void RidersSetUp(void);
void TaskSetStep(void (*scene)(void), s32 which);
void RaceFadeIn(void);
void RaceOpenViews(void);
void RaceWaitStart(void);

/*
 * @routine 80073988 RaceInit
 * WHAT IT DOES: Sets a race up: the riders, the memory for a time trial, the
 *   views, and goes on to the first look at the course or right to the start.
 * HOW: The players keep what they chose; for the others it goes down the
 *   course's list of riders and takes each one no player has. The list has no
 *   end: it relies on finding enough. On a time trial it takes memory to record
 *   the run in, and when a run is kept for the course a second rider rides it.
 * Entry: the course, the players and the kind of race in their globals. Exit:
 *   nothing.
 */
void RaceInit(void) {
    s32 i;
    s32 j;
    s32 next;
    s32 unused;
    s32 unused2;
    Player *p;
    Run *run;
    u16 *kept;

    race_paused = 0;
    pause_choice = 0;
    replay_on = 0;
    result_kind = 0;
    opening_scene_on = 0;
    lesson_tried = 0;
    lesson_shown = 0;
    last_course_won = 0;
    SoundsSilence();
    SongStop(0);
    riders[0].by_computer = 1;
    riders[1].by_computer = 1;
    riders[2].by_computer = 1;
    riders[3].by_computer = 1;
    riders[0].item_odds = computer_fire_chances[course];
    riders[1].item_odds = computer_fire_chances[course];
    riders[2].item_odds = computer_fire_chances[course];
    riders[3].item_odds = computer_fire_chances[course];
    riders[0].shot_odds = computer_fire_chances[course];
    riders[1].shot_odds = computer_fire_chances[course];
    riders[2].shot_odds = computer_fire_chances[course];
    riders[3].shot_odds = computer_fire_chances[course];
    if (player_count != 1) {
        riders[0].item_odds = 0;
        riders[1].item_odds = 0;
        riders[2].item_odds = 0;
        riders[3].item_odds = 0;
        riders[0].shot_odds = 0;
        riders[1].shot_odds = 0;
        riders[2].shot_odds = 0;
        riders[3].shot_odds = 0;
    }
    riders[0].rider_number = 0;
    riders[1].rider_number = 1;
    riders[2].rider_number = 2;
    riders[3].rider_number = 3;
    for (i = 0; i < player_count; i++) {
        riders[i].by_computer = 0;
    }
    riders[0].character = riders[0].chosen_character;
    riders[1].character = riders[1].chosen_character;
    riders[2].character = riders[2].chosen_character;
    riders[3].character = riders[3].chosen_character;
    riders[0].board = riders[0].chosen_board;
    riders[1].board = riders[1].chosen_board;
    riders[2].board = riders[2].chosen_board;
    riders[3].board = riders[3].chosen_board;
    riders[0].board_design = riders[0].chosen_design;
    riders[1].board_design = riders[1].chosen_design;
    riders[2].board_design = riders[2].chosen_design;
    riders[3].board_design = riders[3].chosen_design;
    next = 0;
    for (i = player_count; i < RIDERS; i++) {
        while (1) {
            unused = 1;
            riders[i].character = computer_characters[course * 4 + next];
            next++;
            for (j = 0; j < player_count; j++) {
                if (riders[i].character == riders[j].character) {
                    unused = 0;
                }
            }
            if (unused != 0) {
                break;
            }
        }
        riders[i].board = computer_boards[course][riders[i].character * 2];
        riders[i].board_design = computer_boards[course][riders[i].character * 2 + 1];
    }
    if (menu_mode == 0) {
        riders[0].takes_part = 1;
        riders[1].takes_part = 1;
        riders[2].takes_part = 1;
        riders[3].takes_part = 1;
        rider_count = 4;
        lift_turn_next = 100;
        ObjectListInit(1);
    } else {
        riders[0].takes_part = 1;
        riders[1].takes_part = 0;
        riders[2].takes_part = 0;
        riders[3].takes_part = 0;
        rider_count = 1;
        lap_count = 1;
        lift_turn_next = 100;
        ObjectListInit(2);
    }
    for (i = 0; i < RIDERS; i++) {
        riders[i].run_recording = 0;
        riders[i].run_playing = 0;
        riders[i].is_ghost = 0;
    }
    if (menu_mode == 2) {
        ReplayMomentsInit();
        riders[0].run_recording = 1;
        loaded_blocks[43] = MemoryTake(sizeof(Run));
        run = MemoryAddress(loaded_blocks[43]);
        run->frame = 0;
        run->good = 1;
        run->course = course;
        run->character = riders[0].character;
        run->board = riders[0].board;
        run->design = riders[0].board_design;
        for (i = 0; i < RUN_FRAMES; i++) {
            run->stick_x[i] = 0;
            run->stick_y[i] = 0;
            run->buttons[i] = 0;
        }
        switch (course) {
        case 0:
            kept = &save_records[0].runs[0].size;
            break;
        case 1:
            kept = &save_records[0].runs[1].size;
            break;
        case 2:
            kept = &save_records[0].runs[2].size;
            break;
        case 3:
            kept = &save_records[0].runs[3].size;
            break;
        case 4:
            kept = &save_records[0].runs[4].size;
            break;
        case 5:
            kept = &save_records[0].runs[5].size;
            break;
        case 6:
            kept = &save_records[0].runs[6].size;
            break;
        case 8:
            kept = &save_records[0].runs[7].size;
            break;
        case 9:
            kept = &save_records[0].runs[8].size;
            break;
        }
        if (course != NO_RUN_COURSE) {
            if (*kept != 0) {
                loaded_blocks[7] = MemoryTake(sizeof(Run));
                BestRunUnpack();
                run = MemoryAddress(loaded_blocks[7]);
                if (run->good != 0) {
                    run->frame = 0;
                    riders[1].takes_part = 1;
                    riders[1].by_computer = 0;
                    riders[1].is_ghost = 1;
                    riders[1].run_playing = 1;
                    riders[1].character = run->character;
                    riders[1].board = run->board;
                    riders[1].board_design = run->design;
                    rider_count = 2;
                }
            }
        }
    }
    CourseLoadFiles();
    CourseLoadRiders();
    scene_signal = 1;
    CameraResetAll();
    ViewsReset();
    if (course != DARK_COURSE) {
        ViewOpen(0, 160, 120, 288, 208, 320, 240, 1.3333334f);
    } else {
        ViewOpenNear(0, 160, 120, 288, 208, 320, 240, 1.3333334f);
    }
    cameras[0].shown = 1;
    draw_wait_length = 0;
    RidersSetUp();
    PanelInit();
    CourseMakeObjects();
    screen_dark = 0xFF;
    if (menu_mode == 2) {
        RandomRestartCourse();
    }
    rumble_on = 1;
    if (menu_mode == 0) {
        current_task->frames = 0;
        current_task->step = 0;
        current_task->hold = 30;
        ObjectMake(CourseSignInit, 0, 100);
        TaskSetStep(RaceFadeIn, 0);
    } else {
        ObjectMake(StartSignsInit, 6, 100);
        ObjectMake(StartSignalInit, 6, 100);
        TaskSetStep(RaceWaitStart, 0);
    }
    for (i = 0; i < player_count; i++) {
        RumbleFind(i);
    }
    MemoryNothing();
}

/*
 * @routine 800740C0 RaceFadeIn
 * WHAT IT DOES: Fades the course in and holds it for a while.
 * HOW: When it is light it counts 30 frames down, then changes the camera,
 *   starts the song and goes on to RaceOpenViews.
 * Entry: nothing. Exit: nothing.
 */
void RaceFadeIn(void) {
    screen_dark -= 8;
    if (screen_dark < 0) {
        screen_dark = 0;
        current_task->hold--;
    }
    if (current_task->hold == 0) {
        CameraSetMode(0, 30);
        SongPlay(5);
        TaskSetStep(RaceOpenViews, 0);
    }
    RaceFrameOutside();
    views[0].fade = 0xFF;
}

/*
 * @routine 80074160 RaceOpenViews
 * WHAT IT DOES: Looks at the course for 50 frames, darkens, and opens a view
 *   for every player.
 * HOW: One player has the whole screen, two a half each, three and four a
 *   quarter each. The seventh course has views that see less far.
 * Entry: nothing. Exit: nothing.
 */
void RaceOpenViews(void) {
    if (current_task->step >= 50) {
        screen_fades_white = 1;
        screen_dark += 22;
        if (screen_dark >= 0x100) {
            CameraSetMode(0, 1);
            screen_dark = 0xFF;
            ObjectMake(StartSignsInit, 6, 100);
            ObjectMake(StartSignalInit, 6, 100);
            switch (player_count) {
            case 1:
                if (course != DARK_COURSE) {
                    ViewOpen(0, 160, 120, 288, 208, 320, 240, 1.3333334f);
                } else {
                    ViewOpenNear(0, 160, 120, 288, 208, 320, 240, 1.3333334f);
                }
                cameras[0].shown = 1;
                draw_wait_length = 0;
                break;
            case 2:
                if (course != DARK_COURSE) {
                    ViewOpen(0, 160, 67, 288, 104, 320, 120, 2.6666667f);
                    ViewOpen(1, 160, 173, 288, 104, 320, 120, 2.6666667f);
                } else {
                    ViewOpenNear(0, 160, 67, 288, 104, 320, 120, 2.6666667f);
                    ViewOpenNear(1, 160, 173, 288, 104, 320, 120, 2.6666667f);
                }
                cameras[0].shown = 1;
                cameras[1].shown = 1;
                draw_wait_length = 1;
                break;
            case 3:
                if (course != DARK_COURSE) {
                    ViewOpen(0, 87, 67, 144, 104, 160, 120, 1.3333334f);
                    ViewOpen(1, 87, 173, 144, 104, 160, 120, 1.3333334f);
                    ViewOpen(2, 233, 67, 144, 104, 160, 120, 1.3333334f);
                } else {
                    ViewOpenNear(0, 87, 67, 144, 104, 160, 120, 1.3333334f);
                    ViewOpenNear(1, 87, 173, 144, 104, 160, 120, 1.3333334f);
                    ViewOpenNear(2, 233, 67, 144, 104, 160, 120, 1.3333334f);
                }
                cameras[0].shown = 1;
                cameras[1].shown = 1;
                cameras[2].shown = 1;
                draw_wait_length = 1;
                break;
            case 4:
                if (course != DARK_COURSE) {
                    ViewOpen(0, 87, 67, 144, 104, 160, 120, 1.3333334f);
                    ViewOpen(1, 87, 173, 144, 104, 160, 120, 1.3333334f);
                    ViewOpen(2, 233, 67, 144, 104, 160, 120, 1.3333334f);
                    ViewOpen(3, 233, 173, 144, 104, 160, 120, 1.3333334f);
                } else {
                    ViewOpenNear(0, 87, 67, 144, 104, 160, 120, 1.3333334f);
                    ViewOpenNear(1, 87, 173, 144, 104, 160, 120, 1.3333334f);
                    ViewOpenNear(2, 233, 67, 144, 104, 160, 120, 1.3333334f);
                    ViewOpenNear(3, 233, 173, 144, 104, 160, 120, 1.3333334f);
                }
                cameras[0].shown = 1;
                cameras[1].shown = 1;
                cameras[2].shown = 1;
                cameras[3].shown = 1;
                draw_wait_length = 1;
                break;
            }
            TaskSetStep(RaceWaitStart, 0);
        }
    } else {
        current_task->step++;
        screen_dark -= 16;
        if (screen_dark < 0) {
            screen_dark = 0;
        }
    }
    RaceFrameOutside();
}
