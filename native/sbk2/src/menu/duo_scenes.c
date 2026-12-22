/* The scenes the two riders in the town play: eight pairs of
 * routines, one that sets a scene up and one that runs it. How the riders are
 * made and what they do when the player talks to them is in duo_riders.c. */
#include "sbk2.h"
#include "town.h"

#define FIX(n) ((n) * 0x10000)
#define ABS(x) __builtin_abs(x)
#define RIDER_THREE 3   /* the rider whom two of them talk to in another way */
#define TALK_BEGINS 0x11
#define MARK_KIND 2     /* the kind of the marks' tasks */
#define MARK_ROOM 0x14  /* it is full: none is there */

/* a mark that stands over rider i of d for a number of steps, -1 for good */
#define MARK(i, mark, frames, unk6, unk8, turn) \
    PuffMake(d->riders[i].model, 0, mark, frames, &d->riders[i].mark_place, FIX(1), unk6, 2, unk8, turn)

/* Townsperson.state in scene 5 */
enum { STEP_WAIT = 0x62, STEP_ON = 0x63 };

/* Townsperson.state in scene 6 */
enum {
    MATCH_BEGIN = 0, MATCH_PLAY = 1, MATCH_STOP = 2, MATCH_LOOK = 3, MATCH_TURN = 4, MATCH_CHEER = 5,
    MATCH_WON = 6, MATCH_LOSE = 7, MATCH_LOST = 8, MATCH_OVER = 9
};

extern u16 frame_counter;          /* counts steps */
extern const s16 duo_rider_values[];        /* a value for each rider */
extern const u8 duo_turns_to_player[];         /* does the rider turn for the talk: two for each scene */
extern const s8 duo_talk_faces[];         /* its face in the talk, likewise */

/*
 * @routine 8002C8C0 DuoSameStart
 * WHAT IT DOES: Starts scene 0: both do the same movement, the first with a mark over the head.
 * HOW: Places the models, makes a mark over each and tells the town where they stand.
 * Entry: the task. Exit: nothing.
 */
void DuoSameStart(Duo *d) {
    Vec3i spot;
    Town *m;
    s32 i;

    m = SceneMemory();
    spot.x = spot.z = 0;
    spot.y = FIX(0x2C);
    for (i = 0; i < d->count; i++) {
        d->riders[i].walk.at = identity_matrix;
        d->riders[i].rounds = 0;
        if (i == 0) {
            d->riders[0].walk.at.t.x = FIX(-6);
            d->riders[0].walk.at.t.z = FIX(-0x4A);
            ActorSetFace(d->riders[0].model, 1);
        } else {
            d->riders[1].walk.at.t.x = FIX(0x1A);
            d->riders[1].walk.at.t.z = FIX(-0x4A);
            ActorSetFace(d->riders[1].model, 1);
        }
        d->riders[i].movement = 0x19;
        d->riders[i].shown = d->riders[i].movement;
        d->riders[i].walk.angle = i * 0x1000 + 0x800;
        d->riders[i].walk.heading = d->riders[i].walk.angle;
        TurnY(&d->riders[i].walk.at, d->riders[i].walk.angle);
        d->riders[i].mark_place = spot;
        if (i != 0) {
            d->riders[i].mark_place.x += FIX(3);
        } else {
            d->riders[0].mark_place.x += FIX(-6);
        }
        MARK(i, 0x29, -1, 0, 0, 0);
        TownPersonFirstFrame(&d->riders[i]);
        m->person_x[i] = d->riders[i].walk.at.t.x;
        m->person_z[i] = d->riders[i].walk.at.t.z;
        m->person_radius[i] = duo_rider_values[d->riders[i].who];
    }
    TaskSetStep(DuoSameRun);
}

/*
 * @routine 8002CA8C DuoSameRun
 * WHAT IT DOES: Runs scene 0 until the player talks to them.
 * HOW: Each goes on to the second movement when the first has come round once.
 * Entry: the task. Exit: the places, for the town.
 */
void DuoSameRun(Duo *d) {
    Town *m;
    s32 i;

    m = SceneMemory();
    for (i = 0; i < d->count; i++) {
        if (TickWhole()) {
            switch (d->riders[i].movement) {
            case 0x19:
                if (d->riders[i].rounds != 0) {
                    d->riders[i].movement = 0x1A;
                }
                break;
            case 0x1A:
                d->riders[i].rounds = 0;
                break;
            }
        }
        TownPersonShow(&d->riders[i]);
        m->person_x[i] = d->riders[i].walk.at.t.x;
        m->person_z[i] = d->riders[i].walk.at.t.z;
    }
    if (m->talk == TALK_BEGINS && TickLast()) {
        DuoStopForTalk(d);
        d->resume = DuoSameRun;
        TaskSetStep(DuoTalkRun);
    }
}

