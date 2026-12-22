/* Where a computer's rider steers to, and what he does on the way. A course is a
 * chain of segments; a rider keeps to a lane of it, and a table made for the
 * course may tell him for each segment which way to take, in which lane, and
 * whether something is to be done there. */
#include "sbk2.h"

#define UNIT 0x2000
#define LOOK_AHEAD 0xA00000 /* he steers to a point this far along the lane */
#define DEED_ITEM 8         /* what is given back when he is to use what he holds */
#define ITEM_READY 0x8      /* in warnings */

enum { MODE_LESSON = 9, RIDERS_TO_CHOOSE = 6 };
/* which segment follows, in CourseWay.way */
enum { WAY_LEFT = -1, WAY_ON = 0, WAY_RIGHT = 1 };

/* a piece of a course: which ones follow, and its corners */
typedef struct Segment {
    /* 0x00 */ s16 next; /* below 0 at the course's end */
    /* 0x02 */ s16 pad02;
    /* 0x04 */ s16 next_right;
    /* 0x06 */ s16 next_left;
    /* 0x08 */ u8 pad08[0xC];
    /* 0x14 */ u16 end_low;    /* points across its end: on one side, */
    /* 0x16 */ u16 end_middle; /* in the middle, */
    /* 0x18 */ u16 end_high;   /* on the other side, */
    /* 0x1A */ u16 start_low;  /* and across its start */
    /* 0x1C */ u16 start_middle;
    /* 0x1E */ u16 start_high;
    /* 0x20 */ u8 pad20[4];
} Segment; /* 0x24 */

typedef struct Ground {
    /* 0x00 */ s32 pad00;
    /* 0x04 */ Vec3s *points;
    /* 0x08 */ s32 pad08;
    /* 0x0C */ Segment *segments;
    /* 0x10 */ s32 pad10;
} Ground; /* 0x14 */

/* what the table made for a course says of a segment; a lane is 32nds of the way from the middle to a side */
typedef struct CourseWay {
    s8 way;
    s8 start_lane;
    s8 end_lane;
    s8 deed;
} CourseWay;
#define WAYS(p) ((CourseWay *)(p)->own_ways)

/* the scene of the race, as far as it is used here */
typedef struct Race {
    /* 0x00 */ u8 pad00[0x30];
    /* 0x30 */ Ground ground;
    /* 0x44 */ u8 pad44[0x18];
    /* 0x5C */ u8 course;
    /* 0x5D */ u8 pad5D[0x1D];
    /* 0x7A */ u8 mode;
    /* 0x7B */ u8 pad7B[0xB];
    /* 0x86 */ u8 boss;
} Race;

typedef struct CourseEnds {
    /* 0x00 */ s32 lift_x;
    /* 0x04 */ s32 lift_z;
} CourseEnds;

extern u8 computer_item_odds[]; /* for each course, how many times in 256 an item is used at once */

CourseEnds *CourseFactsFind();
s32 LengthFlat();
s32 SquareRootLong(s64 square);
s32 DirectionBetween();
void PointTurnY(Vec3i *in, s16 angle, Vec3i *out);
u8 RandomNext(void);
void ComputerLaneEnd(Player *p, Ground *ground, s16 segment, Vec3i *out);
void ComputerLaneStart(Player *p, Ground *ground, s16 segment, Vec3i *out);

/* the point of a lane between the middle and a side of a segment */
#define POINT(corner) ground->points[ground->segments[segment].corner]
#define LANE_POINT(out, side, middle)                                                              \
    (out)->x = ((POINT(side).x - POINT(middle).x) * lane / 32 + POINT(middle).x) << 16;            \
    (out)->z = ((POINT(side).z - POINT(middle).z) * lane / 32 + POINT(middle).z) << 16

/*
 * @routine 820B9B90 ComputerAim
 * WHAT IT DOES: Finds the point a computer's rider steers to: LOOK_AHEAD along his lane from where he is.
 * HOW: His place is laid square on to the line of his lane in this segment. From there the ends of the segments are gone through until one
 *   lies far enough, and the point found is laid on the line of that segment. On the last segment he steers to the lift. The three
 *   questions which way to go follow one another, and each looks at the segment the one before has led to: a turn to the left on to a segment
 *   with a way of its own takes two steps at once.
 * Entry: the rider. Exit: nothing; the point in aim_x and aim_z.
 */
