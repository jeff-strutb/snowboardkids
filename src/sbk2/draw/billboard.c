/* Sprites that stand in the world and always face the viewer, and the
 * animations they play. A sheet's kind gives its file in the ROM and its
 * animations; an animation is a row of steps, each a picture and how long it
 * stays. */
#include "sbk2.h"

#define KINDS 10
#define PALETTE_BYTES 32        /* 16 colours */
#define MOST_DOUBLINGS 16
#define PLAIN_SETUP 0x202       /* the drawing set-ups of this file */
#define FADED_SETUP 0x203
#define FULL_ALPHA 0xFF

enum { SPRITE_FLAG_1 = 1, SPRITE_FLAG_2 = 2 };
enum { STEP_SHOW = 0, STEP_GO_BACK = 1, STEP_LAST = 2 };
enum { PLAY_ON = 0, PLAY_AGAIN = 1, PLAY_ENDED = 2 };

#define SIZE_OF(width, height) ((width) << 16 | (height))

typedef struct Picture {
    u8 *image;
    u8 *palette;
    u16 width;
    u16 height;
} Picture;

/* one picture in the world, as the drawing routines take it */
typedef struct Billboard {
    /* 0x00 */ Vtx *corners;
    /* 0x04 */ Vec3i place;
    /* 0x10 */ void *sheet;
    /* 0x14 */ u16 picture;
    /* 0x16 */ u8 alpha;
    /* 0x17 */ u8 flip;
    /* 0x18 */ Mtx *place_mtx;
    /* 0x1C */ Mtx *scale_mtx;
    /* 0x20 */ Mtx *flip_mtx;
    /* 0x24 */ Mtx *roll_mtx;
    /* 0x28 */ s32 scale_x;     /* 0x1000 is its own size */
    /* 0x2C */ s32 scale_y;
    /* 0x30 */ u16 roll;
    /* 0x32 */ s16 palette;     /* counted from the picture's own */
    /* 0x34 */ Xform turned;    /* the place, for the one that stands turned */
} Billboard;

typedef struct AnimStep {
    s8 x;                       /* the picture's place, from the sprite's */
    s8 y;
    s16 command;
    s16 picture;
    s16 time;                   /* frames, or the step to go back to */
} AnimStep;

typedef struct Animation {
    AnimStep *steps;
    s16 count;
    u16 way;                    /* how a puff of it behaves (draw/puffs.c) */
} Animation;

typedef struct SheetKind {
    u8 *start;                  /* in the ROM */
    u8 *end;
    s32 size;                   /* unpacked */
    Animation *animations;
    s16 count;
} SheetKind;

typedef struct Sprite {
    /* 0x00 */ void *sheet;
    /* 0x04 */ s16 kind;
    /* 0x06 */ u8 flags;
    /* 0x07 */ u8 way;
    /* 0x08 */ Animation *animation;
    /* 0x0C */ AnimStep *steps;
    /* 0x10 */ s16 number;      /* the animation's */
    /* 0x12 */ s16 picture;
    /* 0x14 */ s16 step;
    /* 0x16 */ s16 wait;
    /* 0x18 */ Billboard board;
} Sprite;

extern SheetKind sheet_kinds[KINDS];
extern Vtx corners_eight_square[4]; /* corners for a picture of 8 by 8, */
extern Vtx corners_sixteen_square[4]; /* 16 by 16, */
extern Vtx corners_sixteen_tall[4]; /* 16 by 32, */
extern Vtx corners_sixteen_wide[4]; /* 32 by 16, */
extern Vtx corners_medium_square[4]; /* 32 by 32, */
extern Vtx corners_medium_wide[4]; /* 64 by 32, */
extern Vtx corners_medium_tall[4]; /* 32 by 64, */
extern Vtx corners_large_square[4]; /* 64 by 64 */
extern Gfx billboard_setup_list[];
extern Gfx billboard_faded_setup_list[];
extern Xform identity_matrix;  /* a turn of nothing */
extern Xform unturned_place;  /* another, whose place is set as needed */
extern Picture billboard_loaded; /* what was loaded last */
extern Gfx *draw_list_end;   /* where the display list has got to */
extern Mtx *view_turn_matrix;   /* turns a picture to the viewer */
extern s16 drawn_last;    /* which drawing set-up is in force */

