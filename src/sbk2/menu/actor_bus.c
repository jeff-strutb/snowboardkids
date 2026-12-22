/* The bus among the actors: its four wheels, which roll by themselves. */
#include "sbk2.h"

enum { WHEELS = 4, SPEED_MAX = 0x2AA };

typedef struct View {
    u8 pad00[0x16];
    /* 0x16 */ u16 number;
} View;

typedef struct Actor {
    u8 pad000[0xC];
    /* 0x00C */ s16 kind;
    u8 pad00E[2];
    /* 0x010 */ View *view;
    u8 pad014[4];
    /* 0x018 */ Xform at;
    u8 pad038[4];
    /* 0x03C */ s8 ended;
    /* 0x03D */ s8 signal;    /* what this task is told to do */
    /* 0x03E */ s8 times;
    /* 0x03F */ s8 shown;
    /* 0x040 */ s32 pad40;
    /* 0x044 */ s32 lift;
    u8 pad048[0x40];
    /* 0x088 */ s8 visible;
    u8 pad089[0x67];
    /* 0x0F0 */ Xform tilt;
} Actor;

/* A model's display lists, by the order they are drawn in. */
typedef struct ModelLists {
    s32 unk0;
    void *solid;
    void *clear;
    void *over;
} ModelLists;

typedef struct ModelPart {
    /* 0x00 */ Xform at;
    /* 0x20 */ ModelLists *lists;
    /* 0x24 */ void *display;
    /* 0x28 */ void *texture;
    /* 0x2C */ void *palette;
    /* 0x30 */ void *matrix;
    /* 0x34 */ u8 pad34[7];
    /* 0x3B */ u8 alpha;
} ModelPart; /* 0x3C */

/* the task */
typedef struct Bus {
    /* 0x00 */ Actor *actor;
    /* 0x04 */ ModelPart wheels[WHEELS];
    /* 0xF4 */ s16 angle;
    /* 0xF6 */ s16 speed;
} Bus;

extern ModelLists bus_wheel_lists;     /* a wheel */
extern Vec3i bus_wheel_places[WHEELS];  /* where they are */
extern Xform identity_matrix;          /* no turn, at the origin */

void *ActorLoadLists(Actor *a);
void *ActorLoadTextures(Actor *a);
void ActorDrawModel(Actor *a, ModelPart *part);
void TaskSetStep();
void TaskSetEnd();
void TaskEnd(void);
void TurnXY(Xform *to, u16 roll, s16 turn);
void XformJoin(Xform *a, Xform *b, Xform *to);

void BusWheelsUpdate();
void BusWheelsEnd();

/*
 * @routine 80005DB0 BusWheelsStart
 * WHAT IT DOES: Starts the bus's own task.
 * HOW: Loads the actor's files for each wheel.
 * Entry: the task. Exit: nothing.
 */
void BusWheelsStart(Bus *t) {
    s32 i;

    for (i = 0; i < WHEELS; i++) {
        t->wheels[i].at = identity_matrix;
        t->wheels[i].display = ActorLoadLists(t->actor);
        t->wheels[i].texture = ActorLoadTextures(t->actor);
        t->wheels[i].palette = NULL;
        t->wheels[i].lists = &bus_wheel_lists;
    }
    TaskSetEnd(BusWheelsEnd);
    TaskSetStep(BusWheelsUpdate);
}

/*
 * @routine 80005E54 BusWheelsUpdate
 * WHAT IT DOES: Rolls the bus's wheels and draws them, until its actor ends.
 * HOW: While the signal is 1 they gather speed up to a limit, otherwise they stand. The two on the other side face about and roll the other way.
 * Entry: the task. Exit: nothing.
 */
void BusWheelsUpdate(Bus *t) {
    Xform turn;
    s32 i;

    turn = identity_matrix;
    if (t->actor->ended == 1) {
        TaskEnd();
        return;
    }
    switch (t->actor->signal) {
    case 0:
    default:
        t->speed = 0;
        t->angle = 0;
        break;
    case 1:
        t->speed += 0x5B;
        if (t->speed > SPEED_MAX) {
            t->speed = SPEED_MAX;
        }
        t->angle += t->speed;
        break;
    }
    for (i = 0; i < WHEELS; i++) {
        switch (i) {
        case 0:
        case 2:
            TurnXY(&turn, t->angle, 0);
            break;
        default:
            TurnXY(&turn, -t->angle, 0x1000);
            break;
        }
        turn.t = bus_wheel_places[i];
        XformJoin(&turn, &t->actor->at, &t->wheels[i].at);
        ActorDrawModel(t->actor, &t->wheels[i]);
    }
}

/*
 * @routine 80005FBC BusWheelsEnd
 * WHAT IT DOES: Gives the memory of the bus's wheels back.
 * HOW: Frees both files of each.
 * Entry: the task. Exit: nothing.
 */
void BusWheelsEnd(Bus *t) {
    s32 i;

    for (i = 0; i < WHEELS; i++) {
        t->wheels[i].display = BlockFree(t->wheels[i].display);
        t->wheels[i].texture = BlockFree(t->wheels[i].texture);
    }
}