void ComputerAim(Player *p) {
    Vec3i ahead;
    Vec3i start;
    Vec3i end;
    Vec3i turned;
    Vec3i here;
    Race *race;
    Ground *ground;
    CourseEnds *ends;
    s32 segment;
    s32 angle;
    s32 reach;
    s32 distance;

    race = SceneMemory();
    segment = p->ground_cell;
    ground = &race->ground;
    if (race->ground.segments[segment].next < 0) {
        ends = CourseFactsFind(race->course);
        p->aim_x = ends->lift_x;
        p->aim_z = ends->lift_z;
        return;
    }
    ComputerLaneStart(p, ground, segment, &start);
    ComputerLaneEnd(p, ground, segment, &end);
    here.x = p->place_x - start.x;
    here.z = p->place_z - start.z;
    angle = DirectionBetween(end.x, end.z, start.x, start.z);
    PointTurnY(&here, -angle, &turned);
    turned.x = 0;
    PointTurnY(&turned, angle, &here);
    here.x += start.x;
    here.z += start.z;
    reach = LOOK_AHEAD;
    for (;;) {
        ComputerLaneEnd(p, ground, segment, &end);
        ahead.x = end.x - here.x;
        ahead.z = end.z - here.z;
        distance = LengthFlat(ahead.x, ahead.z);
        if (distance > reach) {
            ahead.x = (s64)ahead.x * reach / distance;
            ahead.z = (s64)ahead.z * reach / distance;
            break;
        }
        if (ground->segments[segment].next < 0) {
            break;
        }
        if (p->own_ways != 0) {
            if (WAYS(p)[segment].way == WAY_LEFT) {
                segment = ground->segments[segment].next_left;
            }
            if (WAYS(p)[segment].way == WAY_ON) {
                segment = ground->segments[segment].next;
            }
            if (WAYS(p)[segment].way == WAY_RIGHT) {
                segment = ground->segments[segment].next_right;
            }
        } else {
            segment = ground->segments[segment].next;
        }
    }
    ahead.x += here.x;
    ahead.z += here.z;
    ComputerLaneStart(p, ground, segment, &start);
    ahead.x -= start.x;
    ahead.z -= start.z;
    angle = DirectionBetween(end.x, end.z, start.x, start.z);
    PointTurnY(&ahead, -angle, &turned);
    turned.x = 0;
    PointTurnY(&turned, angle, &ahead);
    ahead.x += start.x;
    ahead.z += start.z;
    p->aim_x = ahead.x;
    p->aim_z = ahead.z;
}

/*
 * @routine 820B9EF0 ComputerLaneEnd
 * WHAT IT DOES: Gives the point where a rider's lane leaves a segment.
 * HOW: With the course's table the lane is the one it names; where the table turns off, the point is taken across the start of the segment
 *   turned to. Without the table each rider has a lane of his own by his number. A lane below 0 lies on the other side.
 * Entry: the rider, the ground, the segment, where to put the point. Exit: nothing; x and z there, y not touched.
 */
void ComputerLaneEnd(Player *p, Ground *ground, s16 segment, Vec3i *out) {
    s8 lane;

    lane = 0;
    if (p->own_ways != 0) {
        lane = WAYS(p)[segment].end_lane;
        switch (WAYS(p)[segment].way) {
        case WAY_LEFT:
            segment = ground->segments[segment].next_left;
            if (lane >= 0) {
                LANE_POINT(out, start_high, start_middle);
            } else {
                lane = -lane;
                LANE_POINT(out, start_low, start_middle);
            }
            break;
        case WAY_ON:
            if (lane >= 0) {
                LANE_POINT(out, end_high, end_middle);
            } else {
                lane = -lane;
                LANE_POINT(out, end_low, end_middle);
            }
            break;
        case WAY_RIGHT:
            segment = ground->segments[segment].next_right;
            if (lane >= 0) {
                LANE_POINT(out, start_high, start_middle);
            } else {
                lane = -lane;
                LANE_POINT(out, start_low, start_middle);
            }
            break;
        }
    } else {
        if (p->rider_number == 1) {
            lane = 3;
        }
        if (p->rider_number == 2) {
            lane = -10;
        }
        if (p->rider_number == 3) {
            lane = 10;
        }
        if (lane >= 0) {
            LANE_POINT(out, end_high, end_middle);
        } else {
            lane = -lane;
            LANE_POINT(out, end_low, end_middle);
        }
    }
}

