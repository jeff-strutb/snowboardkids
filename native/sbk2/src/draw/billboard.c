/* Sprites that stand in the world and always face the viewer, and the
 * animations they play. A sheet's kind gives its file and its
 * animations; an animation is a row of steps, each a picture and how long it
 * stays. */
#include "sbk2.h"

#define KINDS 10
#define MOST_DOUBLINGS 16       /* how often a side can be halved: the texture's mask */
#define FULL_ALPHA 0xFF

enum { SPRITE_FLAG_1 = 1, SPRITE_FLAG_2 = 2 };
enum { STEP_SHOW = 0, STEP_GO_BACK = 1, STEP_LAST = 2 };
enum { PLAY_ON = 0, PLAY_AGAIN = 1, PLAY_ENDED = 2 };

#define SIZE_OF(width, height) ((width) << 16 | (height))

enum { BOARD_PLACE, BOARD_SIZE, BOARD_FLIP, BOARD_ROLL, BOARD_MATRICES }; /* a billboard's matrices */

/* What a kind of sheet is loaded from, and its animations. */
typedef struct SheetKind {
    PackedFile file;
    Animation *animations;
    s16 count;
} SheetKind;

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

/*
 * WHAT IT DOES: Sets the drawing up for a billboard and binds its picture.
 * HOW: The palette is counted from the picture's own.
 * Entry: the billboard; DRAWN_BILLBOARDS, or DRAWN_FADED_BILLBOARDS for one that can be seen
 *   through. Exit: drawn_last.
 */
static void BillboardBind(const Billboard *work, s32 setup) {
    const SheetPicture *picture;
    s32 mask_s;
    s32 mask_t;

    if (drawn_last != setup) {
        drawn_last = setup;
        gSPDisplayList(draw_list_end++, setup == DRAWN_BILLBOARDS ? billboard_setup_list : billboard_faded_setup_list);
    }
    picture = &work->sheet->pictures[work->frame];
    for (mask_s = 0; mask_s < MOST_DOUBLINGS && !(picture->width >> mask_s & 1); mask_s++) {
    }
    for (mask_t = 0; mask_t < MOST_DOUBLINGS && !(picture->height >> mask_t & 1); mask_t++) {
    }
    gDPLoadTextureBlock_4b(draw_list_end++, picture->image, G_IM_FMT_CI, picture->width, picture->height, 0, G_TX_CLAMP,
                           G_TX_CLAMP, mask_s, mask_t, 0, 0);
    gDPLoadTLUT_pal16(draw_list_end++, 0, SheetPalette(work->sheet, picture, picture->palette + work->palette));
    if (setup == DRAWN_FADED_BILLBOARDS) {
        gDPSetEnvColor(draw_list_end++, 0xFF, 0xFF, 0xFF, work->alpha);
    }
}

/*
 * WHAT IT DOES: Draws the four corners of a billboard whose picture is bound.
 * HOW: The place, the turn to the viewer, the size, the flip and the roll, then two triangles. The
 *   matrices are made at the first of the tick's drawings. One that is flipped is another part, so
 *   that it is not seen turning over between two ticks.
 * Entry: the billboard, its turn and place. Exit: nothing.
 */
static void BillboardCorners(Billboard *work, const Xform *place) {
    const void *owner;
    Mtx *matrices;
    Xform turn;

    matrices = work->matrices;
    if (matrices == NULL) {
        matrices = PictureAlloc(BOARD_MATRICES * sizeof(Mtx));
        if (matrices == NULL) {
            return;
        }
        MatrixFromXform(place, &matrices[BOARD_PLACE]);
        turn = identity_matrix;
        TurnScale(&turn, work->scale_x / 4, work->scale_y / 4, 0x2000);
        MatrixFromXform(&turn, &matrices[BOARD_SIZE]);
        turn = identity_matrix;
        if (work->flip & 1) {
            TurnY(&turn, 0x1000);
        }
        MatrixFromXform(&turn, &matrices[BOARD_FLIP]);
        turn = identity_matrix;
        TurnZ(&turn, work->roll);
        MatrixFromXform(&turn, &matrices[BOARD_ROLL]);
        work->matrices = matrices;
    }
    owner = DrawOwner(work);
    gSPMatrixOf(draw_list_end++, &matrices[BOARD_PLACE], G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW, owner, BOARD_PLACE);
    gSPMatrixFacing(draw_list_end++);
    gSPMatrixOf(draw_list_end++, &matrices[BOARD_SIZE], G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW, owner, BOARD_SIZE);
    gSPMatrixOf(draw_list_end++, &matrices[BOARD_FLIP], G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW, owner,
                BOARD_FLIP + (work->flip & 1) * BOARD_MATRICES);
    gSPMatrixOf(draw_list_end++, &matrices[BOARD_ROLL], G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW, owner, BOARD_ROLL);
    gSPVertex(draw_list_end++, work->corners, 4, 0);
    gSP2Triangles(draw_list_end++, 0, 3, 2, 2, 1, 0);
}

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
 * WHAT IT DOES: Tells how a puff of an animation behaves (draw/puffs.c).
 * Entry: the kind of sheet, the animation. Exit: its way.
 */
