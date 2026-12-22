/* What stands and moves on each course, and the colour of its distance. */
#include "sbk.h"

extern u8 menu_mode;
extern s16 course;
extern u8 player_count;
extern u8 opening_scene_on;
extern u8 lesson_tried;
extern u8 lesson_shown;
extern u8 skill_game;
extern u8 course_boxes_off;
extern u8 course_coins_off;

void SnowTracksInit(Object *o);
void StillBoardsInit(Object *o);
void LeapingSpriteInit(Object *o);
void HelicopterInit(Object *o);
void BlinkingBoardsInit(Object *o);
void ScrollingStripInit(Object *o);
void MerryGoRoundInit(Object *o);
void BumperInit(Object *o);
void BigWheelInit(Object *o);
void TippingDiscInit(Object *o);
void GateSignInit(Object *o);
void SnowfallInit(Object *o);
void GoalGateInit(Object *o);
void CourseFansInit(Object *o);
void TargetSnowmenInit(Object *o);
void PlacedModelsInit(Object *o);
void CoinsInit(Object *o);
void BoulderMakerUpdate(Object *o);
void ItemBoxInit(Object *o);
void SceneryInit(Object *o);
void StandingSpritesInit(Object *o);
void CourseModelsInit(Object *o);
void GateInit(Object *o);
void WaterInit(Object *o);
void SlabInit(Object *o);
void SwayingSnowmanMake(s32 kind, s32 x, s32 z, s32 angle);
void PenguinMake(s32 kind, s32 x1, s32 z1, s32 x2, s32 z2);
Object *ObjectMake(void (*update)(Object *), u16 pool, s32 priority);
Object *ObjectMakeWithArg(void (*update)(Object *), u16 pool, s32 priority, s32 arg);
void FogSetThin(s32 red, s32 green, s32 blue);
void FogSetThick(s32 red, s32 green, s32 blue);

/*
 * @routine 80044294 CourseMakeObjects
 * WHAT IT DOES: Makes the objects of the race's course and sets the colour its
 *   distance fades into.
 * HOW: Each course has its list written out. The coins and the boxes are left
 *   out in the skill games and the shown lessons, and with more than one view
 *   when course_coins_off or course_boxes_off turns them off. The skill games add their own
 *   targets on courses 0, 1 and 9.
 * Entry: nothing; the race's globals are set. Exit: nothing.
 */
