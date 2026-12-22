/* The ending: the fifth rider's part and the thing passed around in it. Each
 * routine is one beat, runs once a frame and hands over to the next; the last
 * beat stands first in the file. The riders wait for each other by the cue
 * number in ending_step. */
#include "sbk.h"

#define RIDER 4
#define TRUE 1
#define FALSE 0
#define UNITS(n) ((n) * 0x10000)

/* the two ways to face on the stage: along falling x, and along rising x */
#define FACE_DOWN_X 0xC00
#define FACE_UP_X 0x400

/* One of the riders on the stage. */
typedef struct EndRider {
    OBJECT_HEAD(EndRider);
    s32 x;              /* 0x18: 16.16 */
    s32 y;              /* 0x1C */
    s32 z;              /* 0x20 */
    s16 pitch;          /* 0x24 */
    s16 yaw;            /* 0x26 */
    s16 roll;           /* 0x28 */
    u16 timer;          /* 0x2A: frames, or times a clip has ended */
    u16 clip;           /* 0x2C */
} EndRider;

/* What a rider holds: a flat picture that goes with a part of the body. */
typedef struct {
    s32 x;              /* 0x00: its place from that part */
    s32 y;              /* 0x04 */
    s32 z;              /* 0x08 */
    u8 part;            /* 0x0C: the part of the body */
    u8 rider;           /* 0x0D: who has it */
} HeldItem;

/* A rider's model, as far as it is used here. */
typedef struct {
    u8 pad000[0x148];
    Xform parts[1];     /* 0x148: where each part of the body is */
} RiderModel;

/* the picture: 16 by 16, 4 bits a dot */
#define SIDE 16
#define PICTURE 49              /* its number in the loaded file */
#define SHEET_SCREEN 33         /* that file's place in the table of loaded files */

extern Vtx held_item_corners[4];       /* the picture's corners */
extern Gfx cutout_setup_dl[];        /* how such pictures are drawn */
extern Xform xform_identity;        /* no turn, no move */
extern u16 ending_step;          /* the cue the scene has got to */
extern u8 end_trail_off[];         /* for each rider, whether its trail is to go */
extern HeldItem ending_held_item;
extern s16 loaded_blocks[];        /* which loaded file each kind of picture is */
extern Gfx *gfx_next;         /* the display list's end */
extern void *scene_draw_lists;        /* the list of solid things to draw */

void HeldItemShow(HeldItem *item);
void EndPairInit(Object *o);
void EndTrailMake(s16 x, s16 y, u8 rider, u8 flip);
void EndDriftMarkInit(Object *o);
void FigureInit(s32 rider, s32 character);
void FigureStartMotion(s32 rider, s32 clip);
void *FigureFind(s32 rider);
s32 FigurePlayOnce(s32 rider);
void FigurePlayLoop(s32 rider);
void FigurePlace(s32 rider, s32 x, s32 y, s32 z);
void FigureTurn(s32 rider, s16 pitch, s16 yaw, s16 roll);
void FigureShow(s32 rider);
void *MemoryAddress(s32 file);
void SpriteFind(void *file, u16 picture, void **pixels, void **palette);
void DrawQueueAdd();
Mtx *MatrixMake(Xform *from);
Object *ObjectMake(void (*update)(Object *), u16 pool, s32 priority);
void ObjectSetUpdate();
void TurnPoint(Xform *turn, Vec3i *from, Vec3i *to);

/*
 * @routine 80036380 FifthRiderEmpty
 * WHAT IT DOES: Nothing. Nothing is known to reach it.
 * HOW: Returns.
 * Entry: nothing. Exit: nothing.
 */
void FifthRiderEmpty(void) {
}

/*
 * @routine 80036388 FifthRiderFinalPose
 * WHAT IT DOES: The fifth rider's last beat: holds its pose.
 * HOW: Plays the clip to its end and stays on it.
 * Entry: self, the rider. Exit: nothing.
 */
void FifthRiderFinalPose(EndRider *self) {
    FigurePlayOnce(RIDER);
    FigureShow(RIDER);
}

