/* The two greatest of the special tricks: five spins, and five flips. */
#include "sbk.h"

#define FL_TRICK 0x2      /* set on every frame of a trick */
#define FL_OFF_GROUND 0x200
#define FL_BACKWARD 0x400     /* rides with the board's tail in front */
#define FL_UNFINISHED 0x800   /* landing now is a fall */

#define TURN_STEP 0x14
#define TURN_END 0x400         /* a quarter turn: where the sine is 1 */
#define TURN_SAFE 0x3D0       /* from here on he may land; until then the board glints */

extern s16 frame_counter;        /* counts frames */

void SecondGlintsInit(Object *o);
Object *ObjectMakeRawWithArg(void (*update)(Object *), u16 pool, s32 priority, s32 arg);
void RiderMotionStart(Player *p, s32 animation);
s32 RiderMotionOnce(Player *p);
s32 RiderLeanIntoTurn(Player *p, s32 speed, s16 turn);
void RiderLimitSpeed(Vec3i *velocity, Player *p);
void GrabReset(Player *p);
s16 Sine(s16 angle);

/*
 * @routine 80092B6C TrickFiveSpins
 * WHAT IT DOES: A special trick (state 0x38): five spins.
 * HOW: state_timer grows by 0x14 a frame up to a quarter turn; five times its sine
 *   carries the turn trick_yaw, fast at first and slow at the end, the other way
 *   for a rider that rides switched. The board glints every second frame until
 *   0x3D0, and to land before that is a fall.
 * Entry: the rider. Exit: nothing.
 */
void TrickFiveSpins(Player *p) {
    if (p->state_step == 0) {
        RiderMotionStart(p, 4);
        p->state_step++;
        p->flags |= FL_OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
    }
    RiderMotionOnce(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    if (p->flags & FL_BACKWARD) {
        p->trick_yaw = Sine(p->state_timer) * -0x5000 / 4096;
    } else {
        p->trick_yaw = Sine(p->state_timer) * 0x5000 / 4096;
    }
    p->state_timer += TURN_STEP;
    if (p->state_timer > TURN_END) {
        p->state_timer = TURN_END;
    }
    p->flags |= FL_TRICK;
    if (p->state_timer < TURN_SAFE) {
        p->flags |= FL_UNFINISHED;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(SecondGlintsInit, 5, 2, p->number);
        }
    }
}

/*
 * @routine 80092D04 TrickFiveFlips
 * WHAT IT DOES: A special trick (state 0x39): five flips.
 * HOW: As TrickFiveSpins, but the turn is trick_pitch and always goes one way.
 * Entry: the rider. Exit: nothing.
 */
void TrickFiveFlips(Player *p) {
    if (p->state_step == 0) {
        RiderMotionStart(p, 4);
        p->state_step++;
        p->flags |= FL_OFF_GROUND;
        p->state_timer = 0;
        GrabReset(p);
    }
    RiderMotionOnce(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= p->air_gravity;
    RiderLimitSpeed(&p->speed, p);
    p->rise_limit = p->speed.y;
    p->pos.x += p->speed.x;
    p->pos.y += p->speed.y;
    p->pos.z += p->speed.z;
    p->trick_pitch = Sine(p->state_timer) * -0x5000 / 4096;
    p->state_timer += TURN_STEP;
    if (p->state_timer > TURN_END) {
        p->state_timer = TURN_END;
    }
    p->flags |= FL_TRICK;
    if (p->state_timer < TURN_SAFE) {
        p->flags |= FL_UNFINISHED;
        if (p->is_ghost == 0 && (frame_counter & 1)) {
            ObjectMakeRawWithArg(SecondGlintsInit, 5, 2, p->number);
        }
    }
}
