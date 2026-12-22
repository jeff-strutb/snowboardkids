/* The story from the title on: which scene comes after which. One scene makes
 * the others as its children and waits for what each tells it. */
#include "sbk2.h"

typedef struct StoryFlow {
    /* 0x00 */ s16 cleared_half;
    /* 0x02 */ u8 cleared_byte;
} StoryFlow; /* 0x04 */

/* what the scenes tell */
enum { TOLD_DONE = 1, TOLD_PRIZE = 0x44, TOLD_BACK = 0xFE, TOLD_LEAVE = 0xFF };

extern u8 story_flow_mark;
extern u8 town_entry;     /* how the town is entered: 0 not walking, 1 and 2 from its two ends, 3 in the open after a race */
extern u8 first_race_run; /* the last race was the first of the story */
extern u8 story_quit;

/*
 * @routine 80014A90 StoryFlowStart
 * WHAT IT DOES: Starts the story for one player.
 * HOW: Sets one player with the first rider and the town to be entered without walking in.
 * Entry: nothing. Exit: nothing.
 */
void StoryFlowStart(void) {
    StoryFlow *flow = SceneGetMemory(sizeof(StoryFlow));

    flow->cleared_byte = 0;
    flow->cleared_half = 0;
    story_flow_mark = 0;
    session->players = 1;
    session->riders[0] = 0;
    TownEntrySet(0);
    SceneRunStep(StoryFlowSavesOpen);
}

/*
 * @routine 80014AEC StoryFlowSavesOpen
 * WHAT IT DOES: Shows the first scene of the story, the choice of a saved game.
 * HOW: Makes it as a child and waits.
 * Entry: nothing. Exit: nothing.
 */
void StoryFlowSavesOpen(void) {
    SceneStartChild(SaveSlotsInit, 0x96);
    SceneSetStep(StoryFlowSavesDone);
}

/*
 * @routine 80014B1C StoryFlowSavesDone
 * WHAT IT DOES: Goes on when the saved game is chosen, or back to the title.
 * HOW: Waits for the child's result.
 * Entry: nothing. Exit: nothing.
 */
void StoryFlowSavesDone(void) {
    s16 told = SceneTakeResult();

    if (told != 0) {
        if (told == TOLD_BACK) {
            SceneEnd(StoryFlowTitleAgain);
        } else {
            SceneSetStep(StoryFlowOpeningOpen);
        }
    }
}

/*
 * @routine 80014B70 StoryFlowTownOpen
 * WHAT IT DOES: Goes to the town.
 * HOW: Makes its scene as a child and waits.
 * Entry: nothing. Exit: nothing.
 */
void StoryFlowTownOpen(void) {
    SceneStartChild(TownFlowStart, 0x96);
    SceneSetStep(StoryFlowTownDone);
}

/*
 * @routine 80014BA0 StoryFlowTownDone
 * WHAT IT DOES: Goes from the town to the choice of a course, or back to the title.
 * HOW: Waits for the child's result.
 * Entry: nothing. Exit: nothing.
 */
void StoryFlowTownDone(void) {
    s16 told;

    SceneMemory();
    told = SceneTakeResult();
    if (told != 0) {
        if (told == TOLD_PRIZE || told == TOLD_LEAVE) {
            SceneSetStep(StoryFlowCourseOpen);
        } else {
            SceneEnd(StoryFlowTitleAgain);
        }
    }
}

/*
 * @routine 80014C0C StoryFlowCourseOpen
 * WHAT IT DOES: Shows the choice of a course.
 * HOW: Makes its scene as a child and waits.
 * Entry: nothing. Exit: nothing.
 */
void StoryFlowCourseOpen(void) {
    SceneStartChild(SoloFlowCourse, 0x96);
    SceneSetStep(StoryFlowCourseDone);
}

/*
 * @routine 80014C3C StoryFlowCourseDone
 * WHAT IT DOES: Goes on to the course chosen, or back to the town.
 * HOW: Waits for the child's result.
 * Entry: nothing. Exit: nothing.
 */
void StoryFlowCourseDone(void) {
    s16 told = SceneTakeResult();

    if (told != 0) {
        if (told == TOLD_LEAVE) {
            SceneSetStep(StoryFlowTownOpen);
        } else if (told == TOLD_DONE) {
            SceneSetStep(StoryFlowBeforeRace);
        }
    }
}

/*
 * @routine 80014C94 StoryFlowOpeningOpen
 * WHAT IT DOES: Shows the scene between the choice of a saved game and the town.
 * HOW: Makes it as a child and waits.
 * Entry: nothing. Exit: nothing.
 */
