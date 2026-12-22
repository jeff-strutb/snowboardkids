/* What the persons of the town do on their way: each kind of act has a first run
 * and a routine that walks the path, stops for something now and then, and hands
 * over to the talk when the player speaks to the person. What a person does is
 * settled in the first tick of a step, all at once; until the last tick it is shown
 * part of the way (TownPersonShowPart), and what follows from the step comes then. */
#include "sbk2.h"
#include "town.h"

#define TALK_BEGINS 0x11
#define FULL_SIZE 0x10000
#define SHARP 0xAAB          /* a turn this wide is made at once */

/* What a person does (Townsperson.state). */
enum {
    PERSON_WALKS = 0,
    PERSON_TALKS = 0x14,
    PERSON_TURNS_BACK = 0x15,
    PERSON_STANDS = 0x44
};

/* The states of the acts, each kind of act with its own. */
enum {
    ACT_FIRST = 1,
    ACT_SECOND = 2,
    ACT_THIRD = 3,
    ACT_LOOK = 5,
    ACT_REST = 6,
    ACT_PAUSE = 7,
    ACT_MARKED = 8,
    ACT_HALT = 9,
    ACT_HOLD = 10
};

TASK_FITS(Townsperson);

extern u16 town_act_13_sounds[]; /* the persons' sounds in act 13 */
extern u16 town_act_14_sounds[]; /* in act 14 */
extern u16 town_move_sounds[]; /* in the act of three movements */

/*
 * @routine 80028BB0 TownActFaceStopInit
 * WHAT IT DOES: Starts the act of a person who stops once, with another face.
 * HOW: Clears its record, turns the model the way it goes and shows it. The wait before the stop is shortened by a random number.
 * Entry: the task. Exit: nothing.
 */
void TownActFaceStopInit(Townsperson *w) {
    if (TickWhole()) {
        w->state = PERSON_WALKS;
        w->last_state = 0;
        w->rounds = 0;
        w->timer = RandomNextSecond() & 0xF;
        TurnY(&w->walk.at, w->walk.angle);
    }
    TownPersonFirstFrame(w);
    if (TickLast()) {
        TaskSetStep(TownActFaceStop);
    }
}

/*
 * @routine 80028C08 TownActFaceStop
 * WHAT IT DOES: Walks a person who stops once, with another face.
 * HOW: After 120 steps it stops for one movement and three rounds of a second one, then goes on. When a talk begins it notes what it was doing and turns to it.
 * Entry: the task. Exit: nothing.
 */
void TownActFaceStop(Townsperson *w) {
    Town *scene;

    scene = SceneMemory();
    if (TickWhole()) {
        TownPersonStepBegins(w, w->walk.angle);
        if (w->state == ACT_LOOK) {
            switch (w->movement) {
            case 0x1B:
                if (w->rounds) {
                    w->movement = 0x1C;
                }
                break;
            case 0x1C:
                if (w->rounds == 3) {
                    w->movement = 4;
                    w->last_state = w->state;
                    w->state = PERSON_WALKS;
                    w->rounds = 0;
                    ActorSetFace(w->model, -1);
                }
                break;
            }
        } else if (TownPersonStep(w)) {
            w->leaves = 1;
        } else if (w->state == PERSON_WALKS) {
            if (w->timer >= 0) {
                w->timer++;
            }
            if (w->timer == 120) {
                w->last_state = w->state;
                w->timer = -1;
                w->state = ACT_LOOK;
                w->movement = 0x1B;
                ActorSetFace(w->model, 2);
            }
        }
    }
    TownPersonShowPart(w, w->walk.angle);
    if (!TickLast()) {
        return;
    }
    scene->person_x[0] = w->walk.at.t.x;
    scene->person_z[0] = w->walk.at.t.z;
    if (w->leaves) {
        TaskSetStep(TownPersonLeave);
    } else if (scene->talk == TALK_BEGINS) {
        w->before_talk = w->movement;
        w->state_before_talk = w->state;
        w->state = PERSON_TALKS;
        w->movement = 0;
        w->resume = TownActFaceStop;
        TaskSetStep(TownPersonTalk);
    }
}

/*
 * @routine 80028D90 TownActLongStopInit
 * WHAT IT DOES: Starts the act of a person who stops once for a while.
 * HOW: Clears its record, turns the model the way it goes and shows it. The wait before the stop is shortened by a random number.
 * Entry: the task. Exit: nothing.
 */
void TownActLongStopInit(Townsperson *w) {
    if (TickWhole()) {
        w->state = PERSON_WALKS;
        w->last_state = 0;
        w->rounds = 0;
        w->timer += RandomNextSecond() & 0xF;
        TurnY(&w->walk.at, w->walk.angle);
    }
    TownPersonFirstFrame(w);
    if (TickLast()) {
        TaskSetStep(TownActLongStop);
    }
}

