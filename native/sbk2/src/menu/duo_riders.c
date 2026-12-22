/* Two riders in the town who play a small scene together: making
 * them, choosing the scene, and how they stop it, turn to the player, say
 * their lines and go back to what they did. The scenes are in duo_scenes.c. */
#include "sbk2.h"
#include "town.h"

#define FIX(n) ((n) * 0x10000)
#define ABS(x) __builtin_abs(x)
#define FULL_TURN 0x2000
#define HALF_TURN 0x1000
#define TURN_STEP 0xA0         /* the most a rider turns in a step */
#define TOO_FAR_ROUND 0xAAB    /* a third of a turn: then it first turns about */
#define SCRIPT_END 0xFFFF
#define RIDER_THREE 3          /* the rider whom two of them talk to in another way */
#define TALK_THEIR_TURN 0x30

/* Townsperson.movement while turning; the others belong to the scenes */
enum { ACT_STAND = 0, ACT_TURN_ABOUT = 1, ACT_TURN = 2 };

/* Duo.states: a rider's part in the talk */
enum {
    DUO_LOOK = 1, DUO_TURN = 2, DUO_FACED = 3, DUO_LISTEN = 4, DUO_SPEAK = 5, DUO_SPOKEN = 6,
    DUO_WAIT = 7, DUO_LEAVE = 8, DUO_DONE = 9, DUO_STAY = 10, DUO_NEXT = 90
};

/* Townsperson.walk.talk_target while going back */
enum { BACK_LOOK = 0, BACK_TURN = 1, BACK_READY = 2, BACK_FACED = 3 };

/* Duo.phase */
enum { PHASE_TALK = 0, PHASE_BACK = 1 };

/* tables with one row for each scene; those of two columns have one for each rider */
extern const u8 duo_cast[];         /* three columns: how many riders, and which two */
extern const u8 duo_plain_firsts[];
extern const u8 duo_has_script[];         /* does the rider speak with movements of a script */
extern const u16 duo_voices[][12];    /* voices: two columns for each of six riders of the player */
extern const u8 duo_speak_frames[];         /* steps a rider without a script speaks */
extern const u8 duo_stay_frames[];         /* steps one stands who has nothing to do */
extern void (*const duo_scene_starts[])(Duo *d);  /* the scenes */
extern const u16 duo_script_usual[];
extern const u16 duo_script_other[];
extern const u16 *const duo_scripts[];       /* the scripts */
extern const u8 duo_turns_to_player[];         /* does the rider turn for the talk */

/*
 * @routine 8002BCF0 DuoCreate
 * WHAT IT DOES: Makes the two riders of a scene in the town.
 * HOW: The cast table tells how many and which; the second one of scene 2 is made with a movement of its own.
 * Entry: the task, its scene set by its maker. Exit: nothing.
 */
void DuoCreate(Duo *d) {
    Town *m;
    s32 i;

    m = SceneMemory();
    d->count = duo_cast[d->scene * 3];
    m->person_count = d->count;
    m->heedless = duo_plain_firsts[d->scene];
    for (i = 0; i < d->count; i++) {
        d->riders[i].who = duo_cast[d->scene * 3 + i + 1];
        if (m->heedless == 0) {
            if (d->scene == 2 && i == 1) {
                d->riders[i].model = ActorMake(d->riders[i].who + 0x50, &m->camera, 0, -1, 0, 5);
            } else {
                d->riders[i].model = ActorMakePlain(d->riders[i].who + 0x50, &m->camera);
            }
        } else {
            d->riders[i].model = ActorMake(d->riders[i].who + 0x50, &m->camera, 0, 0, 0, -1);
        }
    }
    TaskSetEnd(DuoEnd);
    TaskSetStep(DuoWaitMenu);
}

/*
 * @routine 8002BE44 DuoWaitMenu
 * WHAT IT DOES: Waits until the town lets the riders begin, then starts their scene.
 * HOW: Takes the scene's first routine from a table.
 * Entry: the task. Exit: nothing.
 */
void DuoWaitMenu(Duo *d) {
    Town *m;

    m = SceneMemory();
    if (m->wait == 0) {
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
        d->riders[i].model = ActorFree(d->riders[i].model);
    }
}

/*
 * @routine 8002BEF4 DuoTalkRun
 * WHAT IT DOES: Runs the riders while the player talks to them.
 * HOW: First the talk, then the way back to their scene, both on whole steps; a turn is shown in parts. When the town is no longer talking the scene goes on.
 * Entry: the task. Exit: nothing.
 */
