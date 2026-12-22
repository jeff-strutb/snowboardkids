/* The main menu's pictures: one for each mode, the later ones over the earlier.
 * The one under the cursor is the topmost that is down. */
#include "sbk.h"

#define SPRITES MemoryAddress(loaded_blocks[0x21])   /* the menu's sprite sheet */
#define Y_SHOWN (-0x48)
#define Y_HIDDEN (-0x140)

/* A picture's tiles, as frames of the sheet. */
typedef struct Tiles {
    u16 main[16];   /* 0x00: 4 by 4, 32 wide */
    u16 right[2];   /* 0x20 */
    u16 bottom[2];  /* 0x24 */
    u16 corner;     /* 0x28 */
} Tiles; /* 0x2A */

typedef struct ModeFirstPicture {
    OBJECT_HEAD(ModeFirstPicture);
    s16 x;          /* 0x18 */
    s16 y;          /* 0x1A */
    s16 rest_x; /* 0x1C: where it stops; set and never read */
    s16 rest_y; /* 0x1E: set and never read */
    u16 picture;    /* 0x20: the mode it stands for */
    u8 state;       /* 0x22 */
    u8 timer;       /* 0x23 */
} ModeFirstPicture;

typedef struct ModePicture {
    OBJECT_HEAD(ModePicture);
    s16 x;          /* 0x18 */
    s16 y;          /* 0x1A */
    u16 picture;    /* 0x1C: the mode it stands for */
    u8 state;       /* 0x1E */
    u8 timer;       /* 0x1F */
} ModePicture;

enum { STILL, GO_UP, GO_DOWN, REST, LEAVE, GONE };

extern s16 loaded_blocks[];    /* what each loaded file is known by */
extern Tiles mode_picture_tiles[];
extern u8 menu_mode;       /* the mode the cursor is on */
extern Object *menu_object_a;  /* the menu's cursor */
extern s32 scene_signal;      /* how many pictures stand still this frame */
extern void *front_draw_list;    /* the list of things to draw */

void SheetSpriteDraw(s16 x, s16 y, void *sprites, u16 frame, s32 scaleX, s32 scaleY, s32 flip, s32 colour);
void SheetSpriteDrawFull(s16 x, s16 y, void *sprites, u16 frame, s32 flip, s32 alpha);
void SheetSpriteDrawFullInWindow(s16 x, s16 y, void *sprites, u16 frame, s32 flip, s32 alpha, s32 clipX, s32 clipY);
void *MemoryAddress(s32 file);
Object *ObjectMake();
void ObjectSetUpdate();
void ObjectFree();
void DrawQueueAdd();
void ModeBoardInit();
void ModeCursorInit();
void ModeTextInit();
void ModeHeadingInit();
void ModeMoneyInit();

/*
 * @routine 80019800 ModePictureRaceDraw
 * WHAT IT DOES: Draws the first mode's picture and the frame around all of
 *   them.
 * HOW: The picture is cut in 21 tiles: 4 by 4 of 32, then a right column, a
 *   bottom row and a corner of 64. The frame is four corners and eight
 *   sprites a side.
 * Entry: the picture. Exit: nothing.
 */
void ModePictureRaceDraw(ModeFirstPicture *o) {
    s32 i;

    for (i = 0; i < 16; i++) {
        SheetSpriteDrawFull(o->x + (i & 3) * 32, o->y + (i / 4) * 32, SPRITES, mode_picture_tiles[o->picture].main[i], 0, 0x100);
    }
    for (i = 0; i < 2; i++) {
        SheetSpriteDrawFull(o->x + 0x80, o->y + i * 64, SPRITES, mode_picture_tiles[o->picture].right[i], 0, 0x100);
        SheetSpriteDrawFull(o->x + i * 64, o->y + 0x80, SPRITES, mode_picture_tiles[o->picture].bottom[i], 0, 0x100);
    }
    SheetSpriteDrawFull(o->x + 0x80, o->y + 0x80, SPRITES, mode_picture_tiles[o->picture].corner, 0, 0x100);
    SheetSpriteDraw(o->x - 4, o->y - 4, SPRITES, 0x33, 0x20, 0x20, 0, 0);
    SheetSpriteDraw(o->x - 4, o->y + 0x8C, SPRITES, 0x38, 0x20, 0x20, 0, 0);
    SheetSpriteDraw(o->x + 0x8C, o->y - 4, SPRITES, 0x35, 0x20, 0x20, 0, 0);
    SheetSpriteDraw(o->x + 0x8C, o->y + 0x8C, SPRITES, 0x3A, 0x20, 0x20, 0, 0);
    for (i = 0; i < 8; i++) {
        SheetSpriteDraw(o->x + i * 16 + 0xC, o->y - 4, SPRITES, 0x34, 0x20, 0x20, 0, 0);
        SheetSpriteDraw(o->x + i * 16 + 0xC, o->y + 0x8C, SPRITES, 0x39, 0x20, 0x20, 0, 0);
        SheetSpriteDraw(o->x - 4, o->y + i * 16 + 0xC, SPRITES, 0x36, 0x20, 0x20, 0, 0);
        SheetSpriteDraw(o->x + 0x8C, o->y + i * 16 + 0xC, SPRITES, 0x37, 0x20, 0x20, 0, 0);
    }
}

