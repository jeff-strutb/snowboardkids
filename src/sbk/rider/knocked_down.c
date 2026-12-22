/* A rider who was pushed or thrown down: the stagger, the fall, lying on the
 * snow and getting up again. */
#include "sbk.h"

#define KEPT_FLAGS 0xFE0C1FFB /* the flags that outlive a change of state */
#define FL_IN_AIR 0x1
#define FL_FINISHED 0x40
#define FL_OFF_GROUND 0x200
#define FL_BACKWARD 0x400
#define FL_DIZZY 0x800000 /* lies three times as long, dizzy */

#define GRAVITY 0xA000
#define HALF_TURN 0x800
#define ANGLES 0x1000

/* What the race knows of each course. */
typedef struct Course {
    s16 end_segment; /* the stretch of track the lift stands on */
    s16 pad02;
    s16 first_segment;
    s16 pad06;
    s32 start_x;
    s32 start_y;
    s32 start_z;
    s16 start_heading;
    s16 lift_heading;
    s32 lift_x;
    s32 lift_z;
    s32 pad20[8];
    s32 goal_x;        /* where riders on the last stretch are turned to */
    s32 goal_z;
} Course; /* 0x48 */

extern Course course_info[];
extern s16 course;        /* the course */

s32 DirectionBetween(s32 from_x, s32 from_z, s32 to_x, s32 to_z);
void DizzyStarsMake(s16 player);
void RiderMotionStart(Player *p, s32 animation);
s32 RiderMotionOnce(Player *p);
s32 RiderStruggleCount(Player *p);
s32 RiderLeanIntoTurn(Player *p, s32 speed, s16 turn);
void RiderLimitSpeed(Vec3i *velocity, Player *p);
void RiderPushAndFrictionPlain(Player *p, s32 a, s32 b, s32 c, s32 d);
void RiderBoardSound(Player *p);

/*
 * @routine 80092E58 RiderStagger
 * WHAT IT DOES: State 3 of a rider: he is shoved and staggers, then rides on.
 * HOW: The push push_x, push_z becomes his speed and the animation shows the
 *   side it came from. In the air 0x2000 of speed is lost each frame. On the
 *   last stretch he is turned towards the course's aim by 0x96 a frame at most.
 *   When the animation ends he goes to riding, or to the air if he is in it.
 * Entry: the rider. Exit: nothing; state changes at the end.
 */
void RiderStagger(Player *p) {
    s32 loss;
    s16 turn;
    s32 angle;

    if (p->state_step == 0) {
        p->state_step++;
        p->flags &= KEPT_FLAGS;
        p->flags |= 0x2000;
        if (((p->hit_heading - p->heading) & (ANGLES - 1)) < HALF_TURN) {
            RiderMotionStart(p, 7);
        } else {
            RiderMotionStart(p, 6);
        }
        p->speed.x = p->push_x;
        p->speed.z = p->push_z;
        p->rumble_time = 3;
        p->rumble_pattern = 0;
    }
    RiderLeanIntoTurn(p, 0x10000, 0);
    p->speed_limit = 0x60000;
    if (!(p->flags & FL_IN_AIR)) {
        p->flags &= ~FL_OFF_GROUND;
        p->speed.y -= GRAVITY;
        RiderPushAndFrictionPlain(p, 0, 0x2000, 0x2000, 0x2000);
    } else {
        p->flags |= FL_OFF_GROUND;
        p->speed.y -= 0x7000;
        RiderLimitSpeed(&p->speed, p);
        loss = p->speed.x;
        if (loss > 0x2000) {
            loss = 0x2000;
        }
        if (loss < -0x2000) {
            loss = -0x2000;
        }
        p->speed.x -= loss;
        loss = p->speed.z;
        if (loss > 0x2000) {
            loss = 0x2000;
        }
        if (loss < -0x2000) {
            loss = -0x2000;
        }
        p->speed.z -= loss;
    }
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    if (p->path_piece == course_info[course].end_segment && !(p->flags & FL_FINISHED)) {
        angle = DirectionBetween(p->pos.x, p->pos.z, course_info[course].goal_x, course_info[course].goal_z);
        turn = angle;
        if (p->flags & FL_BACKWARD) {
            turn = angle + HALF_TURN;
        }
        turn = (turn - p->heading) & (ANGLES - 1);
        if (turn > HALF_TURN) {
            turn -= ANGLES;
        }
        if (turn > 0x96) {
            turn = 0x96;
        }
        if (turn < -0x96) {
            turn = -0x96;
        }
        p->heading += turn;
    }
    if (!(p->flags & FL_IN_AIR)) {
        RiderBoardSound(p);
    }
    if (RiderMotionOnce(p)) {
        p->flags &= KEPT_FLAGS;
        if (p->flags & FL_OFF_GROUND) {
            p->state = 1;
            p->state_step = 0;
            p->state_part = 0;
        } else {
            p->state = 0;
            p->state_step = 0;
            p->state_part = 0;
        }
    }
}

/*
 * @routine 80093144 RiderKnockedOff
 * WHAT IT DOES: State 4 of a rider: he is knocked off his feet and flies in
 *   the direction of the push.
 * HOW: Starts with the push and an upward speed of 0x20000; in the air a
 *   fifteenth of the level speed goes each frame. Once the animation is over
 *   and he is on the ground he lies down (state 5).
 * Entry: the rider. Exit: nothing; state changes at the end.
 */