void StoryFlowOpeningOpen(void) {
    SceneStartChild(RumbleCheckStart, 0x96);
    SceneSetStep(StoryFlowOpeningDone);
}

/*
 * @routine 80014CC4 StoryFlowOpeningDone
 * WHAT IT DOES: Goes to the town when that scene is over.
 * HOW: Waits for the child's result.
 * Entry: nothing. Exit: nothing.
 */
void StoryFlowOpeningDone(void) {
    if (SceneTakeResult()) {
        SceneSetStep(StoryFlowTownOpen);
    }
}

/*
 * @routine 80014CF8 StoryFlowBeforeRace
 * WHAT IT DOES: Shows the course's story scene before the race.
 * HOW: Sets the course and scene kind 0, makes the scene and waits.
 * Entry: nothing. Exit: nothing.
 */
void StoryFlowBeforeRace(void) {
    CutsceneChoose(session->course, 0);
    SceneStartChild(CutsceneStart, 0x96);
    SceneSetStep(StoryFlowBeforeRaceDone);
}

/*
 * @routine 80014D3C StoryFlowBeforeRaceDone
 * WHAT IT DOES: Goes to the race after the story scene.
 * HOW: Waits for the child's result; the walker is to stand in the open of the town after the race.
 * Entry: nothing. Exit: nothing.
 */
void StoryFlowBeforeRaceDone(void) {
    if (SceneTakeResult()) {
        TownEntrySet(3);
        SceneSetStep(StoryFlowRaceOpen);
    }
}

/*
 * @routine 80014D78 StoryFlowRaceOpen
 * WHAT IT DOES: Runs the race.
 * HOW: Makes its scene as a child and waits.
 * Entry: nothing. Exit: nothing.
 */
void StoryFlowRaceOpen(void) {
    SceneStartChild(RaceSceneInit, 0x64);
    SceneSetStep(StoryFlowRaceDone);
}

/*
 * @routine 80014DA8 StoryFlowRaceDone
 * WHAT IT DOES: Notes how a race of the story went and goes on from there.
 * HOW: Result 3 or 5 marks the course as won, a higher one that is neither as tried; then the next courses open. Result 1 runs the race again.
 *      After the last course of each of three groups the next one follows at once, after another one the closing scene; a lost race leads to the town.
 * Entry: nothing. Exit: nothing.
 */
void StoryFlowRaceDone(void) {
    s16 told = SceneTakeResult();

    if (told != 0) {
        first_race_run = 0;
        if (told >= 3) {
            if (saved_game->courses[0] == SAVED_OPEN) {
                first_race_run = 1;
            }
            if (told == 3 || told == 5) {
                saved_game->courses[session->course] = SAVED_WON;
                RewardsForCourse(told);
            } else if (saved_game->courses[session->course] != SAVED_WON) {
                saved_game->courses[session->course] = SAVED_LOST;
            }
        }
        CourseOpenNext();
        ViewFade(NULL, 0, 0);
        if (told == TOLD_DONE) {
            SceneSetStep(StoryFlowRaceOpen);
        } else if (saved_game->courses[0] == SAVED_OPEN) {
            TownEntrySet(0);
            SceneSetStep(StoryFlowTownOpen);
        } else if (told == 3 || story_quit != 0) {
            if (session->course == 2 || session->course == 6 || session->course == 10) {
                session->course++;
                SceneSetStep(StoryFlowBeforeRace);
            } else {
                SceneSetStep(StoryFlowAfterRace);
            }
        } else if (first_race_run != 0) {
            SceneSetStep(StoryFlowFirstRaceScene);
        } else {
            SceneSetStep(StoryFlowTownOpen);
        }
    }
}

/*
 * @routine 80014F60 StoryFlowAfterRace
 * WHAT IT DOES: Shows the course's story scene after a won race.
 * HOW: Sets the course and scene kind 1, makes the scene and waits.
 * Entry: nothing. Exit: nothing.
 */
void StoryFlowAfterRace(void) {
    CutsceneChoose(session->course, 1);
    SceneStartChild(CutsceneStart, 0x64);
    SceneSetStep(StoryFlowAfterRaceDone);
}

/*
 * @routine 80014FA4 StoryFlowAfterRaceDone
 * WHAT IT DOES: Goes on after the closing scene of a course.
 * HOW: The first win leads to its own scene, course 11 to the ending, a scene set by the race to that one, all else to the town.
 * Entry: nothing. Exit: nothing.
 */
