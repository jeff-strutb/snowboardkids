/* Walking about the town: the stick moves the walker on a ring round the
 * middle of the town, past the houses. He can go in at a door, come out of
 * one, bump into people and walk out at either end. */
#include "sbk2.h"
#include "town.h"

/* the buttons newly pressed, for each player; the stick counts as the cross */
extern s32 pads_pressed[4];
#define PRESSED_A 0x8000
TASK_FITS(TownWalk);

typedef struct DoorPlace { s16 x, z; } DoorPlace;

#define FULL_TURN 0x2000
#define STICK_WALK 18        /* the stick below this is a walk, above it a run */
#define RING_IN 0x240000     /* the walker stays between these two */
#define RING_OUT 0x880000
#define TURN_STEP 0x1A0      /* how far he turns in a step */

#define ABS(v) __builtin_abs(v)

/* what Town.motion holds */
enum { MOTION_STAND = 0, MOTION_TURN = 1, MOTION_WALK = 2, MOTION_RUN = 4 };

extern u8 town_house;          /* the door to come out of or gone into, from 1 on; 0 for none */
extern s8 pads_stick_x[4];     /* the sticks, to the side */
extern s8 pads_stick_y[4];     /* and up or down */
extern DoorPlace town_door_places[]; /* the doors' places */

/*
 * @routine 80017350 TownWalkWait
 * WHAT IT DOES: Holds the walker until the town is there.
 * HOW: Waits for its count to run out.
 * Entry: the task's work. Exit: nothing.
 */
void TownWalkWait(TownWalk *walk) {
    Town *town = SceneMemory();

    if (town->wait == 0 && TickLast()) {
        TaskSetStep(TownWalkStart);
    }
}

/*
 * @routine 80017384 TownWalkStart
 * WHAT IT DOES: Puts the walker where he enters the town.
 * HOW: In front of the house he comes out of, in the open after a race, or outside one of the two ends, from where he walks in.
 *      It says the same in every tick of its step; he walks from the next one on.
 * Entry: the task's work. Exit: nothing.
 */
void TownWalkStart(TownWalk *walk) {
    Town *town = SceneMemory();

    town->motion = MOTION_RUN;
    if (town_house != 0) {
        town->door = town_house - 1;
        TaskRunStep(TownWalkAtDoor);
    } else {
        walk->orbit = identity_matrix;
        walk->body = identity_matrix;
        if (TownEntryGet() == 3) {
            walk->orbit.t.x = -0x1A0000;
            walk->orbit.t.z = -0x640000;
            walk->turn = DirectionOfLine(walk->orbit.t.x, walk->orbit.t.z);
            walk->radius = SquareRootLong((s64)walk->orbit.t.x * walk->orbit.t.x + (s64)walk->orbit.t.z * walk->orbit.t.z);
            walk->face = walk->want = 0;
            town->motion = MOTION_STAND;
        } else {
            if (TownEntryGet() == 1) {
                walk->turn = 0x14B0;
                walk->radius = 0x650000;
                walk->face = walk->want = 0x1800;
            } else {
                walk->turn = 0xB50;
                walk->radius = 0x650000;
                walk->face = walk->want = 0x800;
            }
            walk->orbit.t.x = Sine(walk->turn) * -(walk->radius >> 8) / 0x2000 << 8;
            walk->orbit.t.z = Cosine(walk->turn) * -(walk->radius >> 8) / 0x2000 << 8;
        }
        town->x = walk->orbit.t.x;
        town->z = walk->orbit.t.z;
        town->turn = walk->turn;
        town->radius = walk->radius;
        town->face = walk->face & (FULL_TURN - 1);
        walk->unk50 = 0;
        walk->push_x = walk->push_z = 8;
        TurnY(&walk->body, walk->face);
        TurnY(&walk->orbit, walk->turn);
        if (TickLast()) {
            if (TownEntryGet() == 3) {
                TaskSetStep(TownWalkUpdate);
            } else {
                TaskSetStep(TownWalkIntoTown);
            }
        }
    }
}

