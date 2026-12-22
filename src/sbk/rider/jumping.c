/* What a rider does to jump: bending down, springing off, and flying without
 * a trick. */
#include "sbk.h"

#define HOLDING 0x10              /* flags: bends down as long as the button is held */
#define PAST_GOAL 0x40            /* flags */
#define OFF_GROUND 0x200          /* flags */
#define SWITCHED 0x400            /* flags: rides with the other foot ahead */
#define BUSY 0x800                /* flags: landing now is a fall */
#define TURN_STEPS 6              /* frames to turn the board round */
#define JUMP_LOWEST 0x40000
#define JUMP_FULL 0x46000
#define JUMP_SPECIAL 0x50000

typedef struct Course {
    s16 end_segment;                /* the piece the goal lies on */
    u8 pad02[0x3E];
    s32 goal_x;
    s32 goal_z;
} Course; /* 0x48 */

extern Course course_info[];
extern void (*jump_parts[2])(Player *);   /* bending down, holding and springing */
extern s16 course;
extern u8 opening_scene_on;

s32 DirectionBetween(s32 from_x, s32 from_z, s32 to_x, s32 to_z);
void SoundRequestOnce(s16 sound, Vec3i *place, s16 volume, s16 priority);
void SegmentAimFind(s32 path, s32 x, s32 z, s32 *goal_x, s32 *goal_z, s32 line, s32 rider);
void RiderMotionStart(Player *p, s32 animation);
s32 RiderMotionOnce(Player *p);
s32 RiderMotionUpperOnce(Player *p);
void TrickRunsClear(Player *p);
s32 TrickInputRead(Player *p);
void RiderShotFire(Player *p);
s32 RiderLeanIntoTurn(Player *p, s32 speed, s16 steer);
void RiderLimitSpeed(Vec3i *move, Player *p);
void RiderPushAndFriction(Player *p, s32 push, s32 boost, s32 across, s32 ahead, s32 back);
void RiderShout(Player *p, s16 kind);
void RiderBoardSound(Player *p);
void GrabReset(Player *p);
void GrabStep(Player *p);

/*
 * @routine 8008DC2C RiderFlyPlainJump
 * WHAT IT DOES: Flying after a plain jump.
 * HOW: Until a grab starts, the stick turns the rider by 0x18 a frame, and a
 *   computer rider turns towards its next point by as much at most.
 * Entry: the rider. Exit: nothing.
 */
