/* How the persons of the town walk: from point to point of a path, past what
 * stands in the way, up to the player and around him, and how they turn to the
 * player for a talk and back again. */
#include "sbk2.h"

#define CIRCLE 0x2000
#define HALF 0x1000
#define OWN_MOVES_ACT 5   /* the act whose movements have numbers of their own */
#define NO_PATH 4
#define PLAYER_RIDERS 6
#define TURN_STEP 0xA0    /* how far one turns in a frame of a talk */
#define SHARP 0xAAB       /* a third of a circle and more: turned about on the spot */
#define SLIGHT 0x2AA
#define END_OF_LIST 0xFFFF
#define ABS(x) __builtin_abs(x)

/* What a person does (Townsperson.state). */
enum {
    PERSON_WALKS = 0,
    PERSON_TALKS = 0x14,
    PERSON_TURNS_BACK = 0x15,
    PERSON_STANDS = 0x44
};

/* The states on the way around something. */
enum {
    WALK_AROUND = 1,
    WALK_WAIT = 2,
    WALK_BACK = 3,
    WALK_BLOCKED = 4
};

/* Where a person walks and how: the part the walking works on by itself. */
typedef struct Walker {
    /* 0x00 */ Xform at;
    /* 0x20 */ s32 speed;
    /* 0x24 */ s16 *path;  /* how many points, then x and z of each, in whole units */
    /* 0x28 */ s16 angle;  /* the way the model looks */
    /* 0x2A */ s16 heading; /* the way it goes */
    /* 0x2C */ s16 talk_angle;
    /* 0x2E */ s16 talk_target; /* the way to the player; on turning back, the step of it */
    /* 0x30 */ s16 start_angle;
    /* 0x32 */ u8 turns_down; /* turning goes to the lower angles */
    /* 0x33 */ u8 moved_through; /* a movement has come to its end */
    /* 0x34 */ u8 forward;
    /* 0x35 */ u8 count;
    /* 0x36 */ u8 next;    /* the point it goes to */
    /* 0x37 */ u8 pad37;
} Walker; /* 0x38 */

/* A person of the town. */
typedef struct Townsperson {
    /* 0x00 */ void *model;
    /* 0x04 */ Walker walk;
    /* 0x3C */ void (*resume)(); /* what to go on with after a talk */
    /* 0x40 */ Vec3i mark_place;
    /* 0x4C */ u16 *movements;   /* those of what is being said, 0xFFFF at the end */
    /* 0x50 */ s16 movement;
    /* 0x52 */ s16 shown;        /* the movement the model has been given */
    /* 0x54 */ s16 before_stop;
    /* 0x56 */ s16 before_talk;
    /* 0x58 */ s16 usual;
    /* 0x5A */ s16 timer;
    /* 0x5C */ u8 who;
    /* 0x5D */ u8 act;
    /* 0x5E */ u8 state;
    /* 0x5F */ u8 state_before_talk;
    /* 0x60 */ u8 pad60;
    /* 0x61 */ u8 last_state;
    /* 0x62 */ s8 rounds;        /* how often the movement has come to its end */
} Townsperson;

typedef struct TownScene {
    /* 0x000 */ u8 views[2][0x1D8];
    /* 0x3B0 */ u8 pad3B0[0x34];
    /* 0x3E4 */ s16 *paths;
    /* 0x3E8 */ u8 pad3E8[4];
    /* 0x3EC */ s32 player_x;
    /* 0x3F0 */ s32 player_z;
    /* 0x3F4 */ u8 pad3F4[0x14];
    /* 0x408 */ Vec3i person_place;
    /* 0x414 */ u8 pad414[4];
    /* 0x418 */ s16 person_radius;
    /* 0x41A */ u8 pad41A[2];
    /* 0x41C */ s32 person_here;
    /* 0x420 */ u8 person;
    /* 0x421 */ u8 heedless;  /* the person does not stop for the player */
    /* 0x422 */ u8 person_gone;
    /* 0x423 */ u8 pad423[6];
    /* 0x429 */ u8 waiting;
    /* 0x42A */ u8 talk;      /* the step of a talk: the player's side high, the person's low */
    /* 0x42B */ u8 pad42B;
    /* 0x42C */ u8 duo;
    /* 0x42D */ u8 person_act;
    /* 0x42E */ u8 mark_ends;
    /* 0x42F */ u8 pad42F;
} TownScene; /* 0x430 */