u8 SheetAnimationWay(s32 kind, s32 animation) {
    return sheet_kinds[kind].animations[animation].way;
}

/*
 * @routine 80008514 BillboardDraw
 * WHAT IT DOES: Draws a picture in the world, facing the viewer.
 * HOW: Not if its place is too far off. BillboardBind sets it up, BillboardCorners draws it.
 * Entry: the billboard. Exit: nothing.
 */
void BillboardDraw(Billboard *work) {
    if (PlaceTooFar(&work->at)) {
        return;
    }
    BillboardBind(work, DRAWN_BILLBOARDS);
    unturned_place.t = work->at;
    BillboardCorners(work, &unturned_place);
}

/*
 * @routine 80008D18 BillboardDrawFaded
 * WHAT IT DOES: Draws a picture that can be seen through.
 * HOW: As BillboardDraw with another set-up; the environment colour's alpha is the picture's.
 * Entry: the billboard. Exit: nothing.
 */
void BillboardDrawFaded(Billboard *work) {
    if (PlaceTooFar(&work->at)) {
        return;
    }
    BillboardBind(work, DRAWN_FADED_BILLBOARDS);
    unturned_place.t = work->at;
    BillboardCorners(work, &unturned_place);
}

/*
 * @routine 80009548 BillboardDrawTurned
 * WHAT IT DOES: Draws a picture that can be seen through on something that is turned.
 * HOW: As BillboardDrawFaded, but it takes a whole turn and place of its own.
 * Entry: the billboard. Exit: nothing.
 */
void BillboardDrawTurned(Billboard *work) {
    if (PlaceTooFar(&work->at)) {
        return;
    }
    BillboardBind(work, DRAWN_FADED_BILLBOARDS);
    BillboardCorners(work, &work->turned);
}

/*
 * @routine 80009D58 BillboardAdd
 * WHAT IT DOES: Has a picture drawn in this tick.
 * HOW: Puts it on the view's list with BillboardDraw; its matrices are to be made again.
 * Entry: the view, the billboard. Exit: nothing.
 */
void BillboardAdd(s32 view, Billboard *board) {
    board->matrices = NULL;
    DrawAdd(view, 4, BillboardDraw, board);
}

/*
 * @routine 80009D94 BillboardAddFaded
 * WHAT IT DOES: Has a picture drawn in this tick that can be seen through.
 * HOW: As BillboardAdd with BillboardDrawFaded.
 * Entry: the view, the billboard. Exit: nothing.
 */
void BillboardAddFaded(s32 view, Billboard *board) {
    board->matrices = NULL;
    DrawAdd(view, 4, BillboardDrawFaded, board);
}

/*
 * @routine 80009DD0 BillboardAddTurned
 * WHAT IT DOES: Has a picture drawn in this tick that stands turned. Nothing is known to reach it.
 * HOW: As BillboardAdd with BillboardDrawTurned.
 * Entry: the view, the billboard. Exit: nothing.
 */
void BillboardAddTurned(s32 view, Billboard *board) {
    board->matrices = NULL;
    DrawAdd(view, 4, BillboardDrawTurned, board);
}

/*
 * @routine 80009E0C SpriteSetFirstMark
 * WHAT IT DOES: Sets a sprite's first mark, which nothing here looks at. Nothing is known to reach it.
 * HOW: Sets the bit.
 * Entry: the sprite. Exit: nothing.
 */
void SpriteSetFirstMark(WorldSprite *sprite) {
    sprite->flags |= SPRITE_FLAG_1;
}

/*
 * @routine 80009E1C SpriteClearFirstMark
 * WHAT IT DOES: Clears a sprite's first mark. Nothing is known to reach it.
 * HOW: Clears the bit.
 * Entry: the sprite. Exit: nothing.
 */
void SpriteClearFirstMark(WorldSprite *sprite) {
    sprite->flags &= ~SPRITE_FLAG_1;
}

/*
 * @routine 80009E2C SpriteHasFirstMark
 * WHAT IT DOES: Tells whether a sprite's first mark is set. Nothing is known to reach it.
 * HOW: Tests the bit.
 * Entry: the sprite. Exit: 1 or 0.
 */
