/* The front of the game: what follows what from switching on to a chosen game.
 * The logos, a demo, then the title, which leads to a demo, to the training
 * course, to the options, or out to the menus. Each scene here starts another
 * one below itself and waits for its result. */
#include "sbk2.h"

/* what kind of race the session asks for */
enum { KIND_PLAY = 0, KIND_DEMO = 2, KIND_FIRST_DEMO = 3, KIND_NONE = 0xFF };

/* what the title found */
enum { TITLE_TRAINING = 2, TITLE_OPTIONS = 3, TITLE_DEMO = 4 };

enum { COURSE_TRAINING = 15, AGAIN = 1, DEMOS = 3 };
enum { DEMO_RACES_DUE = 0xF0 };  /* set in the demo's number: the next one is of the first kind */
enum { PLAYERS = 4, LAPS = 3 };

/* what the menus chose; every scene reads it */
typedef struct Session {
    /* 0x00 */ s32 unk0;
    /* 0x04 */ u8 kind;
    /* 0x05 */ u8 demo;
    /* 0x06 */ u8 unk6;
    /* 0x07 */ u8 course;
    /* 0x08 */ u8 players;
    /* 0x09 */ u8 riders[PLAYERS];
    /* 0x0D */ u8 boards[PLAYERS];
    /* 0x11 */ u8 board_designs[PLAYERS];
    /* 0x15 */ u8 colors[PLAYERS];
    /* 0x19 */ u8 laps;
    /* 0x1A */ u8 wins[PLAYERS];
    /* 0x1E */ u8 slot;
    /* 0x1F */ u8 no_coins;
    /* 0x20 */ u8 no_shops;
    /* 0x21 */ u8 laps_chosen;
    /* 0x22 */ u8 chosen_laps;
    /* 0x23 */ u8 scene;
    /* 0x24 */ u8 boss;
    /* 0x25 */ u8 after_ending;
} Session; /* 0x28 */

/* what is saved of the game; its parts belong to others */
typedef struct SavedGame { u8 unk0[0x5C]; } SavedGame;

/* the memory of a scene here, which only clears it */
typedef struct FlowWork {
    /* 0x0 */ s16 unk0;
    /* 0x2 */ u8 unk2;
} FlowWork; /* 0x4 */

extern Session *session;
extern SavedGame *saved_game;
extern u8 story_quit;

void *BlockGet(s32 owner, s32 size, s32 *found);
void (*CutsceneAnswerNo(void))(void);
void LogoSceneStart(void);
void StoryFlowStart(void);
void TitleMenuStart(void);
void VersusFlowInit(void);
void OptionsInit(void);
void RaceSceneInit(void);
void SceneStart(void (*update)(void), u8 priority);
void SceneStartChild(void (*update)(void), u8 priority);
void SceneEnd(void (*on_end)(void));
void SceneSetStep(void (*update)(void));
void SceneRunStep(void (*update)(void));
void ViewFade(void *view, u8 level, u8 frames);

void FrontFlowFromLogos(void);
void FrontFlowLogos(void);
void FrontFlowWaitLogos(void);
void FrontFlowFirstDemo(void);
void FrontFlowWaitFirstDemo(void);
void FrontFlowTitle(void);
void FrontFlowWaitTitle(void);
void FrontFlowDemo(void);
void FrontFlowWaitDemo(void);
void FrontFlowTraining(void);
void FrontFlowWaitTraining(void);
void FrontFlowOptions(void);
void FrontFlowWaitOptions(void);
void FrontFlowLeave(void);
void SessionReset(void);
void SessionClear(void);

/*
 * @routine 80014480 FrontFlowStart
 * WHAT IT DOES: Starts the front of the game for the first time.
 * HOW: Takes the memory of the session and of the saved game, which every scene uses, and clears the session.
 * Entry: nothing. Exit: nothing.
 */
void FrontFlowStart(void) {
    s32 found;

    session = BlockGet(0, sizeof(Session), &found);
    saved_game = BlockGet(0, sizeof(SavedGame), &found);
    story_quit = 0;
    SessionReset();
    SceneRunStep(FrontFlowFromLogos);
}

