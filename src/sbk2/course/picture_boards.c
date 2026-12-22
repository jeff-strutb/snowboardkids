/* The flat pictures that stand along a course: trees, signs, onlookers. Some
 * move, some are in a rider's way. */
#include "sbk2.h"

typedef struct PictureBoard {
    /* 0x00 */ s16 picture;  /* below 0 ends the list; from 0x100 on it has 256 colors */
    /* 0x02 */ u16 frames;   /* how many pictures it runs through, 0 for a still one */
    /* 0x04 */ u16 shape;    /* which four corners */
    /* 0x06 */ u16 bulk;     /* 1 to 4: how wide and high it pushes riders away, 0 ends those that do */
    /* 0x08 */ Vec3i at;
} PictureBoard; /* 0x14 */

typedef struct Image {
    void *image;
    void *palette;
    u16 width;
    u16 height;
} Image; /* 0xC */

/* a list in the cartridge: where it starts and ends, and its size when unpacked */
typedef struct PackedFile {
    s32 start;
    s32 end;
    s32 size;
} PackedFile;

typedef struct PictureBoardFile {
    s32 corners; /* offsets from the file's start */
    s32 boards;
} PictureBoardFile;

typedef struct PictureBoards {
    /* 0x00 */ Mtx *mtx;
    /* 0x04 */ Vtx *corners;
    /* 0x08 */ PictureBoard *boards;
    /* 0x0C */ void *pictures;
    /* 0x10 */ PictureBoardFile *file;
    /* 0x14 */ s16 course;
    /* 0x16 */ s16 set;
    /* 0x18 */ s16 count;
    /* 0x1C */ u32 clock;
} PictureBoards;

extern PackedFile picture_board_files[];
extern Xform unturned_place;     /* not turned, to be moved to a place */
extern Gfx picture_setup[];     /* set up for flat pictures */
extern Gfx *draw_list_end;      /* where the display list goes on */
extern Mtx *view_turn_matrix;      /* turns flat things to the view */
extern s16 drawn_last;       /* the last picture loaded */

/* a whole picture of 8 bits a dot */
#define TXL2WORDS_8b(w)     MAX(1, (w) / 8)
#define CALC_DXT_8b(w)      (((1 << 11) + TXL2WORDS_8b(w) - 1) / TXL2WORDS_8b(w))
#define gDPLoadTextureBlock_8b(pkt, timg, fmt, width, height, pal, cms, cmt, masks, maskt, shifts, shiftt) \
{                                                                       \
    gDPSetTextureImage(pkt, fmt, G_IM_SIZ_16b, 1, timg);                \
    gDPSetTile(pkt, fmt, G_IM_SIZ_16b, 0, 0, G_TX_LOADTILE, 0, cmt, maskt, shiftt, cms, masks, shifts); \
    gDPLoadSync(pkt);                                                   \
    gDPLoadBlock(pkt, G_TX_LOADTILE, 0, 0, (((width) * (height) + 1) >> 1) - 1, CALC_DXT_8b(width)); \
    gDPPipeSync(pkt);                                                   \
    gDPSetTile(pkt, fmt, G_IM_SIZ_8b, (((width) + 7) >> 3), 0, G_TX_RENDERTILE, pal, cmt, maskt, shiftt, cms, masks, shifts); \
    gDPSetTileSize(pkt, G_TX_RENDERTILE, 0, 0, ((width) - 1) << 2, ((height) - 1) << 2); \
}

/* a board by its number; the number comes first in the sum, as in the original */
#define BOARD_AT(list, i) ((PictureBoard *)((i) * sizeof(PictureBoard) + (u32)(list)))

void *TaskStart();
void TaskSetStep();
void TaskSetEnd();
void *CourseLoadSecondFile(s32 course);
void TouchHitByPost(Vec3i *at, s32 radius, s32 height);
void MatrixFromXform(Xform *from, Mtx *to);
void DrawAdd(u16 view, s32 list, void (*draw)(), void *o);
void SheetFindPicture(void *bank, u16 index, Image *found);
s32 PlaceTooFar(Vec3i *at);
void PictureBoardsSetOut(PictureBoards *o);
void PictureBoardsRun(PictureBoards *o);
void PictureBoardsFree(PictureBoards *o);
void PictureBoardsDraw(PictureBoards *o);

