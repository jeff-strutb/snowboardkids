/* What is to happen to a rider next. Whatever hits him asks for a state here;
 * his own routines take it up when they are run. hit_kind holds the state asked
 * for. A stronger one takes the place of a weaker, never the other way about,
 * and what he is just going through (the bits of hurt_flags) may forbid it. It may
 * be asked for in any tick; a push is that of a whole step. */
#include "ride.h"

#define MOST_PUSH 0x60000

/*
 * @routine 800588E0 HitAskGround
 * WHAT IT DOES: Asks for a state that comes from the ground or a thing on the course, with a push.
 * HOW: Only when nothing is asked for and he is going through nothing, but for being wrapped up.
 * Entry: the rider, the state, the push. Exit: nothing.
 */
void HitAskGround(Player *p, s32 state, Vec3i *push) {
    if (p->hit_kind == BLOW_NONE && (p->hurt_flags & ~HURT_IS_WRAPPED) == 0) {
        p->hit_kind = state;
        p->asked_push = *push;
    }
}

/*
 * @routine 80058924 HitAskLight
 * WHAT IT DOES: Asks for BLOW_THROWN.
 * HOW: Over the two shoves only.
 * Entry: the rider. Exit: nothing.
 */
void HitAskLight(Player *p) {
    if (p->hit_kind < BLOW_THROWN && (p->hurt_flags & 0x77F) == 0) {
        p->hit_kind = BLOW_THROWN;
    }
}

/*
 * @routine 80058950 HitAskPushBack
 * WHAT IT DOES: Asks for a rider to be pushed back the way something came from.
 * HOW: BLOW_THROWN_FAR. The push is cut off at 6 and laid along the way; only its length is kept.
 * Entry: the rider, the way, how hard. Exit: nothing.
 */
void HitAskPushBack(Player *p, s16 way, s32 push) {
    if (p->hit_kind < BLOW_THROWN_FAR && (p->hurt_flags & 0x77F) == 0) {
        p->hit_kind = BLOW_THROWN_FAR;
        p->asked_way = way;
        p->asked_push.x = 0;
        p->asked_push.y = 0;
        if (push > MOST_PUSH) {
            push = MOST_PUSH;
        }
        p->asked_push.z = -push;
    }
}

/*
 * @routine 800589A0 HitAskFall
 * WHAT IT DOES: Asks for BLOW_FALL.
 * HOW: Over weaker ones only, and not while he goes through one of the hurt_flags 0x71F.
 * Entry: the rider. Exit: nothing.
 */
void HitAskFall(Player *p) {
    if (p->hit_kind < BLOW_FALL && (p->hurt_flags & 0x71F) == 0) {
        p->hit_kind = BLOW_FALL;
    }
}

/*
 * @routine 800589CC HitAskHardPush
 * WHAT IT DOES: Asks for BLOW_KNOCKED_OVER, a hard push off something.
 * HOW: Over weaker ones only, and not while he goes through one of the hurt_flags 0x71F.
 * Entry: the rider, the push. Exit: nothing.
 */
void HitAskHardPush(Player *p, Vec3i *push) {
    if (p->hit_kind < BLOW_KNOCKED_OVER && (p->hurt_flags & 0x71F) == 0) {
        p->hit_kind = BLOW_KNOCKED_OVER;
        p->asked_push = *push;
    }
}

/*
 * @routine 80058A10 HitAskByScatterShot
 * WHAT IT DOES: Asks for BLOW_SLIDE; a shot does it.
 * HOW: Over weaker ones only, and not while he goes through one of the hurt_flags 0x59F.
 * Entry: the rider. Exit: nothing.
 */
void HitAskByScatterShot(Player *p) {
    if (p->hit_kind < BLOW_SLIDE && (p->hurt_flags & 0x59F) == 0) {
        p->hit_kind = BLOW_SLIDE;
    }
}

/*
 * @routine 80058A3C HitAskByShotSecond
 * WHAT IT DOES: Asks for BLOW_PARACHUTE; a shot does it.
 * HOW: Over weaker ones only, and not while he goes through one of the hurt_flags 0x4BC.
 * Entry: the rider. Exit: nothing.
 */