/*
 * @routine 800144DC FrontFlowFromLogos
 * WHAT IT DOES: The front of the game with the logos.
 * HOW: Clears the screen's fade and what was chosen, then goes on.
 * Entry: nothing. Exit: nothing.
 */
void FrontFlowFromLogos(void) {
    FlowWork *work;

    work = SceneGetMemory(sizeof(FlowWork));
    ViewFade(NULL, 0, 0);
    work->unk0 = 0;
    work->unk2 = 0;
    SessionClear();
    SceneRunStep(FrontFlowLogos);
}

/*
 * @routine 8001452C FrontFlowFromTitle
 * WHAT IT DOES: The front of the game from the title on, after a game is over.
 * HOW: Clears the screen's fade and what was chosen, then goes on.
 * Entry: nothing. Exit: nothing.
 */
void FrontFlowFromTitle(void) {
    FlowWork *work;

    work = SceneGetMemory(sizeof(FlowWork));
    ViewFade(NULL, 0, 0);
    work->unk0 = 0;
    work->unk2 = 0;
    SessionClear();
    SceneRunStep(FrontFlowTitle);
}

/*
 * @routine 8001457C FrontFlowLogos
 * WHAT IT DOES: Shows the logos.
 * HOW: Starts their scene and waits for it with FrontFlowWaitLogos.
 * Entry: nothing. Exit: nothing.
 */
void FrontFlowLogos(void) {
    SceneStartChild(LogoSceneStart, 100);
    SceneSetStep(FrontFlowWaitLogos);
}

/*
 * @routine 800145AC FrontFlowWaitLogos
 * WHAT IT DOES: Waits for the logos to end.
 * HOW: Then the first demo.
 * Entry: nothing. Exit: nothing.
 */
void FrontFlowWaitLogos(void) {
    if (SceneTakeResult() != 0) {
        SceneSetStep(FrontFlowFirstDemo);
    }
}

/*
 * @routine 800145E0 FrontFlowFirstDemo
 * WHAT IT DOES: Starts the first kind of demo.
 * HOW: A race of kind 3.
 * Entry: nothing. Exit: nothing.
 */
void FrontFlowFirstDemo(void) {
    session->kind = KIND_FIRST_DEMO;
    SceneStartChild(RaceSceneInit, 150);
    SceneSetStep(FrontFlowWaitFirstDemo);
}

/*
 * @routine 80014620 FrontFlowWaitFirstDemo
 * WHAT IT DOES: Waits for that demo to end.
 * HOW: Then the title.
 * Entry: nothing. Exit: nothing.
 */
void FrontFlowWaitFirstDemo(void) {
    if (SceneTakeResult() != 0) {
        session->kind = KIND_PLAY;
        SceneSetStep(FrontFlowTitle);
    }
}

/*
 * @routine 80014660 FrontFlowTitle
 * WHAT IT DOES: Shows the title.
 * HOW: Starts its scene and waits for it with FrontFlowWaitTitle.
 * Entry: nothing. Exit: nothing.
 */
void FrontFlowTitle(void) {
    SceneStartChild(TitleMenuStart, 100);
    SceneSetStep(FrontFlowWaitTitle);
}

/*
 * @routine 80014690 FrontFlowWaitTitle
 * WHAT IT DOES: Goes on by what the title found.
 * HOW: Demos of the two kinds take turns: the high bits of the demo's number ask for one of the first kind. Any result it does not
 *   know leaves the front of the game.
 * Entry: nothing. Exit: nothing.
 */
void FrontFlowWaitTitle(void) {
    s16 result;

    result = SceneTakeResult();
    if (result != 0) {
        if (result == TITLE_DEMO) {
            if (session->demo >= DEMOS) {
                session->demo &= 0xF;
                SceneSetStep(FrontFlowFirstDemo);
            } else {
                SceneSetStep(FrontFlowDemo);
            }
        } else if (result == TITLE_TRAINING) {
            SceneSetStep(FrontFlowTraining);
        } else if (result == TITLE_OPTIONS) {
            SceneSetStep(FrontFlowOptions);
        } else {
            SceneEnd(FrontFlowLeave);
        }
    }
}

/*
 * @routine 8001474C FrontFlowDemo
 * WHAT IT DOES: Starts a demo race.
 * HOW: A race of kind 2.
 * Entry: nothing. Exit: nothing.
 */
