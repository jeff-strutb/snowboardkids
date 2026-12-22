/* The sign that drops down over a rider's head, changes, and goes up again. */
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
} Race;

typedef struct OverheadSign {
    /* 0x00 */ void *pictures;
    /* 0x04 */ Sprite piece[3];
    /* 0x64 */ Player *rider;
    /* 0x68 */ s16 wait;
    /* 0x6A */ s16 swing;     /* an angle: 0 far above, 0x800 in place */
} OverheadSign;

void *TaskStart();
void TaskSetStep();
void TaskRunStep();
void TaskSetEnd();
void TaskEnd(void);
void *CourseThingsLoadLargeFile(void);
s32 Sine(s32 angle);
void WorldPictureSetFrame();
void WorldPictureShow();
void OverheadSignBuild(OverheadSign *o);
void OverheadSignLower(OverheadSign *o);
void OverheadSignHold(OverheadSign *o);
void OverheadSignRaise(OverheadSign *o);
void OverheadSignFree(OverheadSign *o);

/*
 * @routine 80047EBC OverheadSignLoad
 * WHAT IT DOES: Loads the sign's pictures.
 * HOW: They come from the common picture file.
 * Entry: the task. Exit: nothing.
 */
void OverheadSignLoad(OverheadSign *o) {
    o->pictures = CourseThingsLoadLargeFile();
    TaskSetEnd(OverheadSignFree);
    TaskRunStep(OverheadSignBuild);
}

/*
 * @routine 80047EFC OverheadSignBuild
 * WHAT IT DOES: Puts the sign's three pieces together.
 * HOW: Pictures 2, 3 and 4, each with corners of its own.
 * Entry: the task. Exit: nothing.
 */
void OverheadSignBuild(OverheadSign *o) {
    Race *race;

    race = SceneMemory();
    WorldPictureSetFrame(&o->piece[0], o->pictures, 2);
    WorldPictureSetFrame(&o->piece[1], o->pictures, 3);
    WorldPictureSetFrame(&o->piece[2], o->pictures, 4);
    o->piece[0].corners = &race->corners[12];
    o->piece[1].corners = &race->corners[16];
    o->piece[2].corners = &race->corners[20];
    o->swing = 0;
    TaskRunStep(OverheadSignLower);
}

/*
 * @routine 80047F90 OverheadSignLower
 * WHAT IT DOES: The sign comes down over the rider.
 * HOW: Its height follows a sine; in place its third piece changes to picture 5.
 * Entry: the task. Exit: nothing.
 */
void OverheadSignLower(OverheadSign *o) {
    Race *race;
    s32 height;
    s32 i;
    s32 j;

    race = SceneMemory();
    if (race->paused == 0) {
        o->swing += 0x40;
        if (o->swing == 0x800) {
            o->wait = 30;
            WorldPictureSetFrame(&o->piece[2], o->pictures, 5);
            TaskSetStep(OverheadSignHold);
        }
    }
    height = (0x2000 - Sine(o->swing)) * 0x400 + 0x190000;
    for (i = 0; i < 3; i++) {
        o->piece[i].at.x = o->rider->place_x;
        o->piece[i].at.y = o->rider->place_y + height;
        o->piece[i].at.z = o->rider->place_z;
    }
    for (i = 0; i < 4; i++) {
        for (j = 0; j < 3; j++) {
            WorldPictureShow(i, &o->piece[j]);
        }
    }
}

/*
 * @routine 800480A8 OverheadSignHold
 * WHAT IT DOES: The sign stays over the rider's head.
 * HOW: Waits 30 frames, then its third piece goes back to picture 4.
 * Entry: the task. Exit: nothing.
 */
void OverheadSignHold(OverheadSign *o) {
    Race *race;
    s32 i;
    s32 j;

    race = SceneMemory();
    if (race->paused == 0) {
        o->wait--;
        if (o->wait == 0) {
            WorldPictureSetFrame(&o->piece[2], o->pictures, 4);
            TaskSetStep(OverheadSignRaise);
        }
    }
    for (i = 0; i < 3; i++) {
        o->piece[i].at.x = o->rider->place_x;
        o->piece[i].at.y = o->rider->place_y + 0x190000;
        o->piece[i].at.z = o->rider->place_z;
    }
    for (i = 0; i < 4; i++) {
        for (j = 0; j < 3; j++) {
            WorldPictureShow(i, &o->piece[j]);
        }
    }
}

/*
 * @routine 800481A0 OverheadSignRaise
 * WHAT IT DOES: The sign goes up again and is gone.
 * HOW: The sine runs back, over a longer way than it came.
 * Entry: the task. Exit: nothing.
 */
void OverheadSignRaise(OverheadSign *o) {
    Race *race;
    s32 height;
    s32 i;
    s32 j;

    race = SceneMemory();
    if (race->paused == 0) {
        o->swing -= 0x40;
        if (o->swing == 0) {
            TaskEnd();
        }
    }
    height = (0x2000 - Sine(o->swing)) * 0x500 + 0x190000;
    for (i = 0; i < 3; i++) {
        o->piece[i].at.x = o->rider->place_x;
        o->piece[i].at.y = o->rider->place_y + height;
        o->piece[i].at.z = o->rider->place_z;
    }
    for (i = 0; i < 4; i++) {
        for (j = 0; j < 3; j++) {
            WorldPictureShow(i, &o->piece[j]);
        }
    }
}

/*
 * @routine 800482A4 OverheadSignFree
 * WHAT IT DOES: Gives back the sign's pictures.
 * HOW: Frees the file.
 * Entry: the task. Exit: nothing.
 */
void OverheadSignFree(OverheadSign *o) {
    o->pictures = BlockFree(o->pictures);
}

/*
 * @routine 800482D0 OverheadSignMake
 * WHAT IT DOES: Hangs the sign over a rider.
 * HOW: Makes its task.
 * Entry: the rider. Exit: nothing.
 */
void OverheadSignMake(Player *rider) {
    OverheadSign *o;

    o = TaskStart(OverheadSignLoad, 0, 0, 0xD4);
    if (o != NULL) {
        o->rider = rider;
    }
}
