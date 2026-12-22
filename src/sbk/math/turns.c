/* Turns in space: sine and cosine, 3 by 3 matrices of 4.12 fixed point made
 * from angles, their products, and points turned by them. A full turn is
 * 0x1000. Points are rows: a point times a matrix gives the turned point. */
#include "sbk.h"

#define ONE 0x1000            /* 1.0, and also a full turn */
#define QUARTER_TURN 0x400
#define ANGLES 0x1000

extern s16 sine_table[ANGLES]; /* sines, 1.0 is 0x8000 */
extern Xform xform_identity;       /* no turn, no move */

/*
 * @routine 80097A80 XformClear
 * WHAT IT DOES: Clears a transform.
 * HOW: Copies the one that does nothing.
 * Entry: out. Exit: it is set.
 */
void XformClear(Xform *out) {
    *out = xform_identity;
}

/*
 * @routine 80097AE8 Sine
 * WHAT IT DOES: The sine of an angle.
 * HOW: From the table, three bits fewer; the two peaks are given by hand,
 *   as the table cannot hold 1.0.
 * Entry: an angle, any number of turns. Exit: -0x1000 to 0x1000.
 */
s16 Sine(s16 angle) {
    s16 sine;

    angle &= ANGLES - 1;
    if (angle == QUARTER_TURN) {
        return ONE;
    }
    if (angle == 3 * QUARTER_TURN) {
        return -ONE;
    }
    sine = sine_table[angle] >> 3;
    return sine;
}

/*
 * @routine 80097B48 Cosine
 * WHAT IT DOES: The cosine of an angle.
 * HOW: The sine a quarter turn further on.
 * Entry: an angle, any number of turns. Exit: -0x1000 to 0x1000.
 */
s16 Cosine(s16 angle) {
    s16 sine;

    angle = (angle + QUARTER_TURN) & (ANGLES - 1);
    if (angle == QUARTER_TURN) {
        return ONE;
    }
    if (angle == 3 * QUARTER_TURN) {
        return -ONE;
    }
    sine = sine_table[angle] >> 3;
    return sine;
}

/*
 * @routine 80097BAC TurnX
 * WHAT IT DOES: Makes a turn about the x axis.
 * HOW: Sets the nine places; the move is left alone.
 * Entry: out, the angle. Exit: the turn is set.
 */
void TurnX(Xform *out, s16 angle) {
    s32 sine;
    s32 cosine;

    sine = Sine(angle);
    cosine = Cosine(angle);
    out->m[0][0] = ONE;
    out->m[0][1] = 0;
    out->m[0][2] = 0;
    out->m[1][0] = 0;
    out->m[1][1] = cosine;
    out->m[1][2] = sine;
    out->m[2][0] = 0;
    out->m[2][1] = -sine;
    out->m[2][2] = cosine;
}

/*
 * @routine 80097C18 TurnY
 * WHAT IT DOES: Makes a turn about the y axis, a heading.
 * HOW: Sets the nine places; the move is left alone.
 * Entry: out, the angle. Exit: the turn is set.
 */
void TurnY(Xform *out, s16 angle) {
    s32 sine;
    s32 cosine;

    sine = Sine(angle);
    cosine = Cosine(angle);
    out->m[0][0] = cosine;
    out->m[0][1] = 0;
    out->m[0][2] = -sine;
    out->m[1][0] = 0;
    out->m[1][1] = ONE;
    out->m[1][2] = 0;
    out->m[2][0] = sine;
    out->m[2][1] = 0;
    out->m[2][2] = cosine;
}

/*
 * @routine 80097C84 TurnZ
 * WHAT IT DOES: Makes a turn about the z axis.
 * HOW: Sets the nine places; the move is left alone.
 * Entry: out, the angle. Exit: the turn is set.
 */
void TurnZ(Xform *out, s16 angle) {
    s32 sine;
    s32 cosine;

    sine = Sine(angle);
    cosine = Cosine(angle);
    out->m[0][0] = cosine;
    out->m[0][1] = sine;
    out->m[0][2] = 0;
    out->m[1][0] = -sine;
    out->m[1][1] = cosine;
    out->m[1][2] = 0;
    out->m[2][0] = 0;
    out->m[2][1] = 0;
    out->m[2][2] = ONE;
}

