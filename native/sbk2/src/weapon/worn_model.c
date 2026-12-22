/* The third thing a rider wears for a time, besides the fan and the rocket: one
 * model on the back that changes its looks. */
#include "sbk2.h"

enum { FULL_SIZE = 0x2000, FIRST_SIZE = 0x200, REACHED_GOAL = 0x80000 };
enum { BOARD_ENDLESS_ROCKET = 0x11 }; /* the board on which it never ends */

/* the one of a single model that changes its looks */
typedef struct WornModel {
    /* 0x00 */ Model body;
    /* 0x3C */ Player *rider;
    /* 0x40 */ s32 fall;
    /* 0x44 */ s16 lean;
    /* 0x46 */ s16 size;
} WornModel;

extern ModelLists worn_model_look_one, worn_model_look_two;
extern Xform turn_scratch;
extern u16 frame_counter;   /* counts the steps */

/* Lets a worn thing fall for a tick, up a little first, then down, faster and faster, and ends it
 * when its speed is 8 units a step. */
void WornThingFall(Model *body, s32 *fall) {
    if (TickWhole()) {
        *fall -= 0x8000;
    }
    if (TickLast() && *fall <= -0x80000) {
        TaskEnd();
    }
    body->at.t.y += TickPart(*fall);
}

/* Puts a worn thing on its rider's back, as large as it has grown. */
void WornThingPlace(Model *body, Player *rider, s16 lean, s16 size) {
    TurnY(&turn_scratch, lean);
    XformJoin(&turn_scratch, &rider->parts[BODY_BOARD].at, &body->at);
    TurnScale(&body->at, size, size, size);
}

/*
 * @routine 80043DC0 WornModelInit
 * WHAT IT DOES: Starts the third thing that is worn.
 * HOW: Loads its model; it grows from 0x200.
 * Entry: its work. Exit: nothing.
 */
void WornModelInit(WornModel *worn) {
    EffectModelLoad(&worn->body, &worn_model_look_one);
    worn->size = FIRST_SIZE;
    TaskSetEnd(WornModelFree);
    TaskRunStep(WornModelCarry);
}

/*
 * @routine 80043E24 WornModelCarry
 * WHAT IT DOES: Keeps the third thing on the rider's back.
 * HOW: As the fan, with long_helper_time as its time and long_helper as its mark. Its looks change every four steps; its sound is heard once.
 * Entry: its work. Exit: nothing.
 */
void WornModelCarry(WornModel *worn) {
    Race *race;
    Player *rider;
    s32 fresh;

    race = SceneMemory();
    rider = worn->rider;
    fresh = worn->size == FIRST_SIZE;
    if (worn->size != FULL_SIZE) {
        worn->size = EffectSizeGrow(worn->size, 0x200);
    }
    WornThingPlace(&worn->body, rider, worn->lean, worn->size);
    if (fresh) {
        SoundAt(&worn->body.at.t, 0x1D);
    }
    if (frame_counter & 4) {
        worn->body.lists = &worn_model_look_one;
    } else {
        worn->body.lists = &worn_model_look_two;
    }
    EffectModelShow(&worn->body);
    if (rider->rider_flags & REACHED_GOAL) {
        rider->long_helper_time = 0;
    }
    if (rider->long_helper_time != 0) {
        if (race->paused == 0 && TickLast()) {
            rider->long_helper_time--;
            if (rider->long_helper_time == 0 && rider->board == BOARD_ENDLESS_ROCKET) {
                rider->long_helper_time++;
            }
        }
    } else {
        rider->long_helper = 0;
        worn->fall = 0x40000;
        TaskSetStep(WornModelFallOff);
    }
}

/*
 * @routine 80043F8C WornModelFallOff
 * WHAT IT DOES: Lets the third thing fall off.
 * HOW: Up a little first, then down, faster and faster, until its speed is 8 units a step.
 * Entry: its work. Exit: nothing.
 */
void WornModelFallOff(WornModel *worn) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        WornThingFall(&worn->body, &worn->fall);
    }
    EffectModelShow(&worn->body);
}

/*
 * @routine 80044018 WornModelFree
 * WHAT IT DOES: Gives the third thing's files back when it ends.
 * HOW: The lists and the textures.
 * Entry: its work. Exit: nothing.
 */
void WornModelFree(WornModel *worn) {
    EffectModelFree(&worn->body);
}

/*
 * @routine 80044050 WornModelMake
 * WHAT IT DOES: Puts the third thing on a rider's back.
 * HOW: A task of kind 0. It leans by 0x1000 for a rider who stands the other way round (2 in rider_flags).
 * Entry: the rider. Exit: its work, or NULL.
 */
WornModel *WornModelMake(Player *rider) {
    WornModel *worn;

    worn = TaskStart(WornModelInit, 0, 0, 0xC8);
    if (worn != NULL) {
        worn->rider = rider;
        worn->lean = 0;
        if (rider->rider_flags & 2) {
            worn->lean = 0x1000;
        }
    }
    return worn;
}
