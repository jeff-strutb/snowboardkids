/* The moments of a run on a time trial that are shown again after it. Each
 * course has a list of places on its way; when the rider gets to one, the frame
 * and all of his record are kept, so the replay can cut to any of them. */
#include "sbk.h"

#define NOT_REACHED -1
#define END_OF_LIST -2

#define RUN_FRAMES 0x1194 /* 2 minutes 30 seconds */

/* A run as it is recorded, frame by frame. */
typedef struct Run {
    /* 0x00 */ s32 frame;
    /* 0x04 */ s32 length;
    /* 0x08 */ s8 good; /* 0 when the run did not fit */
    /* 0x09 */ s8 course;
    /* 0x0A */ s8 character;
    /* 0x0B */ s8 board;
    /* 0x0C */ s8 design;
    /* 0x000D */ s8 stick_x[RUN_FRAMES];
    /* 0x11A1 */ s8 stick_y[RUN_FRAMES];
    /* 0x2335 */ u8 buttons[RUN_FRAMES];
} Run; /* 0x34CC */

typedef struct Moment {
    s16 frame; /* when he got there */
    s16 part;  /* the part of the course it stands for */
    Vec3i eye; /* where the camera stands to see it */
} Moment; /* 0x10 */

extern Moment *replay_moments[];   /* each course's list */
extern s16 loaded_blocks[];       /* the memory blocks things were loaded to */
extern s32 camera_fixed_x;         /* where the standing camera is */
extern s32 camera_fixed_y;
extern s32 camera_fixed_z;
extern s16 course;

s32 MemoryTake(s32 size);
void *MemoryAddress(s16 block);
void CameraForceMode(u16 camera, u16 mode);

/*
 * @routine 80072E10 ReplayMomentsInit
 * WHAT IT DOES: Makes the course's list ready for a run and takes memory for
 *   the records.
 * HOW: Marks every moment as not reached and counts them; one record each.
 * Entry: the course in course. Exit: nothing.
 */
void ReplayMomentsInit(void) {
    Moment *moment;
    s32 count;

    moment = replay_moments[course];
    count = 0;
    while (1) {
        if (moment->frame == END_OF_LIST) {
            break;
        }
        moment->frame = NOT_REACHED;
        moment++;
        count++;
    }
    if (count != 0) {
        loaded_blocks[44] = MemoryTake(count * sizeof(Player));
    }
}

/*
 * @routine 80072E98 ReplayMomentsKeep
 * WHAT IT DOES: Keeps the moment when the first rider gets to one of the
 *   places.
 * HOW: Writes the run's frame into the list and copies the rider's whole
 *   record. A moment is kept only the first time, and only while the run is
 *   recorded.
 * Entry: the course in course. Exit: nothing.
 */
void ReplayMomentsKeep(void) {
    Moment *moment;
    Run *run;
    s32 i;

    moment = replay_moments[course];
    i = 0;
    while (1) {
        if (moment->frame == END_OF_LIST) {
            break;
        }
        if (moment->frame == NOT_REACHED) {
            if (moment->part == riders[0].path_piece) {
                run = MemoryAddress(loaded_blocks[43]);
                if (run->frame < RUN_FRAMES) {
                    moment->frame = run->frame;
                    ((Player *)MemoryAddress(loaded_blocks[44]))[i] = riders[0];
                }
            }
        }
        moment++;
        i++;
    }
}

/*
 * @routine 80072FC4 ReplayMomentsNext
 * WHAT IT DOES: Cuts the replay to the next moment that was kept.
 * HOW: Puts the rider's record back, winds the run to its frame, stands the
 *   camera at its place and takes the moment off the list.
 * Entry: the course in course. Exit: 1, or 0 when none is left.
 */
s32 ReplayMomentsNext(void) {
    s32 i;
    Moment *moment;
    Run *run;

    moment = replay_moments[course];
    i = 0;
    while (1) {
        if (moment->frame == END_OF_LIST) {
            break;
        }
        if (moment->frame != NOT_REACHED) {
            riders[0] = ((Player *)MemoryAddress(loaded_blocks[44]))[i];
            run = MemoryAddress(loaded_blocks[43]);
            run->frame = moment->frame;
            moment->frame = NOT_REACHED;
            camera_fixed_x = moment->eye.x;
            camera_fixed_y = moment->eye.y;
            camera_fixed_z = moment->eye.z;
            CameraForceMode(0, 7);
            return 1;
        }
        moment++;
        i++;
    }
    return 0;
}

/*
 * @routine 800730EC ReplayMomentsAny
 * WHAT IT DOES: Whether any moment was kept.
 * HOW: Goes through the list.
 * Entry: the course in course. Exit: 1 or 0.
 */
s32 ReplayMomentsAny(void) {
    Moment *moment;

    moment = replay_moments[course];
    while (1) {
        if (moment->frame == END_OF_LIST) {
            break;
        }
        if (moment->frame != NOT_REACHED) {
            return 1;
        }
        moment++;
    }
    return 0;
}
