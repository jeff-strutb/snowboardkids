/* The ending's third rider: everything the rider in model slot 2 does while the
 * staff roll runs. It is one object that hands itself from routine to routine;
 * each routine waits for a step of the scene, for its animation to end or for
 * a place to be reached, and then names the next. The routines lie in the file
 * last act first. */
#include "sbk.h"
#include "ending.h"

#define RIDER 2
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
extern u8 end_trail_off[5];  /* set to take away the marks that follow a rider */

/*
 * @routine 800373E0 EndThirdLastPose
 * WHAT IT DOES: The last routine: holds the closing animation.
 * HOW: Steps the animation and draws; no routine follows.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdLastPose(EndRider *o) {
    FigurePlayOnce(RIDER);
    FigureShow(RIDER);
}

/*
 * @routine 8003740C EndThirdWaitLastPose
 * WHAT IT DOES: Waits for the call to the closing animation.
 * HOW: Runs its animation and is drawn until the scene reaches step 0x41.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdWaitLastPose(EndRider *o) {
    FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (ending_step == 0x41 && TICK_LAST) {
        ObjectSetUpdate(o, EndThirdLastPose);
        FigureStartMotion(RIDER, 0x56);
        o->turn_y = THREE_QUARTER_TURN;
        FigureTurn(RIDER, o->turn_x, o->turn_y, o->turn_z);
    }
}

/*
 * @routine 80037484 EndThirdWaitBeforeLast
 * WHAT IT DOES: Loops an animation until the one before the last is called.
 * HOW: Runs its animation and is drawn until the scene reaches step 0x40.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdWaitBeforeLast(EndRider *o) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    if (ending_step == 0x40 && TICK_LAST) {
        ObjectSetUpdate(o, EndThirdWaitLastPose);
        FigureStartMotion(RIDER, 0x68);
    }
}

/*
 * @routine 800374DC EndThirdRestAfterSet
 * WHAT IT DOES: Rests after its set of four animations and lets the scene
 *   go on.
 * HOW: Counts 30 frames, then the next routine.
 * Entry: the rider. Exit: the scene step 0x3F.
 */
void EndThirdRestAfterSet(EndRider *o) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    o->timer += TICK_LAST;
    if (o->timer == 30 && TICK_LAST) {
        o->timer = 0;
        ObjectSetUpdate(o, EndThirdWaitBeforeLast);
        ending_step = 0x3F;
    }
}

/*
 * @routine 80037548 EndThirdSetLast
 * WHAT IT DOES: Plays the last animation of a set of four.
 * HOW: Steps the animation; when it has ended it gives way to the next.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdSetLast(EndRider *o) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (done == 1 && TICK_LAST) {
        ObjectSetUpdate(o, EndThirdRestAfterSet);
        FigureStartMotion(RIDER, 0x67);
    }
}

/*
 * @routine 800375A0 EndThirdSetThird
 * WHAT IT DOES: Plays the third animation of a set of four and holds it for
 *   a moment.
 * HOW: Steps the animation; when it has ended and held for 30 frames it
 *   gives way to the next.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdSetThird(EndRider *o) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (done == 1 && TICK_LAST) {
        o->timer++;
        if (o->timer == 30) {
            o->timer = 0;
            ObjectSetUpdate(o, EndThirdSetLast);
            FigureStartMotion(RIDER, 0x66);
        }
    }
}

/*
 * @routine 80037620 EndThirdSetSecond
 * WHAT IT DOES: Plays the second animation of a set of four and holds it;
 *   at its end a mark appears at the left.
 * HOW: Steps the animation; when it has ended and held for 20 frames it
 *   gives way to the next.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdSetSecond(EndRider *o) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (done == 1 && TICK_LAST) {
        o->timer++;
        if (o->timer == 20) {
            o->timer = 0;
            ObjectSetUpdate(o, EndThirdSetThird);
            FigureStartMotion(RIDER, 0x65);
            EndOpenMarkMake(-31, -107);
        }
    }
}

/*
 * @routine 800376AC EndThirdWaitSet
 * WHAT IT DOES: Waits for its set of four animations.
 * HOW: Runs its animation and is drawn until the scene reaches step 0x3E.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdWaitSet(EndRider *o) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    if (ending_step == 0x3E && TICK_LAST) {
        o->timer = 0;
        ObjectSetUpdate(o, EndThirdSetSecond);
        FigureStartMotion(RIDER, 0x64);
    }
}

/*
 * @routine 80037708 EndThirdRestBeforeSet
 * WHAT IT DOES: Rests after the second hop and lets the scene go on.
 * HOW: Counts 50 frames, then the next routine.
 * Entry: the rider. Exit: the scene step 0x3D.
 */
void EndThirdRestBeforeSet(EndRider *o) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    o->timer += TICK_LAST;
    if (o->timer == 50 && TICK_LAST) {
        ObjectSetUpdate(o, EndThirdWaitSet);
        ending_step = 0x3D;
    }
}

