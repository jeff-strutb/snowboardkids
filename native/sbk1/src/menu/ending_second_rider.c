/* The ending: the second rider's part. Each routine is one beat of it, runs every
 * tick and hands over to the next; the last beat stands first in the file.
 * The riders wait for each other by the cue number in ending_step. */
#include "sbk.h"
#include "ending.h"

#define RIDER 1
#define UNITS(n) ((n) * 0x10000)

/* the two ways to face on the stage: along falling x, and along rising x */
#define FACE_DOWN_X 0xC00
#define FACE_UP_X 0x400

/* One of the riders on the stage. */
typedef struct EndRider {
    OBJECT_HEAD(EndRider);
    s32 x;              /* 16.16 */
    s32 y;
    s32 z;
    s16 pitch;
    s16 yaw;
    s16 roll;
    u16 timer;          /* the console's frames, or times a clip has ended */
    u16 clip;
} EndRider;
OBJECT_FITS(EndRider);

extern u16 ending_step;          /* the cue the scene has got to */
extern u8 end_trail_off[5];         /* for each rider, whether its trail is to go */

/*
 * @routine 80035220 SecondRiderFinalPose
 * WHAT IT DOES: The second rider's last beat: holds its pose.
 * HOW: Plays the clip to its end and stays on it.
 * Entry: self, the rider. Exit: nothing.
 */
void SecondRiderFinalPose(EndRider *self) {
    FigurePlayOnce(RIDER);
    FigureShow(RIDER);
}

/*
 * @routine 8003524C SecondRiderBeforePose
 * WHAT IT DOES: Waits for cue 65, then starts its last pose.
 * HOW: Turns down x with clip 91.
 * Entry: self, the rider. Exit: nothing.
 */
void SecondRiderBeforePose(EndRider *self) {
    FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (ending_step == 65 && TICK_LAST) {
        ObjectSetUpdate(self, SecondRiderFinalPose);
        FigureStartMotion(RIDER, 91);
        self->yaw = FACE_DOWN_X;
        FigureTurn(RIDER, self->pitch, self->yaw, self->roll);
    }
}

/*
 * @routine 800352C4 SecondRiderWaitFifth
 * WHAT IT DOES: Waits for the fifth rider.
 * HOW: Plays the clip to its end and holds it; cue 64 starts clip 90.
 * Entry: self, the rider. Exit: nothing.
 */
void SecondRiderWaitFifth(EndRider *self) {
    FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (ending_step == 64 && TICK_LAST) {
        self->timer = 0;
        ObjectSetUpdate(self, SecondRiderBeforePose);
        FigureStartMotion(RIDER, 90);
    }
}

/*
 * @routine 80035320 SecondRiderReactAfterSlide
 * WHAT IT DOES: Holds a clip, then starts the next with a picture beside it.
 * HOW: 26 frames after the clip has ended it starts clip 89 and shows
 *   EndOpenMarkMake's picture.
 * Entry: self, the rider. Exit: nothing.
 */
void SecondRiderReactAfterSlide(EndRider *self) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (done == 1 && TICK_LAST) {
        self->timer++;
        if (self->timer == 26) {
            self->timer = 0;
            ObjectSetUpdate(self, SecondRiderWaitFifth);
            FigureStartMotion(RIDER, 89);
            EndOpenMarkMake(83, -100);
        }
    }
}

/*
 * @routine 800353AC SecondRiderPauseAfterSlide
 * WHAT IT DOES: Holds a clip for a moment.
 * HOW: 20 frames after the clip has ended it starts clip 88.
 * Entry: self, the rider. Exit: nothing.
 */
void SecondRiderPauseAfterSlide(EndRider *self) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (done == 1 && TICK_LAST) {
        self->timer++;
        if (self->timer == 20) {
            self->timer = 0;
            ObjectSetUpdate(self, SecondRiderReactAfterSlide);
            FigureStartMotion(RIDER, 88);
        }
    }
}

