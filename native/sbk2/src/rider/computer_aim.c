/* Where a computer's rider steers to, and what he does on the way. A course is a
 * chain of segments; a rider keeps to a lane of it, and a table made for the
 * course may tell him for each segment which way to take, in which lane, and
 * whether something is to be done there. The aim may be asked for in any tick, the
 * deed once a step. */
#include "sbk2.h"

#define UNIT 0x2000
#define LOOK_AHEAD 0xA00000 /* he steers to a point this far along the lane */
#define DEED_ITEM 8         /* what is given back when he is to use what he holds */
#define ITEM_READY 0x8      /* in warnings */

enum { RIDERS_TO_CHOOSE = 6 };
/* which cell follows, in CourseWay.way */
enum { WAY_LEFT = -1, WAY_ON = 0, WAY_RIGHT = 1 };
/* and the side of the cell it lies behind (GroundCell.next) */
enum { SIDE_ON = 0, SIDE_RIGHT = 2, SIDE_LEFT = 3 };

extern u8 computer_item_odds[]; /* for each course, how many times in 256 an item is used at once */

/* The point of a lane across an end of a cell: from the middle to the one side or the other,
 * lane in 32nds of the way, below 0 to the low side. */
static void LanePoint(const Ground *ground, s32 high, s32 low, s32 middle, s8 lane, Vec3i *out) {
    const Vec3s *from;
    const Vec3s *to;

    from = &ground->points[middle];
    if (lane >= 0) {
        to = &ground->points[high];
    } else {
        lane = -lane;
        to = &ground->points[low];
    }
    out->x = ((to->x - from->x) * lane / 32 + from->x) << 16;
    out->z = ((to->z - from->z) * lane / 32 + from->z) << 16;
}

/* the same where the cell is left, the side nearer the goal, and where it is entered */
static void LaneEnd(const Ground *ground, const GroundCell *cell, s8 lane, Vec3i *out) {
    LanePoint(ground, cell->b, cell->a, cell->middle_0, lane, out);
}
static void LaneStart(const Ground *ground, const GroundCell *cell, s8 lane, Vec3i *out) {
    LanePoint(ground, cell->d, cell->c, cell->middle_1, lane, out);
}

/* The lane of a rider for whom the course has no table. */
static s8 LaneByNumber(const Player *p) {
    switch (p->rider_number) {
    case 1:
        return 3;
    case 2:
        return -10;
    case 3:
        return 10;
    }
    return 0;
}

/*
 * @routine 820B9B90 ComputerAim
 * WHAT IT DOES: Finds the point a computer's rider steers to: LOOK_AHEAD along his lane from where he is.
 * HOW: His place is laid square on to the line of his lane in this segment. From there the ends of the segments are gone through until one
 *   lies far enough, and the point found is laid on the line of that segment. On the last segment he steers to the lift. The three
 *   questions which way to go follow one another, and each looks at the segment the one before has led to: a turn to the left on to a segment
 *   with a way of its own takes two steps at once.
 * Entry: the rider. Exit: nothing; the point in aim.x and aim.z.
 */
