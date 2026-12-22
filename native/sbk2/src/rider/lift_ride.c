/* The end of a lap: how a rider leaves the slope by the lift and comes back at
 * the top. Each routine is one step of it. The usual lift is five steps; two
 * courses have a way up of their own, one where something carries the rider and
 * one where he is spun up into the air. Every step gives 0 back. */
#include "ride.h"

#define RUSH_MOST 0x48000   /* the most a rider covers in a step on his way to the lift */
#define TURN_MOST 0x90
#define LEAN_MOST 0x400
#define UNIT 0x2000
#define STRETCH 0x400       /* an eighth */

/* what rider_flags keeps while the lift has the rider */
#define LIFT_FLAGS (NO_SPRAY | KEPT_IN_PLACE | ON_LIFT)

/* rider_state_step */
enum { STEP_CARRIED = 8, STEP_SPUN = 0xF };
/* rider_state_part on the way to the lift */
enum { PART_HOP = 0, PART_IN_AIR = 1, PART_LAND = 2, PART_TURN = 3, PART_THERE = 4 };

enum { COURSE_CARRIED = 1, COURSE_SPUN = 8 };
enum { SOUND_LAND = 0x25, SOUND_JUMP = 0x26, SOUND_SPIN = 0x4E };
enum {
    ANIM_RIDE = 0, ANIM_LEAN_BACK = 1, ANIM_LEAN_AHEAD = 2, ANIM_CROUCH = 3, ANIM_IN_AIR = 4, ANIM_LAND = 5, ANIM_SITS = 0xD
};

extern Vec3i lift_waiting_place; /* where a rider waits, seen from the lift */
extern Vec3i lift_dark_way; /* the way he goes while the picture goes dark, */
extern Vec3i lift_up_way; /* and while he is lifted */
extern Vec3i lift_exit_place; /* where he comes out, seen from the top */

/* Stands and falls to the ground. */
static void StandMove(Player *p) {
    p->speed.x = 0;
    p->speed.z = 0;
    p->speed.y -= TickPart(FALL);
    RiderMove(p);
    BodyStraighten(p);
}

/* At the end of a step: counts the time that a stay lasts. Exit: 1 when it is over. */
static s32 StayCount(Player *p) {
    if (!TickLast()) {
        return 0;
    }
    p->state_wait--;
    return p->state_wait == 0;
}

/* The same for a stay that lasts one step more than its time. */
static s32 StayCountLong(Player *p) {
    if (!TickLast()) {
        return 0;
    }
    if (p->state_wait != 0) {
        p->state_wait--;
        return 0;
    }
    return 1;
}

/* Where the one who carries him holds him, and tipped like him. */
static void CarrierHold(Player *p) {
    p->place = p->lift_place;
    p->pitch_angle = p->lift_pitch;
}

/* A new lap begins at the top: he is there at once, his picture comes back, and a player is told when it is the last lap. */
static void LapBegin(Player *p, const Race *race, s32 camera) {
    p->rider_flags |= KEPT_IN_PLACE;
    p->lap++;
    p->arrival = 0;
    p->ground_cell = 0;
    p->last_place = p->place;
    DrawCutRange(p, sizeof(Player));
    p->camera_reset = camera;
    ViewFadeById(p->rider_number, 0, 0x10);
    if (p->by_computer == 0 && p->lap == race->last_lap) {
        SlidingBannerMake(p->rider_number);
    }
}

/* The jump down to the course: up, and along it at a set speed. After its time the lift has no more to do with him. */
static void JumpDown(Player *p) {
    if (p->rider_state_part == 0) {
        p->speed.z = -0x80000;
        p->speed.x = 0;
        p->speed.y = 0x30000 - FallLead(FALL);
        p->rider_state_part++;
    }
    p->speed.y -= TickPart(FALL);
    RiderMove(p);
    BodyStraighten(p);
    if (StayCountLong(p)) {
        p->rider_flags &= ~LIFT_FLAGS;
        RiderRideOn(p);
    }
    RiderMoveOnce(p, ANIM_IN_AIR);
}

