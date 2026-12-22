/* The mark that shows over a rider somebody has an eye on. */
#include "sbk2.h"

enum { MARK_FRAME = 0x60, MARK_STEPS_KEPT = 6 };

typedef struct OverheadMark {
    /* 0x00 */ const SpriteSheet *sheet;
    /* 0x04 */ WorldPicture picture;
    /* 0x24 */ Player *rider;
    /* 0x38 */ s32 steps_left;
} OverheadMark;
TASK_FITS(OverheadMark);

extern Vec3i overhead_mark_offset;
extern u16 frame_counter; /* the steps */

/*
 * @routine 800407E0 OverheadMarkInit
 * WHAT IT DOES: Starts the mark over a rider.
 * HOW: Loads its sheet and takes its corners from the race's file.
 * Entry: its work. Exit: nothing.
 */
void OverheadMarkInit(OverheadMark *mark) {
    Race *race;

    race = SceneMemory();
    mark->sheet = EffectPicturesLoad();
    mark->picture.corners = &race->corners[78 * 4];
    TaskSetEnd(OverheadMarkFree);
    TaskRunStep(OverheadMarkWait);
}

/*
 * @routine 8004083C OverheadMarkWait
 * WHAT IT DOES: Waits until the rider is to be marked.
 * HOW: warnings says so.
 * Entry: its work. Exit: nothing.
 */
void OverheadMarkWait(OverheadMark *mark) {
    if (TickLast() && mark->rider->warnings != 0) {
        mark->steps_left = MARK_STEPS_KEPT;
        TaskSetStep(OverheadMarkShow);
    }
}

/*
 * @routine 80040870 OverheadMarkShow
 * WHAT IT DOES: Shows the mark over the rider, in the rider's own view.
 * HOW: It stays six steps after warnings is clear again. With 2 or more in it the mark changes its colour every step.
 * Entry: its work. Exit: nothing.
 */
void OverheadMarkShow(OverheadMark *mark) {
    if (mark->rider->warnings == 0) {
        if (TickWhole() && --mark->steps_left == 0) {
            TaskSetStep(OverheadMarkWait);
            return;
        }
    } else {
        mark->steps_left = MARK_STEPS_KEPT;
    }
    PointThroughXform(&overhead_mark_offset, &mark->rider->stance, &mark->picture.at);
    if (mark->rider->warnings >= 2 && (frame_counter & 1)) {
        WorldPictureSetFrameColours(&mark->picture, mark->sheet, MARK_FRAME, 0x14);
        WorldPictureShow(mark->rider->rider_number, &mark->picture);
    } else {
        WorldPictureSetFrameColours(&mark->picture, mark->sheet, MARK_FRAME, 0x13);
        WorldPictureShow(mark->rider->rider_number, &mark->picture);
    }
}

/*
 * @routine 80040948 OverheadMarkFree
 * WHAT IT DOES: Gives the mark's sheet back when it ends.
 * HOW: One block.
 * Entry: its work. Exit: nothing.
 */
void OverheadMarkFree(OverheadMark *mark) {
    mark->sheet = BlockFree(mark->sheet);
}

/*
 * @routine 80040974 OverheadMarkMake
 * WHAT IT DOES: Makes the mark over a rider.
 * HOW: A task of kind 0.
 * Entry: the rider. Exit: nothing.
 */
void OverheadMarkMake(Player *rider) {
    OverheadMark *mark;

    mark = TaskStart(OverheadMarkInit, 0, 0, 0xF0);
    if (mark != NULL) {
        mark->rider = rider;
    }
}