/*
 * @routine 80019CD8 ModePictureRaceUpdate
 * WHAT IT DOES: Moves the first mode's picture: in from the right, up and
 *   down with the cursor, out to the right once a mode is chosen.
 * HOW: On its first frame it makes the text board; once in place, the cursor,
 *   the text, the heading and the money. It counts itself in scene_signal when
 *   it rests, so that the menu knows when all stand still. When out it sets
 *   the menu's stage to 2.
 * Entry: the picture. Exit: nothing; it frees itself at the end.
 */
void ModePictureRaceUpdate(ModeFirstPicture *o) {
    if (menu_mode >= o->picture && o->state != STILL && o->y != Y_SHOWN) {
        o->state = GO_DOWN;
    } else if (menu_mode < o->picture && o->state != STILL && o->y != Y_HIDDEN) {
        o->state = GO_UP;
    } else if (o->state != STILL && o->state < LEAVE) {
        o->state = REST;
    }
    switch (o->state) {
    case STILL:
        o->x -= 0x20;
        if (o->timer == 0) {
            ObjectMake(ModeBoardInit, 0, 0x63);
        }
        o->timer++;
        if (o->x < -7) {
            o->x = -8;
            o->state = REST;
            menu_object_a = ObjectMake(ModeCursorInit, 0, 0x64);
            ObjectMake(ModeTextInit, 0, 0x64);
            ObjectMake(ModeHeadingInit, 0, 0x64);
            ObjectMake(ModeMoneyInit, 0, 0x64);
        }
        break;
    case GO_UP:
        o->y -= 0x24;
        if (o->y < Y_HIDDEN + 1) {
            o->y = Y_HIDDEN;
            o->state = REST;
        }
        break;
    case GO_DOWN:
        o->y += 0x24;
        if (o->y >= Y_SHOWN) {
            o->y = Y_SHOWN;
            o->state = REST;
        }
        break;
    case REST:
        scene_signal++;
        if (riders[0].menu_stage == 1) {
            o->state = LEAVE;
        }
        break;
    case LEAVE:
        o->x += 0x20;
        if (o->x >= 0xA0) {
            o->state = GONE;
        }
        break;
    case GONE:
        riders[0].menu_stage = 2;
        break;
    }
    if (o->state == GONE && riders[0].menu_stage == 2) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, ModePictureRaceDraw, o);
    }
}

/*
 * @routine 80019FAC ModePictureRaceInit
 * WHAT IT DOES: Sets up the first mode's picture, right of the screen.
 * HOW: Its place and state, then on as ModePictureRaceUpdate.
 * Entry: the picture. Exit: nothing.
 */
void ModePictureRaceInit(ModeFirstPicture *o) {
    o->x = 0x94;
    o->y = Y_SHOWN;
    o->rest_x = -8;
    o->rest_y = -0x74;
    o->picture = 0;
    o->timer = 0;
    o->state = STILL;
    ObjectSetUpdate(o, ModePictureRaceUpdate);
}

/*
 * @routine 80019FFC ModePictureSkillDraw
 * WHAT IT DOES: Draws the skill games' picture.
 * HOW: The picture is cut in 21 tiles: 4 by 4 of 32, then a right column, a
 *   bottom row and a corner of 64. Clipped to 160 by 73 around the middle.
 * Entry: the picture. Exit: nothing.
 */