void SheetFindPicture(void *sheet, u16 number, Picture *picture);
void TurnY(Xform *to, u16 angle);
void TurnZ(Xform *to, u16 angle);
void TurnScale(Xform *turn, s16 x, s16 y, s16 z);
void MatrixFromXform(Xform *from, Mtx *to);
void *PictureAlloc(s32 size);
void DrawAdd(u16 view, s32 priority, void (*draw)(), void *work);
s32 PlaceTooFar(Vec3i *place);

void SpriteDrawTinted(Sprite *sprite, s32 view, s32 x, s32 y, s32 z, s32 scale_x, s32 scale_y, s16 roll, u8 flip, u8 alpha, s16 palette);

/* how often a side can be halved: the texture's mask */
#define COUNT_DOUBLINGS(mask, side)                         \
    size = (side);                                          \
    for (mask = 0; mask < MOST_DOUBLINGS; mask++) {         \
        if (size & 1) {                                     \
            break;                                          \
        }                                                   \
        size >>= 1;                                         \
    }

#define LOAD_PICTURE()                                                                                                      \
    gDPLoadTextureBlock_4b(draw_list_end++, picture.image, G_IM_FMT_CI, picture.width, picture.height, 0, G_TX_CLAMP, G_TX_CLAMP, \
                           mask_s, mask_t, 0, 0);                                                                           \
    gDPLoadTLUT_pal16(draw_list_end++, 0, palette);

/* The set-up, the picture and its palette, as far as they are not there from
 * the one drawn before. */
#define SET_UP(number, list)                                \
    if (drawn_last != (number)) {                           \
        COUNT_DOUBLINGS(mask_s, picture.width);             \
        COUNT_DOUBLINGS(mask_t, picture.height);            \
        gSPDisplayList(draw_list_end++, list);                 \
        LOAD_PICTURE();                                     \
    } else if (billboard_loaded.image != picture.image) {         \
        COUNT_DOUBLINGS(mask_s, picture.width);             \
        COUNT_DOUBLINGS(mask_t, picture.height);            \
        gDPPipeSync(draw_list_end++);                          \
        LOAD_PICTURE();                                     \
    } else {                                                \
        gDPPipeSync(draw_list_end++);                          \
        gDPLoadTLUT_pal16(draw_list_end++, 0, palette);        \
    }                                                       \
    drawn_last = (number);                                  \
    billboard_loaded = picture;

#define MAKE_MATRICES()                                     \
    if (work->place_mtx == NULL) {                          \
        work->place_mtx = PictureAlloc(sizeof(Mtx));       \
    }                                                       \
    if (work->scale_mtx == NULL) {                          \
        work->scale_mtx = PictureAlloc(sizeof(Mtx));       \
    }                                                       \
    if (work->flip_mtx == NULL) {                           \
        work->flip_mtx = PictureAlloc(sizeof(Mtx));        \
    }                                                       \
    if (work->roll_mtx == NULL) {                           \
        work->roll_mtx = PictureAlloc(sizeof(Mtx));        \
    }

/* the matrices for its size, its flip and its roll */
#define SET_SIZE_FLIP_ROLL()                                            \
    turn = identity_matrix;                          \
    TurnScale(&turn, work->scale_x / 4, work->scale_y / 4, 0x2000); \
    MatrixFromXform(&turn, work->scale_mtx);                              \
    turn = identity_matrix;                          \
    if (work->flip & 1) {                                               \
        TurnY(&turn, 0x1000);                                   \
    }                                                                   \
    MatrixFromXform(&turn, work->flip_mtx);                               \
    turn = identity_matrix;                          \
    TurnZ(&turn, work->roll);                                   \
    MatrixFromXform(&turn, work->roll_mtx);

/* the place, the turn to the viewer, the size, the flip and the roll, then two
 * triangles */
#define DRAW_PICTURE()                                                                          \
    gSPMatrix(draw_list_end++, work->place_mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);      \
    gSPMatrix(draw_list_end++, view_turn_matrix, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);            \
    gSPMatrix(draw_list_end++, work->scale_mtx, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);       \
    gSPMatrix(draw_list_end++, work->flip_mtx, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);        \
    gSPMatrix(draw_list_end++, work->roll_mtx, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);        \
    gSPVertex(draw_list_end++, work->corners, 4, 0);                                               \
    gSP2Triangles(draw_list_end++, 0, 3, 2, 2, 1, 0);

