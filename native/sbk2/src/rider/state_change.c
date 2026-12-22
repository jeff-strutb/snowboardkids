/* What every state of a rider is made of: going to another state, and the
 * routines that move the rider. */
#include "ride.h"

/* back_helper: a boost starts with a push of one step and goes on without */
enum {
    BOOST_1 = 1, BOOST_2 = 2, BOOST_3_START = 5, BOOST_4_START = 6, BOOST_3 = 7, BOOST_4 = 8
};
enum { GROUND_WITH_OWN_PUSH = 3 }; /* ground_kind */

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
    RiderSetState(p, STATE_RIDE);
}

/*
 * @routine 820B00FC RiderMoveBoosted
 * WHAT IT DOES: Moves a rider by its speed, with the push of a boost.
 * HOW: The kind of boost picks the push, which is turned the rider's way and added to the speed, a tick's part of it. Two kinds
 *   push harder in their first step, all at once. Then the top speed has its say, and the speed is added to the place.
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
            PointTurn(&race->spots[SPOT_PUSH_ON_GROUND_3], &p->stance, &push);
        } else {
            PointTurn(&race->spots[SPOT_PUSH], &p->stance, &push);
        }
        p->speed.x += TickPart(push.x);
        p->speed.y += TickPart(push.y);
        p->speed.z += TickPart(push.z);
        break;
    case BOOST_2:
    case BOOST_4:
        if (p->ground_kind == GROUND_WITH_OWN_PUSH) {
            PointTurn(&race->spots[SPOT_PUSH_ON_GROUND_3 + 1], &p->stance, &push);
        } else {
            PointTurn(&race->spots[SPOT_PUSH + 1], &p->stance, &push);
        }
        p->speed.x += TickPart(push.x);
        p->speed.y += TickPart(push.y);
        p->speed.z += TickPart(push.z);
        break;
    case BOOST_3_START:
        if (TickWhole()) {
            PointTurn(&race->spots[SPOT_PUSH + 2], &p->stance, &push);
            p->speed.x += push.x;
            p->speed.y += push.y;
            p->speed.z += push.z;
            p->back_helper = BOOST_3;
        }
        break;
    case BOOST_4_START:
        if (TickWhole()) {
            PointTurn(&race->spots[SPOT_PUSH + 3], &p->stance, &push);
            p->speed.x += push.x;
            p->speed.y += push.y;
            p->speed.z += push.z;
            p->back_helper = BOOST_4;
        }
        break;
    }
    RiderSpeedLimit(p);
    RiderMoveFreely(p);
}

/*
 * @routine 820B02AC RiderMove
 * WHAT IT DOES: Moves a rider by its speed.
 * HOW: As RiderMoveBoosted, without the boost.
 * Entry: the rider. Exit: nothing.
 */
void RiderMove(Player *p) {
    RiderSpeedLimit(p);
    RiderMoveFreely(p);
}

/*
 * @routine 820B0300 RiderMoveFreely
 * WHAT IT DOES: Moves a rider by its speed and nothing else.
 * HOW: Adds this tick's part of the speed to the place; the top speed is not asked.
 * Entry: the rider. Exit: nothing.
 */
void RiderMoveFreely(Player *p) {
    p->place.x += TickPart(p->speed.x);
    p->place.y += TickPart(p->speed.y);
    p->place.z += TickPart(p->speed.z);
}
