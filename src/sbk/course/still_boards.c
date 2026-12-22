/* The still boards of a course: flat pictures that stand at fixed places
 * (signs and the like), drawn as two triangles each. */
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
extern Gfx *gfx_next;          /* where the display list goes on */
extern void *scene_draw_list_5;
extern Mtx *billboard_mtx;          /* the view being drawn */
extern Vtx *still_board_corners[];        /* a course's corners, four to a picture */
extern Board *still_boards[];      /* a course's boards */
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
void StillBoardsUpdate(Boards *o);

/*
 * @routine 800556B0 StillBoardsDraw
 * WHAT IT DOES: Draws the still boards of the course that can be seen.
 * HOW: Walks the course's table. A board outside the view is skipped. The
 *   picture and its palette are loaded only when they differ from the last
 *   board's, then the board's own matrix, the view's and four corners.
 * Entry: the object. Exit: nothing.
 */
void StillBoardsDraw(Boards *o) {
    s32 i;
    Board *board;
    s16 last;
    void *texels;
    void *palette;
    s16 width;
    s16 height;
    Vtx *corners;
    s32 unused[4];

    gSPDisplayList(gfx_next++, flat_drawing_begin);
    board = still_boards[course];
    corners = still_board_corners[course];
    last = -1;
    for (i = 0; board->image != -1; board++, i++) {
        if (ViewDrawsPoint(&board->pos) != 0) {
            if (last != board->image) {
                last = board->image;
                SpriteFindSized(MemoryAddress(loaded_blocks[0x1D]), last, &texels, &palette, &width, &height);
                gDPLoadTextureBlock_4b(gfx_next++, texels, G_IM_FMT_CI, width, height, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
                gDPLoadTLUT_pal16(gfx_next++, 0, palette);
            }
            gSPMatrix(gfx_next++, &o->mtx[i], G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
            gSPMatrix(gfx_next++, billboard_mtx, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);
            gSPVertex(gfx_next++, &corners[board->image * 4], 4, 0);
            gSP2Triangles(gfx_next++, 3, 2, 1, 3, 1, 0);
        }
    }
    gSPDisplayList(gfx_next++, flat_drawing_end);
}

/*
 * @routine 80055B04 StillBoardsUpdate
 * WHAT IT DOES: Has the still boards drawn, every frame.
 * HOW: Puts StillBoardsDraw on the draw list scene_draw_list_5.
 * Entry: the object. Exit: nothing.
 */
void StillBoardsUpdate(Boards *o) {
    DrawQueueAdd(&scene_draw_list_5, StillBoardsDraw, o);
}

/*
 * @routine 80055B34 StillBoardsInit
 * WHAT IT DOES: Sets up the still boards of a course.
 * HOW: Counts the course's table up to its -1, takes memory for a matrix each
 *   and keeps its handle in loaded_blocks, then makes every matrix the identity
 *   moved to the board's place. A course without any still gets the object.
 * Entry: the object. Exit: nothing.
 */
void StillBoardsInit(Boards *o) {
    Board *boards;
    Board *board;
    s32 i;
    s32 count;
    s32 size;

    boards = still_boards[course];
    count = 0;
    board = boards;
    while (board->image != -1) {
        count++;
        board++;
    }
    if (count != 0) {
        board = boards;
        size = count * sizeof(Mtx);
        loaded_blocks[0x27] = MemoryTake(size);
        o->mtx = MemoryAddress(loaded_blocks[0x27]);
        for (i = 0; i < count; i++) {
            o->mtx[i] = mtx_identity;
            MatrixSetPlace(&o->mtx[i], &board->pos);
            board++;
        }
        osWritebackDCache(o->mtx, size);
    }
    ObjectSetUpdate(o, StillBoardsUpdate);
}
