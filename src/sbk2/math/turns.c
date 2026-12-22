/* Turns in space: sine and cosine, 3 by 3 matrices of 3.13 fixed point made from angles, their products, and points
 * turned by them. A full turn is 0x2000. Points are rows: a point times a matrix gives the turned point. */
#include "sbk2.h"

#define ONE 0x2000               /* 1.0, and also a full turn */
#define QUARTER 0x800

/* a row of whole numbers times a column of the matrix. A place is too wide for one product, so its high and its low
 * half are multiplied by themselves */
#define ROW(x, a, y, b, z, c) \
    (((x) >> 16) * ((a) << 3) + ((x) & 0xFFFF) * (a) / ONE + \
     ((y) >> 16) * ((b) << 3) + ((y) & 0xFFFF) * (b) / ONE + \
     ((z) >> 16) * ((c) << 3) + ((z) & 0xFFFF) * (c) / ONE)

extern Xform unturned_place;         /* no turn; the move is set as needed */

s16 sins(u16 angle);
s16 coss(u16 angle);
void XformJoin(Xform *a, Xform *b, Xform *out);

/*
 * @routine 8006A540 Sine
 * WHAT IT DOES: The sine of an angle.
 * HOW: From the library's table, two bits fewer; the two peaks are given by hand, as the table cannot hold 1.0.
 * Entry: an angle, any number of turns. Exit: -0x2000 to 0x2000.
 */
s32 Sine(s16 angle) {
    s16 turn;

    turn = angle & (ONE - 1);
    if (turn == QUARTER) {
        return ONE;
    }
    if (turn == 3 * QUARTER) {
        return -ONE;
    }
    return sins(turn << 3) >> 2;
}

/*
 * @routine 8006A588 Cosine
 * WHAT IT DOES: The cosine of an angle.
 * HOW: As Sine; the peaks are at no turn and at half a turn.
 * Entry: an angle, any number of turns. Exit: -0x2000 to 0x2000.
 */
s32 Cosine(s16 angle) {
    s16 turn;

    turn = angle & (ONE - 1);
    if (turn == 0) {
        return ONE;
    }
    if (turn == 2 * QUARTER) {
        return -ONE;
    }
    return coss(turn << 3) >> 2;
}

/*
 * @routine 8006A5CC TurnX
 * WHAT IT DOES: Makes a turn about the x axis.
 * HOW: Sets the nine places; the move is left alone.
 * Entry: out, the angle. Exit: the turn is set.
 */
