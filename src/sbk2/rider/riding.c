/* Riding: down the course on the snow, through the air, along a wall, and the
 * wait for the start signal. */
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

/* a rider's field read with the sign it has here */
#define S8(field) (*(s8 *)&(field))
#define S16(field) (*(s16 *)&(field))
#define U16(field) (*(u16 *)&(field))

/* rider_flags */
#define AIRBORNE 0x1
#define BACKWARDS 0x2             /* rides with the other end of the board ahead */
#define HALF_SPEED 0x10
#define NEAR_WALLS 0x20           /* the walls let it come closer for a while */
#define ON_SLOPE 0x40             /* is tilted as the ground is in this frame */
#define ON_LIFT 0x180             /* does not touch the others, nor the course */
#define TUMBLES 0x800             /* the body is turned by a flip */
#define IN_TRICK 0x1000
#define IN_FLIP 0x4000
#define IN_GRAB 0x8000
#define WAS_AIRBORNE 0x10000
#define ON_WALL 0x20000
#define AT_GOAL 0x80000
#define SPECIAL_WON 0x100000
#define FAR_BEHIND 0x1000000

#define FULL_TURN 0x2000
#define HALF_TURN 0x1000
#define TURN_MASK 0x1FFF

/* buttons_held, buttons_pressed */
#define BUTTON_A 0x8000
#define BUTTON_B 0x4000
#define BUTTON_UP 0x8
#define BUTTON_DOWN 0x4
#define BUTTON_LEFT 0x2
#define BUTTON_RIGHT 0x1

/* rider_state_kind while rider_state says that the rider rides */
enum {
    RIDE_ON_SNOW = 0, RIDE_IN_AIR = 1, RIDE_TURN_ROUND = 2, RIDE_LAND = 3, RIDE_JUMP = 4, RIDE_AT_START = 5,
    RIDE_ON_WALL = 6, RIDE_PAST_GOAL = 7
};

enum { TRICK_CHOICE = 5 };        /* the step of RIDE_JUMP in which a trick may begin */
enum { ANIM_RIDE = 0, ANIM_LEAN_BACK = 1, ANIM_LEAN_AHEAD = 2, ANIM_HIT_WALL = 0x21, ANIM_ALONG_WALL = 0x22 };

extern s32 (*ride_parts[])(Player *);

void ItemGiveFastHelper(Player *p);
void ItemUseUpdate(Player *p);
void VoiceWhenFreeFourth(Player *p);
s32 GoalReachLap(Player *p);
s32 GoalIsNear(Player *p);
void RiderMoveRepeat(Player *p, s32 motion);
s32 RiderMoveOnce(Player *p, s32 motion);
void RiderMovePart(Player *p, s32 motion, s32 amount);
void RiderFaceSet(Player *p, s32 face, s32 frames);
s32 Sine(s16 angle);
s32 Cosine(s16 angle);
void PointTurnY(Vec3i *from, s16 angle, Vec3i *to);
s32 SquareRootLong(s64 square);
s16 DirectionBetween(s32 x, s32 z, s32 to_x, s32 to_z);
void RiderSetPart(Player *p, s32 part);
void RiderRideOn(Player *p);
void RiderMoveBoosted(Player *p);
void RiderMove(Player *p);
s32 RideMustTurnRound(Player *p, s32 along);
void TrickClear(Player *p);
void BodyStraightenInAir(Player *p);
s32 BoardFriction(Player *p, s32 ahead, s32 back, s32 across);
void LiftTakeRider(Player *p);
void ComputerAim(Player *p);
s32 ComputerChooseDeed(Player *p);

/*
 * @routine 820B12C0 RideRun
 * WHAT IT DOES: Runs a rider that rides.
 * HOW: Each part of riding has its routine.
 * Entry: the rider. Exit: true when the new part is to run in this frame too.
 */
s32 RideRun(Player *p) {
    return ride_parts[p->rider_state_kind](p);
}

