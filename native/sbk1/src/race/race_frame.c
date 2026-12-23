/* Where a race ends and what every frame of one does. */
#include "sbk.h"

#define LEAVE 1
#define AGAIN 2

extern u8 draw_wait_length;        /* the screen is split */
extern u8 rumble_on;
extern u8 menu_mode;        /* 0 battle, 1 skill, 2 time trial */
extern u8 player_count;        /* how many play */
extern u8 pause_choice;        /* what was chosen in the pause */
extern u8 replay_on;        /* this is the replay */
extern s32 scene_signal;       /* what is over so far, by bits: 2 the goal */
extern u8 frames_free;        /* 2 when the drawing has come to a stop */
extern u8 drawing_off;        /* asks for that */
extern u8 net_race;
extern u8 net_rider;
extern u8 race_paused;
extern u8 screen_fades_white;
extern GameTask task_list;

/*
 * WHAT IT DOES: The race's task while the race can be left: from the first look at the course to the goal.
 * HOW: By its step. A demo and a lesson have tasks and steps of their own.
 * Entry: nothing. Exit: the task, or NULL.
 */
static GameTask *RaceTaskFind(void) {
    GameTask *task;

    for (task = task_list.next; task != NULL; task = task->next) {
        if (task->step[0] == RaceFadeIn || task->step[0] == RaceOpenViews || task->step[0] == RaceWaitStart || task->step[0] == RaceRun) {
            return task;
        }
    }
    return NULL;
}

/*
 * WHAT IT DOES: What the pause menu can do with the race that is on.
 * HOW: Over the network nobody can begin it again. The host can leave it, for all; anyone else only the game.
 * Entry: nothing. Exit: PAUSE_MAY_ by bits, or 0.
 */
s32 RaceMayLeave(void) {
    if (RaceTaskFind() == NULL) {
        return 0;
    }
    if (net_race != 0) {
        return net_rider == 0 ? PAUSE_MAY_LEAVE : PAUSE_MAY_LEAVE_GAME;
    }
    return PAUSE_MAY_LEAVE | PAUSE_MAY_RESTART;
}

/*
 * WHAT IT DOES: Leaves the race, or begins it again, from the pause menu.
 * HOW: As the last two lines of the cartridge's own pause do it (RaceRun). A network race the host ends
 *   for all, who are in the lobby again; anyone else leaves the network game, and the others ride on.
 *   Not to be called by a task.
 * Entry: 1 for the same race again. Exit: nothing.
 */
void RaceLeave(s32 again) {
    GameTask *task = RaceTaskFind();

    if (task == NULL) {
        return;
    }
    if (net_race != 0) {
        if (net_rider == 0) {
            NetRaceQuit();
        } else {
            MachineNetLeave();
        }
        return;
    }
    pause_choice = again ? AGAIN : LEAVE;
    rumble_on = 0;
    race_paused = 0;
    screen_fades_white = 0;
    drawing_off = 1;
    task->step[0] = RaceEnd;
}

/*
 * @routine 80077B34 RaceEnd
 * WHAT IT DOES: Ends a race once the last picture is drawn, and goes on: the
 *   same race again, or the screen that follows.
 * HOW: Asks for the drawing to stop and does nothing until it has. Then it
 *   frees the race's memory, silences the sounds and stops the motors. A race
 *   that ran at its tape's 30 ticks a second gives way to 60 again.
 * Entry: nothing. Exit: nothing.
 */
void RaceEnd(void) {
    drawing_off = 1;
    TickSet(60);
    if (frames_free == 2) {
        rumble_on = 0;
        replay_on = 0;
        DataSlotsFreeScene();
        drawing_off = 0;
        draw_wait_length = 0;
        SoundsSilence();
        RumbleFind(0);
        RumbleFind(1);
        RumbleFind(2);
        RumbleFind(3);
        scene_signal = 0;
        if (net_race != 0) {
            NetRaceEnd();
        } else if (pause_choice == AGAIN) {
            TaskSetStep(RaceInit, 0);
        } else if (player_count == 1) {
            if (menu_mode == 1) {
                TaskSetStep(MenuFlowSkill, 0);
            } else {
                TaskSetStep(MenuFlowAfterOwnRace, 0);
            }
        } else {
            TaskSetStep(MenuFlowAfterGroupRace, 0);
        }
        SongStop(0);
    }
}

/*
 * @routine 80077C4C RaceFrame
 * WHAT IT DOES: Runs one tick of a race.
 * HOW: The objects of priority 99 and up go before the riders, the rest after;
 *   then the cameras, and last PanelStep.
 * Entry: nothing. Exit: nothing.
 */
void RaceFrame(void) {
    RidersStep();
    ObjectsRunFirstHalf(99);
    RidersFinishFrame();
    ObjectsRunSecondHalf();
    CameraRunAll();
    PanelStep();
}

/*
 * @routine 80077C94 RaceFrameOutside
 * WHAT IT DOES: Runs one tick around a race, before its start or after its
 *   goal.
 * HOW: As RaceFrame without PanelStep.
 * Entry: nothing. Exit: nothing.
 */
void RaceFrameOutside(void) {
    RidersStep();
    ObjectsRunFirstHalf(99);
    RidersFinishFrame();
    ObjectsRunSecondHalf();
    CameraRunAll();
}

/*
 * @routine 80077CD4 ReplayFrame
 * WHAT IT DOES: Runs one tick of the replay.
 * HOW: The same again.
 * Entry: nothing. Exit: nothing.
 */
void ReplayFrame(void) {
    RidersStep();
    ObjectsRunFirstHalf(99);
    RidersFinishFrame();
    ObjectsRunSecondHalf();
    CameraRunAll();
}

/*
 * @routine 80077D14 RaceIsOver
 * WHAT IT DOES: Whether the race is over for the players.
 * HOW: All of them must have the goal's bit, but for who has left a network race; in a skill game only the first one
 *   is looked at.
 * Entry: nothing. Exit: 1 and bit 1 of scene_signal set, or 0.
 */
s32 RaceIsOver(void) {
    s32 i;

    if (menu_mode == 1) {
        if ((riders[0].flags & 0x40) == 0) {
            return 0;
        }
    } else {
        for (i = 0; i < player_count; i++) {
            if ((riders[i].flags & 0x40) == 0 && !PlayerIsGone(i)) {
                return 0;
            }
        }
    }
    scene_signal |= 2;
    return 1;
}