/*
 * @routine 80097CF0 TurnJoin
 * WHAT IT DOES: Joins two turns: first a, then b.
 * HOW: The matrix product a times b, each term cut to 4.12 by itself.
 * Entry: a, b, and out, which must be neither. Exit: the turn of out is set.
 */
void TurnJoin(Xform *a, Xform *b, Xform *out) {
    s32 i;
    s32 j;

    for (i = 0; i < 3; i++) {
        for (j = 0; j < 3; j++) {
            out->m[i][j] = a->m[i][0] * b->m[0][j] / 4096 + a->m[i][1] * b->m[1][j] / 4096 + a->m[i][2] * b->m[2][j] / 4096;
        }
    }
}

/*
 * @routine 80097DA4 TurnXYZ
 * WHAT IT DOES: Makes a turn about x, then y, then z in one go.
 * HOW: The product of the three written out.
 * Entry: out, the three angles. Exit: the turn is set.
 */
void TurnXYZ(Xform *out, s16 x, s16 y, s16 z) {
    s32 sin_x;
    s32 cos_x;
    s32 sin_y;
    s32 cos_y;
    s32 sin_z;
    s32 cos_z;

    sin_x = Sine(x);
    cos_x = Cosine(x);
    sin_y = Sine(y);
    cos_y = Cosine(y);
    sin_z = Sine(z);
    cos_z = Cosine(z);
    out->m[0][0] = cos_y * cos_z / 4096;
    out->m[0][1] = cos_y * sin_z / 4096;
    out->m[0][2] = -sin_y;
    out->m[1][0] = sin_x * sin_y / 4096 * cos_z / 4096 + cos_x * -sin_z / 4096;
    out->m[1][1] = sin_x * sin_y / 4096 * sin_z / 4096 + cos_x * cos_z / 4096;
    out->m[1][2] = sin_x * cos_y / 4096;
    out->m[2][0] = cos_x * sin_y / 4096 * cos_z / 4096 + sin_x * sin_z / 4096;
    out->m[2][1] = cos_x * sin_y / 4096 * sin_z / 4096 + -sin_x * cos_z / 4096;
    out->m[2][2] = cos_x * cos_y / 4096;
}

/*
 * @routine 80097FE4 TurnXY
 * WHAT IT DOES: Makes a turn about x, then y: a slope and a heading.
 * HOW: The product of the two written out.
 * Entry: out, the two angles. Exit: the turn is set.
 */
void TurnXY(Xform *out, s16 x, s16 y) {
    s32 sin_x;
    s32 cos_x;
    s32 sin_y;
    s32 cos_y;

    sin_x = Sine(x);
    cos_x = Cosine(x);
    sin_y = Sine(y);
    cos_y = Cosine(y);
    out->m[0][0] = cos_y;
    out->m[0][1] = 0;
    out->m[0][2] = -sin_y;
    out->m[1][0] = sin_x * sin_y / 4096;
    out->m[1][1] = cos_x;
    out->m[1][2] = sin_x * cos_y / 4096;
    out->m[2][0] = cos_x * sin_y / 4096;
    out->m[2][1] = -sin_x;
    out->m[2][2] = cos_x * cos_y / 4096;
}

/*
 * @routine 800980D0 TurnZX
 * WHAT IT DOES: Makes a turn about z, then x.
 * HOW: Two single turns joined.
 * Entry: out, the angles about x and z. Exit: the turn is set.
 */
void TurnZX(Xform *out, s16 x, s16 z) {
    Xform first;
    Xform second;

    TurnZ(&first, z);
    TurnX(&second, x);
    TurnJoin(&first, &second, out);
}

/*
 * @routine 80098124 TurnXZ
 * WHAT IT DOES: Makes a turn about x, then z.
 * HOW: Two single turns joined.
 * Entry: out, the angles about x and z. Exit: the turn is set.
 */