void FrontFlowDemo(void) {
    session->kind = KIND_DEMO;
    SceneStartChild(RaceSceneInit, 100);
    SceneSetStep(FrontFlowWaitDemo);
}

/*
 * @routine 8001478C FrontFlowWaitDemo
 * WHAT IT DOES: Waits for the demo race to end.
 * HOW: Counts to the next of the three, asks for the other kind next time, then the title.
 * Entry: nothing. Exit: nothing.
 */
void FrontFlowWaitDemo(void) {
    if (SceneTakeResult() != 0) {
        session->demo = (session->demo + 1) % DEMOS;
        session->demo |= DEMO_RACES_DUE;
        SceneSetStep(FrontFlowTitle);
    }
}

/*
 * @routine 80014808 FrontFlowTraining
 * WHAT IT DOES: Starts the training course.
 * HOW: A race on course 15.
 * Entry: nothing. Exit: nothing.
 */
void FrontFlowTraining(void) {
    session->kind = KIND_PLAY;
    session->course = COURSE_TRAINING;
    SceneStartChild(RaceSceneInit, 100);
    SceneSetStep(FrontFlowWaitTraining);
}

/*
 * @routine 80014854 FrontFlowWaitTraining
 * WHAT IT DOES: Waits for the training to end.
 * HOW: Result 1 starts it again, any other goes to the title.
 * Entry: nothing. Exit: nothing.
 */
void FrontFlowWaitTraining(void) {
    s16 result;

    result = SceneTakeResult();
    if (result != 0) {
        SceneSetStep(result == AGAIN ? FrontFlowTraining : FrontFlowTitle);
    }
}

/*
 * @routine 8001489C FrontFlowOptions
 * WHAT IT DOES: Shows the options.
 * HOW: Starts their scene and waits for it with FrontFlowWaitOptions.
 * Entry: nothing. Exit: nothing.
 */
void FrontFlowOptions(void) {
    SceneStartChild(OptionsInit, 100);
    SceneSetStep(FrontFlowWaitOptions);
}

/*
 * @routine 800148CC FrontFlowWaitOptions
 * WHAT IT DOES: Waits for the options to end.
 * HOW: Then the title.
 * Entry: nothing. Exit: nothing.
 */
void FrontFlowWaitOptions(void) {
    if (SceneTakeResult() != 0) {
        SceneSetStep(FrontFlowTitle);
    }
}

/*
 * @routine 80014900 FrontFlowLeave
 * WHAT IT DOES: Starts what comes after the front of the game.
 * HOW: By the kind: the menus, the scene that was set aside, or VersusFlowInit.
 * Entry: nothing. Exit: nothing.
 */
void FrontFlowLeave(void) {
    if (session->kind == KIND_NONE) {
        SceneStart(CutsceneAnswerNo(), 200);
    } else {
        SceneStart(session->kind == KIND_PLAY ? StoryFlowStart : VersusFlowInit, 200);
    }
}

/*
 * @routine 80014958 SessionReset
 * WHAT IT DOES: Sets what the session keeps from one game to the next.
 * HOW: Three laps, not chosen by the player.
 * Entry: nothing. Exit: nothing.
 */
void SessionReset(void) {
    session->no_coins = 0;
    session->no_shops = 0;
    session->laps_chosen = 0;
    session->chosen_laps = LAPS;
}

/*
 * @routine 80014990 SessionClear
 * WHAT IT DOES: Clears what the session holds of a game.
 * HOW: The laps are the chosen ones if the player chose them.
 * Entry: nothing. Exit: nothing.
 */
void SessionClear(void) {
    s32 i;

    session->kind = KIND_PLAY;
    session->course = 0;
    if (session->laps_chosen == 1) {
        session->laps = session->chosen_laps;
    } else {
        session->laps = LAPS;
    }
    session->players = 0;
    session->unk0 = 0;
    for (i = 0; i < PLAYERS; i++) {
        session->riders[i] = 0;
        session->boards[i] = 0;
        session->colors[i] = 0;
        session->board_designs[i] = 0;
        session->wins[i] = 0;
    }
    session->slot = 0;
    session->demo = 0;
    session->scene = 0;
    session->boss = 0;
    session->after_ending = 0;
}
