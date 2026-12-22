/* What a player alone goes through before a race: the course, then the rider. */
#include "sbk2.h"

#define WENT_BACK 0xFF

void SongPlay();
void SceneStartChild(void (*update)(void), u8 priority);
void SceneEnd();
void SceneSetResult();
void SceneSetStep();
void CourseSelectOpenList(void); /* the choice of a course */
void RiderSelectInit(void); /* the choice of a rider */
void SoloFlowCourseDone(void);
void SoloFlowRider(void);
void SoloFlowRiderDone(void);
void SoloFlowReturnOn(void);
void SoloFlowReturnBack(void);

/*
 * @routine 80021BD0 SoloFlowCourse
 * WHAT IT DOES: Lets the player choose a course.
 * HOW: Starts that scene and waits for it.
 * Entry: nothing. Exit: nothing.
 */
void SoloFlowCourse(void) {
    SceneStartChild(CourseSelectOpenList, 100);
    SceneSetStep(SoloFlowCourseDone);
}

/*
 * @routine 80021C00 SoloFlowCourseDone
 * WHAT IT DOES: Goes on or back after the choice of a course.
 * HOW: By what the scene told.
 * Entry: nothing. Exit: nothing.
 */
void SoloFlowCourseDone(void) {
    s32 result;

    result = SceneTakeResult();
    if (result == WENT_BACK) {
        SceneEnd(SoloFlowReturnBack);
    } else if (result == 1) {
        SceneSetStep(SoloFlowRider);
    }
}

/*
 * @routine 80021C58 SoloFlowRider
 * WHAT IT DOES: Lets the player choose a rider and a board.
 * HOW: Starts that scene and waits for it.
 * Entry: nothing. Exit: nothing.
 */
void SoloFlowRider(void) {
    SongPlay(2);
    SceneStartChild(RiderSelectInit, 100);
    SceneSetStep(SoloFlowRiderDone);
}

/*
 * @routine 80021C90 SoloFlowRiderDone
 * WHAT IT DOES: Goes on or back after the choice of a rider.
 * HOW: Back leads to the choice of a course again.
 * Entry: nothing. Exit: nothing.
 */
void SoloFlowRiderDone(void) {
    s32 result;

    result = SceneTakeResult();
    if (result != 0) {
        if (result == WENT_BACK) {
            SceneSetStep(SoloFlowCourse);
        } else {
            SceneEnd(SoloFlowReturnOn);
        }
    }
}

/*
 * @routine 80021CE4 SoloFlowReturnOn
 * WHAT IT DOES: Tells the scene before that the race may start.
 * HOW: Its result is 1.
 * Entry: nothing. Exit: nothing.
 */
void SoloFlowReturnOn(void) {
    SceneSetResult(1);
}

/*
 * @routine 80021D00 SoloFlowReturnBack
 * WHAT IT DOES: Tells the scene before that the player went back.
 * HOW: Its result is 0xFF.
 * Entry: nothing. Exit: nothing.
 */
void SoloFlowReturnBack(void) {
    SceneSetResult(WENT_BACK);
}
