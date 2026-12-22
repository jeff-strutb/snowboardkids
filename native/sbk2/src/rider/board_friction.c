/* What slows a rider down and brings its body back: the friction of the board
 * on the ground, the way back out of every lean, and the body's turn in a flip. */
#include "ride.h"

#define ONE 0x2000                 /* 1.0 in a turn */

/*
 * @routine 820B4058 BodyTumble
 * WHAT IT DOES: Turns the body of a rider in a flip or a spin.
 * HOW: About a point above its feet: down to it, the two turns, and up again. The body is drawn with it in this tick.
 * Entry: the rider. Exit: nothing.
 */
void BodyTumble(Player *p) {
    Xform turn;

    unturned_place.t.x = 0;
    unturned_place.t.y = -0x100000;
    unturned_place.t.z = 0;
    TurnYX(&turn, p->spin_angle, p->flip_angle);
    turn.t.x = 0;
    turn.t.y = 0x100000;
    turn.t.z = 0;
    XformJoin(&unturned_place, &turn, &p->flip);
    p->rider_flags |= TUMBLES;
}

/*
 * @routine 820B40D4 BodyStraighten
 * WHAT IT DOES: Brings a rider's lean and sway back a little.
 * HOW: The two angles by at most 0x80, the sway by at most 0x8000 a step.
 * Entry: the rider. Exit: nothing.
 */
void BodyStraighten(Player *p) {
    p->roll = TurnShort(p->roll);
    p->roll += StepToward(-p->roll, 0x80, 0x80);
    p->board_tilt = TurnShort(p->board_tilt);
    p->board_tilt += StepToward(-(s16)p->board_tilt, 0x80, 0x80);
    p->slope.t.x += StepToward(-p->slope.t.x, 0x8000, 0x8000);
}

/*
 * @routine 820B419C BodyStraightenInAir
 * WHAT IT DOES: Straightens a rider out in the air.
 * HOW: As BodyStraighten, but slower, and the board's slope too.
 * Entry: the rider. Exit: nothing.
 */
void BodyStraightenInAir(Player *p) {
    p->roll = TurnShort(p->roll);
    p->roll += StepToward(-p->roll, 0x28, 0x28);
    p->pitch_angle = TurnShort(p->pitch_angle);
    p->pitch_angle += StepToward(-(s16)p->pitch_angle, 0x28, 0x28);
    p->board_tilt = TurnShort(p->board_tilt);
    p->board_tilt += StepToward(-(s16)p->board_tilt, 0x28, 0x28);
    p->slope.t.x += StepToward(-p->slope.t.x, 0x6000, 0x6000);
}

/* A speed after a constant loss, down to nothing at most: ahead is taken from one above 0,
 * back from one below. */
static s32 Braked(s32 speed, s32 ahead, s32 back) {
    if (speed > 0) {
        return speed > ahead ? speed - ahead : 0;
    }
    return speed < -back ? speed + back : 0;
}

/*
 * @routine 820B42A8 BoardFriction
 * WHAT IT DOES: Takes the friction of the ground from a rider's speed.
 * HOW: Turns the speed into the ground's own axes and there into the board's, with the part that goes into the ground left out. Along and across the
 *   board it then loses this tick's part of what the caller gives for a step, down to nothing at most. The rest is turned back; the speed up and
 *   down is not changed. The turns are not quite true, so that the speed grows or shrinks a little on the way there and back, once a step on
 *   the console. In a tick it may do so by its part only: the way is gone once more to see by how much, and the rest is taken back.
 * Entry: the rider, what is lost forward, backward and across. Exit: the speed left along the board.
 */
s32 BoardFriction(Player *p, s32 ahead, s32 back, s32 across) {
    Vec3i on_ground;
    Vec3i on_board;
    Vec3i again;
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
    length = SquareRoot(p->ground_normal.x * p->ground_normal.x + p->ground_normal.z * p->ground_normal.z);
    if (length != 0) {
        flat.m[0][0] = p->ground_normal.z * ONE / length;
        flat.m[0][2] = p->ground_normal.x * ONE / length;
        flat.m[2][0] = -p->ground_normal.x * ONE / length;
        flat.m[2][2] = p->ground_normal.z * ONE / length;
    }
    slope.m[1][1] = p->ground_normal.y;
    slope.m[1][2] = -length;
    slope.m[2][1] = length;
    slope.m[2][2] = p->ground_normal.y;
    TurnJoin(&flat, &slope, &ground);
    PointTurn(&p->speed, &ground, &on_ground);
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
    on_board.x = Braked(on_board.x, TickPart(across), TickPart(across));
    on_board.z = Braked(on_board.z, TickPart(ahead), TickPart(back));
    along = on_board.z;
    PointTurnBack(&on_board, &flat, &on_ground);
    PointTurnBack(&on_ground, &ground, &on_board);
    p->speed.x = on_board.x;
    p->speed.z = on_board.z;
    if (tick_rate != 1) {
        PointTurn(&on_board, &ground, &on_ground);
        PointTurn(&on_ground, &flat, &again);
        PointTurnBack(&again, &flat, &on_ground);
        PointTurnBack(&on_ground, &ground, &again);
        p->speed.x -= TickPart(again.x - on_board.x);
        p->speed.z -= TickPart(again.z - on_board.z);
    }
    return along;
}
