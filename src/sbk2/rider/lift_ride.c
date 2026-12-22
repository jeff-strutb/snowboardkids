/* The end of a lap: how a rider leaves the slope by the lift and comes back at
 * the top. Each routine is one step of it. The usual lift is five steps; two
 * courses have a way up of their own, one where something carries the rider and
 * one where he is spun up into the air. Every step gives 0 back. */
#include "sbk2.h"

#define RUSH_MOST 0x48000   /* the most a rider covers in a frame on his way to the lift */
#define FALL 0x6000         /* what is taken from the climb in each frame */
#define TURN_MOST 0x90
#define TURN_MASK 0x1FFF
#define HALF_TURN 0x1000
#define LEAN_MOST 0x400
#define LIFT_FLAGS 0x2380   /* what rider_flags keeps while the lift has the rider */

/* rider_flags */
enum {
    ON_SNOW = 0x1, PLACED = 0x200, NO_SPRAY = 0x2000, HELD = 0x10000, SQUASHED = 0x800000
};
/* shell_touched: how far the one who carries the rider is */
enum { CARRY_AT_TOP = 0x2, CARRY_LETS_GO = 0x4, CARRY_FADE = 0x8 };

enum { COURSE_CARRIED = 1, COURSE_SPUN = 8 };
enum { SOUND_LAND = 0x25, SOUND_JUMP = 0x26, SOUND_SPIN = 0x4E };

/* the scene of the race, as far as it is used here */
typedef struct Race {
    /* 0x00 */ u8 pad00[0x30];
    /* 0x30 */ s32 ground[5];
    /* 0x44 */ u8 pad44[0x18];
    /* 0x5C */ u8 course;
    /* 0x5D */ u8 pad5D[6];
    /* 0x63 */ u8 goal_state;
    /* 0x64 */ u8 pad64[0x10];
    /* 0x74 */ u8 last_lap;
    /* 0x75 */ u8 pad75[0xB];
    /* 0x80 */ u8 spinning_up;   /* riders on their way up */
    /* 0x81 */ u8 spinning_down; /* and down again */
} Race;

/* where a course ends and begins */
typedef struct CourseEnds {
    /* 0x00 */ s32 lift_x;
    /* 0x04 */ s32 lift_z;
    /* 0x08 */ u16 lift_angle;
    /* 0x0C */ Vec3i top;
    /* 0x18 */ u8 pad18[0x14];
} CourseEnds; /* 0x2C */

/* the turn of a rider's body, which player.h has only the end of */
#define RIDER_TURN(p) ((Xform *)((u8 *)(p) + 0x970))

extern Vec3i lift_waiting_place; /* where a rider waits, seen from the lift */
extern Vec3i lift_dark_way; /* the way he goes while the picture goes dark, */
extern Vec3i lift_up_way; /* and while he is lifted */
extern Vec3i lift_exit_place; /* where he comes out, seen from the top */

void *TaskStart();
CourseEnds *CourseFactsFind();
s32 GroundChainEnd();
void TurnY(Xform *turn, u16 angle);
void PointThroughXform();
void PointTurn();
s32 LengthFlat();
void RiderMove();
void RiderRideOn();
void BodyStraighten();
void BodyStraightenInAir();
s32 RiderMoveRepeat();
s32 RiderMoveOnce();
void RiderMovePart();
void SoundAt();
s32 LiftFlyerMake();
void LiftSeatLoad();
void ViewFadeById();
void SlidingBannerMake();
void LightSheetMake();

/*
 * @routine 820B6890 LiftRideGoToLift
 * WHAT IT DOES: Takes a rider who has come to the end of the course to the place where the lift fetches him, and makes the lift.
 * HOW: The place is a point beside the course's end, turned as the ground there runs. He goes half the way that is left in each frame, at
 *   most RUSH_MOST; rider_state_part counts a hop, the landing and the turning round, in which he leans by how far he still has to turn. When he stands
 *   there and looks the right way the task of the lift is made, or on two courses what stands for it, and he goes on to its steps.
 * Entry: the rider. Exit: 0; rider_state_step the next step, state_wait how long it lasts.
 */
