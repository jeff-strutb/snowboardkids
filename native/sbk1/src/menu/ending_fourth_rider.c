/* The ending's fourth rider: everything the rider in model slot 3 does while the
 * staff roll runs, built like the third rider's file: one object that hands
 * itself from routine to routine, last act first. In the middle acts it is
 * drawn together with a board. */
#include "sbk.h"
#include "ending.h"

#define RIDER 3
#define UNITS(n) ((n) * 0x10000)
#define QUARTER_TURN 0x400
#define THREE_QUARTER_TURN 0xC00

typedef struct EndRider {
    OBJECT_HEAD(EndRider);
    s32 x;
    s32 y;
    s32 z;
    s16 turn_x;
    s16 turn_y;
    s16 turn_z;
    u16 timer;
    u16 count;
    u16 board;
    u16 paint;
} EndRider;
OBJECT_FITS(EndRider);

extern u16 ending_step; /* the scene's step */
extern u8 ending_relay_turn;  /* whose turn it is in the riders' relay */

/*
 * @routine 800394E0 EndFourthLastPose
 * WHAT IT DOES: The last routine: holds the closing animation.
 * HOW: Steps the animation and draws; no routine follows.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthLastPose(EndRider *o) {
    FigurePlayOnce(RIDER);
    FigureShow(RIDER);
}

/*
 * @routine 8003950C EndFourthWaitLastPose
 * WHAT IT DOES: Waits for the call to the closing animation.
 * HOW: Runs its animation and is drawn until the scene reaches step 0x41.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthWaitLastPose(EndRider *o) {
    FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (ending_step == 0x41 && TICK_LAST) {
        ObjectSetUpdate(o, EndFourthLastPose);
        FigureStartMotion(RIDER, 0x5B);
        o->turn_y = THREE_QUARTER_TURN;
        FigureTurn(RIDER, o->turn_x, o->turn_y, o->turn_z);
    }
}

/*
 * @routine 80039584 EndFourthLandingLast
 * WHAT IT DOES: Plays the last animation after the long leap, holds it and
 *   lets the scene go on.
 * HOW: Steps the animation; when it has ended and held for 20 frames it
 *   gives way to the next.
 * Entry: the rider. Exit: the scene step 0x40.
 */
void EndFourthLandingLast(EndRider *o) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (done == 1 && TICK_LAST) {
        o->timer++;
        if (o->timer == 20) {
            o->timer = 0;
            ObjectSetUpdate(o, EndFourthWaitLastPose);
            FigureStartMotion(RIDER, 0x5A);
            ending_step = 0x40;
        }
    }
}