/*
 * @routine 8002CB88 DuoChatStart
 * WHAT IT DOES: Starts scene 1: the two talk to each other.
 * HOW: Places the models and sets a first wait of 40 steps and up.
 * Entry: the task. Exit: nothing.
 */
void DuoChatStart(Duo *d) {
    Vec3i spot;
    Town *m;
    s32 i;

    m = SceneMemory();
    spot.x = spot.z = 0;
    spot.y = FIX(0x28);
    for (i = 0; i < d->count; i++) {
        d->riders[i].walk.at = identity_matrix;
        d->riders[i].rounds = 0;
        d->timers[i] = 0;
        if (i == 0) {
            d->riders[0].walk.at.t.x = FIX(-0xC);
            d->riders[0].walk.at.t.z = FIX(-0x48);
        } else {
            d->riders[1].walk.at.t.x = FIX(0x18);
            d->riders[1].walk.at.t.z = FIX(-0x48);
        }
        d->riders[i].movement = 0x13;
        d->riders[i].shown = d->riders[i].movement;
        d->riders[i].walk.angle = i * 0x1000 + 0x800;
        d->riders[i].walk.heading = d->riders[i].walk.angle;
        TurnY(&d->riders[i].walk.at, d->riders[i].walk.angle);
        d->riders[i].mark_place = spot;
        if (i == 0) {
            d->riders[0].mark_place.x += FIX(-9);
            d->riders[0].mark_place.y = FIX(0x29);
        } else {
            d->riders[i].mark_place.x += FIX(6);
            d->riders[i].mark_place.y = FIX(0x24);
        }
        TownPersonFirstFrame(&d->riders[i]);
        m->person_x[i] = d->riders[i].walk.at.t.x;
        m->person_z[i] = d->riders[i].walk.at.t.z;
        m->person_radius[i] = duo_rider_values[d->riders[i].who];
    }
    d->timers[0] = (RandomNextSecond() & 0x1F) + 0x28;
    TaskSetStep(DuoChatRun);
}

/*
 * @routine 8002CD3C DuoChatRun
 * WHAT IT DOES: Runs scene 1: now and then the first says something, or both do, until the player talks to them.
 * HOW: Two timers of random length take turns: a pause, then the time a mark stands over the head.
 * Entry: the task. Exit: the places, for the town.
 */
void DuoChatRun(Duo *d) {
    Town *m;
    s32 i;
    u8 more;

    m = SceneMemory();
    for (i = 0; i < d->count; i++) {
        if (TickWhole()) {
            switch (d->riders[i].movement) {
            case 0x13:
                if (d->riders[i].rounds != 0) {
                    d->riders[i].movement = 0x14;
                }
                break;
            case 0x14:
                d->riders[i].rounds = 0;
                break;
            }
        }
        TownPersonShow(&d->riders[i]);
        m->person_x[i] = d->riders[i].walk.at.t.x;
        m->person_z[i] = d->riders[i].walk.at.t.z;
    }
    if (TickWhole()) {
        if (d->timers[0] != 0) {
            d->timers[0]--;
            if (d->timers[0] == 0) {
                more = RandomNextSecond() & 0x1F;
                d->timers[1] = more + 0x18;
                if (frame_counter & 1) {
                    d->riders[0].mark_place.y = FIX(0x29);
                    MARK(0, 8, d->timers[1] - 4, 0, 0, 0);
                } else {
                    d->timers[1] = more + 0x2C;
                    d->riders[0].mark_place.y = FIX(0x29);
                    MARK(0, 0x3E, d->timers[1] - 4, 0, 0, 0x400);
                    MARK(1, 0x3E, d->timers[1], 0, 0, 0x1F00);
                }
            }
        } else {
            d->timers[1]--;
            if (d->timers[1] == 0) {
                d->timers[0] = (RandomNextSecond() & 0x1F) + 0x28;
            }
        }
    }
    if (m->talk == TALK_BEGINS && TickLast()) {
        DuoStopForTalk(d);
        d->resume = DuoChatRun;
        m->mark_ends = 1;
        d->timers[0] = (RandomNextSecond() & 0x1F) + 0x28;
        d->timers[1] = 0;
        TaskSetStep(DuoTalkRun);
    }
}

/*
 * @routine 8002CFAC DuoShowStart
 * WHAT IT DOES: Starts scene 2: the second one shows the first something.
 * HOW: Places the models; the second has a face and a body part of its own.
 * Entry: the task. Exit: nothing.
 */
