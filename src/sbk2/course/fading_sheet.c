/* A sheet of light whose picture runs along it: it fades in at one of two gates,
 * stays a while and fades out. */
#include "sbk2.h"

/* The lists of a model: one for each way of drawing. */
typedef struct ModelLists {
    /* 0x0 */ s32 unk0;
    /* 0x4 */ Gfx *solid;
    /* 0x8 */ Gfx *edges;
    /* 0xC */ Gfx *clear;
} ModelLists; /* 0x10 */

typedef struct Body {
    /* 0x00 */ Xform place;
    /* 0x20 */ ModelLists *model;
    /* 0x24 */ void *shapes;
    /* 0x28 */ void *pictures;
    /* 0x2C */ s32 more_pictures;
    /* 0x30 */ s32 matrix;      /* made when it is first drawn in a frame */
    /* 0x34 */ s32 pad34;
    /* 0x38 */ s32 pad38;
} Body; /* 0x3C */

typedef struct FadingSheet {
    /* 0x00 */ Body body;
    /* 0x3C */ void *sheet;       /* its picture's file */
    /* 0x40 */ s32 pad40;
    /* 0x44 */ s16 picture_x;     /* how far the picture has run, in quarter dots */
    /* 0x46 */ s16 picture_y;
    /* 0x48 */ s16 speed_x;
    /* 0x4A */ s16 speed_y;
    /* 0x4C */ s16 number;        /* of the picture */
    /* 0x4E */ s16 pad4E;
    /* 0x50 */ s16 alpha;
    /* 0x52 */ s16 wait;
} FadingSheet;

typedef struct Race {
    /* 0x00 */ u8 pad00[0x76];
    /* 0x76 */ u8 paused;
} Race;

typedef struct Picture {
    /* 0x0 */ void *dots;
    /* 0x4 */ void *palette;
    /* 0x8 */ u16 width;
    /* 0xA */ u16 height;
} Picture;

#define G_TT_RGBA16 (2 << G_MDSFT_TEXTLUT)

extern ModelLists light_sheet_lists;
extern Gfx *draw_list_end;       /* where the display list goes on */
extern s16 drawn_last;        /* the picture that is loaded, -1 for none known */

void *TaskStart(void (*update)(), u8 kind, u8 id, u8 priority);
void TaskSetStep(void (*update)());
void TaskSetEnd(void (*on_end)());
void TaskEnd(void);
void SheetFindPicture(void *sheet, u16 number, Picture *picture);
void *CourseLoadSecondFile(s32 course);
void *CourseLoadPlainFile(s32 course);
void *CourseLoadThirdFile(s32 course);
void FullModelDrawFirst(Body *body);
void FullModelDrawSecond(Body *body);
void FullModelDrawThird(Body *body);
void TurnY(Xform *m, u16 turn);
void DrawAdd(u16 view, s32 list, void (*draw)(), void *work);

void LightSheetFadeIn(FadingSheet *sheet);
void LightSheetStay(FadingSheet *sheet);
void LightSheetFadeOut(FadingSheet *sheet);
void LightSheetEnd(FadingSheet *sheet);
void LightSheetDrawSolid(FadingSheet *sheet);
void LightSheetDrawEdges(FadingSheet *sheet);
void LightSheetDrawClear(FadingSheet *sheet);

/*
 * @routine 8A0BB494 LightSheetSetUp
 * WHAT IT DOES: Sets up the sheet of light.
 * HOW: Loads its files; its picture runs 8 a frame along x. It starts unseen.
 * Entry: the sheet, its place set. Exit: nothing.
 */
void LightSheetSetUp(FadingSheet *sheet) {
    sheet->body.shapes = CourseLoadPlainFile(8);
    sheet->body.pictures = CourseLoadThirdFile(8);
    sheet->body.more_pictures = 0;
    sheet->sheet = CourseLoadSecondFile(8);
    sheet->body.model = &light_sheet_lists;
    sheet->number = 0;
    sheet->speed_x = 8;
    sheet->speed_y = 0;
    sheet->picture_x = 0;
    sheet->picture_y = 0;
    sheet->alpha = 0;
    TaskSetEnd(LightSheetEnd);
    TaskSetStep(LightSheetFadeIn);
}

/*
 * @routine 8A0BB51C LightSheetShow
 * WHAT IT DOES: Moves the sheet's picture on and draws the sheet in the four views.
 * HOW: Each list the model has goes to the drawing list of its kind.
 * Entry: the sheet. Exit: nothing.
 */
void LightSheetShow(FadingSheet *sheet) {
    s32 i;

    sheet->picture_x += sheet->speed_x;
    sheet->picture_y += sheet->speed_y;
    sheet->picture_x &= 0xFF;
    sheet->picture_y &= 0xFF;
    sheet->body.matrix = 0;
    for (i = 0; i < 4; i++) {
        if (sheet->body.model->solid != NULL) {
            DrawAdd(i, 1, LightSheetDrawSolid, sheet);
        }
        if (sheet->body.model->edges != NULL) {
            DrawAdd(i, 3, LightSheetDrawEdges, sheet);
        }
        if (sheet->body.model->clear != NULL) {
            DrawAdd(i, 5, LightSheetDrawClear, sheet);
        }
    }
}

/*
 * @routine 8A0BB5FC LightSheetFadeIn
 * WHAT IT DOES: Fades the sheet in.
 * HOW: 0x10 a frame up to 0xC0, then it stays for 64 frames.
 * Entry: the sheet. Exit: nothing.
 */
