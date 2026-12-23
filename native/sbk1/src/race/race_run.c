/* The race itself, frame by frame: the start's light, the pause and its three
 * choices, and the end, with who won when the screen is split. The pause here is the
 * cartridge's, for scripts of its own inputs; a player gets the pause menu instead
 * (platform/os/controls.c). */
#include "sbk.h"

#define START 0x1000
#define UP 0x10800   /* the cross or the stick */
#define DOWN 0x20400

#define GO_ON 0
#define LEAVE 1
#define AGAIN 2

#define PLAIN 26  /* the colours of the pause's lines */
#define CHOSEN 27

extern u8 screen_fades_white;
extern s16 screen_dark;      /* how dark the screen is, 0 to 0xFF */
extern u8 rumble_on;
extern u8 menu_mode;        /* 0 battle, 1 skill, 2 time trial */
extern u8 player_count;        /* how many play */
extern u8 race_paused;        /* the race is paused */
extern u8 pause_choice;        /* what is chosen in the pause */
extern s32 scene_signal;       /* what is over so far, by bits: 1 start, 2 goal, 8 */
extern RaceTask *current_task;     /* the task being run */
extern u8 drawing_off;
extern u8 net_race;
extern s32 buttons_pressed[];     /* the buttons just pressed, by controller */

static u8 start_waits;            /* START came in the second half of a console's frame */

/*
 * @routine 800747E8 RaceWaitStart
 * WHAT IT DOES: Runs the race up to the start signal.
 * HOW: Lightens the screen; when bit 0 of scene_signal is cleared it starts the
 *   course's song and goes on to RaceRun.
 * Entry: nothing. Exit: nothing.
 */
void RaceWaitStart(void) {
    if (screen_dark != 0) {
        screen_dark -= TickStep(16);
    }
    if (screen_dark < 0) {
        screen_dark = 0;
    }
    RaceFrame();
    if ((scene_signal & 1) == 0) {
        screen_fades_white = 0;
        start_waits = 0;
        SongPlayForCourse();
        TaskSetStep(RaceRun, 0);
    }
}

/*
 * @routine 80074864 RacePauseDraw
 * WHAT IT DOES: Draws the pause's window: a heading and three lines.
 * HOW: The chosen line has other colours. The lines are farther apart where they are tapped.
 * Entry: its word, unused. Exit: nothing.
 */
void RacePauseDraw(void *unused) {
    s32 colours;
    s32 pitch = MachineTouched() ? 14 : 10; /* (room for a finger) */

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
    SpriteDrawRecoloured(-28, pitch, MemoryAddress(loaded_blocks[31]), 89, colours);
    colours = PLAIN;
    if (pause_choice == AGAIN) {
        colours = CHOSEN;
    }
    SpriteDrawRecoloured(-28, 2 * pitch, MemoryAddress(loaded_blocks[31]), 90, colours);
    pause_choice = TapRows(3, pause_choice, -40, 4 - pitch / 2, pitch, 80, START);
}

/*
 * @routine 80074960 RaceRun
 * WHAT IT DOES: Runs the race and its pause.
 * HOW: Any player still riding can pause it, and any can then choose; a network race
 *   cannot be paused (net_race.c). Where there is the pause menu START opens that one, on the
 *   controls of the player who pressed it, and the game stands still from the next tick on.
 *   Else the tick
 *   that pauses it does not look at the choice. A pause begins and ends only
 *   with one of the console's frames (a START in the second half of one waits
 *   for the next tick), so that a recorded run's inputs are always read in the
 *   half they were written in. At the goal it waits two seconds in RaceFindBest.
 * Entry: nothing. Exit: nothing.
 */
void RaceRun(void) {
    s32 opened;
    s32 i;

    opened = 0;
    for (i = 0; i < player_count; i++) {
        if (riders[i].is_ghost == 0 && race_paused == 0 && net_race == 0 && ((buttons_pressed[i] & START) || start_waits != 0)) {
            if (MachinePauseThere()) {
                MachinePauseOpen(i);
                break;
            }
            if (!TICK_WHOLE) {
                start_waits = 1;
                continue;
            }
            start_waits = 0;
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
    MachineScene(race_paused != 0 || NetWindowOpen() ? SCENE_PAUSED : SCENE_RACE);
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
                if ((buttons_pressed[i] & START) || start_waits != 0) {
                    if (!TICK_WHOLE) {
                        start_waits = 1;
                        continue;
                    }
                    start_waits = 0;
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
        DrawQueueAdd(&front_draw_list, RacePauseDraw, NULL);
    }
    if (menu_mode == 2) {
        ReplayMomentsKeep();
    }
    RaceFrame();
    if (RaceIsOver() != 0) {
        current_task->frames = TICKS(60);
        rumble_on = 0;
        TaskSetStep(RaceFindBest, 0);
    }
}

/*
 * @routine 80074C5C RaceFindBest
 * WHAT IT DOES: Runs on for two seconds after the goal, then finds the best
 *   player.
 * HOW: His view is to grow over the others: stage becomes 0 to 8, which of the
 *   ways WinnerViewGrow has for it. With two the loser's camera is turned off at
 *   once. One player goes right on to ResultJudge, as do those of a network race.
 * Entry: nothing. Exit: nothing.
 */
void RaceFindBest(void) {
    pause_choice = GO_ON;
    RaceFrame();
    current_task->frames--;
    if (current_task->frames == 0) {
        scene_signal |= 8;
        switch (net_race != 0 ? 1 : player_count) {
        case 3:
            current_task->stage = 0;
            if (riders[1].place < riders[current_task->stage].place) {
                current_task->stage = 1;
            }
            if (riders[2].place < riders[current_task->stage].place) {
                current_task->stage = 2;
            }
            current_task->stage += 2;
            TaskSetStep(WinnerViewGrow, 0);
            break;
        case 4:
            current_task->stage = 0;
            if (riders[1].place < riders[current_task->stage].place) {
                current_task->stage = 1;
            }
            if (riders[2].place < riders[current_task->stage].place) {
                current_task->stage = 2;
            }
            if (riders[3].place < riders[current_task->stage].place) {
                current_task->stage = 3;
            }
            current_task->stage += 5;
            TaskSetStep(WinnerViewGrow, 0);
            break;
        case 2:
            if (riders[0].place < riders[1].place) {
                current_task->stage = 0;
                cameras[1].shown = 0;
            } else {
                current_task->stage = 1;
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
