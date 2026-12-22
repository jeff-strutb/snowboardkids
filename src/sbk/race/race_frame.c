/* Where a race ends and what every frame of one does. */
#include "sbk.h"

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

void RumbleFind(u16 controller);
void MemoryNothing(void);
void DataSlotsFreeScene(void);
void CameraRunAll(void);
void ObjectsRunFirstHalf(s32 last);
void ObjectsRunSecondHalf(void);
void SongStop(s32 speed);
void SoundsSilence(void);
void MenuFlowSkill(void);
void MenuFlowAfterGroupRace(void);
void MenuFlowAfterOwnRace(void);
void RaceInit(void);
void PanelStep(void);
void RidersStep(void);
void RidersFinishFrame(void);
void TaskSetStep(void (*scene)(void), s32 which);

/*
 * @routine 80077B34 RaceEnd
 * WHAT IT DOES: Ends a race once the last picture is drawn, and goes on: the
 *   same race again, or the screen that follows.
 * HOW: Asks for the drawing to stop and does nothing until it has. Then it
 *   frees the race's memory, silences the sounds and stops the motors.
 * Entry: nothing. Exit: nothing.
 */
void RaceEnd(void) {
    drawing_off = 1;
    if (frames_free == 2) {
        rumble_on = 0;
        replay_on = 0;
        MemoryNothing();
        DataSlotsFreeScene();
        drawing_off = 0;
        draw_wait_length = 0;
        SoundsSilence();
        RumbleFind(0);
        RumbleFind(1);
        RumbleFind(2);
        RumbleFind(3);
        scene_signal = 0;
        if (pause_choice == AGAIN) {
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
 * WHAT IT DOES: Runs one frame of a race.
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
 * WHAT IT DOES: Runs one frame around a race, before its start or after its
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
 * WHAT IT DOES: Runs one frame of the replay.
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
 * HOW: All of them must have the goal's bit; in a skill game only the first one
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
            if ((riders[i].flags & 0x40) == 0) {
                return 0;
            }
        }
    }
    scene_signal |= 2;
    return 1;
}