void TurnXZ(Xform *out, s16 x, s16 z) {
    Xform first;
    Xform second;

    TurnX(&first, x);
    TurnZ(&second, z);
    TurnJoin(&first, &second, out);
}

/*
 * @routine 80098174 TurnZY
 * WHAT IT DOES: Makes a turn about z, then y.
 * HOW: Two single turns joined.
 * Entry: out, the angles about y and z. Exit: the turn is set.
 */
void TurnZY(Xform *out, s16 y, s16 z) {
    Xform first;
    Xform second;

    TurnZ(&first, z);
    TurnY(&second, y);
    TurnJoin(&first, &second, out);
}

/*
 * @routine 800981C8 TurnZXY
 * WHAT IT DOES: Makes a turn about z, then x, then y in one go: what a body
 *   with a heading, a slope and a roll needs.
 * HOW: The product of the three written out.
 * Entry: out, the three angles. Exit: the turn is set.
 */
void TurnZXY(Xform *out, s16 x, s16 y, s16 z) {
    s32 sin_x;
    s32 cos_x;
    s32 sin_y;
    s32 cos_y;
    s32 sin_z;
    s32 cos_z;

    sin_x = Sine(x);
    cos_x = Cosine(x);
    sin_y = Sine(y);
    cos_y = Cosine(y);
    sin_z = Sine(z);
    cos_z = Cosine(z);
    out->m[0][0] = (cos_z * cos_y + sin_z * sin_x / 4096 * sin_y) / 4096;
    out->m[0][1] = sin_z * cos_x / 4096;
    out->m[0][2] = (-sin_y * cos_z + sin_z * sin_x / 4096 * cos_y) / 4096;
    out->m[1][0] = (-sin_z * cos_y + cos_z * sin_x / 4096 * sin_y) / 4096;
    out->m[1][1] = cos_z * cos_x / 4096;
    out->m[1][2] = (-sin_z * -sin_y + cos_z * sin_x / 4096 * cos_y) / 4096;
    out->m[2][0] = cos_x * sin_y / 4096;
    out->m[2][1] = -sin_x;
    out->m[2][2] = cos_x * cos_y / 4096;
}

/*
 * @routine 800983E4 TurnYZX
 * WHAT IT DOES: Makes a turn about y, then z, then x.
 * HOW: Three single turns joined, the second place used twice.
 * Entry: out, the three angles. Exit: the turn is set.
 */
void TurnYZX(Xform *out, s16 x, s16 y, s16 z) {
    Xform first;
    Xform second;
    Xform both;

    TurnY(&first, y);
    TurnZ(&second, z);
    TurnJoin(&first, &second, &both);
    TurnX(&second, x);
    TurnJoin(&both, &second, out);
}

/*
 * @routine 80098458 TurnZYX
 * WHAT IT DOES: Makes a turn about z, then y, then x.
 * HOW: Three single turns joined, the second place used twice.
 * Entry: out, the three angles. Exit: the turn is set.
 */
void TurnZYX(Xform *out, s16 x, s16 y, s16 z) {
    Xform first;
    Xform second;
    Xform both;

    TurnY(&first, y);
    TurnZ(&second, z);
    TurnJoin(&second, &first, &both);
    TurnX(&second, x);
    TurnJoin(&both, &second, out);
}

/*
 * @routine 800984CC TurnXZY
 * WHAT IT DOES: Makes a turn about x, then z, then y. Nothing is known to
 *   reach it.
 * HOW: Three single turns joined, the second place used twice.
 * Entry: out, the three angles. Exit: the turn is set.
 */
void TurnXZY(Xform *out, s16 x, s16 y, s16 z) {
    Xform first;
    Xform second;
    Xform both;

    TurnX(&first, x);
    TurnZ(&second, z);
    TurnJoin(&first, &second, &both);
    TurnY(&second, y);
    TurnJoin(&both, &second, out);
}