/*
 * @routine 820B6890 LiftRideGoToLift
 * WHAT IT DOES: Takes a rider who has come to the end of the course to the place where the lift fetches him, and makes the lift.
 * HOW: The place is a point beside the course's end, turned as the ground there runs. He goes half the way that is left in each step, at
 *   most RUSH_MOST; rider_state_part counts a hop, the landing and the turning round, in which he leans by how far he still has to turn. When he stands
 *   there and looks the right way the task of the lift is made, or on two courses what stands for it, and he goes on to its steps. The task is made
 *   in the first tick of a step, his own steps begin with the next, so that both go in step.
 * Entry: the rider. Exit: 0; rider_state_step the next step, state_wait how long it lasts.
 */
s32 LiftRideGoToLift(Player *p) {
    Xform place;
    Vec3i target;
    Race *race;
    const CourseFacts *facts;
    s32 distance;
    s32 there;
    s16 wanted;
    s16 turn;
    s16 lean;

    race = SceneMemory();
    facts = CourseFactsFind(race->course);
    wanted = facts->end_turn + GroundChainEnd(&race->ground, &target);
    turn = wanted + 0x800;
    TurnY(&place, turn);
    place.t.x = facts->end_x;
    place.t.y = target.y;
    place.t.z = facts->end_z;
    PointThroughXform(&lift_waiting_place, &place, &target);
    if (p->rider_state_part == PART_HOP && TickWhole()) {
        p->speed.y += 0x30000 - FallLead(FALL);
    }
    p->speed.y -= TickPart(FALL);
    p->speed.x = target.x - p->place.x;
    p->speed.z = target.z - p->place.z;
    distance = LengthFlat(p->speed.x, p->speed.z);
    if (distance > RUSH_MOST) {
        p->speed.x = (s64)p->speed.x * RUSH_MOST / distance;
        p->speed.z = (s64)p->speed.z * RUSH_MOST / distance;
    } else {
        p->speed.x = StepHalfWay(p->speed.x);
        p->speed.z = StepHalfWay(p->speed.z);
    }
    RiderMove(p);
    switch (p->rider_state_part) {
    case PART_HOP:
        RiderMoveOnce(p, ANIM_IN_AIR);
        p->rider_state_part += TickLast();
        BodyStraighten(p);
        break;
    case PART_IN_AIR:
        if (!TickWhole() || (p->rider_flags & AIRBORNE)) {
            RiderMoveOnce(p, ANIM_IN_AIR);
            BodyStraighten(p);
            break;
        }
        p->rider_state_part++;
        SoundAt(&p->place, SOUND_LAND);
        /* he has landed: the next part begins at once */
        /* fallthrough */
    case PART_LAND:
        if (RiderMoveOnce(p, ANIM_LAND)) {
            p->rider_state_part++;
        }
        BodyStraighten(p);
        break;
    case PART_TURN:
        p->turn += StepTurnTo(turn, p->turn, TURN_MOST);
        turn = TurnShort(p->turn - wanted + HALF_TURN);
        if (turn >= -LEAN_MOST && turn <= LEAN_MOST) {
            p->roll = -turn;
        } else {
            BodyStraightenInAir(p);
        }
        lean = p->roll;
        if (lean >= 0) {
            if (lean > LEAN_MOST) {
                lean = LEAN_MOST;
            }
            RiderMovePart(p, ANIM_LEAN_AHEAD, lean / 2);
        } else {
            lean = -lean;
            if (lean > LEAN_MOST) {
                lean = LEAN_MOST;
            }
            RiderMovePart(p, ANIM_LEAN_BACK, lean / 2);
        }
        if (TickWhole() && distance < 0x1000 && p->roll == 0) {
            there = 1;
            switch (race->course) {
            default:
                there = TaskStart(LiftSeatLoad, 0, 0, 0xD3) != NULL;
                break;
            case COURSE_CARRIED:
                there = LiftFlyerMake(p) != NULL;
                break;
            case COURSE_SPUN:
                race->spinning_up++;
                break;
            }
            if (there) {
                p->place.x = target.x;
                p->place.z = target.z;
                p->rider_state_part = PART_THERE;
                if (race->course != COURSE_SPUN) {
                    race->lift &= 2;
                }
            }
        }
        break;
    }
    if (TickLast() && p->rider_state_part == PART_THERE) {
        p->rider_state_part = PART_TURN;
        switch (race->course) {
        default:
            p->rider_state_step++;
            p->state_wait = 0x2F;
            break;
        case COURSE_CARRIED:
            p->rider_state_step = STEP_CARRIED;
            p->state_wait = 0xE;
            p->shell_touched &= ~(CARRY_AT_TOP | CARRY_LETS_GO | CARRY_FADE);
            break;
        case COURSE_SPUN:
            p->rider_state_step = STEP_SPUN;
            p->state_wait = 0xA;
            p->shell_touched &= ~(CARRY_AT_TOP | CARRY_LETS_GO | CARRY_FADE);
            break;
        }
    }
    return 0;
}

