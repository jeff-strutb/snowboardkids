/* A rider's body: from the turns of his joints to a matrix and a place for
 * every part of him. */
#include "sbk.h"

/* A turn and a place, the place as an array. */
typedef struct Part {
    s16 m[3][3];
    s32 at[3];
} Part; /* 0x20 */

/* The rider's part_places that way: the loop over the axes needs it. */
#define PARTS(p) ((Part *)(p)->part_places)

s32 Sine(s16 angle);
s32 Cosine(s16 angle);
void TurnY(Xform *out, s16 angle);
void TurnJoin(Xform *a, Xform *b, Xform *out);
void TurnZXY(Xform *out, s16 x, s16 y, s16 z);
void TurnZYX(Xform *out, s16 x, s16 y, s16 z);

/*
 * @routine 80086170 RiderBodyBuild
 * WHAT IT DOES: Builds a rider's body for this frame: a turn and a place for
 *   each of his joints.
 * HOW: Turns each joint's three angles into a matrix (squashed flat by squash
 *   eighths under flag 0x200000), puts the body's lean and the slope on it, then
 *   hangs the places on one another from the hips out. Flag 0x400 is the rider
 *   on the other foot: every joint takes the turn of its twin, left for right.
 *   Last all turns are cut to a quarter, the size the models are drawn at. The
 *   place is worked out after the two joints that hang free, 0 and 1.
 * Entry: the rider. Exit: nothing.
 */