void HitAskByShotSecond(Player *p) {
    if (p->hit_kind < BLOW_PARACHUTE && (p->hurt_flags & 0x4BC) == 0) {
        p->hit_kind = BLOW_PARACHUTE;
    }
}

/*
 * @routine 80058A68 HitAskByCommonShot
 * WHAT IT DOES: Asks for BLOW_HELD; the common shot and the course's own do it.
 * HOW: Over weaker ones only, and not while he goes through one of the hurt_flags 0xD8.
 * Entry: the rider. Exit: nothing.
 */
void HitAskByCommonShot(Player *p) {
    if (p->hit_kind < BLOW_HELD && (p->hurt_flags & 0xD8) == 0) {
        p->hit_kind = BLOW_HELD;
    }
}

/*
 * @routine 80058A94 HitAskByShotFourth
 * WHAT IT DOES: Asks for BLOW_CARRIED_UP; a shot does it.
 * HOW: Over weaker ones only, and not while he goes through one of the hurt_flags 0x49C.
 * Entry: the rider. Exit: nothing.
 */
void HitAskByShotFourth(Player *p) {
    if (p->hit_kind < BLOW_CARRIED_UP && (p->hurt_flags & 0x49C) == 0) {
        p->hit_kind = BLOW_CARRIED_UP;
    }
}

/*
 * @routine 80058AC0 HitAskByShotFifth
 * WHAT IT DOES: Asks for BLOW_WRAPPED; a shot does it.
 * HOW: Over weaker ones only, and not while he goes through one of the hurt_flags 0x9C.
 * Entry: the rider. Exit: nothing.
 */
void HitAskByShotFifth(Player *p) {
    if (p->hit_kind < BLOW_WRAPPED && (p->hurt_flags & 0x9C) == 0) {
        p->hit_kind = BLOW_WRAPPED;
    }
}

/*
 * @routine 80058AEC HitAskThrown
 * WHAT IT DOES: Asks for BLOW_BLOWN_AWAY, being thrown by a burst.
 * HOW: Over weaker ones only, and not while he goes through one of the hurt_flags 0x218.
 * Entry: the rider, the push. Exit: nothing.
 */
void HitAskThrown(Player *p, Vec3i *push) {
    if (p->hit_kind < BLOW_WRAPPED && (p->hurt_flags & 0x218) == 0) {
        p->hit_kind = BLOW_BLOWN_AWAY;
        p->asked_push = *push;
    }
}

/*
 * @routine 80058B30 HitAskByBoss
 * WHAT IT DOES: Asks for BLOW_FLATTENED, when a boss's weapon hits.
 * HOW: Not while the rider cannot be seen (unseen_time).
 * Entry: the rider. Exit: nothing.
 */
void HitAskByBoss(Player *p) {
    if (p->hit_kind < BLOW_WRAPPED && p->unseen_time == 0 && (p->hurt_flags & 0x18) == 0) {
        p->hit_kind = BLOW_FLATTENED;
    }
}

/*
 * @routine 80058B68 HitAskStrong
 * WHAT IT DOES: Asks for BLOW_LOST_BALANCE.
 * HOW: Over weaker ones only, and not while he goes through one of the hurt_flags 0x1C.
 * Entry: the rider. Exit: nothing.
 */
void HitAskStrong(Player *p) {
    if (p->hit_kind < BLOW_LOST_BALANCE && (p->hurt_flags & 0x1C) == 0) {
        p->hit_kind = BLOW_LOST_BALANCE;
    }
}

/*
 * @routine 80058B94 HitAskStrongest
 * WHAT IT DOES: Asks for BLOW_OFF_COURSE, the strongest.
 * HOW: Over any other, unless he is off the course already.
 * Entry: the rider. Exit: nothing.
 */
void HitAskStrongest(Player *p) {
    if ((p->hurt_flags & HURT_IS_OFF_COURSE) == 0) {
        p->hit_kind = BLOW_OFF_COURSE;
    }
}
