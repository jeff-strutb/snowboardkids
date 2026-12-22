/* The ending: the first rider's part. Each routine is one beat of it, runs every
 * tick and hands over to the next; the last beat stands first in the file.
 * The riders wait for each other by the cue number in ending_step. */
#include "menu.h"
#include "ending.h"

#define RIDER 0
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
extern u8 ending_relay_turn;           /* whose turn it is in the round */
extern u8 backdrop_speed;           /* how fast the background goes by */
extern u8 end_trail_off[5];         /* for each rider, whether its trail is to go */

/*
 * @routine 80032A80 FirstRiderEmpty
 * WHAT IT DOES: Nothing. Nothing is known to reach it.
 * HOW: Returns.
 * Entry: nothing. Exit: nothing.
 */
void FirstRiderEmpty(void) {
}

/*
 * @routine 80032A88 FirstRiderFinalPose
 * WHAT IT DOES: The first rider's last beat: holds its pose and ends the scene.
 * HOW: Plays the clip to its end. After 150 frames it gives the last cue; the count
 *   then stays.
 * Entry: self, the rider. Exit: cue 66 in ending_step.
 */
void FirstRiderFinalPose(EndRider *arg) {
    EndRider *self = arg;

    FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (self->timer < 150 && TICK_LAST) {
        self->timer++;
        if (self->timer == 150) {
            ending_step = 66;
        }
    }
}

/*
 * @routine 80032AF0 FirstRiderHoldBeforePose
 * WHAT IT DOES: Holds a clip, then starts the last pose.
 * HOW: 65 frames after the clip has ended it turns to face down x and starts clip
 *   86.
 * Entry: self, the rider. Exit: cue 65 in ending_step.
 */
void FirstRiderHoldBeforePose(EndRider *self) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (done == 1 && TICK_LAST) {
        self->timer++;
        if (self->timer == 65) {
            self->timer = 0;
            ObjectSetUpdate(self, FirstRiderFinalPose);
            FigureStartMotion(RIDER, 86);
            ending_step = 65;
            self->yaw = FACE_DOWN_X;
            FigureTurn(RIDER, self->pitch, self->yaw, self->roll);
        }
    }
}

/*
 * @routine 80032B94 FirstRiderWaitFifth
 * WHAT IT DOES: Waits for the fifth rider.
 * HOW: Plays the clip to its end and holds it; cue 64 starts clip 85.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderWaitFifth(EndRider *self) {
    FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (ending_step == 64 && TICK_LAST) {
        self->timer = 0;
        ObjectSetUpdate(self, FirstRiderHoldBeforePose);
        FigureStartMotion(RIDER, 85);
    }
}

/*
 * @routine 80032BF0 FirstRiderReactAfterSlide
 * WHAT IT DOES: Holds a clip, then starts the next with a picture beside it.
 * HOW: 30 frames after the clip has ended it starts clip 84 and shows
 *   EndOpenMarkMake's picture.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderReactAfterSlide(EndRider *self) {
    if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
        self->timer++;
        if (self->timer == 30) {
            self->timer = 0;
            ObjectSetUpdate(self, FirstRiderWaitFifth);
            FigureStartMotion(RIDER, 84);
            EndOpenMarkMake(10, -100);
        }
    }
    FigureShow(RIDER);
}

/*
 * @routine 80032C74 FirstRiderPauseAfterSlide
 * WHAT IT DOES: Holds a clip for a moment.
 * HOW: 20 frames after the clip has ended it starts clip 83.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderPauseAfterSlide(EndRider *self) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (done == 1 && TICK_LAST) {
        self->timer++;
        if (self->timer == 20) {
            self->timer = 0;
            ObjectSetUpdate(self, FirstRiderReactAfterSlide);
            FigureStartMotion(RIDER, 83);
        }
    }
}

/*
 * @routine 80032CF4 FirstRiderSlideToStop
 * WHAT IT DOES: Slides on until its clip has ended, then waits.
 * HOW: Moves 1.5 a frame up x while the clip runs; cue 63 starts clip 34.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderSlideToStop(EndRider *self) {
    FigurePlayOnce(RIDER);
    if (FigurePlaying(RIDER)) {
        self->x += TickStep(0x18000);
        FigurePlace(RIDER, self->x, self->y, self->z);
    }
    if (ending_step == 63 && TICK_LAST) {
        self->timer = 0;
        ObjectSetUpdate(self, FirstRiderPauseAfterSlide);
        FigureStartMotion(RIDER, 34);
    }
    FigureShow(RIDER);
}

/*
 * @routine 80032D7C FirstRiderSpringBack
 * WHAT IT DOES: Is thrown back up x in an arc.
 * HOW: Moves 8 a frame up x, 8 a frame up for 5 frames and down after that. The
 *   second frame gives cue 60, the clip's end starts clip 33.
 * Entry: self, the rider. Exit: cue 60 in ending_step.
 */
