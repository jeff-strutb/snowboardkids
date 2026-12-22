/* The blinking boards of a course: flat pictures at fixed places that change
 * between two pictures every four frames. */
#include "sbk.h"

typedef struct {
    s8 image;     /* -1 ends the table */
    u8 pad1[3];
    Vec3i pos;
} Board; /* 0x10 */

typedef struct Boards {
    OBJECT_HEAD(Boards);
    Mtx *mtx;     /* 0x18: one for each board */
} Boards;

extern s16 loaded_blocks[];         /* handles of the loaded files */
extern s16 course;           /* the course */
extern s16 frame_counter;           /* counts frames */
extern Gfx *gfx_next;          /* where the display list goes on */
extern void *scene_draw_list_5;
extern Mtx *billboard_mtx;          /* the view being drawn */
extern Vtx blinking_board_corners[4];
extern u16 blinking_board_pictures[];         /* the first of a board's two pictures */
extern Board *blinking_boards[];      /* a course's boards */
extern Gfx flat_drawing_begin[];
extern Gfx flat_drawing_end[];
extern Mtx mtx_identity;           /* the identity */

void osWritebackDCache(void *vaddr, s32 nbytes);
s32 MemoryTake(s32 size);
void *MemoryAddress(s32 handle);
void SpriteFindSized(void *sheet, u16 image, void **texels, void **palette, s16 *width, s16 *height);
void DrawQueueAdd();
void MatrixSetPlace(Mtx *mtx, Vec3i *pos);
s32 ViewDrawsPoint(Vec3i *pos);
void ObjectSetUpdate();
void BlinkingBoardsUpdate(Boards *o);

/*
 * @routine 80056CA0 BlinkingBoardsDraw
 * WHAT IT DOES: Draws the blinking boards of the course that can be seen.
 * HOW: As the still boards, but the picture is the kind's first or the next one
 *   by bit 2 of the frame count, and all share one set of corners.
 * Entry: the object. Exit: nothing.
 */
void BlinkingBoardsDraw(Boards *o) {
    s32 i;
    Board *board;
    s16 last;
    s16 image;
    void *texels;
    void *palette;
    s16 width;
    s16 height;
    s32 unused[3];

    gSPDisplayList(gfx_next++, flat_drawing_begin);
    board = blinking_boards[course];
    last = -1;
    for (i = 0; board->image != -1; board++, i++) {
        if (ViewDrawsPoint(&board->pos) != 0) {
            image = blinking_board_pictures[board->image] + (frame_counter & 4) / 4;
            if (image != last) {
                last = image;
                SpriteFindSized(MemoryAddress(loaded_blocks[0x1C]), image, &texels, &palette, &width, &height);
                gDPLoadTextureBlock_4b(gfx_next++, texels, G_IM_FMT_CI, width, height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
                gDPLoadTLUT_pal16(gfx_next++, 0, palette);
            }
            gSPMatrix(gfx_next++, &o->mtx[i], G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
            gSPMatrix(gfx_next++, billboard_mtx, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);
            gSPVertex(gfx_next++, blinking_board_corners, 4, 0);
            gSP2Triangles(gfx_next++, 3, 2, 1, 3, 1, 0);
        }
    }
    gSPDisplayList(gfx_next++, flat_drawing_end);
}

/*
 * @routine 8005711C BlinkingBoardsUpdate
 * WHAT IT DOES: Has the blinking boards drawn, every frame.
 * HOW: Puts BlinkingBoardsDraw on the draw list scene_draw_list_5.
 * Entry: the object. Exit: nothing.
 */
void BlinkingBoardsUpdate(Boards *o) {
    DrawQueueAdd(&scene_draw_list_5, BlinkingBoardsDraw, o);
}

/*
 * @routine 8005714C BlinkingBoardsInit
 * WHAT IT DOES: Sets up the blinking boards of a course.
 * HOW: Counts the course's table up to its -1, takes memory for a matrix each
 *   and keeps its handle in loaded_blocks, then makes every matrix the identity
 *   moved to the board's place. A course without any still gets the object.
 * Entry: the object. Exit: nothing.
 */
void BlinkingBoardsInit(Boards *o) {
    Board *boards;
    Board *board;
    s32 i;
    s32 count;
    s32 size;

    boards = blinking_boards[course];
    for (board = boards, count = 0; board->image != -1; count++, board++) {
    }
    if (count != 0) {
        board = boards;
        size = count * sizeof(Mtx);
        loaded_blocks[0x28] = MemoryTake(size);
        o->mtx = MemoryAddress(loaded_blocks[0x28]);
        for (i = 0; i < count; i++) {
            o->mtx[i] = mtx_identity;
            MatrixSetPlace(&o->mtx[i], &board->pos);
            board++;
        }
        osWritebackDCache(o->mtx, size);
    }
    ObjectSetUpdate(o, BlinkingBoardsUpdate);
}
