/* The rabbit of the town: how it hops, for each of its actions. */
#include "sbk2.h"

enum { RABBIT_STAND = 0, RABBIT_HOP = 1, RABBIT_HOP_QUICK = 2, RABBIT_FLY = 3, RABBIT_HOP_AT_TIMES = 4, RABBIT_THREE_HOPS = 5, RABBIT_HOPPING = 6 };

#define HOP_SPEED 0x8C000
#define SMALL_HOP_SPEED 0x2EAAA
#define HIGH_HOP_SPEED 0x146AAA
#define FLY_SPEED 0x99999
#define TILT_STEP 0x111
#define TILT_LIMIT (-0x800)

typedef struct Rabbit {
    /* 0x00 */ Actor *figure;
    /* 0x04 */ Xform turn;
    /* 0x24 */ s32 speed;       /* upwards */
    /* 0x28 */ s16 tilt;
    /* 0x2A */ s16 wait;
    /* 0x2C */ s16 hops;
} Rabbit;
TASK_FITS(Rabbit);

/*
 * One tick of a hop: upright, up or down by its speed. Tells whether it has come to the
 * ground, where a step ends.
 */
static s32 RabbitHopOn(Rabbit *work, s32 gravity) {
    s32 height;

    height = work->turn.t.y;
    if (TickWhole()) {
        work->speed -= gravity;
    }
    work->tilt = 0;
    work->turn = identity_matrix;
    work->turn.t.y = height + TickPart(work->speed);
    if (work->turn.t.y > 0) {
        return 0;
    }
    work->turn.t.y = 0;
    return TickLast();
}

/*
 * @routine 80007B00 RabbitHopStart
 * WHAT IT DOES: Starts the rabbit's hopping.
 * HOW: Upright, on the ground, at rest.
 * Entry: the task's work. Exit: nothing.
 */
void RabbitHopStart(Rabbit *work) {
    work->turn = identity_matrix;
    work->speed = 0;
    work->tilt = 0;
    work->wait = 0;
    TaskSetEnd(RabbitHopEnd);
    TaskSetStep(RabbitHopUpdate);
}

/*
 * @routine 80007B58 RabbitHopUpdate
 * WHAT IT DOES: Hops as the rabbit's action says.
 * HOW: Hopping without end, a quicker one, tilting back and floating, a small hop now and then, or three high hops,
 *   after which the action is taken back. The floating height is not added up: the turn is cleared in each tick.
 * Entry: the task's work. Exit: nothing.
 */
void RabbitHopUpdate(Rabbit *work) {
    if (work->figure->ended == 1) {
        TaskEnd();
        return;
    }
    switch (work->figure->signal) {
    case RABBIT_STAND:
    default:
        work->speed = 0;
        work->tilt = 0;
        work->turn = identity_matrix;
        break;
    case RABBIT_HOP:
        if (RabbitHopOn(work, 0x10000)) {
            work->speed = HOP_SPEED;
        }
        break;
    case RABBIT_HOP_QUICK:
        if (RabbitHopOn(work, 0x20000)) {
            work->speed = HOP_SPEED;
        }
        break;
    case RABBIT_FLY:
        work->turn = identity_matrix;
        work->tilt -= TickPart(TILT_STEP);
        if (work->tilt < TILT_LIMIT) {
            work->tilt = TILT_LIMIT;
        }
        TurnX(&work->turn, work->tilt);
        work->turn.t.y += FLY_SPEED;
        break;
    case RABBIT_HOP_AT_TIMES:
        if (work->wait == 0) {
            if (RabbitHopOn(work, 0x10000)) {
                work->speed = SMALL_HOP_SPEED;
                work->wait = RandomNext() % 25 + 10;
            }
        } else if (TickLast()) {
            work->wait--;
        }
        break;
    case RABBIT_THREE_HOPS:
        if (TickLast()) {
            work->hops = 3;
            work->figure->signal = RABBIT_HOPPING;
        }
        break;
    case RABBIT_HOPPING:
        if (RabbitHopOn(work, 0x30000)) {
            work->hops--;
            if (work->hops == 0) {
                work->figure->signal = RABBIT_STAND;
            } else {
                work->speed = HIGH_HOP_SPEED;
            }
        }
        break;
    }
    work->figure->tilt = work->turn;
}

/*
 * @routine 80007E30 RabbitHopEnd
 * WHAT IT DOES: Nothing; called when the rabbit's task has ended.
 * HOW: Returns.
 * Entry: the task's work. Exit: nothing.
 */
void RabbitHopEnd(Rabbit *work) {
}
