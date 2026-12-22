/* Turning round on the board, landing, and the jump up to the choice of a
 * trick. The first and the last go in steps, each with its routine. */
#include "ride.h"

enum { NO_TRICK = -1 };           /* next_spin */
enum { JUMP_FULL = 0x10000 };     /* state_wait while the rider crouches for a jump */
enum { ANIM_LEAN_BACK = 1, ANIM_LEAN_AHEAD = 2, ANIM_CROUCH = 3, ANIM_LAND = 5, ANIM_TURN_ROUND = 6 };
enum { SOUND_LAND_GROUND_3 = 0xF, SOUND_LAND = 0x25, SOUND_LAND_GROUND_7 = 0x29 };

extern s32 (*turn_round_steps[])(Player *);
extern s32 (*jump_steps[])(Player *);
extern Vec3i jump_push;           /* the push of a jump, before it is turned the rider's way */

/* What takes a rider on the ground out of what he does there: a wall, the lift, no ground.
 * Asked in the first tick of a step only. */
static s32 GroundLeft(Player *p) {
    if (!TickWhole()) {
        return 0;
    }
    if (p->rider_flags & ON_WALL) {
        RiderSetPart(p, RIDE_ON_WALL);
        return 1;
    }
    if (GoalReachLap(p)) {
        LiftTakeRider(p);
        return 1;
    }
    if (p->rider_flags & AIRBORNE) {
        p->speed.y -= FallLead(p->gravity);
        RiderSetPart(p, RIDE_IN_AIR);
        return 1;
    }
    return 0;
}

/* Rides on without steering. Gives back the speed along the board. */
static s32 RideStraight(Player *p) {
    s32 along;

    p->speed.y -= TickPart(p->gravity);
    BodyStraighten(p);
    along = BoardFriction(p, 0x200, 0x200, p->friction_across);
    RiderMoveBoosted(p);
    return along;
}

/*
 * @routine 820B1FCC TurnRoundRun
 * WHAT IT DOES: Turns a rider round on its board, so that the other end is ahead.
 * HOW: Each step has its routine.
 * Entry: the rider. Exit: true when the new step is to run in this step too.
 */
s32 TurnRoundRun(Player *p) {
    return turn_round_steps[p->rider_state_step](p);
}

/*
 * @routine 820B1FFC TurnRoundBegin
 * WHAT IT DOES: Begins the turn round.
 * HOW: Two steps of straightening out come first.
 * Entry: the rider. Exit: 1, go on at once.
 */
s32 TurnRoundBegin(Player *p) {
    p->state_wait = 2;
    p->rider_state_step++;
    return 1;
}

/*
 * @routine 820B2018 TurnRoundStraighten
 * WHAT IT DOES: Straightens a rider out before it turns round.
 * HOW: Rides on without steering for the steps that were set.
 * Entry: the rider. Exit: true when another part is to run in this step.
 */
s32 TurnRoundStraighten(Player *p) {
    s16 lean;

    if (GroundLeft(p)) {
        return 1;
    }
    RideStraight(p);
    lean = p->roll;
    if (lean >= 0) {
        if (lean > 0x400) {
            lean = 0x400;
        }
        RiderMovePart(p, ANIM_LEAN_AHEAD, lean / 2);
    } else {
        lean = -lean;
        if (lean > 0x400) {
            lean = 0x400;
        }
        RiderMovePart(p, ANIM_LEAN_BACK, lean / 2);
    }
    if (TickLast()) {
        p->state_wait--;
        if (p->state_wait == 0) {
            p->rider_state_step++;
        }
    }
    ItemUseUpdate(p);
    return 0;
}

/*
 * @routine 820B214C TurnRoundSwap
 * WHAT IT DOES: Makes the other end of the board the one that is ahead.
 * HOW: Changes the mark over; the motion that shows it comes next.
 * Entry: the rider. Exit: 1, go on at once.
 */
s32 TurnRoundSwap(Player *p) {
    p->rider_state_step++;
    if (p->rider_flags & BACKWARDS) {
        p->rider_flags &= ~BACKWARDS;
    } else {
        p->rider_flags |= BACKWARDS;
    }
    return 1;
}

/*
 * @routine 820B217C TurnRoundShow
 * WHAT IT DOES: Shows the turn round.
 * HOW: Rides on without steering till the motion is over. The next turn round has to wait six steps.
 * Entry: the rider. Exit: true when another part is to run in this step.
 */
s32 TurnRoundShow(Player *p) {
    if (GroundLeft(p)) {
        return 1;
    }
    RideStraight(p);
    if (RiderMoveOnce(p, ANIM_TURN_ROUND)) {
        p->turn_round_wait = 6;
        RiderSetPart(p, RIDE_ON_SNOW);
    }
    ItemUseUpdate(p);
    return 0;
}

/*
 * @routine 820B2254 RideLand
 * WHAT IT DOES: Lands a rider after a while in the air.
 * HOW: The first step shakes the controller and makes the sound of the ground it lands on, on one kind with a splash. The motion of
 *   landing follows without steering. What cuts it short makes the plain sound and the shake as well.
 * Entry: the rider. Exit: true when another part is to run in this step.
 */