void DuoShowStart(Duo *d) {
    Vec3i spot;
    Town *m;
    s32 i;

    m = SceneMemory();
    d->step = 0;
    d->riders[0].timer = 0;
    spot.x = spot.z = 0;
    spot.y = FIX(0x2C);
    for (i = 0; i < d->count; i++) {
        d->riders[i].walk.at = identity_matrix;
        d->riders[i].rounds = 0;
        if (i == 0) {
            d->riders[0].walk.at.t.x = FIX(-0xB);
            d->riders[0].walk.at.t.z = FIX(-0x4D);
            d->riders[0].movement = 0;
            d->riders[0].mark_place = spot;
            ActorSetFace(d->riders[0].model, -1);
        } else {
            d->riders[1].walk.at.t.x = FIX(0x1B);
            d->riders[1].walk.at.t.z = FIX(-0x4D);
            d->riders[1].movement = 0x1B;
            d->riders[1].mark_place = spot;
            ActorShowHeld(d->riders[1].model, 1);
            ActorSetFace(d->riders[1].model, 4);
        }
        d->riders[i].shown = d->riders[i].movement;
        d->riders[i].walk.angle = i * 0x1000 + 0x800;
        d->riders[i].walk.heading = d->riders[i].walk.angle;
        TurnY(&d->riders[i].walk.at, d->riders[i].walk.angle);
        TownPersonFirstFrame(&d->riders[i]);
        m->person_x[i] = d->riders[i].walk.at.t.x;
        m->person_z[i] = d->riders[i].walk.at.t.z;
        m->person_radius[i] = duo_rider_values[d->riders[i].who];
    }
    TaskSetStep(DuoShowRun);
}

/*
 * @routine 8002D140 DuoShowRun
 * WHAT IT DOES: Runs scene 2, five steps from the showing to both in the same mood, until the player talks to them.
 * HOW: Steps go by time or by the end of the second one's movement; the last makes a mark again whenever there is room for one of them.
 * Entry: the task. Exit: the places, for the town.
 */
void DuoShowRun(Duo *d) {
    Town *m;
    s32 i;

    m = SceneMemory();
    if (TickWhole()) {
        switch (d->step) {
        case 0:
            d->riders[0].timer++;
            if (d->riders[0].timer == 0x3C) {
                d->step = 1;
                d->riders[0].timer = 0;
                d->riders[1].movement = 0x1C;
                ActorSetFace(d->riders[1].model, 3);
                MARK(0, 6, 0xF, 0, 0, 0);
                MARK(1, 6, 0xF, 0, 0, 0);
            }
            break;
        case 1:
            if (d->riders[1].rounds != 0) {
                d->riders[1].rounds = -1;
                d->step = 2;
            }
            break;
        case 2:
            d->riders[0].timer++;
            if (d->riders[0].timer == 0x14) {
                d->riders[1].rounds = 0;
                d->riders[1].movement = 0x1E;
                ActorSetFace(d->riders[1].model, 2);
                d->riders[0].movement = 0x17;
                ActorSetFace(d->riders[0].model, 2);
                d->step = 3;
                d->riders[0].timer = 0;
            }
            break;
        case 3:
            if (d->riders[1].rounds != 0) {
                d->riders[1].movement = 0x1F;
                d->riders[0].movement = 0x18;
                d->step = 4;
            }
            break;
        case 4:
            d->riders[0].rounds = 0;
            d->riders[1].rounds = 0;
            if (TaskRoom(MARK_KIND) == MARK_ROOM) {
                d->riders[0].mark_place.x = FIX(-7);
                d->riders[0].mark_place.y = FIX(0x22);
                MARK(0, 0x24, -1, 1, 1, 0);
                d->riders[1].mark_place.x = FIX(9);
                d->riders[1].mark_place.y = FIX(0x26);
                MARK(1, 0x24, -1, 0, 0, 0);
            } else if (TaskRoom(MARK_KIND) == MARK_ROOM - 1) {
                d->riders[0].mark_place.x = FIX(-7);
                d->riders[0].mark_place.y = FIX(0x22);
                MARK(0, 0x24, -1, 1, 1, 0);
            }
            break;
        }
    }
    for (i = 0; i < 2; i++) {
        TownPersonShow(&d->riders[i]);
        m->person_x[i] = d->riders[i].walk.at.t.x;
        m->person_z[i] = d->riders[i].walk.at.t.z;
    }
    if (m->talk == TALK_BEGINS && TickLast()) {
        if (d->step == 4) {
            m->mark_ends = 2;
        } else {
            m->mark_ends = 1;
        }
        DuoStopForTalk(d);
        d->resume = DuoShowRun;
        TaskSetStep(DuoTalkRun);
    }
}

/*
 * @routine 8002D46C DuoMarksStart
 * WHAT IT DOES: Starts scene 3: the two stand with a mark over each head.
 * HOW: Places the models, each with its own movement, face and mark.
 * Entry: the task. Exit: nothing.
 */