/*
 * @routine 800084F0 SheetKindCount
 * WHAT IT DOES: Tells how many kinds of sheets there are.
 * HOW: Returns the number.
 * Entry: nothing. Exit: 10.
 */
s32 SheetKindCount(void) {
    return KINDS;
}

/*
 * @routine 800084F8 SheetAnimationCount
 * WHAT IT DOES: Tells how many animations a kind of sheet has. Nothing is known to reach it.
 * HOW: Reads the table.
 * Entry: the kind. Exit: how many.
 */
s32 SheetAnimationCount(s32 kind) {
    return sheet_kinds[kind].count;
}

/*
 * @routine 80008514 BillboardDraw
 * WHAT IT DOES: Draws a picture in the world, facing the viewer.
 * HOW: Not if its place is too far off. What the one before has set up and loaded is not sent again; the palette always is.
 *   The four matrices are made at the first of the frame's drawings.
 * Entry: the billboard. Exit: nothing.
 */
void BillboardDraw(Billboard *work) {
    Picture picture;
    Xform turn;
    u8 *palette;
    s32 mask_s;
    s32 mask_t;
    s32 size;

    if (PlaceTooFar(&work->place) != 0) {
        return;
    }
    SheetFindPicture(work->sheet, work->picture, &picture);
    palette = picture.palette + work->palette * PALETTE_BYTES;
    SET_UP(PLAIN_SETUP, billboard_setup_list);
    MAKE_MATRICES();
    if (work->place_mtx != NULL && work->scale_mtx != NULL && work->flip_mtx != NULL && work->roll_mtx != NULL) {
        turn = identity_matrix;
        unturned_place.t = work->place;
        MatrixFromXform(&unturned_place, work->place_mtx);
        SET_SIZE_FLIP_ROLL();
        DRAW_PICTURE();
    }
}

/*
 * @routine 80008D18 BillboardDrawFaded
 * WHAT IT DOES: Draws a picture that can be seen through.
 * HOW: As BillboardDraw with another set-up; the environment colour's alpha is the picture's.
 * Entry: the billboard. Exit: nothing.
 */
void BillboardDrawFaded(Billboard *work) {
    Picture picture;
    Xform turn;
    u8 *palette;
    s32 mask_s;
    s32 mask_t;
    s32 size;

    if (PlaceTooFar(&work->place) != 0) {
        return;
    }
    SheetFindPicture(work->sheet, work->picture, &picture);
    palette = picture.palette + work->palette * PALETTE_BYTES;
    SET_UP(FADED_SETUP, billboard_faded_setup_list);
    gDPSetEnvColor(draw_list_end++, 0xFF, 0xFF, 0xFF, work->alpha);
    MAKE_MATRICES();
    if (work->place_mtx != NULL && work->scale_mtx != NULL && work->flip_mtx != NULL && work->roll_mtx != NULL) {
        turn = identity_matrix;
        unturned_place.t = work->place;
        MatrixFromXform(&unturned_place, work->place_mtx);
        SET_SIZE_FLIP_ROLL();
        DRAW_PICTURE();
    }
}

/*
 * @routine 80009548 BillboardDrawTurned
 * WHAT IT DOES: Draws a picture that can be seen through on something that is turned.
 * HOW: As BillboardDrawFaded, but it takes a whole turn and place of its own.
 * Entry: the billboard. Exit: nothing.
 */
void BillboardDrawTurned(Billboard *work) {
    Picture picture;
    Xform turn;
    u8 *palette;
    s32 mask_s;
    s32 mask_t;
    s32 size;

    if (PlaceTooFar(&work->place) != 0) {
        return;
    }
    SheetFindPicture(work->sheet, work->picture, &picture);
    palette = picture.palette + work->palette * PALETTE_BYTES;
    SET_UP(FADED_SETUP, billboard_faded_setup_list);
    gDPSetEnvColor(draw_list_end++, 0xFF, 0xFF, 0xFF, work->alpha);
    MAKE_MATRICES();
    if (work->place_mtx != NULL && work->scale_mtx != NULL && work->flip_mtx != NULL && work->roll_mtx != NULL) {
        turn = identity_matrix;
        MatrixFromXform(&work->turned, work->place_mtx);
        SET_SIZE_FLIP_ROLL();
        DRAW_PICTURE();
    }
}