/*
 * @routine 820B6D14 LiftRideGetOn
 * WHAT IT DOES: The rider waits for the lift, and in the last steps gets on.
 * HOW: Counts state_wait down to below 0; below 0x12 he moves with the lift and throws up no snow. In the last step he only keeps his speed.
 * Entry: the rider. Exit: 0; the next step when the time is over.
 */
s32 LiftRideGetOn(Player *p) {
    BodyStraighten(p);
    if (TickWhole()) {
        p->state_wait--;
    }
    if (p->state_wait >= 0 && p->state_wait < 0x12) {
        p->rider_flags |= NO_SPRAY;
        PointTurn(&lift_dark_way, &p->heading, &p->speed);
    }
    RiderMove(p);
    if (TickLast() && p->state_wait < 0) {
        p->state_wait = 0xB4;
        p->rider_state_step++;
    }
    RiderMoveOnce(p, ANIM_SITS);
    return 0;
}

/*
 * @routine 820B6DB8 LiftRideGoUp
 * WHAT IT DOES: The lift takes the rider up from the end of the course.
 * HOW: Moves him the way he looks; 0x11 steps before the end his picture begins to go dark.
 * Entry: the rider. Exit: 0; the next step when the time is over.
 */
s32 LiftRideGoUp(Player *p) {
    BodyStraighten(p);
    PointTurn(&lift_up_way, &p->heading, &p->speed);
    RiderMove(p);
    if (StayCountLong(p)) {
        p->rider_state_step++;
        p->rider_state_part = 0;
    } else if (TickLast() && p->state_wait == 0x11) {
        ViewFadeById(p->rider_number, 0xFF, 0x10);
    }
    RiderMoveOnce(p, ANIM_SITS);
    return 0;
}

/*
 * @routine 820B6E5C LiftRideComeOut
 * WHAT IT DOES: The rider comes out at the top of the course and a new lap begins for him.
 * HOW: The first time he is turned about and put behind the top, the lap is counted, his picture comes back, and a player is told when it is
 *   the last lap. Then the lift goes on with him.
 * Entry: the rider. Exit: 0; the next step when the time is over.
 */
s32 LiftRideComeOut(Player *p) {
    Vec3i behind;
    Race *race;
    const CourseFacts *facts;

    if (p->rider_state_part == 0) {
        race = SceneMemory();
        facts = CourseFactsFind(race->course);
        p->turn = HALF_TURN;
        p->rider_state_part++;
        TurnY(&p->heading, HALF_TURN);
        PointTurn(&lift_exit_place, &p->heading, &behind);
        p->place.x = facts->top.x + behind.x;
        p->place.y = facts->top.y + behind.y;
        p->place.z = facts->top.z + behind.z;
        p->state_wait = 0x32;
        LapBegin(p, race, 1);
    }
    BodyStraighten(p);
    PointTurn(&lift_up_way, &p->heading, &p->speed);
    RiderMove(p);
    if (StayCountLong(p)) {
        p->state_wait = 0x2C;
        p->rider_state_step++;
    }
    RiderMoveOnce(p, ANIM_SITS);
    return 0;
}

/*
 * @routine 820B6FE8 LiftRideGetOff
 * WHAT IT DOES: The rider leaves the lift and rides again.
 * HOW: Goes on for state_wait steps, then takes back what the lift had set and lets him go.
 * Entry: the rider. Exit: 0.
 */
