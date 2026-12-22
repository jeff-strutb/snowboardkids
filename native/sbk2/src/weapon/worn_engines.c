/* What a rider wears for a time: the fan and the rocket. Each grows on the rider's back, runs with a counter of the rider and falls
 * off when that is spent. */
#include "sbk2.h"

enum { FULL_SIZE = 0x2000, FIRST_SIZE = 0x200, REACHED_GOAL = 0x80000 };
enum { BOARD_ENDLESS_FAN = 0x10, BOARD_ENDLESS_ROCKET = 0x11 }; /* the boards on which it never ends */

/* the one with a part that turns */
typedef struct WornFan {
    /* 0x00 */ Model body;
    /* 0x3C */ Model blades;
    /* 0x78 */ Player *rider;
    /* 0x7C */ s32 fall;
    /* 0x80 */ s16 lean;
    /* 0x82 */ s16 turn;
    /* 0x84 */ s16 size;
} WornFan;

/* the one with a flame */
typedef struct WornRocket {
    /* 0x00 */ Model body;
    /* 0x3C */ Model flame;
    /* 0x78 */ Player *rider;
    /* 0x7C */ s32 fall;
    /* 0x80 */ s16 lean;
    /* 0x82 */ s16 size;
} WornRocket;

extern ModelLists worn_fan_body_lists, worn_fan_blade_lists, worn_rocket_lists, worn_rocket_flame_odd, worn_rocket_flame_even;
extern u16 frame_counter;   /* counts the steps */

/* Puts the blades where they turn on the fan. */
void WornFanPlaceBlades(WornFan *fan) {
    Xform hang;

    TurnZ(&hang, fan->turn);
    hang.t.x = 0;
    hang.t.y = 0xBB333;
    hang.t.z = -0x160000;
    XformJoin(&hang, &fan->body.at, &fan->blades.at);
}

/*
 * @routine 80043018 WornFanInit
 * WHAT IT DOES: Starts the fan.
 * HOW: Loads the body and the blades, which share their files; it grows from 0x200.
 * Entry: its work. Exit: nothing.
 */
void WornFanInit(WornFan *fan) {
    EffectModelLoad(&fan->body, &worn_fan_body_lists);
    fan->blades.lists = &worn_fan_blade_lists;
    fan->blades.shapes = fan->body.shapes;
    fan->blades.pictures = fan->body.pictures;
    fan->blades.paint = NULL;
    fan->size = FIRST_SIZE;
    TaskSetEnd(WornFanFree);
    TaskRunStep(WornFanCarry);
}

/*
 * @routine 8004309C WornFanCarry
 * WHAT IT DOES: Keeps the fan on the rider's back.
 * HOW: Follows a part of the figure and turns the blades by 0x300 a step. helper_time is its time, which the goal ends; on one board it never runs out. When it is spent back_helper is cleared and the fan falls.
 * Entry: its work. Exit: nothing.
 */
void WornFanCarry(WornFan *fan) {
    Race *race;
    Player *rider;

    race = SceneMemory();
    rider = fan->rider;
    WornThingPlace(&fan->body, rider, fan->lean, fan->size);
    fan->turn += TickPart(0x300);
    WornFanPlaceBlades(fan);
    EffectModelShow(&fan->body);
    EffectModelShow(&fan->blades);
    if (rider->rider_flags & REACHED_GOAL) {
        rider->helper_time = 0;
    }
    if (rider->helper_time != 0) {
        if (race->paused == 0) {
            if (TickLast()) {
                rider->helper_time--;
                if (rider->helper_time == 0 && rider->board == BOARD_ENDLESS_FAN) {
                    rider->helper_time++;
                }
            }
            if (fan->size != FULL_SIZE) {
                fan->size = EffectSizeGrow(fan->size, 0x200);
            }
        }
    } else {
        rider->back_helper = 0;
        fan->fall = 0x40000;
        TaskSetStep(WornFanFallOff);
    }
}

/*
 * @routine 8004320C WornFanFallOff
 * WHAT IT DOES: Lets the fan fall off.
 * HOW: Up a little first, then down, faster and faster, until its speed is 8 units a step. The blades stand still.
 * Entry: its work. Exit: nothing.
 */
void WornFanFallOff(WornFan *fan) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        WornThingFall(&fan->body, &fan->fall);
        WornFanPlaceBlades(fan);
    }
    EffectModelShow(&fan->body);
    EffectModelShow(&fan->blades);
}

/*
 * @routine 800432D8 WornFanFree
 * WHAT IT DOES: Gives the fan's files back when it ends.
 * HOW: The lists and the textures.
 * Entry: its work. Exit: nothing.
 */
void WornFanFree(WornFan *fan) {
    EffectModelFree(&fan->body);
}