/*
 * @routine 8003542C SecondRiderSlideToStop
 * WHAT IT DOES: Slides on until its clip has ended, then waits.
 * HOW: Moves 1.5 a frame up x while the clip runs; cue 63 starts clip 87.
 * Entry: self, the rider. Exit: nothing.
 */
void SecondRiderSlideToStop(EndRider *self) {
    FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (FigurePlaying(RIDER)) {
        self->x += TickStep(0x18000);
        FigurePlace(RIDER, self->x, self->y, self->z);
    }
    if (ending_step == 63 && TICK_LAST) {
        self->timer = 0;
        ObjectSetUpdate(self, SecondRiderPauseAfterSlide);
        FigureStartMotion(RIDER, 87);
    }
}

/*
 * @routine 800354BC SecondRiderSpringBack
 * WHAT IT DOES: Is thrown back up x in an arc.
 * HOW: Moves 7.4 a frame up x, 8 a frame up for 5 frames and down after that. The
 *   clip's end starts clip 93.
 * Entry: self, the rider. Exit: nothing.
 */
void SecondRiderSpringBack(EndRider *self) {
    s32 direction;
    s32 done;

    done = FigurePlayOnce(RIDER);
    if (self->timer < 5) {
        direction = 1;
    } else {
        direction = -1;
    }
    self->x += TickStep(0x76000);
    self->y += TickStep(direction * 0x80000);
    self->timer += TICK_LAST;
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
    if (done == 1 && TICK_LAST) {
        self->timer = 0;
        ObjectSetUpdate(self, SecondRiderSlideToStop);
        FigureStartMotion(RIDER, 93);
    }
}

/*
 * @routine 8003556C SecondRiderRush
 * WHAT IT DOES: Rushes down x until cue 60.
 * HOW: Moves 10.5 a frame. The cue starts clip 92 and takes its trail away.
 * Entry: self, the rider. Exit: nothing.
 */
void SecondRiderRush(EndRider *self) {
    FigurePlayLoop(RIDER);
    self->x -= TickStep(0xA8000);
    if (ending_step == 60 && TICK_LAST) {
        self->timer = 0;
        ObjectSetUpdate(self, SecondRiderSpringBack);
        FigureStartMotion(RIDER, 92);
        end_trail_off[RIDER] = TRUE;
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
}

/*
 * @routine 80035600 SecondRiderRideInPlace
 * WHAT IT DOES: Rides in place until cue 58.
 * HOW: The clip loops.
 * Entry: self, the rider. Exit: nothing.
 */
void SecondRiderRideInPlace(EndRider *self) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    if (ending_step == 58 && TICK_LAST) {
        ObjectSetUpdate(self, SecondRiderRush);
    }
}

/*
 * @routine 8003564C SecondRiderPullAhead
 * WHAT IT DOES: Rides up x to 288, out ahead.
 * HOW: Moves 2.25 a frame.
 * Entry: self, the rider. Exit: nothing.
 */
void SecondRiderPullAhead(EndRider *self) {
    FigurePlayLoop(RIDER);
    self->x = EndStep(self->x, 0x24000, UNITS(288));
    if (self->x >= UNITS(288) && TICK_LAST) {
        self->x = UNITS(288);
        ObjectSetUpdate(self, SecondRiderRideInPlace);
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
}

/*
 * @routine 800356C8 SecondRiderRideBeside
 * WHAT IT DOES: Rides in place until cue 56.
 * HOW: The clip loops.
 * Entry: self, the rider. Exit: nothing.
 */
void SecondRiderRideBeside(EndRider *self) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    if (ending_step == 56 && TICK_LAST) {
        ObjectSetUpdate(self, SecondRiderPullAhead);
    }
}

/*
 * @routine 80035714 SecondRiderSpeedInFromRight
 * WHAT IT DOES: Rides in from far up x to 256.
 * HOW: Moves 4.5 a frame down x and gives cue 55 there.
 * Entry: self, the rider. Exit: cue 55 in ending_step.
 */