s32 LiftRideGetOff(Player *p) {
    PointTurn(&lift_dark_way, &p->heading, &p->speed);
    RiderMove(p);
    BodyStraighten(p);
    if (StayCountLong(p)) {
        p->rider_flags &= ~LIFT_FLAGS;
        RiderRideOn(p);
    }
    RiderMoveOnce(p, ANIM_SITS);
    return 0;
}

/*
 * @routine 820B7078 LiftRideCarrierCrouch
 * WHAT IT DOES: The rider crouches before he jumps to the one who will carry him.
 * HOW: Stands still for state_wait steps, then notes where he jumps from and how fast.
 * Entry: the rider. Exit: 0; the next step, the place step_place, the climb step_speed.y.
 */
s32 LiftRideCarrierCrouch(Player *p) {
    StandMove(p);
    RiderMoveOnce(p, ANIM_CROUCH);
    if (StayCount(p)) {
        p->rider_state_step++;
        p->rider_state_part = 0;
        p->step_place = p->place;
        p->step_offset.y = 0;
        p->step_speed.y = 0x30000;
        p->state_wait = 0;
    }
    return 0;
}

/*
 * @routine 820B7108 LiftRideCarrierJump
 * WHAT IT DOES: The rider jumps on to the one who carries him.
 * HOW: In 0x10 steps his height goes over from his own to that of the place lift_place, more in each step, and the jump is laid on top. The first tick
 *   of a step brings him half of the way.
 * Entry: the rider. Exit: 0; the next step when he is there.
 */
s32 LiftRideCarrierJump(Player *p) {
    s32 base_y;
    s32 to;

    base_y = (p->lift_place.y - p->step_place.y) * p->state_wait / 16 + p->step_place.y;
    to = base_y + p->step_offset.y + p->step_speed.y;
    BodyStraighten(p);
    RiderMoveOnce(p, ANIM_IN_AIR);
    if (!TickLast()) {
        p->place.y += TickPart(to - p->place.y);
        return 0;
    }
    p->step_place.y = base_y;
    p->step_offset.y += p->step_speed.y;
    p->state_wait++;
    p->step_speed.y -= FALL;
    p->place.y = to;
    if (p->state_wait == 0x10) {
        p->rider_flags |= NO_SPRAY;
        p->rider_state_step++;
        p->rider_state_part = 0;
        SoundAt(&p->place, SOUND_LAND);
    }
    return 0;
}

/*
 * @routine 820B71E4 LiftRideCarrierLand
 * WHAT IT DOES: The rider lands on the one who carries him.
 * HOW: Keeps to the place and the turn he is given until the landing has been shown.
 * Entry: the rider. Exit: 0; the next step then.
 */
s32 LiftRideCarrierLand(Player *p) {
    CarrierHold(p);
    if (RiderMoveOnce(p, ANIM_LAND)) {
        p->rider_state_step++;
        p->rider_state_part = 0;
    }
    return 0;
}

/*
 * @routine 820B724C LiftRideCarrierGoUp
 * WHAT IT DOES: The rider is carried to the top, where a new lap begins for him.
 * HOW: The one who carries him says in shell_touched when the picture is to go dark and when they are at the top; then as LiftRideComeOut.
 * Entry: the rider. Exit: 0; the next step at the top.
 */
s32 LiftRideCarrierGoUp(Player *p) {
    if ((p->shell_touched & CARRY_AT_TOP) && !TickWhole()) {
        /* the carrier has gone to the top in this step; he follows with the next */
        RiderMoveOnce(p, ANIM_RIDE);
        return 0;
    }
    CarrierHold(p);
    if (TickWhole()) {
        if (p->shell_touched & CARRY_FADE) {
            p->shell_touched &= ~CARRY_FADE;
            ViewFadeById(p->rider_number, 0xFF, 0x10);
        }
        if (p->shell_touched & CARRY_AT_TOP) {
            p->turn = HALF_TURN;
            p->rider_state_step++;
            LapBegin(p, SceneMemory(), 1);
        }
    }
    RiderMoveOnce(p, ANIM_RIDE);
    return 0;
}

/*
 * @routine 820B735C LiftRideCarrierGoOn
 * WHAT IT DOES: The rider is carried on from the top until he is let go.
 * HOW: Keeps to the place he is given and waits for the mark in shell_touched.
 * Entry: the rider. Exit: 0; the next step then.
 */
