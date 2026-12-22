/* Pictures that stand in the course: four corners with a picture of 16 colours on them. One that is too far
 * from the eye is left out. */
#include "sbk2.h"

enum { LAYER_PICTURES = 4, LAYER_FADED = 6 };
enum { BY_BLOCK = 0, BY_ROW = 1 };

extern Gfx picture_setup[];   /* sets up for pictures */
extern Gfx faded_picture_setup[];   /* sets up for pictures that fade */

/*
 * WHAT IT DOES: Draws the four corners of a picture.
 * HOW: Sets the drawing up, binds the picture, and has its matrix turned by the view's own turn.
 * Entry: whose the matrix is; the corners, the picture, its palette and size, its matrix; BY_ROW
 *   takes the column and the row after it too; DRAWN_FADED_PICTURES to let through what is
 *   behind it by its alpha, else DRAWN_PICTURES. Exit: drawn_last.
 */
static void CornersDraw(const void *owner, const Vtx *corners, const SbkImage *image, const SbkPalette *palette, s32 width, s32 height, Mtx *matrix, s32 by_row, s32 setup, u8 alpha) {
    if (drawn_last != setup) {
        drawn_last = setup;
        gSPDisplayList(draw_list_end++, setup == DRAWN_PICTURES ? picture_setup : faded_picture_setup);
    }
    gDPLoadTextureBlock_4b(draw_list_end++, image, G_IM_FMT_CI, width + by_row, height + by_row, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
    gDPLoadTLUT_pal16(draw_list_end++, 0, palette);
    if (setup == DRAWN_FADED_PICTURES) {
        gDPSetEnvColor(draw_list_end++, 0xFF, 0xFF, 0xFF, alpha);
    }
    gSPMatrixOf(draw_list_end++, matrix, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW, DrawOwner(owner), 0);
    gSPMatrixFacing(draw_list_end++);
    gSPVertex(draw_list_end++, corners, 4, 0);
    gSP2Triangles(draw_list_end++, 0, 3, 2, 2, 1, 0);
}

/*
 * WHAT IT DOES: Makes the matrix of a picture without a turn, if this view is the first to draw it.
 * Entry: the picture, 1 for a quarter of the size. Exit: 0 when it is too far away or there is no
 *   memory.
 */
static s32 PictureMatrixMake(WorldPicture *picture, s32 small) {
    if (PlaceTooFar(&picture->at)) {
        return 0;
    }
    if (picture->matrix == NULL) {
        picture->matrix = PictureAlloc(sizeof(Mtx));
        if (picture->matrix == NULL) {
            return 0;
        }
        unturned_place.t = picture->at;
        if (small) {
            MatrixFromXformSmall(&unturned_place, picture->matrix);
        } else {
            MatrixFromXform(&unturned_place, picture->matrix);
        }
    }
    return 1;
}

/*
 * @routine 80065DD8 WorldPictureDraw
 * WHAT IT DOES: Draws a picture that faces the viewer.
 * HOW: Makes its matrix once a tick, turned by the view's own turn.
 * Entry: the picture. Exit: draw_list_end moves on; drawn_last says what is set now.
 */
void WorldPictureDraw(WorldPicture *picture) {
    if (PictureMatrixMake(picture, 0)) {
        CornersDraw(picture, picture->corners, picture->image, picture->palette, picture->width, picture->height,
                    picture->matrix, BY_BLOCK, DRAWN_PICTURES, picture->alpha);
    }
}

/*
 * @routine 80066444 WorldPictureShow
 * WHAT IT DOES: Asks for a picture that faces the viewer to be drawn in a view.
 * HOW: Forgets its matrix and asks for the draw in its layer.
 * Entry: the view, the picture. Exit: nothing.
 */
void WorldPictureShow(u16 view, WorldPicture *picture) {
    picture->matrix = NULL;
    DrawAdd(view, LAYER_PICTURES, WorldPictureDraw, picture);
}

/*
 * @routine 80066474 TurnedPictureDraw
 * WHAT IT DOES: Draws a picture that has a turn of its own as well.
 * HOW: As WorldPictureDraw, with a matrix from the picture's own turn and place.
 * Entry: the picture. Exit: draw_list_end moves on; drawn_last says what is set now.
 */
void TurnedPictureDraw(TurnedPicture *picture) {
    if (PlaceTooFar(&picture->at.t)) {
        return;
    }
    if (picture->matrix == NULL) {
        picture->matrix = PictureAlloc(sizeof(Mtx));
        if (picture->matrix == NULL) {
            return;
        }
        MatrixFromXform(&picture->at, picture->matrix);
    }
    CornersDraw(picture, picture->corners, picture->image, picture->palette, picture->width, picture->height,
                picture->matrix, BY_BLOCK, DRAWN_PICTURES, picture->alpha);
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
 * WHAT IT DOES: Draws a picture that faces the viewer, with the column and the row that follow it in its sheet.
 * HOW: As WorldPictureDraw, but the picture is bound one texel wider and higher.
 * Entry: the picture. Exit: draw_list_end moves on; drawn_last says what is set now.
 */
void WidePictureDraw(WorldPicture *picture) {
    if (PictureMatrixMake(picture, 0)) {
        CornersDraw(picture, picture->corners, picture->image, picture->palette, picture->width, picture->height,
                    picture->matrix, BY_ROW, DRAWN_PICTURES, picture->alpha);
    }
}

/*
 * @routine 800670A4 WidePictureShow
 * WHAT IT DOES: Asks for a picture that is bound one texel wider and higher to be drawn in a view.
 * HOW: Forgets its matrix and asks for the draw in its layer.
 * Entry: the view, the picture. Exit: nothing.
 */
void WidePictureShow(u16 view, WorldPicture *picture) {
    picture->matrix = NULL;
    DrawAdd(view, LAYER_PICTURES, WidePictureDraw, picture);
}

/*
 * @routine 800670D4 FadedPictureDraw
 * WHAT IT DOES: Draws a picture that faces the viewer and lets through what is behind it.
 * HOW: As WorldPictureDraw, with its alpha.
 * Entry: the picture. Exit: draw_list_end moves on; drawn_last says what is set now.
 */
void FadedPictureDraw(WorldPicture *picture) {
    if (PictureMatrixMake(picture, 0)) {
        CornersDraw(picture, picture->corners, picture->image, picture->palette, picture->width, picture->height,
                    picture->matrix, BY_BLOCK, DRAWN_FADED_PICTURES, picture->alpha);
    }
}

/*
 * @routine 800677C0 FadedPictureShow
 * WHAT IT DOES: Asks for a picture that can fade to be drawn in a view.
 * HOW: Forgets its matrix and asks for the draw in its layer.
 * Entry: the view, the picture. Exit: nothing.
 */
void FadedPictureShow(u16 view, WorldPicture *picture) {
    picture->matrix = NULL;
    DrawAdd(view, LAYER_FADED, FadedPictureDraw, picture);
}

/*
 * @routine 800677F0 SmallFadedPictureDraw
 * WHAT IT DOES: Draws a picture that can fade, at a quarter of the size.
 * HOW: As FadedPictureDraw, with the matrix of MatrixFromXformSmall.
 * Entry: the picture. Exit: draw_list_end moves on; drawn_last says what is set now.
 */
void SmallFadedPictureDraw(WorldPicture *picture) {
    if (PictureMatrixMake(picture, 1)) {
        CornersDraw(picture, picture->corners, picture->image, picture->palette, picture->width, picture->height,
                    picture->matrix, BY_BLOCK, DRAWN_FADED_PICTURES, picture->alpha);
    }
}

/*
 * @routine 80067EDC SmallFadedPictureShow
 * WHAT IT DOES: Asks for a picture that can fade to be drawn in a view at a quarter of the size.
 * HOW: Forgets its matrix and asks for the draw in its layer.
 * Entry: the view, the picture. Exit: nothing.
 */
void SmallFadedPictureShow(u16 view, WorldPicture *picture) {
    picture->matrix = NULL;
    DrawAdd(view, LAYER_FADED, SmallFadedPictureDraw, picture);
}

/*
 * @routine 80067F0C WorldPictureSetFrame
 * WHAT IT DOES: Gives a picture of the course a frame of a sheet.
 * HOW: Looks it up and copies where it lies and its size.
 * Entry: the picture, the sheet, the frame. Exit: the picture's image, palette and size.
 */
void WorldPictureSetFrame(WorldPicture *picture, const SpriteSheet *sheet, u16 frame) {
    FoundPicture found;

    SheetFindPicture(sheet, frame, &found);
    picture->image = found.image;
    picture->palette = found.palette;
    picture->width = found.width;
    picture->height = found.height;
}

/*
 * @routine 80067F5C WorldPictureSetFrameColours
 * WHAT IT DOES: Gives a picture of the course a frame of a sheet in the colours of a palette of choice.
 * HOW: As WorldPictureSetFrame, with the palette's number in place of the frame's own.
 * Entry: the picture, the sheet, the frame, the palette. Exit: the picture's image, palette and size.
 */
void WorldPictureSetFrameColours(WorldPicture *picture, const SpriteSheet *sheet, u16 frame, u8 palette) {
    FoundPicture found;

    SheetFindRecolored(sheet, frame, palette, &found);
    picture->image = found.image;
    picture->palette = found.palette;
    picture->width = found.width;
    picture->height = found.height;
}