void RiderBodyBuild(Player *p) {
    s32 i;
    s32 j;
    s32 k;
    s32 parent;
    Xform turns[14];
    Xform turned;
    Xform turn;
    Xform body;
    Xform tilt;
    s32 sin_x;
    s32 cos_x;
    s32 sin_y;
    s32 cos_y;
    s32 sin_z;
    s32 cos_z;

    p->drawn_pitch = p->pitch;
    p->drawn_heading = p->heading;
    p->drawn_roll = p->board_roll;
    if (p->flags & 0x400) {
        for (i = 0; i < p->part_count; i++) {
            sin_x = Sine(p->joints[p->joints[i].mirror].rx);
            cos_x = Cosine(p->joints[p->joints[i].mirror].rx);
            sin_y = Sine(-p->joints[p->joints[i].mirror].ry);
            cos_y = Cosine(-p->joints[p->joints[i].mirror].ry);
            sin_z = Sine(-p->joints[p->joints[i].mirror].rz);
            cos_z = Cosine(-p->joints[p->joints[i].mirror].rz);
            turns[i].m[0][0] = cos_y * cos_z / 0x1000;
            turns[i].m[0][1] = cos_y * sin_z / 0x1000;
            turns[i].m[0][2] = -sin_y;
            turns[i].m[1][0] = sin_x * sin_y / 0x1000 * cos_z / 0x1000 + cos_x * -sin_z / 0x1000;
            turns[i].m[1][1] = sin_x * sin_y / 0x1000 * sin_z / 0x1000 + cos_x * cos_z / 0x1000;
            turns[i].m[1][2] = sin_x * cos_y / 0x1000;
            turns[i].m[2][0] = cos_x * sin_y / 0x1000 * cos_z / 0x1000 + sin_x * sin_z / 0x1000;
            turns[i].m[2][1] = cos_x * sin_y / 0x1000 * sin_z / 0x1000 + -sin_x * cos_z / 0x1000;
            turns[i].m[2][2] = cos_x * cos_y / 0x1000;
            if (p->flags & 0x200000) {
                turns[i].m[0][1] = turns[i].m[0][1] * p->squash / 8;
                turns[i].m[1][1] = turns[i].m[1][1] * p->squash / 8;
                turns[i].m[2][1] = turns[i].m[2][1] * p->squash / 8;
            }
        }
        TurnZYX(&tilt, p->trick_pitch, -p->trick_yaw, -p->trick_roll);
        TurnZXY(&turn, p->drawn_pitch, p->drawn_heading, p->drawn_roll);
        tilt.x = (s64)turn.m[1][0] * p->body_height / 0x1000;
        tilt.y = (s64)turn.m[1][1] * p->body_height / 0x1000;
        tilt.z = (s64)turn.m[1][2] * p->body_height / 0x1000;
        TurnJoin(&tilt, &turn, &body);
        for (j = 0; j < p->part_count; j++) {
            for (i = 0; i < 3; i++) {
                for (k = 0; k < 3; k++) {
                    p->part_places[j].m[i][k] = (turns[j].m[i][0] * body.m[0][k] + turns[j].m[i][1] * body.m[1][k] + turns[j].m[i][2] * body.m[2][k]) / 0x1000;
                }
            }
        }
        p->part_places[0].x = (-(s64)body.m[0][0] * p->joints[0].x + (s64)body.m[1][0] * (p->joints[0].y - p->body_height) + (s64)body.m[2][0] * p->joints[0].z) / 0x1000;
        p->part_places[0].y = (-(s64)body.m[0][1] * p->joints[0].x + (s64)body.m[1][1] * (p->joints[0].y - p->body_height) + (s64)body.m[2][1] * p->joints[0].z) / 0x1000;
        p->part_places[0].z = (-(s64)body.m[0][2] * p->joints[0].x + (s64)body.m[1][2] * (p->joints[0].y - p->body_height) + (s64)body.m[2][2] * p->joints[0].z) / 0x1000;
        p->part_places[1].x = (-(s64)p->part_places[0].m[0][0] * p->joints[1].x + (s64)p->part_places[0].m[1][0] * p->joints[1].y + (s64)p->part_places[0].m[2][0] * p->joints[1].z) / 0x1000;
        p->part_places[1].y = (-(s64)p->part_places[0].m[0][1] * p->joints[1].x + (s64)p->part_places[0].m[1][1] * p->joints[1].y + (s64)p->part_places[0].m[2][1] * p->joints[1].z) / 0x1000;
        p->part_places[1].z = (-(s64)p->part_places[0].m[0][2] * p->joints[1].x + (s64)p->part_places[0].m[1][2] * p->joints[1].y + (s64)p->part_places[0].m[2][2] * p->joints[1].z) / 0x1000;
    } else {
        for (i = 0; i < p->part_count; i++) {
            sin_x = Sine(p->joints[i].rx);
            cos_x = Cosine(p->joints[i].rx);
            sin_y = Sine(p->joints[i].ry);
            cos_y = Cosine(p->joints[i].ry);
            sin_z = Sine(p->joints[i].rz);
            cos_z = Cosine(p->joints[i].rz);
            turns[i].m[0][0] = cos_y * cos_z / 0x1000;
            turns[i].m[0][1] = cos_y * sin_z / 0x1000;
            turns[i].m[0][2] = -sin_y;
            turns[i].m[1][0] = sin_x * sin_y / 0x1000 * cos_z / 0x1000 + cos_x * -sin_z / 0x1000;
            turns[i].m[1][1] = sin_x * sin_y / 0x1000 * sin_z / 0x1000 + cos_x * cos_z / 0x1000;
            turns[i].m[1][2] = sin_x * cos_y / 0x1000;
            turns[i].m[2][0] = cos_x * sin_y / 0x1000 * cos_z / 0x1000 + sin_x * sin_z / 0x1000;
            turns[i].m[2][1] = cos_x * sin_y / 0x1000 * sin_z / 0x1000 + -sin_x * cos_z / 0x1000;
            turns[i].m[2][2] = cos_x * cos_y / 0x1000;
            if (p->flags & 0x200000) {
                turns[i].m[0][1] = turns[i].m[0][1] * p->squash / 8;
                turns[i].m[1][1] = turns[i].m[1][1] * p->squash / 8;
                turns[i].m[2][1] = turns[i].m[2][1] * p->squash / 8;
            }
        }
        TurnZYX(&tilt, p->trick_pitch, p->trick_yaw, p->trick_roll);
        TurnZXY(&turn, p->drawn_pitch, p->drawn_heading, p->drawn_roll);
        tilt.x = (s64)turn.m[1][0] * p->body_height / 0x1000;
        tilt.y = (s64)turn.m[1][1] * p->body_height / 0x1000;
        tilt.z = (s64)turn.m[1][2] * p->body_height / 0x1000;
        TurnY(&body, 0x800);
        TurnJoin(&body, &turn, &turned);
        TurnJoin(&tilt, &turned, &body);
        for (j = 0; j < p->part_count; j++) {
            for (i = 0; i < 3; i++) {
                for (k = 0; k < 3; k++) {
                    p->part_places[j].m[i][k] = (turns[j].m[i][0] * body.m[0][k] + turns[j].m[i][1] * body.m[1][k] + turns[j].m[i][2] * body.m[2][k]) / 0x1000;
                }
            }
        }
        p->part_places[0].x = ((s64)body.m[0][0] * p->joints[0].x + (s64)body.m[1][0] * (p->joints[0].y - p->body_height) + (s64)body.m[2][0] * p->joints[0].z) / 0x1000;
        p->part_places[0].y = ((s64)body.m[0][1] * p->joints[0].x + (s64)body.m[1][1] * (p->joints[0].y - p->body_height) + (s64)body.m[2][1] * p->joints[0].z) / 0x1000;
        p->part_places[0].z = ((s64)body.m[0][2] * p->joints[0].x + (s64)body.m[1][2] * (p->joints[0].y - p->body_height) + (s64)body.m[2][2] * p->joints[0].z) / 0x1000;
        p->part_places[1].x = ((s64)p->part_places[0].m[0][0] * p->joints[1].x + (s64)p->part_places[0].m[1][0] * p->joints[1].y + (s64)p->part_places[0].m[2][0] * p->joints[1].z) / 0x1000;
        p->part_places[1].y = ((s64)p->part_places[0].m[0][1] * p->joints[1].x + (s64)p->part_places[0].m[1][1] * p->joints[1].y + (s64)p->part_places[0].m[2][1] * p->joints[1].z) / 0x1000;
        p->part_places[1].z = ((s64)p->part_places[0].m[0][2] * p->joints[1].x + (s64)p->part_places[0].m[1][2] * p->joints[1].y + (s64)p->part_places[0].m[2][2] * p->joints[1].z) / 0x1000;
    }
    p->part_places[0].x += p->pos.x + tilt.x;
    p->part_places[0].y += p->pos.y - p->height_over_board + p->corner_lift + tilt.y + 0xA000;
    p->part_places[0].z += p->pos.z + tilt.z;
    p->part_places[1].x += p->part_places[0].x;
    p->part_places[1].y += p->part_places[0].y;
    p->part_places[1].z += p->part_places[0].z;
    for (j = 2; j < p->part_count; j++) {
        parent = p->joints[j].parent;
        for (i = 0; i < 3; i++) {
            PARTS(p)[j].at[i] = ((s64)PARTS(p)[parent].m[0][i] * p->joints[j].x + (s64)PARTS(p)[parent].m[1][i] * p->joints[j].y + (s64)PARTS(p)[parent].m[2][i] * p->joints[j].z) / 0x1000;
            PARTS(p)[j].at[i] += PARTS(p)[parent].at[i];
        }
    }
    for (i = 0; i < p->part_count; i++) {
        p->part_places[i].m[0][0] = p->part_places[i].m[0][0] / 4;
        p->part_places[i].m[0][1] = p->part_places[i].m[0][1] / 4;
        p->part_places[i].m[0][2] = p->part_places[i].m[0][2] / 4;
        p->part_places[i].m[1][0] = p->part_places[i].m[1][0] / 4;
        p->part_places[i].m[1][1] = p->part_places[i].m[1][1] / 4;
        p->part_places[i].m[1][2] = p->part_places[i].m[1][2] / 4;
        p->part_places[i].m[2][0] = p->part_places[i].m[2][0] / 4;
        p->part_places[i].m[2][1] = p->part_places[i].m[2][1] / 4;
        p->part_places[i].m[2][2] = p->part_places[i].m[2][2] / 4;
    }
}
