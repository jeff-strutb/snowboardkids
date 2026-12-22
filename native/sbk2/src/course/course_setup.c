/* What stands on each course: which scenery, which moving things and which
 * coins, items and boxes it gets when it is set up. */
#include "sbk2.h"

/* the moving strips of the courses */
extern ModelLists course_0_strip;
extern ModelLists course_1_strip_first;
extern ModelLists course_1_strip_second;
extern ModelLists course_1_strip_third;
extern ModelLists course_1_strip_fourth;
extern ModelLists course_2_strip_first;
extern ModelLists course_2_strip_second;
extern ModelLists course_3_strip_first;
extern ModelLists course_3_strip_second;
extern ModelLists course_4_strip;
extern ModelLists course_6_strip_first;
extern ModelLists course_6_strip_second;
extern ModelLists course_6_strip_third;
extern ModelLists course_7_strip_first;
extern ModelLists course_7_strip_second;
extern ModelLists course_7_strip_third;
extern ModelLists course_8_strip_first;
extern ModelLists course_8_strip_second;
extern ModelLists course_8_strip_third;
extern ModelLists course_strip_down_first;
extern ModelLists course_strip_down_second;

/*
 * @routine 800497FC CourseSceneryMake
 * WHAT IT DOES: Puts up the scenery of a course.
 * HOW: Its model, its moving strips and one set of picture boards, course by course. The strips move by 4 or by 1 a step.
 * Entry: the course. Exit: nothing.
 */
void CourseSceneryMake(s32 course) {
    switch (course) {
    case 0:
        TrackMake(course);
        ScrollingStripMake(&course_0_strip, course, 0, 4, 18, 0);
        PictureBoardsMake(course, 0);
        break;
    case 1:
        TrackMake(course);
        ScrollingStripMake(&course_1_strip_first, course, 4, 0, 0, 0);
        ScrollingStripMake(&course_1_strip_second, course, 4, 0, 1, 0);
        ScrollingStripMake(&course_1_strip_third, course, 4, 0, 0, 0);
        ScrollingStripMake(&course_1_strip_fourth, course, 0, 1, 2, 1);
        break;
    case 2:
        TrackMake(course);
        ScrollingStripMake(&course_2_strip_first, course, 0, 4, 0, 0);
        ScrollingStripMake(&course_2_strip_second, course, 1, 0, 2, 0);
        break;
    case 3:
        TrackMake(course);
        ScrollingStripMake(&course_3_strip_first, course, 0, 4, 0, 0);
        ScrollingStripMake(&course_3_strip_second, course, 1, 0, 2, 0);
        PictureBoardsMake(course, 5);
        break;
    case 4:
        TrackMake(course);
        ScrollingStripMake(&course_4_strip, course, -4, 0, 0, 0);
        PictureBoardsMake(course, 10);
        break;
    case 5:
        TrackMake(course);
        break;
    case 6:
        ScrollingStripMake(&course_6_strip_first, course, 0, 4, 0, 0);
        ScrollingStripMake(&course_6_strip_second, course, 0, 4, 1, 0);
        ScrollingStripMake(&course_6_strip_third, course, 4, 0, 2, 0);
        TrackMake(course);
        PictureBoardsMake(course, 1);
        break;
    case 7:
        ScrollingStripMake(&course_7_strip_first, course, 0, 4, 0, 0);
        ScrollingStripMake(&course_7_strip_second, course, 0, 4, 1, 0);
        ScrollingStripMake(&course_7_strip_third, course, 4, 0, 2, 0);
        TrackMake(course);
        PictureBoardsMake(course, 2);
        break;
    case 8:
        TrackMake(course);
        ScrollingStripMake(&course_8_strip_first, course, 4, 0, 1, 0);
        ScrollingStripMake(&course_8_strip_second, course, 0, 4, 2, 0);
        ScrollingStripMake(&course_8_strip_third, course, 4, 0, 3, 0);
        break;
    case 9:
        TrackMake(course);
        PictureBoardsMake(course, 11);
        break;
    case 10:
        TrackMake(course);
        PictureBoardsMake(course, 8);
        break;
    case 11:
        TrackMake(course);
        PictureBoardsMake(course, 9);
        break;
    case 12:
        TrackMake(course);
        ScrollingStripMake(&course_strip_down_first, course, 0, -4, 0, 0);
        break;
    case 13:
        TrackMake(course);
        ScrollingStripMake(&course_strip_down_second, course, 0, -4, 0, 0);
        break;
    case 14:
    case 15:
        TrackMake(course);
        PictureBoardsMake(course, 7);
        break;
    }
}

