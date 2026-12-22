/* An extra course entered from the town: its choices, its scenes and its
 * race in turn. */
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
    /* 0x00 */ u8 pad00[8];
    /* 0x08 */ s32 pad08;
    /* 0x0C */ s32 pad0C;
    /* 0x10 */ u8 course[16];      /* 0 closed, 1 won, 4 lost, 5 newly open */
    /* 0x20 */ u8 course_seen[16]; /* not 0: it may be chosen outside the story */
    /* 0x30 */ u8 board[18];       /* the boards owned, from 1 on, 0 for none */
    /* 0x42 */ u8 more_board[9];
    /* 0x4B */ u8 special_board[3];
    /* 0x4E */ u8 rider_open[3];
    /* 0x51 */ u8 pad51;
    /* 0x52 */ u8 pad52[8];
} Progress;
extern Progress *saved_game;

/* what the scenes tell */
enum { TOLD_AGAIN = 1, TOLD_LEAVE = 0xFF };

#define FLOW_SIZE 0x1E0

void ExtraCourseFirstOpen(void);
void ExtraCourseFirstDone(void);
void ExtraCourseSecondOpen(void);
void ExtraCourseSecondDone(void);
void ExtraCourseSceneOpen(void);
void ExtraCourseSceneDone(void);
void ExtraCourseRaceOpen(void);
void ExtraCourseRaceDone(void);
void ExtraCourseEarnedOpen(void);
void ExtraCourseEarnedDone(void);
void ExtraCourseTell(void);

void CutsceneChoose();
void CutsceneStart(void);
void CourseOpenNext(void);
void BytesClear(u8 *at, u16 size);
void CourseSelectOpenSingle(void);
void RiderSelectInit(void);
void RewardsForCourse();
void RaceSceneInit(void);
void SongPlay();
void SceneStartChild();
void SceneEnd();
void SceneSetResult();
void SceneSetStep();
s32 ViewFadeLeft();

/*
 * @routine 80019D50 ExtraCourseStart
 * WHAT IT DOES: Starts an extra course.
 * HOW: Takes its memory and clears it.
 * Entry: nothing. Exit: nothing.
 */
void ExtraCourseStart(void) {
    BytesClear(SceneGetMemory(FLOW_SIZE), FLOW_SIZE);
    SceneSetStep(ExtraCourseFirstOpen);
}

/*
 * @routine 80019D84 ExtraCourseFirstOpen
 * WHAT IT DOES: Shows the extra course's first screen.
 * HOW: When the last fade is over, makes its scene as a child and waits.
 * Entry: nothing. Exit: nothing.
 */
void ExtraCourseFirstOpen(void) {
    if (ViewFadeLeft(0) == 0) {
        SceneStartChild(CourseSelectOpenSingle, 0x64);
        SceneSetStep(ExtraCourseFirstDone);
    }
}

/*
 * @routine 80019DC4 ExtraCourseFirstDone
 * WHAT IT DOES: Goes on after the first screen, or back to the town.
 * HOW: Waits for the child's result.
 * Entry: nothing. Exit: nothing.
 */
void ExtraCourseFirstDone(void) {
    s16 told = SceneTakeResult();

    if (told != 0) {
        if (told == TOLD_LEAVE) {
            SceneEnd(ExtraCourseTell);
        } else {
            SceneSetStep(ExtraCourseSecondOpen);
        }
    }
}

/*
 * @routine 80019E18 ExtraCourseSecondOpen
 * WHAT IT DOES: Shows the extra course's second screen, the choice of a board.
 * HOW: When the last fade is over, starts the music and makes its scene as a child.
 * Entry: nothing. Exit: nothing.
 */
void ExtraCourseSecondOpen(void) {
    if (ViewFadeLeft(0) == 0) {
        SongPlay(2);
        SceneStartChild(RiderSelectInit, 0x64);
        SceneSetStep(ExtraCourseSecondDone);
    }
}

/*
 * @routine 80019E60 ExtraCourseSecondDone
 * WHAT IT DOES: Goes on after the second screen, or back to the first.
 * HOW: Waits for the child's result.
 * Entry: nothing. Exit: nothing.
 */