typedef struct GameChoice {
    /* 0x00 */ u8 pad00[9];
    /* 0x09 */ u8 riders[4];
} GameChoice;

extern GameChoice *session;
extern s32 town_leave_x;                   /* where the person left the path: x, z and the heading */
extern s32 town_leave_z;
extern s16 town_leave_heading;
extern s16 town_act_paths[];                 /* the path of an act */
extern u16 town_person_voices[][PLAYER_RIDERS];  /* what a person says to a rider */
extern u16 town_act_8_movements[];                 /* the movements of the fourth person in act 8 */
extern u16 town_act_5_movements[];                 /* of the fifth person in act 5 */
extern u16 *town_person_scripts[][PLAYER_RIDERS]; /* the movements while saying it */

s32 Sine(s16 angle);
s32 Cosine(s16 angle);
s32 LengthFlat(s32 x, s32 z);
s16 DirectionBetween(s32 from_x, s32 from_z, s32 to_x, s32 to_z);
void TurnY(Xform *to, u16 angle);
s32 TownObstacleFind(s32 x, s32 z, s16 body_radius);
void TownObstaclePush(Vec3i *at, s16 body_radius, s32 hit);
s32 TownPersonMeets(s32 x, s32 z, u8 person);
void ChannelPlayFullLowEcho(s32 voice, s32 channel);
s32 TownPersonFollowPath(Walker *m, u8 act);
s32 TownPersonGoAround(Townsperson *w);
s32 TownPlayerInTheWay(s32 x, s32 z, s16 heading);
s16 TownPersonTurnStep(s16 to, s16 from);
s16 AngleDistance(s16 from, s16 to);
void TownPersonOwnWords(Townsperson *w);

/*
 * @routine 8002A390 TownPersonStep
 * WHAT IT DOES: Takes a person one step on.
 * HOW: Along the path, until the player stands in the way of one who heeds him; then the person stands, or goes around, until the way is free.
 * Entry: the person. Exit: 1 at the path's end, else 0.
 */
s32 TownPersonStep(Townsperson *w) {
    TownScene *scene;

    scene = SceneMemory();
    switch (w->state) {
    case PERSON_WALKS:
        if (TownPersonFollowPath(&w->walk, w->act)) {
            return 1;
        }
        if (scene->heedless == 0 && TownPlayerInTheWay(w->walk.at.t.x, w->walk.at.t.z, w->walk.heading)) {
            w->before_stop = w->movement;
            if (w->act == OWN_MOVES_ACT) {
                w->movement = 0x21;
            } else {
                w->movement = 0;
            }
            w->last_state = w->state;
            w->state = PERSON_STANDS;
        }
        break;
    case WALK_AROUND:
    case WALK_WAIT:
    case WALK_BACK:
    case WALK_BLOCKED:
        if (TownPersonGoAround(w)) {
            w->last_state = w->state;
            w->state = PERSON_WALKS;
        }
        break;
    case PERSON_STANDS:
        if (TownPersonGoAround(w)) {
            w->last_state = w->state;
            w->state = PERSON_WALKS;
            w->movement = w->before_stop;
        }
        break;
    }
    return 0;
}

/*
 * @routine 8002A4AC TownPersonFollowPath
 * WHAT IT DOES: Walks a person along the path.
 * HOW: Goes by the speed the way it is heading, turns the model after it, and at a point takes the next one; the path is run either way. At one of its ends the walk is over, except for the acts on path 4.
 * Entry: the person's walk, the act. Exit: 1 at the path's end, else 0.
 */
