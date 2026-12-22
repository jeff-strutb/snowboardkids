/* Standing a rider on the snow: the slope under the board, the pose that goes
 * with it, and the board's lean into a turn. */
#include "sbk.h"

#define ONE 0x1000                /* 1.0 in 4.12 */
#define HALF_TURN 0x800
#define SWITCHED 0x400            /* flags: the rider faces the other way on the board */
#define KEEP_PITCH 0x4            /* flags: the slope does not turn the board */
#define FLAT 0x1                  /* flags: the board lies on the snow */
#define RIDE_HEIGHT 0x30000

enum {
    BOARD_PROBES = 2,   /* four corners, then the two sides */
    BOARD_SIDE = 6,
    BOARD_NOSE = 8,
    SHADOW_CORNERS = 9
};

extern Vec3i board_points[13];      /* points of the board */

void TurnX(Xform *m, s16 angle);
void TurnY(Xform *m, s16 angle);
void TurnZ(Xform *m, s16 angle);
void TurnJoin(Xform *a, Xform *b, Xform *out);
void TurnXYZ(Xform *m, s16 x, s16 y, s16 z);
void TurnXY(Xform *m, s16 x, s16 y);
void TurnZXY(Xform *m, s16 x, s16 y, s16 z);
void TurnZYX(Xform *m, s16 x, s16 y, s16 z);
void TurnPoint(Xform *m, Vec3i *in, Vec3i *out);
s32 DirectionOfLine(s32 x, s32 y);
s32 GroundHeight(s32 path, s32 x, s32 z);
void RiderFindPointAbove(Player *p);

/*
 * @routine 8008A940 RiderStandOnSlope
 * WHAT IT DOES: Stands a rider on the course: finds the slope under the board,
 *   turns the board to it, sets the rider's height and the shadow's corners.
 * HOW: Asks the ground's height under the four corners and the two sides of
 *   the board. The deeper of each left and right pair gives the pitch, the
 *   corners the slope's two angles. Then lifts the board out of the snow
 *   where a corner still dips in, builds the body's turn with the trick's own
 *   turning in it, and drops the shadow's four corners on the ground.
 * Entry: the rider. Exit: 1 when the rider is at its riding height, 0 when it
 *   was pressed lower; pitch, slope_pitch, slope_roll the angles,
 *   height_over_board and corner_lift the heights.
 */