void RiderFlyPlainJump(Player *p) {
    s32 unused;
    s32 goal_x;
    s32 goal_z;
    s16 steer;
    s32 spare[1];

    if (p->state_step == 0) {
        if (p->motion != 4) {
            RiderMotionStart(p, 4);
        }
        p->state_step++;
        p->flags |= OFF_GROUND;
        p->stance_height = 0;
        GrabReset(p);
        p->trick_kind = 0;
    }
    if (p->grab_step == 0) {
        RiderShotFire(p);
        if (p->by_computer == 0) {
            if (p->stick_x > 0) {
                p->heading -= 0x18;
            }
            if (p->stick_x < 0) {
                p->heading += 0x18;
            }
        } else {
            SegmentAimFind(p->path_piece, p->pos.x, p->pos.z, &goal_x, &goal_z, p->rider_number, p->number);
            steer = (DirectionBetween(p->pos.x, p->pos.z, goal_x, goal_z) - p->heading) & 0xFFF;
            if (steer > 0x800) {
                steer -= 0x1000;
            }
            if (steer > 0x18) {
                steer = 0x18;
            }
            if (steer < -0x18) {
                steer = -0x18;
            }
            p->heading += steer;
        }
        RiderMotionOnce(p);
    }
    GrabStep(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    if (p->hit_other != 0) {
        RiderShout(p, 5);
    }
}

/*
 * @routine 8008DE1C RiderFlyOffEdge
 * WHAT IT DOES: Flying without having jumped, as off an edge.
 * HOW: As RiderFlyPlainJump, but the animation and the lean stay as they were.
 * Entry: the rider. Exit: nothing.
 */
void RiderFlyOffEdge(Player *p) {
    s32 unused;
    s32 goal_x;
    s32 goal_z;
    s16 steer;
    s32 spare[1];

    if (p->state_step == 0) {
        p->state_step++;
        p->flags |= OFF_GROUND | 8;
        p->stance_height = 0;
        p->state_value = 0;
        GrabReset(p);
        p->trick_kind = 0;
    }
    if (p->grab_step == 0) {
        RiderShotFire(p);
        if (p->by_computer == 0) {
            if (p->stick_x > 0) {
                p->heading -= 0x18;
            }
            if (p->stick_x < 0) {
                p->heading += 0x18;
            }
        } else {
            SegmentAimFind(p->path_piece, p->pos.x, p->pos.z, &goal_x, &goal_z, p->rider_number, p->number);
            steer = (DirectionBetween(p->pos.x, p->pos.z, goal_x, goal_z) - p->heading) & 0xFFF;
            if (steer > 0x800) {
                steer -= 0x1000;
            }
            if (steer > 0x18) {
                steer = 0x18;
            }
            if (steer < -0x18) {
                steer = -0x18;
            }
            p->heading += steer;
        }
    }
    GrabStep(p);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    if (p->hit_other != 0) {
        RiderShout(p, 5);
    }
}

/*
 * @routine 8008DFD0 RiderJump
 * WHAT IT DOES: The state of getting ready to jump.
 * HOW: Its two parts through a table by state_step.
 * Entry: the rider. Exit: nothing.
 */
void RiderJump(Player *p) {
    jump_parts[p->state_step](p);
}

/*
 * @routine 8008E008 RiderJumpBendDown
 * WHAT IT DOES: The first part of a jump: bending down.
 * HOW: Lowers the body from 0x40000 by 0x20000 a frame, then goes on to the
 *   second part. The board still turns round when the rider goes backwards, and
 *   the trick's buttons are read already. Letting go early is remembered.
 * Entry: the rider. Exit: nothing.
 */
void RiderJumpBendDown(Player *p) {
    s32 boost;
    s16 away;

    if (p->state_part == 0) {
        p->state_part++;
        p->state_timer = JUMP_LOWEST;
        p->flags |= HOLDING;
        RiderMotionStart(p, 5);
        TrickRunsClear(p);
        p->stance_height = 0x40000;
        p->trick_kind = 0;
        p->turn_round_steps = 0;
        p->jump_wait = 0;
    }
    if (p->by_computer == 0) {
        if (p->path_piece == course_info[course].end_segment && !(p->flags & PAST_GOAL)) {
            away = (DirectionBetween(p->pos.x, p->pos.z, course_info[course].goal_x, course_info[course].goal_z) - p->heading + 0x400) & 0xFFF;
            if (away < 0x800) {
                if (p->flags & SWITCHED) {
                    p->flags &= ~SWITCHED;
                    p->turn_round_steps = TURN_STEPS - p->turn_round_steps;
                }
            } else {
                if (!(p->flags & SWITCHED)) {
                    p->flags |= SWITCHED;
                    p->turn_round_steps = TURN_STEPS - p->turn_round_steps;
                }
            }
        } else {
            if (p->speed_along < -0x8000 && (p->flags & SWITCHED)) {
                p->flags &= ~SWITCHED;
                p->turn_round_steps = TURN_STEPS - p->turn_round_steps;
            }
            if (p->speed_along > 0x8000 && !(p->flags & SWITCHED)) {
                p->flags |= SWITCHED;
                p->turn_round_steps = TURN_STEPS - p->turn_round_steps;
            }
        }
    }
    if (p->turn_round_steps != 0) {
        p->turn_round_steps--;
        RiderMotionStart(p, p->turn_round_steps + 8);
    } else if (p->motion != 5) {
        RiderMotionStart(p, 5);
    }
    RiderShotFire(p);
    RiderMotionUpperOnce(p);
    if (p->stance_height != 0) {
        if (p->stance_height < 0x20000) {
            p->stance_height = 0;
        } else {
            p->stance_height -= 0x20000;
        }
    } else {
        p->state_step++;
    }
    if (p->by_computer == 0 && !(p->pad_held & 0x8000)) {
        p->flags &= ~HOLDING;
    }
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->gravity;
    boost = 0;
    if (p->fan_time != 0) {
        boost = -0x8000;
        if (p->fan_side != 0) {
            boost = 0x8000;
        }
    }
    RiderPushAndFriction(p, 0, boost, p->friction_across, p->friction_ahead, p->friction_back);
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    TrickInputRead(p);
    RiderBoardSound(p);
    if (p->hit_other != 0) {
        RiderShout(p, 5);
    }
}

/*
 * @routine 8008E350 RiderJumpHoldAndSpring
 * WHAT IT DOES: The second part of a jump: holding low, then springing off into
 *   the trick the buttons made.
 * HOW: The jump grows by 0x2000 a frame while the button is held, up to 0x46000.
 *   Letting go pushes the rider ahead, more after a wait of 60 frames and in the
 *   first frames of a race. TrickInputRead gives the trick: 0 a plain jump,
 *   1 to 8 the plain tricks, 9 to 34 the special ones, which jump higher.
 *   A jump too small has none. state becomes the trick's state, trick_kind its number
 *   for the scoring.
 * Entry: the rider. Exit: nothing.
 */
void RiderJumpHoldAndSpring(Player *p) {
    s32 push;
    s32 boost;
    s32 trick;
    s16 away;

    push = 0;
    if (p->by_computer == 0) {
        if (p->path_piece == course_info[course].end_segment && !(p->flags & PAST_GOAL)) {
            away = (DirectionBetween(p->pos.x, p->pos.z, course_info[course].goal_x, course_info[course].goal_z) - p->heading + 0x400) & 0xFFF;
            if (away < 0x800) {
                if (p->flags & SWITCHED) {
                    p->flags &= ~SWITCHED;
                    p->turn_round_steps = TURN_STEPS - p->turn_round_steps;
                }
            } else {
                if (!(p->flags & SWITCHED)) {
                    p->flags |= SWITCHED;
                    p->turn_round_steps = TURN_STEPS - p->turn_round_steps;
                }
            }
        } else {
            if (p->speed_along < -0x8000 && (p->flags & SWITCHED)) {
                p->flags &= ~SWITCHED;
                p->turn_round_steps = TURN_STEPS - p->turn_round_steps;
            }
            if (p->speed_along > 0x8000 && !(p->flags & SWITCHED)) {
                p->flags |= SWITCHED;
                p->turn_round_steps = TURN_STEPS - p->turn_round_steps;
            }
        }
        if (opening_scene_on == 0 && p->jump_wait < 90) {
            p->jump_wait++;
        }
    }
    if (p->turn_round_steps != 0) {
        p->turn_round_steps--;
        RiderMotionStart(p, p->turn_round_steps + 8);
    } else if (p->motion != 5) {
        RiderMotionStart(p, 5);
    }
    if (p->flags & HOLDING) {
        if (p->by_computer == 0) {
            if (!(p->pad_held & 0x8000)) {
                p->flags &= ~HOLDING;
            }
        } else {
            p->flags &= ~HOLDING;
            if (p->jump_full != 0) {
                p->state_timer = JUMP_FULL;
            }
        }
        if ((p->flags & HOLDING) && p->state_timer < JUMP_FULL) {
            p->state_timer += 0x2000;
        }
    }
    RiderShotFire(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->gravity;
    boost = 0;
    if (p->fan_time != 0) {
        boost = -0x8000;
        if (p->fan_side != 0) {
            boost = 0x8000;
        }
    }
    if (!(p->flags & HOLDING)) {
        if (p->flags & SWITCHED) {
            push = 0x30000;
            if (p->start_boost_time != 0) {
                boost = 0x100000;
            }
            if (p->jump_wait >= 60) {
                p->speed_target += 0x50000;
                p->speed_limit += 0x50000;
                boost += 0x50000;
                RiderShout(p, 0);
            }
        } else {
            push = -0x30000;
            if (p->start_boost_time != 0) {
                boost = -0x100000;
            }
            if (p->jump_wait >= 60) {
                p->speed_target += 0x50000;
                p->speed_limit += 0x50000;
                boost -= 0x50000;
                RiderShout(p, 0);
            }
        }
    }
    RiderPushAndFriction(p, push, boost, p->friction_across, p->friction_ahead, p->friction_back);
    trick = TrickInputRead(p);
    if (!(p->flags & HOLDING)) {
        if (p->state_timer < JUMP_FULL) {
            trick = 0;
        }
        if (trick >= 9) {
            p->state_timer = JUMP_SPECIAL;
        }
        p->grab_kind = 0;
        switch (trick) {
        case 1:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 0);
            }
            p->state = 0xD;
            p->trick_kind = 1;
            p->flags |= BUSY;
            break;
        case 2:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 0);
            }
            p->state = 0xF;
            p->trick_kind = 2;
            p->flags |= BUSY;
            break;
        case 3:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 0);
            }
            p->state = 0x10;
            p->trick_kind = 3;
            p->flags |= BUSY;
            break;
        case 4:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 0);
            }
            p->state = 0x11;
            p->trick_kind = 4;
            p->flags |= BUSY;
            break;
        case 5:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 1);
            }
            p->state = 0x12;
            p->trick_kind = 5;
            p->flags |= BUSY;
            break;
        case 6:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 1);
            }
            p->state = 0x13;
            p->trick_kind = 6;
            p->flags |= BUSY;
            break;
        case 7:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 1);
            }
            p->state = 0x14;
            p->trick_kind = 7;
            p->flags |= BUSY;
            break;
        case 8:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 1);
            }
            p->state = 0x15;
            p->trick_kind = 8;
            p->flags |= BUSY;
            break;
        case 9:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 1);
            }
            p->state = 0x1F;
            p->trick_kind = 11;
            p->flags |= BUSY;
            break;
        case 10:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 1);
            }
            p->state = 0x20;
            p->trick_kind = 11;
            p->flags |= BUSY;
            break;
        case 11:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 1);
            }
            p->state = 0x21;
            p->trick_kind = 12;
            p->flags |= BUSY;
            break;
        case 12:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 1);
            }
            p->state = 0x22;
            p->trick_kind = 13;
            p->flags |= BUSY;
            break;
        case 13:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 1);
            }
            p->state = 0x23;
            p->trick_kind = 10;
            p->flags |= BUSY;
            break;
        case 14:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 1);
            }
            p->state = 0x24;
            p->trick_kind = 12;
            p->flags |= BUSY;
            break;
        case 15:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 1);
            }
            p->state = 0x25;
            p->trick_kind = 11;
            p->flags |= BUSY;
            break;
        case 16:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 1);
            }
            p->state = 0x26;
            p->trick_kind = 13;
            p->flags |= BUSY;
            break;
        case 17:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 1);
            }
            p->state = 0x27;
            p->trick_kind = 14;
            p->flags |= BUSY;
            break;
        case 18:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 1);
            }
            p->state = 0x29;
            p->trick_kind = 9;
            p->flags |= BUSY;
            break;
        case 19:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 1);
            }
            p->state = 0x2A;
            p->trick_kind = 10;
            p->flags |= BUSY;
            break;
        case 20:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 1);
            }
            p->state = 0x2B;
            p->trick_kind = 12;
            p->flags |= BUSY;
            break;
        case 21:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 1);
            }
            p->state = 0x2C;
            p->trick_kind = 9;
            p->flags |= BUSY;
            break;
        case 22:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 1);
            }
            p->state = 0x2D;
            p->trick_kind = 10;
            p->flags |= BUSY;
            break;
        case 23:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 1);
            }
            p->state = 0x2E;
            p->trick_kind = 14;
            p->flags |= BUSY;
            break;
        case 24:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 1);
            }
            p->state = 0x2F;
            p->trick_kind = 9;
            p->flags |= BUSY;
            break;
        case 25:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 1);
            }
            p->state = 0x30;
            p->trick_kind = 11;
            p->flags |= BUSY;
            break;
        case 26:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 1);
            }
            p->state = 0x31;
            p->trick_kind = 13;
            p->flags |= BUSY;
            break;
        case 27:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 1);
            }
            p->state = 0x32;
            p->trick_kind = 9;
            p->flags |= BUSY;
            break;
        case 28:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 1);
            }
            p->state = 0x33;
            p->trick_kind = 10;
            p->flags |= BUSY;
            break;
        case 29:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 1);
            }
            p->state = 0x34;
            p->trick_kind = 12;
            p->flags |= BUSY;
            break;
        case 30:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 1);
            }
            p->state = 0x35;
            p->trick_kind = 10;
            p->flags |= BUSY;
            break;
        case 31:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 1);
            }
            p->state = 0x36;
            p->trick_kind = 12;
            p->flags |= BUSY;
            break;
        case 32:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 1);
            }
            p->state = 0x37;
            p->trick_kind = 9;
            p->flags |= BUSY;
            break;
        case 33:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 1);
            }
            p->state = 0x38;
            p->trick_kind = 10;
            p->flags |= BUSY;
            break;
        case 34:
            if (p->is_ghost == 0) {
                SoundRequestOnce(0x17, &p->pos, 0x7F, 0x32);
                RiderShout(p, 1);
            }
            p->state = 0x39;
            p->trick_kind = 13;
            p->flags |= BUSY;
            /* Always true for an address. The compiler needs both tests to give the original's words: see COMPILER.md. */
            if (p >= (Player *)NULL || p < (Player *)NULL) {
                break;
            }
        case 0:
        default:
            p->state = 1;
            p->trick_kind = 0;
            break;
        }
        p->state_step = 0;
        p->state_part = 0;
        p->speed.y += p->state_timer;
        p->pos.y += 0x60000;
        p->rise_limit = p->speed.y;
        p->flags |= OFF_GROUND | 8;
        RiderMotionStart(p, 4);
    } else {
        TrickInputRead(p);
    }
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    RiderMotionUpperOnce(p);
    RiderBoardSound(p);
    if (p->hit_other != 0) {
        RiderShout(p, 5);
    }
}