/*
 * @routine 80028DF0 TownActLongStop
 * WHAT IT DOES: Walks a person who stops once for a while.
 * HOW: After 85 steps it stops for three movements, the second held for 60 steps, and goes on. When a talk begins it notes what it was doing and turns to it.
 * Entry: the task. Exit: nothing.
 */
void TownActLongStop(Townsperson *w) {
    Town *scene;

    scene = SceneMemory();
    if (TickWhole()) {
        TownPersonStepBegins(w, w->walk.angle);
        if (w->state == ACT_REST) {
            switch (w->movement) {
            case 0x18:
                if (w->rounds) {
                    w->movement = 0x19;
                }
                break;
            case 0x19:
                if (++w->timer == 60) {
                    w->timer = 0;
                    w->movement = 0x1A;
                }
                break;
            case 0x1A:
                if (w->rounds) {
                    w->movement = w->usual;
                    w->rounds = 0;
                    w->state = PERSON_WALKS;
                }
                break;
            }
        } else if (TownPersonStep(w)) {
            w->leaves = 1;
        } else if (w->state == PERSON_WALKS) {
            if (w->timer >= 0) {
                w->timer++;
            }
            if (w->timer == 85) {
                w->last_state = w->state;
                w->timer = -1;
                w->state = ACT_REST;
                w->movement = 0x18;
            }
        }
    }
    TownPersonShowPart(w, w->walk.angle);
    if (!TickLast()) {
        return;
    }
    scene->person_x[0] = w->walk.at.t.x;
    scene->person_z[0] = w->walk.at.t.z;
    if (w->leaves) {
        TaskSetStep(TownPersonLeave);
    } else if (scene->talk == TALK_BEGINS) {
        w->before_talk = w->movement;
        w->state_before_talk = w->state;
        w->state = PERSON_TALKS;
        w->movement = 0;
        w->resume = TownActLongStop;
        TaskSetStep(TownPersonTalk);
    }
}

/*
 * @routine 80028FAC TownActHurryInit
 * WHAT IT DOES: Starts the act of a person who halts with a mark overhead and hurries on.
 * HOW: Clears its record, turns the model the way it goes and shows it. Sets where the mark stands.
 * Entry: the task. Exit: nothing.
 */
void TownActHurryInit(Townsperson *w) {
    if (TickWhole()) {
        w->state = PERSON_WALKS;
        w->last_state = 0;
        w->rounds = 0;
        w->timer = 0;
        TurnY(&w->walk.at, w->walk.angle);
        w->mark_place.x = w->mark_place.z = 0;
        w->mark_place.y = 0x280000;
    }
    TownPersonFirstFrame(w);
    if (TickLast()) {
        TaskSetStep(TownActHurry);
    }
}

/*
 * @routine 8002900C TownActHurry
 * WHAT IT DOES: Walks a person who halts on the way to the path's seventeenth point.
 * HOW: A mark is put overhead there; after 16 steps the person goes on with another speed and movement. When a talk begins it notes what it was doing and turns to it.
 * Entry: the task. Exit: nothing.
 */
void TownActHurry(Townsperson *w) {
    Town *scene;

    scene = SceneMemory();
    if (TickWhole()) {
        TownPersonStepBegins(w, w->walk.angle);
        if (w->state == ACT_HALT) {
            if (++w->timer == 16) {
                w->timer = -1;
                w->state = PERSON_WALKS;
                w->movement = 4;
                w->usual = 4;
                w->walk.speed = 0x1D000;
            }
        } else if (TownPersonStep(w)) {
            w->leaves = 1;
        } else if (w->walk.next == 16 && w->timer >= 0) {
            w->state = ACT_HALT;
            w->movement = 0;
            PuffMake(w->model, 0, 6, 10, &w->mark_place, FULL_SIZE, 0, 2, 0, 0);
        }
    }
    TownPersonShowPart(w, w->walk.angle);
    if (!TickLast()) {
        return;
    }
    scene->person_x[0] = w->walk.at.t.x;
    scene->person_z[0] = w->walk.at.t.z;
    if (w->leaves) {
        TaskSetStep(TownPersonLeave);
    } else if (scene->talk == TALK_BEGINS) {
        w->before_talk = w->movement;
        w->state_before_talk = w->state;
        w->state = PERSON_TALKS;
        w->movement = 0;
        w->resume = TownActHurry;
        TaskSetStep(TownPersonTalk);
    }
}

/*
 * @routine 8002917C TownActPausesInit
 * WHAT IT DOES: Starts the act of a person who stops for one movement again and again.
 * HOW: Clears its record, turns the model the way it goes and shows it.
 * Entry: the task. Exit: nothing.
 */