void DuoMarksStart(Duo *d) {
    Town *m;
    s32 i;

    m = SceneMemory();
    for (i = 0; i < d->count; i++) {
        d->riders[i].walk.at = identity_matrix;
        d->riders[i].rounds = 0;
        d->timers[i] = 0;
        if (i == 0) {
            d->riders[0].walk.at.t.x = FIX(-8);
            d->riders[0].walk.at.t.z = FIX(-0x4E);
            ActorSetFace(d->riders[0].model, 1);
            d->riders[0].movement = 0x11;
            d->riders[0].state = 0;
            d->riders[0].mark_place.x = 0;
            d->riders[0].mark_place.y = FIX(0x26);
            d->riders[0].mark_place.z = 0;
            MARK(0, 0x29, -1, 0, 0, 0);
        } else {
            d->riders[1].walk.at.t.x = FIX(0x1C);
            d->riders[1].walk.at.t.z = FIX(-0x4E);
            ActorSetFace(d->riders[1].model, 2);
            d->riders[1].movement = 0x1E;
            d->riders[1].state = 1;
            d->riders[1].mark_place.x = FIX(4);
            d->riders[1].mark_place.y = FIX(0x28);
            d->riders[1].mark_place.z = 0;
            MARK(1, 0x24, -1, 0, 0, 0);
        }
        d->riders[i].shown = d->riders[i].movement;
        d->riders[i].walk.angle = i * 0x1000 + 0x800;
        d->riders[i].walk.heading = d->riders[i].walk.angle;
        TurnY(&d->riders[i].walk.at, d->riders[i].walk.angle);
        TownPersonFirstFrame(&d->riders[i]);
        m->person_x[i] = d->riders[i].walk.at.t.x;
        m->person_z[i] = d->riders[i].walk.at.t.z;
        m->person_radius[i] = duo_rider_values[d->riders[i].who];
    }
    TaskSetStep(DuoMarksRun);
}

/*
 * @routine 8002D668 DuoMarksRun
 * WHAT IT DOES: Runs scene 3 until the player talks to them.
 * HOW: Each goes on to a second movement; then the marks are made again when there is room for all of them.
 * Entry: the task. Exit: the places, for the town.
 */
void DuoMarksRun(Duo *d) {
    Town *m;
    s32 i;

    m = SceneMemory();
    for (i = 0; i < d->count; i++) {
        if (TickWhole()) {
            switch (d->riders[i].state) {
            case 0:
            case 1:
                if (d->riders[i].rounds != 0) {
                    if (i == 0) {
                        d->riders[0].movement = 0x12;
                        d->riders[0].state = 2;
                    } else {
                        d->riders[1].movement = 0x1F;
                        d->riders[1].state = 3;
                    }
                }
                break;
            case 2:
            case 3:
                d->riders[i].rounds = 0;
                if (TaskRoom(MARK_KIND) == MARK_ROOM) {
                    MARK(0, 0x29, -1, 0, 0, 0);
                    MARK(1, 0x24, -1, 0, 0, 0);
                }
                break;
            }
        }
        TownPersonShow(&d->riders[i]);
        m->person_x[i] = d->riders[i].walk.at.t.x;
        m->person_z[i] = d->riders[i].walk.at.t.z;
    }
    if (m->talk == TALK_BEGINS && TickLast()) {
        m->mark_ends = 1;
        d->timers[0] = 1;
        d->timers[1] = 1;
        DuoStopForTalk(d);
        d->resume = DuoMarksRun;
        TaskSetStep(DuoTalkRun);
    }
}

/*
 * @routine 8002D814 DuoRaceStart
 * WHAT IT DOES: Starts scene 4: the two run round the square in circles, one after the other.
 * HOW: Both start at one angle on circles of their own size, 0x5200 and 0x4400, and look along them.
 * Entry: the task. Exit: nothing.
 */
void DuoRaceStart(Duo *d) {
    Xform lean;
    Xform round;
    Vec3i spot;
    Town *m;
    s32 i;
    s32 radius;
    s16 angle;

    m = SceneMemory();
    spot.x = FIX(-3);
    spot.z = 0;
    spot.y = FIX(0x24);
    for (i = 0; i < d->count; i++) {
        round = identity_matrix;
        lean = round;
        d->riders[i].walk.at = lean;
        angle = 0xB98;
        if (i == 1) {
            radius = 0x4400;
            d->riders[1].timer = 0x22;
        } else {
            radius = 0x5200;
            d->riders[i].timer = 0x1A;
        }
        d->timers[i] = 0;
        d->riders[i].walk.at.t.x = (Sine(angle) * -radius / 0x2000) << 8;
        d->riders[i].walk.at.t.z = (Cosine(angle) * -radius / 0x2000) << 8;
        d->riders[i].state = 0;
        d->riders[i].mark_place = spot;
        d->riders[i].movement = 9;
        d->riders[i].shown = d->riders[i].movement;
        d->riders[i].walk.angle = 0x800;
        d->riders[i].walk.heading = d->riders[i].walk.angle;
        round.t = d->riders[i].walk.at.t;
        TurnY(&lean, d->riders[i].walk.angle);
        angle = DirectionOfLine(round.t.x, round.t.z);
        TurnY(&round, angle);
        XformJoin(&lean, &round, &d->riders[i].walk.at);
        TownPersonFirstFrame(&d->riders[i]);
        m->person_x[i] = d->riders[i].walk.at.t.x;
        m->person_z[i] = d->riders[i].walk.at.t.z;
        m->person_radius[i] = duo_rider_values[d->riders[i].who];
    }
    TaskSetStep(DuoRaceRun);
}

