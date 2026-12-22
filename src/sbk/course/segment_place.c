/* The course's segments: how far along one a point lies, and the point on the
 * racing line a rider should make for next. */
#include "sbk.h"

/* One piece of the course, between two gates across it. */
typedef struct Segment {
    s16 pad00;
    s16 next;       /* 0x02 */
    s16 pad04[6];
    s16 corner;     /* 0x10: its first corner, an index into the corners */
    s16 angle;      /* 0x12: the way it runs */
    s16 pad14[4];
} Segment; /* 0x1C */

/* What is fixed for each course. */
typedef struct CourseInfo {
    s16 end_segment;    /* 0x00: the segment by the lift, where riders are led by hand */
    s16 pad02;
    s16 pad04;
    s16 pad06;
    s32 pad08;
    s32 pad0C;
    s32 pad10;
    s16 pad14;
    s16 pad16;
    s32 end_x;          /* 0x18 */
    s32 end_z;          /* 0x1C */
    s32 pad20[6];
    s16 slow_first;     /* 0x38: from here to slow_last riders look less far ahead */
    s16 slow_last;      /* 0x3A */
    s32 pad3C;
    s32 end_x2;         /* 0x40 */
    s32 end_z2;         /* 0x44 */
} CourseInfo; /* 0x48 */

#define LOOK_AHEAD 0xC00000

extern CourseInfo course_info[];
extern s16 course;          /* the course being raced */
extern Vec3s *ground_points;       /* the course's corners */
extern Segment *ground_cells;     /* the course's segments */
extern s32 segment_sine;          /* the sine and cosine of the segment looked at */
extern s32 segment_cosine;

s32 ComputerLaneFollow(s32 a, s32 at, s32 b);
s32 ComputerLaneOffset(s32 a, s32 at);
s32 GroundCellFind(s32 at, s32 x, s32 z);
s32 Sine(s16 angle);
s32 Cosine(s16 angle);

/*
 * @routine 800813F8 SegmentAlongGet
 * WHAT IT DOES: Says how far along a segment a point lies.
 * HOW: Turns the way from the segment's first corner to the point by the
 *   segment's angle and keeps the part along it. Corners are kept 17 bits down.
 * Entry: at, the segment; x, z, the point. Exit: the distance; the angle's sine
 *   and cosine stay in segment_sine and segment_cosine.
 */
s32 SegmentAlongGet(s32 at, s32 x, s32 z) {
    s32 along;
    s32 dx;
    s32 dz;
    s32 across;

    dx = x - (ground_points[ground_cells[at].corner].x << 17);
    dz = z - (ground_points[ground_cells[at].corner].z << 17);
    segment_sine = Sine(ground_cells[at].angle);
    segment_cosine = Cosine(ground_cells[at].angle);
    along = ((s64)-segment_sine * dx + (s64)segment_cosine * dz) / 0x1000;
    return along;
}

/*
 * @routine 80081508 SegmentCornerGet
 * WHAT IT DOES: Gives a segment's first corner and the way it faces.
 * HOW: The corner is scaled up by 17 bits, the angle's sign is turned.
 * Entry: at, the segment; x, y, z, angle, where to put them. Exit: nothing.
 */
void SegmentCornerGet(s32 at, s32 *x, s32 *y, s32 *z, s16 *angle) {
    *x = ground_points[ground_cells[at].corner].x << 17;
    *y = ground_points[ground_cells[at].corner].y << 17;
    *z = ground_points[ground_cells[at].corner].z << 17;
    *angle = -ground_cells[at].angle;
}

/*
 * @routine 800815D4 SegmentAimFind
 * WHAT IT DOES: Finds the point ahead a computer rider steers for.
 * HOW: Steps LOOK_AHEAD further along the segment (forward in the stretch that
 *   the course's record names and in two segments of course 3, else the other
 *   way), finds the segment that point is in, and there moves it sideways to
 *   the line ComputerLaneFollow gives. In the end segment it is a fixed point.
 * Entry: at, x, z, the rider's segment and place; out_x, out_z, where to put
 *   the point; line, side, handed to ComputerLaneFollow. Exit: nothing.
 */
