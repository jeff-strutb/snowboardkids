/* Talking to the people in the town: the walker turns to them, and his figure
 * makes the movements that go with what is said. */
#include "sbk2.h"
#include "town.h"

#define ABS(v) ((v) < 0 ? -(v) : (v))
#define FULL_TURN 0x2000
#define NEAR 0x380000  /* from here on he can be spoken to */
#define PRESSED_A 0x8000
#define SCRIPT_END 0xFFFF
#define MOVES_WITH_ONE 7
#define MOVES_WITH_TWO 8

/* The upper half of Town.talk; the lower is what the person's own task says. */
enum {
    TALK_FACE = 1, TALK_TURN = 2, TALK_READY = 3, TALK_MOVES = 4, TALK_OVER = 5, TALK_WAIT = 6
};
enum { TALK_BEGUN = 0x11, TALK_SPOKEN = 5 };

/* what Town.motion holds */
enum { MOTION_STAND = 0, MOTION_TURN = 1, MOTION_WALK = 2 };

TASK_FITS(TownWalk);

extern s32 pads_pressed[4]; /* the buttons newly pressed */
extern u16 town_person_talk[][MOVES_WITH_ONE]; /* what each person says */
extern u16 town_chapter_moves[];
extern u16 *town_person_moves[][MOVES_WITH_ONE];
extern u16 *town_pair_moves[];
extern u16 town_pair_talk[][MOVES_WITH_TWO];
extern u16 town_chapter_talk[];
extern u8 town_chapter_looks[];

/*
 * @routine 80036C20 TownTalkBegins
 * WHAT IT DOES: Says whether the walker begins to talk to someone, and to whom.
 * HOW: He does when he is near one of the people and A is pressed. Nobody is spoken to while the town
 *      forbids it.
 * Entry: the walker. Exit: 0 for nobody, 1 or 2 for the nearer person.
 */
u8 TownTalkBegins(TownWalk *walk) {
    Town *town;
    s32 away[2];
    s32 i;

    town = SceneMemory();
    if (town->person_count == 0 || town->heedless == 1 || town->person_gone == 1) {
        return 0;
    }
    away[1] = 0x1000000;
    if (town->talk == 0) {
        for (i = 0; i < town->person_count; i++) {
            away[i] = LengthFlat(town->person_x[i] - walk->orbit.t.x, town->person_z[i] - walk->orbit.t.z);
            if (away[i] < NEAR && (pads_pressed[0] & PRESSED_A)) {
                town->talk = TALK_BEGUN;
            }
        }
    }
    if (town->talk != TALK_BEGUN) {
        return 0;
    }
    if (away[0] < away[1]) {
        return 1;
    }
    return 2;
}

/*
 * @routine 80036D54 TownTalkRun
 * WHAT IT DOES: Runs the walker while he talks.
 * HOW: He turns to the person, or to the middle between two, at once by half a turn when they are nearly
 *      behind him and then by a 64th of a turn a step. When the person has begun to speak he makes the
 *      movements of a list that goes with his rider and the person. After it he walks on. All this is settled
 *      once a step; each tick has its part of the turning.
 * Entry: the walker. Exit: nothing.
 */