/*
 * @routine 80039610 EndFourthLandingHold
 * WHAT IT DOES: Holds the first animation after the long leap; at its end a
 *   mark appears at the right.
 * HOW: Steps the animation; when it has ended and held for 27 frames it
 *   gives way to the next.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthLandingHold(EndRider *o) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (done == 1 && TICK_LAST) {
        o->timer++;
        if (o->timer == 27) {
            o->timer = 0;
            ObjectSetUpdate(o, EndFourthLandingLast);
            FigureStartMotion(RIDER, 0x59);
            EndOpenMarkMake(48, -91);
        }
    }
}

/*
 * @routine 8003969C EndFourthComeNearer
 * WHAT IT DOES: Comes nearer after the long leap.
 * HOW: z rises while the animation runs; after it 20 frames are counted.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthComeNearer(EndRider *o) {
    if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
        o->timer++;
        if (o->timer == 20) {
            o->timer = 0;
            ObjectSetUpdate(o, EndFourthLandingHold);
            FigureStartMotion(RIDER, 0x58);
        }
    } else if (FigurePlaying(RIDER)) {
        o->z += TickStep(0x80000);
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShow(RIDER);
}

/*
 * @routine 8003973C EndFourthSlideAfterLeap
 * WHAT IT DOES: Slides on to the right after the long leap and waits to
 *   come nearer.
 * HOW: x rises while the animation runs; at step 0x3F the next routine.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthSlideAfterLeap(EndRider *o) {
    FigurePlayOnce(RIDER);
    if (FigurePlaying(RIDER)) {
        o->x += TickStep(0x18000);
        FigurePlace(RIDER, o->x, o->y, o->z);
    }
    if (ending_step == 0x3F && TICK_LAST) {
        o->timer = 0;
        ObjectSetUpdate(o, EndFourthComeNearer);
        FigureStartMotion(RIDER, 0x57);
    }
    FigureShow(RIDER);
}

/*
 * @routine 800397C4 EndFourthLongLeap
 * WHAT IT DOES: Flies right and away from the picture in an arc.
 * HOW: x and z move by fixed steps, y rises for four frames and falls after
 *   them, until the animation has ended.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthLongLeap(EndRider *o) {
    s32 dir;
    s32 done;

    done = FigurePlayOnce(RIDER);
    if (o->timer < 5) {
        dir = 1;
    } else {
        dir = -1;
    }
    o->x += TickStep(0x76000);
    o->y += TickStep(dir * 0x80000);
    o->z -= TickStep(0x60000);
    o->timer += TICK_LAST;
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShow(RIDER);
    if (done == 1 && TICK_LAST) {
        o->timer = 0;
        ObjectSetUpdate(o, EndFourthSlideAfterLeap);
        FigureStartMotion(RIDER, 0x5D);
    }
}

/*
 * @routine 80039880 EndFourthRushLeft
 * WHAT IT DOES: Rushes to the left until it is sent off on the long leap.
 * HOW: x falls by a fixed step; at step 0x3C the next routine.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthRushLeft(EndRider *o) {
    FigurePlayLoop(RIDER);
    o->x -= TickStep(0xA8000);
    if (ending_step == 0x3C && TICK_LAST) {
        o->timer = 0;
        ObjectSetUpdate(o, EndFourthLongLeap);
        FigureStartMotion(RIDER, 0x5C);
        o->turn_y = THREE_QUARTER_TURN;
        FigureTurn(RIDER, o->turn_x, o->turn_y, o->turn_z);
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShowOnBoardAgain(RIDER, o->board, o->paint, 0xB);
}

/*
 * @routine 80039930 EndFourthWaitRushLeft
 * WHAT IT DOES: Loops its animation at the right until it rushes left.
 * HOW: Runs its animation and is drawn until the scene reaches step 0x3A.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthWaitRushLeft(EndRider *o) {
    FigurePlayLoop(RIDER);
    FigureShowOnBoardAgain(RIDER, o->board, o->paint, 0xB);
    if (ending_step == 0x3A && TICK_LAST) {
        ObjectSetUpdate(o, EndFourthRushLeft);
    }
}

/*
 * @routine 8003998C EndFourthDriftRight
 * WHAT IT DOES: Drifts to the right.
 * HOW: The looping animation runs, x moves by a fixed step and stops at its
 *   mark, where the next routine takes over.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthDriftRight(EndRider *o) {
    FigurePlayLoop(RIDER);
    o->x = EndStep(o->x, 0x24000, UNITS(224));
    if (o->x >= UNITS(224) && TICK_LAST) {
        o->x = UNITS(224);
        ObjectSetUpdate(o, EndFourthWaitRushLeft);
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShowOnBoardAgain(RIDER, o->board, o->paint, 0xB);
}

/*
 * @routine 80039A14 EndFourthWaitDriftRight
 * WHAT IT DOES: Loops its animation until it drifts right.
 * HOW: Runs its animation and is drawn until the scene reaches step 0x38.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthWaitDriftRight(EndRider *o) {
    FigurePlayLoop(RIDER);
    FigureShowOnBoardAgain(RIDER, o->board, o->paint, 0xB);
    if (ending_step == 0x38 && TICK_LAST) {
        ObjectSetUpdate(o, EndFourthDriftRight);
    }
}

/*
 * @routine 80039A70 EndFourthThirdEntry
 * WHAT IT DOES: Comes in from the right to its place.
 * HOW: x falls to its mark; passing the right edge moves the scene on once.
 * Entry: the rider. Exit: the scene step 0x36.
 */
