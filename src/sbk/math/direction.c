/* Which way something lies: the arc tangent, in 4096ths of a turn. */
#include "sbk.h"

#define STEPS 640               /* the table runs from slope 0 to 1 in this many steps */
#define QUARTER 0x400
#define HALF 0x800
#define TURN 0x1000

extern s16 arc_tangents[];        /* the angle of each slope, up to an eighth of a turn */

/*
 * @routine 8004908C DirectionOfLine
 * WHAT IT DOES: Gives the direction of a line on the ground.
 * HOW: Splits the plane in quarters by the signs, each quarter in halves by
 *   which part is longer, and looks up short over long. The result is negative
 *   or 0; its low 12 bits are the angle.
 * Entry: the line's x and z. Exit: the angle, 0 for no line at all.
 */
s16 DirectionOfLine(s32 x, s32 z) {
    s16 way;
    s32 angle;

    z = -z;
    if (x == 0 && z == 0) {
        return 0;
    }
    if (x >= 0 && z >= 0) {
        if (x < z) {
            angle = arc_tangents[(s16)((s64)STEPS * x / z)];
            return -angle;
        } else {
            way = QUARTER - arc_tangents[(s16)((s64)STEPS * z / x)];
            return -way;
        }
    }
    if (x >= 0 && z < 0) {
        z *= -1;
        if (z < x) {
            angle = arc_tangents[(s16)((s64)STEPS * z / x)];
            way = angle + QUARTER;
            return -way;
        } else {
            way = HALF - arc_tangents[(s16)((s64)STEPS * x / z)];
            return -way;
        }
    }
    if (x < 0 && z < 0) {
        x *= -1;
        z *= -1;
        if (x < z) {
            angle = arc_tangents[(s16)((s64)STEPS * x / z)];
            way = angle + HALF;
            return -way;
        } else {
            way = HALF + QUARTER - arc_tangents[(s16)((s64)STEPS * z / x)];
            return -way;
        }
    }
    if (x < 0 && z >= 0) {
        x *= -1;
        if (z < x) {
            angle = arc_tangents[(s16)((s64)STEPS * z / x)];
            way = angle + HALF + QUARTER;
            return -way;
        } else {
            way = TURN - arc_tangents[(s16)((s64)STEPS * x / z)];
            return -way;
        }
    }
    return 0;
}

/*
 * @routine 8004940C DirectionBetween
 * WHAT IT DOES: Gives the direction from one place to another.
 * HOW: DirectionOfLine of the difference.
 * Entry: x and z of the first, x and z of the second. Exit: the angle.
 */
s16 DirectionBetween(s32 from_x, s32 from_z, s32 to_x, s32 to_z) {
    return DirectionOfLine(to_x - from_x, to_z - from_z);
}
