/* Pictures that stand in the course: four corners with a picture of 16 colours on them. One that is too far
 * from the eye is left out, and one whose picture is loaded already is not loaded again. */
#include "sbk2.h"

enum { DRAWING_PICTURES = 6, DRAWING_FADED_PICTURES = 7 }; /* drawn_last */
enum { LAYER_PICTURES = 4, LAYER_FADED = 6 };

#define FAR_AWAY 0xFEA0000 /* as far as 16.16 matrices of a view reach */
#define NEAR(a, b) ((a) - (b) >= -FAR_AWAY && (a) - (b) <= FAR_AWAY)

/* a picture that is not turned */
typedef struct Picture {
    /* 0x00 */ Vtx *corners;
    /* 0x04 */ Vec3i at;
    /* 0x10 */ void *texels;
    /* 0x14 */ void *palette;
    /* 0x18 */ u8 width;
    /* 0x19 */ u8 height;
    /* 0x1A */ u8 alpha;
    /* 0x1B */ u8 pad1B;
    /* 0x1C */ Mtx *matrix;    /* made in the frame it is drawn in */
} Picture; /* 0x20 */

/* one that is */
typedef struct TurnedPicture {
    /* 0x00 */ Vtx *corners;
    /* 0x04 */ Xform at;
    /* 0x24 */ void *texels;
    /* 0x28 */ void *palette;
    /* 0x2C */ u8 width;
    /* 0x2D */ u8 height;
    /* 0x2E */ u8 alpha;
    /* 0x2F */ u8 pad2F;
    /* 0x30 */ Mtx *matrix;
} TurnedPicture; /* 0x34 */

/* a picture of a sheet */
typedef struct SheetPicture {
    /* 0x0 */ void *texels;
    /* 0x4 */ void *palette;
    /* 0x8 */ u16 width;
    /* 0xA */ u16 height;
} SheetPicture;

/* a view of the frame */
typedef struct View {
    /* 0x000 */ u8 pad000[0x120];
    /* 0x120 */ Xform eye;
} View;

extern Gfx picture_setup[];   /* sets up for pictures */
extern Gfx faded_picture_setup[];   /* sets up for pictures that fade */
extern Xform unturned_place;   /* no turn; the move is set as needed */
extern void *picture_loaded;   /* the picture loaded last */
extern void *picture_palette_loaded;   /* its palette */
extern u8 picture_alpha_set;      /* the alpha set last */
extern Gfx *draw_list_end;    /* the end of the display list being built */
extern Mtx *view_turn_matrix;    /* the view's turn */
extern s16 drawn_last;     /* what the last things drawn were */
extern View *view_now;   /* the view being drawn */

void SheetFindPicture(void *sheet, u16 frame, SheetPicture *out);
void SheetFindRecolored(void *sheet, u16 frame, u8 palette, SheetPicture *out);
void MatrixFromXform(Xform *from, Mtx *to);
void MatrixFromXformSmall(Xform *from, Mtx *to);
void *PictureAlloc(s32 size);
void DrawAdd(u16 view, u8 layer, void *draw, void *arg);

/*
 * @routine 80065DD8 WorldPictureDraw
 * WHAT IT DOES: Draws a picture that faces the viewer.
 * HOW: Makes its matrix once a frame, turned by the view's own turn. Loads picture and palette only when others are loaded.
 * Entry: the picture. Exit: draw_list_end moves on; drawn_last, picture_loaded and picture_palette_loaded say what is set now.
 */
