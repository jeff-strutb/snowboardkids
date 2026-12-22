/* What several players go through: how many they are, the saved game, the kind of
 * game, the course, the riders, and one race after the other. */
#include "sbk2.h"

#define WENT_BACK 0xFF
#define LEFT_SLOTS 0xFE /* what the saved games tell when the player goes back */

typedef struct VersusFlow {
    /* 0x0 */ u16 unk0;
    /* 0x2 */ u8 unk2;
} VersusFlow; /* 0x4 */

void SongPlay();
void SongFadeOut();
void SceneStart(void (*update)(void), u8 priority);
void SceneStartChild(void (*update)(void), u8 priority);
void SceneEnd();
void SceneSetStep();
void SceneRunStep();
void ViewFade();
void FrontFlowFromTitle(void);
void RiderChoiceLoad(void);
void SaveSlotsInit(void); /* the saved games */
void CourseSelectOpenList(void); /* the choice of a course */
void PlayerCountInit(void); /* how many players */
void RiderSelectInit(void); /* the choice of the riders */
void RumbleCheckStart(void);
void RaceSceneInit(void); /* the race */
void VersusFlowPlayers(void);
void VersusFlowPlayersDone(void);
void VersusFlowSaveSlots(void);
void VersusFlowSaveSlotsDone(void);
void VersusFlowGameKind(void);
void VersusFlowGameKindDone(void);
void VersusFlowCourse(void);
void VersusFlowCourseDone(void);
void VersusFlowRiders(void);
void VersusFlowRidersDone(void);
void VersusFlowInterlude(void);
void VersusFlowInterludeDone(void);
void VersusFlowRace(void);
void VersusFlowRaceDone(void);
void VersusFlowLeave(void);

/*
 * @routine 80021D20 VersusFlowInit
 * WHAT IT DOES: Starts the game for several players.
 * HOW: Clears its few bytes of memory and goes on in the same frame.
 * Entry: nothing. Exit: nothing.
 */
void VersusFlowInit(void) {
    VersusFlow *flow;

    flow = SceneGetMemory(sizeof(VersusFlow));
    flow->unk0 = 0;
    flow->unk2 = 0;
    SceneRunStep(VersusFlowPlayers);
}

/*
 * @routine 80021D50 VersusFlowPlayers
 * WHAT IT DOES: Asks how many players there are.
 * HOW: Starts that scene and waits for it.
 * Entry: nothing. Exit: nothing.
 */
void VersusFlowPlayers(void) {
    SongPlay(2);
    SceneStartChild(PlayerCountInit, 100);
    SceneSetStep(VersusFlowPlayersDone);
}

/*
 * @routine 80021D88 VersusFlowPlayersDone
 * WHAT IT DOES: Goes on or back once the number of players is known.
 * HOW: By what the scene told.
 * Entry: nothing. Exit: nothing.
 */
void VersusFlowPlayersDone(void) {
    s32 result;

    SceneMemory();
    result = SceneTakeResult();
    if (result == 1) {
        SceneSetStep(VersusFlowSaveSlots);
    } else if (result == WENT_BACK) {
        SceneEnd(VersusFlowLeave);
    }
}

/*
 * @routine 80021DE8 VersusFlowSaveSlots
 * WHAT IT DOES: Lets the players choose a saved game.
 * HOW: Starts that scene and waits for it.
 * Entry: nothing. Exit: nothing.
 */
void VersusFlowSaveSlots(void) {
    SceneStartChild(SaveSlotsInit, 100);
    SceneSetStep(VersusFlowSaveSlotsDone);
}

/*
 * @routine 80021E18 VersusFlowSaveSlotsDone
 * WHAT IT DOES: Goes on or back after the saved games.
 * HOW: By what the scene told.
 * Entry: nothing. Exit: nothing.
 */
void VersusFlowSaveSlotsDone(void) {
    s32 result;

    result = SceneTakeResult();
    if (result != 0) {
        if (result == LEFT_SLOTS) {
            SceneEnd(VersusFlowLeave);
        } else {
            SceneSetStep(VersusFlowInterlude);
        }
    }
}

/*
 * @routine 80021E6C VersusFlowGameKind
 * WHAT IT DOES: Lets the players choose the kind of game.
 * HOW: Starts that scene and waits for it.
 * Entry: nothing. Exit: nothing.
 */
void VersusFlowGameKind(void) {
    SceneStartChild(RiderChoiceLoad, 100);
    SceneSetStep(VersusFlowGameKindDone);
}

