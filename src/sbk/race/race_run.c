/* The race itself, frame by frame: the start's light, the pause and its three
 * choices, and the end, with who won when the screen is split. */
#include "sbk.h"

#define START 0x1000
#define UP 0x10800   /* the cross or the stick */
#define DOWN 0x20400

#define GO_ON 0
#define LEAVE 1
#define AGAIN 2

#define PLAIN 26  /* the colours of the pause's lines */
#define CHOSEN 27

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

extern u8 screen_fades_white;
extern s16 screen_dark;      /* how dark the screen is, 0 to 0xFF */
extern u8 rumble_on;
extern u8 menu_mode;        /* 0 battle, 1 skill, 2 time trial */
extern s16 loaded_blocks[];     /* the memory blocks things were loaded to */
extern Camera cameras[4];
extern u8 player_count;        /* how many play */
extern u8 race_paused;        /* the race is paused */
extern u8 pause_choice;        /* what is chosen in the pause */
extern s32 scene_signal;       /* what is over so far, by bits: 1 start, 2 goal, 8 */
extern Task *current_task;     /* the task being run */
extern u8 drawing_off;
extern s32 buttons_pressed[];     /* the buttons just pressed, by controller */
extern void *front_draw_list;     /* what is still to be drawn over the views */

void RumbleFind(u16 controller);
void *MemoryAddress(s16 block);
void SpriteDraw(s16 x, s16 y, void *pictures, u16 number);
void SpriteDrawRecoloured(s16 x, s16 y, void *pictures, u16 number, s32 colours);
s32 DrawQueueAdd(void **list, void (*draw)(s32), s32 arg);
s32 SoundPlay(s16 sound, s16 priority);
void SongPlayForCourse(void);
void ReplayMomentsKeep(void);
void RaceEnd(void);
void RaceFrame(void);
s32 RaceIsOver(void);
void TaskSetStep(void (*scene)(void), s32 which);
void RacePauseDraw(s32 arg);
void RaceRun(void);
void RaceFindBest(void);
void WinnerViewGrow(void);
void ResultJudge(void);

/*
 * @routine 800747E8 RaceWaitStart
 * WHAT IT DOES: Runs the race up to the start signal.
 * HOW: Lightens the screen; when bit 0 of scene_signal is cleared it starts the
 *   course's song and goes on to RaceRun.
 * Entry: nothing. Exit: nothing.
 */
void RaceWaitStart(void) {
    if (screen_dark != 0) {
        screen_dark -= 16;
    }
    if (screen_dark < 0) {
        screen_dark = 0;
    }
    RaceFrame();
    if ((scene_signal & 1) == 0) {
        screen_fades_white = 0;
        SongPlayForCourse();
        TaskSetStep(RaceRun, 0);
    }
}

/*
 * @routine 80074864 RacePauseDraw
 * WHAT IT DOES: Draws the pause's window: a heading and three lines.
 * HOW: The chosen line has other colours.
 * Entry: arg is not used. Exit: nothing.
 */
void RacePauseDraw(s32 arg) {
    s32 colours;

    SpriteDraw(-20, -16, MemoryAddress(loaded_blocks[31]), 87);
    colours = PLAIN;
    if (pause_choice == GO_ON) {
        colours = CHOSEN;
    }
    SpriteDrawRecoloured(-28, 0, MemoryAddress(loaded_blocks[31]), 88, colours);
    colours = PLAIN;
    if (pause_choice == LEAVE) {
        colours = CHOSEN;
    }
    SpriteDrawRecoloured(-28, 10, MemoryAddress(loaded_blocks[31]), 89, colours);
    colours = PLAIN;
    if (pause_choice == AGAIN) {
        colours = CHOSEN;
    }
    SpriteDrawRecoloured(-28, 20, MemoryAddress(loaded_blocks[31]), 90, colours);
}