/*
 * @routine 80049BFC CourseLeapingSpriteMake
 * WHAT IT DOES: Puts the leaping sprite on the course.
 * HOW: Only in a race of the story.
 * Entry: nothing. Exit: nothing.
 */
void CourseLeapingSpriteMake(void) {
    Race *race;

    race = SceneMemory();
    if (race->mode == MODE_RACE) {
        TaskStart(LeapingSpriteLoad, 0, 0, 0xD3);
    }
}

/*
 * @routine 80049C38 CourseCoinsMake
 * WHAT IT DOES: Puts the coins on the course.
 * HOW: Unless the race is to have none.
 * Entry: the course. Exit: nothing.
 */
void CourseCoinsMake(s32 course) {
    Race *race;

    race = SceneMemory();
    if (race->no_coins == 0) {
        PlacedCoinsMake(course);
    }
}

/*
 * @routine 80049C70 CourseItemBoxesMake
 * WHAT IT DOES: Puts the item boxes on the course.
 * HOW: Unless the race is to have none.
 * Entry: the course. Exit: nothing.
 */
void CourseItemBoxesMake(s32 course) {
    Race *race;

    race = SceneMemory();
    if (race->no_boxes == 0) {
        ItemBoxesMake(course);
    }
}

/* Puts a goal gate up for each rider; the race waits until they are there. */
static void GoalGatesMake(s32 rider_count) {
    Race *race;
    s32 i;

    race = SceneMemory();
    for (i = 0; i < rider_count; i++) {
        race->gates_to_start++;
        GoalGateMake(i);
    }
}

/*
 * @routine 80049CA8 CourseThingsMake
 * WHAT IT DOES: Puts everything on a course that acts by itself.
 * HOW: A goal gate for each rider, the lift, coins and boxes, and what only this course has, much of it in the course's
 *   own overlay. The four small courses 3, 7, 11 and 12 have lying items, and course 13 things of its own, in place of
 *   coins and boxes, but not when people race each other.
 * Entry: the course, how many riders. Exit: the race's count of gates to wait for.
 */