s32 RiderStandOnSlope(Player *p) {
    Xform turn;
    Xform model;
    Xform body;
    Xform trick;
    Vec3i probe[6];
    Vec3i middle;
    s32 path;
    s16 i;
    s32 unused[2];
    s32 y;
    s32 height[6];
    s32 ground[6];
    s32 depth[6];
    s32 nose;
    s32 side;
    s32 unused2[4];

    p->corners_in_snow = 0;
    path = p->path_piece;
    TurnZ(&turn, p->board_roll);
    TurnPoint(&turn, &board_points[BOARD_SIDE], &probe[0]);
    side = probe[0].x;
    TurnX(&turn, p->pitch);
    TurnPoint(&turn, &board_points[BOARD_NOSE], &probe[0]);
    nose = probe[0].z;
    y = p->pos.y - RIDE_HEIGHT;
    TurnXY(&turn, p->pitch, p->heading);
    for (i = 0; i < 6; i++) {
        TurnPoint(&turn, &board_points[i + BOARD_PROBES], &probe[i]);
        probe[i].x += p->pos.x;
        probe[i].y += y;
        probe[i].z += p->pos.z;
        ground[i] = GroundHeight(path, probe[i].x, probe[i].z);
        height[i] = ground[i];
        depth[i] = ground[i] - probe[i].y;
        if (depth[i] < 0) {
            height[i] = probe[i].y;
        }
    }
    ground[4] = ((s64)ground[0] + ground[2]) / 2;
    ground[5] = ((s64)ground[1] + ground[3]) / 2;
    if (depth[0] < depth[1]) {
        depth[0] = depth[1];
        height[0] = height[1];
        ground[0] = ground[1];
    }
    if (depth[2] < depth[3]) {
        depth[2] = depth[3];
        height[2] = height[3];
        ground[2] = ground[3];
    }
    if (depth[4] < depth[5]) {
        depth[4] = depth[5];
        height[4] = height[5];
    }
    if (depth[0] >= 0 && depth[2] >= 0) {
        if (!(p->flags & KEEP_PITCH)) {
            p->pitch = DirectionOfLine(-(height[0] - height[2]), -nose * 2);
        }
        y = ((s64)height[0] + height[2]) / 2;
    } else if (depth[0] >= 0) {
        if (!(p->flags & KEEP_PITCH)) {
            p->pitch = DirectionOfLine(-(height[0] - height[4]), -nose);
        }
        y = height[4];
    } else if (depth[2] >= 0) {
        if (!(p->flags & KEEP_PITCH)) {
            p->pitch = DirectionOfLine(-(height[4] - height[2]), -nose);
        }
        y = height[4];
    }
    p->slope_pitch = DirectionOfLine(-(ground[0] - ground[2]), -nose * 2);
    p->slope_roll = DirectionOfLine(-(ground[4] - ground[5]), -side * 2);
    p->corner_lift = 0;
    TurnZXY(&turn, p->pitch, p->heading, p->board_roll);
    for (i = 0; i < 4; i++) {
        TurnPoint(&turn, &board_points[i + BOARD_PROBES], &probe[i]);
        probe[i].x += p->pos.x;
        probe[i].z += p->pos.z;
        probe[i].y = probe[i].y + y + p->corner_lift;
        height[i] = GroundHeight(path, probe[i].x, probe[i].z);
        if (probe[i].y < height[i]) {
            p->corner_lift = p->corner_lift + height[i] - probe[i].y;
        }
    }
    if (p->pos.y < y + RIDE_HEIGHT) {
        p->pos.y = y + (RIDE_HEIGHT - 1);
        p->height_over_board = RIDE_HEIGHT - 1;
    } else {
        p->pos.y = y + RIDE_HEIGHT;
        p->height_over_board = RIDE_HEIGHT;
    }
    trick.x = ((s64)turn.m[1][0] * p->body_height) / ONE;
    trick.y = ((s64)turn.m[1][1] * p->body_height) / ONE;
    trick.z = ((s64)turn.m[1][2] * p->body_height) / ONE;
    if (p->flags & SWITCHED) {
        TurnZYX(&trick, p->trick_pitch, -p->trick_yaw, -p->trick_roll);
        TurnJoin(&trick, &turn, &body);
    } else {
        TurnZYX(&trick, p->trick_pitch, p->trick_yaw, p->trick_roll);
        TurnY(&body, HALF_TURN);
        TurnJoin(&body, &turn, &model);
        TurnJoin(&trick, &model, &body);
    }
    if (p->flags & SWITCHED) {
        middle.x = (-(s64)body.m[0][0] * p->joints[0].x + (s64)body.m[1][0] * (p->joints[0].y - p->body_height) + (s64)body.m[2][0] * p->joints[0].z) / ONE;
        middle.y = (-(s64)body.m[0][1] * p->joints[0].x + (s64)body.m[1][1] * (p->joints[0].y - p->body_height) + (s64)body.m[2][1] * p->joints[0].z) / ONE;
        middle.z = (-(s64)body.m[0][2] * p->joints[0].x + (s64)body.m[1][2] * (p->joints[0].y - p->body_height) + (s64)body.m[2][2] * p->joints[0].z) / ONE;
        TurnXYZ(&model, p->joints[0].rx, -p->joints[0].ry, -p->joints[0].rz);
    } else {
        middle.x = ((s64)body.m[0][0] * p->joints[0].x + (s64)body.m[1][0] * (p->joints[0].y - p->body_height) + (s64)body.m[2][0] * p->joints[0].z) / ONE;
        middle.y = ((s64)body.m[0][1] * p->joints[0].x + (s64)body.m[1][1] * (p->joints[0].y - p->body_height) + (s64)body.m[2][1] * p->joints[0].z) / ONE;
        middle.z = ((s64)body.m[0][2] * p->joints[0].x + (s64)body.m[1][2] * (p->joints[0].y - p->body_height) + (s64)body.m[2][2] * p->joints[0].z) / ONE;
        TurnXYZ(&model, p->joints[0].rx, p->joints[0].ry, p->joints[0].rz);
    }
    middle.x += p->pos.x + trick.x;
    middle.z += p->pos.z + trick.z;
    TurnJoin(&model, &body, &turn);
    for (i = 0; i < 4; i++) {
        TurnPoint(&turn, &board_points[i + SHADOW_CORNERS], &p->shadow_corners[i]);
        p->shadow_corners[i].x += middle.x;
        p->shadow_corners[i].z += middle.z;
        p->shadow_corners[i].y = GroundHeight(path, p->shadow_corners[i].x, p->shadow_corners[i].z);
    }
    RiderFindPointAbove(p);
    if (p->height_over_board == RIDE_HEIGHT) {
        p->flags |= FLAT;
        return 1;
    }
    p->flags &= ~FLAT;
    return 0;
}

/*
 * @routine 8008B408 RiderLeanIntoTurn
 * WHAT IT DOES: Leans the board into a turn.
 * HOW: Moves the steering kept in lean_steering towards the wanted one, by 0x80 at most,
 *   scales it by the turn's sharpness and the speed (full from 0x40000 on), and
 *   brings the board's roll a quarter of the way there.
 * Entry: the rider, its speed ahead, the steering wanted. Exit: the lean aimed at;
 *   board_roll the board's roll.
 */
s32 RiderLeanIntoTurn(Player *p, s32 speed, s16 steer) {
    s32 scale;
    s16 gain;
    s16 lean;

    if (speed < 0) {
        speed = -speed;
    }
    steer *= 16;
    steer -= p->lean_steering;
    if (steer > 0x80) {
        steer = 0x80;
    }
    if (steer < -0x80) {
        steer = -0x80;
    }
    p->lean_steering += steer;
    steer = p->lean_steering * p->turn_sharpness / 0x3F;
    scale = speed * 0x117;
    if (speed > 0x40000) {
        gain = 0x117;
    } else {
        gain = scale / 0x40000;
    }
    steer = steer * gain / 0x1F0;
    lean = steer;
    p->board_roll += (lean - p->board_roll) >> 2;
    return lean;
}
