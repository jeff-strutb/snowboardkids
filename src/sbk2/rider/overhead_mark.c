/* The mark that shows over a rider somebody has an eye on. */
#include "sbk2.h"

/* a view of the frame: what part of the screen it covers and what is drawn into it */
typedef struct View {
    s32 pad000[0x76];
} View; /* 0x1D8 */

/* the memory of the race's scene */
typedef struct Race {
    /* 0x00 */ View *screen;       /* the whole screen */
    /* 0x04 */ View *panels;       /* one view for each person playing: the display, */
    /* 0x08 */ View *worlds;       /* the course, */
    /* 0x0C */ View *skies;        /* and what lies behind it */
    /* 0x10 */ Player *players;
    /* 0x14 */ u8 *snapshots;      /* the demo's riders as they were at its cuts */
    /* 0x18 */ void *pad18;
    /* 0x1C */ void *pad1C;
    /* 0x20 */ void *pad20;
    /* 0x24 */ s32 pad24;
    /* 0x28 */ u8 *pad28;
    /* 0x2C */ s32 pad2C;
    /* 0x30 */ void *ground[5];
    /* 0x44 */ u8 *corners;
    /* 0x48 */ u8 *pad48;
    /* 0x4C */ s32 timer;
    /* 0x50 */ u32 frame;
    /* 0x54 */ s32 pad54;
    /* 0x58 */ s16 pad58;
    /* 0x5A */ u8 targets_hit;
    /* 0x5B */ u8 pad5B;
    /* 0x5C */ u8 course;
    /* 0x5D */ u8 view_count;
    /* 0x5E */ u8 rider_count;
    /* 0x5F */ u8 human_count;
    /* 0x60 */ u8 pad60;
    /* 0x61 */ u8 demo_ends;
    /* 0x62 */ u8 pad62;
    /* 0x63 */ u8 pad63;
    /* 0x64 */ u8 order[4];
    /* 0x68 */ u8 pad68[0xC];
    /* 0x74 */ u8 last_lap;
    /* 0x75 */ u8 pad75;
    /* 0x76 */ u8 paused;
    /* 0x77 */ u8 choice;
    /* 0x78 */ s8 pad78;
    /* 0x79 */ u8 waiting;
    /* 0x7A */ u8 mode;
    /* 0x7B */ u8 over;
    /* 0x7C */ u8 results;
    /* 0x7D */ u8 lost;
    /* 0x7E */ u8 pad7E;
    /* 0x7F */ u8 demo;
    /* 0x80 */ u8 pad80[2];
    /* 0x82 */ u8 snapshot;
    /* 0x83 */ u8 pad83;
    /* 0x84 */ u8 pad84;
    /* 0x85 */ u8 shot;
    /* 0x86 */ u8 boss;
    /* 0x87 */ u8 pad87;
} Race; /* 0x88 */

/* a picture that stands in the course: its corners, its place, and what part of which sheet it shows */
typedef struct Sprite {
    /* 0x00 */ void *quad;
    /* 0x04 */ Vec3i at;
    /* 0x10 */ s32 pad10;
    /* 0x14 */ s32 pad14;
    /* 0x18 */ u8 pad18;
    /* 0x19 */ u8 pad19;
    /* 0x1A */ u8 alpha;
    /* 0x1B */ u8 pad1B[5];
} Sprite; /* 0x20 */

enum { MARK_FRAME = 0x60, MARK_FRAMES_KEPT = 6 };

typedef struct OverheadMark {
    /* 0x00 */ void *sheet;
    /* 0x04 */ Sprite sprite;
    /* 0x24 */ Player *rider;
    /* 0x28 */ s32 pad28[4];
    /* 0x38 */ s32 frames_left;
} OverheadMark;

extern Vec3i overhead_mark_offset;
extern s32 frame_made; /* the game's frames */

void *TaskStart();
void TaskSetStep();
void TaskRunStep();
void TaskSetEnd();
void *EffectPicturesLoad();
void PointThroughXform();
void WorldPictureSetFrameColours(Sprite *sprite, void *sheet, u16 frame, u8 palette);
void WorldPictureShow();
void OverheadMarkWait(OverheadMark *mark);
void OverheadMarkShow(OverheadMark *mark);
void OverheadMarkFree(OverheadMark *mark);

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
    mark->sprite.quad = race->corners + 0x1380;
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
    if (mark->rider->warnings != 0) {
        mark->frames_left = MARK_FRAMES_KEPT;
        TaskSetStep(OverheadMarkShow);
    }
}

/*
 * @routine 80040870 OverheadMarkShow
 * WHAT IT DOES: Shows the mark over the rider, in the rider's own view.
 * HOW: It stays six frames after warnings is clear again. With 2 or more in it the mark changes its colour every frame.
 * Entry: its work. Exit: nothing.
 */
void OverheadMarkShow(OverheadMark *mark) {
    if (mark->rider->warnings == 0) {
        if (--mark->frames_left == 0) {
            TaskSetStep(OverheadMarkWait);
            return;
        }
    } else {
        mark->frames_left = MARK_FRAMES_KEPT;
    }
    PointThroughXform(&overhead_mark_offset, (u8 *)mark->rider + 0x9F0, &mark->sprite.at);
    if (mark->rider->warnings >= 2 && (frame_made & 1)) {
        WorldPictureSetFrameColours(&mark->sprite, mark->sheet, MARK_FRAME, 0x14);
        WorldPictureShow(mark->rider->rider_number, &mark->sprite);
    } else {
        WorldPictureSetFrameColours(&mark->sprite, mark->sheet, MARK_FRAME, 0x13);
        WorldPictureShow(mark->rider->rider_number, &mark->sprite);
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
