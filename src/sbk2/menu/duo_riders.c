/* Two riders in the menu's scenery who play a small scene together: making
 * them, choosing the scene, and how they stop it, turn to the player, say
 * their lines and go back to what they did. The scenes are in duo_scenes.c. */
#include "sbk2.h"

#define FIX(n) ((n) * 0x10000)
#define ABS(x) __builtin_abs(x)
#define FULL_TURN 0x2000
#define HALF_TURN 0x1000
#define TURN_STEP 0xA0         /* the most a rider turns in a frame */
#define TOO_FAR_ROUND 0xAAB    /* a third of a turn: then it first turns about */
#define SCRIPT_END 0xFFFF
#define LAST_RANK 3
#define TALK_THEIR_TURN 0x30

/* Actor.act while turning; the others belong to the scenes */
enum { ACT_STAND = 0, ACT_TURN_ABOUT = 1, ACT_TURN = 2 };

/* Duo.states: a rider's part in the talk */
enum {
    DUO_LOOK = 1, DUO_TURN = 2, DUO_FACED = 3, DUO_LISTEN = 4, DUO_SPEAK = 5, DUO_SPOKEN = 6,
    DUO_WAIT = 7, DUO_LEAVE = 8, DUO_DONE = 9, DUO_STAY = 10, DUO_NEXT = 90
};

/* Actor.goal while going back */
enum { BACK_LOOK = 0, BACK_TURN = 1, BACK_READY = 2, BACK_FACED = 3 };

/* Duo.phase */
enum { PHASE_TALK = 0, PHASE_BACK = 1 };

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
    /* 0x3F4 */ u8 pad3F4[0x28];
    /* 0x41C */ s32 count;
    /* 0x420 */ u8 pad420;
    /* 0x421 */ u8 plain_first; /* the models are made the other way */
    /* 0x422 */ u8 pad422[7];
    /* 0x429 */ u8 hold;       /* the scenery waits while it is not 0 */
    /* 0x42A */ u8 talk;       /* what the menu and the riders tell each other, half a byte each */
    /* 0x42B */ u8 speaker;    /* who speaks first */
} MenuScene;

typedef struct {
    /* 0x0 */ s32 money;
    /* 0x4 */ u8 pad4[5];
    /* 0x9 */ u8 rank;
} Purse;

extern Purse *session;
/* tables with one row for each scene; those of two columns have one for each rider */
extern u8 duo_cast[];         /* three columns: how many riders, and which two */
extern u8 duo_plain_firsts[];
extern u8 duo_has_script[];         /* does the rider speak with movements of a script */
extern u16 duo_voices[][12];    /* voices: two columns for each of six ranks */
extern u8 duo_speak_frames[];         /* frames a rider without a script speaks */
extern u8 duo_stay_frames[];         /* frames one stands who has nothing to do */
extern void (*duo_scene_starts[])();  /* the scenes */
extern u16 duo_script_usual[];
extern u16 duo_script_other[];
extern u16 *duo_scripts[];       /* the scripts */
extern u8 duo_turns_to_player[];         /* does the rider turn for the talk */

void *ActorMakePlain();
void *ActorMake();
void ActorSetFace(void *model, s32 face);
void *ActorFree(void *model);
void PuffMake(void *model, s16 part, s16 mark, s16 frames, Vec3i *at, s32 scale, s8 unk6, u8 unk7, u8 unk8, s16 turn);
void TownPersonShow(Actor *actor);
s16 AngleDistance(s16 from, s16 to);
void ChannelPlayFullLowEcho(s32 voice, s32 channel);
void TaskSetStep();
void TaskSetEnd();
void TurnY(Xform *to, u16 turn);
s16 DirectionBetween(s32 x0, s32 z0, s32 x1, s32 z1);

void DuoWaitMenu();
void DuoEnd();
void DuoTalkUpdate(Duo *d);
void DuoTurnBack(Duo *d);
void DuoLastRankScript(Duo *d, s32 i);

/*
 * @routine 8002BCF0 DuoCreate
 * WHAT IT DOES: Makes the two riders of a scene in the menu.
 * HOW: The cast table tells how many and which; the second one of scene 2 is made with a movement of its own.
 * Entry: the task, its scene set by its maker. Exit: nothing.
 */
