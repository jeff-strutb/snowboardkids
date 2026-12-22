/* The start signal: a sign with three lamps that comes down in front of each
 * rider, counts, and goes up again. */
#include "sbk2.h"

/* a flat picture turned to the view, as the drawing routines take it */
typedef struct Sprite {
    /* 0x00 */ Vtx *corners;
    /* 0x04 */ Vec3i at;
    /* 0x10 */ void *image;
    /* 0x14 */ void *palette;
    /* 0x18 */ u8 size[8];
} Sprite; /* 0x20 */

typedef struct Race {
    /* 0x00 */ u8 pad00[0x44];
    /* 0x44 */ Vtx *corners;       /* the corners of all flat pictures, four each */
    /* 0x48 */ u8 pad48[0x2E];
    /* 0x76 */ u8 paused;
    /* 0x77 */ u8 pad77[0x2];
    /* 0x79 */ u8 signals;        /* start signals that still count */
} Race;

/* one step of the count */
typedef struct SignalStep {
    s8 wait;    /* frames, or -1 for the last step */
    u8 picture; /* of the lamps */
} SignalStep;

typedef struct StartSignal {
    /* 0x00 */ void *pictures;
    /* 0x04 */ Sprite piece[5];  /* two for the sign, three lamps */
    /* 0xA4 */ Player *rider;
    /* 0xA8 */ s16 wait;
    /* 0xAA */ s16 step;
    /* 0xAC */ s16 swing;        /* an angle: 0 far above, 0x800 in place */
} StartSignal;

extern SignalStep start_signal_steps[];

void *TaskStart();
void TaskSetStep();
void TaskRunStep();
void TaskSetEnd();
void TaskEnd(void);
void *CourseThingsLoadLargeFile(void);
void SoundOnceFullEcho();
s32 Sine(s32 angle);
void WorldPictureSetFrame();
void WorldPictureShow();
void WidePictureShow();
void StartSignalBuild(StartSignal *o);
void StartSignalLower(StartSignal *o);
void StartSignalCount(StartSignal *o);
void StartSignalRaise(StartSignal *o);
void StartSignalFree(StartSignal *o);

/*
 * @routine 80048310 StartSignalLoad
 * WHAT IT DOES: Loads the start signal's pictures.
 * HOW: They come from the common picture file.
 * Entry: the task. Exit: nothing.
 */
void StartSignalLoad(StartSignal *o) {
    o->pictures = CourseThingsLoadLargeFile();
    TaskSetEnd(StartSignalFree);
    TaskRunStep(StartSignalBuild);
}

/*
 * @routine 80048350 StartSignalBuild
 * WHAT IT DOES: Puts the start signal together.
 * HOW: Pictures 2 and 3 are the sign, 6 is a dark lamp; each piece has corners of its own.
 * Entry: the task. Exit: nothing.
 */
void StartSignalBuild(StartSignal *o) {
    Race *race;
    s32 i;

    race = SceneMemory();
    WorldPictureSetFrame(&o->piece[0], o->pictures, 2);
    WorldPictureSetFrame(&o->piece[1], o->pictures, 3);
    for (i = 2; i < 5; i++) {
        WorldPictureSetFrame(&o->piece[i], o->pictures, 6);
    }
    o->step = 0;
    for (i = 0; i < 5; i++) {
        o->piece[i].corners = &race->corners[i * 4 + 24];
    }
    o->swing = 0;
    TaskRunStep(StartSignalLower);
}

/*
 * @routine 8004841C StartSignalLower
 * WHAT IT DOES: The start signal comes down in front of its rider.
 * HOW: Its height over him follows a sine; it is drawn in his view only.
 * Entry: the task. Exit: nothing.
 */