/*
 * @routine 800459A4 PictureBoardsLoad
 * WHAT IT DOES: Starts the loading of a set of picture boards.
 * HOW: The pictures belong to the course; the list is packed in the cartridge and stands in a table.
 * Entry: the task, its course and set filled in. Exit: nothing.
 */
void PictureBoardsLoad(PictureBoards *o) {
    o->pictures = CourseLoadSecondFile(o->course);
    o->file = LoadPacked(picture_board_files[o->set].start, picture_board_files[o->set].end, picture_board_files[o->set].size);
    o->mtx = NULL;
    TaskSetEnd(PictureBoardsFree);
    TaskSetStep(PictureBoardsSetOut);
}

/*
 * @routine 80045A28 PictureBoardsSetOut
 * WHAT IT DOES: Sets out the picture boards once their list is loaded.
 * HOW: Counts it and makes a matrix for each place.
 * Entry: the task. Exit: nothing.
 */
void PictureBoardsSetOut(PictureBoards *o) {
    s32 i;

    o->corners = (Vtx *)((u8 *)o->file + o->file->corners);
    o->boards = (PictureBoard *)((u8 *)o->file + o->file->boards);
    o->count = 0;
    while (o->boards[o->count].picture >= 0) {
        o->count++;
    }
    o->mtx = TaskGetBlock(o->count * sizeof(Mtx));
    for (i = 0; i < o->count; i++) {
        unturned_place.t = BOARD_AT(o->boards, i)->at;
        MatrixFromXform(&unturned_place, &o->mtx[i]);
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
    s32 i;

    o->clock = (o->clock + 1) & 0x7FFFFFFF;
    for (i = 0; i < o->count; i++) {
        if (o->boards[i].bulk == 0) {
            break;
        }
        if (o->boards[i].bulk == 1) {
            TouchHitByPost(&o->boards[i].at, 0x100000, 0xC00000);
        }
        if (o->boards[i].bulk == 2) {
            TouchHitByPost(&o->boards[i].at, 0x100000, 0x680000);
        }
        if (o->boards[i].bulk == 3) {
            TouchHitByPost(&o->boards[i].at, 0x140000, 0x300000);
        }
        if (o->boards[i].bulk == 4) {
            TouchHitByPost(&o->boards[i].at, 0x120000, 0xC00000);
        }
    }
    for (i = 0; i < 4; i++) {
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
    o->mtx = BlockFree(o->mtx);
    o->pictures = BlockFree(o->pictures);
    o->file = BlockFree(o->file);
}

/*
 * @routine 80045CC8 PictureBoardsDraw
 * WHAT IT DOES: Draws the picture boards one view can see.
 * HOW: A moving one goes to its next picture every 8 frames. Picture and shape are taken over from the board
 *   before when the picture is the same, so a different shape would be missed there.
 * Entry: the task. Exit: nothing.
 */
void PictureBoardsDraw(PictureBoards *o) {
    Image image;
    s32 last;
    s32 picture;
    s32 shape;
    s32 i;

    last = -1;
    gSPDisplayList(draw_list_end++, picture_setup);
    drawn_last = -1;
    for (i = 0; i < o->count; i++) {
        if (PlaceTooFar(&o->boards[i].at) == 0) {
            picture = o->boards[i].picture;
            if (o->boards[i].frames != 0) {
                picture += (o->clock >> 3) % o->boards[i].frames;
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
                shape = o->boards[i].shape * 4;
            }
            gSPMatrix(draw_list_end++, &o->mtx[i], G_MTX_LOAD);
            gSPMatrix(draw_list_end++, view_turn_matrix, G_MTX_MUL);
            gSPVertex(draw_list_end++, &o->corners[shape], 4, 0);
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
