/* Which way something lies: the arc tangent, in 8192ths of a turn. */
#include "sbk2.h"

#define STEPS 640                /* the table runs from slope 0 to 1 in this many steps */
#define QUARTER 0x400            /* the table's angles are in 4096ths */
#define HALF 0x800
#define TURN 0x1000
#define ANGLE_BITS 0x1FFF

extern s16 slope_angles[];         /* the angle of each slope, up to an eighth of a turn */

/*
 * @routine 8006CF7C DirectionOfLine
 * WHAT IT DOES: Gives the direction of a line on the ground.
 * HOW: Splits the plane in quarters by the signs, each quarter in halves by which part is longer, and looks up short over
 *   long. The table counts in 4096ths of a turn, so the angle is doubled.
 * Entry: the line's x and z. Exit: the angle, 0 to 0x1FFF; 0 for no line at all.
 */
s32 DirectionOfLine(s32 x, s32 z) {
    s16 way;
    s32 angle;

    z = -z;
    if (x == 0 && z == 0) {
        return 0;
    }
    if (x >= 0 && z >= 0) {
        if (x < z) {
            angle = slope_angles[(s16)((s64)x * STEPS / z)];
            return (-angle * 2) & ANGLE_BITS;
        } else {
            way = QUARTER - slope_angles[(s16)((s64)z * STEPS / x)];
            return -(way * 2) & ANGLE_BITS;
        }
    }
    if (x >= 0 && z < 0) {
        z = -z;
        if (z < x) {
            way = slope_angles[(s16)((s64)z * STEPS / x)] + QUARTER;
            return -(way * 2) & ANGLE_BITS;
        } else {
            way = HALF - slope_angles[(s16)((s64)x * STEPS / z)];
            return -(way * 2) & ANGLE_BITS;
        }
    }
    if (x < 0 && z < 0) {
        x = -x;
        z = -z;
        if (x < z) {
            way = slope_angles[(s16)((s64)x * STEPS / z)] + HALF;
            return -(way * 2) & ANGLE_BITS;
        } else {
            way = HALF + QUARTER - slope_angles[(s16)((s64)z * STEPS / x)];
            return -(way * 2) & ANGLE_BITS;
        }
    }
    if (x < 0 && z >= 0) {
        x = -x;
        if (z < x) {
            way = slope_angles[(s16)((s64)z * STEPS / x)] + HALF + QUARTER;
            return -(way * 2) & ANGLE_BITS;
        } else {
            way = TURN - slope_angles[(s16)((s64)x * STEPS / z)];
            return -(way * 2) & ANGLE_BITS;
        }
    }
    return 0;
}

/*
 * @routine 8006D21C DirectionBetween
 * WHAT IT DOES: Gives the direction from one place to another.
 * HOW: DirectionOfLine of the difference.
 * Entry: x and z of the first, x and z of the second. Exit: the angle.
 */
s16 DirectionBetween(s32 from_x, s32 from_z, s32 to_x, s32 to_z) {
    return DirectionOfLine(to_x - from_x, to_z - from_z);
}