/*
 * @routine 800175E0 TownWalkUpdate
 * WHAT IT DOES: Walks about the town.
 * HOW: The stick pushes the walker round the town and towards or away from its middle; the push grows to a walk's or a run's.
 *      Standing things and people push him aside, and he is kept on a ring. He turns about by 13 of 256 parts of a round in a step, or at once by half a turn.
 *      At the two ends he leaves the town, A at a door goes in, and he may be spoken to.
 * Entry: the task's work. Exit: nothing.
 */
void TownWalkUpdate(TownWalk *walk) {
    Vec3i to;
    Vec3i from;
    Xform figure;
    Town *town = SceneMemory();
    s8 stick_x = pads_stick_x[0];
    s8 stick_y = pads_stick_y[0];
    u8 limit;
    u8 motion;
    u8 talker;
    s32 across;
    s32 along;
    s32 angle;
    s32 size_x;
    s32 size_z;
    s16 side_x;
    s16 side_z;
    s16 apart;
    s16 turn;
    s16 way;
    s16 low;
    s16 high;
    s32 hit;
    s32 edge;
    s32 step;
    s32 i;

    MachineTouchScreen(TOUCH_WALK, 0);
    if (ABS(stick_x) < STICK_WALK && ABS(stick_y) < STICK_WALK) {
        limit = 15;
        motion = MOTION_RUN;
        if (walk->push_x <= limit && walk->push_z <= limit) {
            motion = MOTION_WALK;
        }
    } else {
        limit = 31;
        motion = MOTION_RUN;
    }
    from = walk->orbit.t;
    to = from;
    across = 0;
    along = 0;
    town->speed = 1;
    if (stick_x != 0 || stick_y != 0) {
        across = stick_x;
        along = stick_y;
        if (TickWhole()) {
            town->motion = motion;
        }
        angle = DirectionOfLine(across, along);
        across = -across;
        walk->want = -angle & (FULL_TURN - 1);
        if (across == 0) {
            side_x = 0;
        } else {
            side_x = across > 0 ? 1 : -1;
        }
        if (along == 0) {
            side_z = 0;
        } else {
            side_z = along > 0 ? 1 : -1;
        }
        across = walk->push_x * side_x / 8 + side_x;
        along = walk->push_z * side_z / 8 + side_z;
        if (TickLast()) {
            if (walk->push_x < limit) {
                walk->push_x += NumberSize(side_x);
            }
            if (walk->push_z < limit) {
                walk->push_z += NumberSize(side_z);
            }
            if (walk->push_x >= limit) {
                walk->push_x -= ABS(side_x);
            }
            if (walk->push_z >= limit) {
                walk->push_z -= ABS(side_z);
            }
        }
        size_x = NumberSize(across);
        size_z = NumberSize(along);
        if (size_x > size_z) {
            town->speed = size_x;
        } else {
            town->speed = size_z;
        }
        walk->radius = SquareRootLong((s64)to.x * to.x + (s64)to.z * to.z);
        step = across * (from.z >> 8) / (walk->radius >> 8) + along * (from.x >> 8) / (walk->radius >> 8);
        to.x += TickPart(step << 16);
        step = -across * (from.x >> 8) / (walk->radius >> 8) + along * (from.z >> 8) / (walk->radius >> 8);
        to.z += TickPart(step << 16);
        hit = TownObstacleFind(to.x, to.z, town->body_radius);
        if (hit != 0) {
            TownObstaclePush(&to, town->body_radius, hit);
            walk->radius = LengthFlat(to.x, to.z);
        }
    } else {
        walk->push_x = 8;
        walk->push_z = 8;
        if (TickWhole()) {
            town->motion = MOTION_STAND;
        }
    }
    edge = SquareRootLong((s64)to.x * to.x + (s64)to.z * to.z);
    if (edge < RING_IN || edge > RING_OUT) {
        if (stick_x != 0) {
            from = walk->orbit.t;
            to = from;
            walk->radius = SquareRootLong((s64)to.x * to.x + (s64)to.z * to.z);
            step = across * (from.z >> 8) / (walk->radius >> 8);
            to.x += TickPart(step << 16);
            step = -across * (from.x >> 8) / (walk->radius >> 8);
            to.z += TickPart(step << 16);
        } else {
            to = walk->orbit.t;
        }
        walk->turn = DirectionOfLine(to.x, to.z);
        if (walk->radius < RING_IN || walk->radius > RING_OUT) {
            if (walk->radius > RING_OUT) {
                edge = -0x860000;
            } else {
                edge = -0x260000;
            }
            to.x = Sine(walk->turn) * (edge >> 8) / 0x2000 << 8;
            to.z = Cosine(walk->turn) * (edge >> 8) / 0x2000 << 8;
        }
    }
    for (i = 0; i < town->person_count; i++) {
        hit = TownPersonFind(to.x, to.z, i);
        if (hit != 0) {
            TownPersonPush(walk, &to, hit);
            hit = TownObstacleFind(to.x, to.z, town->body_radius);
            if (hit != 0) {
                TownObstaclePush(&to, town->body_radius, hit);
                walk->radius = LengthFlat(to.x, to.z);
            }
        }
    }
    walk->orbit.t = to;
    walk->turn = DirectionOfLine(to.x, to.z);
    walk->radius = SquareRootLong((s64)to.x * to.x + (s64)to.z * to.z);
    if (walk->want != walk->face) {
        apart = NumberSize(walk->want - walk->face);
        if (apart > FULL_TURN / 2) {
            if (walk->want > walk->face) {
                walk->face += FULL_TURN;
            } else {
                walk->want += FULL_TURN;
            }
        }
        way = walk->want > walk->face ? 1 : -1;
        apart = NumberSize(walk->want - walk->face);
        if (apart > 0xAAA) {
            if (TickWhole()) {
                walk->face += FULL_TURN / 2;
                town->motion = MOTION_TURN;
                town->turning = 1;
            }
        } else if (apart > TickPart(TURN_STEP)) {
            walk->face += way * TickPart(TURN_STEP);
        } else {
            walk->want = walk->face = (walk->face + apart * way) & (FULL_TURN - 1);
        }
        TurnY(&walk->body, walk->face & (FULL_TURN - 1));
    }
    TurnY(&walk->orbit, walk->turn);
    XformJoin(&walk->body, &walk->orbit, &figure);
    town->x = walk->orbit.t.x;
    town->z = walk->orbit.t.z;
    town->figure = figure;
    town->figure_at = figure.t;
    town->radius = walk->radius;
    town->turn = walk->turn;
    town->face = walk->face & (FULL_TURN - 1);
    turn = town->turn;
    if (walk->radius > 0x580000) {
        low = 0xB00;
        high = 0x1500;
    } else {
        low = 0xD50;
        high = 0x12B0;
    }
    if ((turn > low && turn < FULL_TURN / 2) || (turn > FULL_TURN / 2 && turn < high)) {
        ViewFade(NULL, 0xFF, 0x10);
        if (walk->orbit.t.x > 0) {
            TownEntrySet(1);
        } else {
            TownEntrySet(2);
        }
        TaskSetStep(TownWalkAway);
    }
    if (town->at_door != 0 && (pads_pressed[0] & PRESSED_A) && town->door < 10) {
        if (town->door < 6) {
            town->motion = MOTION_RUN;
            TaskRunStep(TownWalkToDoor);
        } else {
            ViewFade(NULL, 0xFF, 0x10);
            TaskSetStep(TownWalkToPlace);
        }
    } else {
        town->at_door = 0;
        if (town->turning == 0) {
            talker = TownTalkBegins(walk);
            if (talker != 0) {
                town->talks_to = talker - 1;
                TaskSetStep(TownTalkRun);
            }
        }
    }
}

