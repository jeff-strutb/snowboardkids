/* What is to happen to a rider next. Whatever hits him asks for a state here;
 * his own routines take it up when they are run. hit_kind holds the state asked
 * for. A stronger one takes the place of a weaker, never the other way about,
 * and what he is just going through (the bits of hurt_flags) may forbid it. */
#include "sbk2.h"

#define MOST_PUSH 0x60000

/*
 * @routine 800588E0 HitAskGround
 * WHAT IT DOES: Asks for a state that comes from the ground or a thing on the course, with a push.
 * HOW: Only when nothing is asked for and nothing but bit 0x80 is going on.
 * Entry: the rider, the state, the push. Exit: nothing.
 */
void HitAskGround(Player *p, s32 state, Vec3i *push) {
    if (p->hit_kind == 0 && (p->hurt_flags & ~0x80) == 0) {
        p->hit_kind = state;
        memcpy(&p->asked_push_x, push, sizeof(Vec3i));
    }
}

/*
 * @routine 80058924 HitAskLight
 * WHAT IT DOES: Asks for state 3.
 * HOW: Over states 1 and 2 only.
 * Entry: the rider. Exit: nothing.
 */
void HitAskLight(Player *p) {
    if (p->hit_kind < 0x3 && (p->hurt_flags & 0x77F) == 0) {
        p->hit_kind = 0x3;
    }
}

/*
 * @routine 80058950 HitAskPushBack
 * WHAT IT DOES: Asks for a rider to be pushed back the way something came from.
 * HOW: State 4. The push is cut off at 6 and laid along the way; only its length is kept.
 * Entry: the rider, the way, how hard. Exit: nothing.
 */
void HitAskPushBack(Player *p, s16 way, s32 push) {
    if (p->hit_kind < 4 && (p->hurt_flags & 0x77F) == 0) {
        p->hit_kind = 4;
        p->asked_way = way;
        p->asked_push_x = 0;
        p->asked_push_y = 0;
        if (push > MOST_PUSH) {
            push = MOST_PUSH;
        }
        p->asked_push_z = -push;
    }
}

/*
 * @routine 800589A0 HitAskFall
 * WHAT IT DOES: Asks for state 0x32.
 * HOW: Over weaker ones only, and not in the states of 0x71F.
 * Entry: the rider. Exit: nothing.
 */
void HitAskFall(Player *p) {
    if (p->hit_kind < 0x32 && (p->hurt_flags & 0x71F) == 0) {
        p->hit_kind = 0x32;
    }
}

/*
 * @routine 800589CC HitAskHardPush
 * WHAT IT DOES: Asks for state 0x31, a hard push off something.
 * HOW: Over weaker ones only, and not in the states of 0x71F.
 * Entry: the rider, the push. Exit: nothing.
 */
void HitAskHardPush(Player *p, Vec3i *push) {
    if (p->hit_kind < 0x31 && (p->hurt_flags & 0x71F) == 0) {
        p->hit_kind = 0x31;
        memcpy(&p->asked_push_x, push, sizeof(Vec3i));
    }
}

/*
 * @routine 80058A10 HitAskByScatterShot
 * WHAT IT DOES: Asks for state 0x33; a shot does it.
 * HOW: Over weaker ones only, and not in the states of 0x59F.
 * Entry: the rider. Exit: nothing.
 */
void HitAskByScatterShot(Player *p) {
    if (p->hit_kind < 0x33 && (p->hurt_flags & 0x59F) == 0) {
        p->hit_kind = 0x33;
    }
}

/*
 * @routine 80058A3C HitAskByShotSecond
 * WHAT IT DOES: Asks for state 0x34; a shot does it.
 * HOW: Over weaker ones only, and not in the states of 0x4BC.
 * Entry: the rider. Exit: nothing.
 */
void HitAskByShotSecond(Player *p) {
    if (p->hit_kind < 0x34 && (p->hurt_flags & 0x4BC) == 0) {
        p->hit_kind = 0x34;
    }
}

/*
 * @routine 80058A68 HitAskByCommonShot
 * WHAT IT DOES: Asks for state 0x35; the common shot and the course's own do it.
 * HOW: Over weaker ones only, and not in the states of 0xD8.
 * Entry: the rider. Exit: nothing.
 */
void HitAskByCommonShot(Player *p) {
    if (p->hit_kind < 0x35 && (p->hurt_flags & 0xD8) == 0) {
        p->hit_kind = 0x35;
    }
}

/*
 * @routine 80058A94 HitAskByShotFourth
 * WHAT IT DOES: Asks for state 0x36; a shot does it.
 * HOW: Over weaker ones only, and not in the states of 0x49C.
 * Entry: the rider. Exit: nothing.
 */
void HitAskByShotFourth(Player *p) {
    if (p->hit_kind < 0x36 && (p->hurt_flags & 0x49C) == 0) {
        p->hit_kind = 0x36;
    }
}

/*
 * @routine 80058AC0 HitAskByShotFifth
 * WHAT IT DOES: Asks for state 0x3C; a shot does it.
 * HOW: Over weaker ones only, and not in the states of 0x9C.
 * Entry: the rider. Exit: nothing.
 */
void HitAskByShotFifth(Player *p) {
    if (p->hit_kind < 0x3C && (p->hurt_flags & 0x9C) == 0) {
        p->hit_kind = 0x3C;
    }
}

/*
 * @routine 80058AEC HitAskThrown
 * WHAT IT DOES: Asks for state 0x3D, being thrown by a burst.
 * HOW: Over weaker ones only, and not in the states of 0x218.
 * Entry: the rider, the push. Exit: nothing.
 */
void HitAskThrown(Player *p, Vec3i *push) {
    if (p->hit_kind < 0x3C && (p->hurt_flags & 0x218) == 0) {
        p->hit_kind = 0x3D;
        memcpy(&p->asked_push_x, push, sizeof(Vec3i));
    }
}

/*
 * @routine 80058B30 HitAskByBoss
 * WHAT IT DOES: Asks for state 0x3E, when a boss's weapon hits.
 * HOW: Not while the rider cannot be seen (unseen_time).
 * Entry: the rider. Exit: nothing.
 */
void HitAskByBoss(Player *p) {
    if (p->hit_kind < 0x3C && p->unseen_time == 0 && (p->hurt_flags & 0x18) == 0) {
        p->hit_kind = 0x3E;
    }
}

/*
 * @routine 80058B68 HitAskStrong
 * WHAT IT DOES: Asks for state 0x50.
 * HOW: Over weaker ones only, and not in the states of 0x1C.
 * Entry: the rider. Exit: nothing.
 */
void HitAskStrong(Player *p) {
    if (p->hit_kind < 0x50 && (p->hurt_flags & 0x1C) == 0) {
        p->hit_kind = 0x50;
    }
}

/*
 * @routine 80058B94 HitAskStrongest
 * WHAT IT DOES: Asks for state 0x64, the strongest.
 * HOW: Over any other, unless he is in the state of bit 8.
 * Entry: the rider. Exit: nothing.
 */
void HitAskStrongest(Player *p) {
    if ((p->hurt_flags & 0x8) == 0) {
        p->hit_kind = 0x64;
    }
}