void TownActPausesInit(Townsperson *w) {
    if (TickWhole()) {
        w->state = PERSON_WALKS;
        w->last_state = 0;
        w->rounds = 0;
        w->timer = 0;
        TurnY(&w->walk.at, w->walk.angle);
    }
    TownPersonFirstFrame(w);
    if (TickLast()) {
        TaskSetStep(TownActPauses);
    }
}

/*
 * @routine 800291CC TownActPauses
 * WHAT IT DOES: Walks a person who stops for one movement every 120 steps.
 * HOW: Counts, stops until the movement has come to its end, and goes on. When a talk begins it notes what it was doing and turns to it.
 * Entry: the task. Exit: nothing.
 */
void TownActPauses(Townsperson *w) {
    Town *scene;

    scene = SceneMemory();
    if (TickWhole()) {
        TownPersonStepBegins(w, w->walk.angle);
        if (w->state == ACT_PAUSE) {
            if (w->rounds) {
                w->movement = w->usual;
                w->state = PERSON_WALKS;
                w->rounds = 0;
            }
        } else if (TownPersonStep(w)) {
            w->leaves = 1;
        } else if (w->state == PERSON_WALKS) {
            if (++w->timer == 120) {
                w->last_state = w->state;
                w->state = ACT_PAUSE;
                w->timer = 0;
                w->movement = 0x16;
            }
        }
    }
    TownPersonShowPart(w, w->walk.angle);
    if (!TickLast()) {
        return;
    }
    scene->person_x[0] = w->walk.at.t.x;
    scene->person_z[0] = w->walk.at.t.z;
    if (w->leaves) {
        TaskSetStep(TownPersonLeave);
    } else if (scene->talk == TALK_BEGINS) {
        w->before_talk = w->movement;
        w->state_before_talk = w->state;
        w->state = PERSON_TALKS;
        w->movement = 0;
        w->resume = TownActPauses;
        TaskSetStep(TownPersonTalk);
    }
}

/*
 * @routine 80029300 TownActMarkedInit
 * WHAT IT DOES: Starts the act of a person who stops with a mark overhead and goes on at another speed.
 * HOW: Clears its record, turns the model the way it goes and shows it. Sets where the mark stands.
 * Entry: the task. Exit: nothing.
 */
void TownActMarkedInit(Townsperson *w) {
    if (TickWhole()) {
        w->state = PERSON_WALKS;
        w->last_state = 0;
        w->rounds = 0;
        w->timer = 0;
        w->mark_place.x = w->mark_place.z = 0;
        w->mark_place.y = 0x260000;
        TurnY(&w->walk.at, w->walk.angle);
    }
    TownPersonFirstFrame(w);
    if (TickLast()) {
        TaskSetStep(TownActMarked);
    }
}

/*
 * @routine 80029360 TownActMarked
 * WHAT IT DOES: Walks a person who stops with a mark overhead and goes on at another speed.
 * HOW: After 150 steps four movements follow, the second held for 60 steps. A talk ends the mark. When a talk begins it notes what it was doing and turns to it.
 * Entry: the task. Exit: nothing.
 */
void TownActMarked(Townsperson *w) {
    Town *scene;

    scene = SceneMemory();
    if (TickWhole()) {
        TownPersonStepBegins(w, w->walk.angle);
        if (w->state == ACT_MARKED) {
            switch (w->movement) {
            case 0xA:
                if (w->rounds) {
                    w->movement = 0xB;
                }
                break;
            case 0xB:
                if (++w->timer == 60) {
                    w->timer = -1;
                    w->movement = 0xC;
                }
                break;
            case 0xC:
                if (w->rounds) {
                    w->movement = 0x10;
                }
                break;
            case 0x10:
                if (w->rounds) {
                    w->rounds = 0;
                    w->movement = 4;
                    w->usual = 4;
                    w->walk.speed = 0x18000;
                    w->state = PERSON_WALKS;
                }
                break;
            }
        } else if (TownPersonStep(w)) {
            w->leaves = 1;
        } else if (w->state == PERSON_WALKS) {
            if (w->timer >= 0) {
                w->timer++;
            }
            if (w->timer == 150) {
                w->last_state = w->state;
                w->state = ACT_MARKED;
                w->movement = 0xA;
                w->timer = 0;
                PuffMake(w->model, 0, 7, 45, &w->mark_place, FULL_SIZE, 0, 2, 0, 0);
            }
        }
    }
    TownPersonShowPart(w, w->walk.angle);
    if (!TickLast()) {
        return;
    }
    scene->person_x[0] = w->walk.at.t.x;
    scene->person_z[0] = w->walk.at.t.z;
    if (w->leaves) {
        TaskSetStep(TownPersonLeave);
    } else if (scene->talk == TALK_BEGINS) {
        scene->mark_ends = 1;
        w->before_talk = w->movement;
        w->state_before_talk = w->state;
        w->state = PERSON_TALKS;
        w->movement = 0;
        w->resume = TownActMarked;
        TaskSetStep(TownPersonTalk);
    }
}