/*
 * @routine 80017FE8 TownWalkToDoor
 * WHAT IT DOES: Turns the walker to the door he goes in at.
 * HOW: Faces him along the line to the door, keeps its length, and starts the fade.
 * Entry: the task's work. Exit: nothing.
 */
void TownWalkToDoor(TownWalk *walk) {
    Xform figure;
    Town *town = SceneMemory();
    s32 x;
    s32 z;

    if (TickWhole()) {
        x = town_door_places[town->door].x;
        z = town_door_places[town->door].z;
        x <<= 16;
        z <<= 16;
        walk->want = DirectionBetween(walk->orbit.t.x, walk->orbit.t.z, x, z);
        walk->face = walk->want;
        if (walk->face < FULL_TURN / 2) {
            walk->face += FULL_TURN / 2;
        } else {
            walk->face -= FULL_TURN / 2;
        }
        x -= walk->orbit.t.x;
        z -= walk->orbit.t.z;
        walk->want = walk->face = walk->face & (FULL_TURN - 1);
        walk->way = SquareRootLong((s64)x * x + (s64)z * z);
        ViewFade(NULL, 0xFF, 0x10);
        TurnY(&walk->body, walk->face - walk->turn);
        XformJoin(&walk->body, &walk->orbit, &figure);
        town->figure = figure;
    }
    if (TickLast()) {
        TaskSetStep(TownWalkThroughDoor);
    }
}

