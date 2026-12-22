/* What stands on each course: which scenery, which moving things and which
 * coins, items and boxes it gets when it is set up. */
#include "sbk2.h"

/* a list of drawings for a model: solid, cut out, see-through */
typedef struct ModelParts {
    s32 pad00;
    Gfx *solid;
    Gfx *cut_out;
    Gfx *clear;
} ModelParts; /* 0x10 */

typedef struct Race {
    /* 0x00 */ u8 pad00[0x60];
    /* 0x60 */ u8 gates_to_start; /* goal gates that are not ready yet */
    /* 0x61 */ u8 pad61[0x19];
    /* 0x7A */ u8 mode;
    /* 0x7B */ u8 pad7B[0x8];
    /* 0x83 */ u8 no_coins;
    /* 0x84 */ u8 no_boxes;
} Race;

/* the moving strips of the courses */
extern ModelParts course_0_strip;
extern ModelParts course_1_strip_first;
extern ModelParts course_1_strip_second;
extern ModelParts course_1_strip_third;
extern ModelParts course_1_strip_fourth;
extern ModelParts course_2_strip_first;
extern ModelParts course_2_strip_second;
extern ModelParts course_3_strip_first;
extern ModelParts course_3_strip_second;
extern ModelParts course_4_strip;
extern ModelParts course_6_strip_first;
extern ModelParts course_6_strip_second;
extern ModelParts course_6_strip_third;
extern ModelParts course_7_strip_first;
extern ModelParts course_7_strip_second;
extern ModelParts course_7_strip_third;
extern ModelParts course_8_strip_first;
extern ModelParts course_8_strip_second;
extern ModelParts course_8_strip_third;
extern ModelParts course_strip_down_first;
extern ModelParts course_strip_down_second;

void *TaskStart();
void TrackMake(s32 course);
void ScrollingStripMake(ModelParts *parts, s32 course, s32 speed_s, s32 speed_t, s32 picture, s32 many_colors);
void PictureBoardsMake(s32 course, s32 set);
void GoalGateMake(s32 rider);
void LyingItemsMake(s32 set);
void PlacedCoinsMake(s32 set);
void ItemBoxesMake(s32 set);
void RiddenSlabMake(s32 number);
void SnowfallMakeForRace(void);
void TargetBoardsMake(s32 course);
void SpringPostsMake(void);
void SlidingDoorsMake(void);
void BobbingSpritesMake(s32 number);
void HoppersMake(void);
void SnatchersAndGunMake(void);
void PassingCarLoad();
void LeapingModelLoad();
void SwingingBellLoad();
void BlinkingPairSetUp();
void WheelModelLoad();
void LiftGateLoad();
void StartGateInit();
void ThrownThingMakerStart();
void RollerMakerSetUp();
void LineSoundSetUp();
void TumblingFlyerMakerSetUp();
void ClingingGhostMakerStart();
void SwingingThrowerLoad();
void PassingSpriteMakerStart();
void WakingLightsLoad();
void WakingLightsSoundStart();
void PathFlyerMakerStart();
void TurningModelSetUp();
void LeapingSpriteLoad();

/*
 * @routine 800497FC CourseSceneryMake
 * WHAT IT DOES: Puts up the scenery of a course.
 * HOW: Its model, its moving strips and one set of picture boards, course by course. The strips move by 4 or by 1 a frame.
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
 * HOW: Only in mode 0.
 * Entry: nothing. Exit: nothing.
 */