void FirstRiderSpringBack(EndRider *self) {
    s32 direction;
    s32 done;

    done = FigurePlayOnce(RIDER);
    if (self->timer < 5) {
        direction = 1;
    } else {
        direction = -1;
    }
    self->x += TickStep(0x80000);
    self->y += TickStep(direction * 0x80000);
    self->timer += TICK_LAST;
    if (self->timer == 2 && TICK_LAST) {
        ending_step = 60;
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
    if (done == 1 && TICK_LAST) {
        self->timer = 0;
        ObjectSetUpdate(self, FirstRiderSlideToStop);
        FigureStartMotion(RIDER, 33);
    }
}

/*
 * @routine 80032E48 FirstRiderRush
 * WHAT IT DOES: Rushes down x until cue 59.
 * HOW: Moves 9 a frame. The cue starts clip 32, turns it down x and takes its trail
 *   away.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderRush(EndRider *self) {
    FigurePlayLoop(RIDER);
    self->x -= TickStep(0x90000);
    if (ending_step == 59 && TICK_LAST) {
        ObjectSetUpdate(self, FirstRiderSpringBack);
        FigureStartMotion(RIDER, 32);
        self->yaw = FACE_DOWN_X;
        FigureTurn(RIDER, self->pitch, self->yaw, self->roll);
        end_trail_off[RIDER] = TRUE;
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
}

/*
 * @routine 80032EF0 FirstRiderRideInPlace
 * WHAT IT DOES: Rides in place until cue 58.
 * HOW: The clip loops; nothing moves but the background.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderRideInPlace(EndRider *self) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    if (ending_step == 58 && TICK_LAST) {
        ObjectSetUpdate(self, FirstRiderRush);
    }
}

/*
 * @routine 80032F3C FirstRiderSlowBackground
 * WHAT IT DOES: Rides in place while the background slows down.
 * HOW: Takes 1 off the background's speed every 15 frames. Once it is 2, 16 more
 *   frames give cue 57.
 * Entry: self, the rider. Exit: cue 57 in ending_step.
 */
void FirstRiderSlowBackground(EndRider *self) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    self->timer += TICK_LAST;
    if (backdrop_speed >= 3 && TICK_LAST) {
        if (self->timer % 15 == 0) {
            backdrop_speed--;
            if (backdrop_speed == 2) {
                self->timer = 0;
            }
        }
    } else if (self->timer == 16 && TICK_LAST) {
        self->timer = 0;
        ObjectSetUpdate(self, FirstRiderRideInPlace);
        ending_step = 57;
    }
}

/*
 * @routine 80032FF0 FirstRiderPullAhead
 * WHAT IT DOES: Rides up x to 80.
 * HOW: Moves 2.25 a frame and stops there.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderPullAhead(EndRider *self) {
    FigurePlayLoop(RIDER);
    self->x = EndStep(self->x, 0x24000, UNITS(80));
    if (self->x >= UNITS(80) && TICK_LAST) {
        self->x = UNITS(80);
        ObjectSetUpdate(self, FirstRiderSlowBackground);
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
}

/*
 * @routine 8003306C FirstRiderRideBeside
 * WHAT IT DOES: Rides in place until cue 55, and a moment longer.
 * HOW: 30 frames after cue 55 it gives cue 56.
 * Entry: self, the rider. Exit: cue 56 in ending_step.
 */
void FirstRiderRideBeside(EndRider *self) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    if (ending_step == 55 && TICK_LAST) {
        self->timer++;
        if (self->timer == 30) {
            self->timer = 0;
            ObjectSetUpdate(self, FirstRiderPullAhead);
            ending_step = 56;
        }
    }
}

/*
 * @routine 800330EC FirstRiderSpeedInFromRight
 * WHAT IT DOES: Rides in from far up x to -32.
 * HOW: Moves 4.5 a frame down x. Past 208 it answers cue 52 with 53.
 * Entry: self, the rider. Exit: cue 53 in ending_step.
 */
