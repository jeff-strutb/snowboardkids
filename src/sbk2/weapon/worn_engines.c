/* What a rider wears for a time: the fan and the rocket. Each grows on the rider's back, runs with a counter of the rider and falls
 * off when that is spent. */
#include "sbk2.h"

/* a view of the frame: what part of the screen it covers and what is drawn into it */
typedef struct View {
    s32 pad000[0x76];
} View; /* 0x1D8 */

/* the memory of the race's scene */
typedef struct Race {
    /* 0x00 */ View *screen;       /* the whole screen */
    /* 0x04 */ View *panels;       /* one view for each person playing: the display, */
    /* 0x08 */ View *worlds;       /* the course, */
    /* 0x0C */ View *skies;        /* and what lies behind it */
    /* 0x10 */ Player *players;
    /* 0x14 */ u8 *snapshots;      /* the demo's riders as they were at its cuts */
    /* 0x18 */ void *pad18;
    /* 0x1C */ void *pad1C;
    /* 0x20 */ void *pad20;
    /* 0x24 */ s32 pad24;
    /* 0x28 */ u8 *pad28;
    /* 0x2C */ s32 targets;
    /* 0x30 */ void *ground[5];
    /* 0x44 */ u8 *pad44;
    /* 0x48 */ u8 *pad48;
    /* 0x4C */ s32 timer;
    /* 0x50 */ u32 frame;
    /* 0x54 */ s32 pad54;
    /* 0x58 */ s16 pad58;
    /* 0x5A */ u8 targets_hit;
    /* 0x5B */ u8 pad5B;
    /* 0x5C */ u8 course;
    /* 0x5D */ u8 view_count;
    /* 0x5E */ u8 rider_count;
    /* 0x5F */ u8 human_count;
    /* 0x60 */ u8 pad60;
    /* 0x61 */ u8 demo_ends;
    /* 0x62 */ u8 pad62;
    /* 0x63 */ u8 pad63;
    /* 0x64 */ u8 order[4];
    /* 0x68 */ u8 pad68[0xC];
    /* 0x74 */ u8 last_lap;
    /* 0x75 */ u8 pad75;
    /* 0x76 */ u8 paused;
    /* 0x77 */ u8 choice;
    /* 0x78 */ s8 pad78;
    /* 0x79 */ u8 waiting;
    /* 0x7A */ u8 mode;
    /* 0x7B */ u8 over;
    /* 0x7C */ u8 results;
    /* 0x7D */ u8 lost;
    /* 0x7E */ u8 pad7E;
    /* 0x7F */ u8 demo;
    /* 0x80 */ u8 pad80[2];
    /* 0x82 */ u8 snapshot;
    /* 0x83 */ u8 pad83;
    /* 0x84 */ u8 pad84;
    /* 0x85 */ u8 shot;
    /* 0x86 */ u8 boss;
    /* 0x87 */ u8 pad87;
} Race; /* 0x88 */

/* what a model is drawn from: its lists, one for each of the passes */
typedef struct ModelParts {
    /* 0x0 */ void *unk0;
    /* 0x4 */ void *solid;
    /* 0x8 */ void *clear;
    /* 0xC */ void *overlay;
} ModelParts; /* 0x10 */

/* a model that stands in the course */
typedef struct Model {
    /* 0x00 */ Xform place;
    /* 0x20 */ ModelParts *parts;
    /* 0x24 */ void *lists;
    /* 0x28 */ void *textures;
    /* 0x2C */ s32 more_pictures;
    /* 0x30 */ s32 pad30;
    /* 0x34 */ u8 pad34[7];
    /* 0x3B */ u8 alpha;
} Model; /* 0x3C */

enum { FULL_SIZE = 0x2000, REACHED_GOAL = 0x80000 };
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

extern ModelParts worn_fan_body_lists, worn_fan_blade_lists, worn_rocket_lists, worn_rocket_flame_odd, worn_rocket_flame_even;
extern Xform unturned_place; /* scratch */
extern Xform turn_scratch;
extern s32 frame_made;   /* the game's frames */