/*
 * @routine 800363B4 FifthRiderHoldForPose
 * WHAT IT DOES: Waits for cue 65, still holding the thing.
 * HOW: Then starts clip 97.
 * Entry: self, the rider. Exit: nothing.
 */
void FifthRiderHoldForPose(EndRider *self) {
    FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    HeldItemShow(&ending_held_item);
    if (ending_step == 65) {
        ObjectSetUpdate(self, FifthRiderFinalPose);
        FigureStartMotion(RIDER, 97);
    }
}

/*
 * @routine 80036418 FifthRiderWaitBeforePose
 * WHAT IT DOES: Waits for the others, then for cue 64.
 * HOW: The 30th frame after the clip has ended gives cue 62; cue 64 starts clip 96.
 * Entry: self, the rider. Exit: cue 62 in ending_step.
 */
void FifthRiderWaitBeforePose(EndRider *self) {
    s32 unused;
    s32 done;

    done = FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (done == 1) {
        if (self->timer < 30) {
            self->timer++;
            if (self->timer == 30) {
                ending_step = 62;
            }
        }
        if (ending_step == 64) {
            self->timer = 0;
            ObjectSetUpdate(self, FifthRiderHoldForPose);
            FigureStartMotion(RIDER, 96);
        }
    }
}

/*
 * @routine 800364B8 FifthRiderStandWithItem
 * WHAT IT DOES: Stands with what it holds until cue 61.
 * HOW: Then starts clip 95.
 * Entry: self, the rider. Exit: nothing.
 */
void FifthRiderStandWithItem(EndRider *self) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    HeldItemShow(&ending_held_item);
    if (ending_step == 61) {
        self->timer = 0;
        ObjectSetUpdate(self, FifthRiderWaitBeforePose);
        FigureStartMotion(RIDER, 95);
    }
}

/*
 * @routine 80036520 FifthRiderRunBackIn
 * WHAT IT DOES: Comes in from far down x to -144.
 * HOW: Moves 4.5 a frame and gives cue 58 there.
 * Entry: self, the rider. Exit: cue 58 in ending_step.
 */