void DuoCreate(Duo *d) {
    MenuScene *m;
    s32 i;

    m = SceneMemory();
    d->count = duo_cast[d->scene * 3];
    m->count = d->count;
    m->plain_first = duo_plain_firsts[d->scene];
    for (i = 0; i < d->count; i++) {
        d->actors[i].rider = duo_cast[d->scene * 3 + i + 1];
        if (m->plain_first == 0) {
            if (d->scene == 2 && i == 1) {
                d->actors[i].model = ActorMake(d->actors[i].rider + 0x50, m, 0, -1, 0, 5);
            } else {
                d->actors[i].model = ActorMakePlain(d->actors[i].rider + 0x50, m);
            }
        } else {
            d->actors[i].model = ActorMake(d->actors[i].rider + 0x50, m, 0, 0, 0, -1);
        }
    }
    TaskSetEnd(DuoEnd);
    TaskSetStep(DuoWaitMenu);
}

/*
 * @routine 8002BE44 DuoWaitMenu
 * WHAT IT DOES: Waits until the menu lets the riders begin, then starts their scene.
 * HOW: Takes the scene's first routine from a table.
 * Entry: the task. Exit: nothing.
 */
void DuoWaitMenu(Duo *d) {
    MenuScene *m;

    m = SceneMemory();
    if (m->hold == 0) {
        TaskSetStep(duo_scene_starts[d->scene]);
    }
}

/*
 * @routine 8002BE8C DuoNothing
 * WHAT IT DOES: Nothing. Nothing is known to reach it.
 * HOW: Returns.
 * Entry: nothing. Exit: nothing.
 */
void DuoNothing(void) {
}

/*
 * @routine 8002BE94 DuoEnd
 * WHAT IT DOES: Gives the riders' models back.
 * HOW: Frees each.
 * Entry: the task. Exit: nothing.
 */
void DuoEnd(Duo *d) {
    s32 i;

    for (i = 0; i < d->count; i++) {
        d->actors[i].model = ActorFree(d->actors[i].model);
    }
}

/*
 * @routine 8002BEF4 DuoTalkRun
 * WHAT IT DOES: Runs the riders while the player talks to them.
 * HOW: First the talk, then the way back to their scene; when the menu is no longer talking the scene goes on.
 * Entry: the task. Exit: nothing.
 */
void DuoTalkRun(Duo *d) {
    MenuScene *m;
    s32 i;

    m = SceneMemory();
    switch (d->phase) {
    case PHASE_TALK:
        DuoTalkUpdate(d);
        for (i = 0; i < m->count; i++) {
            TurnY(&d->actors[i].place, d->actors[i].turn);
            TownPersonShow(&d->actors[i]);
        }
        break;
    case PHASE_BACK:
        DuoTurnBack(d);
        for (i = 0; i < m->count; i++) {
            TurnY(&d->actors[i].place, d->actors[i].turn);
            TownPersonShow(&d->actors[i]);
        }
        break;
    }
    if (m->talk == 0) {
        TaskSetStep(d->resume);
    }
}

/*
 * @routine 8002BFEC DuoTalkUpdate
 * WHAT IT DOES: Leads both riders through the talk: they turn to the player, speak one after the other, and wait to go back.
 * HOW: Each has a state of its own. The low half of the talk byte is what they answer the menu: 3 both have turned, 5 both have spoken, 15 they go back.
 * Entry: the task. Exit: the talk byte.
 */