/*
 * Has one of the two go on round the square: the place moves a quarter turned to its middle,
 * by the speed over the radius. How far is settled for a whole step.
 */
static void DuoCircle(Duo *d, s32 i, s16 speed, s32 radius) {
    Vec3i *move;
    Vec3i *at;

    move = &d->moves[i];
    at = &d->riders[i].walk.at.t;
    if (TickWhole()) {
        move->x = (speed * (at->z >> 8) / radius) << 12;
        move->z = (-speed * (at->x >> 8) / radius) << 12;
    }
    at->x += TickPart(move->x);
    at->z += TickPart(move->z);
}

/*
 * Turns one of the two to look along the circle, shows it and tells the town where it is.
 * Gives the angle it stands at.
 */
static s16 DuoCircleShow(Duo *d, s32 i) {
    Townsperson *rider;
    Town *m;
    Xform lean;
    Xform round;
    s16 angle;

    m = SceneMemory();
    rider = &d->riders[i];
    lean = identity_matrix;
    TurnY(&lean, rider->walk.angle);
    angle = DirectionOfLine(rider->walk.at.t.x, rider->walk.at.t.z);
    TurnY(&round, angle);
    round.t = rider->walk.at.t;
    XformJoin(&lean, &round, &rider->walk.at);
    TownPersonShow(rider);
    m->person_x[i] = rider->walk.at.t.x;
    m->person_z[i] = rider->walk.at.t.z;
    return angle;
}

/*
 * @routine 8002DA54 DuoRaceRun
 * WHAT IT DOES: Runs scene 4: the two race round until they have left the picture, then the task ends.
 * HOW: Each goes round its circle. Whoever is too far behind gets a mark and becomes 16 faster than the other.
 * Entry: the task. Exit: the places, for the town.
 */
void DuoRaceRun(Duo *d) {
    s32 i;
    s16 angle;
    s16 other;
    u8 gone;

    gone = 0;
    if (d->timers[1] != 0 && TickWhole()) {
        d->timers[1]++;
        if (d->timers[1] == 0x1E) {
            SoundOnceFullLowEcho(0xC9);
            d->timers[1] = 0;
        }
    }
    for (i = 0; i < d->count; i++) {
        if (d->riders[i].state == 1) {
            gone++;
            /* the last marks go by where the riders stand: the original gave the riders back before them */
            if (gone == 2 && TaskRoom(MARK_KIND) == MARK_ROOM) {
                TaskEnd();
            }
            continue;
        }
        DuoCircle(d, i, -d->riders[i].timer, i == 0 ? 0x5200 : 0x4400);
        angle = DuoCircleShow(d, i);
        if (angle > 0x1000 && angle < 0x1469 && TickLast()) {
            d->riders[i].state = 1;
        }
    }
    if (gone != 2 && TickLast()) {
        angle = DirectionOfLine(d->riders[0].walk.at.t.x, d->riders[0].walk.at.t.z);
        other = DirectionOfLine(d->riders[1].walk.at.t.x, d->riders[1].walk.at.t.z);
        if (angle > 0x1000) {
            angle -= 0x2000;
        }
        if (other > 0x1000) {
            other -= 0x2000;
        }
        if (ABS(angle - other) > 0x108) {
            if (angle > other) {
                MARK(0, 0x24, 0x14, 1, 0, 0);
                d->riders[0].timer = d->riders[1].timer + 0x10;
                d->timers[0]++;
                if (d->timers[0] == 1) {
                    d->timers[1] = 1;
                    SoundOnceFullLowEcho(0x9B);
                }
            } else {
                d->riders[1].timer = d->riders[0].timer + 0x10;
                MARK(1, 0x24, 0x14, 1, 0, 0);
            }
        }
    }
}

/*
 * @routine 8002DE44 DuoNoticeStart
 * WHAT IT DOES: Starts scene 5: the second one comes to notice the first.
 * HOW: Places the models, both facing one way, each with a mark.
 * Entry: the task. Exit: nothing.
 */