void CourseLeapingSpriteMake(void) {
    Race *race;

    race = SceneMemory();
    if (race->mode == 0) {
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

/*
 * @routine 80049CA8 CourseThingsMake
 * WHAT IT DOES: Puts everything on a course that acts by itself.
 * HOW: A goal gate for each rider, the lift, coins and boxes, and what only this course has, much of it in the course's
 *   own overlay. The four small courses 3, 7, 11 and 12 have lying items, and course 13 things of its own, in place of
 *   coins and boxes, but not in mode 8.
 * Entry: the course, how many riders. Exit: the race's count of gates to wait for.
 */
void CourseThingsMake(s32 course, s32 rider_count) {
    Race *race;
    s32 i;

    race = SceneMemory();
    switch (course) {
    case 0:
        for (i = 0; i < rider_count; i++) {
            race->gates_to_start++;
            GoalGateMake(i);
        }
        CourseLeapingSpriteMake();
        TaskStart(PassingCarLoad, 0, 0, 0xD3);
        TaskStart(LeapingModelLoad, 0, 0, 0xD3);
        TaskStart(LiftGateLoad, 0, 0, 0xD3);
        TaskStart(StartGateInit, 0, 0, 0xD3);
        CourseCoinsMake(course);
        CourseItemBoxesMake(course);
        break;
    case 1:
        for (i = 0; i < rider_count; i++) {
            race->gates_to_start++;
            GoalGateMake(i);
        }
        CourseCoinsMake(course);
        CourseItemBoxesMake(course);
        TaskStart(LiftGateLoad, 0, 0, 0xD3);
        TaskStart(StartGateInit, 0, 0, 0xD3);
        PictureBoardsMake(course, 4);
        CourseLeapingSpriteMake();
        break;
    case 2:
        for (i = 0; i < rider_count; i++) {
            race->gates_to_start++;
            GoalGateMake(i);
        }
        if (race->mode != 11) {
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
        for (i = 0; i < rider_count; i++) {
            race->gates_to_start++;
            GoalGateMake(i);
        }
        TaskStart(LiftGateLoad, 0, 0, 0xD3);
        if (race->mode == 8) {
            CourseCoinsMake(course);
            CourseItemBoxesMake(course);
        } else {
            LyingItemsMake(1);
        }
        TaskStart(StartGateInit, 0, 0, 0xD3);
        break;
    case 4:
        for (i = 0; i < rider_count; i++) {
            race->gates_to_start++;
            GoalGateMake(i);
        }
        TaskStart(SwingingBellLoad, 0, 0, 0x32);
        TaskStart(LiftGateLoad, 0, 0, 0xD3);
        TaskStart(ThrownThingMakerStart, 0, 0, 0x5E);
        CourseCoinsMake(course);
        CourseItemBoxesMake(course);
        TaskStart(StartGateInit, 0, 0, 0xD3);
        break;
    case 5:
        for (i = 0; i < rider_count; i++) {
            race->gates_to_start++;
            GoalGateMake(i);
        }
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
        for (i = 0; i < rider_count; i++) {
            race->gates_to_start++;
            GoalGateMake(i);
        }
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
        if (race->mode == 8) {
            CourseCoinsMake(course);
            CourseItemBoxesMake(course);
        } else {
            LyingItemsMake(0);
        }
        TaskStart(LiftGateLoad, 0, 0, 0xD3);
        TaskStart(StartGateInit, 0, 0, 0xD3);
        break;
    case 8:
        for (i = 0; i < rider_count; i++) {
            race->gates_to_start++;
            GoalGateMake(i);
        }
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
        for (i = 0; i < rider_count; i++) {
            race->gates_to_start++;
            GoalGateMake(i);
        }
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
        for (i = 0; i < rider_count; i++) {
            race->gates_to_start++;
            GoalGateMake(i);
        }
        RiddenSlabMake(4);
        TaskStart(LiftGateLoad, 0, 0, 0xD3);
        TaskStart(StartGateInit, 0, 0, 0xD3);
        TaskStart(PathFlyerMakerStart, 0, 0, 0xD3);
        CourseCoinsMake(course);
        CourseItemBoxesMake(course);
        break;
    case 11:
        for (i = 0; i < rider_count; i++) {
            race->gates_to_start++;
            GoalGateMake(i);
        }
        if (race->mode == 8) {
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
        for (i = 0; i < rider_count; i++) {
            race->gates_to_start++;
            GoalGateMake(i);
        }
        if (race->mode == 8) {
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
        for (i = 0; i < rider_count; i++) {
            race->gates_to_start++;
            GoalGateMake(i);
        }
        if (race->mode == 8) {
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
        for (i = 0; i < rider_count; i++) {
            race->gates_to_start++;
            GoalGateMake(i);
        }
        if (race->mode == 8) {
            CourseCoinsMake(course);
            CourseItemBoxesMake(course);
        }
        TaskStart(LiftGateLoad, 0, 0, 0xD3);
        TaskStart(StartGateInit, 0, 0, 0xD3);
        break;
    case 15:
        for (i = 0; i < rider_count; i++) {
            race->gates_to_start++;
            GoalGateMake(i);
        }
        CourseCoinsMake(course);
        CourseItemBoxesMake(course);
        TaskStart(LiftGateLoad, 0, 0, 0xD3);
        TaskStart(StartGateInit, 0, 0, 0xD3);
        break;
    }
}