/*
 * @routine 80037770 EndThirdSecondHopFourth
 * WHAT IT DOES: Plays the fourth animation after the second hop.
 * HOW: Steps the animation; when it has ended it gives way to the next.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdSecondHopFourth(EndRider *o) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (done == 1 && TICK_LAST) {
        ObjectSetUpdate(o, EndThirdRestBeforeSet);
        FigureStartMotion(RIDER, 0x63);
    }
}

/*
 * @routine 800377C8 EndThirdSecondHopThird
 * WHAT IT DOES: Plays the third animation after the second hop.
 * HOW: Steps the animation; when it has ended it gives way to the next.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdSecondHopThird(EndRider *o) {
    if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
        ObjectSetUpdate(o, EndThirdSecondHopFourth);
        FigureStartMotion(RIDER, 0x62);
    }
    FigureShow(RIDER);
}

/*
 * @routine 80037818 EndThirdSecondHopSecond
 * WHAT IT DOES: Plays the second animation after the second hop.
 * HOW: Steps the animation; when it has ended it gives way to the next.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdSecondHopSecond(EndRider *o) {
    if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
        ObjectSetUpdate(o, EndThirdSecondHopThird);
        FigureStartMotion(RIDER, 0x23);
    }
    FigureShow(RIDER);
}

/*
 * @routine 80037868 EndThirdSecondHopDown
 * WHAT IT DOES: Holds the first animation after the second hop.
 * HOW: Steps the animation; when it has ended and held for 15 frames it
 *   gives way to the next.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdSecondHopDown(EndRider *o) {
    if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
        o->timer++;
        if (o->timer == 15) {
            o->timer = 0;
            ObjectSetUpdate(o, EndThirdSecondHopSecond);
            FigureStartMotion(RIDER, 0x22);
        }
    }
    FigureShow(RIDER);
}

/*
 * @routine 800378E0 EndThirdSecondHop
 * WHAT IT DOES: Flies right in an arc, the second time.
 * HOW: x moves on by a fixed step, y rises for four frames and falls after
 *   them, until the animation has ended.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdSecondHop(EndRider *o) {
    s32 dir;
    s32 done;

    done = FigurePlayOnce(RIDER);
    if (o->timer < 5) {
        dir = 1;
    } else {
        dir = -1;
    }
    o->x += TickStep(0x5D000);
    o->y += TickStep(dir * 0x60000);
    o->timer += TICK_LAST;
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShow(RIDER);
    if (done == 1 && TICK_LAST) {
        o->timer = 0;
        ObjectSetUpdate(o, EndThirdSecondHopDown);
        FigureStartMotion(RIDER, 0x21);
    }
}

/*
 * @routine 80037998 EndThirdDashLeft
 * WHAT IT DOES: Dashes to the left, then is sent off on the second hop.
 * HOW: The looping animation runs, x moves by a fixed step and stops at its
 *   mark, where the next routine takes over.
 * Entry: the rider. Exit: the scene step 0x3B and its marks taken away.
 */
