/* The scenes the two riders in the menu's scenery play: eight pairs of
 * routines, one that sets a scene up and one that runs it. How the riders are
 * made and what they do when the player talks to them is in duo_riders.c. */
#include "sbk2.h"

#define FIX(n) ((n) * 0x10000)
#define ABS(x) __builtin_abs(x)
#define LAST_RANK 3
#define TALK_BEGINS 0x11
#define MARK_KIND 2     /* the menu's budget for the marks */
#define MARK_ROOM 0x14  /* it is full: none is there */

/* a mark that stands over rider i of d for a number of frames, -1 for good */
#define MARK(i, mark, frames, unk6, unk8, turn) \
    PuffMake(d->actors[i].model, 0, mark, frames, &d->actors[i].spot, FIX(1), unk6, 2, unk8, turn)

/* Actor.step in scene 5 */
enum { STEP_WAIT = 0x62, STEP_ON = 0x63 };

/* Actor.step in scene 6 */
enum {
    GAME_BEGIN = 0, GAME_PLAY = 1, GAME_STOP = 2, GAME_LOOK = 3, GAME_TURN = 4, GAME_CHEER = 5,
    GAME_WON = 6, GAME_LOSE = 7, GAME_LOST = 8, GAME_OVER = 9
};

typedef struct {
    /* 0x00 */ void *model;
    /* 0x04 */ Xform place;
    /* 0x24 */ u8 pad24[8];
    /* 0x2C */ s16 facing;
    /* 0x2E */ s16 rest;       /* how it faces in its scene */
    /* 0x30 */ s16 turn;
    /* 0x32 */ s16 goal;       /* the turn it wants; later BACK_ */
    /* 0x34 */ u8 pad34[2];
    /* 0x36 */ u8 backward;    /* it turns the other way */
    /* 0x37 */ u8 done;        /* its movement has come to its end */
    /* 0x38 */ u8 pad38[8];
    /* 0x40 */ Vec3i spot;     /* where a mark over it stands */
    /* 0x4C */ u16 *script;    /* the movements of its speech */
    /* 0x50 */ s16 act;        /* its movement */
    /* 0x52 */ s16 shown_act;
    /* 0x54 */ u8 pad54[2];
    /* 0x56 */ s16 kept_act;   /* what it did when the talk began */
    /* 0x58 */ u8 pad58[2];
    /* 0x5A */ s16 timer;
    /* 0x5C */ u8 rider;
    /* 0x5D */ u8 pad5D;
    /* 0x5E */ u8 step;
    /* 0x5F */ s8 kept_face;
    /* 0x60 */ u8 pad60[2];
    /* 0x62 */ s8 loops;       /* how often the movement has come round */
    /* 0x63 */ u8 pad63;
} Actor; /* 0x64 */

typedef struct {
    /* 0x00 */ Actor actors[2];
    /* 0xC8 */ void (*resume)(); /* the scene to go on with after the talk */
    /* 0xCC */ u16 timers[2];
    /* 0xD0 */ u8 states[2];
    /* 0xD2 */ u8 step;
    /* 0xD3 */ u8 phase;
    /* 0xD4 */ u8 scene;
    /* 0xD5 */ u8 count;
} Duo;

/* the menu's own memory */
typedef struct {
    /* 0x000 */ u8 pad000[0x3EC];
    /* 0x3EC */ s32 look_x;    /* the point they turn to */
    /* 0x3F0 */ s32 look_z;
    /* 0x3F4 */ u8 pad3F4[0x14];
    /* 0x408 */ s32 rider_x[2]; /* where they stand */
    /* 0x410 */ s32 rider_z[2];
    /* 0x418 */ s16 rider_radius[2];
    /* 0x41C */ s32 count;
    /* 0x420 */ u8 pad420;
    /* 0x421 */ u8 plain_first; /* the models are made the other way */
    /* 0x422 */ u8 pad422[7];
    /* 0x429 */ u8 hold;       /* the scenery waits while it is not 0 */
    /* 0x42A */ u8 talk;       /* what the menu and the riders tell each other, half a byte each */
    /* 0x42B */ u8 speaker;    /* who speaks first */
    /* 0x42C */ u8 pad42C[2];
    /* 0x42E */ u8 look;       /* how the scene stood when the talk began */
} MenuScene;

typedef struct {
    /* 0x0 */ s32 money;
    /* 0x4 */ u8 pad4[5];
    /* 0x9 */ u8 rank;
} Purse;