void ModePictureSkillDraw(ModePicture *o) {
    s32 i;

    for (i = 0; i < 16; i++) {
        SheetSpriteDrawFullInWindow(o->x + (i & 3) * 32, o->y + (i / 4) * 32, SPRITES, mode_picture_tiles[o->picture].main[i], 0, 0x100, 0xA0, 0x49);
    }
    for (i = 0; i < 2; i++) {
        SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + i * 64, SPRITES, mode_picture_tiles[o->picture].right[i], 0, 0x100, 0xA0, 0x49);
        SheetSpriteDrawFullInWindow(o->x + i * 64, o->y + 0x80, SPRITES, mode_picture_tiles[o->picture].bottom[i], 0, 0x100, 0xA0, 0x49);
    }
    SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + 0x80, SPRITES, mode_picture_tiles[o->picture].corner, 0, 0x100, 0xA0, 0x49);
}

/*
 * @routine 8001A270 ModePictureSkillUpdate
 * WHAT IT DOES: Moves the skill games' picture with the cursor, and out to
 *   the right once a mode is chosen.
 * HOW: Down when the cursor is on its mode or a later one, up when it is not.
 *   It counts itself in scene_signal when it rests.
 * Entry: the picture. Exit: nothing; it frees itself when it is out.
 */
void ModePictureSkillUpdate(ModePicture *o) {
    if (menu_mode >= o->picture && o->y != Y_SHOWN) {
        o->state = GO_DOWN;
    } else if (menu_mode < o->picture && o->y != Y_HIDDEN) {
        o->state = GO_UP;
    } else if (o->state < LEAVE) {
        o->state = REST;
    }
    switch (o->state) {
    case STILL:
        break;
    case GO_UP:
        o->y -= 0x24;
        if (o->y < Y_HIDDEN + 1) {
            o->y = Y_HIDDEN;
            o->state = REST;
        }
        break;
    case GO_DOWN:
        o->y += 0x24;
        if (o->y >= Y_SHOWN) {
            o->y = Y_SHOWN;
            o->state = REST;
        }
        break;
    case REST:
        scene_signal++;
        if (riders[0].menu_stage == 1) {
            if (o->y == Y_HIDDEN) {
                o->state = GONE;
            } else {
                o->state = LEAVE;
            }
        }
        break;
    case LEAVE:
        o->x += 0x20;
        if (o->x >= 0xA0) {
            o->state = GONE;
        }
        break;
    case GONE:
        break;
    }
    if (o->state == GONE) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, ModePictureSkillDraw, o);
    }
}

/*
 * @routine 8001A44C ModePictureSkillInit
 * WHAT IT DOES: Sets up the skill games' picture, above the screen.
 * HOW: Its place and which picture it shows, then on as ModePictureSkillUpdate.
 * Entry: the picture. Exit: nothing.
 */
void ModePictureSkillInit(ModePicture *o) {
    o->x = -8;
    o->y = Y_HIDDEN;
    o->picture = 1;
    o->timer = 0;
    o->state = STILL;
    ObjectSetUpdate(o, ModePictureSkillUpdate);
}

/*
 * @routine 8001A490 ModePictureTimeAttackDraw
 * WHAT IT DOES: Draws the time attack's picture.
 * HOW: The picture is cut in 21 tiles: 4 by 4 of 32, then a right column, a
 *   bottom row and a corner of 64. Clipped to 160 by 73 around the middle.
 * Entry: the picture. Exit: nothing.
 */
void ModePictureTimeAttackDraw(ModePicture *o) {
    s32 i;

    for (i = 0; i < 16; i++) {
        SheetSpriteDrawFullInWindow(o->x + (i & 3) * 32, o->y + (i / 4) * 32, SPRITES, mode_picture_tiles[o->picture].main[i], 0, 0x100, 0xA0, 0x49);
    }
    for (i = 0; i < 2; i++) {
        SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + i * 64, SPRITES, mode_picture_tiles[o->picture].right[i], 0, 0x100, 0xA0, 0x49);
        SheetSpriteDrawFullInWindow(o->x + i * 64, o->y + 0x80, SPRITES, mode_picture_tiles[o->picture].bottom[i], 0, 0x100, 0xA0, 0x49);
    }
    SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + 0x80, SPRITES, mode_picture_tiles[o->picture].corner, 0, 0x100, 0xA0, 0x49);
}

/*
 * @routine 8001A704 ModePictureTimeAttackUpdate
 * WHAT IT DOES: Moves the time attack's picture with the cursor, and out to
 *   the right once a mode is chosen.
 * HOW: Down when the cursor is on its mode or a later one, up when it is not.
 *   It counts itself in scene_signal when it rests.
 * Entry: the picture. Exit: nothing; it frees itself when it is out.
 */
