/* The flat pictures that stand along a course: trees, signs, onlookers. Some
 * move, some are in a rider's way. */
#include "course_things.h"

typedef struct PictureBoards {
    /* 0x00 */ Mtx *matrices;               /* one for each board */
    /* 0x0C */ const SpriteSheet *pictures;
    /* 0x10 */ const PictureBoardsFile *file;
    /* 0x14 */ s16 course;
    /* 0x16 */ s16 set;
    /* 0x1C */ u32 clock;
} PictureBoards;
TASK_FITS(PictureBoards);

extern PackedFile picture_board_files[];
extern Gfx picture_setup[];     /* set up for flat pictures */

/* what a board's bulk stands for: how wide and high it pushes riders away */
static const struct {
    s32 radius;
    s32 height;
} board_bulks[] = {
    { 0, 0 }, { 0x100000, 0xC00000 }, { 0x100000, 0x680000 }, { 0x140000, 0x300000 }, { 0x120000, 0xC00000 }
};

/*
 * @routine 800459A4 PictureBoardsLoad
 * WHAT IT DOES: Loads a set of picture boards.
 * HOW: The pictures belong to the course; the lists of boards stand in a table.
 * Entry: the task, its course and set filled in. Exit: nothing.
 */
void PictureBoardsLoad(PictureBoards *o) {
    o->pictures = CourseLoadSecondFile(o->course);
    o->file = LoadPacked(picture_board_files[o->set].file);
    o->matrices = NULL;
    TaskSetEnd(PictureBoardsFree);
    TaskSetStep(PictureBoardsSetOut);
}

/*
 * @routine 80045A28 PictureBoardsSetOut
 * WHAT IT DOES: Sets out the picture boards.
 * HOW: Makes a matrix for each place.
 * Entry: the task. Exit: nothing.
 */
void PictureBoardsSetOut(PictureBoards *o) {
    s32 i;

    o->matrices = TaskGetBlock(o->file->count * sizeof(Mtx));
    for (i = 0; i < o->file->count; i++) {
        unturned_place.t = o->file->places[i].at;
        MatrixFromXform(&unturned_place, &o->matrices[i]);
    }
    TaskSetStep(PictureBoardsRun);
}

/*
 * @routine 80045B3C PictureBoardsRun
 * WHAT IT DOES: Keeps the riders out of the picture boards and has them drawn.
 * HOW: The list has those that push first; the first one with no bulk ends that part.
 * Entry: the task. Exit: nothing.
 */
void PictureBoardsRun(PictureBoards *o) {
    const PictureBoardPlace *board;
    Vec3i at;
    s32 i;

    if (TickWhole()) {
        o->clock = (o->clock + 1) & 0x7FFFFFFF;
    }
    for (i = 0; i < o->file->count; i++) {
        board = &o->file->places[i];
        if (board->bulk == 0) {
            break;
        }
        if (board->bulk <= 4) {
            at = board->at;
            TouchHitByPost(&at, board_bulks[board->bulk].radius, board_bulks[board->bulk].height);
        }
    }
    for (i = 0; i < VIEWS; i++) {
        DrawAdd(i, 4, PictureBoardsDraw, o);
    }
}

/*
 * @routine 80045C84 PictureBoardsFree
 * WHAT IT DOES: Gives back the memory of the picture boards.
 * HOW: Frees the matrices, the pictures and the list.
 * Entry: the task. Exit: nothing.
 */
void PictureBoardsFree(PictureBoards *o) {
    o->matrices = BlockFree(o->matrices);
    o->pictures = BlockFree(o->pictures);
    o->file = BlockFree(o->file);
}

/*
 * @routine 80045CC8 PictureBoardsDraw
 * WHAT IT DOES: Draws the picture boards one view can see.
 * HOW: A moving one goes to its next picture every 8 steps. Picture and shape are taken over from the board
 *   before when the picture is the same, so a different shape would be missed there.
 * Entry: the task. Exit: nothing.
 */
void PictureBoardsDraw(PictureBoards *o) {
    const PictureBoardPlace *board;
    FoundPicture image;
    s32 last;
    s32 picture;
    s32 shape;
    s32 i;

    last = -1;
    shape = 0;
    gSPDisplayList(draw_list_end++, picture_setup);
    drawn_last = -1;
    for (i = 0; i < o->file->count; i++) {
        board = &o->file->places[i];
        if (PlaceTooFar(&board->at) == 0) {
            picture = board->picture;
            if (board->frames != 0) {
                picture += (o->clock >> 3) % board->frames;
            }
            if (picture != last) {
                last = picture;
                if (picture & 0x100) {
                    SheetFindPicture(o->pictures, picture & 0xFF, &image);
                    gDPLoadTextureBlock_8b(draw_list_end++, image.image, G_IM_FMT_CI, image.width, image.height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
                    gDPLoadTLUT_pal256(draw_list_end++, image.palette);
                } else {
                    SheetFindPicture(o->pictures, picture, &image);
                    gDPLoadTextureBlock_4b(draw_list_end++, image.image, G_IM_FMT_CI, image.width, image.height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
                    gDPLoadTLUT_pal16(draw_list_end++, 0, image.palette);
                }
                shape = board->shape * 4;
            }
            gSPMatrixOf(draw_list_end++, &o->matrices[i], G_MTX_LOAD, &o->matrices[i], 0);
            gSPMatrixFacing(draw_list_end++);
            gSPVertex(draw_list_end++, &o->file->corners[shape], 4, 0);
            gSP2Triangles(draw_list_end++, 0, 3, 2, 2, 1, 0);
        }
    }
}

/*
 * @routine 80046244 PictureBoardsMake
 * WHAT IT DOES: Puts a set of picture boards on the course.
 * HOW: Makes their task.
 * Entry: the course, whose pictures they use, and the set. Exit: nothing.
 */
void PictureBoardsMake(s32 course, s32 set) {
    PictureBoards *o;

    o = TaskStart(PictureBoardsLoad, 0, 0, 0xD3);
    if (o != NULL) {
        o->course = course;
        o->set = set;
    }
}