s32 LiftRideGoToLift(Player *p) {
    Xform place;
    Vec3i target;
    Vec3i unused;
    Race *race;
    CourseEnds *ends;
    s32 distance;
    s32 most;
    s16 wanted;
    s16 turn;
    s16 lean;

    race = SceneMemory();
    ends = CourseFactsFind(race->course);
    wanted = ends->lift_angle + GroundChainEnd(race->ground, &target);
    turn = wanted + 0x800;
    TurnY(&place, turn);
    place.t.x = ends->lift_x;
    place.t.y = target.y;
    place.t.z = ends->lift_z;
    PointThroughXform(&lift_waiting_place, &place, &target);
    if (p->rider_state_part == 0) {
        p->speed_y += 0x30000;
    }
    p->speed_y -= FALL;
    most = RUSH_MOST;
    p->speed_x = target.x - p->place_x;
    p->speed_z = target.z - p->place_z;
    distance = LengthFlat(p->speed_x, p->speed_z);
    if (distance > most) {
        p->speed_x = (s64)p->speed_x * most / distance;
        p->speed_z = (s64)p->speed_z * most / distance;
    } else {
        p->speed_x -= p->speed_x >> 1;
        p->speed_z -= p->speed_z >> 1;
    }
    RiderMove(p);
    switch (p->rider_state_part) {
    case 0:
        RiderMoveOnce(p, 4);
        p->rider_state_part++;
        BodyStraighten(p);
        break;
    case 1:
        if (p->rider_flags & ON_SNOW) {
            RiderMoveOnce(p, 4);
            BodyStraighten(p);
            break;
        }
        p->rider_state_part++;
        SoundAt(&p->place_x, SOUND_LAND);
        /* he has landed: the next step begins at once */
    case 2:
        if (RiderMoveOnce(p, 5) != 0) {
            p->rider_state_part++;
        }
        BodyStraighten(p);
        break;
    case 3:
        turn = (turn - p->turn) & TURN_MASK;
        if (turn > HALF_TURN) {
            turn |= 0xE000;
        }
        if (turn > TURN_MOST) {
            turn = TURN_MOST;
        }
        if (turn < -TURN_MOST) {
            turn = -TURN_MOST;
        }
        p->turn += turn;
        turn = (p->turn - wanted + HALF_TURN) & TURN_MASK;
        if (turn > HALF_TURN) {
            turn |= 0xE000;
        }
        if (turn < 0) {
            turn = -turn;
            if (turn <= LEAN_MOST) {
                p->roll = turn;
            } else {
                BodyStraightenInAir(p);
            }
        } else {
            if (turn <= LEAN_MOST) {
                p->roll = -turn;
            } else {
                BodyStraightenInAir(p);
            }
        }
        lean = p->roll;
        if (lean >= 0) {
            if (lean > LEAN_MOST) {
                lean = LEAN_MOST;
            }
            RiderMovePart(p, 2, lean / 2);
        } else {
            lean = -lean;
            if (lean > LEAN_MOST) {
                lean = LEAN_MOST;
            }
            RiderMovePart(p, 1, lean / 2);
        }
        if (distance < 0x1000 && p->roll == 0) {
            switch (race->course) {
            default:
                if (TaskStart(LiftSeatLoad, 0, 0, 0xD3) != NULL) {
                    p->place_x = target.x;
                    p->place_z = target.z;
                    p->rider_state_step++;
                    p->state_wait = 0x2F;
                    race->goal_state &= 2;
                }
                break;
            case COURSE_CARRIED:
                if (LiftFlyerMake(p) != 0) {
                    p->place_x = target.x;
                    p->place_z = target.z;
                    p->rider_state_step = 8;
                    p->state_wait = 0xE;
                    p->shell_touched &= ~0xE;
                    race->goal_state &= 2;
                }
                break;
            case COURSE_SPUN:
                race->spinning_up++;
                p->place_x = target.x;
                p->place_z = target.z;
                p->rider_state_step = 0xF;
                p->state_wait = 0xA;
                p->shell_touched &= ~0xE;
                break;
            }
        }
        break;
    }
    return 0;
}

/*
 * @routine 820B6D14 LiftRideGetOn
 * WHAT IT DOES: The rider waits for the lift, and in the last frames gets on.
 * HOW: Counts state_wait down; below 0x12 he moves with the lift and throws up no snow.
 * Entry: the rider. Exit: 0; the next step when the time is over.
 */