/*
 * @routine 80009D58 BillboardAdd
 * WHAT IT DOES: Has a picture drawn in this frame.
 * HOW: Puts it on the view's list with BillboardDraw; its matrices are to be made again.
 * Entry: the view, the billboard. Exit: nothing.
 */
void BillboardAdd(s32 view, Billboard *board) {
    board->place_mtx = NULL;
    board->scale_mtx = NULL;
    board->flip_mtx = NULL;
    board->roll_mtx = NULL;
    DrawAdd(view, 4, BillboardDraw, board);
}

/*
 * @routine 80009D94 BillboardAddFaded
 * WHAT IT DOES: Has a picture drawn in this frame that can be seen through.
 * HOW: As BillboardAdd with BillboardDrawFaded.
 * Entry: the view, the billboard. Exit: nothing.
 */
void BillboardAddFaded(s32 view, Billboard *board) {
    board->place_mtx = NULL;
    board->scale_mtx = NULL;
    board->flip_mtx = NULL;
    board->roll_mtx = NULL;
    DrawAdd(view, 4, BillboardDrawFaded, board);
}

/*
 * @routine 80009DD0 BillboardAddTurned
 * WHAT IT DOES: Has a picture drawn in this frame that stands turned. Nothing is known to reach it.
 * HOW: As BillboardAdd with BillboardDrawTurned.
 * Entry: the view, the billboard. Exit: nothing.
 */
void BillboardAddTurned(s32 view, Billboard *board) {
    board->place_mtx = NULL;
    board->scale_mtx = NULL;
    board->flip_mtx = NULL;
    board->roll_mtx = NULL;
    DrawAdd(view, 4, BillboardDrawTurned, board);
}

/*
 * @routine 80009E0C SpriteSetFirstMark
 * WHAT IT DOES: Sets a sprite's first mark, which nothing here looks at. Nothing is known to reach it.
 * HOW: Sets the bit.
 * Entry: the sprite. Exit: nothing.
 */
void SpriteSetFirstMark(Sprite *sprite) {
    sprite->flags |= SPRITE_FLAG_1;
}

/*
 * @routine 80009E1C SpriteClearFirstMark
 * WHAT IT DOES: Clears a sprite's first mark. Nothing is known to reach it.
 * HOW: Clears the bit.
 * Entry: the sprite. Exit: nothing.
 */
void SpriteClearFirstMark(Sprite *sprite) {
    sprite->flags &= ~SPRITE_FLAG_1;
}

/*
 * @routine 80009E2C SpriteHasFirstMark
 * WHAT IT DOES: Tells whether a sprite's first mark is set. Nothing is known to reach it.
 * HOW: Tests the bit.
 * Entry: the sprite. Exit: 1 or 0.
 */
s32 SpriteHasFirstMark(Sprite *sprite) {
    if (sprite->flags & SPRITE_FLAG_1) {
        return 1;
    }
    return 0;
}

/*
 * @routine 80009E38 SpriteSetSecondMark
 * WHAT IT DOES: Sets a sprite's second mark, which nothing here looks at. Nothing is known to reach it.
 * HOW: Sets the bit.
 * Entry: the sprite. Exit: nothing.
 */
void SpriteSetSecondMark(Sprite *sprite) {
    sprite->flags |= SPRITE_FLAG_2;
}

/*
 * @routine 80009E48 SpriteClearSecondMark
 * WHAT IT DOES: Clears a sprite's second mark. Nothing is known to reach it.
 * HOW: Clears the bit.
 * Entry: the sprite. Exit: nothing.
 */
void SpriteClearSecondMark(Sprite *sprite) {
    sprite->flags &= ~SPRITE_FLAG_2;
}

/*
 * @routine 80009E58 SpriteHasSecondMark
 * WHAT IT DOES: Tells whether a sprite's second mark is set. Nothing is known to reach it.
 * HOW: Tests the bit.
 * Entry: the sprite. Exit: 1 or 0.
 */