/*
 * @routine 80029584 TownActWalkFaceInit
 * WHAT IT DOES: Starts the act of a person who only walks, with another face.
 * HOW: Clears its record, turns the model the way it goes and shows it.
 * Entry: the task. Exit: nothing.
 */
void TownActWalkFaceInit(Townsperson *w) {
    if (TickWhole()) {
        w->state = PERSON_WALKS;
        w->last_state = 0;
        w->rounds = 0;
        w->timer = 0;
        TurnY(&w->walk.at, w->walk.angle);
        ActorSetFace(w->model, 4);
    }
    TownPersonFirstFrame(w);
    if (TickLast()) {
        TaskSetStep(TownActWalk);
    }
}

/*
 * @routine 800295E0 TownActWalkInit
 * WHAT IT DOES: Starts the act of a person who only walks.
 * HOW: Clears its record, turns the model the way it goes and shows it.
 * Entry: the task. Exit: nothing.
 */
void TownActWalkInit(Townsperson *w) {
    if (TickWhole()) {
        w->state = PERSON_WALKS;
        w->last_state = 0;
        w->rounds = 0;
        w->timer = 0;
        TurnY(&w->walk.at, w->walk.angle);
    }
    TownPersonFirstFrame(w);
    if (TickLast()) {
        TaskSetStep(TownActWalk);
    }
}

/*
 * @routine 80029630 TownActWalkInitAgain
 * WHAT IT DOES: Starts the act of a person who only walks: a second one like TownActWalkInit.
 * HOW: Clears its record, turns the model the way it goes and shows it.
 * Entry: the task. Exit: nothing.
 */
void TownActWalkInitAgain(Townsperson *w) {
    if (TickWhole()) {
        w->state = PERSON_WALKS;
        w->last_state = 0;
        w->rounds = 0;
        w->timer = 0;
        TurnY(&w->walk.at, w->walk.angle);
    }
    TownPersonFirstFrame(w);
    if (TickLast()) {
        TaskSetStep(TownActWalk);
    }
}

/*
 * @routine 80029680 TownActWalkMarkedInit
 * WHAT IT DOES: Starts the act of a person who only walks, with a mark overhead all the way and another face.
 * HOW: Clears its record, turns the model the way it goes and shows it. The mark has no end of its own.
 * Entry: the task. Exit: nothing.
 */
void TownActWalkMarkedInit(Townsperson *w) {
    if (TickWhole()) {
        w->state = PERSON_WALKS;
        w->last_state = 0;
        w->rounds = 0;
        w->mark_place.x = w->mark_place.z = 0;
        w->mark_place.y = 0x260000;
        PuffMake(w->model, 0, 0x29, -1, &w->mark_place, FULL_SIZE, 0, 2, 0, 0);
        w->timer = 0;
        TurnY(&w->walk.at, w->walk.angle);
        ActorSetFace(w->model, 1);
    }
    TownPersonFirstFrame(w);
    if (TickLast()) {
        TaskSetStep(TownActWalk);
    }
}

/*
 * @routine 80029724 TownActWalkOtherMarkInit
 * WHAT IT DOES: Starts the act of a person who only walks, with another mark overhead all the way.
 * HOW: Clears its record, turns the model the way it goes and shows it. The mark has no end of its own; the second person changes face as well.
 * Entry: the task. Exit: nothing.
 */
void TownActWalkOtherMarkInit(Townsperson *w) {
    if (TickWhole()) {
        w->state = PERSON_WALKS;
        w->last_state = 0;
        w->rounds = 0;
        w->mark_place.x = w->mark_place.z = 0;
        w->mark_place.y = 0x260000;
        PuffMake(w->model, 0, 9, -1, &w->mark_place, FULL_SIZE, 0, 2, 0, 0);
        w->timer = 0;
        TurnY(&w->walk.at, w->walk.angle);
        if (w->who == 1) {
            ActorSetFace(w->model, 0);
        }
    }
    TownPersonFirstFrame(w);
    if (TickLast()) {
        TaskSetStep(TownActWalk);
    }
}

/*
 * @routine 800297D8 TownActCallFaceInit
 * WHAT IT DOES: Starts the act of a person who walks and calls out once, with another face.
 * HOW: Clears its record, turns the model the way it goes and shows it. The call comes after 19 to 50 steps.
 * Entry: the task. Exit: nothing.
 */
