/* A rider past the goal: he brakes, turns to the camera, and shows the joy or the
 * disappointment his animations hold, one routine for each of the riders. */
#include "sbk.h"

#define FL_IN_AIR 0x1
#define FL_BACKWARD 0x400
#define FL_POSE_REACHED 0x8000000 /* the closing pose has begun */

#define HALF_TURN 0x800
#define QUARTER_TURN 0x400
#define ANGLES 0x1000

extern void (*goal_steps[])(Player *);
extern void (*goal_joy_routines[])(Player *);
extern void (*goal_gloom_routines[])(Player *);
extern u8 menu_mode;         /* the mode of play: 0 a race, 1 a skill game */
extern u8 result_kind;         /* the skill game's outcome: 0 none yet, 1 won */

s32 DirectionOfLine(s32 x, s32 z);
void CameraSetMode(u16 player, u16 look);
void RiderMotionStart(Player *p, s32 animation);
void RiderMotionUpperBlend(Player *p, s32 animation, s32 lean, s32 most);
void RiderMotionUpperLoop(Player *p);
s32 RiderMotionOnce(Player *p);
s32 RiderLeanIntoTurn(Player *p, s32 speed, s16 turn);
void RiderPushAndFrictionPlain(Player *p, s32 a, s32 b, s32 c, s32 d);
void RiderShout(Player *p, s16 voice);
void RiderBoardSound(Player *p);

/*
 * @routine 8009617C GoalStateStep
 * WHAT IT DOES: State 0x1E of a rider: past the goal.
 * HOW: Runs the step in state_step from the table goal_steps and lets width grow by
 *   0x8000 a frame until it reaches 0xF0000.
 * Entry: the rider. Exit: nothing.
 */
void GoalStateStep(Player *p) {
    goal_steps[p->state_step](p);
    if (p->width < 0xF0000) {
        p->width += 0x8000;
    }
}

/*
 * @routine 800961DC GoalBrake
 * WHAT IT DOES: Step 0 past the goal: the rider brakes to a stop with his
 *   board turned across the way he slides.
 * HOW: If ground_speed is over 0x20000 he takes the heading a quarter turn off his
 *   speed that is nearer and turns there by 0x40 a frame, leaning into it; the lean's
 *   sign picks animation 2 or 3. If not he just slows down. Once he stands on
 *   the ground he goes on to the next step, but not when is_ghost is set.
 * Entry: the rider. Exit: nothing.
 */
void GoalBrake(Player *p) {
    s16 turn;

    if (p->state_part == 0) {
        p->state_part++;
        p->grab_step = 0;
        CameraSetMode(p->number, 5);
        if (p->ground_speed > 0x20000) {
            p->state_turn = 1;
            p->brake_heading = DirectionOfLine(p->speed.x, p->speed.z);
            if (p->flags & FL_BACKWARD) {
                p->brake_heading += HALF_TURN;
            }
            turn = (p->brake_heading - p->heading) & HALF_TURN;
            if (turn < HALF_TURN) {
                p->brake_side = 0;
                if (p->flags & FL_BACKWARD) {
                    p->brake_side = 1;
                }
                p->brake_heading -= QUARTER_TURN;
            } else {
                p->brake_side = 1;
                if (p->flags & FL_BACKWARD) {
                    p->brake_side = 0;
                }
                p->brake_heading += QUARTER_TURN;
            }
            p->state_timer = 0;
        } else {
            p->state_turn = 0;
            RiderMotionStart(p, 1);
        }
    }
    if (p->state_turn != 0) {
        turn = (p->brake_heading - p->heading) & ANGLES - 1;
        if (turn > HALF_TURN) {
            turn -= ANGLES;
        }
        if (turn > 0x40) {
            turn = 0x40;
        }
        if (turn < -0x40) {
            turn = -0x40;
        }
        p->heading += turn;
        if (p->brake_side != 0) {
            p->state_timer = 0x1F;
        } else {
            p->state_timer = -0x1F;
        }
        p->turn_sharpness = 0x3F;
        turn = RiderLeanIntoTurn(p, p->ground_speed, p->state_timer) - p->body_lean;
        if (turn > 0x30) {
            turn = 0x30;
        }
        if (turn < -0x30) {
            turn = -0x30;
        }
        p->body_lean += turn;
        if (p->body_lean == 0) {
            if (p->motion != 1) {
                RiderMotionStart(p, 1);
            }
            RiderMotionUpperLoop(p);
        } else if (p->body_lean >= 0) {
            RiderMotionStart(p, 3);
            RiderMotionUpperBlend(p, 3, p->body_lean, 0x118);
        } else {
            RiderMotionStart(p, 2);
            RiderMotionUpperBlend(p, 2, -p->body_lean, 0x118);
        }
    } else {
        RiderLeanIntoTurn(p, 0, 0);
        RiderMotionUpperLoop(p);
    }
    p->speed.y -= p->gravity;
    RiderPushAndFrictionPlain(p, 0, 0x6000, 0x6000, 0x6000);
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    RiderBoardSound(p);
    if (p->speed.x == 0 && p->speed.z == 0 && !(p->flags & FL_IN_AIR) && p->is_ghost == 0) {
        p->state_step++;
        p->state_timer = 30;
        if (p->motion != 1) {
            RiderMotionStart(p, 1);
        }
    }
}

