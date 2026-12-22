/* Two flashes that fly off together from two places: a short one of five
 * steps. */
#include "sbk2.h"

#define FRAMES 5

typedef struct TwinFlash {
    /* 0x00 */ const SpriteSheet *sheet;
    /* 0x04 */ const CornersFile *file;  /* the corners for each kind */
    /* 0x08 */ WorldPicture flashes[2];
    /* 0x48 */ Vec3i speed;
    /* 0x54 */ s16 frame;
    /* 0x56 */ s16 kind;
} TwinFlash;
TASK_FITS(TwinFlash);


/*
 * @routine 8000CAF0 TwinFlashLoad
 * WHAT IT DOES: Loads the flashes.
 * HOW: The corners are chosen by the kind; both are as bright, by chance from 0x70 to 0x8F.
 * Entry: the task's work. Exit: nothing.
 */
void TwinFlashLoad(TwinFlash *work) {
    work->sheet = LoadPacked(FILE_TWIN_FLASH_PICTURES);
    work->file = LoadPacked(FILE_TWIN_FLASH_CORNERS);
    work->flashes[0].corners = &work->file->corners[work->kind * 4];
    work->flashes[0].alpha = (RandomNext() & 0x1F) + 0x70;
    work->flashes[1].corners = work->flashes[0].corners;
    work->flashes[1].alpha = work->flashes[0].alpha;
    work->frame = 0;
    TaskSetEnd(TwinFlashEnd);
    TaskRunStep(TwinFlashUpdate);
}

/*
 * @routine 8000CB94 TwinFlashUpdate
 * WHAT IT DOES: Shows the two flashes for five steps.
 * HOW: A new picture in each step; from the second one on they move.
 * Entry: the task's work. Exit: nothing.
 */
void TwinFlashUpdate(TwinFlash *work) {
    s32 i;

    WorldPictureSetFrame(&work->flashes[0], work->sheet, work->frame);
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
 * @routine 8000CC84 TwinFlashEnd
 * WHAT IT DOES: Gives back the flashes' files.
 * HOW: The corners, then the sheet.
 * Entry: the task's work. Exit: nothing.
 */
void TwinFlashEnd(TwinFlash *work) {
    work->file = BlockFree(work->file);
    work->sheet = BlockFree(work->sheet);
}

/*
 * @routine 8000CCBC TwinFlashMake
 * WHAT IT DOES: Makes two flashes.
 * HOW: They go at half the speed that is given.
 * Entry: the two places, the speed, the kind. Exit: nothing.
 */
void TwinFlashMake(const Vec3i *first, const Vec3i *second, const Vec3i *speed, s32 kind) {
    TwinFlash *work;

    work = TaskStart(TwinFlashLoad, 0, 0, 0);
    if (work != NULL) {
        work->flashes[0].at = *first;
        work->flashes[1].at = *second;
        work->kind = kind;
        work->speed.x = speed->x / 2;
        work->speed.y = speed->y / 2;
        work->speed.z = speed->z / 2;
    }
}

/*
 * @routine 8000CD88 FlashSheetLoad
 * WHAT IT DOES: Loads the flashes' sheet ahead, for a figure that will need it.
 * HOW: The same file is not loaded twice.
 * Entry: nothing. Exit: the sheet.
 */
const SpriteSheet *FlashSheetLoad(void) {
    return LoadPacked(FILE_TWIN_FLASH_PICTURES);
}

/*
 * @routine 8000CDB4 FlashCornersLoad
 * WHAT IT DOES: Loads the flashes' corners ahead, for a figure that will need them.
 * HOW: The same file is not loaded twice.
 * Entry: nothing. Exit: the corners.
 */
const CornersFile *FlashCornersLoad(void) {
    return LoadPacked(FILE_TWIN_FLASH_CORNERS);
}

/*
 * @routine 8000CDE0 FlashSheetFree
 * WHAT IT DOES: Gives back the sheet of FlashSheetLoad.
 * HOW: Hands it on.
 * Entry: the sheet. Exit: NULL, to be stored in its place.
 */
void *FlashSheetFree(const SpriteSheet *sheet) {
    return BlockFree(sheet);
}

/*
 * @routine 8000CDFC FlashCornersFree
 * WHAT IT DOES: Gives back the corners of FlashCornersLoad.
 * HOW: Hands them on.
 * Entry: the corners. Exit: NULL, to be stored in their place.
 */
void *FlashCornersFree(const void *corners) {
    return BlockFree(corners);
}
