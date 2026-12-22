/* A rider and the ground: kept out of the walls, laid on the snow, and told
 * whether he stands on it. */
#include "sbk.h"

/* Points of the board, seen from the rider: 0 and 1 its two ends for the walls,
 * 2 to 5 its corners, 6 and 7 its sides, 9 to 12 the corners that cast shadows. */
extern Vec3i board_points[13];

/*
 * @routine 80089374 RiderGroundSettle
 * WHAT IT DOES: Settles a rider against the course: walls push him out, the board
 *   lies along the snow under it, and its corners get their shadows.
 * HOW: Walls of kind 1 leave bit 1 in touches, those of kind 3 bit 0x200. Under the
 *   flags 0x7C000 he is one wide circle; else both ends of the board are tried
 *   too, and the board is turned to lie between where they end up. Then, three
 *   times over, the board's pitch is taken from the ground under its ends, unless
 *   flag 4 holds it. height_over_board is how high he stands over the board,
 *   corner_lift what the lowest corner still has to be lifted, slope_pitch and
 *   slope_roll the slope along and across. His legs lift him to stance_height a little
 *   faster than gravity pulls him down. From the very bottom the first lift is three
 *   quarters of a frame's at 60 ticks, and the next tick gives the last; what a tick would
 *   not have done of it is no speed. When the snow stops his fall the whole way he came down
 *   in the tick is his speed, what RiderMove made up for as well.
 * Entry: the rider. Exit: 1 if he is on the snow, else 0.
 */
