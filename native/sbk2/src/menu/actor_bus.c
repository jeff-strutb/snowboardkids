/* The bus among the actors: its four wheels, which roll by themselves. */
#include "sbk2.h"

enum { WHEELS = 4, SPEED_MAX = 0x2AA };

/* the task */
typedef struct Bus {
    /* 0x00 */ Actor *actor;
    /* 0x04 */ Model wheels[WHEELS];
    /* 0xF4 */ s16 angle;
    /* 0xF6 */ s16 speed;
} Bus;
TASK_FITS(Bus);

extern ModelLists bus_wheel_lists;     /* a wheel */
extern Vec3i bus_wheel_places[WHEELS];  /* where they are */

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
        t->wheels[i].shapes = ActorLoadLists(t->actor);
        t->wheels[i].pictures = ActorLoadTextures(t->actor);
        t->wheels[i].paint = NULL;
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
        t->speed += TickPart(0x5B);
        if (t->speed > SPEED_MAX) {
            t->speed = SPEED_MAX;
        }
        t->angle += TickPart(t->speed);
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
        t->wheels[i].shapes = BlockFree(t->wheels[i].shapes);
        t->wheels[i].pictures = BlockFree(t->wheels[i].pictures);
    }
}