s32 LiftRideCarrierGoOn(Player *p) {
    CarrierHold(p);
    RiderMoveOnce(p, ANIM_RIDE);
    if (TickWhole() && (p->shell_touched & CARRY_LETS_GO)) {
        p->rider_state_part = 1;
    }
    if (TickLast() && p->rider_state_part != 0) {
        p->rider_state_part = 0;
        p->state_wait = 6;
        p->rider_state_step++;
    }
    return 0;
}

/*
 * @routine 820B73CC LiftRideCarrierCrouchOff
 * WHAT IT DOES: The rider crouches to jump off the one who carries him.
 * HOW: Keeps to the place he is given for state_wait steps.
 * Entry: the rider. Exit: 0; the next step then.
 */
s32 LiftRideCarrierCrouchOff(Player *p) {
    CarrierHold(p);
    RiderMoveOnce(p, ANIM_CROUCH);
    if (StayCount(p)) {
        p->state_wait = 0xE;
        p->rider_state_part = 0;
        p->rider_state_step++;
    }
    return 0;
}

/*
 * @routine 820B7444 LiftRideCarrierJumpOff
 * WHAT IT DOES: The rider jumps off and rides again.
 * HOW: Goes up and down the course at a set speed, falling; after state_wait steps what the lift had set is taken back.
 * Entry: the rider. Exit: 0.
 */
s32 LiftRideCarrierJumpOff(Player *p) {
    JumpDown(p);
    return 0;
}

/*
 * @routine 820B74E4 LiftRideSpinWait
 * WHAT IT DOES: The rider stands where he will be spun up.
 * HOW: Waits state_wait steps, then starts what spins him and its sound.
 * Entry: the rider. Exit: 0; the next step then.
 */
s32 LiftRideSpinWait(Player *p) {
    StandMove(p);
    RiderMoveRepeat(p, ANIM_RIDE);
    if (StayCount(p)) {
        p->rider_state_step++;
        p->rider_state_part = 0;
        LightSheetMake(0);
        SoundAt(&p->place, SOUND_JUMP);
    }
    return 0;
}

/*
 * @routine 820B756C LiftRideSpinBegin
 * WHAT IT DOES: The rider begins to spin, faster and faster.
 * HOW: state_wait is the speed; it grows by 0x10 a step up to 0x400.
 * Entry: the rider. Exit: 0; the next step at full speed.
 */
s32 LiftRideSpinBegin(Player *p) {
    StandMove(p);
    RiderMoveRepeat(p, ANIM_RIDE);
    p->turn += TickPart(p->state_wait);
    if (TickLast()) {
        p->state_wait += 0x10;
        if (p->state_wait == 0x400) {
            p->state_wait = 0xA;
            p->rider_state_step++;
        }
    }
    return 0;
}

/*
 * @routine 820B75F4 LiftRideSpinFull
 * WHAT IT DOES: The rider spins at full speed before he is drawn out.
 * HOW: After state_wait steps his width and height are set to 1 and the mark is set that has him drawn by them.
 * Entry: the rider. Exit: 0; the next step then.
 */
s32 LiftRideSpinFull(Player *p) {
    Race *race;

    StandMove(p);
    RiderMoveRepeat(p, ANIM_RIDE);
    p->turn += TickPart(0x400);
    if (StayCount(p)) {
        race = SceneMemory();
        p->rider_state_step++;
        p->stretch_width = UNIT;
        p->stretch_height = UNIT;
        p->state_wait = 0xA;
        p->rider_flags |= STRETCHED;
        race->lift &= 2;
        SoundAt(&p->place, SOUND_SPIN);
    }
    return 0;
}

/*
 * @routine 820B76BC LiftRideSpinVanish
 * WHAT IT DOES: The spinning rider is drawn out to a line and is gone.
 * HOW: He gets thinner and taller by an eighth a step; at no width at all his picture goes dark.
 * Entry: the rider. Exit: 0; the next step then.
 */