void SegmentAimFind(s32 at, s32 x, s32 z, s32 *out_x, s32 *out_z, s32 line, s32 side) {
    s32 unused;
    s32 dx;
    s32 dz;
    s32 along;
    s32 across;
    s16 now;

    if (at != course_info[course].end_segment) {
        segment_sine = Sine(ground_cells[at].angle);
        segment_cosine = Cosine(ground_cells[at].angle);
        dx = x - (ground_points[ground_cells[at].corner].x << 17);
        dz = z - (ground_points[ground_cells[at].corner].z << 17);
        /* from here dz is the way along the segment */
        dz = ((s64)-segment_sine * dx + (s64)segment_cosine * dz) / 0x1000;
        if (at >= course_info[course].slow_first && at <= course_info[course].slow_last) {
            dz += LOOK_AHEAD;
            *out_x = (s64)-segment_sine * dz / 0x1000;
            *out_z = (s64)segment_cosine * dz / 0x1000;
        } else if (course == 3 && (at == 0x11D || at == 0x11E)) {
            dz += LOOK_AHEAD;
            *out_x = (s64)-segment_sine * dz / 0x1000;
            *out_z = (s64)segment_cosine * dz / 0x1000;
        } else {
            dz -= LOOK_AHEAD;
            *out_x = (s64)-segment_sine * dz / 0x1000;
            *out_z = (s64)segment_cosine * dz / 0x1000;
        }
        *out_x += ground_points[ground_cells[at].corner].x << 17;
        *out_z += ground_points[ground_cells[at].corner].z << 17;
        now = GroundCellFind(at, *out_x, *out_z);
        segment_sine = Sine(ground_cells[now].angle);
        segment_cosine = Cosine(ground_cells[now].angle);
        dx = *out_x - (ground_points[ground_cells[now].corner].x << 17);
        dz = *out_z - (ground_points[ground_cells[now].corner].z << 17);
        across = ComputerLaneFollow(line, now, side);
        along = ((s64)-segment_sine * dx + (s64)segment_cosine * dz) / 0x1000;
        *out_x = ((s64)segment_cosine * across + (s64)-segment_sine * along) / 0x1000;
        *out_z = ((s64)segment_sine * across + (s64)segment_cosine * along) / 0x1000;
        *out_x += ground_points[ground_cells[now].corner].x << 17;
        *out_z += ground_points[ground_cells[now].corner].z << 17;
    } else {
        *out_x = course_info[course].end_x;
        *out_z = course_info[course].end_z;
    }
}

/*
 * @routine 80081C44 SegmentEntryFind
 * WHAT IT DOES: Finds the place on a racing line where it enters a segment.
 *   Nothing is known to reach it.
 * HOW: Steps sideways from the segment's first corner as far as ComputerLaneOffset
 *   says; in the end segment it is a fixed point.
 * Entry: at, the segment; x, z, where to put the place; line, handed to
 *   ComputerLaneOffset. Exit: nothing.
 */
void SegmentEntryFind(s32 at, s32 *x, s32 *z, s32 line) {
    s32 unused;
    s32 dx;
    s32 dz;
    s32 along;
    s32 across;

    if (at != course_info[course].end_segment) {
        segment_sine = Sine(ground_cells[at].angle);
        segment_cosine = Cosine(ground_cells[at].angle);
        across = ComputerLaneOffset(line, at);
        *x = (s64)segment_cosine * across / 0x1000;
        *z = (s64)segment_sine * across / 0x1000;
        *x += ground_points[ground_cells[at].corner].x << 17;
        *z += ground_points[ground_cells[at].corner].z << 17;
    } else {
        *x = course_info[course].end_x2;
        *z = course_info[course].end_z2;
    }
}

/*
 * @routine 80081E1C SegmentNextGet
 * WHAT IT DOES: Gives the segment after a segment. Nothing is known to reach it.
 * HOW: Reads it from the segment's record.
 * Entry: at, the segment. Exit: the next one.
 */
s32 SegmentNextGet(s32 at) {
    return ground_cells[at].next;
}