void EndFourthThirdEntry(EndRider *o) {
    FigurePlayLoop(RIDER);
    o->x = EndStep(o->x, -0x48000, UNITS(160));
    if (o->x <= UNITS(160) && TICK_LAST) {
        o->x = UNITS(160);
        ObjectSetUpdate(o, EndFourthWaitDriftRight);
    } else if (o->x <= UNITS(304) && ending_step == 0x35 && TICK_LAST) {
        ending_step = 0x36;
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShowOnBoardAgain(RIDER, o->board, o->paint, 0xB);
}

/*
 * @routine 80039B38 EndFourthWaitThirdEntry
 * WHAT IT DOES: Waits out of sight to come in from the right.
 * HOW: Not drawn. At step 0x35 it is put at the right edge, a little back.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthWaitThirdEntry(EndRider *o) {
    if (ending_step == 0x35 && TICK_LAST) {
        ObjectSetUpdate(o, EndFourthThirdEntry);
        o->x = UNITS(400);
        o->z = UNITS(-8);
    }
}

/*
 * @routine 80039B84 EndFourthLeaveLeft
 * WHAT IT DOES: Moves out of the picture to the left, swerving back and
 *   near again.
 * HOW: x falls all the way; z falls until the middle left is passed and
 *   then rises to 0 or a little over it. Which of the two it does goes by the
 *   place after the whole step and the depth before it, so the first tick
 *   keeps the depth's side in count for the second. Passing the left edge
 *   moves the scene on once.
 * Entry: the rider. Exit: the scene step 0x32.
 */
void EndFourthLeaveLeft(EndRider *o) {
    s32 whole;
    s32 behind;

    FigurePlayLoop(RIDER);
    whole = TICK_WHOLE ? o->x - 0x48000 : o->x - TickStep(0x48000);
    behind = o->z < 0;
    if (tick_hz != 30) {
        if (TICK_WHOLE) {
            o->count = behind;
        } else {
            behind = o->count;
        }
    }
    o->x = EndStep(o->x, -0x48000, UNITS(-400));
    if (whole >= UNITS(-64)) {
        o->z -= TickStep(0x48000);
    } else if (behind) {
        o->z += TickStep(0x70000);
    }
    if (o->x <= UNITS(-400) && TICK_LAST) {
        o->x = UNITS(-400);
        ObjectSetUpdate(o, EndFourthWaitThirdEntry);
    }
    if (o->x <= UNITS(-240) && ending_step == 0x31 && TICK_LAST) {
        ending_step = 0x32;
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShowOnBoardAgain(RIDER, o->board, o->paint, 0xB);
}

/*
 * @routine 80039C84 EndFourthWaitLeaveLeft
 * WHAT IT DOES: Waits until it moves out to the left.
 * HOW: Runs its animation and is drawn until the scene reaches step 0x31.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthWaitLeaveLeft(EndRider *o) {
    FigurePlayOnce(RIDER);
    FigureShowOnBoardAgain(RIDER, o->board, o->paint, 0xB);
    if (ending_step == 0x31 && TICK_LAST) {
        ObjectSetUpdate(o, EndFourthLeaveLeft);
        FigureStartMotion(RIDER, 0x4B);
    }
}

/*
 * @routine 80039CEC EndFourthEdgeLeft
 * WHAT IT DOES: Edges to the left, plays one animation three times and lets
 *   the scene go on.
 * HOW: x falls while the animation runs; after it the animation is started
 *   again every 28 frames, and the third time the scene moves on instead.
 * Entry: the rider. Exit: the scene step 0x2E.
 */
void EndFourthEdgeLeft(EndRider *o) {
    FigurePlayOnce(RIDER);
    if (FigurePlaying(RIDER)) {
        o->x -= TickStep(0xA000);
    } else if (TICK_LAST) {
        o->timer++;
        if (o->timer % 28 == 0) {
            if (o->timer / 28 == 3) {
                ObjectSetUpdate(o, EndFourthWaitLeaveLeft);
                ending_step = 0x2E;
            } else {
                FigureStartMotion(RIDER, 0x4A);
            }
        }
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShowOnBoardAgain(RIDER, o->board, o->paint, 0xB);
}

/*
 * @routine 80039E08 EndFourthRestBeforeEdge
 * WHAT IT DOES: Rests a moment before it edges left.
 * HOW: Counts 15 frames, drawn without the board.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthRestBeforeEdge(EndRider *o) {
    o->timer += TICK_LAST;
    if (o->timer == 15 && TICK_LAST) {
        o->timer = 0;
        ObjectSetUpdate(o, EndFourthEdgeLeft);
        FigureStartMotion(RIDER, 0x4A);
    }
    FigureShow(RIDER);
}

/*
 * @routine 80039E5C EndFourthStepLeft
 * WHAT IT DOES: Moves left, one animation after the other, until its place
 *   is reached.
 * HOW: x falls by a fixed step. When an animation ends it is started again,
 *   or, past the mark, the scene moves on.
 * Entry: the rider. Exit: the scene step 0x2D.
 */
void EndFourthStepLeft(EndRider *o) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    o->x -= TickStep(0x28000);
    if (done == 1 && o->x <= UNITS(128) && TICK_LAST) {
        o->timer = 0;
        ObjectSetUpdate(o, EndFourthRestBeforeEdge);
        ending_step = 0x2D;
    } else if (done == 1 && o->x > UNITS(128) && TICK_LAST) {
        FigureStartMotion(RIDER, 0x4B);
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShowOnBoardAgain(RIDER, o->board, o->paint, 0xB);
}

/*
 * @routine 80039F2C EndFourthWaitStepLeft
 * WHAT IT DOES: Waits out of sight to come in from the right once more.
 * HOW: Not drawn. At step 0x2C the next routine.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthWaitStepLeft(EndRider *o) {
    if (ending_step == 0x2C && TICK_LAST) {
        ObjectSetUpdate(o, EndFourthStepLeft);
        FigureStartMotion(RIDER, 0x4B);
        o->timer = 0;
    }
}

/*
 * @routine 80039F7C EndFourthLeaveRight
 * WHAT IT DOES: Moves out of the picture to the right and lets the scene go
 *   on.
 * HOW: The looping animation runs, x moves by a fixed step and stops at its
 *   mark, where the next routine takes over.
 * Entry: the rider. Exit: the scene step 0x28.
 */
void EndFourthLeaveRight(EndRider *o) {
    FigurePlayLoop(RIDER);
    o->x = EndStep(o->x, 0x28000, UNITS(400));
    if (o->x >= UNITS(400) && TICK_LAST) {
        o->x = UNITS(400);
        ObjectSetUpdate(o, EndFourthWaitStepLeft);
        ending_step = 0x28;
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShowOnBoardAgain(RIDER, o->board, o->paint, 0xB);
}

/*
 * @routine 8003A010 EndFourthRestBeforeLeaveRight
 * WHAT IT DOES: Stays in place before it moves out to the right.
 * HOW: Counts 65 frames, then the next routine.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthRestBeforeLeaveRight(EndRider *o) {
    FigurePlayLoop(RIDER);
    FigureShowOnBoardAgain(RIDER, o->board, o->paint, 0xB);
    o->timer += TICK_LAST;
    if (o->timer == 65 && TICK_LAST) {
        o->timer = 0;
        ObjectSetUpdate(o, EndFourthLeaveRight);
    }
}

/*
 * @routine 8003A078 EndFourthSwaySecondLeft
 * WHAT IT DOES: Sways left to its place, the second time.
 * HOW: The looping animation runs, x moves by a fixed step and stops at its
 *   mark, where the next routine takes over.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthSwaySecondLeft(EndRider *o) {
    FigurePlayLoop(RIDER);
    o->x = EndStep(o->x, -0x28000, UNITS(128));
    if (o->x <= UNITS(128) && TICK_LAST) {
        o->x = UNITS(128);
        ObjectSetUpdate(o, EndFourthRestBeforeLeaveRight);
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShowOnBoardAgain(RIDER, o->board, o->paint, 0xB);
}

/*
 * @routine 8003A108 EndFourthSwaySecondRight
 * WHAT IT DOES: Sways to the right, the second time.
 * HOW: x moves by a fixed step for 40 frames.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthSwaySecondRight(EndRider *o) {
    FigurePlayLoop(RIDER);
    o->x += TickStep(0x20000);
    FigurePlace(RIDER, o->x, o->y, o->z);
    o->timer += TICK_LAST;
    if (o->timer == 40 && TICK_LAST) {
        o->timer = 0;
        ObjectSetUpdate(o, EndFourthSwaySecondLeft);
    }
    FigureShowOnBoardAgain(RIDER, o->board, o->paint, 0xB);
}

/*
 * @routine 8003A190 EndFourthSwayFirstLeft
 * WHAT IT DOES: Sways to the left, the first time.
 * HOW: x moves by a fixed step for 45 frames.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthSwayFirstLeft(EndRider *o) {
    FigurePlayLoop(RIDER);
    o->x -= TickStep(0x28000);
    FigurePlace(RIDER, o->x, o->y, o->z);
    o->timer += TICK_LAST;
    if (o->timer == 45 && TICK_LAST) {
        o->timer = 0;
        ObjectSetUpdate(o, EndFourthSwaySecondRight);
    }
    FigureShowOnBoardAgain(RIDER, o->board, o->paint, 0xB);
}

/*
 * @routine 8003A21C EndFourthSwayFirstRight
 * WHAT IT DOES: Sways to the right, the first time.
 * HOW: x moves by a fixed step for 30 frames.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthSwayFirstRight(EndRider *o) {
    FigurePlayLoop(RIDER);
    o->x += TickStep(0x28000);
    FigurePlace(RIDER, o->x, o->y, o->z);
    o->timer += TICK_LAST;
    if (o->timer == 30 && TICK_LAST) {
        o->timer = 0;
        ObjectSetUpdate(o, EndFourthSwayFirstLeft);
    }
    FigureShowOnBoardAgain(RIDER, o->board, o->paint, 0xB);
}

/*
 * @routine 8003A2A8 EndFourthWaitSway
 * WHAT IT DOES: Loops its animation until it starts to sway.
 * HOW: 45 frames into step 0x23 the next routine.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthWaitSway(EndRider *o) {
    FigurePlayLoop(RIDER);
    FigureShowOnBoardAgain(RIDER, o->board, o->paint, 0xB);
    if (ending_step == 0x23 && TICK_LAST) {
        o->timer++;
        if (o->timer == 45) {
            o->timer = 0;
            ObjectSetUpdate(o, EndFourthSwayFirstRight);
        }
    }
}

/*
 * @routine 8003A324 EndFourthSecondEntry
 * WHAT IT DOES: Comes in from the left to its place.
 * HOW: x rises to its mark; passing the middle moves the scene on once.
 * Entry: the rider. Exit: the scene step 0x21.
 */
void EndFourthSecondEntry(EndRider *o) {
    FigurePlayLoop(RIDER);
    o->x = EndStep(o->x, 0x28000, UNITS(128));
    if (o->x >= UNITS(128) && TICK_LAST) {
        o->timer = 0;
        o->x = UNITS(128);
        ObjectSetUpdate(o, EndFourthWaitSway);
    }
    if (o->x >= UNITS(32) && ending_step == 0x20 && TICK_LAST) {
        ending_step = 0x21;
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShowOnBoardAgain(RIDER, o->board, o->paint, 0xB);
}

/*
 * @routine 8003A3E0 EndFourthRushOutLeft
 * WHAT IT DOES: Rushes out to the left.
 * HOW: The looping animation runs, x moves by a fixed step and stops at its
 *   mark, where the next routine takes over.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthRushOutLeft(EndRider *o) {
    FigurePlayLoop(RIDER);
    o->x = EndStep(o->x, -0x60000, UNITS(-160));
    if (o->x <= UNITS(-160) && TICK_LAST) {
        o->x = UNITS(-160);
        ObjectSetUpdate(o, EndFourthSecondEntry);
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShowOnBoardAgain(RIDER, o->board, o->paint, 0xB);
}

/*
 * @routine 8003A46C EndFourthRepeatInPlace
 * WHAT IT DOES: Plays one animation again and again, and lets the scene go
 *   on after the third.
 * HOW: The scene steps from 0x1D to 0x1E once the animation has been
 *   running for three frames of that step. At step 0x20 the next routine.
 * Entry: the rider. Exit: the scene step 0x1E.
 */
void EndFourthRepeatInPlace(EndRider *o) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    FigureShowOnBoardAgain(RIDER, o->board, o->paint, 0xB);
    if (done == 0 && ending_step == 0x1D && TICK_LAST) {
        o->timer++;
        if (o->timer == 3) {
            ending_step = 0x1E;
            o->timer = 0;
        }
    }
    if (done == 1 && TICK_LAST) {
        FigureStartMotion(RIDER, 0x4A);
    }
    if (ending_step == 0x20 && TICK_LAST) {
        o->timer = 0;
        ObjectSetUpdate(o, EndFourthRushOutLeft);
        FigureStartMotion(RIDER, 0x4B);
    }
}

/*
 * @routine 8003A538 EndFourthWaitRepeat
 * WHAT IT DOES: Holds still until the third rider has come.
 * HOW: At step 0x1D the next routine.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthWaitRepeat(EndRider *o) {
    FigureShowOnBoardAgain(RIDER, o->board, o->paint, 0xB);
    if (ending_step == 0x1D && TICK_LAST) {
        ObjectSetUpdate(o, EndFourthRepeatInPlace);
        FigureStartMotion(RIDER, 0x4A);
    }
}

/*
 * @routine 8003A598 EndFourthComeLeft
 * WHAT IT DOES: Comes slowly to the left with its board and lets the scene
 *   go on.
 * HOW: The looping animation runs, x moves by a fixed step and stops at its
 *   mark, where the next routine takes over.
 * Entry: the rider. Exit: the scene step 0x1C.
 */
void EndFourthComeLeft(EndRider *o) {
    FigurePlayLoop(RIDER);
    o->x = EndStep(o->x, -0x18000, UNITS(200));
    if (o->x <= UNITS(200) && TICK_LAST) {
        o->x = UNITS(200);
        ObjectSetUpdate(o, EndFourthWaitRepeat);
        ending_step = 0x1C;
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShowOnBoardAgain(RIDER, o->board, o->paint, 0xB);
}

/*
 * @routine 8003A634 EndFourthBoardSecond
 * WHAT IT DOES: Plays the second of two animations with the board.
 * HOW: Drawn with the board. When the animation has ended the rider is set
 *   further left.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthBoardSecond(EndRider *o) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    FigureShowOnBoard(RIDER, o->board, o->paint);
    if (done == 1 && TICK_LAST) {
        ObjectSetUpdate(o, EndFourthComeLeft);
        FigureStartMotion(RIDER, 0x49);
        o->x -= 0x140000;
    }
}

/*
 * @routine 8003A6A8 EndFourthBoardFirst
 * WHAT IT DOES: Plays the first of two animations with the board.
 * HOW: Steps the animation; when it has ended it gives way to the next.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthBoardFirst(EndRider *o) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    FigureShowOnBoard(RIDER, o->board, o->paint);
    if (done == 1 && TICK_LAST) {
        ObjectSetUpdate(o, EndFourthBoardSecond);
        FigureStartMotion(RIDER, 0x42);
    }
}

/*
 * @routine 8003A70C EndFourthRestAtRight
 * WHAT IT DOES: Rests at the right, then calls the boards away.
 * HOW: Counts 30 frames without moving the animation. Step 0x1B takes the
 *   flying boards off the list; from here on the rider is drawn with its
 *   own.
 * Entry: the rider. Exit: the scene step 0x1B.
 */
void EndFourthRestAtRight(EndRider *o) {
    FigureShow(RIDER);
    o->timer += TICK_LAST;
    if (o->timer == 30 && TICK_LAST) {
        o->timer = 0;
        ending_step = 0x1B;
        ObjectSetUpdate(o, EndFourthBoardFirst);
        FigureStartMotion(RIDER, 0x41);
    }
}

/*
 * @routine 8003A77C EndFourthSlideRight
 * WHAT IT DOES: Slides on to the right after the second leap.
 * HOW: x rises while the animation runs.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthSlideRight(EndRider *o) {
    if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
        ObjectSetUpdate(o, EndFourthRestAtRight);
    } else if (FigurePlaying(RIDER)) {
        o->x += TickStep(0x40000);
        FigurePlace(RIDER, o->x, o->y, o->z);
    }
    FigureShow(RIDER);
}

/*
 * @routine 8003A7EC EndFourthRelayLeapSecond
 * WHAT IT DOES: Leaps right in a low arc, the second time.
 * HOW: x moves by a fixed step, y rises for four frames and falls after
 *   them.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthRelayLeapSecond(EndRider *o) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    o->x += TickStep(0x70000);
    if (o->timer < 4) {
        o->y += TickStep(0x50000);
    } else {
        o->y -= TickStep(0x50000);
    }
    o->timer += TICK_LAST;
    if (done == 1 && TICK_LAST) {
        o->timer = 0;
        ObjectSetUpdate(o, EndFourthSlideRight);
        FigureStartMotion(RIDER, 0x40);
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShow(RIDER);
}

/*
 * @routine 8003A8A4 EndFourthRelayLeapFirst
 * WHAT IT DOES: Leaps right out of the relay and lets the scene go on.
 * HOW: x and y rise by fixed steps while the animation runs. He is drawn one step
 *   behind in y, which the half step allows for.
 * Entry: the rider. Exit: the scene step 0x1A.
 */
void EndFourthRelayLeapFirst(EndRider *o) {
    s32 done;

    o->x += TickStep(0x100000);
    FigurePlace(RIDER, o->x, !TICK_LAST && o->y > 0 ? o->y - (0x50000 >> 1) : o->y, o->z);
    done = FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (TICK_LAST) {
        o->y += 0x50000;
    }
    if (done == 1 && TICK_LAST) {
        o->timer = 0;
        ending_step = 0x1A;
        ObjectSetUpdate(o, EndFourthRelayLeapSecond);
        FigureStartMotion(RIDER, 0x3F);
    }
}

/*
 * @routine 8003A944 EndFourthRelayLand
 * WHAT IT DOES: Lands in the relay and passes the turn on.
 * HOW: The animation is stepped once, or twice from the third jump on.
 * Entry: the rider. Exit: ending_relay_turn moved on.
 */
void EndFourthRelayLand(EndRider *o) {
    s32 i;
    s32 done;
    s32 steps;

    if (o->count >= 3) {
        steps = 2;
    } else {
        steps = 1;
    }
    for (i = 0; i < steps; i++) {
        done = FigurePlayOnce(RIDER);
    }
    FigureShow(RIDER);
    if (done == 1 && TICK_LAST) {
        ending_relay_turn++;
        ObjectSetUpdate(o, EndFourthRelayWait);
    }
}

/*
 * @routine 8003A9E0 EndFourthRelayJump
 * WHAT IT DOES: Jumps to and fro in the relay.
 * HOW: A jump takes four frames, up for two and down after them; at turns 1
 *   and 5 it goes right, else left. From the third jump on two frames are
 *   done at once. In the middle of the 13th the turn becomes 5, and its end
 *   is the leap out of the relay. The first of a frame's two ticks only shows
 *   the rider half way on, which with two frames at once is the first of them.
 * Entry: the rider. Exit: ending_relay_turn set to 5 in the last jump.
 */
void EndFourthRelayJump(EndRider *o) {
    s32 i;
    s32 steps;
    s32 across;
    s32 up;

    if (o->count >= 3) {
        steps = 2;
    } else {
        steps = 1;
    }
    if (!TICK_LAST) {
        for (i = 0; i < steps; i++) {
            FigurePlayOnce(RIDER);
        }
        if (o->timer < 4) {
            across = (ending_relay_turn == 1 || ending_relay_turn == 5 ? 0x100000 : -0x100000) * steps / 2;
            up = (o->timer < 2 ? 0x90000 : -0x90000) * steps / 2;
            FigurePlace(RIDER, o->x + across, o->y + up, o->z);
        }
        FigureShow(RIDER);
        return;
    }
    for (i = 0; i < steps; i++) {
        FigurePlayOnce(RIDER);
        FigureShow(RIDER);
        o->timer++;
        if (o->timer < 5) {
            if (ending_relay_turn == 1 || ending_relay_turn == 5) {
                o->x += 0x100000;
            } else {
                o->x -= 0x100000;
            }
            if (o->timer < 3) {
                o->y += 0x90000;
            } else {
                o->y -= 0x90000;
            }
            FigurePlace(RIDER, o->x, o->y, o->z);
            if (o->count == 13 && ending_relay_turn == 1 && o->timer == 3) {
                ending_relay_turn = 5;
            }
        } else {
            o->timer = 0;
            o->y = 0;
            FigurePlace(RIDER, o->x, o->y, o->z);
            ObjectSetUpdate(o, EndFourthRelayLand);
            if (ending_relay_turn == 1 || ending_relay_turn == 5) {
                FigureStartMotion(RIDER, 0x3A);
            } else {
                FigureStartMotion(RIDER, 0x3C);
                o->count++;
            }
            if (o->count == 13 && ending_relay_turn == 5) {
                ObjectSetUpdate(o, EndFourthRelayLeapFirst);
                FigureStartMotion(RIDER, 0x3E);
                o->count = 0;
            }
            break;
        }
    }
}

/*
 * @routine 8003AC00 EndFourthRelayWait
 * WHAT IT DOES: Waits for its turns in the relay, 1 and 3.
 * HOW: Starts the jump that goes with the turn. The first one is entered
 *   with the timer still at 15, so it starts in mid air.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthRelayWait(EndRider *o) {
    FigureShow(RIDER);
    if ((ending_relay_turn == 1 || ending_relay_turn == 3) && TICK_LAST) {
        ObjectSetUpdate(o, EndFourthRelayJump);
        if (ending_relay_turn == 1) {
            o->turn_y = QUARTER_TURN;
            if (o->timer == 15) {
                FigureStartMotion(RIDER, 0x39);
                o->timer = 2;
                o->y = UNITS(18);
            } else {
                FigureStartMotion(RIDER, 0x3D);
            }
        } else {
            o->turn_y = QUARTER_TURN;
            FigureStartMotion(RIDER, 0x3B);
        }
        FigureTurn(RIDER, o->turn_x, o->turn_y, o->turn_z);
    }
}

/*
 * @routine 8003ACD0 EndFourthRestBeforeRelay
 * WHAT IT DOES: Rests a moment and lets the scene go on to the relay.
 * HOW: Counts 15 frames and leaves the timer there.
 * Entry: the rider. Exit: the scene step 0x19.
 */
void EndFourthRestBeforeRelay(EndRider *o) {
    FigureShow(RIDER);
    o->timer += TICK_LAST;
    if (o->timer == 15 && TICK_LAST) {
        ending_step = 0x19;
        ObjectSetUpdate(o, EndFourthRelayWait);
        FigurePlace(RIDER, o->x, o->y, o->z);
    }
}

/*
 * @routine 8003AD40 EndFourthHoldBeforeRelay
 * WHAT IT DOES: Holds an animation before the relay and lets the scene go
 *   on.
 * HOW: Steps the animation; when it has ended and held for 10 frames it
 *   gives way to the next.
 * Entry: the rider. Exit: the scene step 0x18.
 */
void EndFourthHoldBeforeRelay(EndRider *o) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (done == 1 && TICK_LAST) {
        o->timer++;
        if (o->timer == 10) {
            o->timer = 0;
            ending_step = 0x18;
            ObjectSetUpdate(o, EndFourthRestBeforeRelay);
        }
    }
}

/*
 * @routine 8003ADC0 EndFourthComeBackLeft
 * WHAT IT DOES: Comes back to the left after the boards have flown.
 * HOW: x and z fall by fixed steps to their mark.
 * Entry: the rider. Exit: the scene step 0x17.
 */
void EndFourthComeBackLeft(EndRider *o) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    o->x = EndStep(o->x, -0x30000, UNITS(45));
    o->z -= TickStep(0x10000);
    if (o->x <= UNITS(45) && TICK_LAST) {
        o->x = UNITS(45);
        o->z = UNITS(-2);
        ObjectSetUpdate(o, EndFourthHoldBeforeRelay);
        FigureStartMotion(RIDER, 0x38);
        ending_step = 0x17;
        o->turn_y = QUARTER_TURN;
        FigureTurn(RIDER, o->turn_x, o->turn_y, o->turn_z);
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
}

/*
 * @routine 8003AE8C EndFourthRepeatBeforeComeBack
 * WHAT IT DOES: Plays one animation twice before it comes back left.
 * HOW: A first frame is drawn as usual, the later ones by the twin of that
 *   routine.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthRepeatBeforeComeBack(EndRider *o) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    if (o->count == 0) {
        FigureShow(RIDER);
    } else {
        FigureShowAgain(RIDER);
    }
    o->count += TICK_LAST;
    if (done == 1 && TICK_LAST) {
        o->count = 0;
        o->timer++;
        if (o->timer < 2) {
            FigureStartMotion(RIDER, 0x37);
        } else {
            o->timer = 0;
            ObjectSetUpdate(o, EndFourthComeBackLeft);
            FigureStartMotion(RIDER, 0xF);
            o->turn_y = THREE_QUARTER_TURN;
            FigureTurn(RIDER, o->turn_x, o->turn_y, o->turn_z);
        }
    }
}

/*
 * @routine 8003AF6C EndFourthBeforeRepeat
 * WHAT IT DOES: Plays an animation before the repeated one.
 * HOW: Steps the animation; when it has ended it gives way to the next.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthBeforeRepeat(EndRider *o) {
    if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
        o->count = 0;
        ObjectSetUpdate(o, EndFourthRepeatBeforeComeBack);
        FigureStartMotion(RIDER, 0x37);
    }
    FigureShow(RIDER);
}

/*
 * @routine 8003AFC0 EndFourthMoveAsBoardsFly
 * WHAT IT DOES: Moves right as the boards fly, and waits for the third
 *   rider.
 * HOW: x rises while the animation runs; a mark appears in its second
 *   frame. At step 0x16 the next routine.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthMoveAsBoardsFly(EndRider *o) {
    FigurePlayOnce(RIDER);
    if (FigurePlaying(RIDER)) {
        o->x += TickStep(0x48000);
        FigurePlace(RIDER, o->x, o->y, o->z);
        o->timer += TICK_LAST;
        if (o->timer == 2 && TICK_LAST) {
            EndBurstMake(-20, -64, RIDER, 1);
        }
    }
    if (ending_step == 0x16 && TICK_LAST) {
        o->timer = 0;
        ObjectSetUpdate(o, EndFourthBeforeRepeat);
        FigureStartMotion(RIDER, 0x36);
    }
    FigureShow(RIDER);
}

/*
 * @routine 8003B074 EndFourthStandAtMark
 * WHAT IT DOES: Stands at its mark until the boards fly.
 * HOW: The animation is started again every 16 frames after its end; at
 *   step 0x15 the next routine.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthStandAtMark(EndRider *o) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (ending_step == 0x15 && TICK_LAST) {
        o->timer = 0;
        ObjectSetUpdate(o, EndFourthMoveAsBoardsFly);
        o->turn_y = QUARTER_TURN;
        FigureTurn(RIDER, o->turn_x, o->turn_y, o->turn_z);
        FigureStartMotion(RIDER, 0x28);
    } else if (done == 1 && TICK_LAST) {
        o->timer++;
        if (o->timer == 16) {
            o->timer = 0;
            FigureStartMotion(RIDER, 0x27);
        }
    }
}

/*
 * @routine 8003B134 EndFourthFirstEntry
 * WHAT IT DOES: Comes in from the right, its board gliding beside it, and
 *   lets the scene go on.
 * HOW: x falls to its mark; the animation is started again every 16 frames
 *   after its end.
 * Entry: the rider. Exit: the scene step 0x14.
 */
void EndFourthFirstEntry(EndRider *o) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    o->x = EndStep(o->x, -0x48000, UNITS(224));
    if (o->x <= UNITS(224) && TICK_LAST) {
        o->x = UNITS(224);
        ObjectSetUpdate(o, EndFourthStandAtMark);
        ending_step = 0x14;
    } else if (done == 1 && TICK_LAST) {
        o->timer++;
        if (o->timer == 16) {
            o->timer = 0;
            FigureStartMotion(RIDER, 0x27);
        }
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShow(RIDER);
}

/*
 * @routine 8003B1F8 EndFourthWaitFirstEntry
 * WHAT IT DOES: Waits out of sight to come in, and makes its board.
 * HOW: At step 0x13 the board is put a little ahead of the rider: by the step
 *   it takes itself in this same tick.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthWaitFirstEntry(EndRider *o) {
    if (ending_step == 0x13 && TICK_LAST) {
        ObjectSetUpdate(o, EndFourthFirstEntry);
        EndBoardMake(o->x + TickStep(0x48000), UNITS(72), UNITS(-9), o->board, o->paint, 2);
    }
}

/*
 * @routine 8003B264 EndFourthInit
 * WHAT IT DOES: Starts the fourth rider of the ending.
 * HOW: Stands it far to the right, loads character 3 into its slot and
 *   starts its animation.
 * Entry: the rider. Exit: nothing.
 */
void EndFourthInit(EndRider *o) {
    o->x = 0x3B48000;
    o->y = 0;
    o->z = 0;
    o->turn_x = 0;
    o->turn_y = 0;
    o->turn_z = 0;
    o->timer = 0;
    o->count = 0;
    o->board = 0;
    o->paint = 3;
    FigureInit(RIDER, 3);
    FigureStartMotion(RIDER, 0x27);
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureTurn(RIDER, o->turn_x, o->turn_y, o->turn_z);
    ObjectSetUpdate(o, EndFourthWaitFirstEntry);
}
