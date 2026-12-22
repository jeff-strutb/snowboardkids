/* The pieces ice and snow fly into: flat pictures that turn towards the eye,
 * thrown out eight ways. */
#include "sbk.h"

typedef struct Piece {
    OBJECT_HEAD(Piece); /* arg is which of the eight */
    Vec3i pos;       /* 0x18 */
    Mtx *mtx;        /* 0x24 */
    void *palette[4]; /* 0x28 */
    void *image[4];  /* 0x38 */
    Vec3i speed;     /* 0x48 */
    s16 age;         /* 0x54: frames; a new picture every four */
    u8 redo;         /* 0x56 */
    u8 snow;         /* 0x57: 0 ice, 1 snow */
} Piece;

#define EFFECT_IMAGES 28 /* in the list of loaded files */
#define LIFE 16

extern u8 race_paused;                     /* the race stands still */
extern u8 first_view_of_frame;                     /* the frame's matrices have to be made */
extern Gfx *gfx_next;                   /* where the next display-list command goes */
extern Mtx *billboard_mtx;                   /* turns a flat picture towards the eye */
extern Xform xform_identity;                  /* no turn, no place */
extern s16 loaded_blocks[];                  /* memory handles of the loaded files */
extern void *scene_draw_list_7;                  /* draw list, see-through things */
extern void *scene_draw_list_2;                  /* draw list */
extern Vtx piece_corners[4];                 /* a square, 32 units wide */
extern Gfx piece_ice_setup_dl[];                  /* render mode of ice, see-through */
extern Gfx piece_snow_setup_dl[];                  /* render mode of snow, cut out */
extern Vec3i piece_speeds[8];               /* the way each piece flies */

void *MemoryAddress(s16 handle);
void SpriteFind(void *file, u16 index, void **image, void **palette);
void DrawQueueAdd(void *list, void (*draw)(), void *o);
Mtx *MatrixMake(Xform *from);
void *ObjectMakeRaw(void (*update)(), u16 pool, s32 priority);
void ObjectFree(void *o);
void ObjectSetUpdate(void *o, void (*update)());

/*
 * @routine 8005FBA8 PieceDrawIce
 * WHAT IT DOES: Draws a piece of ice.
 * HOW: Its place's matrix, then the one that turns it to the eye; a 32 by 32
 *   picture of 16 colours on a square.
 * Entry: the piece. Exit: nothing.
 */