void FirstRiderSpeedInFromRight(EndRider *self) {
    FigurePlayLoop(RIDER);
    self->x = EndStep(self->x, -0x48000, UNITS(-32));
    if (self->x <= UNITS(-32) && TICK_LAST) {
        self->x = UNITS(-32);
        ObjectSetUpdate(self, FirstRiderRideBeside);
    } else if (self->x <= UNITS(208) && ending_step == 52 && TICK_LAST) {
        ending_step = 53;
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
}

/*
 * @routine 800331A8 FirstRiderReenterAtSpeed
 * WHAT IT DOES: Waits off the stage for cue 52.
 * HOW: Then stands at x 400 and gets its trail.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderReenterAtSpeed(EndRider *self) {
    if (ending_step == 52 && TICK_LAST) {
        ObjectSetUpdate(self, FirstRiderSpeedInFromRight);
        self->x = UNITS(400);
        self->z = 0;
        end_trail_off[RIDER] = FALSE;
        EndTrailMake(28, -48, RIDER, 1);
    }
}

/*
 * @routine 8003320C FirstRiderChaseOff
 * WHAT IT DOES: Rides off the stage down x.
 * HOW: Moves 4.5 a frame to -400, where its trail goes.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderChaseOff(EndRider *self) {
    FigurePlayLoop(RIDER);
    self->x = EndStep(self->x, -0x48000, UNITS(-400));
    if (self->x <= UNITS(-400) && TICK_LAST) {
        self->x = UNITS(-400);
        ObjectSetUpdate(self, FirstRiderReenterAtSpeed);
        end_trail_off[RIDER] = TRUE;
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
}

/*
 * @routine 8003329C FirstRiderLeapUp
 * WHAT IT DOES: Leaps down x and lands riding.
 * HOW: Moves 16 a frame, 20 up for two frames and 20 down after that. The second
 *   frame gives cue 48. When the clip ends it is put on the ground with clip 27 and
 *   a trail.
 * Entry: self, the rider. Exit: cue 48 in ending_step.
 */
void FirstRiderLeapUp(EndRider *self) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    self->x -= TickStep(0x100000);
    if (self->timer < 2) {
        self->y += TickStep(0x140000);
    } else {
        self->y -= TickStep(0x140000);
    }
    self->timer += TICK_LAST;
    if (self->timer == 2 && TICK_LAST) {
        ending_step = 48;
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
    if (done == 1 && TICK_LAST) {
        self->timer = 0;
        ObjectSetUpdate(self, FirstRiderChaseOff);
        self->y = 0;
        FigurePlace(RIDER, self->x, self->y, self->z);
        FigureStartMotion(RIDER, 27);
        end_trail_off[RIDER] = FALSE;
        EndTrailMake(28, -48, RIDER, 1);
    }
}

/*
 * @routine 800333A8 FirstRiderStandUntilStepBack
 * WHAT IT DOES: Stands until cue 47.
 * HOW: Then starts clip 78 with a picture over its head.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderStandUntilStepBack(EndRider *self) {
    FigureShow(RIDER);
    if (ending_step == 47 && TICK_LAST) {
        ObjectSetUpdate(self, FirstRiderLeapUp);
        FigureStartMotion(RIDER, 78);
        EndBurstMake(8, -64, RIDER, 0);
    }
}

/*
 * @routine 8003340C FirstRiderCreepUp
 * WHAT IT DOES: Creeps up x until cue 45.
 * HOW: Moves an eighth a frame.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderCreepUp(EndRider *self) {
    FigurePlayLoop(RIDER);
    self->x += TickStep(0x2000);
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
    if (ending_step == 45 && TICK_LAST) {
        ObjectSetUpdate(self, FirstRiderStandUntilStepBack);
    }
}

/*
 * @routine 80033478 FirstRiderSlideBack
 * WHAT IT DOES: Goes on down x while its clip plays, then turns to creeping.
 * HOW: Moves 10 a frame. The clip's end starts clip 68, puts it one unit back and
 *   gives cue 43.
 * Entry: self, the rider. Exit: cue 43 in ending_step.
 */
void FirstRiderSlideBack(EndRider *self) {
    FigurePlayOnce(RIDER);
    if (FigurePlaying(RIDER)) {
        self->x -= TickStep(0xA0000);
    } else if (TICK_LAST) {
        ObjectSetUpdate(self, FirstRiderCreepUp);
        FigureStartMotion(RIDER, 68);
        self->z = UNITS(-1);
        ending_step = 43;
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
}

/*
 * @routine 80033504 FirstRiderDriftBack
 * WHAT IT DOES: Drifts down x to -48.
 * HOW: Moves 3.5 a frame; there it is put at -96 with clip 67 and loses its trail.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderDriftBack(EndRider *self) {
    FigurePlayLoop(RIDER);
    self->x -= TickStep(0x38000);
    if (self->x <= UNITS(-48) && TICK_LAST) {
        self->x = UNITS(-96);
        ObjectSetUpdate(self, FirstRiderSlideBack);
        FigureStartMotion(RIDER, 67);
        self->timer = 0;
        end_trail_off[RIDER] = TRUE;
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
}

/*
 * @routine 800335A4 FirstRiderRideUntilBurst
 * WHAT IT DOES: Rides in place until cue 42.
 * HOW: The clip loops.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderRideUntilBurst(EndRider *self) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    if (ending_step == 42 && TICK_LAST) {
        ObjectSetUpdate(self, FirstRiderDriftBack);
    }
}

/*
 * @routine 800335F0 FirstRiderSurgeAhead
 * WHAT IT DOES: Rides up x to 128.
 * HOW: Moves 2.8 a frame. There its trail goes and EndSlowMarkMake's picture shows.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderSurgeAhead(EndRider *self) {
    FigurePlayLoop(RIDER);
    self->x = EndStep(self->x, 0x2D000, UNITS(128));
    if (self->x >= UNITS(128) && TICK_LAST) {
        self->x = UNITS(128);
        ObjectSetUpdate(self, FirstRiderRideUntilBurst);
        end_trail_off[RIDER] = TRUE;
        EndSlowMarkMake(-16, -74, RIDER);
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
}

/*
 * @routine 80033688 FirstRiderRideUntilSurge
 * WHAT IT DOES: Rides in place until cue 40.
 * HOW: The clip loops.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderRideUntilSurge(EndRider *self) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    if (ending_step == 40 && TICK_LAST) {
        ObjectSetUpdate(self, FirstRiderSurgeAhead);
    }
}

/*
 * @routine 800336D4 FirstRiderFallBackAgain
 * WHAT IT DOES: Falls back down x to -144.
 * HOW: Moves 2.375 a frame.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderFallBackAgain(EndRider *self) {
    FigurePlayLoop(RIDER);
    self->x = EndStep(self->x, -0x26000, UNITS(-144));
    if (self->x <= UNITS(-144) && TICK_LAST) {
        self->x = UNITS(-144);
        ObjectSetUpdate(self, FirstRiderRideUntilSurge);
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
}

/*
 * @routine 80033758 FirstRiderGainAgain
 * WHAT IT DOES: Gains up x to -50.
 * HOW: Moves 1.8 a frame.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderGainAgain(EndRider *self) {
    FigurePlayLoop(RIDER);
    self->x = EndStep(self->x, 0x1D000, UNITS(-50));
    if (self->x >= UNITS(-50) && TICK_LAST) {
        self->x = UNITS(-50);
        ObjectSetUpdate(self, FirstRiderFallBackAgain);
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
}

/*
 * @routine 800337D4 FirstRiderGiveCueAndGain
 * WHAT IT DOES: Was meant to wait for cue 39 and gives it instead.
 * HOW: The test is written with one equals sign, so it sets the cue and is always
 *   true. A bug of the original.
 * Entry: self, the rider. Exit: cue 39 in ending_step.
 */
void FirstRiderGiveCueAndGain(EndRider *self) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    if (TICK_LAST && (ending_step = 39)) {
        ObjectSetUpdate(self, FirstRiderGainAgain);
    }
}

/*
 * @routine 80033828 FirstRiderFallBack
 * WHAT IT DOES: Falls back down x to -144.
 * HOW: Moves 2.5 a frame and gives cue 38 there.
 * Entry: self, the rider. Exit: cue 38 in ending_step.
 */
void FirstRiderFallBack(EndRider *self) {
    FigurePlayLoop(RIDER);
    self->x = EndStep(self->x, -0x28000, UNITS(-144));
    if (self->x <= UNITS(-144) && TICK_LAST) {
        self->x = UNITS(-144);
        ObjectSetUpdate(self, FirstRiderGiveCueAndGain);
        ending_step = 38;
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
}

/*
 * @routine 800338B8 FirstRiderEmptyBetween
 * WHAT IT DOES: Nothing. Nothing is known to reach it.
 * HOW: Returns.
 * Entry: nothing. Exit: nothing.
 */
void FirstRiderEmptyBetween(void) {
}

/*
 * @routine 800338C0 FirstRiderGain
 * WHAT IT DOES: Gains up x to -56 and drifts down z on the way.
 * HOW: Moves 2.5 a frame up x and 2 a frame down z. Gives cue 36 there.
 * Entry: self, the rider. Exit: cue 36 in ending_step.
 */
void FirstRiderGain(EndRider *self) {
    FigurePlayLoop(RIDER);
    self->x = EndStep(self->x, 0x28000, UNITS(-56));
    self->z -= TickStep(0x20000);
    if (self->x >= UNITS(-56) && TICK_LAST) {
        self->x = UNITS(-56);
        ObjectSetUpdate(self, FirstRiderFallBack);
        ending_step = 36;
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
}

/*
 * @routine 80033958 FirstRiderRideAtEdge
 * WHAT IT DOES: Rides in place for 50 frames.
 * HOW: The clip loops.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderRideAtEdge(EndRider *self) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    self->timer += TICK_LAST;
    if (self->timer == 50 && TICK_LAST) {
        self->timer = 0;
        ObjectSetUpdate(self, FirstRiderGain);
    }
}

/*
 * @routine 800339B8 FirstRiderCatchUp
 * WHAT IT DOES: Rides in from down x to -144.
 * HOW: Moves 2.5 a frame and gives cue 35 there.
 * Entry: self, the rider. Exit: cue 35 in ending_step.
 */
void FirstRiderCatchUp(EndRider *self) {
    FigurePlayLoop(RIDER);
    self->x = EndStep(self->x, 0x28000, UNITS(-144));
    if (self->x >= UNITS(-144) && TICK_LAST) {
        self->x = UNITS(-144);
        self->timer = 0;
        ObjectSetUpdate(self, FirstRiderRideAtEdge);
        ending_step = 35;
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
}

/*
 * @routine 80033A44 FirstRiderReenterForRace
 * WHAT IT DOES: Waits off the stage for cue 34.
 * HOW: Then it gets its trail.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderReenterForRace(EndRider *self) {
    if (ending_step == 34 && TICK_LAST) {
        ObjectSetUpdate(self, FirstRiderCatchUp);
        end_trail_off[RIDER] = FALSE;
        EndTrailMake(28, -48, RIDER, 1);
    }
}

/*
 * @routine 80033A94 FirstRiderRaceOff
 * WHAT IT DOES: Races off the stage down x.
 * HOW: Moves 6 a frame to -400, where its trail goes.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderRaceOff(EndRider *self) {
    FigurePlayLoop(RIDER);
    self->x = EndStep(self->x, -0x60000, UNITS(-400));
    if (self->x <= UNITS(-400) && TICK_LAST) {
        self->x = UNITS(-400);
        ObjectSetUpdate(self, FirstRiderReenterForRace);
        end_trail_off[RIDER] = TRUE;
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
}

/*
 * @routine 80033B20 FirstRiderTurnToRace
 * WHAT IT DOES: Turns and sets off.
 * HOW: 20 frames after the clip has ended it turns down x with clip 27 and a trail,
 *   and gives cue 31.
 * Entry: self, the rider. Exit: cue 31 in ending_step.
 */
void FirstRiderTurnToRace(EndRider *self) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (done == 1 && TICK_LAST) {
        self->timer++;
        if (self->timer == 20) {
            self->timer = 0;
            ObjectSetUpdate(self, FirstRiderRaceOff);
            FigureStartMotion(RIDER, 27);
            self->yaw = FACE_DOWN_X;
            FigureTurn(RIDER, self->pitch, self->yaw, self->roll);
            ending_step = 31;
            end_trail_off[RIDER] = FALSE;
            EndTrailMake(28, -48, RIDER, 1);
        }
    }
}

/*
 * @routine 80033BE0 FirstRiderStandUntilCalled
 * WHAT IT DOES: Stands until cue 30.
 * HOW: Then starts clip 45 with a picture over its head.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderStandUntilCalled(EndRider *self) {
    FigureShow(RIDER);
    if (ending_step == 30 && TICK_LAST) {
        ObjectSetUpdate(self, FirstRiderTurnToRace);
        FigureStartMotion(RIDER, 45);
        EndBurstMake(8, -64, RIDER, 0);
    }
}

/*
 * @routine 80033C44 FirstRiderShuffle
 * WHAT IT DOES: Shuffles down x three times with a rest between.
 * HOW: Moves 1 a frame while clip 47 plays, rests 20 frames, and starts it again;
 *   after the third rest it stands. The clip is started once more even then.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderShuffle(EndRider *self) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (done == 1 && TICK_LAST) {
        self->timer++;
        if (self->timer % 20 == 0) {
            FigureStartMotion(RIDER, 47);
            if (self->timer / 20 == 3) {
                self->timer = 0;
                ObjectSetUpdate(self, FirstRiderStandUntilCalled);
            }
        }
    } else if (FigurePlaying(RIDER)) {
        self->x -= TickStep(0x10000);
        FigurePlace(RIDER, self->x, self->y, self->z);
    }
}

/*
 * @routine 80033D0C FirstRiderBeforeShuffle
 * WHAT IT DOES: Plays a clip to its end.
 * HOW: The end starts clip 47.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderBeforeShuffle(EndRider *self) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (done == 1 && TICK_LAST) {
        ObjectSetUpdate(self, FirstRiderShuffle);
        FigureStartMotion(RIDER, 47);
    }
}

/*
 * @routine 80033D64 FirstRiderHoldBeforeShuffle
 * WHAT IT DOES: Holds a clip for a moment.
 * HOW: 30 frames after the clip has ended it starts clip 46.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderHoldBeforeShuffle(EndRider *self) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (done == 1 && TICK_LAST) {
        self->timer++;
        if (self->timer == 30) {
            self->timer = 0;
            ObjectSetUpdate(self, FirstRiderBeforeShuffle);
            FigureStartMotion(RIDER, 46);
        }
    }
}

/*
 * @routine 80033DE4 FirstRiderIdleAfterRound
 * WHAT IT DOES: Waits for cue 27.
 * HOW: Then starts clip 45 with a picture over its head.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderIdleAfterRound(EndRider *self) {
    FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (ending_step == 27 && TICK_LAST) {
        self->timer = 0;
        ObjectSetUpdate(self, FirstRiderHoldBeforeShuffle);
        FigureStartMotion(RIDER, 45);
        EndBurstMake(8, -64, RIDER, 0);
    }
}

/*
 * @routine 80033E54 FirstRiderStandAfterRound
 * WHAT IT DOES: Stands still until cue 26.
 * HOW: Then starts clip 44.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderStandAfterRound(EndRider *self) {
    FigureShow(RIDER);
    if (ending_step == 26 && TICK_LAST) {
        ObjectSetUpdate(self, FirstRiderIdleAfterRound);
        FigureStartMotion(RIDER, 44);
    }
}

/*
 * @routine 80033EA4 FirstRiderRoundLast
 * WHAT IT DOES: Takes its turn in the riders' round, five times more, faster
 *   still.
 * HOW: ending_relay_turn goes from rider to rider; 4 comes back to it and starts clip
 *   43. The clip moves twice a frame, and only the second step's result counts. Its
 *   clip's end passes the turn on.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderRoundLast(EndRider *self) {
    if (ending_relay_turn == 4 && TICK_LAST) {
        ending_relay_turn = 0;
        FigureStartMotion(RIDER, 43);
    }
    if (ending_relay_turn == 0) {
        FigurePlayOnce(RIDER);
        if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
            ending_relay_turn++;
            self->timer++;
            if (self->timer == 5) {
                ObjectSetUpdate(self, FirstRiderStandAfterRound);
                self->timer = 0;
            }
        }
    }
    FigureShow(RIDER);
}

/*
 * @routine 80033F5C FirstRiderRoundFast
 * WHAT IT DOES: Takes its turn in the riders' round, five times, at double speed.
 * HOW: As FirstRiderRoundLast, which follows it.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderRoundFast(EndRider *self) {
    if (ending_relay_turn == 4 && TICK_LAST) {
        ending_relay_turn = 0;
        FigureStartMotion(RIDER, 43);
    }
    if (ending_relay_turn == 0) {
        FigurePlayOnce(RIDER);
        if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
            ending_relay_turn++;
            self->timer++;
            if (self->timer == 5) {
                ObjectSetUpdate(self, FirstRiderRoundLast);
                self->timer = 0;
            }
        }
    }
    FigureShow(RIDER);
}

/*
 * @routine 80034014 FirstRiderRoundSlow
 * WHAT IT DOES: Takes its turn in the riders' round, three times.
 * HOW: ending_relay_turn goes from rider to rider; 4 comes back to it and starts clip
 *   43. Its clip's end passes the turn on.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderRoundSlow(EndRider *self) {
    if (ending_relay_turn == 4 && TICK_LAST) {
        ending_relay_turn = 0;
        FigureStartMotion(RIDER, 43);
    }
    if (ending_relay_turn == 0) {
        if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
            ending_relay_turn++;
            self->timer++;
            if (self->timer == 3) {
                ObjectSetUpdate(self, FirstRiderRoundFast);
                self->timer = 0;
            }
        }
    }
    FigureShow(RIDER);
}

/*
 * @routine 800340D8 FirstRiderOpenRound
 * WHAT IT DOES: Opens the riders' round.
 * HOW: The end of its clip passes the turn to the next rider.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderOpenRound(EndRider *self) {
    s32 done;

    done = FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (done == 1 && TICK_LAST) {
        ending_relay_turn++;
        ObjectSetUpdate(self, FirstRiderRoundSlow);
    }
}

/*
 * @routine 80034138 FirstRiderBeforeRound
 * WHAT IT DOES: Stands still until cue 25.
 * HOW: Then starts clip 42.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderBeforeRound(EndRider *self) {
    FigureShow(RIDER);
    if (ending_step == 25 && TICK_LAST) {
        ObjectSetUpdate(self, FirstRiderOpenRound);
        FigureStartMotion(RIDER, 42);
    }
}

/*
 * @routine 80034188 FirstRiderStepAside
 * WHAT IT DOES: Moves aside until cue 24.
 * HOW: Moves 3 a frame down x.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderStepAside(EndRider *self) {
    FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    self->x -= TickStep(0x30000);
    if (ending_step == 24 && TICK_LAST) {
        ObjectSetUpdate(self, FirstRiderBeforeRound);
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
}

/*
 * @routine 800341FC FirstRiderGatherWait
 * WHAT IT DOES: Waits where it is until cue 23.
 * HOW: The clip loops; the cue starts clip 41.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderGatherWait(EndRider *self) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    if (ending_step == 23 && TICK_LAST) {
        ObjectSetUpdate(self, FirstRiderStepAside);
        FigureStartMotion(RIDER, 41);
    }
}

/*
 * @routine 80034254 FirstRiderWalkBack
 * WHAT IT DOES: Goes up x to 13.
 * HOW: Moves 3 a frame and starts clip 36 there.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderWalkBack(EndRider *self) {
    FigurePlayLoop(RIDER);
    self->x = EndStep(self->x, 0x30000, UNITS(13));
    if (self->x >= UNITS(13) && TICK_LAST) {
        self->x = UNITS(13);
        ObjectSetUpdate(self, FirstRiderGatherWait);
        FigureStartMotion(RIDER, 36);
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
}

/*
 * @routine 800342D8 FirstRiderRecover
 * WHAT IT DOES: Plays a clip to its end.
 * HOW: The end starts clip 0.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderRecover(EndRider *self) {
    if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
        ObjectSetUpdate(self, FirstRiderWalkBack);
        FigureStartMotion(RIDER, 0);
    }
    FigureShow(RIDER);
}

/*
 * @routine 80034328 FirstRiderRestLonger
 * WHAT IT DOES: Holds a clip for a moment.
 * HOW: 15 frames after the clip has ended it starts clip 35.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderRestLonger(EndRider *self) {
    if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
        self->timer++;
        if (self->timer == 15) {
            self->timer = 0;
            ObjectSetUpdate(self, FirstRiderRecover);
            FigureStartMotion(RIDER, 35);
        }
    }
    FigureShow(RIDER);
}

/*
 * @routine 800343A0 FirstRiderRestAfterThrow
 * WHAT IT DOES: Holds a clip for a moment.
 * HOW: 15 frames after the clip has ended it starts clip 34.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderRestAfterThrow(EndRider *self) {
    if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
        self->timer++;
        if (self->timer == 15) {
            self->timer = 0;
            ObjectSetUpdate(self, FirstRiderRestLonger);
            FigureStartMotion(RIDER, 34);
        }
    }
    FigureShow(RIDER);
}

/*
 * @routine 80034418 FirstRiderBounceOff
 * WHAT IT DOES: Is thrown down x in an arc.
 * HOW: Moves 8 a frame down x, 6 a frame up for 5 frames and down after that. The
 *   clip's end starts clip 33.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderBounceOff(EndRider *self) {
    s32 direction;
    s32 done;

    done = FigurePlayOnce(RIDER);
    if (self->timer < 5) {
        direction = 1;
    } else {
        direction = -1;
    }
    self->x -= TickStep(0x80000);
    self->y += TickStep(direction * 0x60000);
    self->timer += TICK_LAST;
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
    if (done == 1 && TICK_LAST) {
        self->timer = 0;
        ObjectSetUpdate(self, FirstRiderRestAfterThrow);
        FigureStartMotion(RIDER, 33);
    }
}

/*
 * @routine 800344CC FirstRiderCrash
 * WHAT IT DOES: Rides up x to 40, from where it is thrown back.
 * HOW: Moves 4 a frame. At 40 it starts clip 32, gives cue 21, takes its trail away
 *   and shows EndFlashMake's picture.
 * Entry: self, the rider. Exit: cue 21 in ending_step.
 */
void FirstRiderCrash(EndRider *self) {
    FigurePlayLoop(RIDER);
    self->x = EndStep(self->x, 0x40000, UNITS(40));
    if (self->x >= UNITS(40) && TICK_LAST) {
        self->x = UNITS(40);
        FigureStartMotion(RIDER, 32);
        ObjectSetUpdate(self, FirstRiderBounceOff);
        ending_step = 21;
        end_trail_off[RIDER] = TRUE;
        EndFlashMake(11, -76);
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
}

/*
 * @routine 80034574 FirstRiderTrailOthers
 * WHAT IT DOES: Rides in place behind the others until cue 20.
 * HOW: The 16th frame gives cue 19.
 * Entry: self, the rider. Exit: cue 19 in ending_step.
 */
void FirstRiderTrailOthers(EndRider *self) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    if (self->timer < 16) {
        self->timer += TICK_LAST;
        if (self->timer == 16) {
            ending_step = 19;
        }
    } else if (ending_step == 20 && TICK_LAST) {
        self->timer = 0;
        ObjectSetUpdate(self, FirstRiderCrash);
    }
}

/*
 * @routine 80034600 FirstRiderDropBack
 * WHAT IT DOES: Drops back down x to -160 while the background slows down.
 * HOW: Moves 2 a frame and takes 1 off the background's speed every 13 frames;
 *   there the speed is 2.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderDropBack(EndRider *self) {
    self->x = EndStep(self->x, -0x20000, UNITS(-160));
    self->timer += TICK_LAST;
    if (self->timer % 13 == 0 && TICK_LAST) {
        backdrop_speed--;
    }
    if (self->x <= UNITS(-160) && TICK_LAST) {
        backdrop_speed = 2;
        self->timer = 0;
        self->x = UNITS(-160);
        ObjectSetUpdate(self, FirstRiderTrailOthers);
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
}

/*
 * @routine 800346D4 FirstRiderEaseBackground
 * WHAT IT DOES: Rides in place while the background slows from 20 to 10.
 * HOW: Takes 2 off its speed each frame, then goes on.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderEaseBackground(EndRider *self) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    if (!TICK_LAST) {
        return;
    }
    if (backdrop_speed != 10) {
        backdrop_speed -= 2;
    } else {
        self->timer++;
        if (self->timer == 1) {
            self->timer = 0;
            ObjectSetUpdate(self, FirstRiderDropBack);
        }
    }
}

/*
 * @routine 80034754 FirstRiderRideInFront
 * WHAT IT DOES: Rides in place until 30 frames after cue 18.
 * HOW: The clip loops.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderRideInFront(EndRider *self) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    if (ending_step == 18 && TICK_LAST) {
        self->timer++;
        if (self->timer == 30) {
            self->timer = 0;
            ObjectSetUpdate(self, FirstRiderEaseBackground);
        }
    }
}

/*
 * @routine 800347C8 FirstRiderSpeedIn
 * WHAT IT DOES: Rides in from far down x to 48.
 * HOW: Moves 6 a frame; the 24th frame gives cue 17.
 * Entry: self, the rider. Exit: cue 17 in ending_step.
 */
void FirstRiderSpeedIn(EndRider *self) {
    FigurePlayLoop(RIDER);
    self->x = EndStep(self->x, 0x60000, UNITS(48));
    self->timer += TICK_LAST;
    if (self->x >= UNITS(48) && TICK_LAST) {
        self->timer = 0;
        self->x = UNITS(48);
        ObjectSetUpdate(self, FirstRiderRideInFront);
    }
    if (self->timer == 24 && TICK_LAST) {
        ending_step = 17;
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
}

/*
 * @routine 80034864 FirstRiderReenter
 * WHAT IT DOES: Waits off the stage for cue 16.
 * HOW: Then stands at x -400 facing up x, riding, with a trail.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderReenter(EndRider *self) {
    if (ending_step == 16 && TICK_LAST) {
        self->x = UNITS(-400);
        self->yaw = FACE_UP_X;
        FigurePlace(RIDER, self->x, self->y, self->z);
        FigureTurn(RIDER, self->pitch, self->yaw, self->roll);
        ObjectSetUpdate(self, FirstRiderSpeedIn);
        FigureStartMotion(RIDER, 27);
        end_trail_off[RIDER] = FALSE;
        EndTrailMake(-50, -48, RIDER, 0);
    }
}

/*
 * @routine 80034900 FirstRiderSpeedOff
 * WHAT IT DOES: Rides off the stage up x.
 * HOW: Moves 6 a frame to 400, where its trail goes. The first frame gives cue 14.
 * Entry: self, the rider. Exit: cue 14 in ending_step.
 */
void FirstRiderSpeedOff(EndRider *self) {
    FigurePlayLoop(RIDER);
    self->x = EndStep(self->x, 0x60000, UNITS(400));
    self->timer += TICK_LAST;
    if (self->x >= UNITS(400) && TICK_LAST) {
        self->timer = 0;
        self->x = UNITS(400);
        ObjectSetUpdate(self, FirstRiderReenter);
        end_trail_off[RIDER] = TRUE;
    }
    if (self->timer == 1 && TICK_LAST) {
        ending_step = 14;
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
}

/*
 * @routine 800349A8 FirstRiderSetOff
 * WHAT IT DOES: Holds a clip, then rides.
 * HOW: Two frames after the clip has ended a picture shows over its head; 25 frames
 *   after, it rides with clip 27 and a trail.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderSetOff(EndRider *self) {
    if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
        self->timer++;
        if (self->timer == 25) {
            self->timer = 0;
            ObjectSetUpdate(self, FirstRiderSpeedOff);
            FigureStartMotion(RIDER, 27);
            end_trail_off[RIDER] = FALSE;
            EndTrailMake(-50, -48, RIDER, 0);
        } else if (self->timer == 2) {
            EndBurstMake(5, -64, RIDER, 0);
        }
    }
    FigureShow(RIDER);
}

/*
 * @routine 80034A60 FirstRiderPrepareToRide
 * WHAT IT DOES: Plays a clip to its end.
 * HOW: The end starts clip 26.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderPrepareToRide(EndRider *self) {
    if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
        ObjectSetUpdate(self, FirstRiderSetOff);
        FigureStartMotion(RIDER, 26);
    }
    FigureShow(RIDER);
}

/*
 * @routine 80034AB0 FirstRiderWaitBeforeRiding
 * WHAT IT DOES: Plays a clip and holds it for a while.
 * HOW: The 35th frame of the clip makes EndFloatMarkInit's object. 50 frames after the
 *   end it starts clip 25.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderWaitBeforeRiding(EndRider *self) {
    if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
        self->timer++;
        if (self->timer == 50) {
            self->timer = 0;
            ObjectSetUpdate(self, FirstRiderPrepareToRide);
            FigureStartMotion(RIDER, 25);
        }
    } else if (TICK_LAST) {
        self->timer++;
        if (self->timer == 35) {
            self->timer = 0;
            ObjectMake(EndFloatMarkInit, 0, 100);
        }
    }
    FigureShow(RIDER);
}

/*
 * @routine 80034B60 FirstRiderPauseAfterItem
 * WHAT IT DOES: Stands still for 25 frames.
 * HOW: Then starts clip 24.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderPauseAfterItem(EndRider *self) {
    FigureShow(RIDER);
    self->timer += TICK_LAST;
    if (self->timer == 25 && TICK_LAST) {
        self->timer = 0;
        ObjectSetUpdate(self, FirstRiderWaitBeforeRiding);
        FigureStartMotion(RIDER, 24);
    }
}

/*
 * @routine 80034BC4 FirstRiderRepeatWithItem
 * WHAT IT DOES: Plays the same clip with what it holds, ten times in all.
 * HOW: Each end starts clip 23 again.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderRepeatWithItem(EndRider *self) {
    if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
        self->timer++;
        if (self->timer < 10) {
            FigureStartMotion(RIDER, 23);
        } else {
            self->timer = 0;
            ObjectSetUpdate(self, FirstRiderPauseAfterItem);
        }
    }
    FigureShow(RIDER);
    HeldItemShow(&ending_held_item);
}

/*
 * @routine 80034C50 FirstRiderStartWithItem
 * WHAT IT DOES: Plays a clip to its end with what it holds.
 * HOW: The end starts clip 23.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderStartWithItem(EndRider *self) {
    if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
        ObjectSetUpdate(self, FirstRiderRepeatWithItem);
        FigureStartMotion(RIDER, 23);
    }
    FigureShow(RIDER);
    HeldItemShow(&ending_held_item);
}

/*
 * @routine 80034CAC FirstRiderHoldItem
 * WHAT IT DOES: Holds what it was given and stands still until cue 13.
 * HOW: Then starts clip 22.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderHoldItem(EndRider *self) {
    if (ending_step == 13 && TICK_LAST) {
        ObjectSetUpdate(self, FirstRiderStartWithItem);
        FigureStartMotion(RIDER, 22);
        self->clip = 22;
    }
    FigureShow(RIDER);
    HeldItemShow(&ending_held_item);
}

/*
 * @routine 80034D10 FirstRiderTakeItem
 * WHAT IT DOES: Takes what the fifth rider held.
 * HOW: The third frame shows EndFlashMake's picture; the clip's end gives cue 11.
 * Entry: self, the rider. Exit: cue 11 in ending_step.
 */
void FirstRiderTakeItem(EndRider *self) {
    if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
        ending_step = 11;
        ObjectSetUpdate(self, FirstRiderHoldItem);
    } else if (TICK_LAST) {
        self->timer++;
        if (self->timer == 3) {
            EndFlashMake(6, -66);
        }
    }
    FigureShow(RIDER);
    HeldItemShow(&ending_held_item);
}

/*
 * @routine 80034DA0 FirstRiderStandByFifth
 * WHAT IT DOES: Stands by the fifth rider for 100 frames.
 * HOW: Frame 6 gives cue 9. Frame 100 gives cue 10, starts clip 14, passes the held
 *   thing to it and takes its trail away.
 * Entry: self, the rider. Exit: cue 9 or 10 in ending_step.
 */
void FirstRiderStandByFifth(EndRider *self) {
    self->timer += TICK_LAST;
    if (self->timer == 6 && TICK_LAST) {
        ending_step = 9;
    }
    if (self->timer == 100 && TICK_LAST) {
        ending_step = 10;
        ObjectSetUpdate(self, FirstRiderTakeItem);
        FigureStartMotion(RIDER, 14);
        self->timer = 0;
        ending_held_item.rider = RIDER;
        ending_held_item.part = 11;
        ending_held_item.y = UNITS(-24);
        end_trail_off[RIDER] = TRUE;
    } else {
        FigurePlayLoop(RIDER);
    }
    FigureShow(RIDER);
}

/*
 * @routine 80034E60 FirstRiderWalkToFifth
 * WHAT IT DOES: Goes down x to 88, where the fifth rider is.
 * HOW: Moves 6 a frame. There it turns up x with clip 13 and a trail and gives cue
 *   8. He is drawn where he stood before the last step, which the half step before
 *   that leaves alone.
 * Entry: self, the rider. Exit: cue 8 in ending_step.
 */
void FirstRiderWalkToFifth(EndRider *self) {
    self->x = EndStep(self->x, -0x60000, UNITS(88));
    if (self->x <= UNITS(88) && TICK_LAST) {
        self->x = UNITS(88);
        ObjectSetUpdate(self, FirstRiderStandByFifth);
        FigureStartMotion(RIDER, 13);
        self->yaw = FACE_UP_X;
        FigureTurn(RIDER, self->pitch, self->yaw, self->roll);
        ending_step = 8;
        end_trail_off[RIDER] = FALSE;
        EndTrailMake(28, -56, RIDER, 1);
    } else {
        if (TICK_LAST || self->x > UNITS(88) + 0x30000) {
            FigurePlace(RIDER, self->x, self->y, self->z);
        }
        FigurePlayLoop(RIDER);
    }
    FigureShow(RIDER);
}

/*
 * @routine 80034F2C FirstRiderAnswer
 * WHAT IT DOES: Answers the fifth rider.
 * HOW: Once the clip has ended, 10 frames of cue 5 give cue 6; cue 7 starts clip 0.
 * Entry: self, the rider. Exit: cue 6 in ending_step.
 */
void FirstRiderAnswer(EndRider *self) {
    if (FigurePlayOnce(RIDER) == 1 && TICK_LAST) {
        if (ending_step == 5) {
            self->timer++;
            if (self->timer == 10) {
                ending_step = 6;
            }
        }
        if (ending_step == 7) {
            self->timer = 0;
            ObjectSetUpdate(self, FirstRiderWalkToFifth);
            FigureStartMotion(RIDER, 0);
        }
    }
    FigureShow(RIDER);
}

/*
 * @routine 80034FC8 FirstRiderListenAgain
 * WHAT IT DOES: Waits for cue 5.
 * HOW: Then starts clip 2 with EndLongMarkMake's picture.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderListenAgain(EndRider *self) {
    FigurePlayOnce(RIDER);
    if (ending_step == 5 && TICK_LAST) {
        ObjectSetUpdate(self, FirstRiderAnswer);
        FigureStartMotion(RIDER, 2);
        EndLongMarkMake(85, -98, RIDER);
    }
    FigureShow(RIDER);
}

/*
 * @routine 80035030 FirstRiderListen
 * WHAT IT DOES: Waits for cue 3.
 * HOW: Then starts clip 2 with EndLongMarkMake's picture.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderListen(EndRider *self) {
    FigurePlayOnce(RIDER);
    if (ending_step == 3 && TICK_LAST) {
        ObjectSetUpdate(self, FirstRiderListenAgain);
        FigureStartMotion(RIDER, 2);
        EndLongMarkMake(85, -98, RIDER);
        self->timer = 0;
    }
    FigureShow(RIDER);
}

/*
 * @routine 800350A4 FirstRiderWalkOn
 * WHAT IT DOES: Comes on from far up x to 144.
 * HOW: Moves 2.44 a frame. There it starts clip 1 and EndOpenMarkMake's picture
 *   shows.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderWalkOn(EndRider *self) {
    self->x = EndStep(self->x, -0x27028, UNITS(144));
    if (self->x <= UNITS(144) && TICK_LAST) {
        self->x = UNITS(144);
        ObjectSetUpdate(self, FirstRiderListen);
        FigurePlace(RIDER, self->x, self->y, self->z);
        FigureStartMotion(RIDER, 1);
        EndOpenMarkMake(80, -104);
    } else {
        FigurePlace(RIDER, self->x, self->y, self->z);
        FigurePlayLoop(RIDER);
    }
    FigureShow(RIDER);
}

/*
 * @routine 80035150 FirstRiderWaitForStart
 * WHAT IT DOES: Waits off the stage for cue 2.
 * HOW: Looks at ending_step each frame.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderWaitForStart(EndRider *self) {
    if (ending_step == 2 && TICK_LAST) {
        ObjectSetUpdate(self, FirstRiderWalkOn);
    }
}

/*
 * @routine 80035184 FirstRiderInit
 * WHAT IT DOES: Sets the first rider up, off the stage up x.
 * HOW: Loads character 0 as rider 0 with clip 0, facing down x.
 * Entry: self, the rider. Exit: nothing.
 */
void FirstRiderInit(EndRider *self) {
    self->x = UNITS(400);
    self->y = 0;
    self->z = 0;
    self->pitch = 0;
    self->yaw = FACE_DOWN_X;
    self->roll = 0;
    FigureInit(RIDER, 0);
    FigureStartMotion(RIDER, 0);
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureTurn(RIDER, self->pitch, self->yaw, self->roll);
    ObjectSetUpdate(self, FirstRiderWaitForStart);
}
