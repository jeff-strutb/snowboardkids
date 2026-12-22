/* What the three bosses share: their start, their ride over the snow, how they lie
 * on the ground, their shadow and their light; and the way along the course. */
#include "ride.h"

#define BOSS_FEET 3
#define ONE 0x2000
#define TOP_SPEED_MOST 0x180000
#define SPEED_STEP_DOWN 0x80    /* a top speed goes down by this in a step at most */
#define TURN_MOST 0x38          /* and he turns by this */
#define WALL_RADIUS 0x187000
#define VIEWS 4
#define WHOLE_TURN 0x2000

extern Xform identity_matrix;            /* no turn, no move */
extern RiderShade rider_shades[];         /* the tints of the light on the ground */
extern Vec3i first_boss_feet[BOSS_FEET]; /* the three points each boss stands on */
extern Vec3i second_boss_feet[BOSS_FEET];
extern Vec3i third_boss_feet[BOSS_FEET];

/*
 * @routine 8005C868 BossLayOnGround
 * WHAT IT DOES: Lays a boss on the ground.
 * HOW: Puts him on it when he is below, lifts his three points out of it, and takes the normal of the plane through them. Seen from the way he goes, that gives how he tips forward and how he leans.
 * Entry: the boss. Exit: nothing; his place, his angles and AIRBORNE.
 */
void BossLayOnGround(Player *p) {
    Vec3i normal;
    Vec3i seen;
    Vec3i points[BOSS_FEET];
    Xform body;
    Xform turn;
    Race *race;
    const Vec3i *feet;
    s32 floor;
    s32 height;
    s32 length;
    s32 i;

    p->rider_flags |= AIRBORNE;
    race = SceneMemory();
    floor = GroundHeightGet(&race->ground, p->ground_cell, &p->place);
    if (p->place.y <= floor) {
        p->place.y = floor;
        p->rider_flags &= ~AIRBORNE;
    }
    p->heading.t = p->place;
    TurnY(&p->heading, p->turn);
    XformJoin(&p->slope, &p->heading, &turn);
    XformJoin(&p->lean, &turn, &body);
    switch (p->boss) {
    case KIND_BOSS_7:
        feet = first_boss_feet;
        break;
    case KIND_BOSS_3:
        feet = second_boss_feet;
        break;
    case KIND_BOSS_11:
    default:
        feet = third_boss_feet;
        break;
    }
    for (i = 0; i < BOSS_FEET; i++) {
        PointThroughXform(&feet[i], &body, &points[i]);
    }
    for (i = 0; i < BOSS_FEET; i++) {
        height = GroundHeightGet(&race->ground, GroundFindCell(p, &race->ground, p->ground_cell, &points[i]), &points[i]);
        if (points[i].y < height) {
            points[i].y = height;
        }
    }
    points[1].x -= points[0].x;
    points[1].y -= points[0].y;
    points[1].z -= points[0].z;
    length = SquareRootLong((s64)points[1].x * points[1].x + (s64)points[1].y * points[1].y + (s64)points[1].z * points[1].z);
    points[1].x = (s64)points[1].x * ONE / length;
    points[1].y = (s64)points[1].y * ONE / length;
    points[1].z = (s64)points[1].z * ONE / length;
    points[2].x -= points[0].x;
    points[2].y -= points[0].y;
    points[2].z -= points[0].z;
    length = SquareRootLong((s64)points[2].x * points[2].x + (s64)points[2].y * points[2].y + (s64)points[2].z * points[2].z);
    points[2].x = (s64)points[2].x * ONE / length;
    points[2].y = (s64)points[2].y * ONE / length;
    points[2].z = (s64)points[2].z * ONE / length;
    normal.x = points[2].y * points[1].z - points[2].z * points[1].y;
    normal.y = points[2].z * points[1].x - points[2].x * points[1].z;
    normal.z = points[2].x * points[1].y - points[2].y * points[1].x;
    length = SquareRootLong((s64)normal.x * normal.x + (s64)normal.y * normal.y + (s64)normal.z * normal.z);
    normal.x = (s64)normal.x * ONE / length;
    normal.y = (s64)normal.y * ONE / length;
    normal.z = (s64)normal.z * ONE / length;
    PointTurnBack(&normal, &p->heading, &seen);
    p->pitch_angle = -DirectionOfLine(seen.z, -seen.y) & (WHOLE_TURN - 1);
    p->roll = -DirectionOfLine(-seen.x, -SquareRootLong((s64)seen.y * seen.y + (s64)seen.z * seen.z)) & (WHOLE_TURN - 1);
    TurnX(&p->slope, p->pitch_angle);
}