void RiderKnockedOff(Player *p) {
    if (p->state_step == 0) {
        p->state_step++;
        RiderMotionStart(p, 0xE);
        p->flags &= KEPT_FLAGS;
        p->flags |= 0x12204;
        p->pitch = 0;
        RiderLeanIntoTurn(p, 0, 0);
        p->speed.x = p->push_x;
        p->speed.z = p->push_z;
        p->speed.y = 0x20000;
        p->stance_height = 0;
        p->rumble_time = 3;
        p->rumble_pattern = 0;
    }
    p->speed_limit = 0x60000;
    if (p->flags & FL_IN_AIR) {
        RiderLimitSpeed(&p->speed, p);
        p->speed.y -= GRAVITY;
        p->speed.x -= p->speed.x / 15;
        p->speed.z -= p->speed.z / 15;
    } else {
        RiderPushAndFrictionPlain(p, 0, 0x3000, 0x3000, 0x3000);
    }
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    if (RiderMotionOnce(p) && !(p->flags & FL_IN_AIR)) {
        p->state = 5;
        p->state_step = 0;
        p->state_part = 0;
    }
}

/*
 * @routine 80093304 RiderLieDown
 * WHAT IT DOES: State 5 of a rider: he lies on the snow until his time is up.
 * HOW: The time is 30 frames, or 90 with stars round his head, less an eighth for
 *   each rider ahead of him, and each button pressed takes a frame off it. Should the
 *   ground drop away it starts again at 30 or more. Then he gets up (state 8).
 * Entry: the rider. Exit: nothing; state changes at the end.
 */
void RiderLieDown(Player *p) {
    if (p->state_step == 0) {
        p->state_step++;
        p->state_timer = 30;
        if (p->flags & FL_DIZZY) {
            p->state_timer = 90;
            DizzyStarsMake(p->number);
        }
        RiderMotionStart(p, 0xF);
        p->flags &= KEPT_FLAGS;
        p->flags &= ~FL_OFF_GROUND;
        p->flags |= 0x1012000;
        p->stance_height = 0;
        p->state_timer -= p->state_timer * p->place / 8;
        p->rumble_time = 1;
        p->rumble_pattern = 0;
    }
    RiderLeanIntoTurn(p, 0, 0);
    if (!(p->flags & FL_IN_AIR)) {
        RiderPushAndFrictionPlain(p, 0, 0x4000, 0x4000, 0x4000);
    }
    p->speed.y -= GRAVITY;
    p->pos.y += p->speed.y;
    if (!(p->flags & FL_IN_AIR)) {
        p->state_timer = p->state_timer - RiderStruggleCount(p) - 1;
        if (p->state_timer < 0) {
            p->state_timer = 0;
        }
        if (RiderMotionOnce(p)) {
            p->flags &= ~FL_OFF_GROUND;
            if (p->state_timer == 0) {
                p->state = 8;
                p->state_step = 0;
                p->state_part = 0;
            }
        }
    } else {
        p->flags |= FL_OFF_GROUND;
        RiderMotionStart(p, 0xF);
        RiderMotionOnce(p);
        if (p->state_timer < 30) {
            p->state_timer = 30;
        }
        if (!(p->flags & FL_IN_AIR)) {
            p->rumble_time = 1;
            p->rumble_pattern = 0;
        }
    }
}

/*
 * @routine 800934EC RiderGetUp
 * WHAT IT DOES: State 8 of a rider: he gets up and rides on.
 * HOW: One of two animations, by which way he fell. On the last stretch he is
 *   turned towards the course's aim meanwhile, 0x66 a frame at most. The end of the
 *   animation is the end of the state.
 * Entry: the rider. Exit: nothing; state changes at the end.
 */
void RiderGetUp(Player *p) {
    s16 turn;
    s32 angle;

    if (p->state_step == 0) {
        p->state_step++;
        if (p->flags & 0x10000) {
            RiderMotionStart(p, 0x11);
        } else {
            RiderMotionStart(p, 0x10);
        }
        p->flags &= KEPT_FLAGS;
        p->flags &= ~FL_OFF_GROUND;
        p->flags |= 0xA000;
        p->stance_height = 0x40000;
    }
    if (p->flags & FL_IN_AIR) {
        p->flags |= FL_OFF_GROUND;
    } else {
        p->flags &= ~FL_OFF_GROUND;
    }
    if (p->path_piece == course_info[course].end_segment && !(p->flags & FL_FINISHED)) {
        angle = DirectionBetween(p->pos.x, p->pos.z, course_info[course].goal_x, course_info[course].goal_z);
        turn = angle;
        if (p->flags & FL_BACKWARD) {
            turn = angle + HALF_TURN;
        }
        turn = (turn - p->heading) & (ANGLES - 1);
        if (turn > HALF_TURN) {
            turn -= ANGLES;
        }
        if (turn > 0x66) {
            turn = 0x66;
        }
        if (turn < -0x66) {
            turn = -0x66;
        }
        p->heading += turn;
    }
    RiderLeanIntoTurn(p, 0, 0);
    p->speed.y -= GRAVITY;
    p->pos.y += p->speed.y;
    if (RiderMotionOnce(p)) {
        p->flags &= KEPT_FLAGS;
        p->state = 0;
        p->state_step = 0;
        p->state_part = 0;
    }
}