void TownActCallFaceInit(Townsperson *w) {
    if (TickWhole()) {
        w->state = PERSON_WALKS;
        w->last_state = 0;
        w->rounds = 0;
        w->timer = (RandomNextSecond() & 0x1F) + 20;
        TurnY(&w->walk.at, w->walk.angle);
        ActorSetFace(w->model, 4);
    }
    TownPersonFirstFrame(w);
    if (TickLast()) {
        TaskSetStep(TownActWalk);
    }
}

/*
 * @routine 80029840 TownActCallInit
 * WHAT IT DOES: Starts the act of a person who walks and calls out once.
 * HOW: Clears its record, turns the model the way it goes and shows it. The call comes after 19 to 50 steps.
 * Entry: the task. Exit: nothing.
 */
void TownActCallInit(Townsperson *w) {
    if (TickWhole()) {
        w->state = PERSON_WALKS;
        w->last_state = 0;
        w->rounds = 0;
        w->timer = (RandomNextSecond() & 0x1F) + 20;
        TurnY(&w->walk.at, w->walk.angle);
    }
    TownPersonFirstFrame(w);
    if (TickLast()) {
        TaskSetStep(TownActWalk);
    }
}

/*
 * @routine 8002989C TownActCallInitSecond
 * WHAT IT DOES: Starts the act of a person who walks and calls out once: a second one like TownActCallInit.
 * HOW: Clears its record, turns the model the way it goes and shows it. The call comes after 19 to 50 steps.
 * Entry: the task. Exit: nothing.
 */
void TownActCallInitSecond(Townsperson *w) {
    if (TickWhole()) {
        w->state = PERSON_WALKS;
        w->last_state = 0;
        w->rounds = 0;
        w->timer = (RandomNextSecond() & 0x1F) + 20;
        TurnY(&w->walk.at, w->walk.angle);
    }
    TownPersonFirstFrame(w);
    if (TickLast()) {
        TaskSetStep(TownActWalk);
    }
}

/*
 * @routine 800298F8 TownActCallInitThird
 * WHAT IT DOES: Starts the act of a person who walks and calls out once: a third one like TownActCallInit.
 * HOW: Clears its record, turns the model the way it goes and shows it. The call comes after 19 to 50 steps.
 * Entry: the task. Exit: nothing.
 */
void TownActCallInitThird(Townsperson *w) {
    if (TickWhole()) {
        w->state = PERSON_WALKS;
        w->last_state = 0;
        w->rounds = 0;
        w->timer = (RandomNextSecond() & 0x1F) + 20;
        TurnY(&w->walk.at, w->walk.angle);
    }
    TownPersonFirstFrame(w);
    if (TickLast()) {
        TaskSetStep(TownActWalk);
    }
}

/*
 * @routine 80029954 TownActWalk
 * WHAT IT DOES: Walks a person who only walks, and calls out once if a timer is set.
 * HOW: Counts the timer down; at 1 the call sounds. In act 9 the movement never counts as ended. When a talk begins it notes what it was doing and turns to it.
 * Entry: the task. Exit: nothing.
 */
void TownActWalk(Townsperson *w) {
    Town *scene;

    scene = SceneMemory();
    if (TickWhole()) {
        TownPersonStepBegins(w, w->walk.angle);
        if (TownPersonStep(w)) {
            w->leaves = 1;
        }
    }
    TownPersonShowPart(w, w->walk.angle);
    if (!TickLast()) {
        return;
    }
    scene->person_x[0] = w->walk.at.t.x;
    scene->person_z[0] = w->walk.at.t.z;
    if (w->timer != 0) {
        w->timer--;
        if (w->timer == 1) {
            TownPersonCall(w);
        }
    }
    if (w->leaves) {
        TaskSetStep(TownPersonLeave);
    } else if (scene->talk == TALK_BEGINS) {
        w->before_talk = w->movement;
        w->state_before_talk = w->state;
        w->state = PERSON_TALKS;
        w->movement = 0;
        w->resume = TownActWalk;
        TaskSetStep(TownPersonTalk);
    }
    if (w->act == 9) {
        w->rounds = 0;
    }
}

/*
 * @routine 80029A54 TownActThreeMovesInit
 * WHAT IT DOES: Starts the act of a person who stops for three movements again and again.
 * HOW: Clears its record, turns the model the way it goes and shows it.
 * Entry: the task. Exit: nothing.
 */
void TownActThreeMovesInit(Townsperson *w) {
    if (TickWhole()) {
        w->state = PERSON_WALKS;
        w->last_state = 0;
        w->rounds = 0;
        w->timer = 0;
        TurnY(&w->walk.at, w->walk.angle);
    }
    TownPersonFirstFrame(w);
    if (TickLast()) {
        TaskSetStep(TownActThreeMoves);
    }
}