void EndThirdDashLeft(EndRider *o) {
    FigurePlayLoop(RIDER);
    o->x = EndStep(o->x, -0x90000, UNITS(-96));
    if (o->x <= UNITS(-96) && TICK_LAST) {
        o->x = UNITS(-96);
        ObjectSetUpdate(o, EndThirdSecondHop);
        o->turn_y = THREE_QUARTER_TURN;
        FigureTurn(RIDER, o->turn_x, o->turn_y, o->turn_z);
        FigureStartMotion(RIDER, 0x20);
        ending_step = 0x3B;
        end_trail_off[RIDER] = 1;
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShow(RIDER);
}

/*
 * @routine 80037A58 EndThirdWaitDashLeft
 * WHAT IT DOES: Loops its animation at the middle until it dashes left.
 * HOW: Runs its animation and is drawn until the scene reaches step 0x3A.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdWaitDashLeft(EndRider *o) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    if (ending_step == 0x3A && TICK_LAST) {
        ObjectSetUpdate(o, EndThirdDashLeft);
    }
}

/*
 * @routine 80037AA4 EndThirdDriftToMiddle
 * WHAT IT DOES: Drifts right to the middle of the picture.
 * HOW: The looping animation runs, x moves by a fixed step and stops at its
 *   mark, where the next routine takes over.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdDriftToMiddle(EndRider *o) {
    FigurePlayLoop(RIDER);
    o->x = EndStep(o->x, 0x24000, UNITS(16));
    if (o->x >= UNITS(16) && TICK_LAST) {
        o->x = UNITS(16);
        ObjectSetUpdate(o, EndThirdWaitDashLeft);
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShow(RIDER);
}

/*
 * @routine 80037B20 EndThirdWaitDriftToMiddle
 * WHAT IT DOES: Loops its animation at the left until it drifts to the
 *   middle.
 * HOW: Runs its animation and is drawn until the scene reaches step 0x38.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdWaitDriftToMiddle(EndRider *o) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    if (ending_step == 0x38 && TICK_LAST) {
        ObjectSetUpdate(o, EndThirdDriftToMiddle);
    }
}

/*
 * @routine 80037B6C EndThirdThirdEntry
 * WHAT IT DOES: Comes in from the right and goes on to the left.
 * HOW: x falls to its mark; passing the right edge moves the scene on once.
 * Entry: the rider. Exit: the scene step 0x34.
 */
void EndThirdThirdEntry(EndRider *o) {
    FigurePlayLoop(RIDER);
    o->x = EndStep(o->x, -0x48000, UNITS(-128));
    if (o->x <= UNITS(-128) && TICK_LAST) {
        o->x = UNITS(-128);
        ObjectSetUpdate(o, EndThirdWaitDriftToMiddle);
    } else if (o->x <= UNITS(304) && ending_step == 0x33 && TICK_LAST) {
        ending_step = 0x34;
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShow(RIDER);
}

/*
 * @routine 80037C28 EndThirdWaitThirdEntry
 * WHAT IT DOES: Waits out of sight to come in from the right.
 * HOW: Not drawn. Twenty frames into step 0x33 it is put at the right edge,
 *   nearer, with a mark that follows it.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdWaitThirdEntry(EndRider *o) {
    if (ending_step == 0x33 && TICK_LAST) {
        o->timer++;
        if (o->timer == 20) {
            o->timer = 0;
            ObjectSetUpdate(o, EndThirdThirdEntry);
            o->x = UNITS(400);
            o->z = UNITS(18);
            end_trail_off[RIDER] = 0;
            EndTrailMake(24, -54, RIDER, 1);
        }
    }
}

/*
 * @routine 80037CAC EndThirdLeaveLeft
 * WHAT IT DOES: Moves out of the picture to the left.
 * HOW: The looping animation runs, x moves by a fixed step and stops at its
 *   mark, where the next routine takes over.
 * Entry: the rider. Exit: the scene step 0x31 and its marks taken away.
 */
void EndThirdLeaveLeft(EndRider *o) {
    FigurePlayLoop(RIDER);
    o->x = EndStep(o->x, -0x48000, UNITS(-400));
    if (o->x <= UNITS(-400) && TICK_LAST) {
        o->x = UNITS(-400);
        ObjectSetUpdate(o, EndThirdWaitThirdEntry);
        ending_step = 0x31;
        end_trail_off[RIDER] = 1;
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShow(RIDER);
}

/*
 * @routine 80037D48 EndThirdLeapLeft
 * WHAT IT DOES: Leaps to the left and lands.
 * HOW: x falls fast, y rises for two frames and falls after them; when the
 *   animation has ended the rider is set on the ground with a mark that
 *   follows it.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdLeapLeft(EndRider *o) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    o->x -= TickStep(0x100000);
    if (o->timer < 2) {
        o->y += TickStep(0x140000);
    } else {
        o->y -= TickStep(0x140000);
    }
    o->timer += TICK_LAST;
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShow(RIDER);
    if (done == 1 && TICK_LAST) {
        o->timer = 0;
        ObjectSetUpdate(o, EndThirdLeaveLeft);
        o->y = 0;
        FigurePlace(RIDER, o->x, o->y, o->z);
        FigureStartMotion(RIDER, 0x1B);
        end_trail_off[RIDER] = 0;
        EndTrailMake(24, -54, RIDER, 1);
    }
}

/*
 * @routine 80037E3C EndThirdWaitLeapLeft
 * WHAT IT DOES: Holds still until it leaps left.
 * HOW: Runs its animation and is drawn until the scene reaches step 0x2F.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdWaitLeapLeft(EndRider *o) {
    FigureShow(RIDER);
    if (ending_step == 0x2F && TICK_LAST) {
        ObjectSetUpdate(o, EndThirdLeapLeft);
        FigureStartMotion(RIDER, 0x4E);
        EndBurstMake(8, -64, RIDER, 0);
    }
}

/*
 * @routine 80037EA0 EndThirdCreepRight
 * WHAT IT DOES: Creeps to the right until the scene goes on.
 * HOW: x creeps up until the scene reaches step 0x2D.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdCreepRight(EndRider *o) {
    FigurePlayLoop(RIDER);
    o->x += TickStep(0x2000);
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShow(RIDER);
    if (ending_step == 0x2D && TICK_LAST) {
        ObjectSetUpdate(o, EndThirdWaitLeapLeft);
    }
}

/*
 * @routine 80037F0C EndThirdPauseBeforeCreep
 * WHAT IT DOES: Stays in place for a moment and lets the scene go on.
 * HOW: Counts 25 frames, then the next routine.
 * Entry: the rider. Exit: the scene step 0x2C.
 */
void EndThirdPauseBeforeCreep(EndRider *o) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    o->timer += TICK_LAST;
    if (o->timer == 25 && TICK_LAST) {
        ending_step = 0x2C;
        ObjectSetUpdate(o, EndThirdCreepRight);
        o->timer = 0;
    }
}

/*
 * @routine 80037F74 EndThirdSlideLeft
 * WHAT IT DOES: Slides on to the left.
 * HOW: x falls while the animation runs; at its end the rider is set a
 *   little back.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdSlideLeft(EndRider *o) {
    FigurePlayOnce(RIDER);
    if (FigurePlaying(RIDER)) {
        o->x -= TickStep(0xA0000);
    } else if (TICK_LAST) {
        ObjectSetUpdate(o, EndThirdPauseBeforeCreep);
        FigureStartMotion(RIDER, 0x44);
        o->z = UNITS(-1);
        o->timer = 0;
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShow(RIDER);
}

/*
 * @routine 80037FF8 EndThirdCrossLeft
 * WHAT IT DOES: Crosses the picture to the left.
 * HOW: x and z fall by fixed steps; past the mark x is set further left.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdCrossLeft(EndRider *o) {
    FigurePlayLoop(RIDER);
    o->x -= TickStep(0x38000);
    o->z -= TickStep(0x10000);
    if (o->x <= UNITS(-88) && TICK_LAST) {
        o->x = UNITS(-136);
        ObjectSetUpdate(o, EndThirdSlideLeft);
        FigureStartMotion(RIDER, 0x43);
        o->timer = 0;
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShow(RIDER);
}

/*
 * @routine 80038098 EndThirdWaitCrossLeft
 * WHAT IT DOES: Loops its animation at the right until it crosses.
 * HOW: Runs its animation and is drawn until the scene reaches step 0x2A.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdWaitCrossLeft(EndRider *o) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    if (ending_step == 0x2A && TICK_LAST) {
        ObjectSetUpdate(o, EndThirdCrossLeft);
        o->z = UNITS(-4);
    }
}

/*
 * @routine 800380F0 EndThirdDriftFarRight
 * WHAT IT DOES: Drifts to the right end of the picture.
 * HOW: The looping animation runs, x moves by a fixed step and stops at its
 *   mark, where the next routine takes over.
 * Entry: the rider. Exit: the scene step 0x29 and its marks taken away.
 */
void EndThirdDriftFarRight(EndRider *o) {
    FigurePlayLoop(RIDER);
    o->x = EndStep(o->x, 0x2D000, UNITS(240));
    if (o->x >= UNITS(240) && TICK_LAST) {
        o->x = UNITS(240);
        ObjectSetUpdate(o, EndThirdWaitCrossLeft);
        ending_step = 0x29;
        end_trail_off[RIDER] = 1;
        EndSlowMarkMake(-16, -78, RIDER);
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShow(RIDER);
}

/*
 * @routine 80038194 EndThirdWaitDriftFarRight
 * WHAT IT DOES: Loops its animation until it drifts to the right end.
 * HOW: Runs its animation and is drawn until the scene reaches step 0x28.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdWaitDriftFarRight(EndRider *o) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    if (ending_step == 0x28 && TICK_LAST) {
        ObjectSetUpdate(o, EndThirdDriftFarRight);
    }
}

/*
 * @routine 800381E0 EndThirdSwayRight
 * WHAT IT DOES: Sways to the right.
 * HOW: The looping animation runs, x moves by a fixed step and stops at its
 *   mark, where the next routine takes over.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdSwayRight(EndRider *o) {
    FigurePlayLoop(RIDER);
    o->x = EndStep(o->x, 0x2E000, UNITS(-48));
    if (o->x >= UNITS(-48) && TICK_LAST) {
        o->x = UNITS(-48);
        ObjectSetUpdate(o, EndThirdWaitDriftFarRight);
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShow(RIDER);
}

/*
 * @routine 8003825C EndThirdSwayRestLeft
 * WHAT IT DOES: Stays at the left for a moment.
 * HOW: Counts 15 frames, then the next routine.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdSwayRestLeft(EndRider *o) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    o->timer += TICK_LAST;
    if (o->timer == 15 && TICK_LAST) {
        o->timer = 0;
        ObjectSetUpdate(o, EndThirdSwayRight);
    }
}

/*
 * @routine 800382BC EndThirdSwayLeft
 * WHAT IT DOES: Sways to the left.
 * HOW: The looping animation runs, x moves by a fixed step and stops at its
 *   mark, where the next routine takes over.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdSwayLeft(EndRider *o) {
    FigurePlayLoop(RIDER);
    o->x = EndStep(o->x, -0x2E000, UNITS(-128));
    if (o->x <= UNITS(-128) && TICK_LAST) {
        o->x = UNITS(-128);
        ObjectSetUpdate(o, EndThirdSwayRestLeft);
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShow(RIDER);
}

/*
 * @routine 80038340 EndThirdSwayRestRight
 * WHAT IT DOES: Stays in place for a moment and lets the scene go on.
 * HOW: Counts 25 frames, then the next routine.
 * Entry: the rider. Exit: the scene step 0x27.
 */
void EndThirdSwayRestRight(EndRider *o) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    o->timer += TICK_LAST;
    if (o->timer == 25 && TICK_LAST) {
        o->timer = 0;
        ObjectSetUpdate(o, EndThirdSwayLeft);
        ending_step = 0x27;
    }
}

/*
 * @routine 800383AC EndThirdEaseRight
 * WHAT IT DOES: Eases back to the right.
 * HOW: The looping animation runs, x moves by a fixed step and stops at its
 *   mark, where the next routine takes over.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdEaseRight(EndRider *o) {
    FigurePlayLoop(RIDER);
    o->x = EndStep(o->x, 0x20000, UNITS(-40));
    if (o->x >= UNITS(-40) && TICK_LAST) {
        o->x = UNITS(-40);
        ObjectSetUpdate(o, EndThirdSwayRestRight);
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShow(RIDER);
}

/*
 * @routine 80038424 EndThirdStartEaseRight
 * WHAT IT DOES: Lets the scene go on and turns back to the right at once.
 * HOW: The test was meant to wait for step 0x26 but sets it: one = for two,
 *   so it always holds.
 * Entry: the rider. Exit: the scene step 0x26.
 */
void EndThirdStartEaseRight(EndRider *o) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    if (TICK_LAST && (ending_step = 0x26)) {
        ObjectSetUpdate(o, EndThirdEaseRight);
    }
}

/*
 * @routine 80038478 EndThirdDropLeft
 * WHAT IT DOES: Drops back to the left.
 * HOW: The looping animation runs, x moves by a fixed step and stops at its
 *   mark, where the next routine takes over.
 * Entry: the rider. Exit: the scene step 0x25.
 */
void EndThirdDropLeft(EndRider *o) {
    FigurePlayLoop(RIDER);
    o->x = EndStep(o->x, -0x2C000, UNITS(-171));
    if (o->x <= UNITS(-171) && TICK_LAST) {
        o->x = UNITS(-171);
        ObjectSetUpdate(o, EndThirdStartEaseRight);
        ending_step = 0x25;
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShow(RIDER);
}

/*
 * @routine 80038508 EndThirdWaitDropLeft
 * WHAT IT DOES: Loops its animation until it drops back.
 * HOW: Eighteen frames into step 0x24 the next routine.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdWaitDropLeft(EndRider *o) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    if (ending_step == 0x24 && TICK_LAST) {
        o->timer++;
        if (o->timer == 18) {
            o->timer = 0;
            ObjectSetUpdate(o, EndThirdDropLeft);
        }
    }
}

/*
 * @routine 8003857C EndThirdSecondEntry
 * WHAT IT DOES: Comes in from the left.
 * HOW: x rises to its mark; passing the left edge moves the scene on once.
 * Entry: the rider. Exit: the scene step 0x22.
 */
void EndThirdSecondEntry(EndRider *o) {
    FigurePlayLoop(RIDER);
    o->x = EndStep(o->x, 0x28000, UNITS(-48));
    if (o->x >= UNITS(-48) && TICK_LAST) {
        o->x = UNITS(-48);
        ObjectSetUpdate(o, EndThirdWaitDropLeft);
    }
    if (o->x >= UNITS(-96) && ending_step == 0x21 && TICK_LAST) {
        ending_step = 0x22;
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShow(RIDER);
}

/*
 * @routine 80038628 EndThirdWaitSecondEntry
 * WHAT IT DOES: Waits out of sight to come in from the left.
 * HOW: Not drawn. At step 0x21 the next routine, with a mark that follows
 *   the rider.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdWaitSecondEntry(EndRider *o) {
    if (ending_step == 0x21 && TICK_LAST) {
        ObjectSetUpdate(o, EndThirdSecondEntry);
        end_trail_off[RIDER] = 0;
        EndTrailMake(24, -54, RIDER, 1);
    }
}

/*
 * @routine 80038678 EndThirdRushOutLeft
 * WHAT IT DOES: Rushes out of the picture to the left.
 * HOW: The looping animation runs, x moves by a fixed step and stops at its
 *   mark, where the next routine takes over.
 * Entry: the rider. Exit: its marks taken away.
 */
void EndThirdRushOutLeft(EndRider *o) {
    FigurePlayLoop(RIDER);
    o->x = EndStep(o->x, -0x60000, UNITS(-400));
    if (o->x <= UNITS(-400) && TICK_LAST) {
        o->x = UNITS(-400);
        ObjectSetUpdate(o, EndThirdWaitSecondEntry);
        end_trail_off[RIDER] = 1;
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShow(RIDER);
}

/*
 * @routine 80038704 EndThirdSetOffLeft
 * WHAT IT DOES: Sets off to the left.
 * HOW: The looping animation runs, x moves by a fixed step and stops at its
 *   mark, where the next routine takes over.
 * Entry: the rider. Exit: the scene step 0x20.
 */
void EndThirdSetOffLeft(EndRider *o) {
    FigurePlayLoop(RIDER);
    o->x = EndStep(o->x, -0x50000, UNITS(-160));
    if (o->x <= UNITS(-160) && TICK_LAST) {
        o->x = UNITS(-160);
        ObjectSetUpdate(o, EndThirdRushOutLeft);
        FigureStartMotion(RIDER, 0x1B);
        o->turn_y = THREE_QUARTER_TURN;
        FigureTurn(RIDER, o->turn_x, o->turn_y, o->turn_z);
        ending_step = 0x20;
        end_trail_off[RIDER] = 0;
        EndTrailMake(24, -54, RIDER, 1);
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShow(RIDER);
}

/*
 * @routine 800387D4 EndThirdHoldBeforeSetOff
 * WHAT IT DOES: Plays an animation and holds it before setting off.
 * HOW: Steps the animation; when it has ended and held for 20 frames it
 *   gives way to the next.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdHoldBeforeSetOff(EndRider *o) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (done == 1 && TICK_LAST) {
        o->timer++;
        if (o->timer == 20) {
            o->timer = 0;
            ObjectSetUpdate(o, EndThirdSetOffLeft);
            FigureStartMotion(RIDER, 0x48);
        }
    }
}

/*
 * @routine 80038854 EndThirdPlayBeforeSetOff
 * WHAT IT DOES: Plays the first of two animations before setting off.
 * HOW: Steps the animation; when it has ended it gives way to the next.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdPlayBeforeSetOff(EndRider *o) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (done == 1 && TICK_LAST) {
        ObjectSetUpdate(o, EndThirdHoldBeforeSetOff);
        FigureStartMotion(RIDER, 0x47);
        EndBurstMake(5, -70, RIDER, 0);
    }
}

/*
 * @routine 800388C0 EndThirdShuffleLeft
 * WHAT IT DOES: Shuffles to the left and stops for a moment.
 * HOW: x falls while the animation runs; after it 15 frames are counted.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdShuffleLeft(EndRider *o) {
    FigurePlayOnce(RIDER);
    if (FigurePlaying(RIDER)) {
        o->x -= TickStep(0x20000);
        FigurePlace(RIDER, o->x, o->y, o->z);
    } else if (TICK_LAST) {
        o->timer++;
        if (o->timer == 15) {
            o->timer = 0;
            ObjectSetUpdate(o, EndThirdPlayBeforeSetOff);
            FigureStartMotion(RIDER, 0x46);
        }
    }
    FigureShow(RIDER);
}

/*
 * @routine 80038954 EndThirdWaitShuffleLeft
 * WHAT IT DOES: Holds still until it shuffles left.
 * HOW: Runs its animation and is drawn until the scene reaches step 0x1E.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdWaitShuffleLeft(EndRider *o) {
    FigureShow(RIDER);
    if (ending_step == 0x1E && TICK_LAST) {
        o->timer = 0;
        ObjectSetUpdate(o, EndThirdShuffleLeft);
        FigureStartMotion(RIDER, 0x45);
        EndFlashMake(42, -87);
    }
}

/*
 * @routine 800389B4 EndThirdComeLeft
 * WHAT IT DOES: Comes to the left and lets the scene go on.
 * HOW: x falls while the animation runs; five frames after it the scene
 *   goes on.
 * Entry: the rider. Exit: the scene step 0x1D.
 */
void EndThirdComeLeft(EndRider *o) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (done == 1 && TICK_LAST) {
        o->timer++;
        if (o->timer == 5) {
            o->timer = 0;
            ObjectSetUpdate(o, EndThirdWaitShuffleLeft);
            ending_step = 0x1D;
        }
    } else if (FigurePlaying(RIDER)) {
        o->x -= TickStep(0x48000);
        FigurePlace(RIDER, o->x, o->y, o->z);
    }
}

/*
 * @routine 80038A54 EndThirdHoldBeforeComing
 * WHAT IT DOES: Plays an animation and holds it before coming left.
 * HOW: Steps the animation; when it has ended and held for 20 frames it
 *   gives way to the next.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdHoldBeforeComing(EndRider *o) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (done == 1 && TICK_LAST) {
        o->timer++;
        if (o->timer == 20) {
            o->timer = 0;
            ObjectSetUpdate(o, EndThirdComeLeft);
            FigureStartMotion(RIDER, 0x35);
            EndBurstMake(8, -64, RIDER, 0);
        }
    }
}

/*
 * @routine 80038AE8 EndThirdWaitAtBack
 * WHAT IT DOES: Plays an animation at the back until the scene goes on.
 * HOW: Runs its animation and is drawn until the scene reaches step 0x1C.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdWaitAtBack(EndRider *o) {
    FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (ending_step == 0x1C && TICK_LAST) {
        o->timer = 0;
        ObjectSetUpdate(o, EndThirdHoldBeforeComing);
        FigureStartMotion(RIDER, 0x34);
    }
}

/*
 * @routine 80038B44 EndThirdRestAtBack
 * WHAT IT DOES: Rests at the back, then is set in its place.
 * HOW: Counts 30 frames without moving the animation.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdRestAtBack(EndRider *o) {
    FigureShow(RIDER);
    o->timer += TICK_LAST;
    if (o->timer == 30 && TICK_LAST) {
        o->timer = 0;
        ObjectSetUpdate(o, EndThirdWaitAtBack);
        FigureStartMotion(RIDER, 0x33);
        o->z = UNITS(-1);
        FigurePlace(RIDER, o->x, o->y, o->z);
    }
}

/*
 * @routine 80038BBC EndThirdMoveBack
 * WHAT IT DOES: Moves away from the picture.
 * HOW: z falls while the animation runs.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdMoveBack(EndRider *o) {
    if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
        ObjectSetUpdate(o, EndThirdRestAtBack);
    } else if (FigurePlaying(RIDER)) {
        o->z -= TickStep(0x40000);
        FigurePlace(RIDER, o->x, o->y, o->z);
    }
    FigureShow(RIDER);
}

/*
 * @routine 80038C2C EndThirdRelayWaitEnd
 * WHAT IT DOES: Waits for the relay to end.
 * HOW: Held still until the relay says 5.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdRelayWaitEnd(EndRider *o) {
    FigureShow(RIDER);
    if (ending_relay_turn == 5 && TICK_LAST) {
        ObjectSetUpdate(o, EndThirdMoveBack);
        FigureStartMotion(RIDER, 0x32);
        o->turn_y = QUARTER_TURN;
        FigureTurn(RIDER, o->turn_x, o->turn_y, o->turn_z);
    }
}

/*
 * @routine 80038C9C EndThirdRelayLast
 * WHAT IT DOES: Takes its last turns in the relay.
 * HOW: At its turn, 2, the animation is played at double speed; its end
 *   passes the turn on. After 4 turns the next routine.
 * Entry: the rider. Exit: ending_relay_turn moved on.
 */
void EndThirdRelayLast(EndRider *o) {
    if (ending_relay_turn == 2) {
        FigurePlayOnce(RIDER);
        if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
            ending_relay_turn++;
            FigureStartMotion(RIDER, 0x2B);
            o->timer++;
            if (o->timer == 4) {
                ObjectSetUpdate(o, EndThirdRelayWaitEnd);
                o->timer = 0;
            }
        }
    }
    FigureShow(RIDER);
}

/*
 * @routine 80038D38 EndThirdRelayFast
 * WHAT IT DOES: Takes its turns in the relay at double speed.
 * HOW: At its turn, 2, the animation is played at double speed; its end
 *   passes the turn on. After 5 turns the next routine.
 * Entry: the rider. Exit: ending_relay_turn moved on.
 */
void EndThirdRelayFast(EndRider *o) {
    if (ending_relay_turn == 2) {
        FigurePlayOnce(RIDER);
        if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
            ending_relay_turn++;
            FigureStartMotion(RIDER, 0x2B);
            o->timer++;
            if (o->timer == 5) {
                ObjectSetUpdate(o, EndThirdRelayLast);
                o->timer = 0;
            }
        }
    }
    FigureShow(RIDER);
}

/*
 * @routine 80038DD4 EndThirdRelaySlow
 * WHAT IT DOES: Takes its first turns in the relay.
 * HOW: At its turn, 2, the animation is played; its end passes the turn on.
 *   After 3 turns the next routine.
 * Entry: the rider. Exit: ending_relay_turn moved on.
 */
void EndThirdRelaySlow(EndRider *o) {
    if (ending_relay_turn == 2) {
        if (o->turn_y == THREE_QUARTER_TURN + 1) {
            o->turn_y = THREE_QUARTER_TURN;
            FigureTurn(RIDER, o->turn_x, o->turn_y, o->turn_z);
        }
        if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
            ending_relay_turn++;
            FigureStartMotion(RIDER, 0x2B);
            o->timer++;
            if (o->timer == 3) {
                ObjectSetUpdate(o, EndThirdRelayFast);
                o->timer = 0;
            }
        }
    }
    FigureShow(RIDER);
}

/*
 * @routine 80038E90 EndThirdRelayOpen
 * WHAT IT DOES: Takes its opening turn in the relay.
 * HOW: At its turn, 2, plays the animation once. The turn it leaves behind
 *   is one unit off, which tells the next routine to set it.
 * Entry: the rider. Exit: ending_relay_turn moved on.
 */
void EndThirdRelayOpen(EndRider *o) {
    if (ending_relay_turn == 2) {
        if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
            ending_relay_turn++;
            ObjectSetUpdate(o, EndThirdRelaySlow);
            FigureStartMotion(RIDER, 0x2B);
            o->turn_y = THREE_QUARTER_TURN + 1;
            o->timer = 0;
        }
    }
    FigureShow(RIDER);
}