/*
 * @routine 820B12F0 RideWaitAtStart
 * WHAT IT DOES: Lets a rider wait at the start.
 * HOW: Counts from the frame B is pressed; when the signal comes, at least nine frames later earns a flying start.
 *   The demo modes do not listen. Until then the rider only stands on the ground.
 * Entry: the rider. Exit: true when it is off.
 */
s32 RideWaitAtStart(Player *p) {
    Race *race;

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
    p->speed_x = 0;
    p->speed_z = 0;
    p->speed_y -= p->gravity;
    RiderMove(p);
    RiderMoveRepeat(p, ANIM_RIDE);
    return 0;
}

/*
 * @routine 820B13D4 RideAlongWall
 * WHAT IT DOES: Takes a rider along a wall it has run into.
 * HOW: Until the wall is left. After four frames it cries out. The body turns to the wall and the speed keeps only what goes along it.
 * Entry: the rider. Exit: true when it is off the wall.
 */
s32 RideAlongWall(Player *p) {
    Vec3i along;

    if (!(p->rider_flags & ON_WALL)) {
        RiderRideOn(p);
        return 1;
    }
    if (p->rider_state_step == 0) {
        p->rider_state_step++;
        if (p->speed_y > 0) {
            p->speed_y = 0;
        }
        p->state_wait = 0;
    }
    if (p->state_wait < 4) {
        p->state_wait++;
    } else if (p->state_wait == 4) {
        VoiceWhenFreeFourth(p);
        p->state_wait++;
    }
    p->board_tilt = 0;
    p->roll = 0;
    p->body_sway = 0;
    if (p->rider_flags & BACKWARDS) {
        p->pitch_angle = p->slab_pitch;
        p->turn = p->slab_turn;
    } else {
        p->pitch_angle = -p->slab_pitch;
        p->turn = p->slab_turn + HALF_TURN;
    }
    PointTurnY((Vec3i *)&p->speed_x, -p->slab_turn, &along);
    along.x = 0;
    PointTurnY(&along, p->slab_turn, (Vec3i *)&p->speed_x);
    p->speed_y -= p->gravity;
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
 * WHAT IT DOES: Rides a rider down the snow for a frame.
 * HOW: First what ends it: the goal, a wall, no ground, a jump (for a computer rider also one to get going again), the lift. The board
 *   tilts after the stick, or for a computer rider after the way to its next point. Friction eats the speed. Fast enough, the tilt and the
 *   speed give a circle, and the heading turns as far as the speed goes round it; slow, the stick turns the rider on the spot. The body sways after
 *   the board and leans with the speed in curves, which picks how much of a leaning motion is shown.
 * Entry: the rider. Exit: true when another part is to run in this frame.
 */
s32 RideOnSnow(Player *p) {
    Vec3i sway;
    Xform unused[5];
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
    s16 lean;

    race = SceneMemory();
    if (p->rider_flags & AT_GOAL) {
        RiderSetPart(p, RIDE_PAST_GOAL);
        return 1;
    }
    if (p->rider_flags & ON_WALL) {
        RiderSetPart(p, RIDE_ON_WALL);
        return 1;
    }
    if (p->rider_flags & AIRBORNE) {
        RiderSetPart(p, RIDE_IN_AIR);
        return 1;
    }
    speed = SquareRootLong((s64)p->speed_x * p->speed_x + (s64)p->speed_y * p->speed_y + (s64)p->speed_z * p->speed_z);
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

    if (p->is_computer == 0) {
        steer = -S8(p->stick_across) * 50;
        if (S8(p->stick_across) == 7 && p->stick_along < 0) {
            steer += p->stick_along * 50;
        }
        if (S8(p->stick_across) == -7 && p->stick_along < 0) {
            steer -= p->stick_along * 50;
        }
    } else {
        ComputerAim(p);
        steer = (DirectionBetween(p->aim_x, p->aim_z, p->place_x, p->place_z) - p->turn) & TURN_MASK;
        if (steer > HALF_TURN) {
            steer -= FULL_TURN;
        }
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
    } else {
        steer /= 8;
    }
    p->board_tilt += steer;
    p->speed_y -= p->gravity;
    along = BoardFriction(p, 0x200, 0x200, p->friction_across);

    if (speed > 0x10000) {
        turn = S16(p->board_tilt) / 2 * p->turn_sharpness / 125;
        if (turn != 0) {
            grip = along;
            if (grip < 0) {
                grip = -grip;
            }
            grip = (grip + 0x1FF) >> 7;
            if (grip != 0) {
                radius = (s64)p->turn_width * grip * grip / turn;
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
                    /* from the middle of the circle to where the rider would be, brought back onto the circle */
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
                    steer &= TURN_MASK;
                    if (steer > HALF_TURN) {
                        steer -= FULL_TURN;
                    }
                    if (steer > 0x100) {
                        steer = 0x100;
                    }
                    if (steer < -0x100) {
                        steer = -0x100;
                    }
                    p->turn += steer;
                }
            }
        }
    } else {
        p->turn -= S8(p->stick_across) * 4;
    }

    sway.x = (s64)Sine(p->board_tilt) * 0x60;
    sway.z = (s64)Cosine(p->board_tilt) * 0x60;
    if (!(p->rider_flags & BACKWARDS)) {
        sway.x = -sway.x;
    }
    sway.x -= p->body_sway;
    if (sway.x > 0x6000) {
        sway.x = 0x6000;
    }
    if (sway.x < -0x6000) {
        sway.x = -0x6000;
    }
    p->body_sway += sway.x;
    if (RideMustTurnRound(p, along)) {
        RiderSetPart(p, RIDE_TURN_ROUND);
    }
    RiderMoveBoosted(p);

    if (speed > 0x80000) {
        speed = 0x80000;
    }
    if (p->rider_flags & BACKWARDS) {
        speed = -speed;
    }
    speed = speed * -S16(p->board_tilt) / 350;
    speed >>= 9;
    if (speed > 0x400) {
        speed = 0x400;
    }
    if (speed < -0x400) {
        speed = -0x400;
    }
    speed -= p->roll;
    if (speed > 0x50) {
        speed = 0x50;
    }
    if (speed < -0x50) {
        speed = -0x50;
    }
    p->roll += speed;
    if (p->roll >= -7 && p->roll <= 7) {
        p->roll = 0;
    }
    lean = p->roll;
    if (lean == 0) {
        RiderMoveRepeat(p, ANIM_RIDE);
    } else if (lean > 0) {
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
    ItemUseUpdate(p);
    return 0;
}

/*
 * @routine 820B1DA0 RideInAir
 * WHAT IT DOES: Takes a rider through the air when it has not jumped.
 * HOW: A pressed direction of the trick buttons turns it into a jump with tricks. On the ground again, more than ten frames in the
 *   air make a landing. The heading still turns a little; the way on loses one part in 128 a frame, and the body straightens out after ten frames.
 * Entry: the rider. Exit: true when another part is to run in this frame.
 */
s32 RideInAir(Player *p) {
    s32 turn;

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
    if (p->is_computer != 0) {
        ComputerAim(p);
        turn = DirectionBetween(p->aim_x, p->aim_z, p->place_x, p->place_z);
        turn = (turn - S16(p->turn)) & TURN_MASK;
        if (turn > HALF_TURN) {
            turn -= FULL_TURN;
        }
        if (turn > 0x40) {
            turn = 0x40;
        }
        if (turn < -0x40) {
            turn = -0x40;
        }
        p->turn += turn;
    } else {
        p->turn -= S8(p->stick_across) * 4;
    }
    p->speed_y -= p->gravity;
    p->speed_x -= p->speed_x >> 7;
    p->speed_z -= p->speed_z >> 7;
    if (p->rider_state_part > 10) {
        BodyStraightenInAir(p);
    }
    RiderMoveBoosted(p);
    turn = p->roll;
    if (turn >= 0) {
        if (turn > 0x400) {
            turn = 0x400;
        }
        RiderMovePart(p, ANIM_LEAN_AHEAD, turn / 2);
    } else {
        turn = -turn;
        if (turn > 0x400) {
            turn = 0x400;
        }
        RiderMovePart(p, ANIM_LEAN_BACK, turn / 2);
    }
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
