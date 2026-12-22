/* What a rider does on the ground: riding, and being carried down a slide. */
#include "sbk.h"

#define AIRBORNE 0x200            /* flags */
#define SWITCHED 0x400            /* flags: rides with the other foot ahead */
#define PAST_GOAL 0x40            /* flags */
#define ON_SLIDE 0x2000000        /* flags */
#define TURN_STEPS TICKS(6)       /* ticks to turn the board round */
#define SHARPEST 0x3F

enum { DO_JUMP = 2, DO_SLIDE = 0x1D, DO_GOAL = 0x1E };

extern s16 course;
extern u8 lesson_shown;
extern s32 scene_signal;

/*
 * WHAT IT DOES: Takes off the speed that a turn costs at 60 ticks over what it costs anyway.
 * HOW: The friction across stops what of his speed the turn leaves across the board. Two
 *   half turns lose half as much by that as the console's whole one, so each loses
 *   as much again: 1 - cos(turn), here half its square. Not while he slides across.
 * Entry: the rider, the tick's turn of 4096. Exit: speed.x and speed.z.
 */
static void TurnDrag(Player *p, s32 turn) {
    s64 loss;

    if (tick_hz == 30 || p->speed_across != 0) {
        return;
    }
    loss = (s64)turn * turn * 1263;        /* (2 pi / 4096)^2 / 2 in 2^-30 */
    p->speed.x -= (p->speed.x * loss) >> 30;
    p->speed.z -= (p->speed.z * loss) >> 30;
}

/*
 * @routine 8008D09C RiderRide
 * WHAT IT DOES: Riding down the course, the state a rider is in most of the time.
 * HOW: A person steers with the stick; a computer rider steers for the point
 *   SegmentAimFind gives. Going backwards long enough, or heading away from
 *   the goal at the end, turns the board round in six frames. The turn is worked
 *   out as a circle: its size from the speed and the stick, stretched by 0xC0000
 *   and held to 0x10000000, and the angle one frame's way makes on it, at
 *   most 0x80, of which a tick turns him its share. Then the push and friction, and what ends the state: a jump, a
 *   slide or the goal. The speed used is never under 0x4000, so a rider that
 *   stands still can turn.
 * Entry: the rider. Exit: nothing.
 */