void StoryFlowAfterRaceDone(void) {
    if (SceneTakeResult()) {
        if (first_race_run != 0) {
            SceneSetStep(StoryFlowFirstRaceScene);
        } else if (session->course == 11) {
            SceneSetStep(StoryFlowEndingOpen);
        } else if (session->scene != 0) {
            SceneSetStep(StoryFlowEarnedScene);
        } else {
            SceneSetStep(StoryFlowTownOpen);
        }
    }
}

/*
 * @routine 80015028 StoryFlowFirstRaceScene
 * WHAT IT DOES: Shows the scene that follows the first race of the story.
 * HOW: Scene 10 of kind 2, as a child.
 * Entry: nothing. Exit: nothing.
 */
void StoryFlowFirstRaceScene(void) {
    CutsceneChoose(10, 2);
    SceneStartChild(CutsceneStart, 0x64);
    SceneSetStep(StoryFlowFirstRaceDone);
}

/*
 * @routine 80015064 StoryFlowFirstRaceDone
 * WHAT IT DOES: Goes to the town when that scene is over.
 * HOW: Waits for the child's result.
 * Entry: nothing. Exit: nothing.
 */
void StoryFlowFirstRaceDone(void) {
    if (SceneTakeResult()) {
        SceneSetStep(StoryFlowTownOpen);
    }
}

/*
 * @routine 80015098 StoryFlowEarnedScene
 * WHAT IT DOES: Shows the scene a race has earned.
 * HOW: The scene noted by the race, of kind 2, as a child.
 * Entry: nothing. Exit: nothing.
 */
void StoryFlowEarnedScene(void) {
    CutsceneChoose(session->scene, 2);
    SceneStartChild(CutsceneStart, 0x64);
    SceneSetStep(StoryFlowEarnedDone);
}

/*
 * @routine 800150DC StoryFlowEarnedDone
 * WHAT IT DOES: Goes to the town when the earned scene is over.
 * HOW: Waits for the child's result and forgets the scene.
 * Entry: nothing. Exit: nothing.
 */
void StoryFlowEarnedDone(void) {
    if (SceneTakeResult()) {
        session->scene = 0;
        SceneSetStep(StoryFlowTownOpen);
    }
}

/*
 * @routine 8001511C StoryFlowEndingOpen
 * WHAT IT DOES: Shows the ending.
 * HOW: Makes its scene as a child and waits.
 * Entry: nothing. Exit: nothing.
 */
void StoryFlowEndingOpen(void) {
    SceneStartChild(CreditsSetUp, 0x64);
    SceneSetStep(StoryFlowEndingDone);
}

/*
 * @routine 8001514C StoryFlowEndingDone
 * WHAT IT DOES: Goes on after the ending.
 * HOW: Earned scene 8 is not shown now but noted in the saved game, for the town to show.
 * Entry: nothing. Exit: nothing.
 */
void StoryFlowEndingDone(void) {
    if (SceneTakeResult()) {
        if (session->scene == 8) {
            session->scene = 0;
            saved_game->scene_due = 1;
        }
        SceneSetStep(StoryFlowKeepEnding);
    }
}

/*
 * @routine 800151A4 StoryFlowKeepEnding
 * WHAT IT DOES: Shows the saved games after the ending, so that the end can be kept.
 * HOW: Marks that the ending has been seen and makes the scene as a child.
 * Entry: nothing. Exit: nothing.
 */
void StoryFlowKeepEnding(void) {
    session->story_over = 1;
    SceneStartChild(SaveSlotsInit, 0x96);
    SceneSetStep(StoryFlowKeepDone);
}

/*
 * @routine 800151E4 StoryFlowKeepDone
 * WHAT IT DOES: Ends the story when the saving is done.
 * HOW: Waits for the child's result.
 * Entry: nothing. Exit: nothing.
 */
void StoryFlowKeepDone(void) {
    if (SceneTakeResult()) {
        SceneEnd(StoryFlowTitleAgain);
    }
}

/*
 * @routine 80015218 StoryFlowTitleAgain
 * WHAT IT DOES: Starts the title again when the story's scene is gone.
 * HOW: Makes the scene that leads there.
 * Entry: nothing. Exit: nothing.
 */
void StoryFlowTitleAgain(void) {
    SceneStart(FrontFlowFromTitle, 200);
}

/*
 * @routine 8001523C TownEntryGet
 * WHAT IT DOES: Tells how the town is entered.
 * HOW: Reads the mark.
 * Entry: nothing. Exit: the mark.
 */
u8 TownEntryGet(void) {
    return town_entry;
}

/*
 * @routine 80015248 TownEntrySet
 * WHAT IT DOES: Sets how the town is entered next.
 * HOW: Stores the mark.
 * Entry: the mark. Exit: nothing.
 */
void TownEntrySet(u8 way) {
    town_entry = way;
}
