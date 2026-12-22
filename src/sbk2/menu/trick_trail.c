/* The trail of a trick in a cutscene: pairs of pictures left in the air at
 * both ends of an actor's board, which fade within eight frames. */
#include "sbk2.h"

/* One drawn piece: where it stands and the lists that draw it. */
typedef struct Part {
    /* 0x00 */ Xform m;
    /* 0x20 */ void *lists;
    /* 0x24 */ void *shapes;
    /* 0x28 */ void *pictures;
    /* 0x2C */ s32 pad2C;
    /* 0x30 */ u8 pad30[0xB];
    /* 0x3B */ u8 alpha;
} Part; /* 0x3C */

/* A view: a part of the screen with its own list of things to draw. */
typedef struct View {
    /* 0x00 */ u8 pad00[0x16];
    /* 0x16 */ s16 number;
    /* 0x18 */ u8 pad18[0xC2];
    /* 0xDA */ u16 light;
} View;

/* A figure of a cutscene, animated and drawn from its parts. */
typedef struct Figure {
    /* 0x00 */ struct Part *parts;
    /* 0x04 */ u8 pad04[0xC];
    /* 0x10 */ View *view;
    /* 0x14 */ s16 pad14;
    /* 0x16 */ s16 pad16;
    /* 0x18 */ Xform m;
} Figure;

#define BOARD_PART 16
#define TRAIL_FRAMES 8

/* A flat picture in the scene, as SmallFadedPictureShow draws it. */
typedef struct Flat {
    /* 0x00 */ void *corners;
    /* 0x04 */ Vec3i at;
    /* 0x10 */ void *picture;
    /* 0x14 */ void *colors;
    /* 0x18 */ u8 width;
    /* 0x19 */ u8 height;
    /* 0x1A */ u8 alpha;
    /* 0x1B */ u8 pad1B[5];
} Flat; /* 0x20 */

typedef struct TrickTrail {
    /* 0x00 */ Figure *figure;
    /* 0x04 */ void *sheet;
    /* 0x08 */ Flat first;
    /* 0x28 */ Flat second;
    /* 0x48 */ Vec3i ends[2];
    /* 0x60 */ s16 frame;
    /* 0x62 */ s16 kind;
} TrickTrail;

extern u8 trick_trail_pictures_file[], trick_trail_pictures_file_end[];  /* the pictures in the ROM */
extern u8 trick_trail_corners[];
extern Vec3i trick_trail_ends[2];

void SmallFadedPictureShow();
void WorldPictureSetFrameColours();
void *TaskStart();
void TaskRunStep();
void TaskSetEnd();
void TaskEnd();
void PointThroughXform();
void TrickTrailUpdate(TrickTrail *trail);
void TrickTrailFree(TrickTrail *trail);

/*
 * @routine 860B4FC0 TrickTrailInit
 * WHAT IT DOES: Sets a piece of a trail up at both ends of the board.
 * HOW: Works out where the ends are, from the figure, and keeps that.
 * Entry: the trail. Exit: nothing.
 */
void TrickTrailInit(TrickTrail *trail) {
    s32 i;

    trail->sheet = LoadPacked(trick_trail_pictures_file, trick_trail_pictures_file_end, 0x1188);
    trail->first.corners = trick_trail_corners;
    trail->first.alpha = 0xFF;
    trail->second.corners = trail->first.corners;
    trail->second.alpha = trail->first.alpha;
    for (i = 0; i < 2; i++) {
        PointThroughXform(&trick_trail_ends[i], &trail->figure->parts[BOARD_PART].m, &trail->ends[i]);
        trail->ends[i].x -= trail->figure->m.t.x;
        trail->ends[i].y -= trail->figure->m.t.y;
        trail->ends[i].z -= trail->figure->m.t.z;
    }
    trail->frame = 0;
    trail->kind = trail->kind;
    TaskSetEnd(TrickTrailFree);
    TaskRunStep(TrickTrailUpdate);
}

/*
 * @routine 860B50E4 TrickTrailUpdate
 * WHAT IT DOES: Draws a piece of a trail and fades it, with a new picture each frame.
 * HOW: Its ends stay where they were, seen from the figure. It ends after eight frames.
 * Entry: the trail. Exit: nothing.
 */
void TrickTrailUpdate(TrickTrail *trail) {
    WorldPictureSetFrameColours(&trail->first, trail->sheet, trail->frame, trail->kind);
    trail->second.picture = trail->first.picture;
    trail->second.colors = trail->first.colors;
    trail->second.width = trail->first.width;
    trail->second.height = trail->first.height;
    trail->first.at.x = trail->ends[0].x + trail->figure->m.t.x;
    trail->first.at.y = trail->ends[0].y + trail->figure->m.t.y;
    trail->first.at.z = trail->ends[0].z + trail->figure->m.t.z;
    trail->second.at.x = trail->ends[1].x + trail->figure->m.t.x;
    trail->second.at.y = trail->ends[1].y + trail->figure->m.t.y;
    trail->second.at.z = trail->ends[1].z + trail->figure->m.t.z;
    SmallFadedPictureShow(0, &trail->first);
    SmallFadedPictureShow(0, &trail->second);
    trail->first.alpha -= 20;
    trail->second.alpha -= 20;
    trail->frame++;
    if (trail->frame == TRAIL_FRAMES) {
        TaskEnd();
    }
}

/*
 * @routine 860B5210 TrickTrailFree
 * WHAT IT DOES: Gives a trail's pictures back when its task ends.
 * HOW: Frees the sheet.
 * Entry: the trail. Exit: nothing.
 */
void TrickTrailFree(TrickTrail *trail) {
    trail->sheet = BlockFree(trail->sheet);
}

/*
 * @routine 860B523C TrickTrailMake
 * WHAT IT DOES: Leaves one piece of a trail behind a figure.
 * HOW: Makes its task.
 * Entry: the figure, which kind of pictures. Exit: nothing.
 */
void TrickTrailMake(Figure *figure, s16 kind) {
    TrickTrail *trail;

    trail = TaskStart(TrickTrailInit, 1, 0, 0x64);
    if (trail != NULL) {
        trail->figure = figure;
        trail->kind = kind;
    }
}