/*
 * @routine 8009652C GoalChooseMood
 * WHAT IT DOES: Step 1 past the goal: chooses between joy and disappointment.
 * HOW: In a race the first rider is glad and the others are not; elsewhere
 *   result_kind says who won. state_timer is only waited for, never counted down
 *   here; a set result_kind clears it.
 * Entry: the rider. Exit: nothing; state_step becomes 2 for joy, 3 if not.
 */
void GoalChooseMood(Player *p) {
    if (result_kind != 0) {
        p->state_timer = 0;
    }
    if (p->state_timer == 0) {
        if (menu_mode == 0) {
            if (p->place == 0) {
                p->state_step = 2;
                p->state_part = 0;
            } else {
                p->state_step = 3;
                p->state_part = 0;
            }
        } else if (result_kind == 1) {
            p->state_step = 2;
            p->state_part = 0;
        } else {
            p->state_step = 3;
            p->state_part = 0;
        }
    }
    RiderLeanIntoTurn(p, 0, 0);
    RiderMotionUpperLoop(p);
}

/*
 * @routine 800965E0 GoalJoy
 * WHAT IT DOES: Step 2 past the goal: the rider is glad.
 * HOW: Holds him in place and runs his character's routine from goal_joy_routines.
 * Entry: the rider. Exit: nothing.
 */
void GoalJoy(Player *p) {
    RiderLeanIntoTurn(p, 0, 0);
    goal_joy_routines[p->character](p);
}

/*
 * @routine 80096630 GoalJoyFirst
 * WHAT IT DOES: Character 0 is glad.
 * HOW: Animation 0x23 once, then 0x24 again and again with a wait of 20 frames;
 *   voice 6 the first time.
 * Entry: the rider. Exit: nothing.
 */
void GoalJoyFirst(Player *p) {
    if (p->state_part == 0) {
        p->state_part++;
        p->state_timer = 0;
        RiderMotionStart(p, 0x23);
    }
    if (RiderMotionOnce(p)) {
        if (p->motion == 0x24) {
            p->flags |= FL_POSE_REACHED;
        }
        if (p->state_timer == 0) {
            if (p->state_part == 1) {
                RiderShout(p, 6);
                p->state_part++;
            }
            p->state_timer = 20;
            RiderMotionStart(p, 0x24);
        } else {
            p->state_timer--;
        }
    }
}

/*
 * @routine 800966F4 GoalJoySecond
 * WHAT IT DOES: Character 1 is glad.
 * HOW: Animation 0x24 once, then 0x25 over and over; voice 6 the first time.
 * Entry: the rider. Exit: nothing.
 */
void GoalJoySecond(Player *p) {
    if (p->state_part == 0) {
        p->state_part++;
        p->state_timer = 0;
        RiderMotionStart(p, 0x24);
    }
    if (RiderMotionOnce(p)) {
        if (p->motion == 0x25) {
            p->flags |= FL_POSE_REACHED;
        }
        if (p->state_timer == 0) {
            if (p->state_part == 1) {
                RiderShout(p, 6);
                p->state_part++;
            }
            RiderMotionStart(p, 0x25);
        } else {
            p->state_timer--;
        }
    }
}