void DuoNoticeStart(Duo *d) {
    Town *m;
    s32 i;

    m = SceneMemory();
    for (i = 0; i < d->count; i++) {
        d->riders[i].walk.at = identity_matrix;
        d->riders[i].rounds = 0;
        if (i == 0) {
            d->riders[0].walk.at.t.x = FIX(-4);
            d->riders[0].walk.at.t.z = FIX(-0x44);
            ActorSetFace(d->riders[0].model, 4);
            d->riders[0].movement = 0x11;
            d->riders[0].state = STEP_ON;
            d->riders[0].mark_place.x = FIX(-4);
            d->riders[0].mark_place.y = FIX(0x1D);
            d->riders[0].mark_place.z = 0;
            MARK(0, 0x2F, -1, 0, 0, 0);
        } else {
            d->riders[1].walk.at.t.x = FIX(0x20);
            d->riders[1].walk.at.t.z = FIX(-0x44);
            d->riders[1].movement = 0;
            d->riders[1].state = STEP_WAIT;
            d->riders[1].timer = 0;
            d->riders[1].mark_place.x = 0;
            d->riders[1].mark_place.y = FIX(0x26);
            d->riders[1].mark_place.z = 0;
            MARK(1, 7, 0x2D, 0, 0, 0);
        }
        d->riders[i].shown = d->riders[i].movement;
        d->riders[i].walk.angle = 0x1800;
        d->riders[i].walk.heading = d->riders[i].walk.angle;
        TurnY(&d->riders[i].walk.at, d->riders[i].walk.angle);
        TownPersonFirstFrame(&d->riders[i]);
        m->person_x[i] = d->riders[i].walk.at.t.x;
        m->person_z[i] = d->riders[i].walk.at.t.z;
        m->person_radius[i] = duo_rider_values[d->riders[i].who];
    }
    TaskSetStep(DuoNoticeRun);
}

/*
 * @routine 8002E024 DuoNoticeRun
 * WHAT IT DOES: Runs scene 5 until the player talks to them.
 * HOW: The second one stands for 45 steps, then joins the first in its movement.
 * Entry: the task. Exit: the places, for the town.
 */
void DuoNoticeRun(Duo *d) {
    Town *m;
    s32 i;

    m = SceneMemory();
    if (TickWhole()) {
        switch (d->riders[1].state) {
        case STEP_WAIT:
            d->riders[1].timer++;
            if (d->riders[1].timer == 0x2D) {
                d->riders[1].movement = 0x10;
                d->riders[1].timer = 0;
                d->riders[1].state = 1;
            }
            break;
        case 1:
            if (d->riders[1].rounds != 0) {
                d->riders[1].movement = 0x11;
                d->riders[1].state = STEP_ON;
            }
            break;
        case STEP_ON:
            d->riders[0].rounds = 0;
            d->riders[1].rounds = 0;
            break;
        }
    }
    for (i = 0; i < d->count; i++) {
        TownPersonShow(&d->riders[i]);
        m->person_x[i] = d->riders[i].walk.at.t.x;
        m->person_z[i] = d->riders[i].walk.at.t.z;
    }
    if (m->talk == TALK_BEGINS && TickLast()) {
        DuoStopForTalk(d);
        d->resume = DuoNoticeRun;
        TaskSetStep(DuoTalkRun);
    }
}

/*
 * @routine 8002E170 DuoGameStart
 * WHAT IT DOES: Starts scene 6: the two take turns at a game.
 * HOW: Places the models; the second one has the first turn.
 * Entry: the task. Exit: nothing.
 */
void DuoGameStart(Duo *d) {
    Town *m;
    s32 i;

    m = SceneMemory();
    d->step = 0;
    for (i = 0; i < d->count; i++) {
        d->riders[i].walk.at = identity_matrix;
        d->riders[i].rounds = 0;
        d->riders[i].timer = 0;
        if (i == 0) {
            d->riders[0].walk.at.t.x = FIX(-6);
            d->riders[0].walk.at.t.z = FIX(-0x4E);
            d->riders[0].movement = 0;
            d->riders[0].state = MATCH_LOOK;
        } else {
            d->riders[1].walk.at.t.x = FIX(0x1E);
            d->riders[1].walk.at.t.z = FIX(-0x4E);
            d->riders[1].movement = 0x13;
            d->riders[1].state = MATCH_BEGIN;
        }
        d->riders[i].mark_place.x = d->riders[i].mark_place.z = 0;
        if (i == 0) {
            d->riders[0].mark_place.x += FIX(-9);
            d->riders[0].mark_place.y = FIX(0x29);
        } else {
            d->riders[i].mark_place.x += FIX(6);
            d->riders[i].mark_place.y = FIX(0x29);
        }
        d->riders[i].shown = d->riders[i].movement;
        d->riders[i].walk.angle = i * 0x1000 + 0x800;
        d->riders[i].walk.heading = d->riders[i].walk.angle;
        TurnY(&d->riders[i].walk.at, d->riders[i].walk.angle);
        TownPersonFirstFrame(&d->riders[i]);
        m->person_x[i] = d->riders[i].walk.at.t.x;
        m->person_z[i] = d->riders[i].walk.at.t.z;
        m->person_radius[i] = duo_rider_values[d->riders[i].who];
    }
    d->timers[0] = (RandomNextSecond() & 0x1F) + 0x28;
    d->timers[1] = 0;
    TaskSetStep(DuoGameRun);
}