void ModePictureTimeAttackUpdate(ModePicture *o) {
    if (menu_mode >= o->picture && o->y != Y_SHOWN) {
        o->state = GO_DOWN;
    } else if (menu_mode < o->picture && o->y != Y_HIDDEN) {
        o->state = GO_UP;
    } else if (o->state < LEAVE) {
        o->state = REST;
    }
    switch (o->state) {
    case STILL:
        break;
    case GO_UP:
        o->y -= 0x24;
        if (o->y < Y_HIDDEN + 1) {
            o->y = Y_HIDDEN;
            o->state = REST;
        }
        break;
    case GO_DOWN:
        o->y += 0x24;
        if (o->y >= Y_SHOWN) {
            o->y = Y_SHOWN;
            o->state = REST;
        }
        break;
    case REST:
        scene_signal++;
        if (riders[0].menu_stage == 1) {
            if (o->y == Y_HIDDEN) {
                o->state = GONE;
            } else {
                o->state = LEAVE;
            }
        }
        break;
    case LEAVE:
        o->x += 0x20;
        if (o->x >= 0xA0) {
            o->state = GONE;
        }
        break;
    case GONE:
        break;
    }
    if (o->state == GONE) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, ModePictureTimeAttackDraw, o);
    }
}

/*
 * @routine 8001A8E0 ModePictureTimeAttackInit
 * WHAT IT DOES: Sets up the time attack's picture, above the screen.
 * HOW: Its place and which picture it shows, then on as ModePictureTimeAttackUpdate.
 * Entry: the picture. Exit: nothing.
 */
void ModePictureTimeAttackInit(ModePicture *o) {
    o->x = -8;
    o->y = Y_HIDDEN;
    o->picture = 2;
    o->timer = 0;
    o->state = STILL;
    ObjectSetUpdate(o, ModePictureTimeAttackUpdate);
}

/*
 * @routine 8001A924 ModePictureShopDraw
 * WHAT IT DOES: Draws the board shop's picture.
 * HOW: The picture is cut in 21 tiles: 4 by 4 of 32, then a right column, a
 *   bottom row and a corner of 64. Clipped to 160 by 73 around the middle.
 * Entry: the picture. Exit: nothing.
 */
void ModePictureShopDraw(ModePicture *o) {
    s32 i;

    for (i = 0; i < 16; i++) {
        SheetSpriteDrawFullInWindow(o->x + (i & 3) * 32, o->y + (i / 4) * 32, SPRITES, mode_picture_tiles[o->picture].main[i], 0, 0x100, 0xA0, 0x49);
    }
    for (i = 0; i < 2; i++) {
        SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + i * 64, SPRITES, mode_picture_tiles[o->picture].right[i], 0, 0x100, 0xA0, 0x49);
        SheetSpriteDrawFullInWindow(o->x + i * 64, o->y + 0x80, SPRITES, mode_picture_tiles[o->picture].bottom[i], 0, 0x100, 0xA0, 0x49);
    }
    SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + 0x80, SPRITES, mode_picture_tiles[o->picture].corner, 0, 0x100, 0xA0, 0x49);
}

/*
 * @routine 8001AB98 ModePictureShopUpdate
 * WHAT IT DOES: Moves the board shop's picture with the cursor, and out to
 *   the right once a mode is chosen.
 * HOW: Down when the cursor is on its mode or a later one, up when it is not.
 *   It counts itself in scene_signal when it rests.
 * Entry: the picture. Exit: nothing; it frees itself when it is out.
 */
void ModePictureShopUpdate(ModePicture *o) {
    if (menu_mode >= o->picture && o->y != Y_SHOWN) {
        o->state = GO_DOWN;
    } else if (menu_mode < o->picture && o->y != Y_HIDDEN) {
        o->state = GO_UP;
    } else if (o->state < LEAVE) {
        o->state = REST;
    }
    switch (o->state) {
    case STILL:
        break;
    case GO_UP:
        o->y -= 0x24;
        if (o->y < Y_HIDDEN + 1) {
            o->y = Y_HIDDEN;
            o->state = REST;
        }
        break;
    case GO_DOWN:
        o->y += 0x24;
        if (o->y >= Y_SHOWN) {
            o->y = Y_SHOWN;
            o->state = REST;
        }
        break;
    case REST:
        scene_signal++;
        if (riders[0].menu_stage == 1) {
            if (o->y == Y_HIDDEN) {
                o->state = GONE;
            } else {
                o->state = LEAVE;
            }
        }
        break;
    case LEAVE:
        o->x += 0x20;
        if (o->x >= 0xA0) {
            o->state = GONE;
        }
        break;
    case GONE:
        break;
    }
    if (o->state == GONE) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, ModePictureShopDraw, o);
    }
}