extern Purse *session;
extern Xform identity_matrix;        /* no turn, no place */
extern u16 frame_counter;          /* counts frames */
extern s16 duo_rider_values[];        /* a value for each rider */
extern u8 duo_turns_to_player[];         /* does the rider turn for the talk: two for each scene */
extern s8 duo_talk_faces[];         /* its face in the talk, likewise */

void SoundOnceFullLowEcho(s32 sound);
void ActorShowHeld(void *model, s32 part);
s8 ActorGetFace(void *model);
void ActorSetFace(void *model, s32 face);
void PuffMake(void *model, s16 part, s16 mark, s16 frames, Vec3i *at, s32 scale, s8 unk6, u8 unk7, u8 unk8, s16 turn);
void TownPersonFirstFrame(Actor *actor);
void TownPersonShow(Actor *actor);
s32 TaskRoom(s32 kind);
void TaskSetStep();
void TaskEnd(void);
s32 Sine(s16 angle);
s32 Cosine(s16 angle);
void TurnY(Xform *to, u16 turn);
void XformJoin(Xform *a, Xform *b, Xform *to);
s16 DirectionOfLine(s32 x, s32 z);
s32 RandomNextSecond(void);

void DuoTalkRun();
void DuoSameRun();
void DuoChatRun();
void DuoShowRun();
void DuoMarksRun();
void DuoRaceRun();
void DuoNoticeRun();
void DuoGameRun();
void DuoCrossRun();
void DuoStopForTalk(Duo *d);

/*
 * @routine 8002C8C0 DuoSameStart
 * WHAT IT DOES: Starts scene 0: both do the same movement, the first with a mark over the head.
 * HOW: Places the models, makes a mark over each and tells the menu where they stand.
 * Entry: the task. Exit: nothing.
 */
void DuoSameStart(Duo *d) {
    Vec3i spot;
    MenuScene *m;
    s32 i;

    m = SceneMemory();
    spot.x = spot.z = 0;
    spot.y = FIX(0x2C);
    for (i = 0; i < d->count; i++) {
        d->actors[i].place = identity_matrix;
        d->actors[i].loops = 0;
        if (i == 0) {
            d->actors[0].place.t.x = FIX(-6);
            d->actors[0].place.t.z = FIX(-0x4A);
            ActorSetFace(d->actors[0].model, 1);
        } else {
            d->actors[1].place.t.x = FIX(0x1A);
            d->actors[1].place.t.z = FIX(-0x4A);
            ActorSetFace(d->actors[1].model, 1);
        }
        d->actors[i].act = 0x19;
        d->actors[i].shown_act = d->actors[i].act;
        d->actors[i].facing = i * 0x1000 + 0x800;
        d->actors[i].rest = d->actors[i].facing;
        TurnY(&d->actors[i].place, d->actors[i].facing);
        d->actors[i].spot = spot;
        if (i != 0) {
            d->actors[i].spot.x += FIX(3);
        } else {
            d->actors[0].spot.x += FIX(-6);
        }
        MARK(i, 0x29, -1, 0, 0, 0);
        TownPersonFirstFrame(&d->actors[i]);
        m->rider_x[i] = d->actors[i].place.t.x;
        m->rider_z[i] = d->actors[i].place.t.z;
        m->rider_radius[i] = duo_rider_values[d->actors[i].rider];
    }
    TaskSetStep(DuoSameRun);
}

/*
 * @routine 8002CA8C DuoSameRun
 * WHAT IT DOES: Runs scene 0 until the player talks to them.
 * HOW: Each goes on to the second movement when the first has come round once.
 * Entry: the task. Exit: the places, for the menu.
 */
void DuoSameRun(Duo *d) {
    MenuScene *m;
    s32 i;

    m = SceneMemory();
    for (i = 0; i < d->count; i++) {
        switch (d->actors[i].act) {
        case 0x19:
            if (d->actors[i].loops != 0) {
                d->actors[i].act = 0x1A;
            }
            break;
        case 0x1A:
            d->actors[i].loops = 0;
            break;
        }
        TownPersonShow(&d->actors[i]);
        m->rider_x[i] = d->actors[i].place.t.x;
        m->rider_z[i] = d->actors[i].place.t.z;
    }
    if (m->talk == TALK_BEGINS) {
        DuoStopForTalk(d);
        d->resume = DuoSameRun;
        TaskSetStep(DuoTalkRun);
    }
}

/*
 * @routine 8002CB88 DuoChatStart
 * WHAT IT DOES: Starts scene 1: the two talk to each other.
 * HOW: Places the models and sets a first wait of 40 frames and up.
 * Entry: the task. Exit: nothing.
 */