/*
 * @routine 80021E9C VersusFlowGameKindDone
 * WHAT IT DOES: Goes on to the course, or ends the game for several players.
 * HOW: By what the scene told; at the end the music fades.
 * Entry: nothing. Exit: nothing.
 */
void VersusFlowGameKindDone(void) {
    s32 result;

    result = SceneTakeResult();
    if (result == WENT_BACK) {
        SongFadeOut(20);
        SceneEnd(VersusFlowLeave);
    } else if (result == 1) {
        SceneSetStep(VersusFlowCourse);
    }
}

/*
 * @routine 80021EFC VersusFlowCourse
 * WHAT IT DOES: Lets the players choose a course.
 * HOW: Starts that scene and waits for it.
 * Entry: nothing. Exit: nothing.
 */
void VersusFlowCourse(void) {
    SceneStartChild(CourseSelectOpenList, 100);
    SceneSetStep(VersusFlowCourseDone);
}

/*
 * @routine 80021F2C VersusFlowCourseDone
 * WHAT IT DOES: Goes on or back after the choice of a course.
 * HOW: By what the scene told.
 * Entry: nothing. Exit: nothing.
 */
void VersusFlowCourseDone(void) {
    s32 result;

    result = SceneTakeResult();
    if (result == WENT_BACK) {
        SceneSetStep(VersusFlowGameKind);
    } else if (result == 1) {
        SceneSetStep(VersusFlowRiders);
    }
}

/*
 * @routine 80021F80 VersusFlowRiders
 * WHAT IT DOES: Lets the players choose their riders and boards.
 * HOW: Starts that scene and waits for it.
 * Entry: nothing. Exit: nothing.
 */
void VersusFlowRiders(void) {
    SongPlay(2);
    SceneStartChild(RiderSelectInit, 100);
    SceneSetStep(VersusFlowRidersDone);
}

/*
 * @routine 80021FB8 VersusFlowRidersDone
 * WHAT IT DOES: Goes on to the race or back to the course.
 * HOW: By what the scene told; before a race the music fades.
 * Entry: nothing. Exit: nothing.
 */
void VersusFlowRidersDone(void) {
    s32 result;

    result = SceneTakeResult();
    if (result != 0) {
        if (result == 1) {
            SongFadeOut(16);
            SceneSetStep(VersusFlowRace);
        } else if (result == WENT_BACK) {
            SceneSetStep(VersusFlowCourse);
        }
    }
}

/*
 * @routine 80022018 VersusFlowInterlude
 * WHAT IT DOES: Shows the scene between the saved games and the kind of game.
 * HOW: Starts it and waits for it.
 * Entry: nothing. Exit: nothing.
 */
void VersusFlowInterlude(void) {
    SceneStartChild(RumbleCheckStart, 150);
    SceneSetStep(VersusFlowInterludeDone);
}

/*
 * @routine 80022048 VersusFlowInterludeDone
 * WHAT IT DOES: Goes on to the kind of game once that scene has ended.
 * HOW: Any result will do.
 * Entry: nothing. Exit: nothing.
 */
void VersusFlowInterludeDone(void) {
    if (SceneTakeResult() != 0) {
        SceneSetStep(VersusFlowGameKind);
    }
}

/*
 * @routine 8002207C VersusFlowRace
 * WHAT IT DOES: Runs a race.
 * HOW: Starts its scene and waits for it.
 * Entry: nothing. Exit: nothing.
 */
void VersusFlowRace(void) {
    SceneStartChild(RaceSceneInit, 100);
    SceneSetStep(VersusFlowRaceDone);
}

/*
 * @routine 800220AC VersusFlowRaceDone
 * WHAT IT DOES: Races again, or goes back to the kind of game.
 * HOW: A result of 1 asks for the same race once more.
 * Entry: nothing. Exit: nothing.
 */
void VersusFlowRaceDone(void) {
    s32 result;

    result = SceneTakeResult();
    if (result != 0) {
        ViewFade(NULL, 0, 0);
        if (result == 1) {
            SceneSetStep(VersusFlowRace);
        } else {
            SceneSetStep(VersusFlowGameKind);
        }
    }
}

/*
 * @routine 80022108 VersusFlowLeave
 * WHAT IT DOES: Leaves the game for several players.
 * HOW: Starts the title again as a scene of its own.
 * Entry: nothing. Exit: nothing.
 */
void VersusFlowLeave(void) {
    SceneStart(FrontFlowFromTitle, 200);
}