void TurnX(Xform *out, s16 angle) {
    u16 sine;
    u32 cosine;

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
 * @routine 8006A640 TurnY
 * WHAT IT DOES: Makes a turn about the y axis, a heading.
 * HOW: Sets the nine places; the move is left alone.
 * Entry: out, the angle. Exit: the turn is set.
 */
void TurnY(Xform *out, u16 angle) {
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
 * @routine 8006A6B0 TurnZ
 * WHAT IT DOES: Makes a turn about the z axis.
 * HOW: Sets the nine places; the move is left alone.
 * Entry: out, the angle. Exit: the turn is set.
 */
void TurnZ(Xform *out, u16 angle) {
    u16 sine;
    s32 cosine;
    s32 whole;

    sine = Sine(angle);
    whole = Cosine(angle);
    cosine = whole;
    out->m[0][1] = sine;
    out->m[0][0] = cosine;
    out->m[0][2] = 0;
    out->m[1][0] = -sine;
    out->m[1][1] = cosine;
    out->m[1][2] = 0;
    out->m[2][0] = 0;
    out->m[2][1] = 0;
    out->m[2][2] = ONE;
}

/*
 * @routine 8006A724 TurnXY
 * WHAT IT DOES: Makes a turn about x, then y: a slope and a heading.
 * HOW: The product of the two written out.
 * Entry: out, the two angles. Exit: the turn is set.
 */
void TurnXY(Xform *out, u16 x, u16 y) {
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
    out->m[1][0] = sin_x * sin_y / ONE;
    out->m[1][1] = cos_x;
    out->m[1][2] = sin_x * cos_y / ONE;
    out->m[2][0] = cos_x * sin_y / ONE;
    out->m[2][1] = -sin_x;
    out->m[2][2] = cos_x * cos_y / ONE;
}

/*
 * @routine 8006A838 TurnYX
 * WHAT IT DOES: Makes a turn about y, then x: what a camera needs.
 * HOW: The product of the two written out.
 * Entry: out, the angles about y and x. Exit: the turn is set.
 */
void TurnYX(Xform *out, u16 y, u16 x) {
    s32 sin_x;
    s32 cos_x;
    s32 sin_y;
    s32 cos_y;

    sin_x = Sine(x);
    cos_x = Cosine(x);
    sin_y = Sine(y);
    cos_y = Cosine(y);
    out->m[0][0] = cos_y;
    out->m[0][1] = -sin_y * -sin_x / ONE;
    out->m[0][2] = -sin_y * cos_x / ONE;
    out->m[1][0] = 0;
    out->m[1][1] = cos_x;
    out->m[1][2] = sin_x;
    out->m[2][0] = sin_y;
    out->m[2][1] = cos_y * -sin_x / ONE;
    out->m[2][2] = cos_y * cos_x / ONE;
}

/*
 * @routine 8006A948 TurnZX
 * WHAT IT DOES: Makes a turn about z, then x.
 * HOW: The product of the two written out.
 * Entry: out, the angles about z and x. Exit: the turn is set.
 */
void TurnZX(Xform *out, u16 z, u16 x) {
    s32 sin_z;
    s32 cos_z;
    s32 sin_x;
    s32 cos_x;

    sin_z = Sine(z);
    cos_z = Cosine(z);
    sin_x = Sine(x);
    cos_x = Cosine(x);
    out->m[0][0] = cos_z;
    out->m[0][1] = sin_z * cos_x / ONE;
    out->m[0][2] = sin_z * sin_x / ONE;
    out->m[1][0] = -sin_z;
    out->m[1][1] = cos_z * cos_x / ONE;
    out->m[1][2] = cos_z * sin_x / ONE;
    out->m[2][0] = 0;
    out->m[2][1] = -sin_x;
    out->m[2][2] = cos_x;
}

/*
 * @routine 8006AA5C TurnZY
 * WHAT IT DOES: Makes a turn about z, then y.
 * HOW: The product of the two written out.
 * Entry: out, the angles about z and y. Exit: the turn is set.
 */
void TurnZY(Xform *out, u16 z, u16 y) {
    s32 sin_z;
    s32 cos_z;
    s32 sin_y;
    s32 cos_y;

    sin_z = Sine(z);
    cos_z = Cosine(z);
    sin_y = Sine(y);
    cos_y = Cosine(y);
    out->m[0][0] = cos_z * cos_y / ONE;
    out->m[0][1] = sin_z;
    out->m[0][2] = cos_z * -sin_y / ONE;
    out->m[1][0] = -sin_z * cos_y / ONE;
    out->m[1][1] = cos_z;
    out->m[1][2] = -sin_z * -sin_y / ONE;
    out->m[2][0] = sin_y;
    out->m[2][1] = 0;
    out->m[2][2] = cos_y;
}

/*
 * @routine 8006AB64 TurnXYZ
 * WHAT IT DOES: Makes a turn about x, then y, then z in one go.
 * HOW: The product of the three written out.
 * Entry: out, the three angles. Exit: the turn is set.
 */
void TurnXYZ(Xform *out, u16 x, u16 y, u16 z) {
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
    out->m[0][0] = cos_y * cos_z / ONE;
    out->m[0][1] = cos_y * sin_z / ONE;
    out->m[0][2] = -sin_y;
    out->m[1][0] = (sin_x * sin_y / ONE * cos_z + cos_x * -sin_z) / ONE;
    out->m[1][1] = (sin_x * sin_y / ONE * sin_z + cos_x * cos_z) / ONE;
    out->m[1][2] = sin_x * cos_y / ONE;
    out->m[2][0] = (cos_x * sin_y / ONE * cos_z + -sin_x * -sin_z) / ONE;
    out->m[2][1] = (cos_x * sin_y / ONE * sin_z + -sin_x * cos_z) / ONE;
    out->m[2][2] = cos_x * cos_y / ONE;
}

/*
 * @routine 8006AD9C TurnZXY
 * WHAT IT DOES: Makes a turn about z, then x, then y in one go: what a body with a heading, a slope and a roll needs.
 *   Nothing is known to reach it.
 * HOW: The product of the three written out.
 * Entry: out, the angles about z, x and y. Exit: the turn is set.
 */
void TurnZXY(Xform *out, u16 z, u16 x, u16 y) {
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
    out->m[0][0] = (cos_z * cos_y + sin_z * sin_x / ONE * sin_y) / ONE;
    out->m[0][1] = sin_z * cos_x / ONE;
    out->m[0][2] = (cos_z * -sin_y + sin_z * sin_x / ONE * cos_y) / ONE;
    out->m[1][0] = (-sin_z * cos_y + cos_z * sin_x / ONE * sin_y) / ONE;
    out->m[1][1] = cos_z * cos_x / ONE;
    out->m[1][2] = (-sin_z * -sin_y + cos_z * sin_x / ONE * cos_y) / ONE;
    out->m[2][0] = cos_x * sin_y / ONE;
    out->m[2][1] = -sin_x;
    out->m[2][2] = cos_x * cos_y / ONE;
}

/*
 * @routine 8006AFDC XformSetPlace
 * WHAT IT DOES: Sets the move of a transform. Nothing is known to reach it.
 * HOW: Stores the three; the turn is left alone.
 * Entry: out, the place. Exit: the move is set.
 */
void XformSetPlace(Xform *out, s32 x, s32 y, s32 z) {
    out->t.x = x;
    out->t.y = y;
    out->t.z = z;
}

/*
 * @routine 8006AFEC TurnScale
 * WHAT IT DOES: Makes what a transform turns wider, higher and deeper.
 * HOW: Multiplies the columns of the turn; 0x2000 leaves one as it is.
 * Entry: the transform, the three factors. Exit: its turn is changed.
 */
void TurnScale(Xform *out, s16 x, s16 y, s16 z) {
    s32 i;

    for (i = 0; i < 3; i++) {
        out->m[i][0] = out->m[i][0] * x / ONE;
        out->m[i][1] = out->m[i][1] * y / ONE;
        out->m[i][2] = out->m[i][2] * z / ONE;
    }
}

/*
 * @routine 8006B084 XformJoin
 * WHAT IT DOES: Joins two transforms: first a, then b.
 * HOW: The matrix product a times b; then the place of a is turned by b and moved by b.
 * Entry: a, b, and out, which must be neither. Exit: out is set.
 */
void XformJoin(Xform *a, Xform *b, Xform *out) {
    s32 i;
    s32 j;

    for (i = 0; i < 3; i++) {
        for (j = 0; j < 3; j++) {
            out->m[i][j] = (a->m[i][0] * b->m[0][j] + a->m[i][1] * b->m[1][j] + a->m[i][2] * b->m[2][j]) / ONE;
        }
    }
    out->t.x = ROW(a->t.x, b->m[0][0], a->t.y, b->m[1][0], a->t.z, b->m[2][0]) + b->t.x;
    out->t.y = ROW(a->t.x, b->m[0][1], a->t.y, b->m[1][1], a->t.z, b->m[2][1]) + b->t.y;
    out->t.z = ROW(a->t.x, b->m[0][2], a->t.y, b->m[1][2], a->t.z, b->m[2][2]) + b->t.z;
}

/*
 * @routine 8006B35C PointThroughXform
 * WHAT IT DOES: Takes a point through a transform.
 * HOW: The row times the matrix, then the move.
 * Entry: the point, the transform, and out, which must not be the point. Exit: out is set.
 */
void PointThroughXform(Vec3i *in, Xform *by, Vec3i *out) {
    out->x = ROW(in->x, by->m[0][0], in->y, by->m[1][0], in->z, by->m[2][0]) + by->t.x;
    out->y = ROW(in->x, by->m[0][1], in->y, by->m[1][1], in->z, by->m[2][1]) + by->t.y;
    out->z = ROW(in->x, by->m[0][2], in->y, by->m[1][2], in->z, by->m[2][2]) + by->t.z;
}

/*
 * @routine 8006B5A8 PointTurn
 * WHAT IT DOES: Turns a point.
 * HOW: The row times the matrix; the move is not added.
 * Entry: the point, the turn, and out, which must not be the point. Exit: out is set.
 */
void PointTurn(Vec3i *in, Xform *turn, Vec3i *out) {
    out->x = ROW(in->x, turn->m[0][0], in->y, turn->m[1][0], in->z, turn->m[2][0]);
    out->y = ROW(in->x, turn->m[0][1], in->y, turn->m[1][1], in->z, turn->m[2][1]);
    out->z = ROW(in->x, turn->m[0][2], in->y, turn->m[1][2], in->z, turn->m[2][2]);
}

/*
 * @routine 8006B7DC PointTurnBack
 * WHAT IT DOES: Turns a point back.
 * HOW: The matrix times the point, which undoes PointTurn.
 * Entry: the point, the turn, and out, which must not be the point. Exit: out is set.
 */
void PointTurnBack(Vec3i *in, Xform *turn, Vec3i *out) {
    out->x = ROW(in->x, turn->m[0][0], in->y, turn->m[0][1], in->z, turn->m[0][2]);
    out->y = ROW(in->x, turn->m[1][0], in->y, turn->m[1][1], in->z, turn->m[1][2]);
    out->z = ROW(in->x, turn->m[2][0], in->y, turn->m[2][1], in->z, turn->m[2][2]);
}

/*
 * @routine 8006BA10 PointSeenFrom
 * WHAT IT DOES: Tells where a point lies as a transform sees it.
 * HOW: Takes the move off and turns back, which undoes PointThroughXform.
 * Entry: the point, the transform, out. Exit: out is set.
 */
void PointSeenFrom(Vec3i *in, Xform *by, Vec3i *out) {
    Vec3i d;

    d.x = in->x - by->t.x;
    d.y = in->y - by->t.y;
    d.z = in->z - by->t.z;
    out->x = ROW(d.x, by->m[0][0], d.y, by->m[0][1], d.z, by->m[0][2]);
    out->y = ROW(d.x, by->m[1][0], d.y, by->m[1][1], d.z, by->m[1][2]);
    out->z = ROW(d.x, by->m[2][0], d.y, by->m[2][1], d.z, by->m[2][2]);
}

/*
 * @routine 8006BC6C PointTurnY
 * WHAT IT DOES: Turns a point about the y axis.
 * HOW: As a turn from TurnY would, without making one; the height stays.
 * Entry: the point, the angle, and out, which must not be the point. Exit: out is set.
 */
void PointTurnY(Vec3i *in, s16 angle, Vec3i *out) {
    s16 cosine;
    s16 sine;

    cosine = Cosine(angle);
    sine = Sine(angle);
    out->x = (in->x >> 16) * (cosine << 3) + (in->x & 0xFFFF) * cosine / ONE + (in->z >> 16) * (sine << 3) + (in->z & 0xFFFF) * sine / ONE;
    out->y = in->y;
    out->z = (in->x >> 16) * (-sine << 3) + (in->x & 0xFFFF) * -sine / ONE + (in->z >> 16) * (cosine << 3) + (in->z & 0xFFFF) * cosine / ONE;
}

/*
 * @routine 8006BDBC TurnJoin
 * WHAT IT DOES: Joins two turns: first a, then b.
 * HOW: The matrix product a times b.
 * Entry: a, b, and out, which must be neither. Exit: the turn of out is set.
 */
void TurnJoin(Xform *a, Xform *b, Xform *out) {
    s32 i;
    s32 j;

    for (i = 0; i < 3; i++) {
        for (j = 0; j < 3; j++) {
            out->m[i][j] = (a->m[i][0] * b->m[0][j] + a->m[i][1] * b->m[1][j] + a->m[i][2] * b->m[2][j]) / ONE;
        }
    }
}

/*
 * @routine 8006BE4C TurnJoinBack
 * WHAT IT DOES: Joins two turns: first a, then b backwards. Nothing is known to reach it.
 * HOW: The matrix product of a and b with rows and columns changed over.
 * Entry: a, b, and out, which must be neither. Exit: the turn of out is set.
 */
void TurnJoinBack(Xform *a, Xform *b, Xform *out) {
    s32 i;
    s32 j;

    for (i = 0; i < 3; i++) {
        for (j = 0; j < 3; j++) {
            out->m[i][j] = (a->m[i][0] * b->m[j][0] + a->m[i][1] * b->m[j][1] + a->m[i][2] * b->m[j][2]) / ONE;
        }
    }
}

/*
 * @routine 8006BEDC XformOrbit
 * WHAT IT DOES: Places a camera so that it looks at a point from a distance.
 * HOW: Joins three transforms: back by the distance, the pitch, and the heading with the point.
 * Entry: out, the point, the distance, the pitch, the heading. Exit: out is set.
 */
void XformOrbit(Xform *out, s32 x, s32 y, s32 z, s32 distance, s32 pitch, u16 heading) {
    Xform about_y;
    Xform about_x;
    Xform both;

    TurnY(&about_y, heading);
    about_y.t.x = x;
    about_y.t.y = y;
    about_y.t.z = z;
    TurnX(&about_x, pitch);
    about_x.t.x = about_x.t.y = about_x.t.z = 0;
    XformJoin(&about_x, &about_y, &both);
    unturned_place.t.x = 0;
    unturned_place.t.y = 0;
    unturned_place.t.z = distance;
    XformJoin(&unturned_place, &both, out);
}