s32 SpriteHasFirstMark(WorldSprite *sprite) {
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
void SpriteSetSecondMark(WorldSprite *sprite) {
    sprite->flags |= SPRITE_FLAG_2;
}

/*
 * @routine 80009E48 SpriteClearSecondMark
 * WHAT IT DOES: Clears a sprite's second mark. Nothing is known to reach it.
 * HOW: Clears the bit.
 * Entry: the sprite. Exit: nothing.
 */
void SpriteClearSecondMark(WorldSprite *sprite) {
    sprite->flags &= ~SPRITE_FLAG_2;
}

/*
 * @routine 80009E58 SpriteHasSecondMark
 * WHAT IT DOES: Tells whether a sprite's second mark is set. Nothing is known to reach it.
 * HOW: Tests the bit.
 * Entry: the sprite. Exit: 1 or 0.
 */
s32 SpriteHasSecondMark(WorldSprite *sprite) {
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
s32 SpriteOpen(WorldSprite *sprite, s16 kind) {
    if (kind >= SheetKindCount()) {
        sprite->sheet = NULL;
        sprite->kind = 0;
        return 0;
    }
    sprite->sheet = SpriteSheetLoad(kind);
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
const SpriteSheet *SpriteSheetLoad(s16 kind) {
    if (kind < SheetKindCount()) {
        return LoadPacked(sheet_kinds[kind].file.file);
    }
    return NULL;
}

/*
 * @routine 80009F5C SpriteClose
 * WHAT IT DOES: Gives a sprite's sheet back.
 * HOW: Hands it on.
 * Entry: the sprite, or NULL. Exit: nothing.
 */
void SpriteClose(WorldSprite *sprite) {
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
void SpritePlay(WorldSprite *sprite, s32 speed, s16 animation, s32 times) {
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
 * WHAT IT DOES: Moves a sprite's animation on by a step; it is to be called in every tick.
 * HOW: When the step's time is up the next one comes. A step may send it back to another, or be the end, where the one
 *   before stays. The speed is not looked at.
 * Entry: the sprite, the speed. Exit: 0, 1 when it has begun again, 2 when it has ended.
 */
s32 SpriteAdvance(WorldSprite *sprite, s32 speed) {
    AnimStep *step;
    s32 result;
    s32 wrapped;

    result = PLAY_ON;
    if (!TickWhole()) {
        return result;
    }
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
void SpriteDraw(WorldSprite *sprite, s32 view, s32 x, s32 y, s32 z, s32 scale_x, s32 scale_y, s16 roll, u8 flip) {
    SpriteDrawTinted(sprite, view, x, y, z, scale_x, scale_y, roll, flip, FULL_ALPHA, 0);
}

/*
 * @routine 8000A190 SpriteDrawFaded
 * WHAT IT DOES: Draws a sprite that may be seen through.
 * HOW: Hands on with its own palette.
 * Entry: as SpriteDraw, and the alpha. Exit: nothing.
 */
void SpriteDrawFaded(WorldSprite *sprite, s32 view, s32 x, s32 y, s32 z, s32 scale_x, s32 scale_y, s16 roll, u8 flip, u8 alpha) {
    SpriteDrawTinted(sprite, view, x, y, z, scale_x, scale_y, roll, flip, alpha, 0);
}

/*
 * @routine 8000A1E4 SpriteDrawTinted
 * WHAT IT DOES: Draws a sprite as its animation stands.
 * HOW: The step's own shift is turned over with the picture. The picture's size chooses the four corners; a size that is
 *   not in the list keeps those it had. Full alpha takes the quicker way.
 * Entry: as SpriteDrawFaded, and the palette, counted from the picture's own. Exit: nothing.
 */
void SpriteDrawTinted(WorldSprite *sprite, s32 view, s32 x, s32 y, s32 z, s32 scale_x, s32 scale_y, s16 roll, u8 flip, u8 alpha, s16 palette) {
    const SheetPicture *picture;
    AnimStep *step;
    s32 side;

    side = flip ? -1 : 1;
    step = &sprite->steps[sprite->step];
    sprite->board.at.x = x + (step->x * side << 16);
    sprite->board.at.y = y + (step->y << 16);
    sprite->board.at.z = z;
    sprite->board.frame = step->picture;
    sprite->board.scale_x = scale_x >> 4;
    sprite->board.scale_y = scale_y >> 4;
    sprite->board.roll = roll;
    sprite->board.flip = flip;
    sprite->board.alpha = alpha;
    sprite->board.palette = palette;
    picture = &sprite->board.sheet->pictures[sprite->board.frame];
    switch (SIZE_OF(picture->width, picture->height)) {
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
s32 SpriteWidth(WorldSprite *sprite) {
    return sprite->sheet->pictures[sprite->number].width;
}
