/* The eight triangles an item box flies into: each side cut from corner to
 * corner. */
#include "sbk.h"

typedef struct BoxPiece {
    OBJECT_HEAD(BoxPiece);
    Vec3i at;
    Vec3i speed;     /* the speeds are for one of the console's frames */
    s16 pitch;
    s16 turn;
    s16 roll;
    s16 pitch_spin;
    s16 turn_spin;
    s16 roll_spin;
    s16 life;        /* ticks it has left */
    Mtx *mtx;
    s8 stale;        /* its matrix belongs to an older frame */
    const SbkPalette *palette;
    const SbkImage *image;
} BoxPiece;
OBJECT_FITS(BoxPiece);

extern u8 race_paused;        /* the race is paused */
extern u8 first_view_of_frame;        /* the first drawing of this frame */
extern Vtx item_box_corners[];     /* the corners of a box, its sides from 8 on */
extern Vec3i box_piece_speeds[];   /* how each piece flies off */
extern Gfx flat_drawing_begin[];     /* set up for flat pictures */
extern Gfx flat_drawing_end[];     /* and back again */

/*
 * @routine 8006935C BoxPieceDraw
 * WHAT IT DOES: Draws one piece of a broken box.
 * HOW: Two pieces share a side: the arg halved gives its four corners, the
 *   lowest bit which half. The triangle is drawn from both faces.
 * Entry: the object. Exit: nothing.
 */
void BoxPieceDraw(BoxPiece *o) {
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
            o->at.x += TickStep(o->speed.x);
            o->at.y += TickStep(o->speed.y) - TickRest(-0x10000);
            o->at.z += TickStep(o->speed.z);
            o->speed.y -= TickStep(0x10000);
            o->pitch += TickStep(o->pitch_spin);
            o->turn += TickStep(o->turn_spin);
            o->roll += TickStep(o->roll_spin);
        }
        DrawQueueAdd(&scene_draw_list_5, BoxPieceDraw, o);
    } else {
        ObjectFree((Object *)o);
    }
}

/*
 * @routine 80069754 BoxPieceInit
 * WHAT IT DOES: Starts a piece: a third of a second, a random spin, its own speed.
 * HOW: The speed comes from a table by the arg and is turned as the box was.
 * Entry: the object. Exit: nothing.
 */
void BoxPieceInit(BoxPiece *o) {
    Xform m;

    o->life = TICKS(10);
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
 * HOW: Takes an object and fills in the place, the turn and the number. It starts
 *   upright. (The console left the pitch and the roll as the object's last owner
 *   had them; a piece tumbles by a random spin either way.)
 * Entry: x, y, z and the turn of the box, the piece, 0 to 7. Exit: nothing.
 */
void BoxPieceMake(s32 x, s32 y, s32 z, s16 turn, s16 piece) {
    BoxPiece *o;

    o = (BoxPiece *)ObjectMakeRaw(BoxPieceInit, 5, 0x3B);
    if (o != NULL) {
        o->arg = piece;
        o->at.x = x;
        o->at.y = y;
        o->at.z = z;
        o->pitch = 0;
        o->turn = turn;
        o->roll = 0;
    }
}