/*
 * @routine 80029AA4 TownActThreeMoves
 * WHAT IT DOES: Walks a person who stops for three movements every 120 steps.
 * HOW: The second movement is held for 30 steps. When a talk begins it notes what it was doing and turns to it.
 * Entry: the task. Exit: nothing.
 */
void TownActThreeMoves(Townsperson *w) {
    Town *scene;

    scene = SceneMemory();
    if (TickWhole()) {
        TownPersonStepBegins(w, w->walk.angle);
        if (w->state == ACT_HOLD) {
            switch (w->movement) {
            case 0x10:
                if (w->rounds) {
                    w->movement = 0x11;
                }
                break;
            case 0x11:
                if (++w->timer == 30) {
                    w->timer = 0;
                    w->movement = 0x12;
                }
                break;
            case 0x12:
                if (w->rounds) {
                    w->state = PERSON_WALKS;
                    w->movement = w->usual;
                }
                break;
            }
        } else if (TownPersonStep(w)) {
            w->leaves = 1;
        } else if (w->state == PERSON_WALKS) {
            if (++w->timer == 120) {
                w->state = ACT_HOLD;
                w->timer = 0;
                w->movement = 0x10;
            }
        }
    }
    TownPersonShowPart(w, w->walk.angle);
    if (!TickLast()) {
        return;
    }
    scene->person_x[0] = w->walk.at.t.x;
    scene->person_z[0] = w->walk.at.t.z;
    if (w->leaves) {
        TaskSetStep(TownPersonLeave);
    } else if (scene->talk == TALK_BEGINS) {
        w->before_talk = w->movement;
        w->state_before_talk = w->state;
        w->state = PERSON_TALKS;
        w->movement = 0;
        w->resume = TownActThreeMoves;
        TaskSetStep(TownPersonTalk);
    }
}

/*
 * @routine 80029C40 TownActThreeMovesSoundInit
 * WHAT IT DOES: Starts the act of a person who stops for three movements with a sound.
 * HOW: Clears its record, turns the model the way it goes and shows it.
 * Entry: the task. Exit: nothing.
 */
void TownActThreeMovesSoundInit(Townsperson *w) {
    if (TickWhole()) {
        w->state = PERSON_WALKS;
        w->last_state = 0;
        w->rounds = 0;
        w->timer = 0;
        TurnY(&w->walk.at, w->walk.angle);
    }
    TownPersonFirstFrame(w);
    if (TickLast()) {
        TaskSetStep(TownActThreeMovesSound);
    }
}

/*
 * @routine 80029C90 TownActThreeMovesSound
 * WHAT IT DOES: Walks a person who stops for three movements every 75 steps, with a sound shortly before.
 * HOW: The first and the last movement run to their end, the middle one is held for 90 steps. The sixth person has a face and a sound more, the seventh and up have other movements. This act takes no talk.
 * Entry: the task. Exit: nothing.
 */
void TownActThreeMovesSound(Townsperson *w) {
    Town *scene;

    scene = SceneMemory();
    if (TickWhole()) {
        TownPersonStepBegins(w, w->walk.angle);
        switch (w->state) {
        case ACT_FIRST:
            if (w->rounds) {
                w->movement++;
                w->state = ACT_SECOND;
                if (w->who == 5) {
                    SoundOnceFullLowEcho(0xD6);
                }
            }
            break;
        case ACT_SECOND:
            if (++w->timer == 90) {
                w->timer = 0;
                w->state = ACT_THIRD;
                w->movement++;
            }
            break;
        case ACT_THIRD:
            if (w->rounds) {
                w->state = PERSON_WALKS;
                w->movement = w->usual;
                ActorSetFace(w->model, -1);
            }
            break;
        default:
            if (TownPersonStep(w)) {
                w->leaves = 1;
            } else if (w->state == PERSON_WALKS) {
                w->timer++;
                if (w->timer == 75) {
                    w->state = ACT_FIRST;
                    w->timer = 0;
                    w->movement = 0x16;
                    if (w->who >= 6) {
                        w->movement = 0xA;
                    }
                    if (w->who == 5) {
                        ActorSetFace(w->model, 0);
                    }
                } else if (w->timer == 55) {
                    TownPersonMoveSound(w);
                }
            }
            break;
        }
    }
    TownPersonShowPart(w, w->walk.angle);
    if (!TickLast()) {
        return;
    }
    scene->person_x[0] = w->walk.at.t.x;
    scene->person_z[0] = w->walk.at.t.z;
    if (w->leaves) {
        TaskSetStep(TownPersonLeave);
    }
}

/*
 * @routine 80029E58 TownActOtherMovesInit
 * WHAT IT DOES: Starts the act of a person who stops for three other movements again and again.
 * HOW: Clears its record, turns the model the way it goes and shows it.
 * Entry: the task. Exit: nothing.
 */