void DuoTalkRun(Duo *d) {
    Town *m;
    Walker *walk;
    s32 i;

    m = SceneMemory();
    if (TickWhole()) {
        d->riders[0].walk.turned = d->riders[1].walk.turned = 0;
        switch (d->phase) {
        case PHASE_TALK:
            DuoTalkUpdate(d);
            break;
        case PHASE_BACK:
            DuoTurnBack(d);
            break;
        }
    }
    for (i = 0; i < m->person_count; i++) {
        walk = &d->riders[i].walk;
        TurnY(&walk->at, walk->talk_angle - (TickLast() ? 0 : walk->turned / 2));
        TownPersonShow(&d->riders[i]);
    }
    if (m->talk == 0 && TickLast()) {
        TaskSetStep(d->resume);
    }
}

/*
 * @routine 8002BFEC DuoTalkUpdate
 * WHAT IT DOES: Leads both riders through the talk: they turn to the player, speak one after the other, and wait to go back.
 * HOW: Each has a state of its own. The low half of the talk byte is what they answer the town: 3 both have turned, 5 both have spoken, 15 they go back.
 * Entry: the task. Exit: the talk byte.
 */
void DuoTalkUpdate(Duo *d) {
    Town *m;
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
    for (i = 0; i < m->person_count; i++) {
        switch (d->states[i]) {
        case DUO_LOOK:
            d->riders[i].walk.talk_angle = d->riders[i].walk.angle;
            turn = d->riders[i].walk.talk_angle;
            d->riders[i].walk.talk_target = DirectionBetween(m->x, m->z, d->riders[i].walk.at.t.x, d->riders[i].walk.at.t.z);
            step = AngleDistance(turn, d->riders[i].walk.talk_target);
            if (step < 0) {
                d->riders[i].walk.turns_down = 1;
            } else {
                d->riders[i].walk.turns_down = 0;
            }
            if (ABS(step) >= TOO_FAR_ROUND) {
                d->riders[i].walk.talk_angle = (d->riders[i].walk.talk_angle + HALF_TURN) & (FULL_TURN - 1);
                ActorCut(d->riders[i].model);
                d->riders[i].movement = ACT_TURN_ABOUT;
                d->riders[i].walk.moved_through = 0;
                if (AngleDistance(d->riders[i].walk.talk_angle, d->riders[i].walk.talk_target) < 0) {
                    d->riders[i].walk.turns_down = 1;
                } else {
                    d->riders[i].walk.turns_down = 0;
                }
            } else {
                d->riders[i].movement = ACT_TURN;
                d->riders[i].walk.moved_through = 1;
            }
            d->states[i] = DUO_TURN;
            break;
        case DUO_TURN:
            turn = d->riders[i].walk.talk_angle;
            step = AngleDistance(turn, d->riders[i].walk.talk_target);
            dist = ABS(step);
            if (dist < TURN_STEP) {
                if (d->riders[i].movement == ACT_TURN) {
                    d->riders[i].movement = ACT_STAND;
                }
                step = dist;
                d->states[i] = DUO_FACED;
            } else {
                step = TURN_STEP;
            }
            if (d->riders[i].walk.turns_down != 0) {
                step *= -1;
            }
            d->riders[i].walk.talk_angle += step;
            d->riders[i].walk.turned = step;
            if (d->riders[i].movement == ACT_TURN_ABOUT && d->riders[i].walk.moved_through != 0) {
                d->riders[i].movement = ACT_STAND;
            }
            break;
        case DUO_FACED:
            ready++;
            if (ready == m->person_count) {
                answer = 3;
                if (duo_turns_to_player[d->scene * 2] == 0) {
                    d->riders[0].walk.moved_through = 1;
                }
                if (duo_turns_to_player[d->scene * 2 + 1] == 0) {
                    d->riders[1].walk.moved_through = 1;
                }
                if (m->talks_to == 0) {
                    d->states[0] = DUO_LISTEN;
                    d->states[1] = DUO_NEXT;
                } else {
                    d->states[1] = DUO_LISTEN;
                    d->states[0] = DUO_NEXT;
                }
            } else if (d->riders[i].movement == ACT_TURN_ABOUT && d->riders[i].walk.moved_through != 0) {
                d->riders[i].movement = ACT_STAND;
            }
            break;
        case DUO_LISTEN:
            if (m->talk == TALK_THEIR_TURN && d->riders[i].walk.moved_through != 0) {
                if (duo_has_script[d->scene * 2 + i] != 0) {
                    d->riders[i].movements = duo_scripts[d->scene * 2 + i];
                    DuoLastRankScript(d, i);
                    d->riders[i].movement = *d->riders[i].movements;
                    d->riders[i].movements++;
                } else {
                    d->timers[i] = 0;
                    DuoLastRankScript(d, i);
                }
                d->riders[i].walk.moved_through = 0;
                sound = duo_voices[d->scene][session->riders[0] * 2 + i];
                if (sound != 0) {
                    ChannelPlayFullLowEcho(sound, i + 1);
                }
                if (d->riders[i].movement == ACT_STAND) {
                    d->states[i] = DUO_STAY;
                    d->timers[i] = 0;
                } else {
                    d->states[i] = DUO_SPEAK;
                }
            }
            break;
        case DUO_SPEAK:
            if (duo_has_script[d->scene * 2 + i] != 0) {
                if (d->riders[i].walk.moved_through != 0) {
                    d->riders[i].walk.moved_through = 0;
                    next = *d->riders[i].movements;
                    if (next != SCRIPT_END) {
                        d->riders[i].movement = next;
                        d->riders[i].movements++;
                    } else {
                        d->states[i] = DUO_SPOKEN;
                        d->riders[i].movement = ACT_STAND;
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
            if (i == m->talks_to) {
                d->states[(i + 1) & 1] = DUO_LISTEN;
            }
            break;
        case DUO_WAIT:
            ready++;
            if (ready == m->person_count) {
                answer = 5;
                d->states[0] = DUO_LEAVE;
                d->states[1] = DUO_LEAVE;
            }
            break;
        case DUO_LEAVE:
            if (m->talk == 0) {
                d->phase = PHASE_BACK;
                if (duo_turns_to_player[d->scene * 2 + i] != 0) {
                    d->riders[i].walk.talk_target = BACK_LOOK;
                } else {
                    d->riders[i].walk.talk_target = BACK_READY;
                    d->riders[i].walk.moved_through = 1;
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
                d->riders[i].movement = ACT_STAND;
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
    Town *m;
    s32 i;
    s32 dist;
    s16 step;
    u8 ready;

    m = SceneMemory();
    ready = 0;
    for (i = 0; i < m->person_count; i++) {
        switch (d->riders[i].walk.talk_target) {
        case BACK_LOOK:
            step = AngleDistance(d->riders[i].walk.talk_angle, d->riders[i].walk.heading);
            if (step < 0) {
                d->riders[i].walk.turns_down = 1;
            } else {
                d->riders[i].walk.turns_down = 0;
            }
            d->riders[i].movement = ACT_TURN;
            d->riders[i].walk.moved_through = 1;
            if (ABS(step) >= TOO_FAR_ROUND) {
                d->riders[i].walk.talk_angle = (d->riders[i].walk.talk_angle + HALF_TURN) & (FULL_TURN - 1);
                ActorCut(d->riders[i].model);
                d->riders[i].movement = ACT_TURN_ABOUT;
                d->riders[i].walk.moved_through = 0;
                if (AngleDistance(d->riders[i].walk.talk_angle, d->riders[i].walk.heading) < 0) {
                    d->riders[i].walk.turns_down = 1;
                } else {
                    d->riders[i].walk.turns_down = 0;
                }
            }
            d->riders[i].walk.talk_target = BACK_TURN;
            break;
        case BACK_TURN:
            step = AngleDistance(d->riders[i].walk.talk_angle, d->riders[i].walk.heading);
            dist = ABS(step);
            if (dist < TURN_STEP) {
                if (d->riders[i].movement == ACT_TURN) {
                    d->riders[i].movement = ACT_STAND;
                }
                step = dist;
                d->riders[i].walk.talk_target = BACK_FACED;
            } else {
                step = TURN_STEP;
            }
            if (d->riders[i].walk.turns_down != 0) {
                step *= -1;
            }
            d->riders[i].walk.talk_angle += step;
            d->riders[i].walk.turned = step;
            if (d->riders[i].movement == ACT_TURN_ABOUT && d->riders[i].walk.moved_through != 0) {
                d->riders[i].movement = ACT_STAND;
            }
            break;
        case BACK_READY:
            ready++;
            break;
        case BACK_FACED:
            if (d->riders[i].walk.moved_through != 0) {
                d->riders[i].movement = ACT_STAND;
                ready++;
            }
            break;
        }
    }
    if (ready == m->person_count) {
        m->talk = 0;
        for (i = 0; i < m->person_count; i++) {
            d->riders[i].walk.angle = d->riders[i].walk.heading;
            d->riders[i].movement = d->riders[i].before_talk;
            ActorSetFace(d->riders[i].model, d->riders[i].kept_face);
        }
    }
}

/*
 * @routine 8002C798 DuoLastRankScript
 * WHAT IT DOES: Gives two of them another speech when the player is rider 3.
 * HOW: The first of scene 1 gets a short script and a mark over the head, the second of scene 6 only a script.
 * Entry: the task, which of the two. Exit: nothing.
 */
void DuoLastRankScript(Duo *d, s32 i) {
    if (d->scene == 1 && i == 0 && session->riders[0] == RIDER_THREE) {
        d->riders[i].movements = duo_script_other;
        d->riders[0].mark_place.y = FIX(0x30);
        PuffMake(d->riders[i].model, 0, 0x1F, duo_stay_frames[d->scene * 2 + i] - 4, &d->riders[i].mark_place, FIX(1), 0, 2, 0, 0);
    } else if (d->scene == 6 && i == 1 && session->riders[0] == RIDER_THREE) {
        d->riders[i].movements = duo_script_usual;
    }
}
