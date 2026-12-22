/* Riding: down the course on the snow, through the air, along a wall, and the
 * wait for the start signal. */
#include "ride.h"

enum { TRICK_CHOICE = 5 };        /* the step of RIDE_JUMP in which a trick may begin */
enum { ANIM_RIDE = 0, ANIM_LEAN_BACK = 1, ANIM_LEAN_AHEAD = 2, ANIM_HIT_WALL = 0x21, ANIM_ALONG_WALL = 0x22 };

extern s32 (*ride_parts[])(Player *);

/* Shows how far a rider leans to a side: 0x400 is all of it. */
static void LeanShow(Player *p, s16 lean) {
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
}

/*
 * @routine 820B12C0 RideRun
 * WHAT IT DOES: Runs a rider that rides.
 * HOW: Each part of riding has its routine.
 * Entry: the rider. Exit: true when the new part is to run in this step too.
 */
s32 RideRun(Player *p) {
    return ride_parts[p->rider_state_kind](p);
}

/*
 * @routine 820B12F0 RideWaitAtStart
 * WHAT IT DOES: Lets a rider wait at the start.
 * HOW: Counts from the step B is pressed; when the signal comes, at least nine steps later earns a flying start.
 *   The demo modes do not listen. Until then the rider only stands on the ground.
 * Entry: the rider. Exit: true when it is off.
 */
s32 RideWaitAtStart(Player *p) {
    Race *race;

    if (TickWhole()) {
        race = SceneMemory();
        if (race->waiting == 0) {
            p->place_gain = 0;
            if (p->rider_state_step != 0 && p->state_wait < 9) {
                ItemGiveFastHelper(p);
            }
            RiderRideOn(p);
            return 1;
        }
        if (race->mode < MODE_DEMO) {
            if (p->rider_state_step == 0) {
                if (p->buttons_pressed & BUTTON_B) {
                    p->state_wait = 0;
                    p->rider_state_step++;
                }
            } else {
                p->state_wait++;
            }
        }
    }
    p->speed.x = 0;
    p->speed.z = 0;
    p->speed.y -= TickPart(p->gravity);
    RiderMove(p);
    RiderMoveRepeat(p, ANIM_RIDE);
    return 0;
}

/*
 * @routine 820B13D4 RideAlongWall
 * WHAT IT DOES: Takes a rider along a wall it has run into.
 * HOW: Until the wall is left. After four steps it cries out. The body turns to the wall and the speed keeps only what goes along it.
 * Entry: the rider. Exit: true when it is off the wall.
 */
s32 RideAlongWall(Player *p) {
    Vec3i along;

    if (TickWhole()) {
        if (!(p->rider_flags & ON_WALL)) {
            RiderRideOn(p);
            return 1;
        }
        if (p->rider_state_step == 0) {
            p->rider_state_step++;
            if (p->speed.y > 0) {
                p->speed.y = 0;
            }
            p->state_wait = 0;
        }
        if (p->state_wait < 4) {
            p->state_wait++;
        } else if (p->state_wait == 4) {
            VoiceWhenFreeFourth(p);
            p->state_wait++;
        }
    }
    p->board_tilt = 0;
    p->roll = 0;
    p->slope.t.x = 0;
    if (p->rider_flags & BACKWARDS) {
        p->pitch_angle = p->slab_pitch;
        p->turn = p->slab_turn;
    } else {
        p->pitch_angle = -p->slab_pitch;
        p->turn = p->slab_turn + HALF_TURN;
    }
    PointTurnY(&p->speed, -p->slab_turn, &along);
    along.x = 0;
    PointTurnY(&along, p->slab_turn, &p->speed);
    p->speed.y -= TickPart(p->gravity);
    RiderMove(p);
    if (p->rider_state_part == 0) {
        if (RiderMoveOnce(p, ANIM_HIT_WALL)) {
            p->rider_state_part++;
        }
    } else {
        RiderMoveRepeat(p, ANIM_ALONG_WALL);
    }
    RiderFaceSet(p, 1, 0);
    return 0;
}

/*
 * @routine 820B1544 RideOnSnow
 * WHAT IT DOES: Rides a rider down the snow for a tick.
 * HOW: First what ends it: the goal, a wall, no ground, a jump (for a computer rider also one to get going again), the lift. The board
 *   tilts after the stick, or for a computer rider after the way to its next point. Friction eats the speed. Fast enough, the tilt and the
 *   speed give a circle, and the heading turns as far as the speed goes round it; slow, the stick turns the rider on the spot. The body sways after
 *   the board and leans with the speed in curves, which picks how much of a leaning motion is shown.
 * Entry: the rider. Exit: true when another part is to run in this step.
 */