void TownActOtherMovesInit(Townsperson *w) {
    if (TickWhole()) {
        w->state = PERSON_WALKS;
        w->last_state = 0;
        w->rounds = 0;
        w->timer = 0;
        TurnY(&w->walk.at, w->walk.angle);
    }
    TownPersonFirstFrame(w);
    if (TickLast()) {
        TaskSetStep(TownActOtherMoves);
    }
}

/*
 * @routine 80029EA8 TownActOtherMoves
 * WHAT IT DOES: Walks a person who stops for three other movements every 120 steps.
 * HOW: The second movement is held for 45 steps. When a talk begins it notes what it was doing and turns to it.
 * Entry: the task. Exit: nothing.
 */
void TownActOtherMoves(Townsperson *w) {
    Town *scene;

    scene = SceneMemory();
    if (TickWhole()) {
        TownPersonStepBegins(w, w->walk.angle);
        if (w->state == ACT_FIRST) {
            switch (w->movement) {
            case 0x13:
                if (w->rounds) {
                    w->movement = 0x14;
                }
                break;
            case 0x14:
                if (++w->timer == 45) {
                    w->timer = 0;
                    w->movement = 0x15;
                }
                break;
            case 0x15:
                if (w->rounds) {
                    w->state = PERSON_WALKS;
                    w->movement = w->usual;
                }
                break;
            }
        } else if (TownPersonStep(w)) {
            w->leaves = 1;
        } else if (w->state == PERSON_WALKS) {
            if (++w->timer == 120) {
                w->state = ACT_FIRST;
                w->timer = 0;
                w->movement = 0x13;
            }
        }
    }
    TownPersonShowPart(w, w->walk.angle);
    if (!TickLast()) {
        return;
    }
    scene->person_x[0] = w->walk.at.t.x;
    scene->person_z[0] = w->walk.at.t.z;
    if (w->leaves) {
        TaskSetStep(TownPersonLeave);
    } else if (scene->talk == TALK_BEGINS) {
        w->before_talk = w->movement;
        w->state_before_talk = w->state;
        w->state = PERSON_TALKS;
        w->movement = 0;
        w->resume = TownActOtherMoves;
        TaskSetStep(TownPersonTalk);
    }
}

/*
 * @routine 8002A044 TownPersonCall
 * WHAT IT DOES: Lets the person call out.
 * HOW: The sound goes by the act, and in acts 13 and 14 by the person.
 * Entry: the task. Exit: nothing.
 */
void TownPersonCall(Townsperson *w) {
    w->timer = 0;
    switch (w->act) {
    case 11:
        SoundOnceFullLowEcho(0xB2);
        break;
    case 12:
        SoundOnceFullLowEcho(0x112);
        break;
    case 13:
        SoundOnceFullLowEcho(town_act_13_sounds[w->who]);
        break;
    case 14:
        SoundOnceFullLowEcho(town_act_14_sounds[w->who]);
        break;
    }
}

/*
 * @routine 8002A0DC TownPersonMoveSound
 * WHAT IT DOES: Plays the person's sound of the act of three movements.
 * HOW: Takes it from a table.
 * Entry: the task. Exit: nothing.
 */
void TownPersonMoveSound(Townsperson *w) {
    SoundOnceFullLowEcho(town_move_sounds[w->who]);
}

/*
 * @routine 8002A108 TownActSimpleInit
 * WHAT IT DOES: Starts the act of a person who only walks, the simplest one. Nothing is known to reach it.
 * HOW: Clears its record, turns the model the way it goes and shows it.
 * Entry: the task. Exit: nothing.
 */
void TownActSimpleInit(Townsperson *w) {
    if (TickWhole()) {
        w->state = PERSON_WALKS;
        w->last_state = 0;
        w->rounds = 0;
        TurnY(&w->walk.at, w->walk.angle);
    }
    TownPersonFirstFrame(w);
    if (TickLast()) {
        TaskSetStep(TownActSimple);
    }
}

/*
 * @routine 8002A154 TownActSimple
 * WHAT IT DOES: Walks a person who only walks and can be talked to.
 * HOW: As the other acts, with nothing on the way. A talk may begin even at the path's end.
 * Entry: the task. Exit: nothing.
 */