void DuoTalkUpdate(Duo *d) {
    MenuScene *m;
    s32 i;
    s32 ready;
    s32 dist;
    s16 turn;
    s16 step;
    u16 sound;
    u16 next;
    u8 answer;

    m = SceneMemory();
    ready = 0;
    answer = m->talk & 0xF;
    m->talk &= 0xF0;
    for (i = 0; i < m->count; i++) {
        switch (d->states[i]) {
        case DUO_LOOK:
            d->actors[i].turn = d->actors[i].facing;
            turn = d->actors[i].turn;
            d->actors[i].goal = DirectionBetween(m->look_x, m->look_z, d->actors[i].place.t.x, d->actors[i].place.t.z);
            step = AngleDistance(turn, d->actors[i].goal);
            if (step < 0) {
                d->actors[i].backward = 1;
            } else {
                d->actors[i].backward = 0;
            }
            if (ABS(step) >= TOO_FAR_ROUND) {
                d->actors[i].turn = (d->actors[i].turn + HALF_TURN) & (FULL_TURN - 1);
                d->actors[i].act = ACT_TURN_ABOUT;
                d->actors[i].done = 0;
                if (AngleDistance(d->actors[i].turn, d->actors[i].goal) < 0) {
                    d->actors[i].backward = 1;
                } else {
                    d->actors[i].backward = 0;
                }
            } else {
                d->actors[i].act = ACT_TURN;
                d->actors[i].done = 1;
            }
            d->states[i] = DUO_TURN;
            break;
        case DUO_TURN:
            turn = d->actors[i].turn;
            step = AngleDistance(turn, d->actors[i].goal);
            dist = ABS(step);
            if (dist < TURN_STEP) {
                if (d->actors[i].act == ACT_TURN) {
                    d->actors[i].act = ACT_STAND;
                }
                step = dist;
                d->states[i] = DUO_FACED;
            } else {
                step = TURN_STEP;
            }
            if (d->actors[i].backward != 0) {
                step *= -1;
            }
            d->actors[i].turn += step;
            if (d->actors[i].act == ACT_TURN_ABOUT && d->actors[i].done != 0) {
                d->actors[i].act = ACT_STAND;
            }
            break;
        case DUO_FACED:
            ready++;
            if (ready == m->count) {
                answer = 3;
                if (duo_turns_to_player[d->scene * 2] == 0) {
                    d->actors[0].done = 1;
                }
                if (duo_turns_to_player[d->scene * 2 + 1] == 0) {
                    d->actors[1].done = 1;
                }
                if (m->speaker == 0) {
                    d->states[0] = DUO_LISTEN;
                    d->states[1] = DUO_NEXT;
                } else {
                    d->states[1] = DUO_LISTEN;
                    d->states[0] = DUO_NEXT;
                }
            } else if (d->actors[i].act == ACT_TURN_ABOUT && d->actors[i].done != 0) {
                d->actors[i].act = ACT_STAND;
            }
            break;
        case DUO_LISTEN:
            if (m->talk == TALK_THEIR_TURN && d->actors[i].done != 0) {
                if (duo_has_script[d->scene * 2 + i] != 0) {
                    d->actors[i].script = duo_scripts[d->scene * 2 + i];
                    DuoLastRankScript(d, i);
                    d->actors[i].act = *d->actors[i].script;
                    d->actors[i].script++;
                } else {
                    d->timers[i] = 0;
                    DuoLastRankScript(d, i);
                }
                d->actors[i].done = 0;
                sound = duo_voices[d->scene][session->rank * 2 + i];
                if (sound != 0) {
                    ChannelPlayFullLowEcho(sound, i + 1);
                }
                if (d->actors[i].act == ACT_STAND) {
                    d->states[i] = DUO_STAY;
                    d->timers[i] = 0;
                } else {
                    d->states[i] = DUO_SPEAK;
                }
            }
            break;
        case DUO_SPEAK:
            if (duo_has_script[d->scene * 2 + i] != 0) {
                if (d->actors[i].done != 0) {
                    d->actors[i].done = 0;
                    next = *d->actors[i].script;
                    if (next != SCRIPT_END) {
                        d->actors[i].act = next;
                        d->actors[i].script++;
                    } else {
                        d->states[i] = DUO_SPOKEN;
                        d->actors[i].act = ACT_STAND;
                    }
                }
            } else {
                d->timers[i]++;
                if (d->timers[i] == duo_speak_frames[d->scene * 2 + i]) {
                    d->timers[i] = 0;
                    d->states[i] = DUO_SPOKEN;
                }
            }
            break;
        case DUO_SPOKEN:
            d->states[i] = DUO_WAIT;
            if (i == m->speaker) {
                d->states[(i + 1) & 1] = DUO_LISTEN;
            }
            break;
        case DUO_WAIT:
            ready++;
            if (ready == m->count) {
                answer = 5;
                d->states[0] = DUO_LEAVE;
                d->states[1] = DUO_LEAVE;
            }
            break;
        case DUO_LEAVE:
            if (m->talk == 0) {
                d->phase = PHASE_BACK;
                if (duo_turns_to_player[d->scene * 2 + i] != 0) {
                    d->actors[i].goal = BACK_LOOK;
                } else {
                    d->actors[i].goal = BACK_READY;
                    d->actors[i].done = 1;
                }
                d->states[i] = DUO_DONE;
                answer = 0xF;
            }
            break;
        case DUO_STAY:
            d->timers[i]++;
            if (d->timers[i] == duo_stay_frames[d->scene * 2 + i]) {
                d->timers[i] = 0;
                d->states[i] = DUO_SPOKEN;
                d->actors[i].act = ACT_STAND;
            }
            break;
        case DUO_DONE:
        case DUO_NEXT:
            break;
        }
    }
    m->talk |= answer;
}