/*
 * @routine 8005CE98 CourseWayAt
 * WHAT IT DOES: Finds the way along the course where a rider is.
 * HOW: From one corner of his cell to the one before it. On the last cells it is the way from the goal to him, or on the last lap across the cell. Turned round for one who rides backwards.
 * Entry: the rider. Exit: the way.
 */
s16 CourseWayAt(Player *p) {
    Race *race;
    const CourseFacts *goal;
    const GroundCell *cell;
    const Vec3s *from;
    const Vec3s *to;
    s32 way;

    race = SceneMemory();
    cell = &race->ground.cells[p->ground_cell];
    from = &race->ground.points[cell->middle_0];
    to = &race->ground.points[cell->middle_1];
    if (cell->next[0] < 0) {
        if (race->last_lap == p->lap) {
            return DirectionBetween(to->x, to->z, from->x, from->z) + 0x800;
        }
        goal = CourseFactsFind(race->course);
        way = DirectionBetween(goal->end_x, goal->end_z, p->place.x, p->place.z);
    } else {
        way = DirectionBetween(from->x, from->z, to->x, to->z);
    }
    if (p->rider_flags & BACKWARDS) {
        way += WHOLE_TURN / 2;
    }
    return way;
}

/*
 * WHAT IT DOES: Puts a boss at the start of the course.
 * HOW: In his column, a little behind the first cell's side, standing still and turned down the course. His parts get the models of
 *   his look, one after the other.
 * Entry: the boss, where he starts along x, how many parts he has. Exit: nothing.
 */
void BossPutAtStart(Player *p, s32 x, s32 parts) {
    Race *race;
    Vec3i left;
    Vec3i right;
    s32 i;

    race = SceneMemory();
    p->heading = identity_matrix;
    TurnY(&p->heading, p->turn);
    p->slope = identity_matrix;
    p->lean = identity_matrix;
    p->place.x = x;
    GroundCellEnds(&race->ground, 0, &left, &right);
    p->place.z = left.z + 0x200000;
    p->ground_cell = GroundFindCell(p, &race->ground, 0, &p->place);
    p->place.y = GroundHeightGet(&race->ground, p->ground_cell, &p->place);
    p->last_place = p->place;
    p->speed.x = 0;
    p->speed.y = 0;
    p->speed.z = 0;
    p->turn = 0x1000;
    for (i = 0; i < parts; i++) {
        p->parts[i].at = identity_matrix;
        p->parts[i].shapes = p->body_shapes;
        p->parts[i].pictures = p->body_pictures;
        p->parts[i].paint = NULL;
        p->parts[i].lists = RiderListsFind(p->body_kind, p->body_dress) + i;
    }
    if (p->course_ways != NULL) {
        p->ways = p->course_ways->riders[p->rider_number];
    }
    DrawCutRange(p, sizeof(*p));
}

/*
 * WHAT IT DOES: Finds how fast a boss is.
 * HOW: By the way he has come since the last tick, so that what pushed him counts.
 * Entry: the boss. Exit: his speed for a whole step; last_place is where he is now.
 */
void BossSpeedRead(Player *p) {
    p->speed.x = (p->place.x - p->last_place.x) * tick_rate;
    p->speed.y = (p->place.y - p->last_place.y) * tick_rate;
    p->speed.z = (p->place.z - p->last_place.z) * tick_rate;
    p->last_place = p->place;
}

/*
 * WHAT IT DOES: Sets a boss's top speed.
 * HOW: Every ghost takes a quarter off. The top speed itself follows a little in each step.
 * Entry: the boss, the speed he wants, the ghosts that hang on to him, how much it may grow in a step. Exit: nothing.
 */
void BossTopSpeedSet(Player *p, s32 speed, s32 ghosts, s32 most) {
    s32 i;

    p->top_speed_goal = speed;
    if (p->top_speed_goal > TOP_SPEED_MOST) {
        p->top_speed_goal = TOP_SPEED_MOST;
    }
    for (i = 0; i < ghosts; i++) {
        p->top_speed_goal -= p->top_speed_goal >> 2;
    }
    p->top_speed += StepToward(p->top_speed_goal - p->top_speed, SPEED_STEP_DOWN, most);
}