/*
 * @routine 80038F18 EndThirdMoveToRelay
 * WHAT IT DOES: Moves right to its place in the relay.
 * HOW: x rises by a fixed step until the scene reaches step 0x18.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdMoveToRelay(EndRider *o) {
    FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    o->x += TickStep(0x30000);
    if (ending_step == 0x18 && TICK_LAST) {
        ObjectSetUpdate(o, EndThirdRelayOpen);
        FigureStartMotion(RIDER, 0x31);
        o->turn_y = QUARTER_TURN;
        FigureTurn(RIDER, o->turn_x, o->turn_y, o->turn_z);
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
}

/*
 * @routine 80038FB4 EndThirdWaitMoveToRelay
 * WHAT IT DOES: Rests, lets the scene go on, and waits to move to the
 *   relay.
 * HOW: After 45 frames the step is set to 0x16; at step 0x17 the next
 *   routine.
 * Entry: the rider. Exit: the scene step 0x16.
 */
void EndThirdWaitMoveToRelay(EndRider *o) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    if (o->timer < 0x2D) {
        o->timer += TICK_LAST;
        if (o->timer == 45) {
            ending_step = 0x16;
        }
    } else if (ending_step == 0x17 && TICK_LAST) {
        ObjectSetUpdate(o, EndThirdMoveToRelay);
        FigureStartMotion(RIDER, 0x30);
        o->turn_y = QUARTER_TURN;
        FigureTurn(RIDER, o->turn_x, o->turn_y, o->turn_z);
    }
}