void RiderRide(Player *p) {
    s64 radius;
    s32 reach;
    s32 goal_x;
    s32 boost;
    s32 goal_z;
    s32 bend;
    u16 lean;
    s32 ahead;
    s32 speed;
    s16 spin;
    s16 steer;
    s16 quick;
    s16 away;
    s32 way;

    if (p->state_step == 0) {
        p->state_step++;
        p->flags &= ~AIRBORNE;
        p->backward_frames = 0;
        p->turn_round_steps = 0;
        p->grab_step = 0;
        p->grab_button = 0;
        p->body_lean = 0;
        p->computer_steering = 0;
        p->speed_across = 0;
        if (p->big_trick_landed != 0) {
            RiderShout(p, 7);
            RiderMotionStart(p, 0x22);
        }
    }
    if (p->landing_wait != 0) {
        p->backward_frames = TURN_STEPS;
    }
    if (p->stance_height == 0) {
        p->stance_height = 0x40000;
    }
    p->speed.y -= TickStep(p->gravity);
    speed = p->speed_along;
    if (speed > 0) {
        if (speed < 0x4000) {
            speed = 0x4000;
        }
    } else {
        if (speed > -0x4000) {
            speed = -0x4000;
        }
    }
    if (p->by_computer != 0) {
        SegmentAimFind(p->path_piece, p->pos.x, p->pos.z, &goal_x, &goal_z, p->rider_number, p->number);
        steer = (DirectionBetween(p->pos.x, p->pos.z, goal_x, goal_z) - p->heading) & 0xFFF;
        if (steer > 0x800) {
            steer -= 0x1000;
        }
        if (steer > 0x100) {
            steer = 0x100;
        }
        if (steer < -0x100) {
            steer = -0x100;
        }
        if (tick_hz == 30) {
            quick = steer >> 2;
        } else if (steer == 0x100 || steer == -0x100 || (steer < 0x30 && steer > -0x30)) {
            quick = TickStep(steer >> 2);
        } else {
            /* 1 - sqrt(3/4) of it in a tick, as in half steps the second is of less */
            way = (steer & ~3) * 549;
            quick = (way + (way < 0 ? -2048 : 2048)) / 4096;
        }
        steer = (steer + 1) >> 1;
        if (steer > 0x1F) {
            steer = 0x1F;
        }
        if (steer < -0x1F) {
            steer = -0x1F;
        }
        steer = (steer - p->computer_steering) & 0xFFF;
        if (steer > 0x800) {
            steer -= 0x1000;
        }
        if (steer > TickStep(2)) {
            steer = TickStep(2);
        }
        if (steer < -TickStep(2)) {
            steer = -TickStep(2);
        }
        p->computer_steering += steer;
        steer = p->computer_steering;
        if (steer == 1) {
            steer = 0;
        }
        if (steer == -1) {
            steer = 0;
        }
        p->turn_sharpness = SHARPEST;
    } else {
        steer = -p->stick_x;
        p->turn_sharpness = 0x20 - p->stick_y;
        if (p->turn_sharpness < 0x1F) {
            p->turn_sharpness = 0x1F;
        }
    }
    ahead = speed;
    if (p->speed_along > 0) {
        ahead = -speed;
        steer = -steer;
    }
    if (p->by_computer == 0) {
        if (p->path_piece == course_info[course].end_segment && !(p->flags & PAST_GOAL)) {
            away = (DirectionBetween(p->pos.x, p->pos.z, course_info[course].goal_x, course_info[course].goal_z) - p->heading + 0x400) & 0xFFF;
            if (away < 0x800) {
                if (p->flags & SWITCHED) {
                    p->backward_frames = 0;
                    p->flags &= ~SWITCHED;
                    p->turn_round_steps = TURN_STEPS - p->turn_round_steps;
                }
            } else {
                if (!(p->flags & SWITCHED)) {
                    p->backward_frames = 0;
                    p->flags |= SWITCHED;
                    p->turn_round_steps = TURN_STEPS - p->turn_round_steps;
                }
            }
        } else {
            if (p->speed_along < -0x8000 && (p->flags & SWITCHED)) {
                if (p->backward_frames >= TURN_STEPS) {
                    p->backward_frames = 0;
                    p->flags &= ~SWITCHED;
                    p->turn_round_steps = TURN_STEPS - p->turn_round_steps;
                } else {
                    p->backward_frames++;
                }
            }
            if (p->speed_along > 0x8000 && !(p->flags & SWITCHED)) {
                if (p->backward_frames >= TURN_STEPS) {
                    p->backward_frames = 0;
                    p->flags |= SWITCHED;
                    p->turn_round_steps = TURN_STEPS - p->turn_round_steps;
                } else {
                    p->backward_frames++;
                }
            }
        }
    }
    if (!(scene_signal & 1)) {
        lean = RiderLeanIntoTurn(p, ahead, steer);
        if (p->turn_round_steps == 0) {
            spin = lean - p->body_lean;
            if (spin > TickStep(0x30)) {
                spin = TickStep(0x30);
            }
            if (spin < -TickStep(0x30)) {
                spin = -TickStep(0x30);
            }
            p->body_lean += spin;
            if (p->body_lean == 0) {
                if (p->motion == 0x22) {
                    if (RiderMotionUpperOnce(p) != 0) {
                        RiderMotionStart(p, 1);
                    }
                } else {
                    if (p->motion != 1) {
                        RiderMotionStart(p, 1);
                    }
                    RiderMotionUpperLoop(p);
                }
            } else if (p->body_lean >= 0) {
                RiderMotionStart(p, 3);
                RiderMotionUpperBlend(p, 3, p->body_lean, 0x118);
            } else {
                RiderMotionStart(p, 2);
                RiderMotionUpperBlend(p, 2, -p->body_lean, 0x118);
            }
        } else {
            p->turn_round_steps--;
            spin = -p->body_lean;
            if (spin > TickStep(0x30)) {
                spin = TickStep(0x30);
            }
            if (spin < -TickStep(0x30)) {
                spin = -TickStep(0x30);
            }
            p->body_lean += spin;
            RiderMotionStart(p, FRAMES(p->turn_round_steps) + 8);
            RiderMotionUpperOnce(p);
        }
        if (p->by_computer == 0) {
            bend = -steer * 16 * p->steering / 0x100;
            reach = (p->turn_circle_wide - p->turn_circle_sharp) * (SHARPEST - p->turn_sharpness) / 0x20 + p->turn_circle_sharp;
            spin = 0;
            if (bend != 0) {
                ahead = (ahead - 0xFF) / 0x100;
                radius = (s64)reach * ahead * ahead / bend;
                if (radius != 0) {
                    if (radius > 0) {
                        radius += 0xC0000;
                    }
                    if (radius < 0) {
                        radius += -0xC0000;
                    }
                    if (radius > 0x10000000) {
                        radius = 0x10000000;
                    }
                    if (radius < -0x10000000) {
                        radius = -0x10000000;
                    }
                    way = DirectionBetween(radius, 0, 0, speed);
                    spin = way;
                    if (radius > 0) {
                        spin = way - 0x400;
                    }
                    if (radius < 0) {
                        spin -= 0xC00;
                    }
                }
                spin &= 0xFFF;
            }
            if (spin <= 0x800 && spin > 0x80) {
                spin = 0x80;
            }
            if (spin > 0x800 && spin < 0xF80) {
                spin = 0xF80;
            }
            if (tick_hz != 30) {
                spin = TickStep(spin > 0x800 ? spin - 0x1000 : spin);
            }
            p->heading += spin;
            TurnDrag(p, spin);
        } else {
            p->heading += quick;
            TurnDrag(p, quick);
        }
        boost = 0;
        if (p->fan_time != 0) {
            boost = -TickStep(0x8000);
            if (p->fan_side != 0) {
                boost = TickStep(0x8000);
            }
        }
        if (lesson_shown != 0 && p->start_boost_time == TICKS(6)) {
            boost = -0x60000;
        }
        RiderPushAndFriction(p, 0, boost, p->friction_across, p->friction_ahead, p->friction_back);
        if (p->landing_wait == 0) {
            if (p->by_computer == 0) {
                if (p->pad_held & 0x8000) {
                    p->state = DO_JUMP;
                    p->state_step = 0;
                    p->state_part = 0;
                }
            } else if (p->mark_reached != 0) {
                p->state = DO_JUMP;
                p->state_step = 0;
                p->state_part = 0;
                p->jump_full = 1;
            } else if (p->ground_speed < 0x30000 || p->speed_along > -0x30000) {
                p->state = DO_JUMP;
                p->state_step = 0;
                p->state_part = 0;
                p->jump_full = 0;
            }
            RiderShotFire(p);
            RiderItemUse(p);
        } else {
            p->landing_wait--;
            p->backward_frames = TURN_STEPS;
        }
        if (p->flags & ON_SLIDE) {
            p->state = DO_SLIDE;
            p->state_step = 0;
            p->state_part = 0;
        }
        if (p->flags & PAST_GOAL) {
            p->state = DO_GOAL;
            p->state_step = 0;
            p->state_part = 0;
        }
    } else {
        RiderMotionUpperLoop(p);
    }
    RiderMoveOnSnow(p);
    RiderBoardSound(p);
    if (p->hit_other != 0) {
        RiderShout(p, 5);
    }
}