/*
 * @routine 80074960 RaceRun
 * WHAT IT DOES: Runs the race and its pause.
 * HOW: Any player still riding can pause it, and any can then choose. The frame
 *   that pauses it does not look at the choice. At the goal it waits 60 frames
 *   in RaceFindBest.
 * Entry: nothing. Exit: nothing.
 */
void RaceRun(void) {
    s32 opened;
    s32 i;

    opened = 0;
    for (i = 0; i < player_count; i++) {
        if (riders[i].is_ghost == 0 && race_paused == 0 && (buttons_pressed[i] & START)) {
            pause_choice = GO_ON;
            race_paused = 1;
            opened = 1;
            SoundPlay(1, 50);
            RumbleFind(0);
            RumbleFind(1);
            RumbleFind(2);
            RumbleFind(3);
        }
    }
    if (race_paused != 0 && opened == 0) {
        for (i = 0; i < player_count; i++) {
            if (riders[i].is_ghost == 0) {
                if ((buttons_pressed[i] & UP) && pause_choice != GO_ON) {
                    pause_choice--;
                    SoundPlay(1, 50);
                }
                if ((buttons_pressed[i] & DOWN) && pause_choice != AGAIN) {
                    pause_choice++;
                    SoundPlay(1, 50);
                }
                if (buttons_pressed[i] & START) {
                    if (pause_choice == GO_ON) {
                        race_paused = 0;
                        SoundPlay(1, 50);
                    }
                    if (pause_choice == LEAVE) {
                        rumble_on = 0;
                        race_paused = 0;
                        drawing_off = 1;
                        SoundPlay(1, 50);
                        TaskSetStep(RaceEnd, 0);
                        return;
                    }
                    if (pause_choice == AGAIN) {
                        rumble_on = 0;
                        race_paused = 0;
                        drawing_off = 1;
                        SoundPlay(1, 50);
                        TaskSetStep(RaceEnd, 0);
                        return;
                    }
                }
            }
        }
        DrawQueueAdd(&front_draw_list, RacePauseDraw, 0);
    }
    if (menu_mode == 2) {
        ReplayMomentsKeep();
    }
    RaceFrame();
    if (RaceIsOver() != 0) {
        current_task->frames = 60;
        rumble_on = 0;
        TaskSetStep(RaceFindBest, 0);
    }
}

/*
 * @routine 80074C5C RaceFindBest
 * WHAT IT DOES: Runs on for a second after the goal, then finds the best
 *   player.
 * HOW: His view is to grow over the others: step becomes 0 to 8, which of the
 *   ways WinnerViewGrow has for it. With two the loser's camera is turned off at
 *   once. One player goes right on to ResultJudge.
 * Entry: nothing. Exit: nothing.
 */
void RaceFindBest(void) {
    pause_choice = GO_ON;
    RaceFrame();
    current_task->frames--;
    if (current_task->frames == 0) {
        scene_signal |= 8;
        switch (player_count) {
        case 3:
            current_task->step = 0;
            if (riders[1].place < riders[current_task->step].place) {
                current_task->step = 1;
            }
            if (riders[2].place < riders[current_task->step].place) {
                current_task->step = 2;
            }
            current_task->step += 2;
            TaskSetStep(WinnerViewGrow, 0);
            break;
        case 4:
            current_task->step = 0;
            if (riders[1].place < riders[current_task->step].place) {
                current_task->step = 1;
            }
            if (riders[2].place < riders[current_task->step].place) {
                current_task->step = 2;
            }
            if (riders[3].place < riders[current_task->step].place) {
                current_task->step = 3;
            }
            current_task->step += 5;
            TaskSetStep(WinnerViewGrow, 0);
            break;
        case 2:
            if (riders[0].place < riders[1].place) {
                current_task->step = 0;
                cameras[1].shown = 0;
            } else {
                current_task->step = 1;
                cameras[0].shown = 0;
            }
            current_task->frames = 0;
            TaskSetStep(WinnerViewGrow, 0);
            break;
        case 1:
            current_task->frames = 0;
            TaskSetStep(ResultJudge, 0);
            break;
        }
    }
}