/*
 * @routine 8003905C EndThirdComeBackLeft
 * WHAT IT DOES: Comes back to the left after the first hop.
 * HOW: The looping animation runs, x moves by a fixed step and stops at its
 *   mark, where the next routine takes over.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdComeBackLeft(EndRider *o) {
    FigurePlayLoop(RIDER);
    o->x = EndStep(o->x, -0x30000, UNITS(78));
    if (o->x <= UNITS(78) && TICK_LAST) {
        o->x = UNITS(78);
        ObjectSetUpdate(o, EndThirdWaitMoveToRelay);
        FigureStartMotion(RIDER, 0x26);
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShow(RIDER);
}

/*
 * @routine 800390E8 EndThirdFirstHopThird
 * WHAT IT DOES: Plays the third animation after the first hop.
 * HOW: Steps the animation; when it has ended it gives way to the next.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdFirstHopThird(EndRider *o) {
    if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
        ObjectSetUpdate(o, EndThirdComeBackLeft);
        FigureStartMotion(RIDER, 0);
    }
    FigureShow(RIDER);
}

/*
 * @routine 80039138 EndThirdFirstHopSecond
 * WHAT IT DOES: Holds the second animation after the first hop.
 * HOW: Steps the animation; when it has ended and held for 15 frames it
 *   gives way to the next.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdFirstHopSecond(EndRider *o) {
    if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
        o->timer++;
        if (o->timer == 15) {
            o->timer = 0;
            ObjectSetUpdate(o, EndThirdFirstHopThird);
            FigureStartMotion(RIDER, 0x23);
        }
    }
    FigureShow(RIDER);
}

/*
 * @routine 800391B0 EndThirdFirstHopDown
 * WHAT IT DOES: Holds the first animation after the first hop.
 * HOW: Steps the animation; when it has ended and held for 15 frames it
 *   gives way to the next.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdFirstHopDown(EndRider *o) {
    if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
        o->timer++;
        if (o->timer == 15) {
            o->timer = 0;
            ObjectSetUpdate(o, EndThirdFirstHopSecond);
            FigureStartMotion(RIDER, 0x22);
        }
    }
    FigureShow(RIDER);
}

/*
 * @routine 80039228 EndThirdFirstHop
 * WHAT IT DOES: Flies right in an arc, the first time.
 * HOW: x moves on by a fixed step, y rises for four frames and falls after
 *   them, until the animation has ended.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdFirstHop(EndRider *o) {
    s32 dir;
    s32 done;

    done = FigurePlayOnce(RIDER);
    if (o->timer < 5) {
        dir = 1;
    } else {
        dir = -1;
    }
    o->x += TickStep(0x50000);
    o->y += TickStep(dir * 0x60000);
    o->timer += TICK_LAST;
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureShow(RIDER);
    if (done == 1 && TICK_LAST) {
        o->timer = 0;
        ObjectSetUpdate(o, EndThirdFirstHopDown);
        FigureStartMotion(RIDER, 0x21);
    }
}

/*
 * @routine 800392DC EndThirdWaitFirstHop
 * WHAT IT DOES: Loops its animation until the boards fly and it hops.
 * HOW: Runs its animation and is drawn until the scene reaches step 0x15.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdWaitFirstHop(EndRider *o) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    if (ending_step == 0x15 && TICK_LAST) {
        ObjectSetUpdate(o, EndThirdFirstHop);
        o->turn_y = THREE_QUARTER_TURN;
        FigureTurn(RIDER, o->turn_x, o->turn_y, o->turn_z);
        FigureStartMotion(RIDER, 0x20);
    }
}

/*
 * @routine 80039354 EndThirdFirstEntry
 * WHAT IT DOES: Comes in from the right, its board gliding beside it.
 * HOW: x falls to its mark.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdFirstEntry(EndRider *o) {
    o->x = EndStep(o->x, -0x48000, UNITS(80));
    if (o->x <= UNITS(80) && TICK_LAST) {
        o->x = UNITS(80);
        ObjectSetUpdate(o, EndThirdWaitFirstHop);
    }
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
}

/*
 * @routine 800393D4 EndThirdWaitFirstEntry
 * WHAT IT DOES: Waits out of sight to come in, and makes its board.
 * HOW: At step 0x13 the board is put a little ahead of the rider: by the step
 *   it takes itself in this same tick.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdWaitFirstEntry(EndRider *o) {
    if (ending_step == 0x13 && TICK_LAST) {
        ObjectSetUpdate(o, EndThirdFirstEntry);
        EndBoardMake(o->x + TickStep(0x48000), UNITS(72), UNITS(-13), 2, 2, 1);
    }
}

/*
 * @routine 80039440 EndThirdInit
 * WHAT IT DOES: Starts the third rider of the ending.
 * HOW: Stands it far to the right, loads character 2 into its slot and
 *   gives it its walk.
 * Entry: the rider. Exit: nothing.
 */
void EndThirdInit(EndRider *o) {
    o->x = 0x3248000;
    o->y = 0;
    o->z = 0;
    o->turn_x = 0;
    o->turn_y = QUARTER_TURN;
    o->turn_z = 0;
    FigureInit(RIDER, 2);
    FigureStartMotion(RIDER, 0x25);
    FigurePlace(RIDER, o->x, o->y, o->z);
    FigureTurn(RIDER, o->turn_x, o->turn_y, o->turn_z);
    ObjectSetUpdate(o, EndThirdWaitFirstEntry);
}