void TownActSimple(Townsperson *w) {
    Town *scene;

    scene = SceneMemory();
    if (TickWhole()) {
        TownPersonStepBegins(w, w->walk.angle);
        if (TownPersonStep(w)) {
            w->leaves = 1;
        }
    }
    TownPersonShowPart(w, w->walk.angle);
    if (!TickLast()) {
        return;
    }
    scene->person_x[0] = w->walk.at.t.x;
    scene->person_z[0] = w->walk.at.t.z;
    if (w->leaves) {
        TaskSetStep(TownPersonLeave);
    }
    if (scene->talk == TALK_BEGINS) {
        w->before_talk = w->movement;
        w->state_before_talk = w->state;
        w->state = PERSON_TALKS;
        w->movement = 0;
        w->resume = TownActSimple;
        TaskSetStep(TownPersonTalk);
    }
}

/*
 * @routine 8002A1F8 TownActNothing
 * WHAT IT DOES: Does nothing. Nothing is known to reach it.
 * HOW: Its body is empty.
 * Entry: nothing. Exit: nothing.
 */
void TownActNothing(void) {
}

/*
 * @routine 8002A200 TownPersonTalk
 * WHAT IT DOES: Runs a person who is talking with the player.
 * HOW: Turns to the player and talks, then turns back; when the talk is over the act goes on where it was.
 * Entry: the task. Exit: nothing.
 */
void TownPersonTalk(Townsperson *w) {
    Town *scene;

    scene = SceneMemory();
    if (TickWhole()) {
        if (w->state == PERSON_TALKS && (scene->talk & 0xF) == 1) {
            TownPersonStepBegins(w, w->walk.angle);
        } else {
            TownPersonStepBegins(w, w->walk.talk_angle);
        }
        switch (w->state) {
        case PERSON_TALKS:
            TownPersonTalkStep(w);
            TurnY(&w->walk.at, w->walk.talk_angle);
            break;
        case PERSON_TURNS_BACK:
            TownPersonTurnBack(w);
            TurnY(&w->walk.at, w->walk.talk_angle);
            break;
        }
    }
    TownPersonShowPart(w, w->walk.talk_angle);
    if (TickLast() && scene->talk == 0) {
        TaskSetStep(w->resume);
    }
}

/*
 * @routine 8002A290 TownPersonFirstFrame
 * WHAT IT DOES: Shows a person for the first step of an act.
 * HOW: Places the model, starts its movement and draws it.
 * Entry: the task. Exit: nothing.
 */
void TownPersonFirstFrame(Townsperson *w) {
    ActorSetPlace(w->model, &w->walk.at);
    if (TickWhole()) {
        ActorPlay(w->model, w->movement);
    }
    ActorDraw(w->model);
}

/*
 * TownPersonStepBegins: notes where a person stands and how it is turned before a step moves it.
 */
void TownPersonStepBegins(Townsperson *w, s16 turn) {
    w->leaves = 0;
    w->step_from = w->walk.at.t;
    w->step_turn = turn;
}

/*
 * TownPersonShowPart: shows a person whose step was settled in the step's first tick. In the last tick it
 * stands where the step has brought it, before that part of the way there. A sharp turn is made at once.
 * Entry: the person, how it is turned after the step.
 */
void TownPersonShowPart(Townsperson *w, s16 turn) {
    Xform to;
    s16 off;

    off = AngleDistance(w->step_turn, turn);
    if (TickWhole() && (off <= -SHARP || off >= SHARP)) {
        ActorCut(w->model);
    }
    if (!TickLast()) {
        to = w->walk.at;
        if (off > -SHARP && off < SHARP) {
            TurnY(&w->walk.at, w->step_turn + TickPart(off));
        }
        w->walk.at.t.x = w->step_from.x + TickPart(to.t.x - w->step_from.x);
        w->walk.at.t.y = w->step_from.y + TickPart(to.t.y - w->step_from.y);
        w->walk.at.t.z = w->step_from.z + TickPart(to.t.z - w->step_from.z);
        TownPersonShow(w);
        w->walk.at = to;
    } else {
        TownPersonShow(w);
    }
}

/*
 * @routine 8002A2D0 TownPersonShow
 * WHAT IT DOES: Shows a person.
 * HOW: Places the model, starts a movement that has changed, moves the model on and counts the movement's rounds. Movement 0x98 is followed by another at its end.
 * Entry: the task. Exit: nothing.
 */
void TownPersonShow(Townsperson *w) {
    s32 ended;

    ActorSetPlace(w->model, &w->walk.at);
    if (w->movement != w->shown) {
        w->shown = w->movement;
        ActorPlay(w->model, w->movement);
        w->rounds = 0;
    }
    if (w->rounds != -1) {
        ended = ActorStep(w->model);
    } else {
        ended = 0;
    }
    if (ended) {
        w->walk.moved_through = 1;
        w->rounds = (w->rounds & 0x7F) + 1;
        if (w->movement == 0x98) {
            if (w->state == 2) {
                w->movement = 0x90;
            } else {
                w->movement = w->usual;
            }
        }
    }
    ActorDraw(w->model);
}
