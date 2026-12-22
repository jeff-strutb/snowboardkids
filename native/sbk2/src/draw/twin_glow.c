/* Two flashes that fly off together, as in draw/twin_flash.c, but larger and
 * four times as slow. */
#include "sbk2.h"

#define FRAMES 20

typedef struct TwinGlow {
    /* 0x00 */ const SpriteSheet *sheet;
    /* 0x04 */ WorldPicture flashes[2];
    /* 0x44 */ Vec3i speed;
    /* 0x50 */ s16 frame;
    /* 0x54 */ s16 cleared_at_start;
} TwinGlow;
TASK_FITS(TwinGlow);

extern Vtx twin_glow_corners[4];

/*
 * @routine 8000CE20 TwinGlowLoad
 * WHAT IT DOES: Loads the slow flashes.
 * HOW: Both are as bright, by chance from 0x70 to 0x8F.
 * Entry: the task's work. Exit: nothing.
 */
void TwinGlowLoad(TwinGlow *work) {
    work->sheet = LoadPacked(FILE_TWIN_FLASH_PICTURES);
    work->flashes[0].corners = twin_glow_corners;
    work->flashes[0].alpha = (RandomNext() & 0x1F) + 0x70;
    work->flashes[1].corners = work->flashes[0].corners;
    work->flashes[1].alpha = work->flashes[0].alpha;
    work->frame = 0;
    TaskSetEnd(TwinGlowEnd);
    TaskRunStep(TwinGlowUpdate);
}

/*
 * @routine 8000CEA4 TwinGlowUpdate
 * WHAT IT DOES: Shows the two slow flashes for twenty steps.
 * HOW: A new picture every four steps; from the second step on they move.
 * Entry: the task's work. Exit: nothing.
 */
void TwinGlowUpdate(TwinGlow *work) {
    s32 i;

    WorldPictureSetFrame(&work->flashes[0], work->sheet, work->frame / 4);
    work->flashes[1].image = work->flashes[0].image;
    work->flashes[1].palette = work->flashes[0].palette;
    work->flashes[1].width = work->flashes[0].width;
    work->flashes[1].height = work->flashes[0].height;
    SmallFadedPictureShow(0, &work->flashes[0]);
    SmallFadedPictureShow(0, &work->flashes[1]);
    if (work->frame != 0) {
        for (i = 0; i < 2; i++) {
            work->flashes[i].at.x += TickPart(work->speed.x);
            work->flashes[i].at.y += TickPart(work->speed.y);
            work->flashes[i].at.z += TickPart(work->speed.z);
        }
    }
    if (TickLast()) {
        work->frame++;
        if (work->frame == FRAMES) {
            TaskEnd();
        }
    }
}

/*
 * @routine 8000CFA0 TwinGlowEnd
 * WHAT IT DOES: Gives back the slow flashes' sheet.
 * HOW: Hands it on.
 * Entry: the task's work. Exit: nothing.
 */
void TwinGlowEnd(TwinGlow *work) {
    work->sheet = BlockFree(work->sheet);
}

/*
 * @routine 8000CFCC TwinGlowMake
 * WHAT IT DOES: Makes two slow flashes.
 * HOW: They go at half the speed that is given.
 * Entry: the two places, the speed. Exit: nothing.
 */
void TwinGlowMake(const Vec3i *first, const Vec3i *second, const Vec3i *speed) {
    TwinGlow *work;

    work = TaskStart(TwinGlowLoad, 0, 0, 0);
    if (work != NULL) {
        work->flashes[0].at = *first;
        work->flashes[1].at = *second;
        work->cleared_at_start = 0;
        work->speed.x = speed->x / 2;
        work->speed.y = speed->y / 2;
        work->speed.z = speed->z / 2;
    }
}
