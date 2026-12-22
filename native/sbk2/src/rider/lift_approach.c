/* The way to the lift at the end of a lap: the rider stops where the lift takes
 * it and turns to face it. */
#include "ride.h"

enum { ANIM_RIDE = 0, ANIM_CROUCH = 3, ANIM_TURN_ROUND = 6 };

extern s32 (*lift_parts[])(Player *);
extern s32 (*lift_steps[])(Player *);

/* Falls to the ground on the spot, and comes nearer to the lift by a quarter of the way in each step. */
static void LiftDraw(Player *p, const CourseFacts *lift) {
    p->speed.x = 0;
    p->speed.z = 0;
    p->speed.y -= TickPart(FALL);
    p->place.x += StepLoss(lift->end_x - p->place.x, 2);
    p->place.z += StepLoss(lift->end_z - p->place.z, 2);
    RiderMove(p);
    BodyStraighten(p);
}

/*
 * @routine 820B65C8 LiftRun
 * WHAT IT DOES: Runs a rider that takes the lift.
 * HOW: Each part of it has its routine.
 * Entry: the rider. Exit: true when the new step is to run in this step too.
 */
s32 LiftRun(Player *p) {
    return lift_parts[p->rider_state_kind](p);
}

/*
 * @routine 820B65F8 LiftTakeRider
 * WHAT IT DOES: Gives a rider over to the lift.
 * HOW: Sets the state for it and starts its parts over.
 * Entry: the rider. Exit: nothing.
 */
void LiftTakeRider(Player *p) {
    p->rider_state = STATE_LIFT;
    p->rider_state_kind = 0;
    p->rider_state_step = 0;
    p->rider_state_part = 0;
}

/*
 * @routine 820B6610 LiftApproachRun
 * WHAT IT DOES: Takes a rider to the place where the lift takes it.
 * HOW: Each step has its routine.
 * Entry: the rider. Exit: true when the new step is to run in this step too.
 */
s32 LiftApproachRun(Player *p) {
    return lift_steps[p->rider_state_step](p);
}

/*
 * @routine 820B6640 LiftApproachBegin
 * WHAT IT DOES: Begins the way to the lift.
 * HOW: Ten steps; nothing touches the rider from now on. One that goes backwards turns round on its board meanwhile.
 * Entry: the rider. Exit: 1, go on at once.
 */
s32 LiftApproachBegin(Player *p) {
    p->state_wait = 10;
    p->rider_flags |= ON_LIFT;
    if (p->rider_flags & BACKWARDS) {
        p->rider_state_part = 1;
        p->rider_flags &= ~BACKWARDS;
    }
    p->rider_state_step++;
    return 1;
}

/*
 * @routine 820B6688 LiftApproach
 * WHAT IT DOES: Brings a rider to the lift.
 * HOW: A quarter of what is left of the way in each step, and the turn shared out so that it is done with the last.
 * Entry: the rider. Exit: 0.
 */
s32 LiftApproach(Player *p) {
    Vec3i at;
    Race *race;
    const CourseFacts *lift;
    s16 turn;

    race = SceneMemory();
    lift = CourseFactsFind(race->course);
    turn = lift->end_turn + GroundChainEnd(&race->ground, &at) + HALF_TURN;
    p->turn += TurnShort(turn - p->turn) / (p->state_wait * tick_rate - tick_part);
    LiftDraw(p, lift);
    if (p->rider_state_part != 0) {
        if (RiderMoveOnce(p, ANIM_TURN_ROUND)) {
            p->rider_state_part = 0;
        }
    } else {
        RiderMoveRepeat(p, ANIM_RIDE);
    }
    if (TickLast()) {
        p->state_wait--;
        if (p->state_wait == 0) {
            p->rider_state_step++;
        }
    }
    return 0;
}

/*
 * @routine 820B67E4 LiftCrouch
 * WHAT IT DOES: Lets a rider crouch in front of the lift.
 * HOW: It still comes closer until the motion is over.
 * Entry: the rider. Exit: 0.
 */
s32 LiftCrouch(Player *p) {
    Race *race;

    race = SceneMemory();
    LiftDraw(p, CourseFactsFind(race->course));
    if (RiderMoveOnce(p, ANIM_CROUCH)) {
        p->rider_state_part = 0;
        p->rider_state_step++;
    }
    return 0;
}