s32 TownPersonFollowPath(Walker *m, u8 act) {
    s32 done;
    s8 at;
    s32 to_x;
    s32 to_z;
    s32 near;

    SceneMemory();
    done = 0;
    if (m->forward) {
        at = (m->next + 1) % m->count * 2;
    } else {
        at = (m->next - 1) * 2;
        if (at < 0) {
            at = (m->count - 1) * 2;
        }
    }
    to_x = m->path[at + 1] << 16;
    to_z = m->path[at + 2] << 16;
    m->at.t.x += (Sine(m->heading) * (m->speed >> 4) / CIRCLE) << 4;
    m->at.t.z += (Cosine(m->heading) * (m->speed >> 4) / CIRCLE) << 4;
    m->angle = TownPersonTurnStep(m->heading, m->angle);
    TurnY(&m->at, m->angle & (CIRCLE - 1));
    near = m->speed < 0x1B000 ? 0x10000 : 0x1C000;
    if (ABS(to_x - m->at.t.x) <= near) {
        if (ABS(to_z - m->at.t.z) <= near) {
            if (m->forward) {
                m->next++;
            } else {
                m->next--;
            }
            if (m->next == 0xFF) {
                m->next = m->count - 1;
            } else {
                m->next %= m->count;
            }
            if (m->forward) {
                at = (m->next + 1) % m->count * 2;
            } else {
                at = (m->next - 1) * 2;
                if (at < 0) {
                    at = (m->count - 1) * 2;
                }
            }
            if ((m->next == 0 || m->next == m->count - 1) && town_act_paths[act] != NO_PATH) {
                done = 1;
            } else {
                m->heading = DirectionBetween(m->path[at + 1] << 16, m->path[at + 2] << 16, m->at.t.x, m->at.t.z);
            }
        }
    }
    return done;
}

/*
 * @routine 8002A7CC TownPersonGoAround
 * WHAT IT DOES: Takes a person who has left the path one step on: around the player, or back to where the path was left.
 * HOW: Around: moves by the speed, is pushed off what stands in the way, and stops to turn when it hits a wall, leaves the ring it may walk in or has gone too far. Waiting: turns, and goes back when the way is free. Back: goes until it is near the place. Blocked and standing: waits until the player is out of the way.
 * Entry: the person. Exit: 1 when the path can be gone on with, else 0.
 */
