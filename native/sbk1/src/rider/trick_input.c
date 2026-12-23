/* What trick a rider asks for: the way the stick points as he leaves the
 * ground, or one of his character's runs of turns of the stick. */
#include "sbk.h"

/* One turn of the stick in a run; trick is set in the last. */
typedef struct StickStep {
    s16 way;                    /* 1 up, 2 down, 4 right, 8 left, or two together */
    s16 trick;
} StickStep;

/* The runs, character by character. */
extern StickStep stick_run_character_0_trick_9[];
extern StickStep stick_run_character_0_trick_18[];
extern StickStep stick_run_character_0_trick_19[];
extern StickStep stick_run_character_0_trick_20[];
extern StickStep stick_run_character_1_trick_10[];
extern StickStep stick_run_character_1_trick_11[];
extern StickStep stick_run_character_1_trick_12[];
extern StickStep stick_run_character_1_trick_21[];
extern StickStep stick_run_character_1_trick_22[];
extern StickStep stick_run_character_1_trick_23[];
extern StickStep stick_run_character_2_trick_13[];
extern StickStep stick_run_character_2_trick_14[];
extern StickStep stick_run_character_2_trick_24[];
extern StickStep stick_run_character_2_trick_25[];
extern StickStep stick_run_character_2_trick_26[];
extern StickStep stick_run_character_3_trick_15[];
extern StickStep stick_run_character_3_trick_27[];
extern StickStep stick_run_character_3_trick_28[];
extern StickStep stick_run_character_3_trick_29[];
extern StickStep stick_run_character_4_trick_16[];
extern StickStep stick_run_character_4_trick_30[];
extern StickStep stick_run_character_4_trick_31[];
extern StickStep stick_run_character_5_trick_17[];
extern StickStep stick_run_character_5_trick_32[];
extern StickStep stick_run_character_5_trick_33[];
extern StickStep stick_run_character_5_trick_34[];

/*
 * @routine 800831C0 TrickRunFollow
 * WHAT IT DOES: Follows one run of turns of the stick for a rider.
 * HOW: Waits for the step's way, then for the stick to leave it, then goes to
 *   the next step. A wrong way starts it again. The stick is judged once in a frame of the
 *   console's: it has that long to get from one way to the next. In the tick between, a run
 *   that is done still counts, for he may leave the ground in it.
 * Entry: run, its steps; the rider; slot, where he keeps his place in it.
 *   Exit: the trick when the run is done, else 0.
 */
s32 TrickRunFollow(StickStep *run, Player *p, s16 slot) {
    s32 way;

    way = (p->pad_held & 0xF0000) >> 16;
    if (!TICK_WHOLE) {
        if (p->run_held[slot] == 0 && way == run[p->run_step[slot]].way) {
            return run[p->run_step[slot]].trick;
        }
        return 0;
    }
    switch (p->run_held[slot]) {
    case 0:
        if (way != run[p->run_step[slot]].way) {
            p->run_step[slot] = 0;
            return 0;
        }
        if (run[p->run_step[slot]].trick != 0) {
            return run[p->run_step[slot]].trick;
        }
        p->run_held[slot]++;
    case 1:
        if (way == run[p->run_step[slot]].way) {
            return 0;
        }
        if (way == 0) {
            return 0;
        }
        p->run_held[slot] = 0;
        p->run_step[slot]++;
        break;
    }
    return 0;
}

/*
 * @routine 80083298 TrickRunsClear
 * WHAT IT DOES: Forgets every run of the stick a rider has begun.
 * HOW: Clears the six places and the six marks.
 * Entry: the rider. Exit: nothing.
 */
void TrickRunsClear(Player *p) {
    p->run_held[0] = 0;
    p->run_held[1] = 0;
    p->run_held[2] = 0;
    p->run_held[3] = 0;
    p->run_held[4] = 0;
    p->run_held[5] = 0;
    p->run_step[0] = 0;
    p->run_step[1] = 0;
    p->run_step[2] = 0;
    p->run_step[3] = 0;
    p->run_step[4] = 0;
    p->run_step[5] = 0;
}

/*
 * @routine 800832CC TrickInputRead
 * WHAT IT DOES: Says which trick a rider asks for this frame.
 * HOW: A computer rider draws one. For a player the stick's way gives 1 to 8,
 *   then the character's runs are followed, and a finished one goes before it.
 * Entry: the rider. Exit: the trick, 0 for none.
 */