void *TaskStart();
void TaskSetStep();
void TaskRunStep();
void TaskSetEnd();
void TaskEnd(void);
void *CommonLoadPlainFile();
void *CommonLoadPackedFile();
void SeenModelShow();
void TurnY(void *turn, u16 angle);
void TurnZ(void *turn, u16 angle);
void TurnScale(void *turn, s16 x, s16 y, s16 z);
void XformJoin();
void WornFanCarry(WornFan *fan);
void WornFanFallOff(WornFan *fan);
void WornFanFree(WornFan *fan);
void WornRocketCarry(WornRocket *rocket);
void WornRocketFallOff(WornRocket *rocket);
void WornRocketFree(WornRocket *rocket);

/*
 * @routine 80043018 WornFanInit
 * WHAT IT DOES: Starts the fan.
 * HOW: Loads the body and the blades, which share their files; it grows from 0x200.
 * Entry: its work. Exit: nothing.
 */
void WornFanInit(WornFan *fan) {
    SceneMemory();
    fan->body.parts = &worn_fan_body_lists;
    fan->body.lists = CommonLoadPlainFile();
    fan->body.textures = CommonLoadPackedFile();
    fan->body.more_pictures = 0;
    fan->blades.parts = &worn_fan_blade_lists;
    fan->blades.lists = fan->body.lists;
    fan->blades.textures = fan->body.textures;
    fan->blades.more_pictures = 0;
    fan->size = 0x200;
    TaskSetEnd(WornFanFree);
    TaskRunStep(WornFanCarry);
}

/*
 * @routine 8004309C WornFanCarry
 * WHAT IT DOES: Keeps the fan on the rider's back.
 * HOW: Follows a part of the figure and turns the blades by 0x300 a frame. helper_time is its time, which the goal ends; on one board it never runs out. When it is spent back_helper is cleared and the fan falls.
 * Entry: its work. Exit: nothing.
 */
void WornFanCarry(WornFan *fan) {
    Race *race;
    Xform hang;
    s32 i;

    race = SceneMemory();
    TurnY(&turn_scratch, fan->lean);
    XformJoin(&turn_scratch, (u8 *)fan->rider + 0x3F8, &fan->body.place);
    TurnScale(&fan->body.place, fan->size, fan->size, fan->size);
    fan->turn += 0x300;
    TurnZ(&hang, fan->turn);
    hang.t.x = 0;
    hang.t.y = 0xBB333;
    hang.t.z = -0x160000;
    XformJoin(&hang, &fan->body.place, &fan->blades.place);
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &fan->body);
        SeenModelShow(i, &fan->blades);
    }
    if (fan->rider->rider_flags & REACHED_GOAL) {
        fan->rider->helper_time = 0;
    }
    if (fan->rider->helper_time != 0) {
        if (race->paused == 0) {
            fan->rider->helper_time--;
            if (fan->rider->helper_time == 0 && fan->rider->board == BOARD_ENDLESS_FAN) {
                fan->rider->helper_time++;
            }
            if (fan->size != FULL_SIZE) {
                fan->size += 0x200;
            }
        }
    } else {
        fan->rider->back_helper = 0;
        fan->fall = 0x40000;
        TaskSetStep(WornFanFallOff);
    }
}

/*
 * @routine 8004320C WornFanFallOff
 * WHAT IT DOES: Lets the fan fall off.
 * HOW: Up a little first, then down, faster and faster, until its speed is 8 units a frame. The blades stand still.
 * Entry: its work. Exit: nothing.
 */
void WornFanFallOff(WornFan *fan) {
    Xform hang;
    s32 i;

    if (((Race *)SceneMemory())->paused == 0) {
        fan->fall += -0x8000;
        if (fan->fall <= -0x80000) {
            TaskEnd();
        }
        fan->body.place.t.y += fan->fall;
        TurnZ(&hang, fan->turn);
        hang.t.x = 0;
        hang.t.y = 0xBB333;
        hang.t.z = -0x160000;
        XformJoin(&hang, &fan->body.place, &fan->blades.place);
    }
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &fan->body);
        SeenModelShow(i, &fan->blades);
    }
}

/*
 * @routine 800432D8 WornFanFree
 * WHAT IT DOES: Gives the fan's files back when it ends.
 * HOW: The lists and the textures.
 * Entry: its work. Exit: nothing.
 */