void ExtraCourseSecondDone(void) {
    s16 told = SceneTakeResult();

    if (told != 0) {
        if (told == TOLD_LEAVE) {
            SceneSetStep(ExtraCourseFirstOpen);
        } else {
            SceneSetStep(ExtraCourseSceneOpen);
        }
    }
}

/*
 * @routine 80019EA8 ExtraCourseSceneOpen
 * WHAT IT DOES: Shows the course's story scene before the race.
 * HOW: Sets the course and scene kind 0 and makes the scene as a child.
 * Entry: nothing. Exit: nothing.
 */
void ExtraCourseSceneOpen(void) {
    if (ViewFadeLeft(0) == 0) {
        CutsceneChoose(session->course, 0);
        SceneStartChild(CutsceneStart, 0x96);
        SceneSetStep(ExtraCourseSceneDone);
    }
}

/*
 * @routine 80019EFC ExtraCourseSceneDone
 * WHAT IT DOES: Goes to the race when the story scene is over.
 * HOW: Waits for the child's result.
 * Entry: nothing. Exit: nothing.
 */
void ExtraCourseSceneDone(void) {
    if (SceneTakeResult()) {
        SceneSetStep(ExtraCourseRaceOpen);
    }
}

/*
 * @routine 80019F30 ExtraCourseRaceOpen
 * WHAT IT DOES: Runs the race.
 * HOW: Makes its scene as a child and waits.
 * Entry: nothing. Exit: nothing.
 */
void ExtraCourseRaceOpen(void) {
    SceneStartChild(RaceSceneInit, 0x64);
    SceneSetStep(ExtraCourseRaceDone);
}

/*
 * @routine 80019F60 ExtraCourseRaceDone
 * WHAT IT DOES: Notes how the race on an extra course went and goes on from there.
 * HOW: Result 5, 7 or more marks the course as won, another from 3 on as tried; then the next courses open.
 *      Result 1 runs it again, a scene set by the race is shown, all else leads back to the town.
 * Entry: nothing. Exit: nothing.
 */
void ExtraCourseRaceDone(void) {
    s16 told = SceneTakeResult();

    if (told != 0) {
        if (told >= 3) {
            if (told == 5 || told >= 7) {
                saved_game->course[session->course] = 1;
                RewardsForCourse(told);
            } else if (saved_game->course[session->course] != 1) {
                saved_game->course[session->course] = 4;
            }
        }
        CourseOpenNext();
        if (told == TOLD_AGAIN) {
            SceneSetStep(ExtraCourseRaceOpen);
        } else if (session->scene != 0) {
            SceneSetStep(ExtraCourseEarnedOpen);
        } else {
            SceneEnd(ExtraCourseTell);
        }
    }
}

/*
 * @routine 8001A070 ExtraCourseEarnedOpen
 * WHAT IT DOES: Shows the scene the race has earned.
 * HOW: The scene noted by the race, of kind 2, as a child.
 * Entry: nothing. Exit: nothing.
 */
void ExtraCourseEarnedOpen(void) {
    CutsceneChoose(session->scene, 2);
    SceneStartChild(CutsceneStart, 0x64);
    SceneSetStep(ExtraCourseEarnedDone);
}

/*
 * @routine 8001A0B4 ExtraCourseEarnedDone
 * WHAT IT DOES: Goes back to the town when the earned scene is over.
 * HOW: Waits for the child's result and forgets the scene.
 * Entry: nothing. Exit: nothing.
 */
void ExtraCourseEarnedDone(void) {
    if (SceneTakeResult()) {
        session->scene = 0;
        SceneEnd(ExtraCourseTell);
    }
}

/*
 * @routine 8001A0F4 ExtraCourseTell
 * WHAT IT DOES: Tells the parent scene that the extra course is over.
 * HOW: Result 0xFF.
 * Entry: nothing. Exit: nothing.
 */
void ExtraCourseTell(void) {
    SceneSetResult(TOLD_LEAVE);
}
