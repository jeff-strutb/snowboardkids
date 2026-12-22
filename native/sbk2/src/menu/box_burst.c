/* The box that bursts open: when it is opened its figure is hidden and seven
 * pictures are shown in its place. There are two boxes, each with a palette. */
#include "sbk2.h"

#define FIRST_BOX 0x3E          /* the number of the first box's figure */
#define PICTURES 7
#define PICTURE_CORNERS 24

typedef struct BoxBurst {
    /* 0x00 */ Actor *figure;
    /* 0x04 */ const SpriteSheet *sheet;
    /* 0x08 */ FoundPicture picture;
    /* 0x14 */ Xform place;
    /* 0x34 */ Mtx *mtx;
    /* 0x38 */ const Vtx *corners; /* this picture's */
    /* 0x3C */ s32 frame;       /* counts steps */
    /* 0x40 */ s32 second;      /* the second box */
    /* 0x44 */ const CornersFile *file; /* the corners of all the pictures */
} BoxBurst;
TASK_FITS(BoxBurst);

extern Gfx town_box_burst_list[]; /* draws the burst from the corners it is given */

/*
 * @routine 80007560 TownBoxBurstDraw
 * WHAT IT DOES: Draws one picture of the burst.
 * HOW: Binds the picture and its palette, makes the matrix once, names the corners and runs
 *   the list that draws them.
 * Entry: the task's work. Exit: nothing.
 */
void TownBoxBurstDraw(BoxBurst *work) {
    drawn_last = -1;
    gDPPipeSync(draw_list_end++);
    gDPSetTextureLUT(draw_list_end++, G_TT_RGBA16);
    gDPLoadTextureBlock_4b(draw_list_end++, work->picture.image, G_IM_FMT_CI, work->picture.width, work->picture.height, 0,
                           G_TX_WRAP, G_TX_WRAP, 0, 0, 0, 0);
    gDPLoadTLUT_pal16(draw_list_end++, 0, work->picture.palette);
    if (work->mtx == NULL) {
        work->mtx = PictureAlloc(sizeof(Mtx));
        if (work->mtx == NULL) {
            return;
        }
        MatrixFromXformSmall(&work->place, work->mtx);
    }
    gDPPipeSync(draw_list_end++);
    gDPSetTexturePersp(draw_list_end++, G_TP_PERSP);
    gxVertices(draw_list_end++, work->corners);
    gSPMatrixOf(draw_list_end++, work->mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW, work, 0);
    gSPDisplayList(draw_list_end++, town_box_burst_list);
}

/*
 * @routine 800078C4 TownBoxBurstLoad
 * WHAT IT DOES: Loads what a box's burst needs.
 * HOW: The sheet and the corners are the same for both boxes; the figure's number tells which one it is.
 * Entry: the task's work. Exit: nothing.
 */
void TownBoxBurstLoad(BoxBurst *work) {
    TaskSetEnd(TownBoxBurstEnd);
    work->sheet = LoadPacked(FILE_BOX_BURST_SHEET);
    work->file = LoadPacked(FILE_BOX_BURST_CORNERS);
    if (work->figure->kind == FIRST_BOX) {
        work->second = 0;
    } else {
        work->second = 1;
    }
    TaskSetStep(TownBoxBurstReady);
}

/*
 * @routine 80007958 TownBoxBurstReady
 * WHAT IT DOES: Finds the box's picture once the sheet is there.
 * HOW: The first or the second of the sheet.
 * Entry: the task's work. Exit: nothing.
 */
void TownBoxBurstReady(BoxBurst *work) {
    SheetFindPicture(work->sheet, work->second != 0, &work->picture);
    work->frame = 0;
    TaskSetStep(TownBoxBurstUpdate);
}

/*
 * @routine 8000799C TownBoxBurstUpdate
 * WHAT IT DOES: Bursts the box when it is opened.
 * HOW: In the first step of action 1 or 2 it takes the box's place at half its size; the figure is hidden for as long as
 *   the action lasts. Action 1 shows the seven pictures, one a step.
 * Entry: the task's work. Exit: nothing.
 */
void TownBoxBurstUpdate(BoxBurst *work) {
    if (work->figure->ended == 1) {
        TaskEnd();
        return;
    }
    switch (work->figure->signal) {
    case 0:
    default:
        work->frame = 0;
        break;
    case 1:
    case 2:
        if (work->frame == 0 && TickWhole()) {
            work->place = work->figure->at;
            TurnScale(&work->place, 0x1000, 0x1000, 0x1000);
        }
        ActorSetShown(work->figure, 0);
        break;
    }
    if (work->figure->signal == 1 && work->frame < PICTURES) {
        work->corners = work->file->corners + work->frame * PICTURE_CORNERS;
        work->mtx = NULL;
        DrawAdd(0, 1, TownBoxBurstDraw, work);
        if (TickLast()) {
            work->frame++;
        }
    }
}

/*
 * @routine 80007ABC TownBoxBurstEnd
 * WHAT IT DOES: Gives back the burst's memory.
 * HOW: The sheet, then the corners.
 * Entry: the task's work. Exit: nothing.
 */
void TownBoxBurstEnd(BoxBurst *work) {
    work->sheet = BlockFree(work->sheet);
    work->file = BlockFree(work->file);
}