/*
 * @routine 8001AD74 ModePictureShopInit
 * WHAT IT DOES: Sets up the board shop's picture, above the screen.
 * HOW: Its place and which picture it shows, then on as ModePictureShopUpdate.
 * Entry: the picture. Exit: nothing.
 */
void ModePictureShopInit(ModePicture *o) {
    o->x = -8;
    o->y = Y_HIDDEN;
    o->picture = 3;
    o->timer = 0;
    o->state = STILL;
    ObjectSetUpdate(o, ModePictureShopUpdate);
}

/*
 * @routine 8001ADB8 ModePictureSaveDraw
 * WHAT IT DOES: Draws the picture of saving the game.
 * HOW: The picture is cut in 21 tiles: 4 by 4 of 32, then a right column, a
 *   bottom row and a corner of 64. Clipped to 160 by 73 around the middle.
 * Entry: the picture. Exit: nothing.
 */
void ModePictureSaveDraw(ModePicture *o) {
    s32 i;

    for (i = 0; i < 16; i++) {
        SheetSpriteDrawFullInWindow(o->x + (i & 3) * 32, o->y + (i / 4) * 32, SPRITES, mode_picture_tiles[o->picture].main[i], 0, 0x100, 0xA0, 0x49);
    }
    for (i = 0; i < 2; i++) {
        SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + i * 64, SPRITES, mode_picture_tiles[o->picture].right[i], 0, 0x100, 0xA0, 0x49);
        SheetSpriteDrawFullInWindow(o->x + i * 64, o->y + 0x80, SPRITES, mode_picture_tiles[o->picture].bottom[i], 0, 0x100, 0xA0, 0x49);
    }
    SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + 0x80, SPRITES, mode_picture_tiles[o->picture].corner, 0, 0x100, 0xA0, 0x49);
}

/*
 * @routine 8001B02C ModePictureSaveUpdate
 * WHAT IT DOES: Moves the picture of saving the game with the cursor, and out
 *   to the right once a mode is chosen.
 * HOW: As the others. The last to run, it first sets the count in scene_signal
 *   back to 0.
 * Entry: the picture. Exit: nothing; it frees itself when it is out.
 */
void ModePictureSaveUpdate(ModePicture *o) {
    scene_signal = 0;
    if (menu_mode >= o->picture && o->y != Y_SHOWN) {
        o->state = GO_DOWN;
    } else if (menu_mode < o->picture && o->y != Y_HIDDEN) {
        o->state = GO_UP;
    } else if (o->state < LEAVE) {
        o->state = REST;
    }
    switch (o->state) {
    case STILL:
        break;
    case GO_UP:
        o->y -= 0x24;
        if (o->y < Y_HIDDEN + 1) {
            o->y = Y_HIDDEN;
            o->state = REST;
        }
        break;
    case GO_DOWN:
        o->y += 0x24;
        if (o->y >= Y_SHOWN) {
            o->y = Y_SHOWN;
            o->state = REST;
        }
        break;
    case REST:
        scene_signal++;
        if (riders[0].menu_stage == 1) {
            if (o->y == Y_HIDDEN) {
                o->state = GONE;
            } else {
                o->state = LEAVE;
            }
        }
        break;
    case LEAVE:
        o->x += 0x20;
        if (o->x >= 0xA0) {
            o->state = GONE;
        }
        break;
    case GONE:
        break;
    }
    if (o->state == GONE) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, ModePictureSaveDraw, o);
    }
}

/*
 * @routine 8001B210 ModePictureSaveInit
 * WHAT IT DOES: Sets up the picture of saving the game, above the screen.
 * HOW: Its place and which picture it shows, then on as ModePictureSaveUpdate.
 * Entry: the picture. Exit: nothing.
 */
void ModePictureSaveInit(ModePicture *o) {
    o->x = -8;
    o->y = Y_HIDDEN;
    o->picture = 4;
    o->timer = 0;
    o->state = STILL;
    ObjectSetUpdate(o, ModePictureSaveUpdate);
}