/*
 * @routine 8009853C TurnYX
 * WHAT IT DOES: Makes a turn about y, then x: what a camera needs.
 * HOW: Two single turns joined.
 * Entry: out, the angles about x and y. Exit: the turn is set.
 */
void TurnYX(Xform *out, s16 x, s16 y) {
    Xform first;
    Xform second;

    TurnY(&first, y);
    TurnX(&second, x);
    TurnJoin(&first, &second, out);
}

/*
 * @routine 80098590 TurnPoint
 * WHAT IT DOES: Turns a point.
 * HOW: The row times the matrix in 64 bits; the move is not added.
 * Entry: the turn, the point, and out, which must not be the point. Exit:
 *   out is set.
 */
void TurnPoint(Xform *turn, Vec3i *in, Vec3i *out) {
    out->x = (s64)turn->m[0][0] * in->x / 4096 + (s64)turn->m[1][0] * in->y / 4096 + (s64)turn->m[2][0] * in->z / 4096;
    out->y = (s64)turn->m[0][1] * in->x / 4096 + (s64)turn->m[1][1] * in->y / 4096 + (s64)turn->m[2][1] * in->z / 4096;
    out->z = (s64)turn->m[0][2] * in->x / 4096 + (s64)turn->m[1][2] * in->y / 4096 + (s64)turn->m[2][2] * in->z / 4096;
}

/*
 * @routine 800987A0 XformJoin
 * WHAT IT DOES: Joins two transforms: first a, then b.
 * HOW: The place of a is turned by b and moved by b, then the turns are
 *   joined.
 * Entry: a, b, and out, which must be neither. Exit: out is set.
 */
void XformJoin(Xform *a, Xform *b, Xform *out) {
    out->x = (s64)b->m[0][0] * a->x / 4096 + (s64)b->m[1][0] * a->y / 4096 + (s64)b->m[2][0] * a->z / 4096;
    out->y = (s64)b->m[0][1] * a->x / 4096 + (s64)b->m[1][1] * a->y / 4096 + (s64)b->m[2][1] * a->z / 4096;
    out->z = (s64)b->m[0][2] * a->x / 4096 + (s64)b->m[1][2] * a->y / 4096 + (s64)b->m[2][2] * a->z / 4096;
    out->x += b->x;
    out->y += b->y;
    out->z += b->z;
    TurnJoin(a, b, out);
}

/*
 * @routine 800989EC XformJoinPlace
 * WHAT IT DOES: As XformJoin for the place alone. Nothing is known to
 *   reach it.
 * HOW: The turn of out is left as it was.
 * Entry: a, b, and out, which must not be a. Exit: the place of out is set.
 */
void XformJoinPlace(Xform *a, Xform *b, Xform *out) {
    out->x = (s64)b->m[0][0] * a->x / 4096 + (s64)b->m[1][0] * a->y / 4096 + (s64)b->m[2][0] * a->z / 4096;
    out->y = (s64)b->m[0][1] * a->x / 4096 + (s64)b->m[1][1] * a->y / 4096 + (s64)b->m[2][1] * a->z / 4096;
    out->z = (s64)b->m[0][2] * a->x / 4096 + (s64)b->m[1][2] * a->y / 4096 + (s64)b->m[2][2] * a->z / 4096;
    out->x += b->x;
    out->y += b->y;
    out->z += b->z;
}

/*
 * @routine 80098C30 SquareRoot
 * WHAT IT DOES: The square root of a 64-bit number, cut to a whole one.
 * HOW: Two bits of the number and one of the root at a time, from the top.
 *   double_root holds twice the root so far; a bit fits when what is left of the
 *   number reaches double_root + 1 at that place, and is taken off then.
 * Entry: the number. Exit: its root.
 */
s32 SquareRoot(u64 number) {
    s32 shift;
    u64 double_root;
    u64 root;

    root = double_root = 0;
    for (shift = 62; shift >= 0; shift -= 2) {
        double_root += double_root;
        root += root;
        if (double_root < (number >> shift)) {
            double_root++;
            number -= double_root << shift;
            double_root++;
            root++;
        }
    }
    return root;
}