void CourseMakeObjects(void) {
    s32 coins;
    s32 boxes;

    boxes = coins = 1;
    if (player_count != 1) {
        if (course_boxes_off != 0) {
            boxes = 0;
        }
        if (course_coins_off != 0) {
            coins = 0;
        }
    }
    switch (course) {
    case 0:
        ObjectMake(SceneryInit, 0, 100);
        ObjectMake(CourseModelsInit, 0, 100);
        ObjectMake(GateInit, 0, 100);
        ObjectMakeWithArg(GoalGateInit, 0, 100, 0);
        ObjectMakeWithArg(GoalGateInit, 0, 100, 1);
        ObjectMakeWithArg(WaterInit, 0, 100, 0);
        if (menu_mode == 0 && opening_scene_on == 0 && lesson_tried == 0 && lesson_shown == 0) {
            if (coins != 0) {
                ObjectMake(CoinsInit, 0, 100);
            }
            if (boxes != 0) {
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 0);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 1);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 2);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 3);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 4);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 5);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 63);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 78);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 79);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 80);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 81);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 82);
            }
        }
        if (menu_mode == 1) {
            if (skill_game == 0) {
                ObjectMake(CourseFansInit, 0, 100);
            }
            if (skill_game == 1) {
                ObjectMake(TargetSnowmenInit, 0, 1);
            }
        }
        if (menu_mode != 1 || skill_game != 1) {
            ObjectMake(StandingSpritesInit, 0, 100);
        }
        FogSetThin(128, 192, 255);
        break;
    case 1:
        ObjectMake(SceneryInit, 0, 100);
        ObjectMake(StandingSpritesInit, 0, 100);
        PenguinMake(23, 0xF682AF46, 0xEB74F202, 0xF82BAF46, 0xEA17F202);
        PenguinMake(23, 0xF7062F46, 0xE897F202, 0xF5C82F46, 0xEA58F202);
        PenguinMake(23, 0xF45B2F46, 0xE876F202, 0xF6502F46, 0xE7927202);
        PenguinMake(23, 0xF53F2F46, 0xE5987202, 0xF2E4AF46, 0xE61F7202);
        PenguinMake(23, 0xF2BDAF46, 0xE548F202, 0xF3AE2F46, 0xE3AF7202);
        PenguinMake(23, 0xF25E41BF, 0xE5FB38EE, 0xF3169B57, 0xE56EEC94);
        PenguinMake(23, 0xF50D1255, 0xE7032BEC, 0xF2E89861, 0xE70079E8);
        PenguinMake(23, 0xF3EFF851, 0xE8BCCFE0, 0xF5650CCB, 0xE9A4FC34);
        PenguinMake(23, 0xF6BEB9D1, 0xEA69C4DE, 0xF6F1B095, 0xEBF8B05E);
        ObjectMake(CourseModelsInit, 0, 100);
        ObjectMakeWithArg(ScrollingStripInit, 0, 100, 6);
        ObjectMakeWithArg(ScrollingStripInit, 0, 100, 7);
        ObjectMakeWithArg(SlabInit, 0, 100, 0);
        ObjectMakeWithArg(PlacedModelsInit, 0, 100, 0);
        ObjectMake(GateInit, 0, 100);
        ObjectMakeWithArg(BoulderMakerUpdate, 0, 100, 0);
        ObjectMakeWithArg(BoulderMakerUpdate, 0, 100, 1);
        ObjectMakeWithArg(GoalGateInit, 0, 100, 1);
        if (menu_mode == 0 && lesson_shown == 0) {
            if (coins != 0) {
                ObjectMake(CoinsInit, 0, 100);
            }
            if (boxes != 0) {
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 6);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 7);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 8);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 9);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 10);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 11);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 12);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 13);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 83);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 84);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 85);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 86);
            }
            SwayingSnowmanMake(89, 0x2290CDA1, 0xC5F82815, 0xAF0);
        }
        if (menu_mode == 1) {
            if (skill_game == 0) {
                ObjectMake(CourseFansInit, 0, 100);
            }
            if (skill_game == 1) {
                ObjectMake(TargetSnowmenInit, 0, 1);
            }
        }
        FogSetThin(255, 128, 0);
        break;
    case 2:
        ObjectMake(SceneryInit, 0, 100);
        ObjectMake(CourseModelsInit, 0, 100);
        ObjectMake(GateInit, 0, 100);
        ObjectMakeWithArg(ScrollingStripInit, 0, 100, 2);
        ObjectMakeWithArg(GateSignInit, 0, 100, 0);
        ObjectMakeWithArg(GateSignInit, 0, 100, 1);
        if (menu_mode == 0 && lesson_shown == 0) {
            if (coins != 0) {
                ObjectMake(CoinsInit, 0, 100);
            }
            if (boxes != 0) {
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 14);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 15);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 16);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 17);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 18);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 19);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 20);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 66);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 87);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 88);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 89);
            }
        }
        FogSetThin(0, 0, 50);
        break;
    case 3:
        ObjectMake(SceneryInit, 0, 100);
        ObjectMake(CourseModelsInit, 0, 100);
        ObjectMake(GateInit, 0, 100);
        ObjectMakeWithArg(WaterInit, 0, 100, 1);
        ObjectMakeWithArg(WaterInit, 0, 100, 2);
        ObjectMakeWithArg(GoalGateInit, 0, 100, 1);
        ObjectMake(StillBoardsInit, 0, 100);
        if (menu_mode == 0 && lesson_shown == 0) {
            if (coins != 0) {
                ObjectMake(CoinsInit, 0, 100);
            }
            if (boxes != 0) {
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 21);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 22);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 23);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 24);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 25);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 26);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 27);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 28);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 29);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 67);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 68);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 69);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 90);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 91);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 92);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 93);
            }
        }
        if (player_count == 1) {
            ObjectMake(HelicopterInit, 0, 100);
        }
        FogSetThin(130, 175, 255);
        break;
    case 4:
        ObjectMake(SceneryInit, 0, 100);
        ObjectMake(CourseModelsInit, 0, 100);
        ObjectMake(GateInit, 0, 100);
        ObjectMakeWithArg(MerryGoRoundInit, 0, 100, 0);
        ObjectMakeWithArg(BigWheelInit, 0, 100, 0);
        ObjectMakeWithArg(TippingDiscInit, 0, 100, 0);
        ObjectMakeWithArg(ScrollingStripInit, 0, 100, 4);
        ObjectMakeWithArg(ScrollingStripInit, 0, 100, 5);
        ObjectMakeWithArg(GoalGateInit, 0, 100, 1);
        if (menu_mode == 0 && lesson_shown == 0) {
            if (coins != 0) {
                ObjectMake(CoinsInit, 0, 100);
            }
            if (boxes != 0) {
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 30);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 31);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 32);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 33);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 34);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 35);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 36);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 37);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 38);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 94);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 95);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 96);
            }
        }
        ObjectMakeWithArg(BumperInit, 0, 100, 0);
        ObjectMakeWithArg(BumperInit, 0, 100, 1);
        ObjectMakeWithArg(BumperInit, 0, 100, 2);
        ObjectMakeWithArg(BumperInit, 0, 100, 3);
        ObjectMakeWithArg(BumperInit, 0, 100, 4);
        ObjectMakeWithArg(BumperInit, 0, 100, 5);
        ObjectMakeWithArg(BumperInit, 0, 100, 6);
        ObjectMakeWithArg(BumperInit, 0, 100, 7);
        ObjectMakeWithArg(BumperInit, 0, 100, 8);
        ObjectMakeWithArg(BumperInit, 0, 100, 9);
        FogSetThin(0, 0, 64);
        break;
    case 5:
        ObjectMake(SceneryInit, 0, 100);
        ObjectMakeWithArg(ScrollingStripInit, 0, 100, 0);
        ObjectMakeWithArg(ScrollingStripInit, 0, 100, 1);
        ObjectMake(CourseModelsInit, 0, 100);
        ObjectMakeWithArg(GoalGateInit, 0, 100, 1);
        ObjectMake(GateInit, 0, 100);
        if (menu_mode == 0 && lesson_shown == 0) {
            if (coins != 0) {
                ObjectMake(CoinsInit, 0, 100);
            }
            if (boxes != 0) {
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 39);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 40);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 41);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 42);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 43);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 44);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 45);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 46);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 64);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 65);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 97);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 98);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 99);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 100);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 101);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 102);
            }
        }
        FogSetThin(240, 230, 190);
        break;
    case 6:
        ObjectMake(SceneryInit, 0, 100);
        ObjectMake(SnowfallInit, 0, 1);
        ObjectMake(CourseModelsInit, 0, 100);
        ObjectMake(GateInit, 0, 100);
        ObjectMake(StillBoardsInit, 0, 100);
        ObjectMakeWithArg(LeapingSpriteInit, 0, 100, 0);
        ObjectMakeWithArg(LeapingSpriteInit, 0, 100, 1);
        ObjectMakeWithArg(LeapingSpriteInit, 0, 100, 2);
        ObjectMakeWithArg(GoalGateInit, 0, 100, 1);
        if (menu_mode == 0 && lesson_shown == 0) {
            if (coins != 0) {
                ObjectMake(CoinsInit, 0, 100);
            }
            if (boxes != 0) {
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 47);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 48);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 49);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 50);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 51);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 52);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 53);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 54);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 103);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 104);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 105);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 106);
            }
        }
        if (player_count == 1) {
            ObjectMake(HelicopterInit, 0, 100);
        }
        FogSetThick(255, 255, 255);
        break;
    case 7:
        ObjectMake(SceneryInit, 0, 100);
        ObjectMakeWithArg(ScrollingStripInit, 0, 100, 3);
        ObjectMakeWithArg(SlabInit, 0, 100, 1);
        ObjectMake(CourseModelsInit, 0, 100);
        FogSetThin(255, 255, 255);
        break;
    case 8:
        ObjectMake(SceneryInit, 0, 100);
        ObjectMake(CourseModelsInit, 0, 100);
        ObjectMake(GateInit, 0, 100);
        ObjectMakeWithArg(GoalGateInit, 0, 100, 1);
        if (menu_mode == 0 && lesson_shown == 0) {
            if (coins != 0) {
                ObjectMake(CoinsInit, 0, 100);
            }
            if (boxes != 0) {
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 70);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 71);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 72);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 73);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 74);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 75);
            }
        }
        FogSetThin(255, 255, 255);
        break;
    case 9:
        ObjectMake(SceneryInit, 0, 100);
        ObjectMake(CourseModelsInit, 0, 100);
        ObjectMake(GateInit, 0, 100);
        ObjectMake(BlinkingBoardsInit, 0, 100);
        ObjectMakeWithArg(GoalGateInit, 0, 100, 1);
        if (menu_mode == 0 && lesson_shown == 0 && (lesson_tried == 0 || lesson_tried == 7 || lesson_tried == 8)) {
            if (coins != 0) {
                ObjectMake(CoinsInit, 0, 100);
            }
            if (boxes != 0) {
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 55);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 56);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 57);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 59);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 60);
                ObjectMakeWithArg(ItemBoxInit, 0, 100, 61);
            }
        }
        if (menu_mode == 1) {
            if (skill_game == 0) {
                ObjectMake(CourseFansInit, 0, 100);
            }
            if (skill_game == 1) {
                ObjectMake(TargetSnowmenInit, 0, 1);
            }
        }
        FogSetThin(32, 64, 80);
        break;
    }
    ObjectMake(SnowTracksInit, 5, 110);
}
