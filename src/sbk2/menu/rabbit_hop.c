/* The rabbit of the town: how it hops, for each of its actions. */
#include "sbk2.h"

enum { RABBIT_STAND = 0, RABBIT_HOP = 1, RABBIT_HOP_QUICK = 2, RABBIT_FLY = 3, RABBIT_HOP_AT_TIMES = 4, RABBIT_THREE_HOPS = 5, RABBIT_HOPPING = 6 };

#define HOP_SPEED 0x8C000
#define SMALL_HOP_SPEED 0x2EAAA
#define HIGH_HOP_SPEED 0x146AAA
#define FLY_SPEED 0x99999
#define TILT_STEP 0x111
#define TILT_LIMIT (-0x800)

typedef struct Figure {
    /* 0x00 */ u8 pad00[0x3C];
    /* 0x3C */ s8 ended;
    /* 0x3D */ s8 action;
    /* 0x3E */ u8 pad3E[0xB2];
    /* 0xF0 */ Xform turn;      /* how it is turned in its own place */
} Figure;

typedef struct Rabbit {
    /* 0x00 */ Figure *figure;
    /* 0x04 */ Xform turn;
    /* 0x24 */ s32 speed;       /* upwards */
    /* 0x28 */ s16 tilt;
    /* 0x2A */ s16 wait;
    /* 0x2C */ s16 hops;
} Rabbit;

extern Xform identity_matrix; /* a turn of nothing */

void TaskSetStep();
void TaskSetEnd();
void TaskEnd();
void TurnX(Xform *to, u16 angle);
u8 RandomNext(void);

void RabbitHopUpdate(Rabbit *work);
void RabbitHopEnd(Rabbit *work);

/* one frame of a hop: upright, up or down by its speed; then the ground is tested */
#define HOP(gravity)                                    \
    height = work->turn.t.y;                            \
    work->speed -= (gravity);                           \
    work->tilt = 0;                                     \
    work->turn = identity_matrix;    \
    work->turn.t.y = height;                            \
    work->turn.t.y += work->speed;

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
 *   after which the action is taken back. The floating height is not added up: the turn is cleared in each frame.
 * Entry: the task's work. Exit: nothing.
 */
void RabbitHopUpdate(Rabbit *work) {
    s32 height;

    if (work->figure->ended == 1) {
        TaskEnd();
        return;
    }
    switch (work->figure->action) {
    case RABBIT_STAND:
    default:
        work->speed = 0;
        work->tilt = 0;
        work->turn = identity_matrix;
        break;
    case RABBIT_HOP:
        HOP(0x10000);
        if (work->turn.t.y <= 0) {
            work->turn.t.y = 0;
            work->speed = HOP_SPEED;
        }
        break;
    case RABBIT_HOP_QUICK:
        HOP(0x20000);
        if (work->turn.t.y <= 0) {
            work->turn.t.y = 0;
            work->speed = HOP_SPEED;
        }
        break;
    case RABBIT_FLY:
        work->turn = identity_matrix;
        work->tilt -= TILT_STEP;
        if (work->tilt < TILT_LIMIT) {
            work->tilt = TILT_LIMIT;
        }
        TurnX(&work->turn, work->tilt);
        work->turn.t.y += FLY_SPEED;
        break;
    case RABBIT_HOP_AT_TIMES:
        if (work->wait == 0) {
            HOP(0x10000);
            if (work->turn.t.y <= 0) {
                work->turn.t.y = 0;
                work->speed = SMALL_HOP_SPEED;
                work->wait = RandomNext() % 25 + 10;
            }
        } else {
            work->wait--;
        }
        break;
    case RABBIT_THREE_HOPS:
        work->hops = 3;
        work->figure->action = RABBIT_HOPPING;
        break;
    case RABBIT_HOPPING:
        HOP(0x30000);
        if (work->turn.t.y <= 0) {
            work->hops--;
            work->turn.t.y = 0;
            if (work->hops == 0) {
                work->figure->action = RABBIT_STAND;
            } else {
                work->speed = HIGH_HOP_SPEED;
            }
        }
        break;
    }
    work->figure->turn = work->turn;
}

/*
 * @routine 80007E30 RabbitHopEnd
 * WHAT IT DOES: Nothing; called when the rabbit's task has ended.
 * HOW: Returns.
 * Entry: the task's work. Exit: nothing.
 */
void RabbitHopEnd(Rabbit *work) {
}