void DuoChatStart(Duo *d) {
    Vec3i spot;
    MenuScene *m;
    s32 i;

    m = SceneMemory();
    spot.x = spot.z = 0;
    spot.y = FIX(0x28);
    for (i = 0; i < d->count; i++) {
        d->actors[i].place = identity_matrix;
        d->actors[i].loops = 0;
        d->timers[i] = 0;
        if (i == 0) {
            d->actors[0].place.t.x = FIX(-0xC);
            d->actors[0].place.t.z = FIX(-0x48);
        } else {
            d->actors[1].place.t.x = FIX(0x18);
            d->actors[1].place.t.z = FIX(-0x48);
        }
        d->actors[i].act = 0x13;
        d->actors[i].shown_act = d->actors[i].act;
        d->actors[i].facing = i * 0x1000 + 0x800;
        d->actors[i].rest = d->actors[i].facing;
        TurnY(&d->actors[i].place, d->actors[i].facing);
        d->actors[i].spot = spot;
        if (i == 0) {
            d->actors[0].spot.x += FIX(-9);
            d->actors[0].spot.y = FIX(0x29);
        } else {
            d->actors[i].spot.x += FIX(6);
            d->actors[i].spot.y = FIX(0x24);
        }
        TownPersonFirstFrame(&d->actors[i]);
        m->rider_x[i] = d->actors[i].place.t.x;
        m->rider_z[i] = d->actors[i].place.t.z;
        m->rider_radius[i] = duo_rider_values[d->actors[i].rider];
    }
    d->timers[0] = (RandomNextSecond() & 0x1F) + 0x28;
    TaskSetStep(DuoChatRun);
}

/*
 * @routine 8002CD3C DuoChatRun
 * WHAT IT DOES: Runs scene 1: now and then the first says something, or both do, until the player talks to them.
 * HOW: Two timers of random length take turns: a pause, then the time a mark stands over the head.
 * Entry: the task. Exit: the places, for the menu.
 */
