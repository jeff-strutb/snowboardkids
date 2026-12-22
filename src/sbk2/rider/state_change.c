/* What every state of a rider is made of: going to another state, and the
 * steps that move the rider at the end of a frame. */
#include "sbk2.h"

/* what lies ready for a race; only the pushes are used here */
typedef struct RaceData {
    /* 0x000 */ u8 pad000[0xB4];
    /* 0x0B4 */ Vec3i push[4];     /* what a boost adds to the speed in a frame */
    /* 0x0E4 */ Vec3i in_front;    /* from a rider to where the stars of a blow are shown */
    /* 0x0F0 */ u8 pad0F0[0xE4];
    /* 0x1D4 */ Vec3i ground_push[2]; /* as push, on the third kind of ground */
} RaceData;

typedef struct Ground { void *parts[5]; } Ground;

/* the memory of the race's scene */
typedef struct Race {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *players;
    /* 0x14 */ u8 pad14[0x18];
    /* 0x2C */ s32 pad2C;
    /* 0x30 */ Ground ground;
    /* 0x44 */ u8 *pad44;
    /* 0x48 */ RaceData *data;
    /* 0x4C */ u8 pad4C[0xE];
    /* 0x5A */ u8 targets_hit;
    /* 0x5B */ u8 pad5B;
    /* 0x5C */ u8 course;
    /* 0x5D */ u8 view_count;
    /* 0x5E */ u8 rider_count;
    /* 0x5F */ u8 pad5F[4];
    /* 0x63 */ u8 lift;            /* counts down while a rider keeps the lift */
    /* 0x64 */ u8 order[4];        /* the riders by place */
    /* 0x68 */ u8 pad68[0xC];
    /* 0x74 */ u8 last_lap;
    /* 0x75 */ u8 pad75;
    /* 0x76 */ u8 paused;
    /* 0x77 */ u8 pad77[2];
    /* 0x79 */ u8 waiting;         /* the start signal is not out yet */
    /* 0x7A */ u8 mode;
    /* 0x7B */ u8 over;
    /* 0x7C */ u8 pad7C;
    /* 0x7D */ u8 lost;
} Race;

enum {
    MODE_RACE = 0, MODE_BOSS_7 = 1, MODE_BOSS_3 = 2, MODE_BOSS_11 = 3, MODE_COINS = 4, MODE_SHOTS = 5,
    MODE_TRICKS = 6, MODE_VERSUS = 8, MODE_LESSON = 9, MODE_DEMO = 0xA, MODE_INTRO = 0xB
};

/* back_helper: a boost starts with a push of one frame and goes on without */
enum {
    BOOST_1 = 1, BOOST_2 = 2, BOOST_3_START = 5, BOOST_4_START = 6, BOOST_3 = 7, BOOST_4 = 8
};
enum { GROUND_WITH_OWN_PUSH = 3 }; /* ground_kind */

#define RIDER_TURN(p) ((Xform *)((u8 *)(p) + 0x9F0)) /* all the rider's turns in one */

void RiderSpeedLimit(Player *p);
void PointTurn(Vec3i *from, Xform *turn, Vec3i *to);

/*
 * @routine 820B00C0 RiderSetState
 * WHAT IT DOES: Puts a rider into another state.
 * HOW: Sets the state and starts its parts and steps over.
 * Entry: the rider, the state. Exit: nothing.
 */
void RiderSetState(Player *p, s32 state) {
    p->rider_state = state;
    p->rider_state_kind = 0;
    p->rider_state_step = 0;
    p->rider_state_part = 0;
}

/*
 * @routine 820B00D4 RiderSetPart
 * WHAT IT DOES: Goes to another part of a rider's state.
 * HOW: Sets the part and starts its steps over.
 * Entry: the rider, the part. Exit: nothing.
 */
void RiderSetPart(Player *p, s32 part) {
    p->rider_state_kind = part;
    p->rider_state_step = 0;
    p->rider_state_part = 0;
}

/*
 * @routine 820B00E4 RiderRideOn
 * WHAT IT DOES: Lets a rider ride on.
 * HOW: Sets the riding state and starts it over.
 * Entry: the rider. Exit: nothing.
 */
void RiderRideOn(Player *p) {
    p->rider_state = 1;
    p->rider_state_kind = 0;
    p->rider_state_step = 0;
    p->rider_state_part = 0;
}

/*
 * @routine 820B00FC RiderMoveBoosted
 * WHAT IT DOES: Moves a rider by its speed, with the push of a boost.
 * HOW: The kind of boost picks the push, which is turned the rider's way and added to the speed. Two kinds push
 *   harder in their first frame. Then the ground has its say, and the speed is added to the place.
 * Entry: the rider. Exit: nothing.
 */
void RiderMoveBoosted(Player *p) {
    Vec3i push;
    Race *race;

    race = SceneMemory();
    switch (p->back_helper) {
    case BOOST_1:
    case BOOST_3:
        if (p->ground_kind == GROUND_WITH_OWN_PUSH) {
            PointTurn(&race->data->ground_push[0], RIDER_TURN(p), &push);
        } else {
            PointTurn(&race->data->push[0], RIDER_TURN(p), &push);
        }
        p->speed_x += push.x;
        p->speed_y += push.y;
        p->speed_z += push.z;
        break;
    case BOOST_2:
    case BOOST_4:
        if (p->ground_kind == GROUND_WITH_OWN_PUSH) {
            PointTurn(&race->data->ground_push[1], RIDER_TURN(p), &push);
        } else {
            PointTurn(&race->data->push[1], RIDER_TURN(p), &push);
        }
        p->speed_x += push.x;
        p->speed_y += push.y;
        p->speed_z += push.z;
        break;
    case BOOST_3_START:
        PointTurn(&race->data->push[2], RIDER_TURN(p), &push);
        p->speed_x += push.x;
        p->speed_y += push.y;
        p->speed_z += push.z;
        p->back_helper = BOOST_3;
        break;
    case BOOST_4_START:
        PointTurn(&race->data->push[3], RIDER_TURN(p), &push);
        p->speed_x += push.x;
        p->speed_y += push.y;
        p->speed_z += push.z;
        p->back_helper = BOOST_4;
        break;
    }
    RiderSpeedLimit(p);
    p->place_x += p->speed_x;
    p->place_y += p->speed_y;
    p->place_z += p->speed_z;
}

/*
 * @routine 820B02AC RiderMove
 * WHAT IT DOES: Moves a rider by its speed.
 * HOW: As RiderMoveBoosted, without the boost.
 * Entry: the rider. Exit: nothing.
 */
void RiderMove(Player *p) {
    RiderSpeedLimit(p);
    p->place_x += p->speed_x;
    p->place_y += p->speed_y;
    p->place_z += p->speed_z;
}

/*
 * @routine 820B0300 RiderMoveFreely
 * WHAT IT DOES: Moves a rider by its speed and nothing else.
 * HOW: Adds the speed to the place; the ground is not asked.
 * Entry: the rider. Exit: nothing.
 */
void RiderMoveFreely(Player *p) {
    p->place_x += p->speed_x;
    p->place_y += p->speed_y;
    p->place_z += p->speed_z;
}