/*
 * @routine 800967B0 GoalJoyThird
 * WHAT IT DOES: Character 2 is glad.
 * HOW: Animation 0x23 once, then 0x24 again and again with a wait of 20 frames;
 *   voice 6 the first time.
 * Entry: the rider. Exit: nothing.
 */
void GoalJoyThird(Player *p) {
    if (p->state_part == 0) {
        p->state_part++;
        p->state_timer = 0;
        RiderMotionStart(p, 0x23);
    }
    if (RiderMotionOnce(p)) {
        if (p->motion == 0x24) {
            p->flags |= FL_POSE_REACHED;
        }
        if (p->state_timer == 0) {
            if (p->state_part == 1) {
                RiderShout(p, 6);
                p->state_part++;
            }
            p->state_timer = 20;
            RiderMotionStart(p, 0x24);
        } else {
            p->state_timer--;
        }
    }
}

/*
 * @routine 80096874 GoalJoyFourth
 * WHAT IT DOES: Character 3 is glad.
 * HOW: Animation 0x24 once, then 0x25 over and over without a wait; voice 6
 *   the first time.
 * Entry: the rider. Exit: nothing.
 */
void GoalJoyFourth(Player *p) {
    if (p->state_part == 0) {
        p->state_part++;
        p->state_timer = 0;
        RiderMotionStart(p, 0x24);
    }
    if (RiderMotionOnce(p)) {
        if (p->motion == 0x25) {
            p->flags |= FL_POSE_REACHED;
        }
        if (p->state_timer == 0) {
            if (p->state_part == 1) {
                RiderShout(p, 6);
                p->state_part++;
            }
            p->state_timer = 0;
            RiderMotionStart(p, 0x25);
        } else {
            p->state_timer--;
        }
    }
}

/*
 * @routine 80096934 GoalJoyFifth
 * WHAT IT DOES: Character 4 is glad.
 * HOW: Animation 0x24 once, then 0x25 again and again with a wait of 50 frames;
 *   voice 6 the first time.
 * Entry: the rider. Exit: nothing.
 */
void GoalJoyFifth(Player *p) {
    if (p->state_part == 0) {
        p->state_part++;
        p->state_timer = 0;
        RiderMotionStart(p, 0x24);
    }
    if (RiderMotionOnce(p)) {
        if (p->motion == 0x25) {
            p->flags |= FL_POSE_REACHED;
        }
        if (p->state_timer == 0) {
            if (p->state_part == 1) {
                RiderShout(p, 6);
                p->state_part++;
            }
            p->state_timer = 50;
            RiderMotionStart(p, 0x25);
        } else {
            p->state_timer--;
        }
    }
}

/*
 * @routine 800969F8 GoalJoySixth
 * WHAT IT DOES: Character 5 is glad.
 * HOW: Voice 6 once, and animation 0x23 again and again with a wait of 30
 *   frames.
 * Entry: the rider. Exit: nothing.
 */
void GoalJoySixth(Player *p) {
    if (p->state_part == 0) {
        p->state_part++;
        RiderShout(p, 6);
        p->state_timer = 30;
        RiderMotionStart(p, 0x23);
    }
    if (RiderMotionOnce(p)) {
        p->flags |= FL_POSE_REACHED;
        if (p->state_timer == 0) {
            p->state_timer = 30;
            RiderMotionStart(p, 0x23);
        } else {
            p->state_timer--;
        }
    }
}

/*
 * @routine 80096A8C GoalGloom
 * WHAT IT DOES: Step 3 past the goal: the rider is disappointed.
 * HOW: Holds him in place and runs his character's routine from goal_gloom_routines.
 * Entry: the rider. Exit: nothing.
 */
void GoalGloom(Player *p) {
    RiderLeanIntoTurn(p, 0, 0);
    goal_gloom_routines[p->character](p);
}

/*
 * @routine 80096ADC GoalGloomFirst
 * WHAT IT DOES: Character 0 is disappointed.
 * HOW: Animation 0x25 once, then 0x26 again and again with a wait of 30 frames.
 * Entry: the rider. Exit: nothing.
 */
