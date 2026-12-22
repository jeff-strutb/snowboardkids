/* The front of the game: what follows what from switching on to a chosen game.
 * The logos, a demo, then the title, which leads to a demo, to the training
 * course, to the options, or out to the menus. Each scene here starts another
 * one below itself and waits for its result. */
#include "sbk2.h"

/* what the title found */
enum { TITLE_TRAINING = 2, TITLE_OPTIONS = 3, TITLE_DEMO = 4 };

enum { COURSE_TRAINING = 15, AGAIN = 1, DEMOS = 3 };
enum { DEMO_RACES_DUE = 0xF0 };  /* set in the demo's number: the next one is of the first kind */
enum { PLAYERS = 4, LAPS = 3 };

/* the memory of a scene here, which only clears it */
typedef struct FlowWork {
    /* 0x0 */ s16 unk0;
    /* 0x2 */ u8 unk2;
} FlowWork; /* 0x4 */

extern u8 story_quit;
extern Scene scene_list;

static struct {
    u8 title;               /* 1: the front begins with the title, */
    u8 no_coins;            /* and with these options */
    u8 no_shops;
    u8 choose_laps;
    u8 chosen_laps;
} front_again;

/*
 * WHAT IT DOES: Has the next FrontFlowStart begin with the title and keep the options.
 * Entry: nothing. Exit: the session is no more.
 */
void FrontFlowAgain(void) {
    front_again.title = TRUE;
    front_again.no_coins = session->no_coins;
    front_again.no_shops = session->no_shops;
    front_again.choose_laps = session->choose_laps;
    front_again.chosen_laps = session->chosen_laps;
    session = NULL;
}

/*
 * WHAT IT DOES: Tells whether the title is on the screen.
 */
s32 FrontTitleShown(void) {
    Scene *scene;

    for (scene = scene_list.next; scene != NULL; scene = scene->next) {
        if (scene->update == FrontFlowTitle || scene->update == FrontFlowWaitTitle) {
            return TRUE;
        }
    }
    return FALSE;
}

/*
 * @routine 80014480 FrontFlowStart
 * WHAT IT DOES: Starts the front of the game for the first time, or again when the player quit to the title.
 * HOW: Takes the memory of the session and of the saved game, which every scene uses, and clears the session.
 * Entry: nothing. Exit: nothing.
 */
void FrontFlowStart(void) {
    session = BlockGet(sizeof(GameInfo));
    saved_game = BlockGet(sizeof(SaveData));
    story_quit = 0;
    SessionReset();
    if (front_again.title) {
        front_again.title = FALSE;
        session->no_coins = front_again.no_coins;
        session->no_shops = front_again.no_shops;
        session->choose_laps = front_again.choose_laps;
        session->chosen_laps = front_again.chosen_laps;
        SceneRunStep(FrontFlowFromTitle);
        return;
    }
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
 * HOW: A race of its own mode.
 * Entry: nothing. Exit: nothing.
 */
void FrontFlowFirstDemo(void) {
    session->mode = PLAY_FIRST_DEMO;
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
        session->mode = PLAY_STORY;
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
 * HOW: A race of the demos' mode.
 * Entry: nothing. Exit: nothing.
 */
void FrontFlowDemo(void) {
    session->mode = PLAY_DEMO;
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
    session->mode = PLAY_STORY;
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
 * HOW: By what was chosen: the story, the battle or the game over the network, which is the port's own. (The original had a third way, for the title's hidden line; what it
 *   led to is gone from the program.)
 * Entry: nothing. Exit: nothing.
 */
void FrontFlowLeave(void) {
    if (session->mode == PLAY_NET) {
        SceneStart(NetFlowInit, 200);
    } else {
        SceneStart(session->mode == PLAY_STORY ? StoryFlowStart : VersusFlowInit, 200);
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
    session->choose_laps = 0;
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

    session->mode = PLAY_STORY;
    session->course = 0;
    if (session->choose_laps == 1) {
        session->laps = session->chosen_laps;
    } else {
        session->laps = LAPS;
    }
    session->players = 0;
    session->money = 0;
    for (i = 0; i < PLAYERS; i++) {
        session->riders[i] = 0;
        session->boards[i] = 0;
        session->colors[i] = 0;
        session->board_levels[i] = 0;
        session->wins[i] = 0;
    }
    session->slot = 0;
    session->demo = 0;
    session->scene = 0;
    session->again = 0;
    session->story_over = 0;
}