void WorldPictureDraw(Picture *picture) {
    if (NEAR(view_now->eye.t.x, picture->at.x) && NEAR(view_now->eye.t.z, picture->at.z) && NEAR(view_now->eye.t.y, picture->at.y)) {
        if (picture->matrix == NULL) {
            picture->matrix = PictureAlloc(sizeof(Mtx));
            if (picture->matrix == NULL) {
                return;
            }
            unturned_place.t = picture->at;
            MatrixFromXform(&unturned_place, picture->matrix);
        }
        if (drawn_last != DRAWING_PICTURES) {
            drawn_last = DRAWING_PICTURES;
            gSPDisplayList(draw_list_end++, picture_setup);
            gDPLoadTextureBlock_4b(draw_list_end++, picture->texels, G_IM_FMT_CI, picture->width, picture->height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
            gDPLoadTLUT_pal16(draw_list_end++, 0, picture->palette);
            picture_loaded = picture->texels;
            picture_palette_loaded = picture->palette;
        } else {
            if (picture_loaded != picture->texels) {
                gDPLoadTextureBlock_4b(draw_list_end++, picture->texels, G_IM_FMT_CI, picture->width, picture->height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
                picture_loaded = picture->texels;
            }
            if (picture_palette_loaded != picture->palette) {
                gDPLoadTLUT_pal16(draw_list_end++, 0, picture->palette);
                picture_palette_loaded = picture->palette;
            }
        }
        gSPMatrix(draw_list_end++, picture->matrix, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        gSPMatrix(draw_list_end++, view_turn_matrix, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);
        gSPVertex(draw_list_end++, picture->corners, 4, 0);
        gSP2Triangles(draw_list_end++, 0, 3, 2, 2, 1, 0);
    }
}

/*
 * @routine 80066444 WorldPictureShow
 * WHAT IT DOES: Asks for a picture that faces the viewer to be drawn in a view.
 * HOW: Forgets its matrix and asks for the draw in its layer.
 * Entry: the view, the picture. Exit: nothing.
 */
void WorldPictureShow(u16 view, Picture *picture) {
    picture->matrix = NULL;
    DrawAdd(view, LAYER_PICTURES, WorldPictureDraw, picture);
}

/*
 * @routine 80066474 TurnedPictureDraw
 * WHAT IT DOES: Draws a picture that has a turn of its own as well.
 * HOW: As WorldPictureDraw, with a matrix from the picture's own turn and place.
 * Entry: the picture. Exit: draw_list_end moves on; drawn_last, picture_loaded and picture_palette_loaded say what is set now.
 */
void TurnedPictureDraw(TurnedPicture *picture) {
    if (NEAR(view_now->eye.t.x, picture->at.t.x) && NEAR(view_now->eye.t.z, picture->at.t.z) && NEAR(view_now->eye.t.y, picture->at.t.y)) {
        if (picture->matrix == NULL) {
            picture->matrix = PictureAlloc(sizeof(Mtx));
            if (picture->matrix == NULL) {
                return;
            }
            MatrixFromXform(&picture->at, picture->matrix);
        }
        if (drawn_last != DRAWING_PICTURES) {
            drawn_last = DRAWING_PICTURES;
            gSPDisplayList(draw_list_end++, picture_setup);
            gDPLoadTextureBlock_4b(draw_list_end++, picture->texels, G_IM_FMT_CI, picture->width, picture->height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
            gDPLoadTLUT_pal16(draw_list_end++, 0, picture->palette);
            picture_loaded = picture->texels;
            picture_palette_loaded = picture->palette;
        } else {
            if (picture_loaded != picture->texels) {
                gDPLoadTextureBlock_4b(draw_list_end++, picture->texels, G_IM_FMT_CI, picture->width, picture->height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
                picture_loaded = picture->texels;
            }
            if (picture_palette_loaded != picture->palette) {
                gDPLoadTLUT_pal16(draw_list_end++, 0, picture->palette);
                picture_palette_loaded = picture->palette;
            }
        }
        gSPMatrix(draw_list_end++, picture->matrix, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        gSPMatrix(draw_list_end++, view_turn_matrix, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);
        gSPVertex(draw_list_end++, picture->corners, 4, 0);
        gSP2Triangles(draw_list_end++, 0, 3, 2, 2, 1, 0);
    }
}

/*
 * @routine 80066AC0 TurnedPictureShow
 * WHAT IT DOES: Asks for a picture with a turn of its own to be drawn in a view.
 * HOW: Forgets its matrix and asks for the draw in its layer.
 * Entry: the view, the picture. Exit: nothing.
 */
void TurnedPictureShow(u16 view, TurnedPicture *picture) {
    picture->matrix = NULL;
    DrawAdd(view, LAYER_PICTURES, TurnedPictureDraw, picture);
}

/*
 * @routine 80066AF0 WidePictureDraw
 * WHAT IT DOES: Draws a picture that faces the viewer, for widths a block load cannot take.
 * HOW: As WorldPictureDraw, but the picture is loaded as a tile, row by row.
 * Entry: the picture. Exit: draw_list_end moves on; drawn_last, picture_loaded and picture_palette_loaded say what is set now.
 */
void WidePictureDraw(Picture *picture) {
    if (NEAR(view_now->eye.t.x, picture->at.x) && NEAR(view_now->eye.t.z, picture->at.z) && NEAR(view_now->eye.t.y, picture->at.y)) {
        if (picture->matrix == NULL) {
            picture->matrix = PictureAlloc(sizeof(Mtx));
            if (picture->matrix == NULL) {
                return;
            }
            unturned_place.t = picture->at;
            MatrixFromXform(&unturned_place, picture->matrix);
        }
        if (drawn_last != DRAWING_PICTURES) {
            drawn_last = DRAWING_PICTURES;
            gSPDisplayList(draw_list_end++, picture_setup);
            gDPLoadTextureTile_4b(draw_list_end++, picture->texels, G_IM_FMT_CI, picture->width, picture->height, 0, 0, picture->width, picture->height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
            gDPLoadTLUT_pal16(draw_list_end++, 0, picture->palette);
            picture_loaded = picture->texels;
            picture_palette_loaded = picture->palette;
        } else {
            if (picture_loaded != picture->texels) {
                gDPLoadTextureTile_4b(draw_list_end++, picture->texels, G_IM_FMT_CI, picture->width, picture->height, 0, 0, picture->width, picture->height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
                picture_loaded = picture->texels;
            }
            if (picture_palette_loaded != picture->palette) {
                gDPLoadTLUT_pal16(draw_list_end++, 0, picture->palette);
                picture_palette_loaded = picture->palette;
            }
        }
        gSPMatrix(draw_list_end++, picture->matrix, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        gSPMatrix(draw_list_end++, view_turn_matrix, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);
        gSPVertex(draw_list_end++, picture->corners, 4, 0);
        gSP2Triangles(draw_list_end++, 0, 3, 2, 2, 1, 0);
    }
}

/*
 * @routine 800670A4 WidePictureShow
 * WHAT IT DOES: Asks for a picture that is loaded row by row to be drawn in a view.
 * HOW: Forgets its matrix and asks for the draw in its layer.
 * Entry: the view, the picture. Exit: nothing.
 */
void WidePictureShow(u16 view, Picture *picture) {
    picture->matrix = NULL;
    DrawAdd(view, LAYER_PICTURES, WidePictureDraw, picture);
}

/*
 * @routine 800670D4 FadedPictureDraw
 * WHAT IT DOES: Draws a picture that faces the viewer and lets through what is behind it.
 * HOW: As WorldPictureDraw, and sets the alpha when another one is set.
 * Entry: the picture. Exit: draw_list_end moves on; drawn_last, picture_loaded and picture_palette_loaded, picture_alpha_set say what is set now.
 */
void FadedPictureDraw(Picture *picture) {
    if (NEAR(view_now->eye.t.x, picture->at.x) && NEAR(view_now->eye.t.z, picture->at.z) && NEAR(view_now->eye.t.y, picture->at.y)) {
        if (picture->matrix == NULL) {
            picture->matrix = PictureAlloc(sizeof(Mtx));
            if (picture->matrix == NULL) {
                return;
            }
            unturned_place.t = picture->at;
            MatrixFromXform(&unturned_place, picture->matrix);
        }
        if (drawn_last != DRAWING_FADED_PICTURES) {
            drawn_last = DRAWING_FADED_PICTURES;
            gSPDisplayList(draw_list_end++, faded_picture_setup);
            gDPLoadTextureBlock_4b(draw_list_end++, picture->texels, G_IM_FMT_CI, picture->width, picture->height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
            gDPLoadTLUT_pal16(draw_list_end++, 0, picture->palette);
            gDPSetEnvColor(draw_list_end++, 0xFF, 0xFF, 0xFF, picture->alpha);
            picture_loaded = picture->texels;
            picture_palette_loaded = picture->palette;
            picture_alpha_set = picture->alpha;
        } else {
            if (picture_loaded != picture->texels) {
                gDPLoadTextureBlock_4b(draw_list_end++, picture->texels, G_IM_FMT_CI, picture->width, picture->height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
                picture_loaded = picture->texels;
            }
            if (picture_palette_loaded != picture->palette) {
                gDPLoadTLUT_pal16(draw_list_end++, 0, picture->palette);
                picture_palette_loaded = picture->palette;
            }
            if (picture->alpha != picture_alpha_set) {
                gDPPipeSync(draw_list_end++);
                gDPSetEnvColor(draw_list_end++, 0xFF, 0xFF, 0xFF, picture->alpha);
                picture_alpha_set = picture->alpha;
            }
        }
        gSPMatrix(draw_list_end++, picture->matrix, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        gSPMatrix(draw_list_end++, view_turn_matrix, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);
        gSPVertex(draw_list_end++, picture->corners, 4, 0);
        gSP2Triangles(draw_list_end++, 0, 3, 2, 2, 1, 0);
    }
}

/*
 * @routine 800677C0 FadedPictureShow
 * WHAT IT DOES: Asks for a picture that can fade to be drawn in a view.
 * HOW: Forgets its matrix and asks for the draw in its layer.
 * Entry: the view, the picture. Exit: nothing.
 */
void FadedPictureShow(u16 view, Picture *picture) {
    picture->matrix = NULL;
    DrawAdd(view, LAYER_FADED, FadedPictureDraw, picture);
}

/*
 * @routine 800677F0 SmallFadedPictureDraw
 * WHAT IT DOES: Draws a picture that can fade, at a quarter of the size.
 * HOW: As FadedPictureDraw, with the matrix of MatrixFromXformSmall.
 * Entry: the picture. Exit: draw_list_end moves on; drawn_last, picture_loaded and picture_palette_loaded, picture_alpha_set say what is set now.
 */
void SmallFadedPictureDraw(Picture *picture) {
    if (NEAR(view_now->eye.t.x, picture->at.x) && NEAR(view_now->eye.t.z, picture->at.z) && NEAR(view_now->eye.t.y, picture->at.y)) {
        if (picture->matrix == NULL) {
            picture->matrix = PictureAlloc(sizeof(Mtx));
            if (picture->matrix == NULL) {
                return;
            }
            unturned_place.t = picture->at;
            MatrixFromXformSmall(&unturned_place, picture->matrix);
        }
        if (drawn_last != DRAWING_FADED_PICTURES) {
            drawn_last = DRAWING_FADED_PICTURES;
            gSPDisplayList(draw_list_end++, faded_picture_setup);
            gDPLoadTextureBlock_4b(draw_list_end++, picture->texels, G_IM_FMT_CI, picture->width, picture->height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
            gDPLoadTLUT_pal16(draw_list_end++, 0, picture->palette);
            gDPSetEnvColor(draw_list_end++, 0xFF, 0xFF, 0xFF, picture->alpha);
            picture_loaded = picture->texels;
            picture_palette_loaded = picture->palette;
            picture_alpha_set = picture->alpha;
        } else {
            if (picture_loaded != picture->texels) {
                gDPLoadTextureBlock_4b(draw_list_end++, picture->texels, G_IM_FMT_CI, picture->width, picture->height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
                picture_loaded = picture->texels;
            }
            if (picture_palette_loaded != picture->palette) {
                gDPLoadTLUT_pal16(draw_list_end++, 0, picture->palette);
                picture_palette_loaded = picture->palette;
            }
            if (picture->alpha != picture_alpha_set) {
                gDPPipeSync(draw_list_end++);
                gDPSetEnvColor(draw_list_end++, 0xFF, 0xFF, 0xFF, picture->alpha);
                picture_alpha_set = picture->alpha;
            }
        }
        gSPMatrix(draw_list_end++, picture->matrix, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        gSPMatrix(draw_list_end++, view_turn_matrix, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);
        gSPVertex(draw_list_end++, picture->corners, 4, 0);
        gSP2Triangles(draw_list_end++, 0, 3, 2, 2, 1, 0);
    }
}

/*
 * @routine 80067EDC SmallFadedPictureShow
 * WHAT IT DOES: Asks for a picture that can fade to be drawn in a view at a quarter of the size.
 * HOW: Forgets its matrix and asks for the draw in its layer.
 * Entry: the view, the picture. Exit: nothing.
 */
void SmallFadedPictureShow(u16 view, Picture *picture) {
    picture->matrix = NULL;
    DrawAdd(view, LAYER_FADED, SmallFadedPictureDraw, picture);
}

/*
 * @routine 80067F0C WorldPictureSetFrame
 * WHAT IT DOES: Gives a picture of the course a frame of a sheet.
 * HOW: Looks it up and copies where it lies and its size.
 * Entry: the picture, the sheet, the frame. Exit: the picture's texels, palette and size.
 */
void WorldPictureSetFrame(Picture *picture, void *sheet, u16 frame) {
    SheetPicture found;

    SheetFindPicture(sheet, frame, &found);
    picture->texels = found.texels;
    picture->palette = found.palette;
    picture->width = found.width;
    picture->height = found.height;
}

/*
 * @routine 80067F5C WorldPictureSetFrameColours
 * WHAT IT DOES: Gives a picture of the course a frame of a sheet in the colours of a palette of choice.
 * HOW: As WorldPictureSetFrame, with the palette's number in place of the frame's own.
 * Entry: the picture, the sheet, the frame, the palette. Exit: the picture's texels, palette and size.
 */
void WorldPictureSetFrameColours(Picture *picture, void *sheet, u16 frame, u8 palette) {
    SheetPicture found;

    SheetFindRecolored(sheet, frame, palette, &found);
    picture->texels = found.texels;
    picture->palette = found.palette;
    picture->width = found.width;
    picture->height = found.height;
}
