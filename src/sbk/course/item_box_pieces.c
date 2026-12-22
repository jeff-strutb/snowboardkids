/* The eight triangles an item box flies into: each side cut from corner to
 * corner. */
#include "sbk.h"

typedef struct BoxPiece {
    OBJECT_HEAD(BoxPiece);
    Vec3i at;        /* 0x18 */
    Vec3i speed;     /* 0x24 */
    s16 pitch;       /* 0x30 */
    s16 turn;        /* 0x32 */
    s16 roll;        /* 0x34 */
    s16 pitch_spin;  /* 0x36 */
    s16 turn_spin;   /* 0x38 */
    s16 roll_spin;   /* 0x3A */
    s16 life;        /* 0x3C: frames it has left */
    Mtx *mtx;        /* 0x40 */
    s8 stale;        /* 0x44: its matrix belongs to an older frame */
    void *palette;   /* 0x48 */
    void *image;     /* 0x4C */
} BoxPiece;

extern s16 loaded_blocks[];     /* handles of the loaded files */
extern u8 race_paused;        /* the race is paused */
extern Gfx *gfx_next;      /* where the display list goes on */
extern void *scene_draw_list_5;
extern u8 first_view_of_frame;        /* the first drawing of this frame */
extern Vtx item_box_corners[];     /* the corners of a box, its sides from 8 on */
extern Vec3i box_piece_speeds[];   /* how each piece flies off */
extern Gfx flat_drawing_begin[];     /* set up for flat pictures */
extern Gfx flat_drawing_end[];     /* and back again */

void *MemoryAddress(s32 handle);
s32 RandomDraw(void);
void SpriteFind(void *bank, u16 index, void **image, void **palette);
void DrawQueueAdd(void **list, void (*draw)(), void *o);
Mtx *MatrixMake(Xform *from);
s32 ViewDrawsPoint(Vec3i *at);
void *ObjectMakeRaw(void (*update)(), u16 pool, s32 priority);
void ObjectFree(void *o);
void ObjectSetUpdate(void *o, void (*update)());
void TurnY(Xform *m, s16 turn);
void TurnXYZ(Xform *m, s16 pitch, s16 turn, s16 roll);
void TurnPoint(Xform *m, Vec3i *in, Vec3i *out);

/*
 * @routine 8006935C BoxPieceDraw
 * WHAT IT DOES: Draws one piece of a broken box.
 * HOW: Two pieces share a side: the arg halved gives its four corners, the
 *   lowest bit which half. The triangle is drawn from both faces.
 * Entry: the object. Exit: nothing.
 */
void BoxPieceDraw(BoxPiece *o) {
    s32 unused;
    Xform m;

    if (first_view_of_frame != 0) {
        o->stale = 1;
    }
    if (ViewDrawsPoint(&o->at)) {
        if (o->stale != 0) {
            o->stale = 0;
            TurnXYZ(&m, o->pitch, o->turn, o->roll);
            m.x = o->at.x;
            m.y = o->at.y;
            m.z = o->at.z;
            o->mtx = MatrixMake(&m);
        }
        if (o->mtx != NULL) {
            gSPDisplayList(gfx_next++, flat_drawing_begin);
            gDPLoadTextureBlock_4b(gfx_next++, o->image, G_IM_FMT_CI, 32, 32, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
            gDPLoadTLUT_pal16(gfx_next++, 0, o->palette);
            gSPMatrix(gfx_next++, o->mtx, G_MTX_LOAD);
            gSPVertex(gfx_next++, &item_box_corners[(o->arg >> 1) * 4 + 8], 4, 0);
            if ((o->arg & 1) != 0) {
                gSP1Triangle(gfx_next++, 0, 3, 2);
                gSP1Triangle(gfx_next++, 0, 2, 3);
            } else {
                gSP1Triangle(gfx_next++, 0, 2, 1);
                gSP1Triangle(gfx_next++, 0, 1, 2);
            }
            gSPDisplayList(gfx_next++, flat_drawing_end);
        }
    }
}

/*
 * @routine 80069678 BoxPieceFly
 * WHAT IT DOES: Moves a piece until its time is up.
 * HOW: Adds the speed, the pull downward and the three spins.
 * Entry: the object. Exit: nothing.
 */
void BoxPieceFly(BoxPiece *o) {
    if (race_paused == 0) {
        o->life--;
    }
    if (o->life != 0) {
        if (race_paused == 0) {
            o->at.x += o->speed.x;
            o->at.y += o->speed.y;
            o->at.z += o->speed.z;
            o->speed.y -= 0x10000;
            o->pitch += o->pitch_spin;
            o->turn += o->turn_spin;
            o->roll += o->roll_spin;
        }
        DrawQueueAdd(&scene_draw_list_5, BoxPieceDraw, o);
    } else {
        ObjectFree(o);
    }
}

/*
 * @routine 80069754 BoxPieceInit
 * WHAT IT DOES: Starts a piece: ten frames, a random spin, its own speed.
 * HOW: The speed comes from a table by the arg and is turned as the box was.
 * Entry: the object. Exit: nothing.
 */
void BoxPieceInit(BoxPiece *o) {
    Xform m;

    o->life = 10;
    o->pitch_spin = RandomDraw() - 0x80;
    o->turn_spin = RandomDraw() - 0x80;
    o->roll_spin = RandomDraw() - 0x80;
    TurnY(&m, o->turn);
    TurnPoint(&m, &box_piece_speeds[o->arg], &o->speed);
    SpriteFind(MemoryAddress(loaded_blocks[28]), 0x22, &o->image, &o->palette);
    ObjectSetUpdate(o, BoxPieceFly);
}

/*
 * @routine 80069808 BoxPieceMake
 * WHAT IT DOES: Makes one piece of a broken box.
 * HOW: Takes an object and fills in the place, the turn and the number.
 * Entry: x, y, z and the turn of the box, the piece, 0 to 7. Exit: nothing.
 */
void BoxPieceMake(s32 x, s32 y, s32 z, s16 turn, s16 piece) {
    BoxPiece *o;

    o = ObjectMakeRaw(BoxPieceInit, 5, 0x3B);
    if (o != NULL) {
        o->arg = piece;
        o->at.x = x;
        o->at.y = y;
        o->at.z = z;
        o->turn = turn;
    }
}