void TownTalkRun(TownWalk *walk) {
    Town *town;
    Xform figure;
    s32 phase;
    s32 x;
    s32 z;
    s32 away;
    s16 facing;
    s16 toward;
    s16 step;
    u16 move;

    town = SceneMemory();
    if (TickWhole()) {
        phase = town->talk >> 4;
        walk->turn_step = 0;
        town->talk &= 15;
        switch (phase) {
        case TALK_FACE:
            if (town->person_count == 2) {
                x = (town->person_x[0] + town->person_x[1]) / 2;
                z = (town->person_z[0] + town->person_z[1]) / 2;
            } else {
                x = town->person_x[0];
                z = town->person_z[0];
            }
            facing = (walk->face + walk->turn) & (FULL_TURN - 1);
            toward = DirectionBetween(x, z, walk->orbit.t.x, walk->orbit.t.z);
            step = AngleDistance(facing, toward);
            if (step < 0) {
                walk->turns_back = 1;
            } else {
                walk->turns_back = 0;
            }
            away = ABS(step);
            if (away > 0xAAA) {
                facing = (walk->face + walk->turn + FULL_TURN / 2) & (FULL_TURN - 1);
                town->motion = MOTION_TURN;
                town->motion_done = 0;
                step = AngleDistance(facing, toward);
                if (step < 0) {
                    walk->turns_back = 1;
                } else {
                    walk->turns_back = 0;
                }
                walk->face = (walk->face + FULL_TURN / 2) & (FULL_TURN - 1);
            } else {
                if (away < 0x2AA) {
                    town->motion = MOTION_STAND;
                } else {
                    town->motion = MOTION_WALK;
                }
                town->motion_done = 1;
            }
            walk->want = (walk->face + step) & (FULL_TURN - 1);
            TurnY(&walk->body, walk->face & (FULL_TURN - 1));
            TurnY(&walk->orbit, walk->turn);
            XformJoin(&walk->body, &walk->orbit, &figure);
            town->figure = figure;
            phase = TALK_TURN;
            break;
        case TALK_TURN:
            step = AngleDistance(walk->face, walk->want);
            away = ABS(step);
            if (away < 0x80) {
                step = away;
                town->motion = MOTION_STAND;
                phase = TALK_READY;
            } else {
                step = 0x80;
            }
            if (walk->turns_back) {
                step *= -1;
            }
            if (town->motion == MOTION_TURN && town->motion_done) {
                town->motion = MOTION_STAND;
            }
            walk->turn_step = step;
            break;
        case TALK_READY:
            if (town->talk == TALK_SPOKEN) {
                if (town->person_count == 1) {
                    walk->moves = town_person_moves[session->riders[0]][town->person];
                    ChannelPlayFullLowEcho(town_person_talk[session->riders[0]][town->person], 0);
                } else {
                    walk->moves = town_pair_moves[town->duo];
                    ChannelPlayFullLowEcho(town_pair_talk[session->riders[0]][town->duo], 0);
                }
                TownTalkSpecialLine(walk);
                town->motion = *walk->moves;
                walk->moves++;
                town->motion_done = 0;
                if (town->motion == MOTION_STAND && town->person_count == 2) {
                    phase = TALK_WAIT;
                    town->timer = 0;
                } else {
                    phase = TALK_MOVES;
                }
            } else if (town->motion == MOTION_TURN && town->motion_done) {
                town->motion = MOTION_STAND;
            }
            break;
        case TALK_MOVES:
            if (town->motion_done) {
                town->motion_done = 0;
                move = *walk->moves;
                if (move == SCRIPT_END) {
                    if (town->motion == MOTION_STAND) {
                        phase = TALK_WAIT;
                        town->timer = 0;
                    } else {
                        phase = TALK_OVER;
                        town->motion = MOTION_STAND;
                    }
                } else {
                    town->motion = move;
                    walk->moves++;
                }
            }
            break;
        case TALK_OVER:
            phase = 0;
            town->look = 0xFF;
            TaskSetStep(TownWalkUpdate);
            break;
        case TALK_WAIT:
            town->timer++;
            if (town->timer == 20) {
                town->timer = 0;
                phase = TALK_OVER;
            }
            break;
        }
        town->talk |= phase << 4;
        if (town->person_gone == 1) {
            town->talk = 0;
            TaskSetStep(TownWalkUpdate);
        }
    }
    if (walk->turn_step != 0) {
        walk->face += TickPart(walk->turn_step);
        TurnY(&walk->body, walk->face & (FULL_TURN - 1));
        TurnY(&walk->orbit, walk->turn);
        XformJoin(&walk->body, &walk->orbit, &figure);
        town->figure = figure;
    }
}

/*
 * @routine 800371CC TownTalkSpecialLine
 * WHAT IT DOES: Changes what is said and done in one case: person 3 with line 8.
 * HOW: Puts another list of movements, another sound and another look in place.
 * Entry: the walker. Exit: nothing.
 */
void TownTalkSpecialLine(TownWalk *walk) {
    Town *town;

    town = SceneMemory();
    if (town->person == 3 && town->person_act == 8) {
        walk->moves = town_chapter_moves;
        ChannelPlayFullLowEcho(town_chapter_talk[session->riders[0]], 0);
        town->look = town_chapter_looks[session->riders[0]];
    }
}