void WornFanFree(WornFan *fan) {
    fan->body.lists = BlockFree(fan->body.lists);
    fan->body.textures = BlockFree(fan->body.textures);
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
    SceneMemory();
    rocket->body.parts = &worn_rocket_lists;
    rocket->body.lists = CommonLoadPlainFile();
    rocket->body.textures = CommonLoadPackedFile();
    rocket->body.more_pictures = 0;
    rocket->flame.lists = rocket->body.lists;
    rocket->flame.textures = rocket->body.textures;
    rocket->flame.more_pictures = 0;
    rocket->size = 0x200;
    TaskSetEnd(WornRocketFree);
    TaskRunStep(WornRocketCarry);
}

/*
 * @routine 800433EC WornRocketCarry
 * WHAT IT DOES: Keeps the rocket on the rider's back.
 * HOW: As the fan, but its time starts when it is at full size, where its flame comes on (2 more in back_helper) in one of two pictures. With 3 in ground_kind at least 60 frames are left.
 * Entry: its work. Exit: nothing.
 */
void WornRocketCarry(WornRocket *rocket) {
    Race *race;
    s32 spare[8]; /* never used */
    s32 i;

    race = SceneMemory();
    TurnY(&turn_scratch, rocket->lean);
    XformJoin(&turn_scratch, (u8 *)rocket->rider + 0x3F8, &rocket->body.place);
    TurnScale(&rocket->body.place, rocket->size, rocket->size, rocket->size);
    unturned_place.t.x = 0;
    unturned_place.t.y = 0x9CCCC;
    unturned_place.t.z = -0x1BB333;
    XformJoin(&unturned_place, &rocket->body.place, &rocket->flame.place);
    if (frame_made & 1) {
        rocket->flame.parts = &worn_rocket_flame_odd;
    } else {
        rocket->flame.parts = &worn_rocket_flame_even;
    }
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &rocket->body);
        if (rocket->size == FULL_SIZE) {
            SeenModelShow(i, &rocket->flame);
        }
    }
    if (rocket->rider->ground_kind == 3 && rocket->rider->helper_time != 0) {
        if (rocket->rider->helper_time < 60) {
            rocket->rider->helper_time = 60;
        }
    }
    if (rocket->rider->rider_flags & REACHED_GOAL) {
        rocket->rider->helper_time = 0;
    }
    if (rocket->rider->helper_time != 0) {
        if (race->paused == 0) {
            if (rocket->size == FULL_SIZE) {
                rocket->rider->helper_time--;
                if (rocket->rider->helper_time == 0 && rocket->rider->board == BOARD_ENDLESS_ROCKET) {
                    rocket->rider->helper_time++;
                }
            } else {
                rocket->size += 0x200;
                if (rocket->size == FULL_SIZE) {
                    rocket->rider->back_helper += 2;
                }
            }
        }
    } else {
        rocket->rider->back_helper = 0;
        rocket->fall = 0x40000;
        TaskSetStep(WornRocketFallOff);
    }
}

/*
 * @routine 800435F0 WornRocketFallOff
 * WHAT IT DOES: Lets the rocket fall off.
 * HOW: Up a little first, then down, faster and faster, until its speed is 8 units a frame.
 * Entry: its work. Exit: nothing.
 */
void WornRocketFallOff(WornRocket *rocket) {
    s32 i;
    s32 spare[8]; /* never used */

    if (((Race *)SceneMemory())->paused == 0) {
        rocket->fall += -0x8000;
        if (rocket->fall <= -0x80000) {
            TaskEnd();
        }
        rocket->body.place.t.y += rocket->fall;
    }
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &rocket->body);
    }
}

/*
 * @routine 8004367C WornRocketFree
 * WHAT IT DOES: Gives the rocket's files back when it ends.
 * HOW: The lists and the textures.
 * Entry: its work. Exit: nothing.
 */
void WornRocketFree(WornRocket *rocket) {
    rocket->body.lists = BlockFree(rocket->body.lists);
    rocket->body.textures = BlockFree(rocket->body.textures);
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