s32 TownPersonGoAround(Townsperson *w) {
    Vec3i to;
    TownScene *scene;
    s32 free;
    s32 hit;
    s32 far;
    s16 turn;

    scene = SceneMemory();
    free = 0;
    switch (w->state) {
    case WALK_AROUND:
        to = w->walk.at.t;
        to.x += (Sine(w->walk.heading) * (w->walk.speed >> 4) / CIRCLE) << 4;
        to.z += (Cosine(w->walk.heading) * (w->walk.speed >> 4) / CIRCLE) << 4;
        if (TownPersonMeets(to.x, to.z, 0)) {
            to = w->walk.at.t;
            w->last_state = w->state;
            w->state = WALK_WAIT;
        }
        hit = TownObstacleFind(to.x, to.z, scene->person_radius);
        if (hit) {
            TownObstaclePush(&to, scene->person_radius, hit);
        }
        far = LengthFlat(to.x, to.z);
        if (far < 0x240000 || far > 0x880000) {
            to = w->walk.at.t;
            w->last_state = w->state;
            w->state = WALK_WAIT;
            w->walk.heading = DirectionBetween(town_leave_x, town_leave_z, to.x, to.z);
        } else {
            w->walk.at.t = to;
            turn = TownPersonTurnStep(w->walk.heading, w->walk.angle);
            if (turn == w->walk.angle + HALF) {
                w->movement = 1;
            }
            w->walk.angle = turn;
            TurnY(&w->walk.at, turn & (CIRCLE - 1));
            if (LengthFlat(to.x - town_leave_x, to.z - town_leave_z) > 0x100000) {
                w->last_state = w->state;
                w->state = WALK_WAIT;
                w->walk.heading = DirectionBetween(scene->player_x, scene->player_z, to.x, to.z);
            }
        }
        break;
    case WALK_WAIT:
        turn = TownPersonTurnStep(w->walk.heading, w->walk.angle);
        if (turn == w->walk.angle + HALF) {
            w->movement = 1;
        }
        w->walk.angle = turn;
        TurnY(&w->walk.at, turn & (CIRCLE - 1));
        if (w->walk.heading == w->walk.angle) {
            w->movement = 0;
        } else {
            w->movement = w->usual;
        }
        if (!TownPlayerInTheWay(town_leave_x, town_leave_z, town_leave_heading)) {
            w->last_state = w->state;
            w->movement = w->usual;
            if (town_leave_x == w->walk.at.t.x && town_leave_z == w->walk.at.t.z) {
                w->state = PERSON_WALKS;
                w->walk.heading = town_leave_heading;
            } else {
                w->state = WALK_BACK;
                w->walk.heading = DirectionBetween(town_leave_x, town_leave_z, w->walk.at.t.x, w->walk.at.t.z);
            }
        }
        break;
    case WALK_BACK:
        to = w->walk.at.t;
        to.x += (Sine(w->walk.heading) * (w->walk.speed >> 4) / CIRCLE) << 4;
        to.z += (Cosine(w->walk.heading) * (w->walk.speed >> 4) / CIRCLE) << 4;
        w->walk.at.t = to;
        turn = TownPersonTurnStep(w->walk.heading, w->walk.angle);
        if (turn == w->walk.angle + HALF) {
            w->movement = 1;
        }
        w->walk.angle = turn;
        TurnY(&w->walk.at, turn & (CIRCLE - 1));
        if (!TownPlayerInTheWay(to.x, to.z, w->walk.heading)) {
            if (LengthFlat(to.x - town_leave_x, to.z - town_leave_z) < 0xC000) {
                w->walk.heading = town_leave_heading;
                free = 1;
            }
        } else {
            w->last_state = w->state;
            w->state = WALK_BLOCKED;
            w->movement = 0;
        }
        break;
    case WALK_BLOCKED:
        if (!TownPlayerInTheWay(w->walk.at.t.x, w->walk.at.t.z, w->walk.heading)) {
            w->last_state = w->state;
            w->state = WALK_BACK;
            w->movement = w->usual;
            w->walk.heading = DirectionBetween(town_leave_x, town_leave_z, w->walk.at.t.x, w->walk.at.t.z);
        }
        break;
    case PERSON_STANDS:
        if (!TownPlayerInTheWay(w->walk.at.t.x, w->walk.at.t.z, w->walk.heading)) {
            free = 1;
        }
        break;
    }
    return free;
}

/*
 * @routine 8002ACFC TownPlayerInTheWay
 * WHAT IT DOES: Tells whether the player stands in a person's way.
 * HOW: The player is within 40 units and less than 0x238 to either side of the heading. A heading near the full circle is not carried over.
 * Entry: the place, the heading. Exit: 1 or 0.
 */
s32 TownPlayerInTheWay(s32 x, s32 z, s16 heading) {
    TownScene *scene;
    s16 toward;

    scene = SceneMemory();
    toward = DirectionBetween(scene->player_x, scene->player_z, x, z);
    if (heading - 0x238 < toward && toward < heading + 0x238
        && LengthFlat(scene->player_x - x, scene->player_z - z) <= 0x280000) {
        return 1;
    }
    return 0;
}

/*
 * @routine 8002ADB4 TownPersonTurnStep
 * WHAT IT DOES: Turns an angle towards another one, a frame's worth.
 * HOW: The short way round, by 0x80 at most. When the two are a third of a circle apart or more it is turned about by half a circle at once, not cut to the circle, which the callers look for.
 * Entry: the angle to reach, the angle now. Exit: the new angle.
 */
s16 TownPersonTurnStep(s16 to, s16 from) {
    s16 off;
    s8 way;

    if (to != from) {
        off = ABS(to - from);
        if (off > HALF) {
            if (to > from) {
                from += CIRCLE;
            } else {
                to += CIRCLE;
            }
        }
        off = ABS(to - from);
        if (off >= SHARP) {
            from += HALF;
        } else {
            way = to > from ? 1 : -1;
            if (off >= 0x80) {
                from += way * 0x80;
            } else {
                from = (from + off * way) & (CIRCLE - 1);
            }
        }
    }
    return from;
}