void ComputerAim(Player *p) {
    Vec3i ahead;
    Vec3i start;
    Vec3i end;
    Vec3i turned;
    Vec3i here;
    Race *race;
    const Ground *ground;
    const CourseFacts *ends;
    s32 segment;
    s32 angle;
    s32 reach;
    s32 distance;

    race = SceneMemory();
    segment = p->ground_cell;
    ground = &race->ground;
    if (ground->cells[segment].next[SIDE_ON] < 0) {
        ends = CourseFactsFind(race->course);
        p->aim.x = ends->end_x;
        p->aim.z = ends->end_z;
        return;
    }
    ComputerLaneStart(p, ground, segment, &start);
    ComputerLaneEnd(p, ground, segment, &end);
    here.x = p->place.x - start.x;
    here.z = p->place.z - start.z;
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
        if (ground->cells[segment].next[SIDE_ON] < 0) {
            break;
        }
        if (p->ways != NULL) {
            if (p->ways[segment].way == WAY_LEFT) {
                segment = ground->cells[segment].next[SIDE_LEFT];
            }
            if (p->ways[segment].way == WAY_ON) {
                segment = ground->cells[segment].next[SIDE_ON];
            }
            if (p->ways[segment].way == WAY_RIGHT) {
                segment = ground->cells[segment].next[SIDE_RIGHT];
            }
        } else {
            segment = ground->cells[segment].next[SIDE_ON];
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
    p->aim.x = ahead.x;
    p->aim.z = ahead.z;
}

/*
 * @routine 820B9EF0 ComputerLaneEnd
 * WHAT IT DOES: Gives the point where a rider's lane leaves a segment.
 * HOW: With the course's table the lane is the one it names; where the table turns off, the point is taken across the start of the segment
 *   turned to. Without the table each rider has a lane of his own by his number. A lane below 0 lies on the other side.
 * Entry: the rider, the ground, the segment, where to put the point. Exit: nothing; x and z there, y not touched.
 */
void ComputerLaneEnd(Player *p, const Ground *ground, s16 segment, Vec3i *out) {
    const GroundCell *cell;
    s8 lane;

    cell = &ground->cells[segment];
    if (p->ways != NULL) {
        lane = p->ways[segment].end_lane;
        switch (p->ways[segment].way) {
        case WAY_LEFT:
            LaneStart(ground, &ground->cells[cell->next[SIDE_LEFT]], lane, out);
            break;
        case WAY_ON:
            LaneEnd(ground, cell, lane, out);
            break;
        case WAY_RIGHT:
            LaneStart(ground, &ground->cells[cell->next[SIDE_RIGHT]], lane, out);
            break;
        }
    } else {
        LaneEnd(ground, cell, LaneByNumber(p), out);
    }
}

/*
 * @routine 820BA4B8 ComputerLaneStart
 * WHAT IT DOES: Gives the point where a rider's lane enters a segment.
 * HOW: The lane is the one the course's table names, or without the table the rider's own.
 * Entry: the rider, the ground, the segment, where to put the point. Exit: nothing; x and z there, y not touched.
 */
void ComputerLaneStart(Player *p, const Ground *ground, s16 segment, Vec3i *out) {
    s8 lane;

    if (p->ways != NULL) {
        lane = p->ways[segment].start_lane;
    } else {
        lane = LaneByNumber(p);
    }
    LaneStart(ground, &ground->cells[segment], lane, out);
}

/*
 * @routine 820BA694 ComputerChooseDeed
 * WHAT IT DOES: Tells what a computer's rider is to do now: the deed the course's table has for this place, the use of what he holds, or nothing.
 * HOW: A deed counts once he is within six times top_speed of the segment's end, measured square to the line across it. Else, when he holds
 *   something ready, chance decides in each step whether it is used: by the course, or 3 times in 4 when the story is played again. One who cannot
 *   be chosen in the menu always uses it. In the lesson nothing is used.
 * Entry: the rider. Exit: the deed, 0 for none; item_decided is 1 once the item's use is settled.
 */
s32 ComputerChooseDeed(Player *p) {
    Vec3i across;
    Race *race;
    const Vec3s *low;
    const Vec3s *high;
    s32 distance;
    s16 x;
    s16 z;

    race = SceneMemory();
    if (p->ways != NULL && p->ways[p->ground_cell].deed != 0) {
        low = &race->ground.points[race->ground.cells[p->ground_cell].a];
        high = &race->ground.points[race->ground.cells[p->ground_cell].b];
        across.x = low->x - high->x;
        across.z = low->z - high->z;
        distance = SquareRootLong(across.x * across.x + across.z * across.z);
        x = across.x * UNIT / distance;
        z = across.z * UNIT / distance;
        across.x = p->place.x - (low->x << 16);
        across.z = p->place.z - (low->z << 16);
        distance = ((s64)-z * across.x + (s64)x * across.z) / UNIT;
        distance = -distance;
        if (distance < p->top_speed * 6) {
            return p->ways[p->ground_cell].deed;
        }
    }
    if (!(p->warnings & ITEM_READY)) {
        p->item_decided = 0;
    }
    if (race->again != 0) {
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
