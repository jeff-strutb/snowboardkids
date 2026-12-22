/* What slows a rider down and brings its body back: the friction of the board
 * on the ground, the way back out of every lean, and the body's turn in a flip. */
#include "sbk2.h"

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

#define ONE 0x2000                 /* 1.0 in a turn */

#define FLIP(p) ((Xform *)((u8 *)(p) + 0x9D0))

extern Xform identity_matrix;           /* no turn, no way */
extern Xform unturned_place;           /* the same, for a way to be put in: */
extern Vec3i ground_pull_x;           /* that way */

void TurnY(Xform *turn, u16 angle);
void TurnYX(Xform *turn, u16 y, u16 x);
void XformJoin(Xform *first, Xform *then, Xform *both);
void PointTurn(Vec3i *from, Xform *turn, Vec3i *to);
void PointTurnBack(Vec3i *from, Xform *turn, Vec3i *to);
void TurnJoin(Xform *first, Xform *then, Xform *both);
u16 SquareRoot(s32 square);

/*
 * @routine 820B4058 BodyTumble
 * WHAT IT DOES: Turns the body of a rider in a flip or a spin.
 * HOW: About a point above its feet: down to it, the two turns, and up again. The body is drawn with it in this frame.
 * Entry: the rider. Exit: nothing.
 */
void BodyTumble(Player *p) {
    Xform turn;

    ground_pull_x.x = 0;
    ground_pull_x.y = -0x100000;
    ground_pull_x.z = 0;
    TurnYX(&turn, p->spin_angle, p->flip_angle);
    turn.t.x = 0;
    turn.t.y = 0x100000;
    turn.t.z = 0;
    XformJoin(&unturned_place, &turn, FLIP(p));
    p->rider_flags |= TUMBLES;
}

/*
 * @routine 820B40D4 BodyStraighten
 * WHAT IT DOES: Brings a rider's lean and sway back a little.
 * HOW: The two angles by at most 0x80, the sway by at most 0x8000 a frame.
 * Entry: the rider. Exit: nothing.
 */
void BodyStraighten(Player *p) {
    s32 change;
    s32 sway;

    p->roll &= TURN_MASK;
    if (p->roll > HALF_TURN) {
        p->roll -= FULL_TURN;
    }
    change = -p->roll;
    if (change > 0x80) {
        change = 0x80;
    }
    if (change < -0x80) {
        change = -0x80;
    }
    p->roll += change;
    p->board_tilt &= TURN_MASK;
    if (S16(p->board_tilt) > HALF_TURN) {
        p->board_tilt -= FULL_TURN;
    }
    change = -S16(p->board_tilt);
    if (change > 0x80) {
        change = 0x80;
    }
    if (change < -0x80) {
        change = -0x80;
    }
    p->board_tilt += change;
    sway = -p->body_sway;
    if (sway > 0x8000) {
        sway = 0x8000;
    }
    if (sway < -0x8000) {
        sway = -0x8000;
    }
    p->body_sway += sway;
}

/*
 * @routine 820B419C BodyStraightenInAir
 * WHAT IT DOES: Straightens a rider out in the air.
 * HOW: As BodyStraighten, but slower, and the board's slope too.
 * Entry: the rider. Exit: nothing.
 */
void BodyStraightenInAir(Player *p) {
    s32 change;
    s32 sway;

    p->roll &= TURN_MASK;
    if (p->roll > HALF_TURN) {
        p->roll -= FULL_TURN;
    }
    change = -p->roll;
    if (change > 0x28) {
        change = 0x28;
    }
    if (change < -0x28) {
        change = -0x28;
    }
    p->roll += change;
    p->pitch_angle &= TURN_MASK;
    if (S16(p->pitch_angle) > HALF_TURN) {
        p->pitch_angle -= FULL_TURN;
    }
    change = -S16(p->pitch_angle);
    if (change > 0x28) {
        change = 0x28;
    }
    if (change < -0x28) {
        change = -0x28;
    }
    p->pitch_angle += change;
    p->board_tilt &= TURN_MASK;
    if (S16(p->board_tilt) > HALF_TURN) {
        p->board_tilt -= FULL_TURN;
    }
    change = -S16(p->board_tilt);
    if (change > 0x28) {
        change = 0x28;
    }
    if (change < -0x28) {
        change = -0x28;
    }
    p->board_tilt += change;
    sway = -p->body_sway;
    if (sway > 0x6000) {
        sway = 0x6000;
    }
    if (sway < -0x6000) {
        sway = -0x6000;
    }
    p->body_sway += sway;
}

/*
 * @routine 820B42A8 BoardFriction
 * WHAT IT DOES: Takes the friction of the ground from a rider's speed.
 * HOW: Turns the speed into the ground's own axes and there into the board's, with the part that goes into the ground left out. Along and across the
 *   board it then loses what the caller gives, down to nothing at most. The rest is turned back; the speed up and down is not changed.
 * Entry: the rider, what is lost forward, backward and across. Exit: the speed left along the board.
 */
s32 BoardFriction(Player *p, s32 ahead, s32 back, s32 across) {
    Vec3i on_ground;
    Vec3i on_board;
    Vec3i nose;
    Xform heading;
    Xform slope;
    Xform flat;
    Xform ground;
    s32 length;
    s32 along;

    TurnY(&heading, p->board_tilt + p->turn);
    nose.x = heading.m[2][0];
    nose.y = heading.m[2][1];
    nose.z = heading.m[2][2];
    slope = identity_matrix;
    flat = identity_matrix;
    length = SquareRoot(p->ground_normal_x * p->ground_normal_x + p->ground_normal_z * p->ground_normal_z);
    if (length != 0) {
        flat.m[0][0] = p->ground_normal_z * ONE / length;
        flat.m[0][2] = p->ground_normal_x * ONE / length;
        flat.m[2][0] = -p->ground_normal_x * ONE / length;
        flat.m[2][2] = p->ground_normal_z * ONE / length;
    }
    slope.m[1][1] = p->ground_normal_y;
    slope.m[1][2] = -length;
    slope.m[2][1] = length;
    slope.m[2][2] = p->ground_normal_y;
    TurnJoin(&flat, &slope, &ground);
    PointTurn((Vec3i *)&p->speed_x, &ground, &on_ground);
    if (on_ground.y < 0) {
        on_ground.y = 0;
    }
    PointTurn(&nose, &ground, &on_board);
    flat = identity_matrix;
    length = SquareRoot(on_board.x * on_board.x + on_board.z * on_board.z);
    if (length != 0) {
        flat.m[0][0] = on_board.z * ONE / length;
        flat.m[0][2] = on_board.x * ONE / length;
        flat.m[2][0] = -on_board.x * ONE / length;
        flat.m[2][2] = on_board.z * ONE / length;
    }
    PointTurn(&on_ground, &flat, &on_board);
    if (on_board.x > 0) {
        if (on_board.x > across) {
            on_board.x -= across;
        } else {
            on_board.x = 0;
        }
    } else {
        if (on_board.x < -across) {
            on_board.x += across;
        } else {
            on_board.x = 0;
        }
    }
    if (on_board.z > 0) {
        if (on_board.z > ahead) {
            on_board.z -= ahead;
        } else {
            on_board.z = 0;
        }
    } else {
        if (on_board.z < -back) {
            on_board.z += back;
        } else {
            on_board.z = 0;
        }
    }
    along = on_board.z;
    PointTurnBack(&on_board, &flat, &on_ground);
    PointTurnBack(&on_ground, &ground, &on_board);
    p->speed_x = on_board.x;
    p->speed_z = on_board.z;
    return along;
}