s32 RideLand(Player *p) {
    if (GroundLeft(p)) {
        RumbleStart(p, 0);
        SoundAt(&p->place, SOUND_LAND);
        return 1;
    }
    RideStraight(p);
    if (p->rider_state_step == 0) {
        p->rider_state_step++;
        RumbleStart(p, 0);
        if ((p->ground_tint & 0xF) == 7) {
            SoundAt(&p->place, SOUND_LAND_GROUND_7);
        }
        if ((p->ground_tint & 0xF) == 3) {
            RiderRingMakeLight(p);
            SoundAt(&p->place, SOUND_LAND_GROUND_3);
        } else {
            SoundAt(&p->place, SOUND_LAND);
        }
    }
    if (RiderMoveOnce(p, ANIM_LAND)) {
        RiderSetPart(p, RIDE_ON_SNOW);
    }
    ItemUseUpdate(p);
    return 0;
}

/*
 * @routine 820B23AC JumpRun
 * WHAT IT DOES: Takes a rider through a jump and the tricks in it.
 * HOW: Each step has its routine.
 * Entry: the rider. Exit: true when the new step is to run in this step too.
 */
s32 JumpRun(Player *p) {
    return jump_steps[p->rider_state_step](p);
}

/*
 * @routine 820B23DC JumpBegin
 * WHAT IT DOES: Begins a jump.
 * HOW: Puts the board's tilt into the heading, forgets the last trick and gives the crouch four steps at least.
 * Entry: the rider. Exit: 1, go on at once.
 */
s32 JumpBegin(Player *p) {
    p->state_wait = 4;
    p->rider_state_step++;
    p->turn += p->board_tilt;
    p->board_tilt = 0;
    RiderNothing();
    p->jump_spin_count = 0;
    p->next_spin = NO_TRICK;
    return 1;
}

/*
 * @routine 820B243C JumpCrouch
 * WHAT IT DOES: Lets a rider crouch for a jump.
 * HOW: Notes whether A was let go; the jump comes when the steps are over. The stick is read for a trick, but the answer
 *   is thrown away.
 * Entry: the rider. Exit: true when another part is to run in this step.
 */
s32 JumpCrouch(Player *p) {
    s32 along;

    if (GroundLeft(p)) {
        return 1;
    }
    along = RideStraight(p);
    RiderMoveOnce(p, ANIM_CROUCH);
    if (TickLast()) {
        if (!(p->buttons_held & BUTTON_A)) {
            p->rider_state_part = 1;
        }
        RiderTrickDirection(p);
        p->state_wait--;
        if (p->state_wait == 0) {
            p->rider_state_step++;
        }
        if (RideMustTurnRound(p, along)) {
            RiderSetPart(p, RIDE_TURN_ROUND);
        }
    }
    ItemUseUpdate(p);
    return 0;
}

/*
 * @routine 820B255C JumpGather
 * WHAT IT DOES: Gathers strength for a jump while A is held.
 * HOW: The strength grows each step up to its full amount. Letting go starts the jump; only from a full one does the stick pick
 *   a trick. A computer rider that wants a trick has full strength at once.
 * Entry: the rider. Exit: true when another part is to run in this step.
 */
s32 JumpGather(Player *p) {
    s32 along;

    if (GroundLeft(p)) {
        return 1;
    }
    along = RideStraight(p);
    RiderMoveOnce(p, ANIM_CROUCH);
    if (TickLast()) {
        if (!(p->buttons_held & BUTTON_A)) {
            if (p->is_computer != 0 && p->computer_trick != 0) {
                p->state_wait = JUMP_FULL;
            }
            p->rider_state_part = 1;
            if (p->state_wait >= JUMP_FULL) {
                p->next_spin = RiderTrickDirection(p);
            }
        } else {
            RiderTrickDirection(p);
            if (p->state_wait < JUMP_FULL) {
                p->state_wait += 0x4000;
            }
        }
        if (p->rider_state_part != 0) {
            p->rider_state_step++;
        }
        if (RideMustTurnRound(p, along)) {
            RiderSetPart(p, RIDE_TURN_ROUND);
        }
    }
    ItemUseUpdate(p);
    return 0;
}

/*
 * @routine 820B26D0 JumpTakeOff
 * WHAT IT DOES: Takes off.
 * HOW: Up by the gathered strength and the rider's own, and a little along the board, twice as much with the stick straight up or for a
 *   computer rider without a trick. The push is turned the way the rider is tilted and added to the speed.
 * Entry: the rider. Exit: 1, go on at once.
 */
s32 JumpTakeOff(Player *p) {
    Xform board;
    Xform whole;
    Vec3i push;

    p->rider_state_part = 3;
    p->rider_state_step++;
    jump_push.y = p->state_wait + p->jump_strength;
    if (p->rider_flags & BACKWARDS) {
        jump_push.z = -0x20000;
    } else {
        jump_push.z = 0x20000;
    }
    if (p->is_computer != 0) {
        if (p->computer_trick == 0 && p->course_left != 0) {
            jump_push.z *= 2;
        }
    } else if (p->stick_across == 0 && p->stick_along == 7) {
        jump_push.z *= 2;
    }
    TurnJoin(&p->slope, &p->heading, &board);
    TurnJoin(&p->lean, &board, &whole);
    PointTurn(&jump_push, &whole, &push);
    p->speed.x += push.x;
    p->speed.y += push.y + p->gravity - FallLead(p->gravity);
    p->speed.z += push.z;
    return 1;
}