/*
 * @routine 8002AE80 TownPersonTalkStep
 * WHAT IT DOES: Runs the person's side of a talk.
 * HOW: Turns to the player, about on the spot first if it is a sharp turn; when both are ready it speaks, with a list of movements to go with it; then stands until the player's side is over, and turns back. The step is kept in the low half of the scene's talk byte.
 * Entry: the person. Exit: nothing.
 */
void TownPersonTalkStep(Townsperson *w) {
    TownScene *scene;
    u8 step;
    s16 off;
    s32 much;
    s16 angle;

    scene = SceneMemory();
    step = scene->talk & 0xF;
    scene->talk &= 0xF0;
    switch (step) {
    case 1:
        w->walk.talk_angle = w->walk.angle;
        angle = w->walk.talk_angle;
        w->walk.talk_target = DirectionBetween(scene->player_x, scene->player_z, w->walk.at.t.x, w->walk.at.t.z);
        off = AngleDistance(angle, w->walk.talk_target);
        if (off < 0) {
            w->walk.turns_down = 1;
        } else {
            w->walk.turns_down = 0;
        }
        much = ABS(off);
        if (much >= SHARP) {
            w->walk.talk_angle = (w->walk.talk_angle + HALF) & (CIRCLE - 1);
            w->movement = 1;
            if (w->act == OWN_MOVES_ACT) {
                w->movement = 0x22;
            }
            w->walk.moved_through = 0;
            if (AngleDistance(w->walk.talk_angle, w->walk.talk_target) < 0) {
                w->walk.turns_down = 1;
            } else {
                w->walk.turns_down = 0;
            }
        } else if (much < SLIGHT) {
            if (w->act != OWN_MOVES_ACT) {
                w->movement = 0;
            } else {
                w->movement = 0x21;
            }
            w->walk.moved_through = 1;
        } else {
            w->movement = 2;
            if (w->act == OWN_MOVES_ACT) {
                w->movement = 0x1D;
            }
            w->walk.moved_through = 1;
        }
        step = 2;
        break;
    case 2:
        angle = w->walk.talk_angle;
        off = AngleDistance(angle, w->walk.talk_target);
        if (ABS(off) < TURN_STEP) {
            if (w->movement == 2 || w->movement == 0x1D) {
                w->movement = 0;
                if (w->act == OWN_MOVES_ACT) {
                    w->movement = 0x21;
                }
            }
            off = ABS(off);
            step = 3;
        } else {
            off = TURN_STEP;
        }
        if (w->walk.turns_down) {
            off *= -1;
        }
        if ((w->movement == 1 || w->movement == 0x22) && w->walk.moved_through) {
            w->movement = 0;
            if (w->act == OWN_MOVES_ACT) {
                w->movement = 0x21;
            }
        }
        w->walk.talk_angle += off;
        break;
    case 3:
        if (scene->talk == 0x30 && w->walk.moved_through) {
            w->movements = town_person_scripts[w->who][session->riders[0]];
            w->movement = *w->movements;
            w->walk.moved_through = 0;
            w->movements++;
            ChannelPlayFullLowEcho(town_person_voices[w->who][session->riders[0]], 1);
            TownPersonOwnWords(w);
            step = 4;
        } else if ((w->movement == 1 || w->movement == 0x22) && w->walk.moved_through) {
            w->movement = 0;
            if (w->act == OWN_MOVES_ACT) {
                w->movement = 0x21;
            }
        }
        break;
    case 4:
        if (w->walk.moved_through) {
            w->walk.moved_through = 0;
            if (*w->movements == END_OF_LIST) {
                step = 5;
                w->movement = 0;
                if (w->act == OWN_MOVES_ACT) {
                    w->movement = 0x21;
                }
            } else {
                w->movement = *w->movements;
                w->movements++;
            }
        }
        break;
    case 5:
        if (scene->talk == 0) {
            step = 15;
            w->state = PERSON_TURNS_BACK;
            w->walk.talk_target = 0;
        }
        break;
    }
    scene->talk |= step;
}

/*
 * @routine 8002B248 TownPersonTurnBack
 * WHAT IT DOES: Turns a person back to the way it was going after a talk.
 * HOW: As the turn to the player, in three steps; at the end the talk is over and the movement and the state from before it are set again.
 * Entry: the person. Exit: nothing.
 */