void SecondRiderSpeedInFromRight(EndRider *self) {
    FigurePlayLoop(RIDER);
    self->x = EndStep(self->x, -0x48000, UNITS(256));
    if (self->x <= UNITS(256) && TICK_LAST) {
        self->x = UNITS(256);
        ObjectSetUpdate(self, SecondRiderRideBeside);
        ending_step = 55;
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
}

/*
 * @routine 800357A4 SecondRiderReenterAtSpeed
 * WHAT IT DOES: Waits off the stage for cue 54.
 * HOW: Then stands at x 400.
 * Entry: self, the rider. Exit: nothing.
 */
void SecondRiderReenterAtSpeed(EndRider *self) {
    if (ending_step == 54 && TICK_LAST) {
        ObjectSetUpdate(self, SecondRiderSpeedInFromRight);
        self->x = UNITS(400);
    }
}

/*
 * @routine 800357E8 SecondRiderChaseOff
 * WHAT IT DOES: Rides off the stage down x.
 * HOW: Moves 4.5 a frame to -400 and gives cue 51 there.
 * Entry: self, the rider. Exit: cue 51 in ending_step.
 */
void SecondRiderChaseOff(EndRider *self) {
    FigurePlayLoop(RIDER);
    self->x = EndStep(self->x, -0x48000, UNITS(-400));
    if (self->x <= UNITS(-400) && TICK_LAST) {
        self->x = UNITS(-400);
        ObjectSetUpdate(self, SecondRiderReenterAtSpeed);
        ending_step = 51;
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
}

/*
 * @routine 80035878 SecondRiderTurnToChase
 * WHAT IT DOES: Waits for cue 50, then rides.
 * HOW: While its clip runs it is kept at z 0. The cue turns it down x with clip 82
 *   and a trail. It clears the first rider's flag, not its own: a slip of the
 *   original.
 * Entry: self, the rider. Exit: nothing.
 */
void SecondRiderTurnToChase(EndRider *self) {
    FigurePlayOnce(RIDER);
    if (FigurePlaying(RIDER)) {
        self->z = 0;
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
    if (ending_step == 50 && TICK_LAST) {
        ObjectSetUpdate(self, SecondRiderChaseOff);
        FigureStartMotion(RIDER, 82);
        self->yaw = FACE_DOWN_X;
        FigureTurn(RIDER, self->pitch, self->yaw, self->roll);
        end_trail_off[0] = FALSE;
        EndTrailMake(19, -58, RIDER, 1);
    }
}

/*
 * @routine 8003592C SecondRiderStandUntilLeap
 * WHAT IT DOES: Stands until cue 48.
 * HOW: Then starts clip 81 with a picture over its head.
 * Entry: self, the rider. Exit: nothing.
 */
void SecondRiderStandUntilLeap(EndRider *self) {
    FigureShow(RIDER);
    if (ending_step == 48 && TICK_LAST) {
        ObjectSetUpdate(self, SecondRiderTurnToChase);
        FigureStartMotion(RIDER, 81);
        EndBurstMake(6, -64, RIDER, 0);
    }
}

/*
 * @routine 80035990 SecondRiderStepBack
 * WHAT IT DOES: Moves up x while its clip runs.
 * HOW: Moves 2 a frame. 10 frames after the clip has ended it gives cue 47.
 * Entry: self, the rider. Exit: cue 47 in ending_step.
 */
void SecondRiderStepBack(EndRider *self) {
    if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
        self->timer++;
        if (self->timer == 10) {
            self->timer = 0;
            ObjectSetUpdate(self, SecondRiderStandUntilLeap);
            ending_step = 47;
        }
    } else if (FigurePlaying(RIDER)) {
        self->x += TickStep(0x20000);
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
}

/*
 * @routine 80035A2C SecondRiderStandBeforeStep
 * WHAT IT DOES: Stands until 20 frames after cue 46.
 * HOW: Then starts clip 80.
 * Entry: self, the rider. Exit: nothing.
 */
void SecondRiderStandBeforeStep(EndRider *self) {
    FigureShow(RIDER);
    if (ending_step == 46 && TICK_LAST) {
        self->timer++;
        if (self->timer == 20) {
            self->timer = 0;
            ObjectSetUpdate(self, SecondRiderStepBack);
            FigureStartMotion(RIDER, 80);
        }
    }
}

/*
 * @routine 80035AA4 SecondRiderFinishClipAfterCreep
 * WHAT IT DOES: Plays a clip to its end.
 * HOW: The end goes on to standing.
 * Entry: self, the rider. Exit: nothing.
 */
void SecondRiderFinishClipAfterCreep(EndRider *self) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (done == 1 && TICK_LAST) {
        ObjectSetUpdate(self, SecondRiderStandBeforeStep);
        self->timer = 0;
    }
}

/*
 * @routine 80035AFC SecondRiderCreepUp
 * WHAT IT DOES: Creeps up x until cue 45.
 * HOW: Moves a sixth a frame. The cue starts clip 79 with a picture over its head.
 * Entry: self, the rider. Exit: nothing.
 */
void SecondRiderCreepUp(EndRider *self) {
    FigurePlayOnce(RIDER);
    self->x += TickStep(0x2800);
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
    if (ending_step == 45 && TICK_LAST) {
        ObjectSetUpdate(self, SecondRiderFinishClipAfterCreep);
        FigureStartMotion(RIDER, 79);
        EndBurstMake(8, -64, RIDER, 0);
    }
}

/*
 * @routine 80035B88 SecondRiderRideUntilCreep
 * WHAT IT DOES: Rides in place until cue 43.
 * HOW: Then starts clip 77 and makes EndJumpMarkInit's object.
 * Entry: self, the rider. Exit: nothing.
 */
void SecondRiderRideUntilCreep(EndRider *self) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    if (ending_step == 43 && TICK_LAST) {
        ObjectSetUpdate(self, SecondRiderCreepUp);
        FigureStartMotion(RIDER, 77);
        ObjectMake(EndJumpMarkInit, 0, 100);
    }
}

/*
 * @routine 80035BF4 SecondRiderBurstIn
 * WHAT IT DOES: Bursts in from far down x to -96.
 * HOW: Moves 18 a frame and gives cue 42 there.
 * Entry: self, the rider. Exit: cue 42 in ending_step.
 */
void SecondRiderBurstIn(EndRider *self) {
    FigurePlayLoop(RIDER);
    self->x = EndStep(self->x, 0x120000, UNITS(-96));
    if (self->x >= UNITS(-96) && TICK_LAST) {
        self->x = UNITS(-96);
        ObjectSetUpdate(self, SecondRiderRideUntilCreep);
        ending_step = 42;
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
}

/*
 * @routine 80035C78 SecondRiderReenterBehind
 * WHAT IT DOES: Waits off the stage for cue 41.
 * HOW: Then starts clip 76 at z 10.
 * Entry: self, the rider. Exit: nothing.
 */
void SecondRiderReenterBehind(EndRider *self) {
    if (ending_step == 41 && TICK_LAST) {
        ObjectSetUpdate(self, SecondRiderBurstIn);
        FigureStartMotion(RIDER, 76);
        self->z = UNITS(10);
    }
}

/*
 * @routine 80035CC8 SecondRiderDropOff
 * WHAT IT DOES: Drops back off the stage down x.
 * HOW: Moves 2 a frame to -400 and gives cue 18 there.
 * Entry: self, the rider. Exit: cue 18 in ending_step.
 */
void SecondRiderDropOff(EndRider *self) {
    self->x = EndStep(self->x, -0x20000, UNITS(-400));
    FigurePlace(RIDER, self->x, self->y, self->z);
    if (self->x <= UNITS(-400) && TICK_LAST) {
        ending_step = 18;
        self->x = UNITS(-400);
        ObjectSetUpdate(self, SecondRiderReenterBehind);
    }
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
}

/*
 * @routine 80035D54 SecondRiderRideBehind
 * WHAT IT DOES: Rides in place for 50 frames.
 * HOW: The clip loops.
 * Entry: self, the rider. Exit: nothing.
 */
void SecondRiderRideBehind(EndRider *self) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    self->timer += TICK_LAST;
    if (self->timer == 50 && TICK_LAST) {
        self->timer = 0;
        ObjectSetUpdate(self, SecondRiderDropOff);
    }
}

/*
 * @routine 80035DB4 SecondRiderSpeedIn
 * WHAT IT DOES: Rides in from far down x to -88.
 * HOW: Moves 6 a frame.
 * Entry: self, the rider. Exit: nothing.
 */
void SecondRiderSpeedIn(EndRider *self) {
    FigurePlayLoop(RIDER);
    self->x = EndStep(self->x, 0x60000, UNITS(-88));
    FigurePlace(RIDER, self->x, self->y, self->z);
    if (self->x >= UNITS(-88) && TICK_LAST) {
        self->x = UNITS(-88);
        ObjectSetUpdate(self, SecondRiderRideBehind);
    }
    FigureShow(RIDER);
}

/*
 * @routine 80035E28 SecondRiderReenter
 * WHAT IT DOES: Waits off the stage for cue 17.
 * HOW: Then stands at x -400 facing up x, riding.
 * Entry: self, the rider. Exit: nothing.
 */
void SecondRiderReenter(EndRider *self) {
    if (ending_step == 17 && TICK_LAST) {
        self->x = UNITS(-400);
        self->yaw = FACE_UP_X;
        FigurePlace(RIDER, self->x, self->y, self->z);
        FigureTurn(RIDER, self->pitch, self->yaw, self->roll);
        ObjectSetUpdate(self, SecondRiderSpeedIn);
        FigureStartMotion(RIDER, 31);
    }
}

/*
 * @routine 80035EA8 SecondRiderSpeedOff
 * WHAT IT DOES: Rides off the stage up x.
 * HOW: Moves 6 a frame to 400 and gives cue 15 there.
 * Entry: self, the rider. Exit: cue 15 in ending_step.
 */
void SecondRiderSpeedOff(EndRider *self) {
    FigurePlayLoop(RIDER);
    self->x = EndStep(self->x, 0x60000, UNITS(400));
    FigurePlace(RIDER, self->x, self->y, self->z);
    if (self->x >= UNITS(400) && TICK_LAST) {
        self->x = UNITS(400);
        ObjectSetUpdate(self, SecondRiderReenter);
        ending_step = 15;
    }
    FigureShow(RIDER);
}

/*
 * @routine 80035F28 SecondRiderReadyToRide
 * WHAT IT DOES: Waits for cue 14.
 * HOW: Then rides with clip 31.
 * Entry: self, the rider. Exit: nothing.
 */
void SecondRiderReadyToRide(EndRider *self) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    if (ending_step == 14 && TICK_LAST) {
        ObjectSetUpdate(self, SecondRiderSpeedOff);
        FigureStartMotion(RIDER, 31);
    }
}