/*
 * @routine 80018148 TownWalkThroughDoor
 * WHAT IT DOES: Walks the walker in at the door while the screen darkens.
 * HOW: A 32nd of the way each step; when it is dark, notes the door.
 * Entry: the task's work. Exit: the door, for the scene behind it.
 */
void TownWalkThroughDoor(TownWalk *walk) {
    Xform figure;
    Town *town = SceneMemory();
    s32 step;
    s16 turn;

    step = walk->way;
    if (step < 0) {
        step += 31;
    }
    step >>= 9;
    walk->orbit.t.x += TickPart(Sine(walk->face) * step / 0x2000 << 4);
    walk->orbit.t.z += TickPart(Cosine(walk->face) * step / 0x2000 << 4);
    turn = DirectionOfLine(walk->orbit.t.x, walk->orbit.t.z);
    TurnY(&walk->orbit, turn);
    TurnY(&walk->body, walk->face - turn);
    XformJoin(&walk->body, &walk->orbit, &figure);
    town->figure = figure;
    town->x = walk->orbit.t.x;
    town->z = walk->orbit.t.z;
    if (TickWhole() && ViewFadeLeft(NULL) == 0) {
        town_house = town->door;
        town->leaving = town->door + 1;
        TaskSetStep(TownWalkIndoors);
    }
}

/*
 * @routine 8001829C TownWalkToPlace
 * WHAT IT DOES: Leaves for one of the places without a door to walk in at.
 * HOW: Waits until the screen is dark and notes the place.
 * Entry: the task's work. Exit: the place, for the scene behind it.
 */
void TownWalkToPlace(TownWalk *walk) {
    Town *town = SceneMemory();

    if (TickWhole() && ViewFadeLeft(NULL) == 0) {
        town_house = town->door;
        town->leaving = town->door + 1;
        TaskSetStep(TownWalkIndoors);
    }
}

/*
 * @routine 800182F4 TownWalkIndoors
 * WHAT IT DOES: Nothing: the walker has gone in and the town is about to end.
 * HOW: Empty.
 * Entry: the task's work. Exit: nothing.
 */
void TownWalkIndoors(TownWalk *walk) {
}

/*
 * @routine 800182FC TownWalkAtDoor
 * WHAT IT DOES: Puts the walker at the door he comes out of.
 * HOW: Takes its place from the table and turns him away from the town's middle.
 *      It says the same in every tick of its step.
 * Entry: the task's work. Exit: nothing.
 */
void TownWalkAtDoor(TownWalk *walk) {
    Town *town = SceneMemory();

    walk->orbit = identity_matrix;
    walk->body = identity_matrix;
    walk->orbit.t.x = town_door_places[town->door].x;
    walk->orbit.t.z = town_door_places[town->door].z;
    walk->orbit.t.x <<= 16;
    walk->orbit.t.z <<= 16;
    walk->turn = DirectionOfLine(walk->orbit.t.x, walk->orbit.t.z);
    walk->radius = SquareRootLong((s64)walk->orbit.t.x * walk->orbit.t.x + (s64)walk->orbit.t.z * walk->orbit.t.z);
    walk->face = walk->want = 0;
    town->x = walk->orbit.t.x;
    town->z = walk->orbit.t.z;
    town->turn = walk->turn;
    town->radius = walk->radius;
    town->face = walk->face & (FULL_TURN - 1);
    walk->unk50 = 0;
    walk->push_x = walk->push_z = 8;
    TurnY(&walk->orbit, walk->turn);
    TurnY(&walk->body, walk->face);
    if (TickLast()) {
        TaskSetStep(TownWalkOutOfDoor);
    }
}