s32 LiftRideSpinVanish(Player *p) {
    Race *race;

    StandMove(p);
    RiderMoveRepeat(p, ANIM_RIDE);
    p->stretch_width -= TickPart(STRETCH);
    p->turn += TickPart(0x400);
    p->stretch_height += TickPart(STRETCH);
    if (TickLast() && p->stretch_width == 0) {
        race = SceneMemory();
        p->state_wait = 0x11;
        p->rider_state_step++;
        ViewFadeById(p->rider_number, 0xFF, 0x10);
        race->spinning_down++;
        LightSheetMake(1);
    }
    return 0;
}

/*
 * @routine 820B7784 LiftRideSpinGone
 * WHAT IT DOES: The gone rider waits for his picture to be dark.
 * HOW: Counts state_wait down and counts him out of those on their way up.
 * Entry: the rider. Exit: 0; the next step then.
 */
s32 LiftRideSpinGone(Player *p) {
    Race *race;

    StandMove(p);
    RiderMoveRepeat(p, ANIM_RIDE);
    p->turn += TickPart(0x400);
    if (StayCount(p)) {
        race = SceneMemory();
        p->rider_state_step++;
        race->spinning_up--;
    }
    return 0;
}

/*
 * @routine 820B781C LiftRideSpinComeBack
 * WHAT IT DOES: The spun rider comes back at the top, where a new lap begins for him.
 * HOW: The first time as LiftRideComeOut, but on the very top; then he gets wider and lower by an eighth a step until he is himself again.
 * Entry: the rider. Exit: 0; the next step then.
 */
s32 LiftRideSpinComeBack(Player *p) {
    Race *race;

    if (p->rider_state_part == 0) {
        race = SceneMemory();
        p->turn = 0xE00;
        p->rider_state_part++;
        TurnY(&p->heading, 0xE00);
        p->place = CourseFactsFind(race->course)->top;
        LapBegin(p, race, 2);
        SoundAt(&p->place, SOUND_JUMP);
    }
    BodyStraighten(p);
    RiderMoveRepeat(p, ANIM_RIDE);
    p->stretch_width += TickPart(STRETCH);
    p->turn += TickPart(0x400);
    p->stretch_height -= TickPart(STRETCH);
    p->state_wait = 0x400;
    if (TickLast() && p->stretch_width == UNIT) {
        p->rider_flags &= ~STRETCHED;
        p->rider_state_step++;
    }
    p->rider_flags |= WAS_AIRBORNE;
    return 0;
}

/*
 * @routine 820B7998 LiftRideSpinSlowDown
 * WHAT IT DOES: The rider's spinning runs down.
 * HOW: state_wait, the speed, falls by 0x10 a step.
 * Entry: the rider. Exit: 0; the next step when he stands.
 */
s32 LiftRideSpinSlowDown(Player *p) {
    Race *race;

    BodyStraighten(p);
    RiderMoveRepeat(p, ANIM_RIDE);
    p->turn += TickPart(p->state_wait);
    if (TickLast()) {
        p->state_wait -= 0x10;
        if (p->state_wait == 0) {
            race = SceneMemory();
            p->state_wait = 6;
            p->rider_state_step++;
            race->spinning_down--;
        }
    }
    p->rider_flags |= WAS_AIRBORNE;
    return 0;
}

/*
 * @routine 820B7A30 LiftRideSpinCrouch
 * WHAT IT DOES: The rider crouches before he jumps down to the course.
 * HOW: Counts state_wait down.
 * Entry: the rider. Exit: 0; the next step then.
 */
s32 LiftRideSpinCrouch(Player *p) {
    RiderMoveOnce(p, ANIM_CROUCH);
    if (StayCount(p)) {
        p->state_wait = 0xE;
        p->rider_state_part = 0;
        p->rider_state_step++;
    }
    p->rider_flags |= WAS_AIRBORNE;
    return 0;
}

/*
 * @routine 820B7A94 LiftRideSpinJump
 * WHAT IT DOES: The rider jumps down to the course and rides again.
 * HOW: As LiftRideCarrierJumpOff, with the mark WAS_AIRBORNE set in each tick.
 * Entry: the rider. Exit: 0.
 */
s32 LiftRideSpinJump(Player *p) {
    p->rider_flags |= WAS_AIRBORNE;
    JumpDown(p);
    return 0;
}
