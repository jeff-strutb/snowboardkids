/* The moments of a run on a time trial that are shown again after it. Each
 * course has a list of places on its way; when the rider gets to one, the frame
 * and all of his record are kept, so the replay can cut to any of them. */
#include "sbk.h"

#define NOT_REACHED -1
#define END_OF_LIST -2

typedef struct Moment {
    s16 frame; /* the tick of the run when he got there */
    s16 part;  /* the part of the course it stands for */
    Vec3i eye; /* where the camera stands to see it */
} Moment; /* 0x10 */

extern Moment *replay_moments[];   /* each course's list */
extern s32 camera_fixed_x;         /* where the standing camera is */
extern s32 camera_fixed_y;
extern s32 camera_fixed_z;
extern s16 course;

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
 *   recorded, at the start of one of the console's frames: the replay cuts to it
 *   at the start of one too.
 * Entry: the course in course. Exit: nothing.
 */
void ReplayMomentsKeep(void) {
    Moment *moment;
    Run *run;
    s32 i;

    if (!TICK_WHOLE) {
        return;
    }
    moment = replay_moments[course];
    i = 0;
    while (1) {
        if (moment->frame == END_OF_LIST) {
            break;
        }
        if (moment->frame == NOT_REACHED) {
            if (moment->part == riders[0].path_piece) {
                run = MemoryAddress(loaded_blocks[43]);
                if (run->frame < RUN_FRAMES * run->hz / 30) {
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