/*
 * @routine 80018474 TownWalkOutOfDoor
 * WHAT IT DOES: Walks the walker out of a door.
 * HOW: Two units a step towards the town's middle until he is on the ring.
 * Entry: the task's work. Exit: nothing.
 */
void TownWalkOutOfDoor(TownWalk *walk) {
    Xform figure;
    Town *town = SceneMemory();

    walk->orbit.t.x += TickPart(Sine(walk->turn) << 4);
    walk->orbit.t.z += TickPart(Cosine(walk->turn) << 4);
    XformJoin(&walk->body, &walk->orbit, &figure);
    town->x = walk->orbit.t.x;
    town->z = walk->orbit.t.z;
    town->figure = figure;
    town->turn = walk->turn;
    town->radius = walk->radius;
    town->face = walk->face & (FULL_TURN - 1);
    if (TickLast()
        && SquareRootLong((s64)walk->orbit.t.x * walk->orbit.t.x + (s64)walk->orbit.t.z * walk->orbit.t.z) <= RING_OUT) {
        TaskSetStep(TownWalkUpdate);
    }
}

/*
 * @routine 80018580 TownWalkIntoTown
 * WHAT IT DOES: Walks the walker into the town from one of its ends.
 * HOW: Three units a step round the middle until he is past the houses at that end; then the stick has him.
 * Entry: the task's work. Exit: nothing.
 */
void TownWalkIntoTown(TownWalk *walk) {
    Xform figure;
    Vec3i from;
    Town *town = SceneMemory();
    s8 step;

    from = walk->orbit.t;
    if (TownEntryGet() == 1) {
        step = 3;
    } else {
        step = -3;
    }
    walk->orbit.t.x += TickPart(step * (from.z >> 8) / (walk->radius >> 8) << 16);
    walk->orbit.t.z += TickPart(-step * (from.x >> 8) / (walk->radius >> 8) << 16);
    walk->turn = DirectionOfLine(walk->orbit.t.x, walk->orbit.t.z);
    walk->radius = SquareRootLong((s64)walk->orbit.t.x * walk->orbit.t.x + (s64)walk->orbit.t.z * walk->orbit.t.z);
    TurnY(&walk->orbit, walk->turn);
    XformJoin(&walk->body, &walk->orbit, &figure);
    town->x = walk->orbit.t.x;
    town->z = walk->orbit.t.z;
    town->figure = figure;
    town->turn = walk->turn;
    town->radius = walk->radius;
    town->face = walk->face & (FULL_TURN - 1);
    if (!TickLast()) {
        return;
    }
    if (TownEntryGet() == 2) {
        if (walk->turn < 0x8D1) {
            TaskSetStep(TownWalkUpdate);
        }
    } else if (walk->turn >= 0x1730) {
        TaskSetStep(TownWalkUpdate);
    }
}

/*
 * @routine 80018798 TownWalkAway
 * WHAT IT DOES: Leaves the town by one of its ends.
 * HOW: Waits until the screen is dark and marks the leaving.
 * Entry: the task's work. Exit: nothing.
 */
void TownWalkAway(TownWalk *walk) {
    Town *town = SceneMemory();

    if (TickWhole() && ViewFadeLeft(NULL) == 0) {
        town->leaving = 0xFF;
        TaskRunStep(TownWalkGone);
    }
}

/*
 * @routine 800187DC TownWalkGone
 * WHAT IT DOES: Nothing: the walker has left and the town is about to end.
 * HOW: Empty.
 * Entry: the task's work. Exit: nothing.
 */
void TownWalkGone(TownWalk *walk) {
}

/*
 * @routine 800187E4 NumberSize
 * WHAT IT DOES: Gives a number without its sign.
 * HOW: Turns a negative one round.
 * Entry: the number. Exit: its size.
 */
s32 NumberSize(s32 value) {
    if (value < 0) {
        value = -value;
    }
    return value;
}