/*
 * @routine 8002E314 DuoGameRun
 * WHAT IT DOES: Runs scene 6: turn after turn, then one of them has won, until the player talks to them.
 * HOW: Each has a step of its own; at the end of a turn it wakes the other, after two turns the game is over. Two timers of random length make them speak now and then.
 * Entry: the task. Exit: the places, for the town.
 */
void DuoGameRun(Duo *d) {
    Town *m;
    s32 i;
    u8 more;

    m = SceneMemory();
    for (i = 0; i < d->count; i++) {
        if (TickWhole()) {
            switch (d->riders[i].state) {
            case MATCH_BEGIN:
                if (d->riders[i].rounds != 0) {
                    d->riders[i].rounds = 0;
                    d->riders[i].movement = 0x14;
                    d->riders[i].state = MATCH_PLAY;
                }
                break;
            case MATCH_PLAY:
                d->riders[i].timer++;
                if (d->riders[i].timer >= 0x3C && d->riders[i].rounds != 0) {
                    d->riders[i].timer = 0;
                    d->riders[i].rounds = 0;
                    d->riders[i].movement = 0x15;
                    d->riders[i].state = MATCH_STOP;
                    if (d->step == 2) {
                        d->riders[0].state = MATCH_LOSE;
                        d->riders[0].movement = 0xA;
                    }
                }
                break;
            case MATCH_STOP:
                if (d->riders[i].rounds != 0) {
                    d->riders[i].rounds = 0;
                    if (d->step < 2) {
                        d->riders[d->step].state = MATCH_TURN;
                        d->riders[i].movement = 0;
                        d->riders[i].state = MATCH_LOOK;
                    } else {
                        d->riders[i].movement = 0x13;
                        d->riders[i].state = MATCH_CHEER;
                    }
                    d->step++;
                }
                break;
            case MATCH_LOOK:
                break;
            case MATCH_TURN:
                d->riders[i].state = MATCH_BEGIN;
                d->riders[i].timer = 0;
                d->riders[i].movement = 0x13;
                break;
            case MATCH_CHEER:
                if (d->riders[i].rounds != 0) {
                    d->riders[i].rounds = 0;
                    d->riders[i].movement = 0x14;
                    d->riders[i].state = MATCH_WON;
                }
                break;
            case MATCH_LOSE:
                if (d->riders[0].rounds != 0) {
                    d->riders[0].movement++;
                    if (d->riders[0].movement >= 0xD) {
                        d->riders[0].movement = 0;
                        d->riders[0].state = MATCH_LOST;
                    }
                }
                break;
            case MATCH_LOST:
                if (d->riders[1].state == MATCH_WON) {
                    d->riders[0].movement = 0x20;
                    d->riders[0].state = MATCH_OVER;
                }
                break;
            case MATCH_WON:
                d->riders[i].rounds = 0;
                break;
            case MATCH_OVER:
                d->riders[i].rounds = 0;
                break;
            }
        }
        TownPersonShow(&d->riders[i]);
        m->person_x[i] = d->riders[i].walk.at.t.x;
        m->person_z[i] = d->riders[i].walk.at.t.z;
    }
    if (TickWhole()) {
        if (d->timers[0] != 0) {
            d->timers[0]--;
            if (d->timers[0] == 0) {
                more = RandomNextSecond() & 0x1F;
                d->timers[1] = more + 0x1E;
                MARK(0, 0x3E, d->timers[1] - 4, 0, 0, 0x400);
                MARK(1, 0x3E, d->timers[1] - 4, 0, 0, 0x1F00);
            }
        } else if (d->timers[1] != 0) {
            d->timers[1]--;
            if (d->timers[1] == 0) {
                d->timers[0] = (RandomNextSecond() & 0x1F) + 0x2D;
            }
        }
    }
    if (m->talk == TALK_BEGINS && TickLast()) {
        DuoStopForTalk(d);
        m->mark_ends = 1;
        d->timers[0] = (RandomNextSecond() & 0x1F) + 0x28;
        d->timers[1] = 0;
        d->resume = DuoGameRun;
        TaskSetStep(DuoTalkRun);
    }
}

/*
 * @routine 8002E680 DuoCrossStart
 * WHAT IT DOES: Starts scene 7: the two cross the square on circles, each after a wait of its own.
 * HOW: As DuoRaceStart, but the angle is set once before the loop and then used again for the look, so the second one starts at the angle the first one looks in.
 * Entry: the task. Exit: nothing.
 */