s32 RiderGroundSettle(Player *p) {
    Xform turn;
    Xform board;
    Xform upright;
    Xform body;
    Vec3i point[6];
    s32 sine;
    s32 cosine;
    s32 x;
    s32 y;
    s32 z;
    s32 dx;
    s32 dz;
    s32 skip_x;
    s32 skip_z;
    s32 hit;
    s32 ground[6];
    s32 height[6];
    s32 gap[6];
    s32 nose;
    s32 side;
    s32 level;
    s32 lift;
    s32 rest;
    s16 i;
    s16 pass;
    s32 cell;

    p->corners_in_snow = 0;
    rest = 0;
    if (tick_hz != 30 && ((p->flags & 0x200) || p->height_over_board > p->stance_height)) {
        rest = TickRest(-((p->flags & 0x200) ? p->air_gravity : p->gravity));
    }
    cell = GroundCellFind(p->path_piece, p->pos.x, p->pos.z);
    GroundKindWallsPush(cell, p->pos.x, p->pos.z, 0x60000, 2, &dx, &dz, &skip_x, &skip_z);
    if (dx != 0 || dz != 0) {
        p->pos.x += dx;
        p->pos.z += dz;
    }
    if (p->flags & 0x7C000) {
        cell = GroundCellFind(p->path_piece, p->pos.x, p->pos.z);
        GroundKindWallsPush(cell, p->pos.x, p->pos.z, 0xC0000, 1, &dx, &dz, &p->rebound_x, &p->rebound_z);
        if (dx != 0 || dz != 0) {
            p->pos.x += dx;
            p->pos.z += dz;
            p->touches |= 1;
        }
        cell = GroundCellFind(p->path_piece, p->pos.x, p->pos.z);
        GroundKindWallsPush(cell, p->pos.x, p->pos.z, 0xC0000, 3, &dx, &dz, &p->rebound_x, &p->rebound_z);
        if (dx != 0 || dz != 0) {
            p->pos.x += dx;
            p->pos.z += dz;
            p->touches |= 0x200;
        }
    } else {
        cell = GroundCellFind(p->path_piece, p->pos.x, p->pos.z);
        GroundKindWallsPush(cell, p->pos.x, p->pos.z, 0x78000, 1, &dx, &dz, &p->rebound_x, &p->rebound_z);
        if (dx != 0 || dz != 0) {
            p->touches |= 1;
            p->pos.x += dx;
            p->pos.z += dz;
        }
        cell = GroundCellFind(p->path_piece, p->pos.x, p->pos.z);
        GroundKindWallsPush(cell, p->pos.x, p->pos.z, 0x78000, 3, &dx, &dz, &p->rebound_x, &p->rebound_z);
        if (dx != 0 || dz != 0) {
            p->touches |= 0x200;
            p->pos.x += dx;
            p->pos.z += dz;
        }
        sine = Sine(p->heading);
        cosine = Cosine(p->heading);
        hit = 0;
        for (i = 0; i < 2; i++) {
            point[i].x = ((s64)board_points[i].x * cosine + (s64)board_points[i].z * sine) / 0x1000;
            point[i].z = ((s64)board_points[i].x * -sine + (s64)board_points[i].z * cosine) / 0x1000;
            point[i].x += p->pos.x;
            point[i].z += p->pos.z;
            cell = GroundCellFind(p->path_piece, point[i].x, point[i].z);
            GroundKindWallsPush(cell, point[i].x, point[i].z, 0x4C000, 1, &dx, &dz, &p->rebound_x, &p->rebound_z);
            if (dx != 0 || dz != 0) {
                point[i].x += dx;
                point[i].z += dz;
                hit = 1;
                p->touches |= 1;
            }
            cell = GroundCellFind(p->path_piece, point[i].x, point[i].z);
            GroundKindWallsPush(cell, point[i].x, point[i].z, 0x4C000, 3, &dx, &dz, &p->rebound_x, &p->rebound_z);
            if (dx != 0 || dz != 0) {
                point[i].x += dx;
                point[i].z += dz;
                hit = 1;
                p->touches |= 0x200;
            }
        }
        if (hit != 0) {
            p->heading = DirectionBetween(point[1].x, point[1].z, point[0].x, point[0].z);
            p->pos.x = ((s64)point[0].x + point[1].x) / 2;
            p->pos.z = ((s64)point[0].z + point[1].z) / 2;
            sine = Sine(p->heading);
            cosine = Cosine(p->heading);
            for (i = 0; i < 2; i++) {
                point[i].x = ((s64)board_points[i].x * cosine + (s64)board_points[i].z * sine) / 0x1000;
                point[i].z = ((s64)board_points[i].x * -sine + (s64)board_points[i].z * cosine) / 0x1000;
                point[i].x += p->pos.x;
                point[i].z += p->pos.z;
                cell = GroundCellFind(p->path_piece, point[i].x, point[i].z);
                GroundKindWallsPush(cell, point[i].x, point[i].z, 0x4C000, 1, &dx, &dz, &p->rebound_x, &p->rebound_z);
                if (dx != 0 || dz != 0) {
                    p->pos.x += dx;
                    p->pos.z += dz;
                }
                cell = GroundCellFind(p->path_piece, point[i].x, point[i].z);
                GroundKindWallsPush(cell, point[i].x, point[i].z, 0x4C000, 3, &dx, &dz, &p->rebound_x, &p->rebound_z);
                if (dx != 0 || dz != 0) {
                    p->pos.x += dx;
                    p->pos.z += dz;
                }
            }
        }
    }
    sine = Sine(p->board_roll);
    cosine = Cosine(p->board_roll);
    side = ((s64)board_points[6].x * cosine + (s64)board_points[6].y * -sine) / 0x1000;
    lift = p->feet_y;
    p->path_piece = GroundCellFind(p->path_piece, p->pos.x, p->pos.z);
    level = GroundHeight(p->path_piece, p->pos.x, p->pos.z);
    if (lift < level) {
        lift = level;
    }
    level = lift;
    for (pass = 0; pass < 3; pass++) {
        sine = Sine(p->pitch);
        cosine = Cosine(p->pitch);
        nose = ((s64)board_points[8].y * sine + (s64)board_points[8].z * cosine) / 0x1000;
        TurnXY(&turn, p->pitch, p->heading);
        for (i = 0; i < 6; i++) {
            TurnPoint(&turn, &board_points[i + 2], &point[i]);
            point[i].x += p->pos.x;
            point[i].y += lift;
            point[i].z += p->pos.z;
            height[i] = GroundHeight(GroundCellFind(p->path_piece, point[i].x, point[i].z), point[i].x, point[i].z);
            ground[i] = height[i];
            gap[i] = height[i] - point[i].y;
            if (gap[i] < 0) {
                ground[i] = point[i].y;
            }
        }
        height[4] = ((s64)height[0] + height[2]) / 2;
        height[5] = ((s64)height[1] + height[3]) / 2;
        if (gap[0] < gap[1]) {
            gap[0] = gap[1];
            ground[0] = ground[1];
            height[0] = height[1];
        }
        if (gap[2] < gap[3]) {
            gap[2] = gap[3];
            ground[2] = ground[3];
            height[2] = height[3];
        }
        if (gap[4] < gap[5]) {
            gap[4] = gap[5];
            ground[4] = ground[5];
        }
        if (gap[0] >= 0 && gap[2] >= 0) {
            if (!(p->flags & 4)) {
                p->pitch = DirectionOfLine(-(ground[0] - ground[2]), -nose * 2) & 0xFFF;
            }
            level = ((s64)ground[0] + ground[2]) / 2;
        } else if (gap[0] >= 0) {
            if (!(p->flags & 4)) {
                p->pitch = DirectionOfLine(-(ground[0] - ground[4]), -nose) & 0xFFF;
            }
            level = ground[4];
        } else if (gap[2] >= 0) {
            if (!(p->flags & 4)) {
                p->pitch = DirectionOfLine(-(ground[4] - ground[2]), -nose) & 0xFFF;
            }
            level = ground[4];
        }
    }
    p->slope_pitch = DirectionOfLine(-(height[0] - height[2]), -nose * 2);
    p->slope_roll = DirectionOfLine(-(height[4] - height[5]), -side * 2);
    p->corner_lift = 0;
    TurnZXY(&turn, p->pitch, p->heading, p->board_roll);
    for (i = 0; i < 4; i++) {
        TurnPoint(&turn, &board_points[i + 2], &point[i]);
        point[i].x += p->pos.x;
        point[i].z += p->pos.z;
        point[i].y += level + p->corner_lift;
        ground[i] = GroundHeight(GroundCellFind(p->path_piece, point[i].x, point[i].z), point[i].x, point[i].z);
        if (point[i].y < ground[i]) {
            p->corner_lift += ground[i] - point[i].y;
        }
    }
    p->height_over_board = p->pos.y - level;
    hit = 0;
    if (p->height_over_board < 0) {
        p->pos.y -= p->height_over_board;
        p->height_over_board = 0;
        p->last_pos.y -= rest;
        hit = 1;
    }
    lift = 0;
    if (p->height_over_board < p->stance_height) {
        lift = p->stance_height - p->height_over_board;
        if (lift > TickGainOfPlace(LEGS_LIFT(p))) {
            lift = TickGainOfPlace(LEGS_LIFT(p));
        }
    }
    p->height_over_board += lift;
    p->pos.y += lift;
    if (hit != 0 && tick_hz != 30) {
        lift = (p->stance_height < LEGS_LIFT(p) ? p->stance_height : LEGS_LIFT(p)) * 3 / 4 - lift;
        if (lift > 0) {
            p->height_over_board += lift;
            p->pos.y += lift;
            p->last_pos.y += lift;
        }
    }
    body.x = (s64)turn.m[1][0] * p->body_height / 0x1000;
    body.y = (s64)turn.m[1][1] * p->body_height / 0x1000;
    body.z = (s64)turn.m[1][2] * p->body_height / 0x1000;
    if (p->flags & 0x400) {
        TurnZYX(&body, p->trick_pitch, -p->trick_yaw, -p->trick_roll);
        TurnJoin(&body, &turn, &upright);
    } else {
        TurnZYX(&body, p->trick_pitch, p->trick_yaw, p->trick_roll);
        TurnY(&upright, 0x800);
        TurnJoin(&upright, &turn, &board);
        TurnJoin(&body, &board, &upright);
    }
    if (p->flags & 0x400) {
        x = (-(s64)upright.m[0][0] * p->joints[0].x + (s64)upright.m[1][0] * (p->joints[0].y - p->body_height) + (s64)upright.m[2][0] * p->joints[0].z) / 0x1000;
        y = (-(s64)upright.m[0][1] * p->joints[0].x + (s64)upright.m[1][1] * (p->joints[0].y - p->body_height) + (s64)upright.m[2][1] * p->joints[0].z) / 0x1000;
        z = (-(s64)upright.m[0][2] * p->joints[0].x + (s64)upright.m[1][2] * (p->joints[0].y - p->body_height) + (s64)upright.m[2][2] * p->joints[0].z) / 0x1000;
        TurnXYZ(&board, p->joints[0].rx, -p->joints[0].ry, -p->joints[0].rz);
    } else {
        x = ((s64)upright.m[0][0] * p->joints[0].x + (s64)upright.m[1][0] * (p->joints[0].y - p->body_height) + (s64)upright.m[2][0] * p->joints[0].z) / 0x1000;
        y = ((s64)upright.m[0][1] * p->joints[0].x + (s64)upright.m[1][1] * (p->joints[0].y - p->body_height) + (s64)upright.m[2][1] * p->joints[0].z) / 0x1000;
        z = ((s64)upright.m[0][2] * p->joints[0].x + (s64)upright.m[1][2] * (p->joints[0].y - p->body_height) + (s64)upright.m[2][2] * p->joints[0].z) / 0x1000;
        TurnXYZ(&board, p->joints[0].rx, p->joints[0].ry, p->joints[0].rz);
    }
    x += p->pos.x + body.x;
    y += p->pos.y - p->height_over_board + p->corner_lift + body.y + 0xA000;
    z += p->pos.z + body.z;
    TurnJoin(&board, &upright, &turn);
    for (i = 0; i < 4; i++) {
        TurnPoint(&turn, &board_points[i + 9], &p->board_corners[i]);
        p->board_corners[i].x += x;
        p->board_corners[i].y += y;
        p->board_corners[i].z += z;
        p->shadow_corners[i] = p->board_corners[i];
        p->shadow_corners[i].y = GroundHeight(GroundCellFind(p->path_piece, p->shadow_corners[i].x, p->shadow_corners[i].z), p->shadow_corners[i].x, p->shadow_corners[i].z);
        if (p->board_corners[i].y <= p->shadow_corners[i].y + 0x2C000) {
            p->corners_in_snow |= 1 << i;
        }
    }
    RiderFindPointAbove(p);
    if (p->height_over_board == 0x60000) {
        p->flags |= 1;
        return 1;
    }
    p->flags &= ~1;
    if (p->flags & 0x1000000) {
        p->board_roll = p->slope_roll;
        p->board_roll &= 0xFFF;
        if (p->board_roll > 0x800) {
            p->board_roll -= 0x1000;
        }
    }
    return 0;
}