/*
 * @routine 80035F80 SecondRiderPrepareToRide
 * WHAT IT DOES: Holds a clip for a moment.
 * HOW: 12 frames after the clip has ended it starts clip 21 and makes
 *   EndSwingMarkInit's object.
 * Entry: self, the rider. Exit: nothing.
 */
void SecondRiderPrepareToRide(EndRider *self) {
    if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
        self->timer++;
        if (self->timer == 12) {
            self->timer = 0;
            ObjectSetUpdate(self, SecondRiderReadyToRide);
            FigureStartMotion(RIDER, 21);
            ObjectMake(EndSwingMarkInit, 0, 100);
        }
    }
    FigureShow(RIDER);
}

/*
 * @routine 8003600C SecondRiderSignalFirst
 * WHAT IT DOES: Plays the same clip three times.
 * HOW: The third end gives cue 13 and starts clip 20 with a picture over its head.
 * Entry: self, the rider. Exit: cue 13 in ending_step.
 */
void SecondRiderSignalFirst(EndRider *self) {
    if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
        self->timer++;
        if (self->timer < 3) {
            FigureStartMotion(RIDER, 19);
        }
        if (self->timer == 3) {
            self->timer = 0;
            ending_step = 13;
            ObjectSetUpdate(self, SecondRiderPrepareToRide);
            FigureStartMotion(RIDER, 20);
            EndBurstMake(8, -64, RIDER, 0);
        }
    }
    FigureShow(RIDER);
}