/*
 * @routine 8008DAF0 RiderCarriedBySlide
 * WHAT IT DOES: Being carried down a slide, without steering.
 * HOW: Takes its heading and pitch from slide_heading and slide_pitch, turned round for a
 *   rider that rides switched. Plays animation 0x1E, then 0x1F over and over.
 * Entry: the rider. Exit: nothing.
 */
void RiderCarriedBySlide(Player *p) {
    if (p->state_step == 0) {
        p->state_step++;
        p->flags &= ~AIRBORNE;
        p->state_timer = 0;
        p->state_value = 0;
        p->grab_step = 0;
        p->grab_button = 0;
        p->body_lean = 0;
        p->computer_steering = 0;
        RiderMotionStart(p, 0x1E);
    }
    p->speed.y -= TickStep(p->gravity);
    p->heading = p->slide_heading;
    p->pitch = p->slide_pitch;
    if (p->flags & SWITCHED) {
        p->heading += 0x800;
        p->pitch = -(p->pitch & 0xFFF);
    }
    RiderLeanIntoTurn(p, 0, 0);
    RiderLimitSpeed(&p->speed, p);
    RiderMoveOnSnow(p);
    if (RiderMotionOnce(p) != 0) {
        RiderMotionStart(p, 0x1F);
        RiderMotionOnce(p);
    }
    p->slab_grace = TICKS(6);
    RiderBoardSound(p);
    if (p->hit_other != 0) {
        RiderShout(p, 5);
    }
}
