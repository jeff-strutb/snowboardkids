/* The town and its houses in turn: which one is shown next. */
#include "sbk2.h"

typedef struct TownFlow {
    /* 0x00 */ s16 cleared_half;
    /* 0x02 */ u8 been_in_town;
    /* 0x03 */ u8 cleared_byte;
    /* 0x04 */ u8 course;       /* the story's, while an extra one is run */
} TownFlow;

/* what the scenes tell */
enum { TOLD_DONE = 1, TOLD_PRIZE = 0x44, TOLD_BACK = 0xFE, TOLD_LEAVE = 0xFF };

extern u8 town_visited; /* the walker has been in the town */
extern u8 town_house; /* the house, from 1 on */

/*
 * @routine 80018EB0 TownFlowStart
 * WHAT IT DOES: Starts the town.
 * HOW: With the walker in it, or, when he does not walk in, with house 4, the choice of the rider.
 * Entry: nothing. Exit: nothing.
 */
void TownFlowStart(void) {
    TownFlow *flow = SceneGetMemory(sizeof(TownFlow));

    flow->cleared_half = 0;
    flow->been_in_town = 0;
    flow->cleared_byte = 0;
    if (TownEntryGet() != 0) {
        flow->been_in_town = 1;
        town_visited = 1;
        town_house = 0;
        SceneStartChild(TownStart, 0x64);
        SceneSetStep(TownFlowTownDone);
    } else {
        town_house = 4;
        SceneStartChild(HouseVisitStart, 0x64);
        SceneSetStep(TownFlowHouseDone);
    }
}

/*
 * @routine 80018F50 TownFlowTownDone
 * WHAT IT DOES: Goes from the town into the house chosen, or away.
 * HOW: Houses 3, 6 and 9 hold one of the three extra courses, 13, 14 and 12, each run on its own while the story's course is kept; the others have a scene.
 * Entry: nothing. Exit: nothing.
 */
void TownFlowTownDone(void) {
    TownFlow *flow = SceneMemory();
    s16 told = SceneTakeResult();

    if (told != 0) {
        if (told == TOLD_LEAVE) {
            SceneEnd(TownFlowTellCourses);
        } else {
            if (town_house == 3 || town_house == 9 || town_house == 6) {
                flow->course = session->course;
                if (town_house == 3) {
                    session->course = 13;
                } else if (town_house == 9) {
                    session->course = 12;
                } else {
                    session->course = 14;
                }
                SceneStartChild(ExtraCourseStart, 0x64);
            } else {
                SceneStartChild(HouseVisitStart, 0x64);
                if (town_house == 7) {
                    SoundOnceFullLowEcho(0x22);
                }
            }
            SceneSetStep(TownFlowHouseDone);
        }
    }
}

/*
 * @routine 80019078 TownFlowHouseDone
 * WHAT IT DOES: Goes on after a house.
 * HOW: Result 0x44 leads to the prize course. After a house that did something the town comes again, once with the scene the ending left behind.
 *      Leaving the first choice of a rider leads back out of the town. After an extra course the story's course is set again.
 * Entry: nothing. Exit: nothing.
 */
void TownFlowHouseDone(void) {
    TownFlow *flow = SceneMemory();
    s16 told = SceneTakeResult();

    if (told != 0) {
        SongFadeOut(10);
        if (told == TOLD_PRIZE) {
            SceneEnd(TownFlowTellFirst);
        } else if (told == TOLD_DONE) {
            if (saved_game->scene_due != 0) {
                CutsceneChoose(8, 2);
                SceneStartChild(CutsceneStart, 0x64);
                SceneSetStep(TownFlowSceneDone);
            } else {
                flow->been_in_town = 1;
                town_visited = 1;
                SceneStartChild(TownStart, 0x64);
                SceneSetStep(TownFlowTownDone);
            }
        } else if (told == TOLD_BACK || (told == TOLD_LEAVE && flow->been_in_town == 0)) {
            SceneEnd(TownFlowTellBack);
        } else {
            if (session->course >= 12) {
                session->course = flow->course;
            }
            SceneStartChild(TownStart, 0x64);
            SceneSetStep(TownFlowTownDone);
        }
    }
}

/*
 * @routine 800191B4 TownFlowSceneDone
 * WHAT IT DOES: Goes to the town after the scene the ending left behind.
 * HOW: Waits for the child's result and forgets the scene.
 * Entry: nothing. Exit: nothing.
 */
void TownFlowSceneDone(void) {
    TownFlow *flow = SceneMemory();

    if (SceneTakeResult()) {
        saved_game->scene_due = 0;
        flow->been_in_town = 1;
        town_visited = 1;
        SceneStartChild(TownStart, 0x64);
        SceneSetStep(TownFlowTownDone);
    }
}

/*
 * @routine 80019220 TownFlowTellCourses
 * WHAT IT DOES: Tells the parent scene that the walker left the town for the courses.
 * HOW: Result 0xFF.
 * Entry: nothing. Exit: nothing.
 */
void TownFlowTellCourses(void) {
    SceneSetResult(TOLD_LEAVE);
}

/*
 * @routine 8001923C TownFlowTellBack
 * WHAT IT DOES: Tells the parent scene that the first choice of a rider was left.
 * HOW: Result 0xFE.
 * Entry: nothing. Exit: nothing.
 */
void TownFlowTellBack(void) {
    SceneSetResult(TOLD_BACK);
}

/*
 * @routine 80019258 TownFlowTellFirst
 * WHAT IT DOES: Tells the parent scene that a new story goes to its first course.
 * HOW: Result 0x44.
 * Entry: nothing. Exit: nothing.
 */
void TownFlowTellFirst(void) {
    SceneSetResult(TOLD_PRIZE);
}