void DuoCrossStart(Duo *d) {
    Xform lean;
    Xform round;
    Town *m;
    s32 i;
    s32 radius;
    s16 angle;

    m = SceneMemory();
    angle = 0xB98;
    for (i = 0; i < d->count; i++) {
        round = identity_matrix;
        lean = round;
        d->riders[i].walk.at = lean;
        if (i == 0) {
            radius = 0x5200;
            d->riders[0].movement = 9;
            d->timers[0] = 0x3C;
        } else {
            radius = 0x4400;
            d->riders[i].movement = 0x12;
            ActorSetFace(d->riders[i].model, 2);
            d->timers[1] = 0x78;
        }
        d->riders[i].walk.at.t.x = (Sine(angle) * -radius / 0x2000) << 8;
        d->riders[i].walk.at.t.z = (Cosine(angle) * -radius / 0x2000) << 8;
        d->riders[i].timer = (RandomNextSecond() & 0x1F) + 1;
        d->riders[i].state = 0;
        d->riders[i].shown = d->riders[i].movement;
        d->riders[i].walk.angle = 0x800;
        d->riders[i].walk.heading = d->riders[i].walk.angle;
        round.t = d->riders[i].walk.at.t;
        TurnY(&lean, d->riders[i].walk.angle);
        angle = DirectionOfLine(round.t.x, round.t.z);
        TurnY(&round, angle);
        XformJoin(&lean, &round, &d->riders[i].walk.at);
        TownPersonFirstFrame(&d->riders[i]);
        m->person_x[i] = d->riders[i].walk.at.t.x;
        m->person_z[i] = d->riders[i].walk.at.t.z;
        m->person_radius[i] = duo_rider_values[d->riders[i].who];
    }
    TaskSetStep(DuoCrossRun);
}

/*
 * @routine 8002E8B4 DuoCrossRun
 * WHAT IT DOES: Runs scene 7 until both have left the picture, then the task ends.
 * HOW: Waits, then goes round as in DuoRaceRun at a set speed. The two timers for the voices run down once for each rider, so twice a step.
 * Entry: the task. Exit: the places, for the town.
 */
void DuoCrossRun(Duo *d) {
    s32 i;
    s16 angle;
    u8 gone;

    gone = 0;
    for (i = 0; i < d->count; i++) {
        switch (d->riders[i].state) {
        case 0:
            if (TickLast()) {
                d->riders[i].timer--;
                if (d->riders[i].timer == 0) {
                    d->riders[i].state = 1;
                }
            }
            break;
        case 1:
            if (i == 0) {
                DuoCircle(d, i, -0x28, 0x5200);
            } else {
                DuoCircle(d, i, -0x18, 0x4400);
            }
            break;
        case 2:
            gone++;
            break;
        }
        if (d->timers[0] != 0 && TickWhole()) {
            d->timers[0]--;
            if (d->timers[0] == 0) {
                SoundOnceFullLowEcho(0xF5);
            }
        }
        if (d->timers[1] != 0 && TickWhole()) {
            d->timers[1]--;
            if (d->timers[1] == 0) {
                SoundOnceFullLowEcho(0x10E);
            }
        }
        if (d->riders[i].state != 2) {
            angle = DuoCircleShow(d, i);
            if (angle > 0x1000 && angle < 0x1469 && TickLast()) {
                d->riders[i].state = 2;
            }
        } else if (gone == 2) {
            TaskEnd();
        }
    }
}

/*
 * @routine 8002EBB0 DuoStopForTalk
 * WHAT IT DOES: Stops a scene for a talk with the player.
 * HOW: Keeps each one's movement and face, sets the face for the talk, and lets it turn to the player if its place in the table says so.
 * Entry: the task. Exit: nothing.
 */
void DuoStopForTalk(Duo *d) {
    s32 i;

    for (i = 0; i < d->count; i++) {
        d->riders[i].before_talk = d->riders[i].movement;
        d->riders[i].kept_face = ActorGetFace(d->riders[i].model);
        if (d->scene == 1 && i == 0 && session->riders[0] == RIDER_THREE) {
            ActorSetFace(d->riders[i].model, -1);
            d->riders[i].mark_place.x = d->riders[i].mark_place.z = 0;
            d->riders[i].mark_place.y = FIX(0x24);
        } else if (d->scene == 6 && i == 1 && session->riders[0] == RIDER_THREE) {
            ActorSetFace(d->riders[i].model, -1);
        } else {
            ActorSetFace(d->riders[i].model, duo_talk_faces[d->scene * 2 + i]);
        }
        if (duo_turns_to_player[d->scene * 2 + i] != 0) {
            d->riders[i].movement = 0;
            d->states[i] = 1;
        } else {
            d->riders[i].walk.talk_angle = d->riders[i].walk.angle;
            d->states[i] = 3;
        }
    }
    d->phase = 0;
}