void PieceDrawIce(Piece *o) {
    s32 unused;
    Xform turn;

    if (first_view_of_frame != 0) {
        o->redo = 1;
    }
    if (o->redo != 0) {
        o->redo = 0;
        turn = xform_identity;
        turn.x = o->pos.x;
        turn.y = o->pos.y;
        turn.z = o->pos.z;
        o->mtx = MatrixMake(&turn);
    }
    if (o->mtx != NULL) {
        gSPDisplayList(gfx_next++, piece_ice_setup_dl);
        gDPLoadTextureBlock_4b(gfx_next++, o->image[o->age >> 2], G_IM_FMT_CI, 32, 32, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
        gDPLoadTLUT_pal16(gfx_next++, 0, o->palette[o->age >> 2]);
        gSPMatrix(gfx_next++, o->mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        gSPMatrix(gfx_next++, billboard_mtx, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);
        gSPVertex(gfx_next++, piece_corners, 4, 0);
        gSP2Triangles(gfx_next++, 3, 2, 1, 3, 1, 0);
    }
}

/*
 * @routine 8005FED0 PieceDrawSnow
 * WHAT IT DOES: Draws a piece of snow.
 * HOW: As PieceDrawIce, with the render mode of a cut-out picture.
 * Entry: the piece. Exit: nothing.
 */
void PieceDrawSnow(Piece *o) {
    s32 unused;
    Xform turn;

    if (first_view_of_frame != 0) {
        o->redo = 1;
    }
    if (o->redo != 0) {
        o->redo = 0;
        turn = xform_identity;
        turn.x = o->pos.x;
        turn.y = o->pos.y;
        turn.z = o->pos.z;
        o->mtx = MatrixMake(&turn);
    }
    if (o->mtx != NULL) {
        gSPDisplayList(gfx_next++, piece_snow_setup_dl);
        gDPLoadTextureBlock_4b(gfx_next++, o->image[o->age >> 2], G_IM_FMT_CI, 32, 32, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
        gDPLoadTLUT_pal16(gfx_next++, 0, o->palette[o->age >> 2]);
        gSPMatrix(gfx_next++, o->mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
        gSPMatrix(gfx_next++, billboard_mtx, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);
        gSPVertex(gfx_next++, piece_corners, 4, 0);
        gSP2Triangles(gfx_next++, 3, 2, 1, 3, 1, 0);
    }
}

/*
 * @routine 800601F8 PieceFly
 * WHAT IT DOES: Flies a piece for 16 frames.
 * HOW: Falls half a unit faster each frame. Ice goes on the list of see-through
 *   things, snow on the common one.
 * Entry: the piece. Exit: nothing.
 */
void PieceFly(Piece *o) {
    if (race_paused == 0) {
        o->pos.x += o->speed.x;
        o->pos.y += o->speed.y;
        o->pos.z += o->speed.z;
        o->speed.y -= 0x8000;
        o->age++;
        if (o->age >= LIFE) {
            ObjectFree(o);
            return;
        }
    }
    if (o->snow == 0) {
        DrawQueueAdd(&scene_draw_list_7, PieceDrawIce, o);
    } else {
        DrawQueueAdd(&scene_draw_list_2, PieceDrawSnow, o);
    }
}

/*
 * @routine 800602BC PieceInit
 * WHAT IT DOES: Sets a piece up and runs it for the first time.
 * HOW: Its speed from the table by arg, its four pictures by kind.
 * Entry: the piece. Exit: nothing.
 */
void PieceInit(Piece *o) {
    o->age = 0;
    o->speed = piece_speeds[o->arg];
    if (o->snow == 0) {
        SpriteFind(MemoryAddress(loaded_blocks[EFFECT_IMAGES]), 39, &o->image[0], &o->palette[0]);
        SpriteFind(MemoryAddress(loaded_blocks[EFFECT_IMAGES]), 40, &o->image[1], &o->palette[1]);
        SpriteFind(MemoryAddress(loaded_blocks[EFFECT_IMAGES]), 41, &o->image[2], &o->palette[2]);
        SpriteFind(MemoryAddress(loaded_blocks[EFFECT_IMAGES]), 42, &o->image[3], &o->palette[3]);
    } else {
        SpriteFind(MemoryAddress(loaded_blocks[EFFECT_IMAGES]), 43, &o->image[0], &o->palette[0]);
        SpriteFind(MemoryAddress(loaded_blocks[EFFECT_IMAGES]), 44, &o->image[1], &o->palette[1]);
        SpriteFind(MemoryAddress(loaded_blocks[EFFECT_IMAGES]), 45, &o->image[2], &o->palette[2]);
        SpriteFind(MemoryAddress(loaded_blocks[EFFECT_IMAGES]), 46, &o->image[3], &o->palette[3]);
    }
    PieceFly(o);
    ObjectSetUpdate(o, PieceFly);
}

/*
 * @routine 80060454 PieceMakeIce
 * WHAT IT DOES: Throws one piece of ice.
 * HOW: Pool 5, priority 0x1E.
 * Entry: where, which of the eight. Exit: nothing.
 */
void PieceMakeIce(s32 x, s32 y, s32 z, s16 piece) {
    Piece *o;

    o = ObjectMakeRaw(PieceInit, 5, 0x1E);
    if (o != NULL) {
        o->snow = 0;
        o->arg = piece;
        o->pos.x = x;
        o->pos.y = y;
        o->pos.z = z;
    }
}

/*
 * @routine 800604CC PieceMakeSnow
 * WHAT IT DOES: Throws one piece of snow.
 * HOW: As PieceMakeIce, of the other kind.
 * Entry: where, which of the eight. Exit: nothing.
 */
void PieceMakeSnow(s32 x, s32 y, s32 z, s16 piece) {
    Piece *o;

    o = ObjectMakeRaw(PieceInit, 5, 0x1E);
    if (o != NULL) {
        o->snow = 1;
        o->arg = piece;
        o->pos.x = x;
        o->pos.y = y;
        o->pos.z = z;
    }
}