void TownPersonTurnBack(Townsperson *w) {
    TownScene *scene;
    u8 over;
    s16 off;
    s32 much;

    scene = SceneMemory();
    over = 0;
    switch (w->walk.talk_target) {
    case 0:
        off = AngleDistance(w->walk.talk_angle, w->walk.heading);
        if (off < 0) {
            w->walk.turns_down = 1;
        } else {
            w->walk.turns_down = 0;
        }
        much = ABS(off);
        if (much >= SHARP) {
            w->walk.talk_angle = (w->walk.talk_angle + HALF) & (CIRCLE - 1);
            w->movement = 1;
            if (w->act == OWN_MOVES_ACT) {
                w->movement = 0x22;
            }
            w->walk.moved_through = 0;
            if (AngleDistance(w->walk.talk_angle, w->walk.heading) < 0) {
                w->walk.turns_down = 1;
            } else {
                w->walk.turns_down = 0;
            }
        } else {
            w->walk.moved_through = 1;
            if (much < SLIGHT) {
                if (w->act != OWN_MOVES_ACT) {
                    w->movement = 0;
                } else {
                    w->movement = 0x21;
                }
            } else {
                w->movement = 2;
                if (w->act == OWN_MOVES_ACT) {
                    w->movement = 0x1D;
                }
            }
        }
        w->walk.talk_target = 1;
        break;
    case 1:
        off = AngleDistance(w->walk.talk_angle, w->walk.heading);
        much = ABS(off);
        if (much < TURN_STEP) {
            off = much;
            if (w->walk.moved_through) {
                over = 1;
            } else {
                w->walk.talk_target = 2;
            }
            if (w->movement == 2 || w->movement == 0x1D) {
                w->movement = 0;
                if (w->act == OWN_MOVES_ACT) {
                    w->movement = 0x21;
                }
            }
        } else {
            off = TURN_STEP;
        }
        if (w->walk.turns_down) {
            off *= -1;
        }
        w->walk.talk_angle += off;
        if ((w->movement == 1 || w->movement == 0x22) && w->walk.moved_through) {
            if (w->act == OWN_MOVES_ACT) {
                w->movement = 0x21;
            } else {
                w->movement = 0;
            }
        }
        break;
    case 2:
        if (w->walk.moved_through) {
            over = 1;
        }
        break;
    }
    if (over) {
        scene->talk = 0;
        w->walk.angle = w->walk.heading;
        w->movement = w->before_talk;
        w->state = w->state_before_talk;
    }
}

/*
 * @routine 8002B4B8 AngleDistance
 * WHAT IT DOES: Tells how far one angle is from another, the short way round.
 * HOW: Takes the difference in the circle; more than half of it becomes a number below 0.
 * Entry: the angle now, the angle to reach. Exit: -0xFFF to 0x1000.
 */
s16 AngleDistance(s16 from, s16 to) {
    s16 off;

    from &= CIRCLE - 1;
    to &= CIRCLE - 1;
    off = (to - from) & (CIRCLE - 1);
    if (off > HALF) {
        off |= 0xE000;
    }
    return off;
}

/*
 * @routine 8002B4E4 TownPersonOwnWords
 * WHAT IT DOES: Gives two persons other words and movements in one act each.
 * HOW: The fifth person in act 5 and the fourth in act 8: starts the list over with their own and plays another voice.
 * Entry: the person. Exit: nothing.
 */
void TownPersonOwnWords(Townsperson *w) {
    if (w->who == 4) {
        if (w->act == 5) {
            w->movements = town_act_5_movements;
            w->movement = *w->movements;
            w->walk.moved_through = 0;
            w->movements++;
            ChannelPlayFullLowEcho(0xBE, 1);
        }
    }
    if (w->who == 3) {
        if (w->act == 8) {
            w->movements = town_act_8_movements;
            w->movement = *w->movements;
            w->walk.moved_through = 0;
            w->movements++;
            ChannelPlayFullLowEcho(0xAA, 1);
        }
    }
}