/*
 * WHAT IT DOES: Puts a boss into another state, in one of its parts.
 * HOW: Starts the part from its beginning.
 * Entry: the boss, the state, the part. Exit: nothing.
 */
void BossGoTo(Player *p, s32 state, s32 part) {
    RiderSetState(p, state);
    p->rider_state_kind = part;
}

/*
 * WHAT IT DOES: Lets a boss roll out.
 * HOW: He loses an eighth of his speed in a step, with his weight on.
 * Entry: the boss. Exit: nothing.
 */
void BossRollOn(Player *p) {
    p->speed.x -= TickEase(p->speed.x, 8);
    p->speed.z -= TickEase(p->speed.z, 8);
    p->speed.y -= TickPart(0x8000);
    RiderMove(p);
}

/*
 * WHAT IT DOES: Rides a boss on to the point he makes for.
 * HOW: Turns by at most TURN_MOST in a step. On the ground he drops all speed to the side, as his own axes show it, and gets his push
 *   along them; in the air he loses a 16th. He never goes up by himself.
 * Entry: the boss, his push and his weight, both for a step. Exit: nothing.
 */
void BossRideOn(Player *p, const Vec3i *push, s32 weight) {
    Xform slope;
    Vec3i own;

    p->turn += StepTurnTo(DirectionBetween(p->aim.x, p->aim.z, p->place.x, p->place.z), p->turn, TURN_MOST);
    if (!(p->rider_flags & AIRBORNE)) {
        TurnY(&p->heading, p->turn);
        TurnJoin(&p->slope, &p->heading, &slope);
        PointTurnBack(&p->speed, &slope, &own);
        own.x = 0;
        PointTurn(&own, &slope, &p->speed);
        PointTurn(push, &slope, &own);
        if (own.y > 0) {
            own.y = 0;
        }
        p->speed.x += TickPart(own.x);
        p->speed.y += TickPart(own.y);
        p->speed.z += TickPart(own.z);
    } else {
        p->speed.x -= TickEase(p->speed.x, 16);
        p->speed.z -= TickEase(p->speed.z, 16);
    }
    if (p->speed.y > 0) {
        p->speed.y = 0;
    }
    p->speed.y -= TickPart(weight);
    RiderMove(p);
}

/*
 * WHAT IT DOES: Finds how far a part of a boss turns in this tick to look at something.
 * HOW: The short way round.
 * Entry: the direction, seen from the part; how far it may turn in a step. Exit: the turn.
 */
s32 BossTurnPart(s32 direction, s32 most) {
    direction &= TURN_MASK;
    if (direction >= HALF_TURN) {
        direction -= FULL_TURN;
    }
    return StepToward(direction, most, most);
}

/*
 * WHAT IT DOES: Makes a boss's turns from his angles, and his middle, where he is touched and shot at.
 * HOW: The middle is turned as he is and seen from the place he was drawn at.
 * Entry: the boss, his middle in his own axes. Exit: his turns all in one, from that place, in all.
 */
void BossTurnsMake(Player *p, const Vec3i *middle, Xform *all) {
    Xform tilt;

    TurnZ(&p->lean, p->roll);
    TurnXY(&p->slope, p->pitch_angle, p->board_tilt);
    TurnY(&p->heading, p->turn);
    XformJoin(&p->lean, &p->slope, &tilt);
    XformJoin(&tilt, &p->heading, all);
    all->t.x -= p->heading.t.x;
    all->t.y -= p->heading.t.y;
    all->t.z -= p->heading.t.z;
    PointThroughXform(middle, all, &p->body_middle);
    p->target.offset = p->body_middle;
    TouchAddTarget(&p->target);
}

/*
 * WHAT IT DOES: Puts one of the balls a boss is touched at where it belongs.
 * HOW: It goes with one of his parts, and is kept from the place he was drawn at.
 * Entry: the boss, which ball, its middle in the part's axes, the part. Exit: nothing.
 */
