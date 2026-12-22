/* What the persons of the town do on their way: each kind of act has a first run
 * and a routine that walks the path, stops for something now and then, and hands
 * over to the talk when the player speaks to the person. */
#include "sbk2.h"

#define TALK_BEGINS 0x11
#define FULL_SIZE 0x10000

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

extern u16 town_act_13_sounds[]; /* the persons' sounds in act 13 */
extern u16 town_act_14_sounds[]; /* in act 14 */
extern u16 town_move_sounds[]; /* in the act of three movements */

u8 RandomNextSecond(void);
void ActorSetFace(void *model, s8 face);
void ActorSetPlace(void *model, Xform *at);
void ActorPlay(void *model, s16 movement);
s32 ActorStep(void *model);
void ActorDraw(void *model);
s32 PuffMake(void *model, s16 part, s16 mark, s16 frames, Vec3i *at, s32 scale, s8 flip, u8 kind, u8 id, s16 turn);
void SoundOnceFullLowEcho(s32 sound);
void TurnY(Xform *to, u16 angle);
void TaskSetStep();
s32 TownPersonStep(Townsperson *w);
void TownPersonTalkStep(Townsperson *w);
void TownPersonTurnBack(Townsperson *w);
void TownPersonLeave(Townsperson *w);
void TownActFaceStop(Townsperson *w);
void TownActLongStop(Townsperson *w);
void TownActHurry(Townsperson *w);
void TownActPauses(Townsperson *w);
void TownActMarked(Townsperson *w);
void TownActWalk(Townsperson *w);
void TownActThreeMoves(Townsperson *w);
void TownActThreeMovesSound(Townsperson *w);
void TownActOtherMoves(Townsperson *w);
void TownPersonCall(Townsperson *w);
void TownPersonMoveSound(Townsperson *w);
void TownActSimple(Townsperson *w);
void TownPersonTalk(Townsperson *w);
void TownPersonFirstFrame(Townsperson *w);
void TownPersonShow(Townsperson *w);

/*
 * @routine 80028BB0 TownActFaceStopInit
 * WHAT IT DOES: Starts the act of a person who stops once, with another face.
 * HOW: Clears its record, turns the model the way it goes and shows it. The wait before the stop is shortened by a random number.
 * Entry: the task. Exit: nothing.
 */
void TownActFaceStopInit(Townsperson *w) {
    w->state = PERSON_WALKS;
    w->last_state = 0;
    w->rounds = 0;
    w->timer = RandomNextSecond() & 0xF;
    TurnY(&w->walk.at, w->walk.angle);
    TownPersonFirstFrame(w);
    TaskSetStep(TownActFaceStop);
}

/*
 * @routine 80028C08 TownActFaceStop
 * WHAT IT DOES: Walks a person who stops once, with another face.
 * HOW: After 120 frames it stops for one movement and three rounds of a second one, then goes on. When a talk begins it notes what it was doing and turns to it.
 * Entry: the task. Exit: nothing.
 */