void CourseThingsMake(s32 course, s32 rider_count) {
    Race *race;

    race = SceneMemory();
    switch (course) {
    case 0:
        GoalGatesMake(rider_count);
        CourseLeapingSpriteMake();
        TaskStart(PassingCarLoad, 0, 0, 0xD3);
        TaskStart(LeapingModelLoad, 0, 0, 0xD3);
        TaskStart(LiftGateLoad, 0, 0, 0xD3);
        TaskStart(StartGateInit, 0, 0, 0xD3);
        CourseCoinsMake(course);
        CourseItemBoxesMake(course);
        break;
    case 1:
        GoalGatesMake(rider_count);
        CourseCoinsMake(course);
        CourseItemBoxesMake(course);
        TaskStart(LiftGateLoad, 0, 0, 0xD3);
        TaskStart(StartGateInit, 0, 0, 0xD3);
        PictureBoardsMake(course, 4);
        CourseLeapingSpriteMake();
        break;
    case 2:
        GoalGatesMake(rider_count);
        if (race->mode != MODE_INTRO) {
            CourseCoinsMake(course);
            CourseItemBoxesMake(course);
            HoppersMake();
            CourseLeapingSpriteMake();
        }
        PictureBoardsMake(course, 3);
        TaskStart(LiftGateLoad, 0, 0, 0xD3);
        TaskStart(StartGateInit, 0, 0, 0xD3);
        break;
    case 3:
        GoalGatesMake(rider_count);
        TaskStart(LiftGateLoad, 0, 0, 0xD3);
        if (race->mode == MODE_VERSUS) {
            CourseCoinsMake(course);
            CourseItemBoxesMake(course);
        } else {
            LyingItemsMake(1);
        }
        TaskStart(StartGateInit, 0, 0, 0xD3);
        break;
    case 4:
        GoalGatesMake(rider_count);
        TaskStart(SwingingBellLoad, 0, 0, 0x32);
        TaskStart(LiftGateLoad, 0, 0, 0xD3);
        TaskStart(ThrownThingMakerStart, 0, 0, 0x5E);
        CourseCoinsMake(course);
        CourseItemBoxesMake(course);
        TaskStart(StartGateInit, 0, 0, 0xD3);
        break;
    case 5:
        GoalGatesMake(rider_count);
        CourseCoinsMake(course);
        CourseItemBoxesMake(course);
        TaskStart(LiftGateLoad, 0, 0, 0xD3);
        PictureBoardsMake(course, 6);
        TaskStart(StartGateInit, 0, 0, 0xD3);
        TaskStart(RollerMakerSetUp, 0, 0, 0x31);
        TaskStart(LineSoundSetUp, 0, 0, 0xF0);
        CourseLeapingSpriteMake();
        break;
    case 6:
        GoalGatesMake(rider_count);
        RiddenSlabMake(0);
        RiddenSlabMake(1);
        CourseCoinsMake(course);
        CourseItemBoxesMake(course);
        TaskStart(LiftGateLoad, 0, 0, 0xD3);
        SnatchersAndGunMake();
        CourseLeapingSpriteMake();
        TaskStart(StartGateInit, 0, 0, 0xD3);
        break;
    case 7:
        RiddenSlabMake(2);
        RiddenSlabMake(3);
        if (race->mode == MODE_VERSUS) {
            CourseCoinsMake(course);
            CourseItemBoxesMake(course);
        } else {
            LyingItemsMake(0);
        }
        TaskStart(LiftGateLoad, 0, 0, 0xD3);
        TaskStart(StartGateInit, 0, 0, 0xD3);
        break;
    case 8:
        GoalGatesMake(rider_count);
        CourseCoinsMake(course);
        CourseItemBoxesMake(course);
        TaskStart(StartGateInit, 0, 0, 0xD3);
        TaskStart(BlinkingPairSetUp, 0, 0, 0xD3);
        SpringPostsMake();
        TaskStart(TumblingFlyerMakerSetUp, 0, 0, 0xC7);
        SlidingDoorsMake();
        CourseLeapingSpriteMake();
        break;
    case 9:
        GoalGatesMake(rider_count);
        CourseCoinsMake(course);
        CourseItemBoxesMake(course);
        TaskStart(ClingingGhostMakerStart, 0, 0, 0xC8);
        TaskStart(LiftGateLoad, 0, 0, 0xD3);
        TaskStart(StartGateInit, 0, 0, 0xD3);
        TaskStart(SwingingThrowerLoad, 0, 0, 0x32);
        TaskStart(PassingSpriteMakerStart, 0, 0, 0x32);
        RiddenSlabMake(6);
        RiddenSlabMake(7);
        BobbingSpritesMake(0);
        BobbingSpritesMake(1);
        BobbingSpritesMake(2);
        BobbingSpritesMake(3);
        BobbingSpritesMake(4);
        TaskStart(WakingLightsLoad, 0, 0, 0xD3);
        TaskStart(WakingLightsSoundStart, 0, 0, 0xD3);
        CourseLeapingSpriteMake();
        break;
    case 10:
        GoalGatesMake(rider_count);
        RiddenSlabMake(4);
        TaskStart(LiftGateLoad, 0, 0, 0xD3);
        TaskStart(StartGateInit, 0, 0, 0xD3);
        TaskStart(PathFlyerMakerStart, 0, 0, 0xD3);
        CourseCoinsMake(course);
        CourseItemBoxesMake(course);
        break;
    case 11:
        GoalGatesMake(rider_count);
        if (race->mode == MODE_VERSUS) {
            CourseCoinsMake(course);
            CourseItemBoxesMake(course);
        } else {
            LyingItemsMake(2);
        }
        TaskStart(LiftGateLoad, 0, 0, 0xD3);
        TaskStart(StartGateInit, 0, 0, 0xD3);
        SnowfallMakeForRace();
        RiddenSlabMake(5);
        break;
    case 12:
        GoalGatesMake(rider_count);
        if (race->mode == MODE_VERSUS) {
            CourseCoinsMake(course);
            CourseItemBoxesMake(course);
        } else {
            LyingItemsMake(3);
        }
        TaskStart(LiftGateLoad, 0, 0, 0xD3);
        TaskStart(StartGateInit, 0, 0, 0xD3);
        TaskStart(WheelModelLoad, 0, 0, 0xD3);
        break;
    case 13:
        GoalGatesMake(rider_count);
        if (race->mode == MODE_VERSUS) {
            CourseCoinsMake(course);
            CourseItemBoxesMake(course);
        } else {
            TargetBoardsMake(course);
        }
        TaskStart(LiftGateLoad, 0, 0, 0xD3);
        TaskStart(StartGateInit, 0, 0, 0xD3);
        TaskStart(TurningModelSetUp, 0, 0, 0xD3);
        break;
    case 14:
        GoalGatesMake(rider_count);
        if (race->mode == MODE_VERSUS) {
            CourseCoinsMake(course);
            CourseItemBoxesMake(course);
        }
        TaskStart(LiftGateLoad, 0, 0, 0xD3);
        TaskStart(StartGateInit, 0, 0, 0xD3);
        break;
    case 15:
        GoalGatesMake(rider_count);
        CourseCoinsMake(course);
        CourseItemBoxesMake(course);
        TaskStart(LiftGateLoad, 0, 0, 0xD3);
        TaskStart(StartGateInit, 0, 0, 0xD3);
        break;
    }
}