/*
 * @routine 800360CC SecondRiderBeforeSignal
 * WHAT IT DOES: Plays a clip to its end.
 * HOW: The end starts clip 19.
 * Entry: self, the rider. Exit: nothing.
 */
void SecondRiderBeforeSignal(EndRider *self) {
    if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
        ObjectSetUpdate(self, SecondRiderSignalFirst);
        FigureStartMotion(RIDER, 19);
    }
    FigureShow(RIDER);
}

/*
 * @routine 8003611C SecondRiderWatch
 * WHAT IT DOES: Watches for 70 frames.
 * HOW: Then starts clip 18 with EndLongMarkMake's picture.
 * Entry: self, the rider. Exit: nothing.
 */
void SecondRiderWatch(EndRider *self) {
    FigurePlayOnce(RIDER);
    self->timer += TICK_LAST;
    if (self->timer == 70 && TICK_LAST) {
        self->timer = 0;
        ObjectSetUpdate(self, SecondRiderBeforeSignal);
        FigureStartMotion(RIDER, 18);
        EndLongMarkMake(-11, -88, RIDER);
    }
    FigureShow(RIDER);
}

/*
 * @routine 80036198 SecondRiderSlideForward
 * WHAT IT DOES: Slides down z and waits for cue 12.
 * HOW: Moves 6 a frame down z while the clip runs; the cue starts clip 17.
 * Entry: self, the rider. Exit: nothing.
 */