/*
 * @routine 820BA4B8 ComputerLaneStart
 * WHAT IT DOES: Gives the point where a rider's lane enters a segment.
 * HOW: The lane is the one the course's table names, or without the table the rider's own.
 * Entry: the rider, the ground, the segment, where to put the point. Exit: nothing; x and z there, y not touched.
 */
void ComputerLaneStart(Player *p, Ground *ground, s16 segment, Vec3i *out) {
    s8 lane;

    lane = 0;
    if (p->own_ways != 0) {
        lane = WAYS(p)[segment].start_lane;
    } else {
        if (p->rider_number == 1) {
            lane = 3;
        }
        if (p->rider_number == 2) {
            lane = -10;
        }
        if (p->rider_number == 3) {
            lane = 10;
        }
    }
    if (lane >= 0) {
        LANE_POINT(out, start_high, start_middle);
    } else {
        lane = -lane;
        LANE_POINT(out, start_low, start_middle);
    }
}

/*
 * @routine 820BA694 ComputerChooseDeed
 * WHAT IT DOES: Tells what a computer's rider is to do now: the deed the course's table has for this place, the use of what he holds, or nothing.
 * HOW: A deed counts once he is within six times top_speed of the segment's end, measured square to the line across it. Else, when he holds
 *   something ready, chance decides in each frame whether it is used: by the course, or 3 times in 4 in a race with a boss. One who cannot
 *   be chosen in the menu always uses it. In the lesson nothing is used.
 * Entry: the rider. Exit: the deed, 0 for none; item_decided is 1 once the item's use is settled.
 */
s32 ComputerChooseDeed(Player *p) {
    Vec3i across;
    Race *race;
    s32 distance;
    s16 x;
    s16 z;

    race = SceneMemory();
    if (p->own_ways != 0 && WAYS(p)[p->ground_cell].deed != 0) {
        across.x = race->ground.points[race->ground.segments[p->ground_cell].end_low].x - race->ground.points[race->ground.segments[p->ground_cell].end_high].x;
        across.z = race->ground.points[race->ground.segments[p->ground_cell].end_low].z - race->ground.points[race->ground.segments[p->ground_cell].end_high].z;
        distance = SquareRootLong(across.x * across.x + across.z * across.z);
        x = across.x * UNIT / distance;
        z = across.z * UNIT / distance;
        across.x = p->place_x - (race->ground.points[race->ground.segments[p->ground_cell].end_low].x << 16);
        across.z = p->place_z - (race->ground.points[race->ground.segments[p->ground_cell].end_low].z << 16);
        distance = ((s64)-z * across.x + (s64)x * across.z) / UNIT;
        distance = -distance;
        if (distance < p->top_speed * 6) {
            return WAYS(p)[p->ground_cell].deed;
        }
    }
    if (!(p->warnings & ITEM_READY)) {
        p->item_decided = 0;
    }
    if (race->boss != 0) {
        if (p->item_decided == 0 && (p->warnings & ITEM_READY) && RandomNext() < 0xC0) {
            p->item_decided = 1;
            return DEED_ITEM;
        }
    } else if (race->mode != MODE_LESSON) {
        if (p->item_decided == 0 && (p->warnings & ITEM_READY)) {
            if (RandomNext() < computer_item_odds[race->course] || p->body_kind >= RIDERS_TO_CHOOSE) {
                p->item_decided = 1;
                return DEED_ITEM;
            }
        }
    }
    return 0;
}