void LightSheetFadeIn(FadingSheet *sheet) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        sheet->alpha += 0x10;
    }
    if (sheet->alpha == 0xC0) {
        TaskSetStep(LightSheetStay);
        sheet->wait = 64;
    }
    LightSheetShow(sheet);
}

/*
 * @routine 8A0BB664 LightSheetStay
 * WHAT IT DOES: Keeps the sheet for its time.
 * HOW: Counts down, then lets it fade.
 * Entry: the sheet. Exit: nothing.
 */
void LightSheetStay(FadingSheet *sheet) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        sheet->wait--;
    }
    if (sheet->wait == 0) {
        TaskSetStep(LightSheetFadeOut);
    }
    LightSheetShow(sheet);
}

/*
 * @routine 8A0BB6C0 LightSheetFadeOut
 * WHAT IT DOES: Fades the sheet out and ends it.
 * HOW: 0x10 a frame down to 0.
 * Entry: the sheet. Exit: nothing.
 */
void LightSheetFadeOut(FadingSheet *sheet) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        sheet->alpha -= 0x10;
    }
    if (sheet->alpha == 0) {
        TaskEnd();
    }
    LightSheetShow(sheet);
}

/*
 * @routine 8A0BB718 LightSheetEnd
 * WHAT IT DOES: Ends the sheet.
 * HOW: Gives its three files back.
 * Entry: the sheet. Exit: nothing.
 */
void LightSheetEnd(FadingSheet *sheet) {
    sheet->body.shapes = BlockFree(sheet->body.shapes);
    sheet->body.pictures = BlockFree(sheet->body.pictures);
    sheet->sheet = BlockFree(sheet->sheet);
}

/*
 * @routine 8A0BB75C LightSheetPictureLoad
 * WHAT IT DOES: Loads the sheet's picture where it has run to, and its strength.
 * HOW: The picture repeats by its sides, which are powers of 2 and are found by counting their low zero bits. The tile's size is set twice, the second time with the way it has run.
 * Entry: the sheet. Exit: nothing.
 */
void LightSheetPictureLoad(FadingSheet *sheet) {
    Picture picture;
    s32 bits;
    s32 mask_x;
    s32 mask_y;

    gDPPipeSync(draw_list_end++);
    gDPSetTextureLUT(draw_list_end++, G_TT_RGBA16);
    drawn_last = -1;
    SheetFindPicture(sheet->sheet, sheet->number, &picture);
    bits = picture.width;
    for (mask_x = 0; mask_x < 16; mask_x++) {
        if (bits & 1) {
            break;
        }
        bits >>= 1;
    }
    bits = picture.height;
    for (mask_y = 0; mask_y < 16; mask_y++) {
        if (bits & 1) {
            break;
        }
        bits >>= 1;
    }
    gDPLoadTextureBlock_4b(draw_list_end++, picture.dots, G_IM_FMT_CI, picture.width, picture.height, 0, G_TX_WRAP, G_TX_WRAP, mask_x, mask_y, 0, 0);
    gDPSetTileSize(draw_list_end++, G_TX_RENDERTILE, sheet->picture_x, sheet->picture_y, (picture.width + sheet->picture_x - 1) << 2, (picture.height + sheet->picture_y - 1) << 2);
    gDPLoadTLUT_pal16(draw_list_end++, 0, picture.palette);
    gDPSetEnvColor(draw_list_end++, 0xFF, 0xFF, 0xFF, sheet->alpha);
}

/*
 * @routine 8A0BBB0C LightSheetDrawSolid
 * WHAT IT DOES: Draws the solid part of the sheet.
 * HOW: Loads its picture, then draws the model's list in that way.
 * Entry: the sheet. Exit: nothing.
 */
void LightSheetDrawSolid(FadingSheet *sheet) {
    LightSheetPictureLoad(sheet);
    FullModelDrawFirst(&sheet->body);
}

/*
 * @routine 8A0BBB38 LightSheetDrawEdges
 * WHAT IT DOES: Draws the edges of the sheet.
 * HOW: Loads its picture, then draws the model's list in that way.
 * Entry: the sheet. Exit: nothing.
 */
void LightSheetDrawEdges(FadingSheet *sheet) {
    LightSheetPictureLoad(sheet);
    FullModelDrawSecond(&sheet->body);
}

/*
 * @routine 8A0BBB64 LightSheetDrawClear
 * WHAT IT DOES: Draws the see-through part of the sheet.
 * HOW: Loads its picture, then draws the model's list in that way.
 * Entry: the sheet. Exit: nothing.
 */
void LightSheetDrawClear(FadingSheet *sheet) {
    LightSheetPictureLoad(sheet);
    FullModelDrawThird(&sheet->body);
}

/*
 * @routine 8A0BBB90 LightSheetMake
 * WHAT IT DOES: Makes a sheet of light at one of the two gates.
 * HOW: The gates' places are written here.
 * Entry: the gate, 0 or another number for the second. Exit: nothing.
 */
void LightSheetMake(s16 gate) {
    FadingSheet *sheet;

    sheet = TaskStart(LightSheetSetUp, 0, 0, 0xD2);
    if (sheet != NULL) {
        if (gate == 0) {
            TurnY(&sheet->body.place, 0x98A);
            sheet->body.place.t.x = 0x130F588E;
            sheet->body.place.t.y = 0x03930000;
            sheet->body.place.t.z = 0x0DB72F2C;
        } else {
            TurnY(&sheet->body.place, 0);
            sheet->body.place.t.x = 0;
            sheet->body.place.t.y = 0x30000000;
            sheet->body.place.t.z = 0x30458CB2;
        }
    }
}
