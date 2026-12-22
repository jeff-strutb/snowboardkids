/* The box that bursts open: when it is opened its figure is hidden and seven
 * pictures are shown in its place. There are two boxes, each with a palette. */
#include "sbk2.h"

#define FIRST_BOX 0x3E          /* the number of the first box's figure */
#define PICTURES 7
#define PICTURE_BYTES 0x180
#define G_TT_RGBA16 (2 << G_MDSFT_TEXTLUT)

typedef struct Picture {
    u8 *image;
    u8 *palette;
    u16 width;
    u16 height;
} Picture;

typedef struct Figure {
    /* 0x00 */ u8 pad00[0xC];
    /* 0x0C */ s16 kind;
    /* 0x0E */ u8 pad0E[0xA];
    /* 0x18 */ Xform place;
    /* 0x38 */ u8 pad38[4];
    /* 0x3C */ s8 ended;
    /* 0x3D */ s8 action;
} Figure;

typedef struct BoxBurst {
    /* 0x00 */ Figure *figure;
    /* 0x04 */ void *sheet;
    /* 0x08 */ Picture picture;
    /* 0x14 */ Xform place;
    /* 0x34 */ Mtx *mtx;
    /* 0x38 */ u8 *corners;     /* this frame's vertices */
    /* 0x3C */ s32 frame;
    /* 0x40 */ s32 second;      /* the second box */
    /* 0x44 */ u8 *file;        /* the vertices of all the frames */
} BoxBurst;

extern Gfx *draw_list_end;   /* where the display list has got to */
extern s16 drawn_last;    /* which drawing set-up is in force, -1 for none that is known */
extern Gfx town_box_burst_list[];
extern Xform identity_matrix;  /* a turn of nothing */
extern u8 box_burst_sheet_file[], fading_row_sheet_rom_end_end[]; /* the sheet in the ROM */
extern u8 box_burst_corners_file[], box_burst_corners_file_end[]; /* the vertices in the ROM */

void ActorSetShown(Figure *figure, s32 drawn);
void SheetFindPicture(void *sheet, u16 number, Picture *picture);
void TaskSetStep();
void TaskSetEnd();
void TaskEnd();
void TurnScale(Xform *turn, s16 x, s16 y, s16 z);
void MatrixFromXformSmall(Xform *from, Mtx *to);
void *PictureAlloc(s32 size);
void DrawAdd(u16 view, s32 priority, void (*draw)(), void *work);

void TownBoxBurstReady(BoxBurst *work);
void TownBoxBurstUpdate(BoxBurst *work);
void TownBoxBurstEnd(BoxBurst *work);

/*
 * @routine 80007560 TownBoxBurstDraw
 * WHAT IT DOES: Draws one frame of the burst.
 * HOW: Loads the picture and its palette, makes the matrix once, points segment 2 at the frame's vertices and runs
 *   the list that draws them.
 * Entry: the task's work. Exit: nothing.
 */
void TownBoxBurstDraw(BoxBurst *work) {
    s32 unused[3];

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
    gSPSegment(draw_list_end++, 2, work->corners);
    gSPMatrix(draw_list_end++, work->mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
    gSPDisplayList(draw_list_end++, town_box_burst_list);
}

/*
 * @routine 800078C4 TownBoxBurstLoad
 * WHAT IT DOES: Loads what a box's burst needs.
 * HOW: The sheet and the vertices are the same for both boxes; the figure's number tells which one it is.
 * Entry: the task's work. Exit: nothing.
 */
void TownBoxBurstLoad(BoxBurst *work) {
    TaskSetEnd(TownBoxBurstEnd);
    work->sheet = LoadPacked(box_burst_sheet_file, fading_row_sheet_rom_end_end, 0xE8);
    work->file = LoadPacked(box_burst_corners_file, box_burst_corners_file_end, 0xC00);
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
 * HOW: At the first frame of action 1 or 2 it takes the box's place at half its size; the figure is hidden for as long as
 *   the action lasts. Action 1 shows the seven frames.
 * Entry: the task's work. Exit: nothing.
 */
void TownBoxBurstUpdate(BoxBurst *work) {
    Xform unused;

    unused = identity_matrix;
    if (work->figure->ended == 1) {
        TaskEnd();
        return;
    }
    switch (work->figure->action) {
    case 0:
    default:
        work->frame = 0;
        break;
    case 1:
    case 2:
        if (work->frame == 0) {
            work->place = work->figure->place;
            TurnScale(&work->place, 0x1000, 0x1000, 0x1000);
        }
        ActorSetShown(work->figure, 0);
        break;
    }
    if (work->figure->action == 1 && work->frame < PICTURES) {
        work->corners = work->file + work->frame * PICTURE_BYTES;
        work->mtx = NULL;
        DrawAdd(0, 1, TownBoxBurstDraw, work);
        work->frame++;
    }
}

/*
 * @routine 80007ABC TownBoxBurstEnd
 * WHAT IT DOES: Gives back the burst's memory.
 * HOW: The sheet, then the vertices.
 * Entry: the task's work. Exit: nothing.
 */
void TownBoxBurstEnd(BoxBurst *work) {
    work->sheet = BlockFree(work->sheet);
    work->file = BlockFree(work->file);
}