void BossBallPlace(Player *p, s32 ball, const Vec3i *middle, s32 part) {
    PointThroughXform(middle, &p->parts[part].at, &p->ball_middles[ball]);
    p->ball_middles[ball].x -= p->heading.t.x;
    p->ball_middles[ball].y -= p->heading.t.y;
    p->ball_middles[ball].z -= p->heading.t.z;
}

/*
 * WHAT IT DOES: Sets a boss's place against the course after all riders have moved.
 * HOW: Keeps the place he is drawn at, finds his cell, lets the walls push him back, lays him on the ground and reads the kind of
 *   ground and the light he is on.
 * Entry: the boss. Exit: nothing.
 */
void BossSettle(Player *p) {
    Race *race;
    Vec3i push;

    race = SceneMemory();
    p->heading.t = p->place;
    p->ground_cell = GroundFindCell(p, &race->ground, p->ground_cell, &p->place);
    GroundWallsPush(&race->ground, p->ground_cell, &p->place, WALL_RADIUS, &push);
    p->place.x += push.x;
    p->place.z += push.z;
    BossLayOnGround(p);
    if (p->rider_flags & WAS_AIRBORNE) {
        p->ground_kind = 0;
    } else {
        GroundKindGet(&race->ground, p->ground_cell, &p->place, &p->ground_kind, &p->ground_tint);
        p->in_tunnel = p->ground_kind >> 4;
        p->ground_kind &= 0xF;
    }
}

/*
 * WHAT IT DOES: Puts a boss's parts together as the motion he plays has them.
 * HOW: Each part's turn is taken on the part it hangs on. Those that hang on the body itself are pressed flat while he is flattened.
 * Entry: the boss. Exit: nothing.
 */
void BossBodyMake(Player *p) {
    const PartLink *links;
    Xform flat;
    Xform pressed;
    s32 i;
    s32 part;

    links = MotionLinksFind(p->motions, p->pose);
    XformJoin(&p->slope, &p->heading, &p->stance);
    XformJoin(&p->lean, &p->stance, &p->whole);
    for (i = 0; i < p->limb_count; i++) {
        part = links[i].part;
        if (links[i].parent != PART_NO_PARENT) {
            XformJoin(&p->bones[part].now, &p->parts[links[i].parent].at, &p->parts[part].at);
        } else if (p->hurt_flags & HURT_FLAT) {
            flat = identity_matrix;
            flat.m[1][1] = p->squash_height;
            XformJoin(&p->bones[part].now, &flat, &pressed);
            XformJoin(&pressed, &p->whole, &p->parts[part].at);
        } else {
            XformJoin(&p->bones[part].now, &p->whole, &p->parts[part].at);
        }
    }
}

/*
 * WHAT IT DOES: Has parts of a boss drawn in the four views.
 * HOW: When the ground gives him a tint he is drawn in its two colours.
 * Entry: the boss, the first part, how many. Exit: nothing.
 */
void BossPartsShow(Player *p, s32 first, s32 count) {
    const RiderShade *shade;
    Model *parts;
    s32 tint;
    s32 i;

    parts = &p->parts[first];
    tint = p->ground_tint >> 4;
    if (tint == 0) {
        for (i = 0; i < VIEWS; i++) {
            ModelRowShow(i, parts, count);
        }
        return;
    }
    shade = &rider_shades[tint];
    for (i = 0; i < 3; i++) {
        parts->light[i] = shade->light[i];
        parts->shade[i] = shade->dark[i];
    }
    for (i = 0; i < VIEWS; i++) {
        LitModelShow(i, parts, count);
    }
}

/*
 * WHAT IT DOES: Lays a boss's shadow on the ground and has it drawn in the four views.
 * HOW: Nine points round him are each set to the height of the ground below them.
 * Entry: the boss, the nine points, seen from him. Exit: nothing.
 */
void BossShadowPlace(Player *p, const Vec3i *points) {
    Race *race;
    Vec3i *at;
    s32 i;

    race = SceneMemory();
    for (i = 0; i < SHADOW_POINTS; i++) {
        at = &p->shadow[i];
        at->x = p->heading.t.x + points[i].x;
        at->z = p->heading.t.z + points[i].z;
        at->y = GroundHeightGet(&race->ground, GroundFindCell(p, &race->ground, p->ground_cell, at), at);
    }
    p->shadow_is_new = 1;
    for (i = 0; i < VIEWS; i++) {
        DrawAdd(i, 1, RiderShadowDraw, p);
    }
}