void SecondRiderSlideForward(EndRider *self) {
    FigurePlayOnce(RIDER);
    if (FigurePlaying(RIDER)) {
        self->z -= TickStep(0x60000);
        FigurePlace(RIDER, self->x, self->y, self->z);
    }
    if (ending_step == 12 && TICK_LAST) {
        ObjectSetUpdate(self, SecondRiderWatch);
        FigureStartMotion(RIDER, 17);
    }
    FigureShow(RIDER);
}

/*
 * @routine 80036218 SecondRiderRunIn
 * WHAT IT DOES: Comes in from far down x until cue 11.
 * HOW: Moves 3.58 a frame. The cue starts clip 16 with a picture over its head.
 * Entry: self, the rider. Exit: nothing.
 */
void SecondRiderRunIn(EndRider *self) {
    self->x += TickStep(0x39435);
    if (ending_step == 11 && TICK_LAST) {
        ObjectSetUpdate(self, SecondRiderSlideForward);
        FigureStartMotion(RIDER, 16);
        EndBurstMake(10, -64, RIDER, 0);
    } else {
        FigurePlace(RIDER, self->x, self->y, self->z);
        FigurePlayLoop(RIDER);
    }
    FigureShow(RIDER);
}

/*
 * @routine 800362B4 SecondRiderWaitForStart
 * WHAT IT DOES: Waits off the stage for cue 9.
 * HOW: Looks at ending_step each frame.
 * Entry: self, the rider. Exit: nothing.
 */
void SecondRiderWaitForStart(EndRider *self) {
    if (ending_step == 9 && TICK_LAST) {
        ObjectSetUpdate(self, SecondRiderRunIn);
    }
}

/*
 * @routine 800362E8 SecondRiderInit
 * WHAT IT DOES: Sets the second rider up, off the stage down x.
 * HOW: Loads character 1 as rider 1 with clip 15, facing up x.
 * Entry: self, the rider. Exit: nothing.
 */
void SecondRiderInit(EndRider *self) {
    self->x = UNITS(-400);
    self->y = 0;
    self->z = 0;
    self->pitch = 0;
    self->yaw = FACE_UP_X;
    self->roll = 0;
    FigureInit(RIDER, 1);
    FigureStartMotion(RIDER, 15);
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureTurn(RIDER, self->pitch, self->yaw, self->roll);
    ObjectSetUpdate(self, SecondRiderWaitForStart);
}