void TownActFaceStop(Townsperson *w) {
    TownScene *scene;
    u8 gone;

    scene = SceneMemory();
    gone = 0;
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
        TaskSetStep(TownPersonLeave);
        gone = 1;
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
    TownPersonShow(w);
    scene->person_place.x = w->walk.at.t.x;
    scene->person_place.z = w->walk.at.t.z;
    if (scene->talk == TALK_BEGINS && !gone) {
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
    w->state = PERSON_WALKS;
    w->last_state = 0;
    w->rounds = 0;
    w->timer += RandomNextSecond() & 0xF;
    TurnY(&w->walk.at, w->walk.angle);
    TownPersonFirstFrame(w);
    TaskSetStep(TownActLongStop);
}

/*
 * @routine 80028DF0 TownActLongStop
 * WHAT IT DOES: Walks a person who stops once for a while.
 * HOW: After 85 frames it stops for three movements, the second held for 60 frames, and goes on. When a talk begins it notes what it was doing and turns to it.
 * Entry: the task. Exit: nothing.
 */
void TownActLongStop(Townsperson *w) {
    TownScene *scene;
    u8 gone;

    scene = SceneMemory();
    gone = 0;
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
        TaskSetStep(TownPersonLeave);
        gone = 1;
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
    TownPersonShow(w);
    scene->person_place.x = w->walk.at.t.x;
    scene->person_place.z = w->walk.at.t.z;
    if (scene->talk == TALK_BEGINS && !gone) {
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
    w->state = PERSON_WALKS;
    w->last_state = 0;
    w->rounds = 0;
    w->timer = 0;
    TurnY(&w->walk.at, w->walk.angle);
    TownPersonFirstFrame(w);
    w->mark_place.x = w->mark_place.z = 0;
    w->mark_place.y = 0x280000;
    TaskSetStep(TownActHurry);
}

/*
 * @routine 8002900C TownActHurry
 * WHAT IT DOES: Walks a person who halts on the way to the path's seventeenth point.
 * HOW: A mark is put overhead there; after 16 frames the person goes on with another speed and movement. When a talk begins it notes what it was doing and turns to it.
 * Entry: the task. Exit: nothing.
 */
void TownActHurry(Townsperson *w) {
    TownScene *scene;
    u8 gone;

    scene = SceneMemory();
    gone = 0;
    if (w->state == ACT_HALT) {
        if (++w->timer == 16) {
            w->timer = -1;
            w->state = PERSON_WALKS;
            w->movement = 4;
            w->usual = 4;
            w->walk.speed = 0x1D000;
        }
    } else if (TownPersonStep(w)) {
        TaskSetStep(TownPersonLeave);
        gone = 1;
    } else if (w->walk.next == 16 && w->timer >= 0) {
        w->state = ACT_HALT;
        w->movement = 0;
        PuffMake(w->model, 0, 6, 10, &w->mark_place, FULL_SIZE, 0, 2, 0, 0);
    }
    TownPersonShow(w);
    scene->person_place.x = w->walk.at.t.x;
    scene->person_place.z = w->walk.at.t.z;
    if (scene->talk == TALK_BEGINS && !gone) {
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
    w->state = PERSON_WALKS;
    w->last_state = 0;
    w->rounds = 0;
    w->timer = 0;
    TurnY(&w->walk.at, w->walk.angle);
    TownPersonFirstFrame(w);
    TaskSetStep(TownActPauses);
}

/*
 * @routine 800291CC TownActPauses
 * WHAT IT DOES: Walks a person who stops for one movement every 120 frames.
 * HOW: Counts, stops until the movement has come to its end, and goes on. When a talk begins it notes what it was doing and turns to it.
 * Entry: the task. Exit: nothing.
 */
void TownActPauses(Townsperson *w) {
    TownScene *scene;
    u8 gone;

    scene = SceneMemory();
    gone = 0;
    if (w->state == ACT_PAUSE) {
        if (w->rounds) {
            w->movement = w->usual;
            w->state = PERSON_WALKS;
            w->rounds = 0;
        }
    } else if (TownPersonStep(w)) {
        TaskSetStep(TownPersonLeave);
        gone = 1;
    } else if (w->state == PERSON_WALKS) {
        if (++w->timer == 120) {
            w->last_state = w->state;
            w->state = ACT_PAUSE;
            w->timer = 0;
            w->movement = 0x16;
        }
    }
    TownPersonShow(w);
    scene->person_place.x = w->walk.at.t.x;
    scene->person_place.z = w->walk.at.t.z;
    if (scene->talk == TALK_BEGINS && !gone) {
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
    w->state = PERSON_WALKS;
    w->last_state = 0;
    w->rounds = 0;
    w->timer = 0;
    w->mark_place.x = w->mark_place.z = 0;
    w->mark_place.y = 0x260000;
    TurnY(&w->walk.at, w->walk.angle);
    TownPersonFirstFrame(w);
    TaskSetStep(TownActMarked);
}

/*
 * @routine 80029360 TownActMarked
 * WHAT IT DOES: Walks a person who stops with a mark overhead and goes on at another speed.
 * HOW: After 150 frames four movements follow, the second held for 60 frames. A talk ends the mark. When a talk begins it notes what it was doing and turns to it.
 * Entry: the task. Exit: nothing.
 */
void TownActMarked(Townsperson *w) {
    TownScene *scene;
    u8 gone;

    scene = SceneMemory();
    gone = 0;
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
        TaskSetStep(TownPersonLeave);
        gone = 1;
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
    TownPersonShow(w);
    scene->person_place.x = w->walk.at.t.x;
    scene->person_place.z = w->walk.at.t.z;
    if (scene->talk == TALK_BEGINS && !gone) {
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
    w->state = PERSON_WALKS;
    w->last_state = 0;
    w->rounds = 0;
    w->timer = 0;
    TurnY(&w->walk.at, w->walk.angle);
    ActorSetFace(w->model, 4);
    TownPersonFirstFrame(w);
    TaskSetStep(TownActWalk);
}

/*
 * @routine 800295E0 TownActWalkInit
 * WHAT IT DOES: Starts the act of a person who only walks.
 * HOW: Clears its record, turns the model the way it goes and shows it.
 * Entry: the task. Exit: nothing.
 */
void TownActWalkInit(Townsperson *w) {
    w->state = PERSON_WALKS;
    w->last_state = 0;
    w->rounds = 0;
    w->timer = 0;
    TurnY(&w->walk.at, w->walk.angle);
    TownPersonFirstFrame(w);
    TaskSetStep(TownActWalk);
}

/*
 * @routine 80029630 TownActWalkInitAgain
 * WHAT IT DOES: Starts the act of a person who only walks: a second one like TownActWalkInit.
 * HOW: Clears its record, turns the model the way it goes and shows it.
 * Entry: the task. Exit: nothing.
 */
void TownActWalkInitAgain(Townsperson *w) {
    w->state = PERSON_WALKS;
    w->last_state = 0;
    w->rounds = 0;
    w->timer = 0;
    TurnY(&w->walk.at, w->walk.angle);
    TownPersonFirstFrame(w);
    TaskSetStep(TownActWalk);
}

/*
 * @routine 80029680 TownActWalkMarkedInit
 * WHAT IT DOES: Starts the act of a person who only walks, with a mark overhead all the way and another face.
 * HOW: Clears its record, turns the model the way it goes and shows it. The mark has no end of its own.
 * Entry: the task. Exit: nothing.
 */
void TownActWalkMarkedInit(Townsperson *w) {
    w->state = PERSON_WALKS;
    w->last_state = 0;
    w->rounds = 0;
    w->mark_place.x = w->mark_place.z = 0;
    w->mark_place.y = 0x260000;
    PuffMake(w->model, 0, 0x29, -1, &w->mark_place, FULL_SIZE, 0, 2, 0, 0);
    w->timer = 0;
    TurnY(&w->walk.at, w->walk.angle);
    ActorSetFace(w->model, 1);
    TownPersonFirstFrame(w);
    TaskSetStep(TownActWalk);
}

/*
 * @routine 80029724 TownActWalkOtherMarkInit
 * WHAT IT DOES: Starts the act of a person who only walks, with another mark overhead all the way.
 * HOW: Clears its record, turns the model the way it goes and shows it. The mark has no end of its own; the second person changes face as well.
 * Entry: the task. Exit: nothing.
 */
void TownActWalkOtherMarkInit(Townsperson *w) {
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
    TownPersonFirstFrame(w);
    TaskSetStep(TownActWalk);
}

/*
 * @routine 800297D8 TownActCallFaceInit
 * WHAT IT DOES: Starts the act of a person who walks and calls out once, with another face.
 * HOW: Clears its record, turns the model the way it goes and shows it. The call comes after 19 to 50 frames.
 * Entry: the task. Exit: nothing.
 */
void TownActCallFaceInit(Townsperson *w) {
    w->state = PERSON_WALKS;
    w->last_state = 0;
    w->rounds = 0;
    w->timer = (RandomNextSecond() & 0x1F) + 20;
    TurnY(&w->walk.at, w->walk.angle);
    ActorSetFace(w->model, 4);
    TownPersonFirstFrame(w);
    TaskSetStep(TownActWalk);
}

/*
 * @routine 80029840 TownActCallInit
 * WHAT IT DOES: Starts the act of a person who walks and calls out once.
 * HOW: Clears its record, turns the model the way it goes and shows it. The call comes after 19 to 50 frames.
 * Entry: the task. Exit: nothing.
 */
void TownActCallInit(Townsperson *w) {
    w->state = PERSON_WALKS;
    w->last_state = 0;
    w->rounds = 0;
    w->timer = (RandomNextSecond() & 0x1F) + 20;
    TurnY(&w->walk.at, w->walk.angle);
    TownPersonFirstFrame(w);
    TaskSetStep(TownActWalk);
}

/*
 * @routine 8002989C TownActCallInitSecond
 * WHAT IT DOES: Starts the act of a person who walks and calls out once: a second one like TownActCallInit.
 * HOW: Clears its record, turns the model the way it goes and shows it. The call comes after 19 to 50 frames.
 * Entry: the task. Exit: nothing.
 */
void TownActCallInitSecond(Townsperson *w) {
    w->state = PERSON_WALKS;
    w->last_state = 0;
    w->rounds = 0;
    w->timer = (RandomNextSecond() & 0x1F) + 20;
    TurnY(&w->walk.at, w->walk.angle);
    TownPersonFirstFrame(w);
    TaskSetStep(TownActWalk);
}

/*
 * @routine 800298F8 TownActCallInitThird
 * WHAT IT DOES: Starts the act of a person who walks and calls out once: a third one like TownActCallInit.
 * HOW: Clears its record, turns the model the way it goes and shows it. The call comes after 19 to 50 frames.
 * Entry: the task. Exit: nothing.
 */
void TownActCallInitThird(Townsperson *w) {
    w->state = PERSON_WALKS;
    w->last_state = 0;
    w->rounds = 0;
    w->timer = (RandomNextSecond() & 0x1F) + 20;
    TurnY(&w->walk.at, w->walk.angle);
    TownPersonFirstFrame(w);
    TaskSetStep(TownActWalk);
}

/*
 * @routine 80029954 TownActWalk
 * WHAT IT DOES: Walks a person who only walks, and calls out once if a timer is set.
 * HOW: Counts the timer down; at 1 the call sounds. In act 9 the movement never counts as ended. When a talk begins it notes what it was doing and turns to it.
 * Entry: the task. Exit: nothing.
 */
void TownActWalk(Townsperson *w) {
    TownScene *scene;
    u8 gone;

    scene = SceneMemory();
    gone = 0;
    if (TownPersonStep(w)) {
        TaskSetStep(TownPersonLeave);
        gone = 1;
    }
    TownPersonShow(w);
    scene->person_place.x = w->walk.at.t.x;
    scene->person_place.z = w->walk.at.t.z;
    if (w->timer != 0) {
        w->timer--;
        if (w->timer == 1) {
            TownPersonCall(w);
        }
    }
    if (scene->talk == TALK_BEGINS && !gone) {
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
    w->state = PERSON_WALKS;
    w->last_state = 0;
    w->rounds = 0;
    w->timer = 0;
    TurnY(&w->walk.at, w->walk.angle);
    TownPersonFirstFrame(w);
    TaskSetStep(TownActThreeMoves);
}

/*
 * @routine 80029AA4 TownActThreeMoves
 * WHAT IT DOES: Walks a person who stops for three movements every 120 frames.
 * HOW: The second movement is held for 30 frames. When a talk begins it notes what it was doing and turns to it.
 * Entry: the task. Exit: nothing.
 */
void TownActThreeMoves(Townsperson *w) {
    TownScene *scene;
    u8 gone;

    scene = SceneMemory();
    gone = 0;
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
        TaskSetStep(TownPersonLeave);
        gone = 1;
    } else if (w->state == PERSON_WALKS) {
        if (++w->timer == 120) {
            w->state = ACT_HOLD;
            w->timer = 0;
            w->movement = 0x10;
        }
    }
    TownPersonShow(w);
    scene->person_place.x = w->walk.at.t.x;
    scene->person_place.z = w->walk.at.t.z;
    if (scene->talk == TALK_BEGINS && !gone) {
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
    w->state = PERSON_WALKS;
    w->last_state = 0;
    w->rounds = 0;
    w->timer = 0;
    TurnY(&w->walk.at, w->walk.angle);
    TownPersonFirstFrame(w);
    TaskSetStep(TownActThreeMovesSound);
}

/*
 * @routine 80029C90 TownActThreeMovesSound
 * WHAT IT DOES: Walks a person who stops for three movements every 75 frames, with a sound shortly before.
 * HOW: The first and the last movement run to their end, the middle one is held for 90 frames. The sixth person has a face and a sound more, the seventh and up have other movements. This act takes no talk.
 * Entry: the task. Exit: nothing.
 */
void TownActThreeMovesSound(Townsperson *w) {
    TownScene *scene;

    scene = SceneMemory();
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
            TaskSetStep(TownPersonLeave);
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
    TownPersonShow(w);
    scene->person_place.x = w->walk.at.t.x;
    scene->person_place.z = w->walk.at.t.z;
}

/*
 * @routine 80029E58 TownActOtherMovesInit
 * WHAT IT DOES: Starts the act of a person who stops for three other movements again and again.
 * HOW: Clears its record, turns the model the way it goes and shows it.
 * Entry: the task. Exit: nothing.
 */
void TownActOtherMovesInit(Townsperson *w) {
    w->state = PERSON_WALKS;
    w->last_state = 0;
    w->rounds = 0;
    w->timer = 0;
    TurnY(&w->walk.at, w->walk.angle);
    TownPersonFirstFrame(w);
    TaskSetStep(TownActOtherMoves);
}

/*
 * @routine 80029EA8 TownActOtherMoves
 * WHAT IT DOES: Walks a person who stops for three other movements every 120 frames.
 * HOW: The second movement is held for 45 frames. When a talk begins it notes what it was doing and turns to it.
 * Entry: the task. Exit: nothing.
 */
void TownActOtherMoves(Townsperson *w) {
    TownScene *scene;
    u8 gone;

    scene = SceneMemory();
    gone = 0;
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
        TaskSetStep(TownPersonLeave);
        gone = 1;
    } else if (w->state == PERSON_WALKS) {
        if (++w->timer == 120) {
            w->state = ACT_FIRST;
            w->timer = 0;
            w->movement = 0x13;
        }
    }
    TownPersonShow(w);
    scene->person_place.x = w->walk.at.t.x;
    scene->person_place.z = w->walk.at.t.z;
    if (scene->talk == TALK_BEGINS && !gone) {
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
    w->state = PERSON_WALKS;
    w->last_state = 0;
    w->rounds = 0;
    TurnY(&w->walk.at, w->walk.angle);
    TownPersonFirstFrame(w);
    TaskSetStep(TownActSimple);
}

/*
 * @routine 8002A154 TownActSimple
 * WHAT IT DOES: Walks a person who only walks and can be talked to.
 * HOW: As the other acts, with nothing on the way. A talk may begin even at the path's end.
 * Entry: the task. Exit: nothing.
 */
void TownActSimple(Townsperson *w) {
    TownScene *scene;

    scene = SceneMemory();
    if (TownPersonStep(w)) {
        TaskSetStep(TownPersonLeave);
    }
    TownPersonShow(w);
    scene->person_place.x = w->walk.at.t.x;
    scene->person_place.z = w->walk.at.t.z;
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
    TownScene *scene;

    scene = SceneMemory();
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
    TownPersonShow(w);
    if (scene->talk == 0) {
        TaskSetStep(w->resume);
    }
}

/*
 * @routine 8002A290 TownPersonFirstFrame
 * WHAT IT DOES: Shows a person for the first frame of an act.
 * HOW: Places the model, starts its movement and draws it.
 * Entry: the task. Exit: nothing.
 */
void TownPersonFirstFrame(Townsperson *w) {
    ActorSetPlace(w->model, &w->walk.at);
    ActorPlay(w->model, w->movement);
    ActorDraw(w->model);
}

/*
 * @routine 8002A2D0 TownPersonShow
 * WHAT IT DOES: Shows a person.
 * HOW: Places the model, starts a movement that has changed, moves the model on and counts the movement's rounds. Movement 0x98 is followed by another at its end.
 * Entry: the task. Exit: nothing.
 */
void TownPersonShow(Townsperson *w) {
    s32 ended;

    SceneMemory();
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