void GoalGloomFirst(Player *p) {
    if (p->state_part == 0) {
        p->state_part++;
        p->state_timer = 0;
        RiderMotionStart(p, 0x25);
    }
    if (RiderMotionOnce(p)) {
        if (p->state_timer == 0) {
            p->flags |= FL_POSE_REACHED;
            p->state_timer = 30;
            RiderMotionStart(p, 0x26);
        } else {
            p->state_timer--;
        }
    }
}

/*
 * @routine 80096B68 GoalGloomSecond
 * WHAT IT DOES: Character 1 is disappointed.
 * HOW: Animation 0x26 once, then 0x27 again and again with a wait of 30 frames.
 * Entry: the rider. Exit: nothing.
 */
void GoalGloomSecond(Player *p) {
    if (p->state_part == 0) {
        p->state_part++;
        p->state_timer = 0;
        RiderMotionStart(p, 0x26);
    }
    if (RiderMotionOnce(p)) {
        if (p->state_timer == 0) {
            p->flags |= FL_POSE_REACHED;
            p->state_timer = 30;
            RiderMotionStart(p, 0x27);
        } else {
            p->state_timer--;
        }
    }
}

/*
 * @routine 80096BF4 GoalGloomThird
 * WHAT IT DOES: Character 2 is disappointed.
 * HOW: Animation 0x25 once, then 0x26 over and over.
 * Entry: the rider. Exit: nothing.
 */
void GoalGloomThird(Player *p) {
    if (p->state_part == 0) {
        p->state_part++;
        p->state_timer = 0;
        RiderMotionStart(p, 0x25);
    }
    if (RiderMotionOnce(p)) {
        if (p->state_timer == 0) {
            p->flags |= FL_POSE_REACHED;
            p->state_timer = 0;
            RiderMotionStart(p, 0x26);
        } else {
            p->state_timer--;
        }
    }
}

/*
 * @routine 80096C7C GoalGloomFourth
 * WHAT IT DOES: Character 3 is disappointed.
 * HOW: Animation 0x26 once, then 0x27 over and over.
 * Entry: the rider. Exit: nothing.
 */
void GoalGloomFourth(Player *p) {
    if (p->state_part == 0) {
        p->state_part++;
        p->state_timer = 0;
        RiderMotionStart(p, 0x26);
    }
    if (RiderMotionOnce(p)) {
        if (p->state_timer == 0) {
            p->flags |= FL_POSE_REACHED;
            p->state_timer = 0;
            RiderMotionStart(p, 0x27);
        } else {
            p->state_timer--;
        }
    }
}

/*
 * @routine 80096D04 GoalGloomFifth
 * WHAT IT DOES: Character 4 is disappointed.
 * HOW: Animation 0x26 once, then 0x27 over and over.
 * Entry: the rider. Exit: nothing.
 */
void GoalGloomFifth(Player *p) {
    if (p->state_part == 0) {
        p->state_part++;
        p->state_timer = 0;
        RiderMotionStart(p, 0x26);
    }
    if (RiderMotionOnce(p)) {
        if (p->state_timer == 0) {
            p->flags |= FL_POSE_REACHED;
            p->state_timer = 0;
            RiderMotionStart(p, 0x27);
        } else {
            p->state_timer--;
        }
    }
}

/*
 * @routine 80096D8C GoalGloomSixth
 * WHAT IT DOES: Character 5 is disappointed.
 * HOW: Animation 0x24 once, then 0x25 and 0x26 in turn, with a wait of 30
 *   frames after 0x25 begins.
 * Entry: the rider. Exit: nothing.
 */
void GoalGloomSixth(Player *p) {
    if (p->state_part == 0) {
        p->state_part++;
        p->state_timer = 0;
        RiderMotionStart(p, 0x24);
    }
    if (RiderMotionOnce(p)) {
        if (p->state_timer == 0) {
            if (p->motion == 0x25) {
                p->state_timer = 0;
                RiderMotionStart(p, 0x26);
            } else {
                p->flags |= FL_POSE_REACHED;
                p->state_timer = 30;
                RiderMotionStart(p, 0x25);
            }
        } else {
            p->state_timer--;
        }
    }
}