/*
 * @routine 80043310 WornFanMake
 * WHAT IT DOES: Puts a fan on a rider's back.
 * HOW: A task of kind 0. It leans by 0x1000 for a rider who stands the other way round (2 in rider_flags).
 * Entry: the rider. Exit: its work, or NULL.
 */
WornFan *WornFanMake(Player *rider) {
    WornFan *fan;

    fan = TaskStart(WornFanInit, 0, 0, 0xC8);
    if (fan != NULL) {
        fan->rider = rider;
        fan->lean = 0;
        if (rider->rider_flags & 2) {
            fan->lean = 0x1000;
        }
    }
    return fan;
}

/*
 * @routine 80043374 WornRocketInit
 * WHAT IT DOES: Starts the rocket.
 * HOW: Loads the body and the flame, which share their files; it grows from 0x200.
 * Entry: its work. Exit: nothing.
 */
void WornRocketInit(WornRocket *rocket) {
    EffectModelLoad(&rocket->body, &worn_rocket_lists);
    rocket->flame.shapes = rocket->body.shapes;
    rocket->flame.pictures = rocket->body.pictures;
    rocket->flame.paint = NULL;
    rocket->size = FIRST_SIZE;
    TaskSetEnd(WornRocketFree);
    TaskRunStep(WornRocketCarry);
}

/*
 * @routine 800433EC WornRocketCarry
 * WHAT IT DOES: Keeps the rocket on the rider's back.
 * HOW: As the fan, but its time starts when it is at full size, where its flame comes on (2 more in back_helper) in one of two pictures. With 3 in ground_kind at least 60 steps are left.
 * Entry: its work. Exit: nothing.
 */
void WornRocketCarry(WornRocket *rocket) {
    Race *race;
    Player *rider;

    race = SceneMemory();
    rider = rocket->rider;
    WornThingPlace(&rocket->body, rider, rocket->lean, rocket->size);
    unturned_place.t.x = 0;
    unturned_place.t.y = 0x9CCCC;
    unturned_place.t.z = -0x1BB333;
    XformJoin(&unturned_place, &rocket->body.at, &rocket->flame.at);
    if (frame_counter & 1) {
        rocket->flame.lists = &worn_rocket_flame_odd;
    } else {
        rocket->flame.lists = &worn_rocket_flame_even;
    }
    EffectModelShow(&rocket->body);
    if (rocket->size == FULL_SIZE) {
        EffectModelShow(&rocket->flame);
    }
    if (rider->ground_kind == 3 && rider->helper_time != 0 && rider->helper_time < 60) {
        rider->helper_time = 60;
    }
    if (rider->rider_flags & REACHED_GOAL) {
        rider->helper_time = 0;
    }
    if (rider->helper_time != 0) {
        if (race->paused == 0) {
            if (rocket->size != FULL_SIZE) {
                rocket->size = EffectSizeGrow(rocket->size, 0x200);
                if (rocket->size == FULL_SIZE) {
                    rider->back_helper += 2;
                }
            } else if (TickLast()) {
                rider->helper_time--;
                if (rider->helper_time == 0 && rider->board == BOARD_ENDLESS_ROCKET) {
                    rider->helper_time++;
                }
            }
        }
    } else {
        rider->back_helper = 0;
        rocket->fall = 0x40000;
        TaskSetStep(WornRocketFallOff);
    }
}

/*
 * @routine 800435F0 WornRocketFallOff
 * WHAT IT DOES: Lets the rocket fall off.
 * HOW: Up a little first, then down, faster and faster, until its speed is 8 units a step.
 * Entry: its work. Exit: nothing.
 */
void WornRocketFallOff(WornRocket *rocket) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        WornThingFall(&rocket->body, &rocket->fall);
    }
    EffectModelShow(&rocket->body);
}

/*
 * @routine 8004367C WornRocketFree
 * WHAT IT DOES: Gives the rocket's files back when it ends.
 * HOW: The lists and the textures.
 * Entry: its work. Exit: nothing.
 */
void WornRocketFree(WornRocket *rocket) {
    EffectModelFree(&rocket->body);
}

/*
 * @routine 800436B4 WornRocketMake
 * WHAT IT DOES: Puts a rocket on a rider's back.
 * HOW: A task of kind 0. It leans by 0x1000 for a rider who stands the other way round (2 in rider_flags).
 * Entry: the rider. Exit: its work, or NULL.
 */
WornRocket *WornRocketMake(Player *rider) {
    WornRocket *rocket;

    rocket = TaskStart(WornRocketInit, 0, 0, 0xC8);
    if (rocket != NULL) {
        rocket->rider = rider;
        rocket->lean = 0;
        if (rider->rider_flags & 2) {
            rocket->lean = 0x1000;
        }
    }
    return rocket;
}