s32 LiftRideGetOn(Player *p) {
    Race *race;
    CourseEnds *ends;

    race = SceneMemory();
    ends = CourseFactsFind(race->course);
    BodyStraighten(p);
    if (p->state_wait != 0) {
        p->state_wait--;
    } else {
        p->state_wait = 0xB4;
        p->rider_state_step++;
    }
    if (p->state_wait < 0x12) {
        p->rider_flags |= NO_SPRAY;
        PointTurn(&lift_dark_way, RIDER_TURN(p), &p->speed_x);
    }
    RiderMove(p);
    RiderMoveOnce(p, 0xD);
    return 0;
}

/*
 * @routine 820B6DB8 LiftRideGoUp
 * WHAT IT DOES: The lift takes the rider up from the end of the course.
 * HOW: Moves him the way he looks; 0x11 frames before the end his picture begins to go dark.
 * Entry: the rider. Exit: 0; the next step when the time is over.
 */
s32 LiftRideGoUp(Player *p) {
    Vec3i unused_place;
    Xform unused_turn;
    Race *race;
    CourseEnds *ends;

    race = SceneMemory();
    ends = CourseFactsFind(race->course);
    BodyStraighten(p);
    PointTurn(&lift_up_way, RIDER_TURN(p), &p->speed_x);
    RiderMove(p);
    if (p->state_wait != 0) {
        p->state_wait--;
        if (p->state_wait == 0x11) {
            ViewFadeById(p->rider_number, 0xFF, 0x10);
        }
    } else {
        p->rider_state_step++;
        p->rider_state_part = 0;
    }
    RiderMoveOnce(p, 0xD);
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
    Xform unused;
    Race *race;
    CourseEnds *ends;

    race = SceneMemory();
    ends = CourseFactsFind(race->course);
    if (p->rider_state_part == 0) {
        p->turn = HALF_TURN;
        p->rider_flags |= PLACED;
        p->lap_goal_order = 0;
        p->ground_cell = 0;
        p->rider_state_part++;
        p->lap++;
        TurnY(RIDER_TURN(p), HALF_TURN);
        PointTurn(&lift_exit_place, RIDER_TURN(p), &behind);
        p->place_x = ends->top.x + behind.x;
        p->place_y = ends->top.y + behind.y;
        p->place_z = ends->top.z + behind.z;
        *(Vec3i *)&p->last_place_x = *(Vec3i *)&p->place_x;
        p->camera_reset = 1;
        p->state_wait = 0x32;
        ViewFadeById(p->rider_number, 0, 0x10);
        if (p->by_computer == 0 && p->lap == race->last_lap) {
            SlidingBannerMake(p->rider_number);
        }
    }
    BodyStraighten(p);
    PointTurn(&lift_up_way, RIDER_TURN(p), &p->speed_x);
    RiderMove(p);
    if (p->state_wait != 0) {
        p->state_wait--;
    } else {
        p->state_wait = 0x2C;
        p->rider_state_step++;
    }
    RiderMoveOnce(p, 0xD);
    return 0;
}

/*
 * @routine 820B6FE8 LiftRideGetOff
 * WHAT IT DOES: The rider leaves the lift and rides again.
 * HOW: Goes on for state_wait frames, then takes back what the lift had set and lets him go.
 * Entry: the rider. Exit: 0.
 */
s32 LiftRideGetOff(Player *p) {
    Race *race;
    CourseEnds *ends;

    race = SceneMemory();
    ends = CourseFactsFind(race->course);
    PointTurn(&lift_dark_way, RIDER_TURN(p), &p->speed_x);
    RiderMove(p);
    BodyStraighten(p);
    if (p->state_wait != 0) {
        p->state_wait--;
    } else {
        p->rider_flags &= ~LIFT_FLAGS;
        RiderRideOn(p);
    }
    RiderMoveOnce(p, 0xD);
    return 0;
}

/*
 * @routine 820B7078 LiftRideCarrierCrouch
 * WHAT IT DOES: The rider crouches before he jumps to the one who will carry him.
 * HOW: Stands still for state_wait frames, then notes where he jumps from and how fast.
 * Entry: the rider. Exit: 0; the next step, the place at 0x470, the climb state_speed.
 */