s32 SpriteHasSecondMark(Sprite *sprite) {
    if (sprite->flags & SPRITE_FLAG_2) {
        return 1;
    }
    return 0;
}

/*
 * @routine 80009E68 SpriteOpen
 * WHAT IT DOES: Makes a sprite and loads its sheet.
 * HOW: The table gives the file; a kind that is not in it leaves the sprite empty.
 * Entry: the sprite, the kind of sheet. Exit: 1, or 0 when there is no such kind.
 */
s32 SpriteOpen(Sprite *sprite, s16 kind) {
    SheetKind *file;

    if (kind >= SheetKindCount()) {
        sprite->sheet = NULL;
        sprite->kind = 0;
        return 0;
    }
    file = &sheet_kinds[kind];
    sprite->sheet = LoadPacked(file->start, file->end, file->size);
    sprite->kind = kind;
    sprite->flags = 0;
    return 1;
}

/*
 * @routine 80009EF8 SpriteSheetLoad
 * WHAT IT DOES: Loads a kind of sheet.
 * HOW: The table gives the file.
 * Entry: the kind. Exit: the sheet, or NULL when there is no such kind.
 */
void *SpriteSheetLoad(s16 kind) {
    SheetKind *file;
    void *sheet;

    if (kind < SheetKindCount()) {
        file = &sheet_kinds[kind];
        sheet = LoadPacked(file->start, file->end, file->size);
    } else {
        sheet = NULL;
    }
    return sheet;
}

/*
 * @routine 80009F5C SpriteClose
 * WHAT IT DOES: Gives a sprite's sheet back.
 * HOW: Hands it on.
 * Entry: the sprite, or NULL. Exit: nothing.
 */
void SpriteClose(Sprite *sprite) {
    if (sprite != NULL) {
        sprite->sheet = BlockFree(sprite->sheet);
    }
}

/*
 * @routine 80009F90 SpritePlay
 * WHAT IT DOES: Begins one of a sprite's animations.
 * HOW: At its first step. The speed and the number of times are not looked at; a number beyond the last animation changes nothing.
 * Entry: the sprite, the speed, the animation, -1 for none, the times. Exit: nothing.
 */
void SpritePlay(Sprite *sprite, s32 speed, s16 animation, s32 times) {
    SheetKind *file;

    if (animation == -1) {
        sprite->animation = NULL;
    } else {
        file = &sheet_kinds[sprite->kind];
        if (animation < file->count) {
            sprite->animation = &file->animations[animation];
            sprite->steps = sprite->animation->steps;
            sprite->number = animation;
            sprite->picture = sprite->steps->picture;
            sprite->step = 0;
            sprite->wait = sprite->steps->time;
            sprite->way = sprite->animation->way;
            sprite->board.sheet = sprite->sheet;
        }
    }
}

/*
 * @routine 8000A030 SpriteAdvance
 * WHAT IT DOES: Moves a sprite's animation on by a frame.
 * HOW: When the step's time is up the next one comes. A step may send it back to another, or be the end, where the one
 *   before stays. The speed is not looked at.
 * Entry: the sprite, the speed. Exit: 0, 1 when it has begun again, 2 when it has ended.
 */
s32 SpriteAdvance(Sprite *sprite, s32 speed) {
    AnimStep *step;
    s32 result;
    s32 wrapped;

    result = PLAY_ON;
    wrapped = 0;
    if (sprite->wait > 0) {
        sprite->wait--;
    } else {
        sprite->step++;
        if (sprite->step >= sprite->animation->count) {
            sprite->step = 0;
            wrapped = 1;
        }
        step = &sprite->steps[sprite->step];
        switch (step->command) {
        case STEP_SHOW:
            sprite->picture = step->picture;
            sprite->wait = step->time;
            break;
        case STEP_GO_BACK:
            sprite->step = step->time;
            step = &sprite->steps[sprite->step];
            sprite->picture = step->picture;
            sprite->wait = step->time;
            result = PLAY_AGAIN;
            break;
        case STEP_LAST:
        default:
            sprite->step--;
            step = &sprite->steps[sprite->step];
            sprite->picture = step->picture;
            sprite->wait = step->time;
            result = PLAY_ENDED;
            break;
        }
    }
    if (wrapped == 1) {
        result = PLAY_AGAIN;
    }
    return result;
}