void FifthRiderRunBackIn(EndRider *self) {
    FigurePlayLoop(RIDER);
    self->x += 0x48000;
    if (self->x >= UNITS(-144)) {
        self->x = UNITS(-144);
        ending_step = 58;
        ObjectSetUpdate(self, FifthRiderStandWithItem);
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
    HeldItemShow(&ending_held_item);
}

/*
 * @routine 800365B4 FifthRiderWaitToReturn
 * WHAT IT DOES: Waits off the stage: gives cue 16 after 35 frames, then waits for
 *   cue 57.
 * HOW: Then stands at x -864 with a yaw of 0 and clip 4, with the held thing moved
 *   to its place for running.
 * Entry: self, the rider. Exit: cue 16 in ending_step.
 */
void FifthRiderWaitToReturn(EndRider *self) {
    if (self->timer < 35) {
        self->timer++;
        if (self->timer == 35) {
            ending_step = 16;
        }
    } else if (ending_step == 57) {
        self->x = UNITS(-864);
        ObjectSetUpdate(self, FifthRiderRunBackIn);
        FigureStartMotion(RIDER, 4);
        self->yaw = 0;
        FigureTurn(RIDER, self->pitch, self->yaw, self->roll);
        ending_held_item.part = 9;
        ending_held_item.x = UNITS(-14);
        ending_held_item.y = UNITS(-14);
        ending_held_item.z = UNITS(10);
    }
}

/*
 * @routine 80036674 FifthRiderWalkOff
 * WHAT IT DOES: Goes off the stage down x with what it holds.
 * HOW: Moves 1.5 a frame to -400.
 * Entry: self, the rider. Exit: nothing.
 */
void FifthRiderWalkOff(EndRider *self) {
    self->x -= 0x18000;
    if (self->x <= UNITS(-400)) {
        self->x = UNITS(-400);
        self->y = 0;
        ObjectSetUpdate(self, FifthRiderWaitToReturn);
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    HeldItemShow(&ending_held_item);
}

/*
 * @routine 80036704 FifthRiderTurnToLeave
 * WHAT IT DOES: Plays a clip with what it holds, then turns to leave.
 * HOW: The end starts clip 3, turns it down x and moves the held thing to its place
 *   for walking.
 * Entry: self, the rider. Exit: nothing.
 */
void FifthRiderTurnToLeave(EndRider *self) {
    s32 unused;
    s32 done;

    done = FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    HeldItemShow(&ending_held_item);
    if (done == 1) {
        ObjectSetUpdate(self, FifthRiderWalkOff);
        FigureStartMotion(RIDER, 3);
        self->yaw = FACE_DOWN_X;
        FigureTurn(RIDER, self->pitch, self->yaw, self->roll);
        ending_held_item.part = 9;
        ending_held_item.x = UNITS(-14);
        ending_held_item.y = UNITS(-14);
        ending_held_item.z = 0;
    }
}

/*
 * @routine 800367A8 FifthRiderTakeItemBack
 * WHAT IT DOES: Takes the held thing back and keeps it for 65 frames.
 * HOW: Frame 31 of the clip passes it to this rider, frame 39 makes
 *   EndPairInit's object. 65 frames after the end it starts clip 30.
 * Entry: self, the rider. Exit: nothing.
 */
void FifthRiderTakeItemBack(EndRider *self) {
    s32 unused;
    s32 done;

    done = FigurePlayOnce(RIDER);
    FigureShow(RIDER);
    if (done == 1) {
        self->timer++;
        if (self->timer == 65) {
            self->timer = 0;
            ObjectSetUpdate(self, FifthRiderTurnToLeave);
            FigureStartMotion(RIDER, 30);
        }
    } else {
        self->timer++;
        if (self->timer == 31) {
            ending_held_item.rider = RIDER;
            ending_held_item.part = 11;
            ending_held_item.y = UNITS(-24);
        }
        if (self->timer == 39) {
            ObjectMake(EndPairInit, 0, 100);
            self->timer = 0;
        }
    }
    if (ending_held_item.rider == RIDER) {
        HeldItemShow(&ending_held_item);
    }
}

/*
 * @routine 800368BC FifthRiderBeforeTakeBack
 * WHAT IT DOES: Waits 30 frames, then plays a clip to its end.
 * HOW: The end starts clip 29.
 * Entry: self, the rider. Exit: nothing.
 */
void FifthRiderBeforeTakeBack(EndRider *self) {
    if (self->timer < 30) {
        self->timer++;
    } else if (FigurePlayOnce(RIDER) == 1) {
        self->timer = 0;
        ObjectSetUpdate(self, FifthRiderTakeItemBack);
        FigureStartMotion(RIDER, 29);
    }
    FigureShow(RIDER);
}

/*
 * @routine 80036930 FifthRiderWaitAlone
 * WHAT IT DOES: Loops a clip until cue 15, when the second rider is off the
 *   stage.
 * HOW: The cue starts clip 28 and takes its trail away.
 * Entry: self, the rider. Exit: nothing.
 */
void FifthRiderWaitAlone(EndRider *self) {
    FigurePlayLoop(RIDER);
    FigureShow(RIDER);
    self->timer++;
    if (ending_step == 15) {
        self->timer = 0;
        FigurePlace(RIDER, self->x, self->y, self->z);
        ObjectSetUpdate(self, FifthRiderBeforeTakeBack);
        FigureStartMotion(RIDER, 28);
        end_trail_off[RIDER] = TRUE;
    }
}

/*
 * @routine 800369BC FifthRiderSignalSecond
 * WHAT IT DOES: Plays a clip to its end and gives cue 12.
 * HOW: The end starts clip 12 with a trail on each side.
 * Entry: self, the rider. Exit: cue 12 in ending_step.
 */
void FifthRiderSignalSecond(EndRider *self) {
    if (FigurePlayOnce(RIDER) == 1) {
        self->timer = 0;
        ObjectSetUpdate(self, FifthRiderWaitAlone);
        FigureStartMotion(RIDER, 12);
        ending_step = 12;
        end_trail_off[RIDER] = FALSE;
        EndTrailMake(-36, -50, RIDER, 0);
        EndTrailMake(16, -50, RIDER, 1);
    }
    FigureShow(RIDER);
}

/*
 * @routine 80036A4C FifthRiderPauseAfterStop
 * WHAT IT DOES: Holds a clip for a moment.
 * HOW: 20 frames after the clip has ended it starts clip 11.
 * Entry: self, the rider. Exit: nothing.
 */
void FifthRiderPauseAfterStop(EndRider *self) {
    if (FigurePlayOnce(RIDER) == 1) {
        self->timer++;
        if (self->timer == 20) {
            self->timer = 0;
            ObjectSetUpdate(self, FifthRiderSignalSecond);
            FigureStartMotion(RIDER, 11);
        }
    }
    FigureShow(RIDER);
}

/*
 * @routine 80036AC4 FifthRiderSlideToEdge
 * WHAT IT DOES: Slides down x to -160.
 * HOW: Moves 4.5 a frame and starts clip 10 there.
 * Entry: self, the rider. Exit: nothing.
 */
void FifthRiderSlideToEdge(EndRider *self) {
    FigurePlayLoop(RIDER);
    self->x -= 0x48000;
    if (self->x <= UNITS(-160)) {
        self->x = UNITS(-160);
        ObjectSetUpdate(self, FifthRiderPauseAfterStop);
        FigureStartMotion(RIDER, 10);
    }
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureShow(RIDER);
}

/*
 * @routine 80036B54 FifthRiderThrownBack
 * WHAT IT DOES: Is thrown back down x while its clip runs.
 * HOW: Moves 10 a frame down x and 7.75 up. It was meant to fall after 5 frames,
 *   but the timer is never counted here, so it only rises until the clip's end puts
 *   it at 6.75. A bug of the original.
 * Entry: self, the rider. Exit: nothing.
 */
void FifthRiderThrownBack(EndRider *self) {
    s32 direction;

    if (FigurePlayOnce(RIDER) == 0) {
        if (self->timer < 5) {
            direction = 1;
        } else {
            direction = -1;
        }
        self->y += direction * 0x3E000;
        self->x -= 0xA0000;
        FigurePlace(RIDER, self->x, self->y, self->z);
    } else {
        self->y = 0x6C000;
        FigurePlace(RIDER, self->x, self->y, self->z);
        ObjectSetUpdate(self, FifthRiderSlideToEdge);
        FigureStartMotion(RIDER, 9);
    }
    FigureShow(RIDER);
}

/*
 * @routine 80036C14 FifthRiderBesideFirst
 * WHAT IT DOES: Loops a clip with the held thing until cue 10, then waits for cue
 *   11 with the clip stopped.
 * HOW: Cue 11 starts clip 8 and takes its trail away.
 * Entry: self, the rider. Exit: nothing.
 */
void FifthRiderBesideFirst(EndRider *self) {
    if (ending_step < 10) {
        FigurePlayLoop(RIDER);
    } else if (ending_step == 11) {
        ObjectSetUpdate(self, FifthRiderThrownBack);
        FigureStartMotion(RIDER, 8);
        end_trail_off[RIDER] = TRUE;
    }
    FigureShow(RIDER);
    HeldItemShow(&ending_held_item);
}

/*
 * @routine 80036C8C FifthRiderWaitForFirst
 * WHAT IT DOES: Holds still with the held thing until cue 8.
 * HOW: Then starts clip 7 with a trail and lowers the held thing.
 * Entry: self, the rider. Exit: nothing.
 */
void FifthRiderWaitForFirst(EndRider *self) {
    if (ending_step == 8) {
        ObjectSetUpdate(self, FifthRiderBesideFirst);
        FigureStartMotion(RIDER, 7);
        ending_held_item.y = UNITS(-24);
        end_trail_off[RIDER] = FALSE;
        EndTrailMake(-36, -50, RIDER, 0);
    }
    FigureShow(RIDER);
    HeldItemShow(&ending_held_item);
}

/*
 * @routine 80036D08 FifthRiderSignalFirst
 * WHAT IT DOES: Plays the same clip six times with the held thing.
 * HOW: The sixth end gives cue 7 and takes its trail away.
 * Entry: self, the rider. Exit: cue 7 in ending_step.
 */
void FifthRiderSignalFirst(EndRider *self) {
    if (FigurePlayOnce(RIDER) == 1) {
        self->timer++;
        if (self->timer < 6) {
            FigureStartMotion(RIDER, 6);
        }
    }
    if (self->timer == 6) {
        ObjectSetUpdate(self, FifthRiderWaitForFirst);
        self->timer = 0;
        end_trail_off[RIDER] = TRUE;
        ending_step = 7;
    }
    FigureShow(RIDER);
    HeldItemShow(&ending_held_item);
}

/*
 * @routine 80036DAC FifthRiderWaitAnswer
 * WHAT IT DOES: Shows the held thing and waits for an answer.
 * HOW: The clip's end answers cue 4 with 5; cue 6 starts clip 6 with a trail.
 * Entry: self, the rider. Exit: cue 5 in ending_step.
 */
void FifthRiderWaitAnswer(EndRider *self) {
    if (FigurePlayOnce(RIDER) == 1) {
        if (ending_step == 4) {
            ending_step = 5;
        }
    }
    if (ending_step == 6) {
        ObjectSetUpdate(self, FifthRiderSignalFirst);
        FigureStartMotion(RIDER, 6);
        end_trail_off[RIDER] = FALSE;
        EndTrailMake(-28, -58, RIDER, 0);
    }
    FigureShow(RIDER);
    HeldItemShow(&ending_held_item);
}

/*
 * @routine 80036E58 FifthRiderWaitAfterWalkOn
 * WHAT IT DOES: Waits with the held thing until cue 4.
 * HOW: Then starts clip 5.
 * Entry: self, the rider. Exit: nothing.
 */
void FifthRiderWaitAfterWalkOn(EndRider *self) {
    FigurePlayLoop(RIDER);
    if (ending_step == 4) {
        ObjectSetUpdate(self, FifthRiderWaitAnswer);
        FigureStartMotion(RIDER, 5);
    }
    FigureShow(RIDER);
    HeldItemShow(&ending_held_item);
}

/*
 * @routine 80036EBC FifthRiderWalkOn
 * WHAT IT DOES: Comes on from far down x to 16 with the held thing.
 * HOW: Moves 2.25 a frame, gives cue 2 there and starts clip 4.
 * Entry: self, the rider. Exit: cue 2 in ending_step.
 */
void FifthRiderWalkOn(EndRider *self) {
    self->x += 0x24000;
    if (self->x >= UNITS(16)) {
        self->x = UNITS(16);
        ending_step = 2;
        ObjectSetUpdate(self, FifthRiderWaitAfterWalkOn);
        FigurePlace(RIDER, self->x, self->y, self->z);
        FigureStartMotion(RIDER, 4);
    } else {
        FigurePlace(RIDER, self->x, self->y, self->z);
        FigurePlayLoop(RIDER);
    }
    FigureShow(RIDER);
    HeldItemShow(&ending_held_item);
}

/*
 * @routine 80036F6C FifthRiderWaitForStart
 * WHAT IT DOES: Waits off the stage for cue 1.
 * HOW: Then comes on, and EndDriftMarkInit's object is made.
 * Entry: self, the rider. Exit: nothing.
 */
void FifthRiderWaitForStart(EndRider *self) {
    if (ending_step == 1) {
        ObjectSetUpdate(self, FifthRiderWalkOn);
        ObjectMake(EndDriftMarkInit, 0, 100);
    }
}

/*
 * @routine 80036FB4 FifthRiderInit
 * WHAT IT DOES: Sets the fifth rider up, off the stage down x, holding the thing.
 * HOW: Loads character 4 as rider 4 with clip 3, facing up x.
 * Entry: self, the rider. Exit: nothing.
 */
void FifthRiderInit(EndRider *self) {
    self->x = UNITS(-400);
    self->y = 0;
    self->z = 0;
    self->pitch = 0;
    self->yaw = FACE_UP_X;
    self->roll = 0;
    self->timer = 0;
    FigureInit(RIDER, 4);
    FigureStartMotion(RIDER, 3);
    FigurePlace(RIDER, self->x, self->y, self->z);
    FigureTurn(RIDER, self->pitch, self->yaw, self->roll);
    ending_held_item.rider = RIDER;
    ending_held_item.part = 9;
    ending_held_item.x = UNITS(-14);
    ending_held_item.y = UNITS(-14);
    ending_held_item.z = 0;
    ObjectSetUpdate(self, FifthRiderWaitForStart);
}

/*
 * @routine 80037070 HeldItemDraw
 * WHAT IT DOES: Draws the thing a rider holds, a flat picture of 16 by 16.
 * HOW: Turns the thing's place by the part of the body that holds it and adds
 *   that part's own x and y; its z is the part's alone. The picture itself is
 *   not turned. Then loads the palette and the dots and draws two triangles.
 * Entry: item, the thing. Exit: nothing.
 */
void HeldItemDraw(HeldItem *item) {
    void *file;
    Xform place;
    Mtx *matrix;
    Vec3i from;
    Vec3i turned;
    void *pixels;
    void *palette;
    RiderModel *model;

    model = FigureFind(item->rider);
    from.x = item->x;
    from.y = item->y;
    from.z = item->z;
    TurnPoint(&model->parts[item->part], &from, &turned);
    place = xform_identity;
    place.x = model->parts[item->part].x + turned.x;
    place.y = model->parts[item->part].y + turned.y;
    place.z = model->parts[item->part].z;
    gSPDisplayList(gfx_next++, cutout_setup_dl);
    file = MemoryAddress(loaded_blocks[SHEET_SCREEN]);
    SpriteFind(file, PICTURE, &pixels, &palette);
    gDPSetTextureImage(gfx_next++, G_IM_FMT_RGBA, G_IM_SIZ_16b, 1, palette);
    gDPTileSync(gfx_next++);
    gDPSetTile(gfx_next++, 0, 0, 0, 0x100, G_TX_LOADTILE, 0, 0, 0, 0, 0, 0, 0);
    gDPLoadSync(gfx_next++);
    gDPLoadTLUTCmd(gfx_next++, G_TX_LOADTILE, 15);
    gDPPipeSync(gfx_next++);
    matrix = MatrixMake(&place);
    gSPMatrix(gfx_next++, matrix, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
    gDPSetTextureImage(gfx_next++, G_IM_FMT_CI, G_IM_SIZ_16b, 1, pixels);
    gDPSetTile(gfx_next++, G_IM_FMT_CI, G_IM_SIZ_16b, 0, 0, G_TX_LOADTILE, 0, G_TX_CLAMP, 0, 0, G_TX_CLAMP, 0, 0);
    gDPLoadSync(gfx_next++);
    gDPLoadBlock(gfx_next++, G_TX_LOADTILE, 0, 0, SIDE * SIDE / 4 - 1, 0x800);
    gDPPipeSync(gfx_next++);
    gDPSetTile(gfx_next++, G_IM_FMT_CI, G_IM_SIZ_4b, 1, 0, G_TX_RENDERTILE, 0, G_TX_CLAMP, 0, 0, G_TX_CLAMP, 0, 0);
    gDPSetTileSize(gfx_next++, G_TX_RENDERTILE, 0, 0, (SIDE - 1) << 2, (SIDE - 1) << 2);
    gSPVertex(gfx_next++, held_item_corners, 4, 0);
    gSP2Triangles(gfx_next++, 3, 2, 1, 3, 1, 0);
}

/*
 * @routine 800373AC HeldItemShow
 * WHAT IT DOES: Has the held thing drawn this frame.
 * HOW: Puts it on the solid things' drawing list.
 * Entry: item, the thing. Exit: nothing.
 */
void HeldItemShow(HeldItem *item) {
    DrawQueueAdd(&scene_draw_lists, HeldItemDraw, item);
}