s32 LiftRideCarrierCrouch(Player *p) {
    p->speed_x = 0;
    p->speed_z = 0;
    p->speed_y -= FALL;
    RiderMove(p);
    BodyStraighten(p);
    RiderMoveOnce(p, 3);
    p->state_wait--;
    if (p->state_wait == 0) {
        p->rider_state_step++;
        p->rider_state_part = 0;
        *(Vec3i *)&p->jump_start[4] = *(Vec3i *)&p->place_x;
        p->jump_height = 0;
        p->state_speed = 0x30000;
        p->state_wait = 0;
    }
    return 0;
}

/*
 * @routine 820B7108 LiftRideCarrierJump
 * WHAT IT DOES: The rider jumps on to the one who carries him.
 * HOW: In 0x10 frames his height goes over from his own to that of the place carrier_x, more in each frame, and the jump is laid on top.
 * Entry: the rider. Exit: 0; the next step when he is there.
 */
s32 LiftRideCarrierJump(Player *p) {
    u32 base_y;

    p->state_height = (p->carrier_y - p->state_height) * p->state_wait / 16 + p->state_height;
    p->jump_height += p->state_speed;
    base_y = p->state_height;
    p->state_wait++;
    p->state_speed -= FALL;
    p->place_y = base_y + p->jump_height;
    BodyStraighten(p);
    RiderMoveOnce(p, 4);
    if (p->state_wait == 0x10) {
        p->rider_flags |= NO_SPRAY;
        p->rider_state_step++;
        p->rider_state_part = 0;
        SoundAt(&p->place_x, SOUND_LAND);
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
    p->place_x = p->carrier_x;
    p->place_y = p->carrier_y;
    p->place_z = p->carrier_z;
    p->pitch_angle = p->carrier_pitch;
    if (RiderMoveOnce(p, 5) != 0) {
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
    Race *race;

    race = SceneMemory();
    p->place_x = p->carrier_x;
    p->place_y = p->carrier_y;
    p->place_z = p->carrier_z;
    p->pitch_angle = p->carrier_pitch;
    if (p->shell_touched & CARRY_FADE) {
        p->shell_touched &= ~CARRY_FADE;
        ViewFadeById(p->rider_number, 0xFF, 0x10);
    }
    if (p->shell_touched & CARRY_AT_TOP) {
        p->turn = HALF_TURN;
        p->rider_state_step++;
        p->rider_flags |= PLACED;
        p->lap++;
        p->lap_goal_order = 0;
        p->ground_cell = 0;
        *(Vec3i *)&p->last_place_x = *(Vec3i *)&p->place_x;
        p->camera_reset = 1;
        ViewFadeById(p->rider_number, 0, 0x10);
        if (p->by_computer == 0 && p->lap == race->last_lap) {
            SlidingBannerMake(p->rider_number);
        }
    }
    RiderMoveOnce(p, 0);
    return 0;
}

/*
 * @routine 820B735C LiftRideCarrierGoOn
 * WHAT IT DOES: The rider is carried on from the top until he is let go.
 * HOW: Keeps to the place he is given and waits for the mark in shell_touched.
 * Entry: the rider. Exit: 0; the next step then.
 */
s32 LiftRideCarrierGoOn(Player *p) {
    p->place_x = p->carrier_x;
    p->place_y = p->carrier_y;
    p->place_z = p->carrier_z;
    p->pitch_angle = p->carrier_pitch;
    RiderMoveOnce(p, 0);
    if (p->shell_touched & CARRY_LETS_GO) {
        p->state_wait = 6;
        p->rider_state_step++;
    }
    return 0;
}

/*
 * @routine 820B73CC LiftRideCarrierCrouchOff
 * WHAT IT DOES: The rider crouches to jump off the one who carries him.
 * HOW: Keeps to the place he is given for state_wait frames.
 * Entry: the rider. Exit: 0; the next step then.
 */
s32 LiftRideCarrierCrouchOff(Player *p) {
    p->place_x = p->carrier_x;
    p->place_y = p->carrier_y;
    p->place_z = p->carrier_z;
    p->pitch_angle = p->carrier_pitch;
    RiderMoveOnce(p, 3);
    p->state_wait--;
    if (p->state_wait == 0) {
        p->state_wait = 0xE;
        p->rider_state_part = 0;
        p->rider_state_step++;
    }
    return 0;
}

/*
 * @routine 820B7444 LiftRideCarrierJumpOff
 * WHAT IT DOES: The rider jumps off and rides again.
 * HOW: Goes up and down the course at a set speed, falling; after state_wait frames what the lift had set is taken back.
 * Entry: the rider. Exit: 0.
 */
s32 LiftRideCarrierJumpOff(Player *p) {
    if (p->rider_state_part == 0) {
        p->speed_z = -0x80000;
        p->speed_x = 0;
        p->speed_y = 0x30000;
        p->rider_state_part++;
    }
    p->speed_y -= FALL;
    RiderMove(p);
    BodyStraighten(p);
    if (p->state_wait != 0) {
        p->state_wait--;
    } else {
        p->rider_flags &= ~LIFT_FLAGS;
        RiderRideOn(p);
    }
    RiderMoveOnce(p, 4);
    return 0;
}

/*
 * @routine 820B74E4 LiftRideSpinWait
 * WHAT IT DOES: The rider stands where he will be spun up.
 * HOW: Waits state_wait frames, then starts what spins him and its sound.
 * Entry: the rider. Exit: 0; the next step then.
 */
s32 LiftRideSpinWait(Player *p) {
    p->speed_x = 0;
    p->speed_z = 0;
    p->speed_y -= FALL;
    RiderMove(p);
    BodyStraighten(p);
    RiderMoveRepeat(p, 0);
    p->state_wait--;
    if (p->state_wait == 0) {
        p->rider_state_step++;
        p->rider_state_part = 0;
        p->state_wait = 0;
        LightSheetMake(0);
        SoundAt(&p->place_x, SOUND_JUMP);
    }
    return 0;
}

/*
 * @routine 820B756C LiftRideSpinBegin
 * WHAT IT DOES: The rider begins to spin, faster and faster.
 * HOW: state_wait is the speed; it grows by 0x10 a frame up to 0x400.
 * Entry: the rider. Exit: 0; the next step at full speed.
 */
s32 LiftRideSpinBegin(Player *p) {
    p->speed_x = 0;
    p->speed_z = 0;
    p->speed_y -= FALL;
    RiderMove(p);
    BodyStraighten(p);
    RiderMoveRepeat(p, 0);
    p->turn += p->state_wait;
    p->state_wait += 0x10;
    if (p->state_wait == 0x400) {
        p->state_wait = 0xA;
        p->rider_state_step++;
    }
    return 0;
}

/*
 * @routine 820B75F4 LiftRideSpinFull
 * WHAT IT DOES: The rider spins at full speed before he is drawn out.
 * HOW: After state_wait frames his width and height are set to 1 and the mark is set that has him drawn by them.
 * Entry: the rider. Exit: 0; the next step then.
 */
s32 LiftRideSpinFull(Player *p) {
    Race *race;

    race = SceneMemory();
    p->speed_x = 0;
    p->speed_z = 0;
    p->speed_y -= FALL;
    RiderMove(p);
    BodyStraighten(p);
    RiderMoveRepeat(p, 0);
    p->turn += 0x400;
    p->state_wait--;
    if (p->state_wait == 0) {
        p->rider_state_step++;
        p->stretch_width = 0x2000;
        p->stretch_height = 0x2000;
        p->state_wait = 0xA;
        p->rider_flags |= SQUASHED;
        race->goal_state &= 2;
        SoundAt(&p->place_x, SOUND_SPIN);
    }
    return 0;
}

/*
 * @routine 820B76BC LiftRideSpinVanish
 * WHAT IT DOES: The spinning rider is drawn out to a line and is gone.
 * HOW: He gets thinner and taller by an eighth a frame; at no width at all his picture goes dark.
 * Entry: the rider. Exit: 0; the next step then.
 */
s32 LiftRideSpinVanish(Player *p) {
    Race *race;

    race = SceneMemory();
    p->speed_x = 0;
    p->speed_z = 0;
    p->speed_y -= FALL;
    RiderMove(p);
    BodyStraighten(p);
    RiderMoveRepeat(p, 0);
    p->stretch_width -= 0x400;
    p->turn += 0x400;
    p->stretch_height += 0x400;
    if (p->stretch_width == 0) {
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

    race = SceneMemory();
    p->speed_x = 0;
    p->speed_z = 0;
    p->speed_y -= FALL;
    RiderMove(p);
    BodyStraighten(p);
    RiderMoveRepeat(p, 0);
    p->turn += 0x400;
    p->state_wait--;
    if (p->state_wait == 0) {
        p->rider_state_step++;
        race->spinning_up--;
    }
    return 0;
}

/*
 * @routine 820B781C LiftRideSpinComeBack
 * WHAT IT DOES: The spun rider comes back at the top, where a new lap begins for him.
 * HOW: The first time as LiftRideComeOut, but on the very top; then he gets wider and lower by an eighth a frame until he is himself again.
 * Entry: the rider. Exit: 0; the next step then.
 */
s32 LiftRideSpinComeBack(Player *p) {
    Vec3i unused_place;
    Xform unused_turn;
    Race *race;
    CourseEnds *ends;

    race = SceneMemory();
    ends = CourseFactsFind(race->course);
    if (p->rider_state_part == 0) {
        p->turn = 0xE00;
        p->rider_flags |= PLACED;
        p->lap_goal_order = 0;
        p->ground_cell = 0;
        p->rider_state_part++;
        p->lap++;
        TurnY(RIDER_TURN(p), 0xE00);
        p->place_x = ends->top.x;
        p->place_y = ends->top.y;
        p->place_z = ends->top.z;
        *(Vec3i *)&p->last_place_x = *(Vec3i *)&p->place_x;
        p->camera_reset = 2;
        ViewFadeById(p->rider_number, 0, 0x10);
        if (p->by_computer == 0 && p->lap == race->last_lap) {
            SlidingBannerMake(p->rider_number);
        }
        SoundAt(&p->place_x, SOUND_JUMP);
    }
    BodyStraighten(p);
    RiderMoveRepeat(p, 0);
    p->stretch_width += 0x400;
    p->turn += 0x400;
    p->stretch_height -= 0x400;
    p->state_wait = 0x400;
    if (p->stretch_width == 0x2000) {
        p->rider_flags &= ~SQUASHED;
        p->rider_state_step++;
    }
    p->rider_flags |= HELD;
    return 0;
}

/*
 * @routine 820B7998 LiftRideSpinSlowDown
 * WHAT IT DOES: The rider's spinning runs down.
 * HOW: state_wait, the speed, falls by 0x10 a frame.
 * Entry: the rider. Exit: 0; the next step when he stands.
 */
s32 LiftRideSpinSlowDown(Player *p) {
    Race *race;

    race = SceneMemory();
    BodyStraighten(p);
    RiderMoveRepeat(p, 0);
    p->turn += p->state_wait;
    p->state_wait -= 0x10;
    if (p->state_wait == 0) {
        p->state_wait = 6;
        p->rider_state_step++;
        race->spinning_down--;
    }
    p->rider_flags |= HELD;
    return 0;
}

/*
 * @routine 820B7A30 LiftRideSpinCrouch
 * WHAT IT DOES: The rider crouches before he jumps down to the course.
 * HOW: Counts state_wait down.
 * Entry: the rider. Exit: 0; the next step then.
 */
s32 LiftRideSpinCrouch(Player *p) {
    RiderMoveOnce(p, 3);
    p->state_wait--;
    if (p->state_wait == 0) {
        p->state_wait = 0xE;
        p->rider_state_part = 0;
        p->rider_state_step++;
    }
    p->rider_flags |= HELD;
    return 0;
}

/*
 * @routine 820B7A94 LiftRideSpinJump
 * WHAT IT DOES: The rider jumps down to the course and rides again.
 * HOW: As LiftRideCarrierJumpOff, with the mark HELD set in each frame.
 * Entry: the rider. Exit: 0.
 */
s32 LiftRideSpinJump(Player *p) {
    if (p->rider_state_part == 0) {
        p->speed_z = -0x80000;
        p->speed_x = 0;
        p->speed_y = 0x30000;
        p->rider_state_part++;
    }
    p->rider_flags |= HELD;
    p->speed_y -= FALL;
    RiderMove(p);
    BodyStraighten(p);
    if (p->state_wait != 0) {
        p->state_wait--;
    } else {
        p->rider_flags &= ~LIFT_FLAGS;
        RiderRideOn(p);
    }
    RiderMoveOnce(p, 4);
    return 0;
}