/*
 * @routine 8002C570 DuoTurnBack
 * WHAT IT DOES: Turns both riders back to how they stood in their scene.
 * HOW: As they turned to the player; when all are round it restores their movements and faces and ends the talk.
 * Entry: the task. Exit: the talk byte, 0 when they are back.
 */
void DuoTurnBack(Duo *d) {
    MenuScene *m;
    s32 i;
    s32 dist;
    s16 step;
    u8 ready;

    m = SceneMemory();
    ready = 0;
    for (i = 0; i < m->count; i++) {
        switch (d->actors[i].goal) {
        case BACK_LOOK:
            step = AngleDistance(d->actors[i].turn, d->actors[i].rest);
            if (step < 0) {
                d->actors[i].backward = 1;
            } else {
                d->actors[i].backward = 0;
            }
            d->actors[i].act = ACT_TURN;
            d->actors[i].done = 1;
            if (ABS(step) >= TOO_FAR_ROUND) {
                d->actors[i].turn = (d->actors[i].turn + HALF_TURN) & (FULL_TURN - 1);
                d->actors[i].act = ACT_TURN_ABOUT;
                d->actors[i].done = 0;
                if (AngleDistance(d->actors[i].turn, d->actors[i].rest) < 0) {
                    d->actors[i].backward = 1;
                } else {
                    d->actors[i].backward = 0;
                }
            }
            d->actors[i].goal = BACK_TURN;
            break;
        case BACK_TURN:
            step = AngleDistance(d->actors[i].turn, d->actors[i].rest);
            dist = ABS(step);
            if (dist < TURN_STEP) {
                if (d->actors[i].act == ACT_TURN) {
                    d->actors[i].act = ACT_STAND;
                }
                step = dist;
                d->actors[i].goal = BACK_FACED;
            } else {
                step = TURN_STEP;
            }
            if (d->actors[i].backward != 0) {
                step *= -1;
            }
            d->actors[i].turn += step;
            if (d->actors[i].act == ACT_TURN_ABOUT && d->actors[i].done != 0) {
                d->actors[i].act = ACT_STAND;
            }
            break;
        case BACK_READY:
            ready++;
            break;
        case BACK_FACED:
            if (d->actors[i].done != 0) {
                d->actors[i].act = ACT_STAND;
                ready++;
            }
            break;
        }
    }
    if (ready == m->count) {
        m->talk = 0;
        for (i = 0; i < m->count; i++) {
            d->actors[i].facing = d->actors[i].rest;
            d->actors[i].act = d->actors[i].kept_act;
            ActorSetFace(d->actors[i].model, d->actors[i].kept_face);
        }
    }
}

/*
 * @routine 8002C798 DuoLastRankScript
 * WHAT IT DOES: Gives two riders another speech once the player has the last rank.
 * HOW: The first of scene 1 gets a short script and a mark over the head, the second of scene 6 only a script.
 * Entry: the task, which of the two. Exit: nothing.
 */
void DuoLastRankScript(Duo *d, s32 i) {
    if (d->scene == 1 && i == 0 && session->rank == LAST_RANK) {
        d->actors[i].script = duo_script_other;
        d->actors[0].spot.y = FIX(0x30);
        PuffMake(d->actors[i].model, 0, 0x1F, duo_stay_frames[d->scene * 2 + i] - 4, &d->actors[i].spot, FIX(1), 0, 2, 0, 0);
    } else if (d->scene == 6 && i == 1 && session->rank == LAST_RANK) {
        d->actors[i].script = duo_script_usual;
    }
}