void StartSignalLower(StartSignal *o) {
    Race *race;
    s32 height;
    s32 i;
    s32 k;

    race = SceneMemory();
    if (race->paused == 0) {
        o->swing += 0x40;
        if (o->swing == 0x800) {
            o->wait = 0;
            TaskSetStep(StartSignalCount);
        }
    }
    height = (0x2000 - Sine(o->swing)) * 0x400 + 0x200000;
    for (k = 0; k < 5; k++) {
        o->piece[k].at.x = o->rider->place_x;
        o->piece[k].at.y = o->rider->place_y + height;
        o->piece[k].at.z = o->rider->place_z;
    }
    for (i = 0; i < 2; i++) {
        WorldPictureShow(o->rider->rider_number, &o->piece[i]);
    }
    for (i = 2; i < 5; i++) {
        WidePictureShow(o->rider->rider_number, &o->piece[i]);
    }
}

/*
 * @routine 80048540 StartSignalCount
 * WHAT IT DOES: The start signal counts.
 * HOW: Goes through the table of waits and lamp pictures. The first rider's signal makes the sounds: one at each lit
 *   lamp, another at the start. The last step counts the signal off the race's number. It does not stop in a pause.
 * Entry: the task. Exit: the race's count of signals.
 */
void StartSignalCount(StartSignal *o) {
    Race *race;
    s32 i;

    if (o->wait == 0) {
        o->step++;
        o->wait = start_signal_steps[o->step].wait;
        for (i = 2; i < 5; i++) {
            WorldPictureSetFrame(&o->piece[i], o->pictures, start_signal_steps[o->step].picture);
        }
        if (o->wait == -1) {
            race = SceneMemory();
            race->signals--;
            TaskSetStep(StartSignalRaise);
        }
        if (o->rider->rider_number == 0) {
            if (start_signal_steps[o->step].picture == 7) {
                SoundOnceFullEcho(0x116, 6);
            }
            if (start_signal_steps[o->step].picture == 11) {
                SoundOnceFullEcho(0x117, 6);
            }
        }
    } else {
        o->wait--;
    }
    for (i = 0; i < 5; i++) {
        o->piece[i].at.x = o->rider->place_x;
        o->piece[i].at.y = o->rider->place_y + 0x200000;
        o->piece[i].at.z = o->rider->place_z;
    }
    for (i = 0; i < 2; i++) {
        WorldPictureShow(o->rider->rider_number, &o->piece[i]);
    }
    for (i = 2; i < 5; i++) {
        WidePictureShow(o->rider->rider_number, &o->piece[i]);
    }
}

/*
 * @routine 80048720 StartSignalRaise
 * WHAT IT DOES: The start signal goes up again and is gone.
 * HOW: The sine runs back.
 * Entry: the task. Exit: nothing.
 */
void StartSignalRaise(StartSignal *o) {
    Race *race;
    s32 height;
    s32 i;
    s32 k;

    race = SceneMemory();
    if (race->paused == 0) {
        o->swing -= 0x40;
        if (o->swing == 0) {
            TaskEnd();
        }
    }
    height = (0x2000 - Sine(o->swing)) * 0x400 + 0x200000;
    for (k = 0; k < 5; k++) {
        o->piece[k].at.x = o->rider->place_x;
        o->piece[k].at.y = o->rider->place_y + height;
        o->piece[k].at.z = o->rider->place_z;
    }
    for (i = 0; i < 2; i++) {
        WorldPictureShow(o->rider->rider_number, &o->piece[i]);
    }
    for (i = 2; i < 5; i++) {
        WidePictureShow(o->rider->rider_number, &o->piece[i]);
    }
}

/*
 * @routine 80048834 StartSignalFree
 * WHAT IT DOES: Gives back the start signal's pictures.
 * HOW: Frees the file.
 * Entry: the task. Exit: nothing.
 */
void StartSignalFree(StartSignal *o) {
    o->pictures = BlockFree(o->pictures);
}

/*
 * @routine 80048860 StartSignalMake
 * WHAT IT DOES: Sends down the start signal for a rider.
 * HOW: Makes its task.
 * Entry: the rider. Exit: nothing.
 */
void StartSignalMake(Player *rider) {
    StartSignal *o;

    o = TaskStart(StartSignalLoad, 0, 0, 0xD4);
    if (o != NULL) {
        o->rider = rider;
    }
}
