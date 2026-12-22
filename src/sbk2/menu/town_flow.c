/* The town and its houses in turn: which one is shown next. */
#include "sbk2.h"

/* what the game carries from screen to screen */
typedef struct GameInfo {
    /* 0x00 */ s32 money;
    /* 0x04 */ u8 mode;       /* 0 the story; the title sets 0xFE and 0xFF for two others */
    /* 0x05 */ u8 pad05[2];
    /* 0x07 */ u8 course;
    /* 0x08 */ u8 player_count;
    /* 0x09 */ u8 rider[4];
    /* 0x0D */ u8 pad0D[8];
    /* 0x15 */ u8 pad15[4];   /* one for each player, 0 when the rider changes */
    /* 0x19 */ u8 pad19;
    /* 0x1A */ u8 pad1A[4];
    /* 0x1E */ u8 pad1E[5];
    /* 0x23 */ u8 scene;      /* a scene to be shown, 0 for none */
    /* 0x24 */ u8 pad24;
    /* 0x25 */ u8 pad25;
} GameInfo;
extern GameInfo *session;
/* what is saved */
typedef struct Progress {
    /* 0x00 */ u8 mark[8];
    /* 0x08 */ s32 pad08;
    /* 0x0C */ s32 pad0C;
    /* 0x10 */ u8 course[16];      /* 0 closed, 1 won, 4 lost, 5 newly open */
    /* 0x20 */ u8 course_seen[16]; /* not 0: it may be chosen outside the story */
    /* 0x30 */ u8 board[18];       /* the boards owned, from 1 on, 0 for none */
    /* 0x42 */ u8 more_board[9];
    /* 0x4B */ u8 special_board[3];
    /* 0x4E */ u8 rider_open[3];
    /* 0x51 */ u8 ending_scene_due;
    /* 0x52 */ u8 pad52[8];
} Progress;
extern Progress *saved_game;

typedef struct TownFlow {
    /* 0x00 */ s16 cleared_half;
    /* 0x02 */ u8 been_in_town;
    /* 0x03 */ u8 cleared_byte;
    /* 0x04 */ u8 course;       /* the story's, while an extra one is run */
} TownFlow; /* 0x06 */

/* what the scenes tell */
enum { TOLD_DONE = 1, TOLD_PRIZE = 0x44, TOLD_BACK = 0xFE, TOLD_LEAVE = 0xFF };

extern u8 town_visited; /* the walker has been in the town */
extern u8 town_house; /* the house, from 1 on */

void TownFlowTownDone(void);
void TownFlowHouseDone(void);
void TownFlowSceneDone(void);
void TownFlowTellCourses(void);
void TownFlowTellBack(void);
void TownFlowTellFirst(void);

void CutsceneChoose();
void CutsceneStart(void);
u8 TownEntryGet(void);
void TownStart(void);
void HouseVisitStart(void);
void ExtraCourseStart(void);
void SongFadeOut();
void SoundOnceFullLowEcho();
void SceneStartChild();
void SceneEnd();
void SceneSetResult();
void SceneSetStep();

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
            if (saved_game->ending_scene_due != 0) {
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
        saved_game->ending_scene_due = 0;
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
