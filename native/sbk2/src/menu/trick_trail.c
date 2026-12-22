/* The trail of a trick in a cutscene: pairs of pictures left in the air at
 * both ends of an actor's board, which fade within eight steps. */
#include "sbk2.h"

#define TRAIL_STEPS 8

typedef struct TrickTrail {
    /* 0x00 */ Actor *figure;
    /* 0x04 */ const SpriteSheet *sheet;
    /* 0x08 */ WorldPicture first;
    /* 0x28 */ WorldPicture second;
    /* 0x48 */ Vec3i ends[2];
    /* 0x60 */ s16 frame;
    /* 0x62 */ s16 kind;
} TrickTrail;
TASK_FITS(TrickTrail);

extern Vtx trick_trail_corners[4];
extern Vec3i trick_trail_ends[2];

/*
 * @routine 860B4FC0 TrickTrailInit
 * WHAT IT DOES: Sets a piece of a trail up at both ends of the board.
 * HOW: Works out where the ends are, from the figure, and keeps that.
 * Entry: the trail. Exit: nothing.
 */
void TrickTrailInit(TrickTrail *trail) {
    s32 i;

    trail->sheet = LoadPacked(FILE_TRICK_TRAIL_PICTURES);
    trail->first.corners = trick_trail_corners;
    trail->first.alpha = 0xFF;
    trail->second.corners = trail->first.corners;
    trail->second.alpha = trail->first.alpha;
    for (i = 0; i < 2; i++) {
        PointThroughXform(&trick_trail_ends[i], &trail->figure->parts[PART_BOARD].at, &trail->ends[i]);
        trail->ends[i].x -= trail->figure->at.t.x;
        trail->ends[i].y -= trail->figure->at.t.y;
        trail->ends[i].z -= trail->figure->at.t.z;
    }
    trail->frame = 0;
    TaskSetEnd(TrickTrailFree);
    TaskRunStep(TrickTrailUpdate);
}

/*
 * @routine 860B50E4 TrickTrailUpdate
 * WHAT IT DOES: Draws a piece of a trail and fades it, with a new picture each step.
 * HOW: Its ends stay where they were, seen from the figure. It ends after eight steps.
 * Entry: the trail. Exit: nothing.
 */
void TrickTrailUpdate(TrickTrail *trail) {
    WorldPictureSetFrameColours(&trail->first, trail->sheet, trail->frame, trail->kind);
    trail->second.image = trail->first.image;
    trail->second.palette = trail->first.palette;
    trail->second.width = trail->first.width;
    trail->second.height = trail->first.height;
    trail->first.at.x = trail->ends[0].x + trail->figure->at.t.x;
    trail->first.at.y = trail->ends[0].y + trail->figure->at.t.y;
    trail->first.at.z = trail->ends[0].z + trail->figure->at.t.z;
    trail->second.at.x = trail->ends[1].x + trail->figure->at.t.x;
    trail->second.at.y = trail->ends[1].y + trail->figure->at.t.y;
    trail->second.at.z = trail->ends[1].z + trail->figure->at.t.z;
    SmallFadedPictureShow(0, &trail->first);
    SmallFadedPictureShow(0, &trail->second);
    trail->first.alpha -= TickPart(20);
    trail->second.alpha -= TickPart(20);
    if (TickLast()) {
        trail->frame++;
        if (trail->frame == TRAIL_STEPS) {
            TaskEnd();
        }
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
void TrickTrailMake(Actor *figure, s16 kind) {
    TrickTrail *trail;

    trail = TaskStart(TrickTrailInit, 1, 0, 0x64);
    if (trail != NULL) {
        trail->figure = figure;
        trail->kind = kind;
    }
}