s32 RideOnSnow(Player *p) {
    Race *race;
    s32 speed;
    s16 steer;
    s32 along;
    s32 turn;
    s32 grip;
    s64 radius;
    s32 bend;
    s32 x;
    s32 z;
    s32 length;
    s32 sway;

    race = SceneMemory();
    if (TickWhole()) {
        if (p->rider_flags & AT_GOAL) {
            RiderSetPart(p, RIDE_PAST_GOAL);
            return 1;
        }
        if (p->rider_flags & ON_WALL) {
            RiderSetPart(p, RIDE_ON_WALL);
            return 1;
        }
        if (p->rider_flags & AIRBORNE) {
            p->speed.y -= FallLead(p->gravity);
            RiderSetPart(p, RIDE_IN_AIR);
            return 1;
        }
    }
    speed = SquareRootLong((s64)p->speed.x * p->speed.x + (s64)p->speed.y * p->speed.y + (s64)p->speed.z * p->speed.z);
    if (TickWhole()) {
        if (p->is_computer != 0) {
            p->computer_trick = ComputerChooseDeed(p);
            if (p->computer_trick != 0) {
                RiderSetPart(p, RIDE_JUMP);
                return 1;
            }
            if ((speed < 0x60000 && p->board < 0x10) || (race->course == 5 && p->ground_cell == 0 && p->board == 0x11)) {
                if (GoalIsNear(p) == 0) {
                    p->computer_trick = 0;
                    RiderSetPart(p, RIDE_JUMP);
                    return 1;
                }
            }
        } else if (p->buttons_held & BUTTON_A) {
            RiderSetPart(p, RIDE_JUMP);
            return 1;
        }
        if (GoalReachLap(p)) {
            LiftTakeRider(p);
            return 1;
        }
    }

    if (p->is_computer == 0) {
        steer = -p->stick_across * 50;
        if (p->stick_across == 7 && p->stick_along < 0) {
            steer += p->stick_along * 50;
        }
        if (p->stick_across == -7 && p->stick_along < 0) {
            steer -= p->stick_along * 50;
        }
    } else {
        ComputerAim(p);
        steer = TurnShort(DirectionBetween(p->aim.x, p->aim.z, p->place.x, p->place.z) - p->turn);
        steer >>= 1;
        if (steer > 0x2BC) {
            steer = 0x2BC;
        }
        if (steer < -0x2BC) {
            steer = -0x2BC;
        }
    }
    steer -= p->board_tilt;
    if (steer >= -7 && steer <= 7) {
        if (steer > 0) {
            steer = 1;
        }
        if (steer < 0) {
            steer = -1;
        }
        if (!TickWhole()) {
            steer = 0;
        }
    } else {
        steer = TickEase(steer, 8);
    }
    p->board_tilt += steer;
    p->speed.y -= TickPart(p->gravity);
    along = BoardFriction(p, 0x200, 0x200, p->friction_across);

    if (speed > 0x10000) {
        turn = (s16)p->board_tilt / 2 * p->stat_steer / 125;
        if (turn != 0) {
            grip = along;
            if (grip < 0) {
                grip = -grip;
            }
            grip = (grip + 0x1FF) >> 7;
            if (grip != 0) {
                radius = (s64)p->stat_grip * grip * grip / turn;
                if (race->mode != MODE_INTRO) {
                    if (radius > 0x3FFFFFFF) {
                        radius = 0x3FFFFFFF;
                    }
                    if (radius < -0x3FFFFFFF) {
                        radius = -0x3FFFFFFF;
                    }
                }
                bend = radius;
                if (bend > 0 && bend < 0x100000) {
                    bend = 0x100000;
                }
                if (bend < 0 && bend > -0x100000) {
                    bend = -0x100000;
                }
                if (bend != 0) {
                    /* from the middle of the circle to where a whole step would take him, brought back onto the circle */
                    x = -bend;
                    z = along;
                    if (z < 0) {
                        z = -z;
                    }
                    length = SquareRootLong((s64)x * x + (s64)z * z);
                    if (bend > 0) {
                        x = (s64)x * bend / length;
                        z = (s64)z * bend / length;
                    } else {
                        x = (s64)x * -bend / length;
                        z = (s64)z * -bend / length;
                    }
                    x += bend;
                    if (z > 0) {
                        steer = -DirectionBetween(0, 0, x, -z) & TURN_MASK;
                    } else {
                        steer = DirectionBetween(0, 0, x, z) & TURN_MASK;
                    }
                    steer = TurnShort(steer);
                    if (steer > 0x100) {
                        steer = 0x100;
                    }
                    if (steer < -0x100) {
                        steer = -0x100;
                    }
                    p->turn += TickPart(steer);
                }
            }
        }
    } else {
        p->turn -= TickPart(p->stick_across * 4);
    }

    sway = Sine(p->board_tilt) * 0x60;
    if (!(p->rider_flags & BACKWARDS)) {
        sway = -sway;
    }
    p->slope.t.x += StepToward(sway - p->slope.t.x, 0x6000, 0x6000);
    if (TickLast() && RideMustTurnRound(p, along)) {
        RiderSetPart(p, RIDE_TURN_ROUND);
    }
    RiderMoveBoosted(p);

    if (speed > 0x80000) {
        speed = 0x80000;
    }
    if (p->rider_flags & BACKWARDS) {
        speed = -speed;
    }
    speed = speed * -(s16)p->board_tilt / 350;
    speed >>= 9;
    if (speed > 0x400) {
        speed = 0x400;
    }
    if (speed < -0x400) {
        speed = -0x400;
    }
    p->roll += StepToward(speed - p->roll, 0x50, 0x50);
    if (p->roll >= -7 && p->roll <= 7) {
        p->roll = 0;
    }
    if (p->roll == 0) {
        RiderMoveRepeat(p, ANIM_RIDE);
    } else {
        LeanShow(p, p->roll);
    }
    ItemUseUpdate(p);
    return 0;
}