void DuoChatRun(Duo *d) {
    MenuScene *m;
    s32 i;
    u8 more;

    m = SceneMemory();
    for (i = 0; i < d->count; i++) {
        switch (d->actors[i].act) {
        case 0x13:
            if (d->actors[i].loops != 0) {
                d->actors[i].act = 0x14;
            }
            break;
        case 0x14:
            d->actors[i].loops = 0;
            break;
        }
        TownPersonShow(&d->actors[i]);
        m->rider_x[i] = d->actors[i].place.t.x;
        m->rider_z[i] = d->actors[i].place.t.z;
    }
    if (d->timers[0] != 0) {
        d->timers[0]--;
        if (d->timers[0] == 0) {
            more = RandomNextSecond() & 0x1F;
            d->timers[1] = more + 0x18;
            if (frame_counter & 1) {
                d->actors[0].spot.y = FIX(0x29);
                MARK(0, 8, d->timers[1] - 4, 0, 0, 0);
            } else {
                d->timers[1] = more + 0x2C;
                d->actors[0].spot.y = FIX(0x29);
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
    if (m->talk == TALK_BEGINS) {
        DuoStopForTalk(d);
        d->resume = DuoChatRun;
        m->look = 1;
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
    MenuScene *m;
    s32 i;

    m = SceneMemory();
    d->step = 0;
    d->actors[0].timer = 0;
    spot.x = spot.z = 0;
    spot.y = FIX(0x2C);
    for (i = 0; i < d->count; i++) {
        d->actors[i].place = identity_matrix;
        d->actors[i].loops = 0;
        if (i == 0) {
            d->actors[0].place.t.x = FIX(-0xB);
            d->actors[0].place.t.z = FIX(-0x4D);
            d->actors[0].act = 0;
            d->actors[0].spot = spot;
            ActorSetFace(d->actors[0].model, -1);
        } else {
            d->actors[1].place.t.x = FIX(0x1B);
            d->actors[1].place.t.z = FIX(-0x4D);
            d->actors[1].act = 0x1B;
            d->actors[1].spot = spot;
            ActorShowHeld(d->actors[1].model, 1);
            ActorSetFace(d->actors[1].model, 4);
        }
        d->actors[i].shown_act = d->actors[i].act;
        d->actors[i].facing = i * 0x1000 + 0x800;
        d->actors[i].rest = d->actors[i].facing;
        TurnY(&d->actors[i].place, d->actors[i].facing);
        TownPersonFirstFrame(&d->actors[i]);
        m->rider_x[i] = d->actors[i].place.t.x;
        m->rider_z[i] = d->actors[i].place.t.z;
        m->rider_radius[i] = duo_rider_values[d->actors[i].rider];
    }
    TaskSetStep(DuoShowRun);
}

/*
 * @routine 8002D140 DuoShowRun
 * WHAT IT DOES: Runs scene 2, five steps from the showing to both in the same mood, until the player talks to them.
 * HOW: Steps go by time or by the end of the second one's movement; the last makes a mark again whenever the menu has room for one of them.
 * Entry: the task. Exit: the places, for the menu.
 */
void DuoShowRun(Duo *d) {
    Vec3i unused;
    MenuScene *m;
    s32 i;

    m = SceneMemory();
    switch (d->step) {
    case 0:
        d->actors[0].timer++;
        if (d->actors[0].timer == 0x3C) {
            d->step = 1;
            d->actors[0].timer = 0;
            d->actors[1].act = 0x1C;
            ActorSetFace(d->actors[1].model, 3);
            MARK(0, 6, 0xF, 0, 0, 0);
            MARK(1, 6, 0xF, 0, 0, 0);
        }
        break;
    case 1:
        if (d->actors[1].loops != 0) {
            d->actors[1].loops = -1;
            d->step = 2;
        }
        break;
    case 2:
        d->actors[0].timer++;
        if (d->actors[0].timer == 0x14) {
            d->actors[1].loops = 0;
            d->actors[1].act = 0x1E;
            ActorSetFace(d->actors[1].model, 2);
            d->actors[0].act = 0x17;
            ActorSetFace(d->actors[0].model, 2);
            d->step = 3;
            d->actors[0].timer = 0;
        }
        break;
    case 3:
        if (d->actors[1].loops != 0) {
            d->actors[1].act = 0x1F;
            d->actors[0].act = 0x18;
            d->step = 4;
        }
        break;
    case 4:
        d->actors[0].loops = 0;
        d->actors[1].loops = 0;
        if (TaskRoom(MARK_KIND) == MARK_ROOM) {
            d->actors[0].spot.x = FIX(-7);
            d->actors[0].spot.y = FIX(0x22);
            MARK(0, 0x24, -1, 1, 1, 0);
            d->actors[1].spot.x = FIX(9);
            d->actors[1].spot.y = FIX(0x26);
            MARK(1, 0x24, -1, 0, 0, 0);
        } else if (TaskRoom(MARK_KIND) == MARK_ROOM - 1) {
            d->actors[0].spot.x = FIX(-7);
            d->actors[0].spot.y = FIX(0x22);
            MARK(0, 0x24, -1, 1, 1, 0);
        }
        break;
    }
    for (i = 0; i < 2; i++) {
        TownPersonShow(&d->actors[i]);
        m->rider_x[i] = d->actors[i].place.t.x;
        m->rider_z[i] = d->actors[i].place.t.z;
    }
    if (m->talk == TALK_BEGINS) {
        if (d->step == 4) {
            m->look = 2;
        } else {
            m->look = 1;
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
    MenuScene *m;
    s32 i;

    m = SceneMemory();
    for (i = 0; i < d->count; i++) {
        d->actors[i].place = identity_matrix;
        d->actors[i].loops = 0;
        d->timers[i] = 0;
        if (i == 0) {
            d->actors[0].place.t.x = FIX(-8);
            d->actors[0].place.t.z = FIX(-0x4E);
            ActorSetFace(d->actors[0].model, 1);
            d->actors[0].act = 0x11;
            d->actors[0].step = 0;
            d->actors[0].spot.x = 0;
            d->actors[0].spot.y = FIX(0x26);
            d->actors[0].spot.z = 0;
            MARK(0, 0x29, -1, 0, 0, 0);
        } else {
            d->actors[1].place.t.x = FIX(0x1C);
            d->actors[1].place.t.z = FIX(-0x4E);
            ActorSetFace(d->actors[1].model, 2);
            d->actors[1].act = 0x1E;
            d->actors[1].step = 1;
            d->actors[1].spot.x = FIX(4);
            d->actors[1].spot.y = FIX(0x28);
            d->actors[1].spot.z = 0;
            MARK(1, 0x24, -1, 0, 0, 0);
        }
        d->actors[i].shown_act = d->actors[i].act;
        d->actors[i].facing = i * 0x1000 + 0x800;
        d->actors[i].rest = d->actors[i].facing;
        TurnY(&d->actors[i].place, d->actors[i].facing);
        TownPersonFirstFrame(&d->actors[i]);
        m->rider_x[i] = d->actors[i].place.t.x;
        m->rider_z[i] = d->actors[i].place.t.z;
        m->rider_radius[i] = duo_rider_values[d->actors[i].rider];
    }
    TaskSetStep(DuoMarksRun);
}

/*
 * @routine 8002D668 DuoMarksRun
 * WHAT IT DOES: Runs scene 3 until the player talks to them.
 * HOW: Each goes on to a second movement; then the marks are made again when the menu has room for all of them.
 * Entry: the task. Exit: the places, for the menu.
 */
void DuoMarksRun(Duo *d) {
    MenuScene *m;
    s32 i;

    m = SceneMemory();
    for (i = 0; i < d->count; i++) {
        switch (d->actors[i].step) {
        case 0:
        case 1:
            if (d->actors[i].loops != 0) {
                if (i == 0) {
                    d->actors[0].act = 0x12;
                    d->actors[0].step = 2;
                } else {
                    d->actors[1].act = 0x1F;
                    d->actors[1].step = 3;
                }
            }
            break;
        case 2:
        case 3:
            d->actors[i].loops = 0;
            if (TaskRoom(MARK_KIND) == MARK_ROOM) {
                MARK(0, 0x29, -1, 0, 0, 0);
                MARK(1, 0x24, -1, 0, 0, 0);
            }
            break;
        }
        TownPersonShow(&d->actors[i]);
        m->rider_x[i] = d->actors[i].place.t.x;
        m->rider_z[i] = d->actors[i].place.t.z;
    }
    if (m->talk == TALK_BEGINS) {
        m->look = 1;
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
    MenuScene *m;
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
        d->actors[i].place = lean;
        angle = 0xB98;
        if (i == 1) {
            radius = 0x4400;
            d->actors[1].timer = 0x22;
        } else {
            radius = 0x5200;
            d->actors[i].timer = 0x1A;
        }
        d->timers[i] = 0;
        d->actors[i].place.t.x = (Sine(angle) * -radius / 0x2000) << 8;
        d->actors[i].place.t.z = (Cosine(angle) * -radius / 0x2000) << 8;
        d->actors[i].step = 0;
        d->actors[i].spot = spot;
        d->actors[i].act = 9;
        d->actors[i].shown_act = d->actors[i].act;
        d->actors[i].facing = 0x800;
        d->actors[i].rest = d->actors[i].facing;
        round.t = d->actors[i].place.t;
        TurnY(&lean, d->actors[i].facing);
        angle = DirectionOfLine(round.t.x, round.t.z);
        TurnY(&round, angle);
        XformJoin(&lean, &round, &d->actors[i].place);
        TownPersonFirstFrame(&d->actors[i]);
        m->rider_x[i] = d->actors[i].place.t.x;
        m->rider_z[i] = d->actors[i].place.t.z;
        m->rider_radius[i] = duo_rider_values[d->actors[i].rider];
    }
    TaskSetStep(DuoRaceRun);
}

/*
 * @routine 8002DA54 DuoRaceRun
 * WHAT IT DOES: Runs scene 4: the two race round until they have left the picture, then the task ends.
 * HOW: A step along the circle is the place turned a quarter round, by the speed over the radius. Whoever is too far behind gets a mark and becomes 16 faster than the other.
 * Entry: the task. Exit: the places, for the menu.
 */
void DuoRaceRun(Duo *d) {
    Vec3i next;
    Vec3i from;
    Xform lean;
    Xform round;
    MenuScene *m;
    s32 i;
    s32 dx;
    s32 dz;
    s16 speed;
    s16 angle; /* and the radius, before it */
    s16 other;
    u8 gone;

    m = SceneMemory();
    gone = 0;
    if (d->timers[1] != 0) {
        d->timers[1]++;
        if (d->timers[1] == 0x1E) {
            SoundOnceFullLowEcho(0xC9);
            d->timers[1] = 0;
        }
    }
    for (i = 0; i < d->count; i++) {
        lean = identity_matrix;
        round = d->actors[i].place;
        switch (d->actors[i].step) {
        case 0:
            from = d->actors[i].place.t;
            next = from;
            speed = -d->actors[i].timer;
            if (i == 0) {
                angle = 0x5200;
            } else {
                angle = 0x4400;
            }
            dx = speed * (from.z >> 8) / angle;
            dz = -speed * (from.x >> 8) / angle;
            next.x += dx << 12;
            next.z += dz << 12;
            d->actors[i].place.t = next;
            break;
        case 1:
            gone++;
            break;
        }
        if (d->actors[i].step != 1) {
            TurnY(&lean, d->actors[i].facing);
            angle = DirectionOfLine(d->actors[i].place.t.x, d->actors[i].place.t.z);
            TurnY(&round, angle);
            round.t = d->actors[i].place.t;
            XformJoin(&lean, &round, &d->actors[i].place);
            TownPersonShow(&d->actors[i]);
            m->rider_x[i] = d->actors[i].place.t.x;
            m->rider_z[i] = d->actors[i].place.t.z;
            if (angle > 0x1000 && angle < 0x1469) {
                d->actors[i].step = 1;
            }
        } else if (gone == 2) {
            TaskEnd();
        }
    }
    if (gone != 2) {
        angle = DirectionOfLine(d->actors[0].place.t.x, d->actors[0].place.t.z);
        other = DirectionOfLine(d->actors[1].place.t.x, d->actors[1].place.t.z);
        if (angle > 0x1000) {
            angle -= 0x2000;
        }
        if (other > 0x1000) {
            other -= 0x2000;
        }
        if (ABS(angle - other) > 0x108) {
            if (angle > other) {
                MARK(0, 0x24, 0x14, 1, 0, 0);
                d->actors[0].timer = d->actors[1].timer + 0x10;
                d->timers[0]++;
                if (d->timers[0] == 1) {
                    d->timers[1] = 1;
                    SoundOnceFullLowEcho(0x9B);
                }
            } else {
                d->actors[1].timer = d->actors[0].timer + 0x10;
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
    MenuScene *m;
    s32 i;

    m = SceneMemory();
    for (i = 0; i < d->count; i++) {
        d->actors[i].place = identity_matrix;
        d->actors[i].loops = 0;
        if (i == 0) {
            d->actors[0].place.t.x = FIX(-4);
            d->actors[0].place.t.z = FIX(-0x44);
            ActorSetFace(d->actors[0].model, 4);
            d->actors[0].act = 0x11;
            d->actors[0].step = STEP_ON;
            d->actors[0].spot.x = FIX(-4);
            d->actors[0].spot.y = FIX(0x1D);
            d->actors[0].spot.z = 0;
            MARK(0, 0x2F, -1, 0, 0, 0);
        } else {
            d->actors[1].place.t.x = FIX(0x20);
            d->actors[1].place.t.z = FIX(-0x44);
            d->actors[1].act = 0;
            d->actors[1].step = STEP_WAIT;
            d->actors[1].timer = 0;
            d->actors[1].spot.x = 0;
            d->actors[1].spot.y = FIX(0x26);
            d->actors[1].spot.z = 0;
            MARK(1, 7, 0x2D, 0, 0, 0);
        }
        d->actors[i].shown_act = d->actors[i].act;
        d->actors[i].facing = 0x1800;
        d->actors[i].rest = d->actors[i].facing;
        TurnY(&d->actors[i].place, d->actors[i].facing);
        TownPersonFirstFrame(&d->actors[i]);
        m->rider_x[i] = d->actors[i].place.t.x;
        m->rider_z[i] = d->actors[i].place.t.z;
        m->rider_radius[i] = duo_rider_values[d->actors[i].rider];
    }
    TaskSetStep(DuoNoticeRun);
}

/*
 * @routine 8002E024 DuoNoticeRun
 * WHAT IT DOES: Runs scene 5 until the player talks to them.
 * HOW: The second one stands for 45 frames, then joins the first in its movement.
 * Entry: the task. Exit: the places, for the menu.
 */
void DuoNoticeRun(Duo *d) {
    MenuScene *m;
    s32 i;

    m = SceneMemory();
    switch (d->actors[1].step) {
    case STEP_WAIT:
        d->actors[1].timer++;
        if (d->actors[1].timer == 0x2D) {
            d->actors[1].act = 0x10;
            d->actors[1].timer = 0;
            d->actors[1].step = 1;
        }
        break;
    case 1:
        if (d->actors[1].loops != 0) {
            d->actors[1].act = 0x11;
            d->actors[1].step = STEP_ON;
        }
        break;
    case STEP_ON:
        d->actors[0].loops = 0;
        d->actors[1].loops = 0;
        break;
    }
    for (i = 0; i < d->count; i++) {
        TownPersonShow(&d->actors[i]);
        m->rider_x[i] = d->actors[i].place.t.x;
        m->rider_z[i] = d->actors[i].place.t.z;
    }
    if (m->talk == TALK_BEGINS) {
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
    MenuScene *m;
    s32 i;

    m = SceneMemory();
    d->step = 0;
    for (i = 0; i < d->count; i++) {
        d->actors[i].place = identity_matrix;
        d->actors[i].loops = 0;
        d->actors[i].timer = 0;
        if (i == 0) {
            d->actors[0].place.t.x = FIX(-6);
            d->actors[0].place.t.z = FIX(-0x4E);
            d->actors[0].act = 0;
            d->actors[0].step = GAME_LOOK;
        } else {
            d->actors[1].place.t.x = FIX(0x1E);
            d->actors[1].place.t.z = FIX(-0x4E);
            d->actors[1].act = 0x13;
            d->actors[1].step = GAME_BEGIN;
        }
        d->actors[i].spot.x = d->actors[i].spot.z = 0;
        if (i == 0) {
            d->actors[0].spot.x += FIX(-9);
            d->actors[0].spot.y = FIX(0x29);
        } else {
            d->actors[i].spot.x += FIX(6);
            d->actors[i].spot.y = FIX(0x29);
        }
        d->actors[i].shown_act = d->actors[i].act;
        d->actors[i].facing = i * 0x1000 + 0x800;
        d->actors[i].rest = d->actors[i].facing;
        TurnY(&d->actors[i].place, d->actors[i].facing);
        TownPersonFirstFrame(&d->actors[i]);
        m->rider_x[i] = d->actors[i].place.t.x;
        m->rider_z[i] = d->actors[i].place.t.z;
        m->rider_radius[i] = duo_rider_values[d->actors[i].rider];
    }
    d->timers[0] = (RandomNextSecond() & 0x1F) + 0x28;
    d->timers[1] = 0;
    TaskSetStep(DuoGameRun);
}

/*
 * @routine 8002E314 DuoGameRun
 * WHAT IT DOES: Runs scene 6: turn after turn, then one of them has won, until the player talks to them.
 * HOW: Each has a step of its own; at the end of a turn it wakes the other, after two turns the game is over. Two timers of random length make them speak now and then.
 * Entry: the task. Exit: the places, for the menu.
 */
void DuoGameRun(Duo *d) {
    MenuScene *m;
    s32 i;
    u8 more;

    m = SceneMemory();
    for (i = 0; i < d->count; i++) {
        switch (d->actors[i].step) {
        case GAME_BEGIN:
            if (d->actors[i].loops != 0) {
                d->actors[i].loops = 0;
                d->actors[i].act = 0x14;
                d->actors[i].step = GAME_PLAY;
            }
            break;
        case GAME_PLAY:
            d->actors[i].timer++;
            if (d->actors[i].timer >= 0x3C && d->actors[i].loops != 0) {
                d->actors[i].timer = 0;
                d->actors[i].loops = 0;
                d->actors[i].act = 0x15;
                d->actors[i].step = GAME_STOP;
                if (d->step == 2) {
                    d->actors[0].step = GAME_LOSE;
                    d->actors[0].act = 0xA;
                }
            }
            break;
        case GAME_STOP:
            if (d->actors[i].loops != 0) {
                d->actors[i].loops = 0;
                if (d->step < 2) {
                    d->actors[d->step].step = GAME_TURN;
                    d->actors[i].act = 0;
                    d->actors[i].step = GAME_LOOK;
                } else {
                    d->actors[i].act = 0x13;
                    d->actors[i].step = GAME_CHEER;
                }
                d->step++;
            }
            break;
        case GAME_LOOK:
            break;
        case GAME_TURN:
            d->actors[i].step = GAME_BEGIN;
            d->actors[i].timer = 0;
            d->actors[i].act = 0x13;
            break;
        case GAME_CHEER:
            if (d->actors[i].loops != 0) {
                d->actors[i].loops = 0;
                d->actors[i].act = 0x14;
                d->actors[i].step = GAME_WON;
            }
            break;
        case GAME_LOSE:
            if (d->actors[0].loops != 0) {
                d->actors[0].act++;
                if (d->actors[0].act >= 0xD) {
                    d->actors[0].act = 0;
                    d->actors[0].step = GAME_LOST;
                }
            }
            break;
        case GAME_LOST:
            if (d->actors[1].step == GAME_WON) {
                d->actors[0].act = 0x20;
                d->actors[0].step = GAME_OVER;
            }
            break;
        case GAME_WON:
            d->actors[i].loops = 0;
            break;
        case GAME_OVER:
            d->actors[i].loops = 0;
            break;
        }
        TownPersonShow(&d->actors[i]);
        m->rider_x[i] = d->actors[i].place.t.x;
        m->rider_z[i] = d->actors[i].place.t.z;
    }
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
    if (m->talk == TALK_BEGINS) {
        DuoStopForTalk(d);
        m->look = 1;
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
    MenuScene *m;
    s32 i;
    s32 radius;
    s16 angle;

    m = SceneMemory();
    angle = 0xB98;
    for (i = 0; i < d->count; i++) {
        round = identity_matrix;
        lean = round;
        d->actors[i].place = lean;
        if (i == 0) {
            radius = 0x5200;
            d->actors[0].act = 9;
            d->timers[0] = 0x3C;
        } else {
            radius = 0x4400;
            d->actors[i].act = 0x12;
            ActorSetFace(d->actors[i].model, 2);
            d->timers[1] = 0x78;
        }
        d->actors[i].place.t.x = (Sine(angle) * -radius / 0x2000) << 8;
        d->actors[i].place.t.z = (Cosine(angle) * -radius / 0x2000) << 8;
        d->actors[i].timer = (RandomNextSecond() & 0x1F) + 1;
        d->actors[i].step = 0;
        d->actors[i].shown_act = d->actors[i].act;
        d->actors[i].facing = 0x800;
        d->actors[i].rest = d->actors[i].facing;
        round.t = d->actors[i].place.t;
        TurnY(&lean, d->actors[i].facing);
        angle = DirectionOfLine(round.t.x, round.t.z);
        TurnY(&round, angle);
        XformJoin(&lean, &round, &d->actors[i].place);
        TownPersonFirstFrame(&d->actors[i]);
        m->rider_x[i] = d->actors[i].place.t.x;
        m->rider_z[i] = d->actors[i].place.t.z;
        m->rider_radius[i] = duo_rider_values[d->actors[i].rider];
    }
    TaskSetStep(DuoCrossRun);
}

/*
 * @routine 8002E8B4 DuoCrossRun
 * WHAT IT DOES: Runs scene 7 until both have left the picture, then the task ends.
 * HOW: Waits, then goes round as in DuoRaceRun at a set speed. The two timers for the voices run down once for each rider, so twice a frame.
 * Entry: the task. Exit: the places, for the menu.
 */
void DuoCrossRun(Duo *d) {
    Vec3i next;
    Vec3i from;
    Xform lean;
    Xform round;
    MenuScene *m;
    s32 i;
    s32 dx;
    s32 dz;
    s32 radius;
    s16 speed;
    s16 angle;
    u8 gone;

    m = SceneMemory();
    gone = 0;
    for (i = 0; i < d->count; i++) {
        lean = identity_matrix;
        round = d->actors[i].place;
        switch (d->actors[i].step) {
        case 0:
            d->actors[i].timer--;
            if (d->actors[i].timer == 0) {
                d->actors[i].step = 1;
            }
            break;
        case 1:
            from = d->actors[i].place.t;
            next = from;
            if (i == 0) {
                radius = 0x5200;
                speed = -0x28;
            } else {
                radius = 0x4400;
                speed = -0x18;
            }
            dx = speed * (from.z >> 8) / radius;
            dz = -speed * (from.x >> 8) / radius;
            next.x += dx << 12;
            next.z += dz << 12;
            d->actors[i].place.t = next;
            break;
        case 2:
            gone++;
            break;
        }
        if (d->timers[0] != 0) {
            d->timers[0]--;
            if (d->timers[0] == 0) {
                SoundOnceFullLowEcho(0xF5);
            }
        }
        if (d->timers[1] != 0) {
            d->timers[1]--;
            if (d->timers[1] == 0) {
                SoundOnceFullLowEcho(0x10E);
            }
        }
        if (d->actors[i].step != 2) {
            TurnY(&lean, d->actors[i].facing);
            angle = DirectionOfLine(d->actors[i].place.t.x, d->actors[i].place.t.z);
            TurnY(&round, angle);
            round.t = d->actors[i].place.t;
            XformJoin(&lean, &round, &d->actors[i].place);
            TownPersonShow(&d->actors[i]);
            m->rider_x[i] = d->actors[i].place.t.x;
            m->rider_z[i] = d->actors[i].place.t.z;
            if (angle > 0x1000 && angle < 0x1469) {
                d->actors[i].step = 2;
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

    for (i = 0; i < 2; i++) {
        d->actors[i].kept_act = d->actors[i].act;
        d->actors[i].kept_face = ActorGetFace(d->actors[i].model);
        if (d->scene == 1 && i == 0 && session->rank == LAST_RANK) {
            ActorSetFace(d->actors[i].model, -1);
            d->actors[i].spot.x = d->actors[i].spot.z = 0;
            d->actors[i].spot.y = FIX(0x24);
        } else if (d->scene == 6 && i == 1 && session->rank == LAST_RANK) {
            ActorSetFace(d->actors[i].model, -1);
        } else {
            ActorSetFace(d->actors[i].model, duo_talk_faces[d->scene * 2 + i]);
        }
        if (duo_turns_to_player[d->scene * 2 + i] != 0) {
            d->actors[i].act = 0;
            d->states[i] = 1;
        } else {
            d->actors[i].turn = d->actors[i].facing;
            d->states[i] = 3;
        }
    }
    d->phase = 0;
}