s32 TrickInputRead(Player *p) {
    s32 done;
    s32 trick;

    trick = 0;
    if (p->by_computer != 0) {
        trick = RandomDraw() & p->mark_deed;
        return trick;
    }
    if (p->stick_y >= 30) {
        trick = 1;
    }
    if (p->stick_y <= -30) {
        trick = 2;
    }
    if (p->stick_x >= 30) {
        trick = 3;
    }
    if (p->stick_x <= -30) {
        trick = 4;
    }
    if (p->stick_x >= 26 && p->stick_y >= 26) {
        trick = 5;
    }
    if (p->stick_x <= -26 && p->stick_y >= 26) {
        trick = 6;
    }
    if (p->stick_x >= 26 && p->stick_y <= -26) {
        trick = 7;
    }
    if (p->stick_x <= -26 && p->stick_y <= -26) {
        trick = 8;
    }
    switch (p->character) {
    case 0:
        done = TrickRunFollow(stick_run_character_0_trick_9, p, 0);
        if (done != 0) {
            trick = done;
        }
        done = TrickRunFollow(stick_run_character_0_trick_18, p, 1);
        if (done != 0) {
            trick = done;
        }
        done = TrickRunFollow(stick_run_character_0_trick_19, p, 2);
        if (done != 0) {
            trick = done;
        }
        done = TrickRunFollow(stick_run_character_0_trick_20, p, 3);
        if (done != 0) {
            trick = done;
        }
        break;
    case 1:
        done = TrickRunFollow(stick_run_character_1_trick_21, p, 3);
        if (done != 0) {
            trick = done;
        }
        done = TrickRunFollow(stick_run_character_1_trick_10, p, 0);
        if (done != 0) {
            trick = done;
        }
        done = TrickRunFollow(stick_run_character_1_trick_11, p, 1);
        if (done != 0) {
            trick = done;
        }
        done = TrickRunFollow(stick_run_character_1_trick_12, p, 2);
        if (done != 0) {
            trick = done;
        }
        done = TrickRunFollow(stick_run_character_1_trick_22, p, 4);
        if (done != 0) {
            trick = done;
        }
        done = TrickRunFollow(stick_run_character_1_trick_23, p, 5);
        if (done != 0) {
            trick = done;
        }
        break;
    case 2:
        done = TrickRunFollow(stick_run_character_2_trick_24, p, 2);
        if (done != 0) {
            trick = done;
        }
        done = TrickRunFollow(stick_run_character_2_trick_13, p, 0);
        if (done != 0) {
            trick = done;
        }
        done = TrickRunFollow(stick_run_character_2_trick_14, p, 1);
        if (done != 0) {
            trick = done;
        }
        done = TrickRunFollow(stick_run_character_2_trick_25, p, 3);
        if (done != 0) {
            trick = done;
        }
        done = TrickRunFollow(stick_run_character_2_trick_26, p, 4);
        if (done != 0) {
            trick = done;
        }
        break;
    case 3:
        done = TrickRunFollow(stick_run_character_3_trick_15, p, 0);
        if (done != 0) {
            trick = done;
        }
        done = TrickRunFollow(stick_run_character_3_trick_27, p, 1);
        if (done != 0) {
            trick = done;
        }
        done = TrickRunFollow(stick_run_character_3_trick_28, p, 2);
        if (done != 0) {
            trick = done;
        }
        done = TrickRunFollow(stick_run_character_3_trick_29, p, 3);
        if (done != 0) {
            trick = done;
        }
        break;
    case 4:
        done = TrickRunFollow(stick_run_character_4_trick_16, p, 0);
        if (done != 0) {
            trick = done;
        }
        done = TrickRunFollow(stick_run_character_4_trick_30, p, 1);
        if (done != 0) {
            trick = done;
        }
        done = TrickRunFollow(stick_run_character_4_trick_31, p, 2);
        if (done != 0) {
            trick = done;
        }
        break;
    case 5:
        done = TrickRunFollow(stick_run_character_5_trick_17, p, 0);
        if (done != 0) {
            trick = done;
        }
        done = TrickRunFollow(stick_run_character_5_trick_32, p, 1);
        if (done != 0) {
            trick = done;
        }
        done = TrickRunFollow(stick_run_character_5_trick_33, p, 2);
        if (done != 0) {
            trick = done;
        }
        done = TrickRunFollow(stick_run_character_5_trick_34, p, 3);
        if (done != 0) {
            trick = done;
        }
        break;
    }
    return trick;
}