/*
 * @routine 8000A13C SpriteDraw
 * WHAT IT DOES: Draws a sprite that cannot be seen through.
 * HOW: Hands on with full alpha and its own palette.
 * Entry: the sprite, the view, its place, its two sizes (0x10000 is its own), its roll, its flip. Exit: nothing.
 */
void SpriteDraw(Sprite *sprite, s32 view, s32 x, s32 y, s32 z, s32 scale_x, s32 scale_y, s16 roll, u8 flip) {
    SpriteDrawTinted(sprite, view, x, y, z, scale_x, scale_y, roll, flip, FULL_ALPHA, 0);
}

/*
 * @routine 8000A190 SpriteDrawFaded
 * WHAT IT DOES: Draws a sprite that may be seen through.
 * HOW: Hands on with its own palette.
 * Entry: as SpriteDraw, and the alpha. Exit: nothing.
 */
void SpriteDrawFaded(Sprite *sprite, s32 view, s32 x, s32 y, s32 z, s32 scale_x, s32 scale_y, s16 roll, u8 flip, u8 alpha) {
    SpriteDrawTinted(sprite, view, x, y, z, scale_x, scale_y, roll, flip, alpha, 0);
}

/*
 * @routine 8000A1E4 SpriteDrawTinted
 * WHAT IT DOES: Draws a sprite as its animation stands.
 * HOW: The step's own shift is turned over with the picture. The picture's size chooses the four corners; a size that is
 *   not in the list keeps those it had. Full alpha takes the quicker way.
 * Entry: as SpriteDrawFaded, and the palette, counted from the picture's own. Exit: nothing.
 */
void SpriteDrawTinted(Sprite *sprite, s32 view, s32 x, s32 y, s32 z, s32 scale_x, s32 scale_y, s16 roll, u8 flip, u8 alpha, s16 palette) {
    Picture picture;
    AnimStep *step;
    s32 side;

    side = flip ? -1 : 1;
    step = &sprite->steps[sprite->step];
    sprite->board.place.x = x + (step->x * side << 16);
    sprite->board.place.y = y + (step->y << 16);
    sprite->board.place.z = z;
    sprite->board.picture = step->picture;
    sprite->board.scale_x = scale_x >> 4;
    sprite->board.scale_y = scale_y >> 4;
    sprite->board.roll = roll;
    sprite->board.flip = flip;
    sprite->board.alpha = alpha;
    sprite->board.palette = palette;
    SheetFindPicture(sprite->board.sheet, sprite->board.picture, &picture);
    switch (SIZE_OF(picture.width, picture.height)) {
    case SIZE_OF(8, 8):
        sprite->board.corners = corners_eight_square;
        break;
    case SIZE_OF(16, 16):
        sprite->board.corners = corners_sixteen_square;
        break;
    case SIZE_OF(16, 32):
        sprite->board.corners = corners_sixteen_tall;
        break;
    case SIZE_OF(32, 16):
        sprite->board.corners = corners_sixteen_wide;
        break;
    case SIZE_OF(32, 32):
        sprite->board.corners = corners_medium_square;
        break;
    case SIZE_OF(64, 32):
        sprite->board.corners = corners_medium_wide;
        break;
    case SIZE_OF(32, 64):
        sprite->board.corners = corners_medium_tall;
        break;
    case SIZE_OF(64, 64):
        sprite->board.corners = corners_large_square;
        break;
    }
    if (alpha == FULL_ALPHA) {
        BillboardAdd(view, &sprite->board);
    } else {
        BillboardAddFaded(view, &sprite->board);
    }
}

/*
 * @routine 8000A410 SpriteWidth
 * WHAT IT DOES: Tells how wide a sprite is.
 * HOW: Looks up a picture in its sheet, but with the animation's number for the picture's.
 * Entry: the sprite. Exit: the width in dots.
 */
s32 SpriteWidth(Sprite *sprite) {
    Picture picture;

    SheetFindPicture(sprite->sheet, sprite->number, &picture);
    return picture.width;
}