/*
 * @routine 820B1DA0 RideInAir
 * WHAT IT DOES: Takes a rider through the air when it has not jumped.
 * HOW: A pressed direction of the trick buttons turns it into a jump with tricks. On the ground again, more than ten steps in the
 *   air make a landing. The heading still turns a little; the way on loses one part in 128 a step, and the body straightens out after ten steps.
 * Entry: the rider. Exit: true when another part is to run in this step.
 */
s32 RideInAir(Player *p) {
    if (TickWhole()) {
        if (p->buttons_held & (BUTTON_UP | BUTTON_DOWN | BUTTON_LEFT | BUTTON_RIGHT)) {
            RiderSetPart(p, RIDE_JUMP);
            p->rider_state_step = TRICK_CHOICE;
            TrickClear(p);
            return 1;
        }
        if (!(p->rider_flags & AIRBORNE)) {
            if (p->rider_state_part > 10) {
                RiderSetPart(p, RIDE_LAND);
            } else {
                RiderSetPart(p, RIDE_ON_SNOW);
            }
            return 1;
        }
        if (p->rider_state_part < 100) {
            p->rider_state_part++;
        }
    }
    if (p->is_computer != 0) {
        ComputerAim(p);
        p->turn += StepTurnTo(DirectionBetween(p->aim.x, p->aim.z, p->place.x, p->place.z), p->turn, 0x40);
    } else {
        p->turn -= TickPart(p->stick_across * 4);
    }
    StepFly(p, 7, p->gravity);
    if (p->rider_state_part > 10) {
        BodyStraightenInAir(p);
    }
    RiderMoveBoosted(p);
    LeanShow(p, p->roll);
    ItemUseUpdate(p);
    return 0;
}

/*
 * @routine 820B1F60 RideMustTurnRound
 * WHAT IT DOES: Tells whether a rider is to turn round on its board.
 * HOW: When it slides fast enough toward the end of the board that is not ahead. Not for computer riders, nor
 *   at the very start of the course, nor just after another turn.
 * Entry: the rider, its speed along the board. Exit: 1 or 0.
 */
s32 RideMustTurnRound(Player *p, s32 along) {
    if (p->is_computer != 0) {
        return 0;
    }
    if (p->course_left == 0) {
        return 0;
    }
    if (p->turn_round_wait != 0) {
        return 0;
    }
    if ((along > 0x8000 && (p->rider_flags & BACKWARDS)) || (along < -0x8000 && !(p->rider_flags & BACKWARDS))) {
        return 1;
    }
    return 0;
}
