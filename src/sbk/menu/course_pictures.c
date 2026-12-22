/* The course menu's pictures: one for each course and one for the way back,
 * the later ones over the earlier. */
#include "sbk.h"

#define SPRITES MemoryAddress(loaded_blocks[0x21])   /* the menu's sprite sheet */
#define Y_SHOWN (-0x48)
#define Y_HIDDEN (-0x140)
#define TRICK_PICTURE 9
#define RETURN_PICTURE 10

/* A picture's tiles, as frames of the sheet. */
typedef struct Tiles {
    u16 main[16];   /* 0x00: 4 by 4, 32 wide */
    u16 right[2];   /* 0x20 */
    u16 bottom[2];  /* 0x24 */
    u16 corner;     /* 0x28 */
} Tiles; /* 0x2A */

typedef struct CoursePicture {
    OBJECT_HEAD(CoursePicture);
    s16 x;          /* 0x18 */
    s16 y;          /* 0x1A */
    u16 picture;    /* 0x1C: the place in the list it stands for */
    u8 state;       /* 0x1E */
    u8 timer;       /* 0x1F */
} CoursePicture;

typedef struct ReturnPicture {
    OBJECT_HEAD(ReturnPicture);
    s16 x;          /* 0x18 */
    s16 y;          /* 0x1A */
    s16 picture; /* set to 0 and never read; the number the others have */
    u16 bounce;     /* 0x1E: how high it bounces when it lands */
    u16 pad20;
    u8 state;       /* 0x22 */
    u8 timer;       /* 0x23 */
} ReturnPicture;

/* What the parts of the course menu tell each other. */
typedef struct CourseMenu {
    u8 cursor;          /* 0: the cursor's state */
    u8 confirm;         /* 1: the course text's */
    u8 picture;         /* 2: the first picture's */
    s16 cursor_alpha;   /* 4 */
    u8 cursor_phase;    /* 6 */
    u8 confirm_phase;   /* 7 */
} CourseMenu;

enum { STILL, GO_UP, GO_DOWN, REST, STAY, LEAVE };

/* the first picture: */
#define OUT 6
#define GONE 7
/* the last picture: */
#define BOUNCE_UP 6
#define BOUNCE_DOWN 7

extern s16 loaded_blocks[];    /* what each loaded file is known by */
extern Tiles course_picture_tiles[];
extern u8 menu_mode;       /* the mode chosen in the main menu */
extern Object *menu_object_a;  /* the menu's cursor */
extern u16 course_count;      /* how many courses the list has */
extern CourseMenu course_menu;
extern s16 course;      /* the place in the list the cursor is on */
extern u8 skill_game;       /* which skill game */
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
void CourseCursorInit();
void CourseHeadingInit();
void CourseFactsInit();

/*
 * @routine 8001D2F0 CoursePictureFirstDraw
 * WHAT IT DOES: Draws the first course's picture and the frame around all of
 *   them.
 * HOW: The trick game has a picture of its own. 21 tiles: 4 by 4 of 32, then
 *   a right column, a bottom row and a corner of 64. The frame is four
 *   corners and eight sprites a side.
 * Entry: the picture. Exit: nothing.
 */
void CoursePictureFirstDraw(Object *object) {
    CoursePicture *o = (CoursePicture *)object;
    s32 i;
    u16 picture;

    if (menu_mode == 1 && skill_game == 2) {
        picture = TRICK_PICTURE;
    } else {
        picture = o->picture;
    }
    for (i = 0; i < 16; i++) {
        SheetSpriteDrawFull(o->x + (i & 3) * 32, o->y + (i / 4) * 32, SPRITES, course_picture_tiles[picture].main[i], 0, 0x100);
    }
    for (i = 0; i < 2; i++) {
        SheetSpriteDrawFull(o->x + 0x80, o->y + i * 64, SPRITES, course_picture_tiles[picture].right[i], 0, 0x100);
        SheetSpriteDrawFull(o->x + i * 64, o->y + 0x80, SPRITES, course_picture_tiles[picture].bottom[i], 0, 0x100);
    }
    SheetSpriteDrawFull(o->x + 0x80, o->y + 0x80, SPRITES, course_picture_tiles[picture].corner, 0, 0x100);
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
 * @routine 8001D7B8 CoursePictureFirstUpdate
 * WHAT IT DOES: Moves the first course's picture: in from the right, up and
 *   down with the cursor, out when the menu is left.
 * HOW: Takes a state another part left for it in course_menu and leaves its
 *   own there. Once in place it makes the cursor, the heading and the
 *   course's facts. It answers the menu's stage 5 with 6, and sets 8 when it
 *   is out.
 * Entry: the picture. Exit: nothing; it frees itself at the end.
 */
void CoursePictureFirstUpdate(CoursePicture *o) {
    if (course >= o->picture && o->state != STILL && o->y != Y_SHOWN) {
        o->state = GO_DOWN;
    } else if (course < o->picture && o->state != STILL && o->y != Y_HIDDEN) {
        o->state = GO_UP;
    } else if (o->state != STILL && o->state < STAY) {
        o->state = REST;
    }
    if (course_menu.picture != o->state) {
        o->state = course_menu.picture;
    }
    switch (o->state) {
    case STILL:
        o->x -= 0x26;
        if (o->x < -7) {
            o->x = -8;
            o->state = REST;
            menu_object_a = ObjectMake(CourseCursorInit, 0, 0x64);
            ObjectMake(CourseHeadingInit, 0, 0x62);
            ObjectMake(CourseFactsInit, 0, 0x62);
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
            o->state = STAY;
        }
        if (riders[0].menu_stage == 7) {
            o->state = LEAVE;
        }
        break;
    case STAY:
        if (riders[0].menu_stage == 5) {
            o->state = REST;
            riders[0].menu_stage = 6;
        }
        if (riders[0].menu_stage == 7) {
            o->state = LEAVE;
        }
        break;
    case LEAVE:
        o->x += 0x20;
        if (o->x >= 0x94) {
            o->state = OUT;
        }
        break;
    case OUT:
        o->state = GONE;
        riders[0].menu_stage = 8;
        break;
    }
    course_menu.picture = o->state;
    if (o->state == GONE) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, CoursePictureFirstDraw, o);
    }
}

/*
 * @routine 8001DACC CoursePictureFirstInit
 * WHAT IT DOES: Sets up the first course's picture, right of the screen.
 * HOW: Its place and state, then on as CoursePictureFirstUpdate.
 * Entry: the picture. Exit: nothing.
 */
void CoursePictureFirstInit(CoursePicture *o) {
    o->x = 0x96;
    o->y = Y_SHOWN;
    o->picture = 0;
    o->timer = 0;
    o->state = STILL;
    ObjectSetUpdate(o, CoursePictureFirstUpdate);
}

/*
 * @routine 8001DB0C CoursePictureSecondDraw
 * WHAT IT DOES: Draws the second course's picture.
 * HOW: The picture is cut in 21 tiles: 4 by 4 of 32, then a right column, a
 *   bottom row and a corner of 64. Clipped to 160 by 73 around the middle.
 * Entry: the picture. Exit: nothing.
 */
void CoursePictureSecondDraw(CoursePicture *o) {
    s32 i;

    for (i = 0; i < 16; i++) {
        SheetSpriteDrawFullInWindow(o->x + (i & 3) * 32, o->y + (i / 4) * 32, SPRITES, course_picture_tiles[o->picture].main[i], 0, 0x100, 0xA0, 0x49);
    }
    for (i = 0; i < 2; i++) {
        SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + i * 64, SPRITES, course_picture_tiles[o->picture].right[i], 0, 0x100, 0xA0, 0x49);
        SheetSpriteDrawFullInWindow(o->x + i * 64, o->y + 0x80, SPRITES, course_picture_tiles[o->picture].bottom[i], 0, 0x100, 0xA0, 0x49);
    }
    SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + 0x80, SPRITES, course_picture_tiles[o->picture].corner, 0, 0x100, 0xA0, 0x49);
}

/*
 * @routine 8001DD80 CoursePictureSecondUpdate
 * WHAT IT DOES: Moves the second course's picture with the cursor, and out to
 *   the right when the menu is left.
 * HOW: Down when the cursor is on its course or a later one, up when it is
 *   not. It counts itself in scene_signal when it rests, and follows the menu's
 *   stage: 1 stay, 5 go on, 7 leave. State 6 goes to 7, where it is never
 *   freed; nothing sets 6.
 * Entry: the picture. Exit: nothing; it frees itself when it is out.
 */
void CoursePictureSecondUpdate(CoursePicture *o) {
    if (course >= o->picture && o->y != Y_SHOWN) {
        o->state = GO_DOWN;
    } else if (course < o->picture && o->y != Y_HIDDEN) {
        o->state = GO_UP;
    } else if (o->state < STAY) {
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
            o->state = STAY;
        }
        if (riders[0].menu_stage == 7) {
            o->state = LEAVE;
        }
        break;
    case STAY:
        if (riders[0].menu_stage == 5) {
            o->state = REST;
        }
        if (riders[0].menu_stage == 7) {
            o->state = LEAVE;
        }
        break;
    case LEAVE:
        o->x += 0x20;
        break;
    case OUT:
        o->state = GONE;
        break;
    }
    if (o->state == LEAVE && o->x >= 0x94) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, CoursePictureSecondDraw, o);
    }
}

/*
 * @routine 8001DFA0 CoursePictureSecondInit
 * WHAT IT DOES: Sets up the second course's picture, above the screen.
 * HOW: Its place and which picture it shows, then on as CoursePictureSecondUpdate.
 * Entry: the picture. Exit: nothing.
 */
void CoursePictureSecondInit(CoursePicture *o) {
    o->x = -8;
    o->y = Y_HIDDEN;
    o->picture = 1;
    o->timer = 0;
    o->state = STILL;
    ObjectSetUpdate(o, CoursePictureSecondUpdate);
}

/*
 * @routine 8001DFE4 CoursePictureThirdDraw
 * WHAT IT DOES: Draws the third course's picture.
 * HOW: The picture is cut in 21 tiles: 4 by 4 of 32, then a right column, a
 *   bottom row and a corner of 64. Clipped to 160 by 73 around the middle.
 * Entry: the picture. Exit: nothing.
 */
void CoursePictureThirdDraw(CoursePicture *o) {
    s32 i;

    for (i = 0; i < 16; i++) {
        SheetSpriteDrawFullInWindow(o->x + (i & 3) * 32, o->y + (i / 4) * 32, SPRITES, course_picture_tiles[o->picture].main[i], 0, 0x100, 0xA0, 0x49);
    }
    for (i = 0; i < 2; i++) {
        SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + i * 64, SPRITES, course_picture_tiles[o->picture].right[i], 0, 0x100, 0xA0, 0x49);
        SheetSpriteDrawFullInWindow(o->x + i * 64, o->y + 0x80, SPRITES, course_picture_tiles[o->picture].bottom[i], 0, 0x100, 0xA0, 0x49);
    }
    SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + 0x80, SPRITES, course_picture_tiles[o->picture].corner, 0, 0x100, 0xA0, 0x49);
}

/*
 * @routine 8001E258 CoursePictureThirdUpdate
 * WHAT IT DOES: Moves the third course's picture with the cursor, and out to
 *   the right when the menu is left.
 * HOW: Down when the cursor is on its course or a later one, up when it is
 *   not. It counts itself in scene_signal when it rests, and follows the menu's
 *   stage: 1 stay, 5 go on, 7 leave.
 * Entry: the picture. Exit: nothing; it frees itself when it is out.
 */
void CoursePictureThirdUpdate(CoursePicture *o) {
    if (course >= o->picture && o->y != Y_SHOWN) {
        o->state = GO_DOWN;
    } else if (course < o->picture && o->y != Y_HIDDEN) {
        o->state = GO_UP;
    } else if (o->state < STAY) {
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
            o->state = STAY;
        }
        if (riders[0].menu_stage == 7) {
            o->state = LEAVE;
        }
        break;
    case STAY:
        if (riders[0].menu_stage == 5) {
            o->state = REST;
        }
        if (riders[0].menu_stage == 7) {
            o->state = LEAVE;
        }
        break;
    case LEAVE:
        o->x += 0x20;
        break;
    }
    if (o->state == LEAVE && o->x >= 0x94) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, CoursePictureThirdDraw, o);
    }
}

/*
 * @routine 8001E468 CoursePictureThirdInit
 * WHAT IT DOES: Sets up the third course's picture, above the screen.
 * HOW: Its place and which picture it shows, then on as CoursePictureThirdUpdate.
 * Entry: the picture. Exit: nothing.
 */
void CoursePictureThirdInit(CoursePicture *o) {
    o->x = -8;
    o->y = Y_HIDDEN;
    o->picture = 2;
    o->timer = 0;
    o->state = STILL;
    ObjectSetUpdate(o, CoursePictureThirdUpdate);
}

/*
 * @routine 8001E4AC CoursePictureFourthDraw
 * WHAT IT DOES: Draws the fourth course's picture.
 * HOW: The picture is cut in 21 tiles: 4 by 4 of 32, then a right column, a
 *   bottom row and a corner of 64. Clipped to 160 by 73 around the middle.
 * Entry: the picture. Exit: nothing.
 */
void CoursePictureFourthDraw(CoursePicture *o) {
    s32 i;

    for (i = 0; i < 16; i++) {
        SheetSpriteDrawFullInWindow(o->x + (i & 3) * 32, o->y + (i / 4) * 32, SPRITES, course_picture_tiles[o->picture].main[i], 0, 0x100, 0xA0, 0x49);
    }
    for (i = 0; i < 2; i++) {
        SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + i * 64, SPRITES, course_picture_tiles[o->picture].right[i], 0, 0x100, 0xA0, 0x49);
        SheetSpriteDrawFullInWindow(o->x + i * 64, o->y + 0x80, SPRITES, course_picture_tiles[o->picture].bottom[i], 0, 0x100, 0xA0, 0x49);
    }
    SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + 0x80, SPRITES, course_picture_tiles[o->picture].corner, 0, 0x100, 0xA0, 0x49);
}

/*
 * @routine 8001E720 CoursePictureFourthUpdate
 * WHAT IT DOES: Moves the fourth course's picture with the cursor, and out to
 *   the right when the menu is left.
 * HOW: Down when the cursor is on its course or a later one, up when it is
 *   not. It counts itself in scene_signal when it rests, and follows the menu's
 *   stage: 1 stay, 5 go on, 7 leave.
 * Entry: the picture. Exit: nothing; it frees itself when it is out.
 */
void CoursePictureFourthUpdate(CoursePicture *o) {
    if (course >= o->picture && o->y != Y_SHOWN) {
        o->state = GO_DOWN;
    } else if (course < o->picture && o->y != Y_HIDDEN) {
        o->state = GO_UP;
    } else if (o->state < STAY) {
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
            o->state = STAY;
        }
        if (riders[0].menu_stage == 7) {
            o->state = LEAVE;
        }
        break;
    case STAY:
        if (riders[0].menu_stage == 5) {
            o->state = REST;
        }
        if (riders[0].menu_stage == 7) {
            o->state = LEAVE;
        }
        break;
    case LEAVE:
        o->x += 0x20;
        break;
    }
    if (o->state == LEAVE && o->x >= 0x94) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, CoursePictureFourthDraw, o);
    }
}

/*
 * @routine 8001E930 CoursePictureFourthInit
 * WHAT IT DOES: Sets up the fourth course's picture, above the screen.
 * HOW: Its place and which picture it shows, then on as CoursePictureFourthUpdate.
 * Entry: the picture. Exit: nothing.
 */
void CoursePictureFourthInit(CoursePicture *o) {
    o->x = -8;
    o->y = Y_HIDDEN;
    o->picture = 3;
    o->timer = 0;
    o->state = STILL;
    ObjectSetUpdate(o, CoursePictureFourthUpdate);
}

/*
 * @routine 8001E974 CoursePictureFifthDraw
 * WHAT IT DOES: Draws the fifth course's picture.
 * HOW: The picture is cut in 21 tiles: 4 by 4 of 32, then a right column, a
 *   bottom row and a corner of 64. Clipped to 160 by 73 around the middle.
 * Entry: the picture. Exit: nothing.
 */
void CoursePictureFifthDraw(CoursePicture *o) {
    s32 i;

    for (i = 0; i < 16; i++) {
        SheetSpriteDrawFullInWindow(o->x + (i & 3) * 32, o->y + (i / 4) * 32, SPRITES, course_picture_tiles[o->picture].main[i], 0, 0x100, 0xA0, 0x49);
    }
    for (i = 0; i < 2; i++) {
        SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + i * 64, SPRITES, course_picture_tiles[o->picture].right[i], 0, 0x100, 0xA0, 0x49);
        SheetSpriteDrawFullInWindow(o->x + i * 64, o->y + 0x80, SPRITES, course_picture_tiles[o->picture].bottom[i], 0, 0x100, 0xA0, 0x49);
    }
    SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + 0x80, SPRITES, course_picture_tiles[o->picture].corner, 0, 0x100, 0xA0, 0x49);
}

/*
 * @routine 8001EBE8 CoursePictureFifthUpdate
 * WHAT IT DOES: Moves the fifth course's picture with the cursor, and out to
 *   the right when the menu is left.
 * HOW: Down when the cursor is on its course or a later one, up when it is
 *   not. It counts itself in scene_signal when it rests, and follows the menu's
 *   stage: 1 stay, 5 go on, 7 leave.
 * Entry: the picture. Exit: nothing; it frees itself when it is out.
 */
void CoursePictureFifthUpdate(CoursePicture *o) {
    if (course >= o->picture && o->y != Y_SHOWN) {
        o->state = GO_DOWN;
    } else if (course < o->picture && o->y != Y_HIDDEN) {
        o->state = GO_UP;
    } else if (o->state < STAY) {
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
            o->state = STAY;
        }
        if (riders[0].menu_stage == 7) {
            o->state = LEAVE;
        }
        break;
    case STAY:
        if (riders[0].menu_stage == 5) {
            o->state = REST;
        }
        if (riders[0].menu_stage == 7) {
            o->state = LEAVE;
        }
        break;
    case LEAVE:
        o->x += 0x20;
        break;
    }
    if (o->state == LEAVE && o->x >= 0x94) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, CoursePictureFifthDraw, o);
    }
}

/*
 * @routine 8001EDF8 CoursePictureFifthInit
 * WHAT IT DOES: Sets up the fifth course's picture, above the screen.
 * HOW: Its place and which picture it shows, then on as CoursePictureFifthUpdate.
 * Entry: the picture. Exit: nothing.
 */
void CoursePictureFifthInit(CoursePicture *o) {
    o->x = -8;
    o->y = Y_HIDDEN;
    o->picture = 4;
    o->timer = 0;
    o->state = STILL;
    ObjectSetUpdate(o, CoursePictureFifthUpdate);
}

/*
 * @routine 8001EE3C CoursePictureSixthDraw
 * WHAT IT DOES: Draws the sixth course's picture.
 * HOW: The picture is cut in 21 tiles: 4 by 4 of 32, then a right column, a
 *   bottom row and a corner of 64. Clipped to 160 by 73 around the middle.
 * Entry: the picture. Exit: nothing.
 */
void CoursePictureSixthDraw(CoursePicture *o) {
    s32 i;

    for (i = 0; i < 16; i++) {
        SheetSpriteDrawFullInWindow(o->x + (i & 3) * 32, o->y + (i / 4) * 32, SPRITES, course_picture_tiles[o->picture].main[i], 0, 0x100, 0xA0, 0x49);
    }
    for (i = 0; i < 2; i++) {
        SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + i * 64, SPRITES, course_picture_tiles[o->picture].right[i], 0, 0x100, 0xA0, 0x49);
        SheetSpriteDrawFullInWindow(o->x + i * 64, o->y + 0x80, SPRITES, course_picture_tiles[o->picture].bottom[i], 0, 0x100, 0xA0, 0x49);
    }
    SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + 0x80, SPRITES, course_picture_tiles[o->picture].corner, 0, 0x100, 0xA0, 0x49);
}

/*
 * @routine 8001F0B0 CoursePictureSixthUpdate
 * WHAT IT DOES: Moves the sixth course's picture with the cursor, and out to
 *   the right when the menu is left.
 * HOW: Down when the cursor is on its course or a later one, up when it is
 *   not. It counts itself in scene_signal when it rests, and follows the menu's
 *   stage: 1 stay, 5 go on, 7 leave.
 * Entry: the picture. Exit: nothing; it frees itself when it is out.
 */
void CoursePictureSixthUpdate(CoursePicture *o) {
    if (course >= o->picture && o->y != Y_SHOWN) {
        o->state = GO_DOWN;
    } else if (course < o->picture && o->y != Y_HIDDEN) {
        o->state = GO_UP;
    } else if (o->state < STAY) {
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
            o->state = STAY;
        }
        if (riders[0].menu_stage == 7) {
            o->state = LEAVE;
        }
        break;
    case STAY:
        if (riders[0].menu_stage == 5) {
            o->state = REST;
        }
        if (riders[0].menu_stage == 7) {
            o->state = LEAVE;
        }
        break;
    case LEAVE:
        o->x += 0x20;
        break;
    }
    if (o->state == LEAVE && o->x >= 0x94) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, CoursePictureSixthDraw, o);
    }
}

/*
 * @routine 8001F2C0 CoursePictureSixthInit
 * WHAT IT DOES: Sets up the sixth course's picture, above the screen.
 * HOW: Its place and which picture it shows, then on as CoursePictureSixthUpdate.
 * Entry: the picture. Exit: nothing.
 */
void CoursePictureSixthInit(CoursePicture *o) {
    o->x = -8;
    o->y = Y_HIDDEN;
    o->picture = 5;
    o->timer = 0;
    o->state = STILL;
    ObjectSetUpdate(o, CoursePictureSixthUpdate);
}

/*
 * @routine 8001F304 CoursePictureSeventhDraw
 * WHAT IT DOES: Draws the seventh course's picture.
 * HOW: The picture is cut in 21 tiles: 4 by 4 of 32, then a right column, a
 *   bottom row and a corner of 64. Clipped to 160 by 73 around the middle.
 * Entry: the picture. Exit: nothing.
 */
void CoursePictureSeventhDraw(CoursePicture *o) {
    s32 i;

    for (i = 0; i < 16; i++) {
        SheetSpriteDrawFullInWindow(o->x + (i & 3) * 32, o->y + (i / 4) * 32, SPRITES, course_picture_tiles[o->picture].main[i], 0, 0x100, 0xA0, 0x49);
    }
    for (i = 0; i < 2; i++) {
        SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + i * 64, SPRITES, course_picture_tiles[o->picture].right[i], 0, 0x100, 0xA0, 0x49);
        SheetSpriteDrawFullInWindow(o->x + i * 64, o->y + 0x80, SPRITES, course_picture_tiles[o->picture].bottom[i], 0, 0x100, 0xA0, 0x49);
    }
    SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + 0x80, SPRITES, course_picture_tiles[o->picture].corner, 0, 0x100, 0xA0, 0x49);
}

/*
 * @routine 8001F578 CoursePictureSeventhUpdate
 * WHAT IT DOES: Moves the seventh course's picture with the cursor, and out
 *   to the right when the menu is left.
 * HOW: Down when the cursor is on its course or a later one, up when it is
 *   not. It counts itself in scene_signal when it rests, and follows the menu's
 *   stage: 1 stay, 5 go on, 7 leave.
 * Entry: the picture. Exit: nothing; it frees itself when it is out.
 */
void CoursePictureSeventhUpdate(CoursePicture *o) {
    if (course >= o->picture && o->y != Y_SHOWN) {
        o->state = GO_DOWN;
    } else if (course < o->picture && o->y != Y_HIDDEN) {
        o->state = GO_UP;
    } else if (o->state < STAY) {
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
            o->state = STAY;
        }
        if (riders[0].menu_stage == 7) {
            o->state = LEAVE;
        }
        break;
    case STAY:
        if (riders[0].menu_stage == 5) {
            o->state = REST;
        }
        if (riders[0].menu_stage == 7) {
            o->state = LEAVE;
        }
        break;
    case LEAVE:
        o->x += 0x20;
        break;
    }
    if (o->state == LEAVE && o->x >= 0x94) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, CoursePictureSeventhDraw, o);
    }
}

/*
 * @routine 8001F788 CoursePictureSeventhInit
 * WHAT IT DOES: Sets up the seventh course's picture, above the screen.
 * HOW: Its place and which picture it shows, then on as CoursePictureSeventhUpdate.
 * Entry: the picture. Exit: nothing.
 */
void CoursePictureSeventhInit(CoursePicture *o) {
    o->x = -8;
    o->y = Y_HIDDEN;
    o->picture = 6;
    o->timer = 0;
    o->state = STILL;
    ObjectSetUpdate(o, CoursePictureSeventhUpdate);
}

/*
 * @routine 8001F7CC CoursePictureEighthDraw
 * WHAT IT DOES: Draws the eighth course's picture.
 * HOW: The picture is cut in 21 tiles: 4 by 4 of 32, then a right column, a
 *   bottom row and a corner of 64. Clipped to 160 by 73 around the middle.
 * Entry: the picture. Exit: nothing.
 */
void CoursePictureEighthDraw(CoursePicture *o) {
    s32 i;

    for (i = 0; i < 16; i++) {
        SheetSpriteDrawFullInWindow(o->x + (i & 3) * 32, o->y + (i / 4) * 32, SPRITES, course_picture_tiles[o->picture].main[i], 0, 0x100, 0xA0, 0x49);
    }
    for (i = 0; i < 2; i++) {
        SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + i * 64, SPRITES, course_picture_tiles[o->picture].right[i], 0, 0x100, 0xA0, 0x49);
        SheetSpriteDrawFullInWindow(o->x + i * 64, o->y + 0x80, SPRITES, course_picture_tiles[o->picture].bottom[i], 0, 0x100, 0xA0, 0x49);
    }
    SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + 0x80, SPRITES, course_picture_tiles[o->picture].corner, 0, 0x100, 0xA0, 0x49);
}

/*
 * @routine 8001FA40 CoursePictureEighthUpdate
 * WHAT IT DOES: Moves the eighth course's picture with the cursor, and out to
 *   the right when the menu is left.
 * HOW: Down when the cursor is on its course or a later one, up when it is
 *   not. It counts itself in scene_signal when it rests, and follows the menu's
 *   stage: 1 stay, 5 go on, 7 leave.
 * Entry: the picture. Exit: nothing; it frees itself when it is out.
 */
void CoursePictureEighthUpdate(CoursePicture *o) {
    if (course >= o->picture && o->y != Y_SHOWN) {
        o->state = GO_DOWN;
    } else if (course < o->picture && o->y != Y_HIDDEN) {
        o->state = GO_UP;
    } else if (o->state < STAY) {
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
            o->state = STAY;
        }
        if (riders[0].menu_stage == 7) {
            o->state = LEAVE;
        }
        break;
    case STAY:
        if (riders[0].menu_stage == 5) {
            o->state = REST;
        }
        if (riders[0].menu_stage == 7) {
            o->state = LEAVE;
        }
        break;
    case LEAVE:
        o->x += 0x20;
        break;
    }
    if (o->state == LEAVE && o->x >= 0x94) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, CoursePictureEighthDraw, o);
    }
}

/*
 * @routine 8001FC50 CoursePictureEighthInit
 * WHAT IT DOES: Sets up the eighth course's picture, above the screen.
 * HOW: Its place and which picture it shows, then on as CoursePictureEighthUpdate.
 * Entry: the picture. Exit: nothing.
 */
void CoursePictureEighthInit(CoursePicture *o) {
    o->x = -8;
    o->y = Y_HIDDEN;
    o->picture = 7;
    o->timer = 0;
    o->state = STILL;
    ObjectSetUpdate(o, CoursePictureEighthUpdate);
}

/*
 * @routine 8001FC94 CoursePictureNinthDraw
 * WHAT IT DOES: Draws the ninth course's picture.
 * HOW: The picture is cut in 21 tiles: 4 by 4 of 32, then a right column, a
 *   bottom row and a corner of 64. Clipped to 160 by 73 around the middle.
 * Entry: the picture. Exit: nothing.
 */
void CoursePictureNinthDraw(CoursePicture *o) {
    s32 i;

    for (i = 0; i < 16; i++) {
        SheetSpriteDrawFullInWindow(o->x + (i & 3) * 32, o->y + (i / 4) * 32, SPRITES, course_picture_tiles[o->picture].main[i], 0, 0x100, 0xA0, 0x49);
    }
    for (i = 0; i < 2; i++) {
        SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + i * 64, SPRITES, course_picture_tiles[o->picture].right[i], 0, 0x100, 0xA0, 0x49);
        SheetSpriteDrawFullInWindow(o->x + i * 64, o->y + 0x80, SPRITES, course_picture_tiles[o->picture].bottom[i], 0, 0x100, 0xA0, 0x49);
    }
    SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + 0x80, SPRITES, course_picture_tiles[o->picture].corner, 0, 0x100, 0xA0, 0x49);
}

/*
 * @routine 8001FF08 CoursePictureNinthUpdate
 * WHAT IT DOES: Moves the ninth course's picture with the cursor, and out to
 *   the right when the menu is left.
 * HOW: Down when the cursor is on its course or a later one, up when it is
 *   not. It counts itself in scene_signal when it rests, and follows the menu's
 *   stage: 1 stay, 5 go on, 7 leave.
 * Entry: the picture. Exit: nothing; it frees itself when it is out.
 */
void CoursePictureNinthUpdate(CoursePicture *o) {
    if (course >= o->picture && o->y != Y_SHOWN) {
        o->state = GO_DOWN;
    } else if (course < o->picture && o->y != Y_HIDDEN) {
        o->state = GO_UP;
    } else if (o->state < STAY) {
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
            o->state = STAY;
        }
        if (riders[0].menu_stage == 7) {
            o->state = LEAVE;
        }
        break;
    case STAY:
        if (riders[0].menu_stage == 5) {
            o->state = REST;
        }
        if (riders[0].menu_stage == 7) {
            o->state = LEAVE;
        }
        break;
    case LEAVE:
        o->x += 0x20;
        break;
    }
    if (o->state == LEAVE && o->x >= 0x94) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, CoursePictureNinthDraw, o);
    }
}

/*
 * @routine 80020118 CoursePictureNinthInit
 * WHAT IT DOES: Sets up the ninth course's picture, above the screen.
 * HOW: Its place and which picture it shows, then on as CoursePictureNinthUpdate.
 * Entry: the picture. Exit: nothing.
 */
void CoursePictureNinthInit(CoursePicture *o) {
    o->x = -8;
    o->y = Y_HIDDEN;
    o->picture = 8;
    o->timer = 0;
    o->state = STILL;
    ObjectSetUpdate(o, CoursePictureNinthUpdate);
}

/*
 * @routine 8002015C CoursePictureTenthDraw
 * WHAT IT DOES: Draws the tenth course's picture. Nothing is known to reach
 *   it: no such picture is made.
 * HOW: The picture is cut in 21 tiles: 4 by 4 of 32, then a right column, a
 *   bottom row and a corner of 64. Clipped to 160 by 73 around the middle.
 * Entry: the picture. Exit: nothing.
 */
void CoursePictureTenthDraw(CoursePicture *o) {
    s32 i;

    for (i = 0; i < 16; i++) {
        SheetSpriteDrawFullInWindow(o->x + (i & 3) * 32, o->y + (i / 4) * 32, SPRITES, course_picture_tiles[o->picture].main[i], 0, 0x100, 0xA0, 0x49);
    }
    for (i = 0; i < 2; i++) {
        SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + i * 64, SPRITES, course_picture_tiles[o->picture].right[i], 0, 0x100, 0xA0, 0x49);
        SheetSpriteDrawFullInWindow(o->x + i * 64, o->y + 0x80, SPRITES, course_picture_tiles[o->picture].bottom[i], 0, 0x100, 0xA0, 0x49);
    }
    SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + 0x80, SPRITES, course_picture_tiles[o->picture].corner, 0, 0x100, 0xA0, 0x49);
}

/*
 * @routine 800203D0 CoursePictureTenthUpdate
 * WHAT IT DOES: Moves the tenth course's picture with the cursor, and out to
 *   the right when the menu is left. Nothing is known to reach it.
 * HOW: Down when the cursor is on its course or a later one, up when it is
 *   not. It counts itself in scene_signal when it rests, and follows the menu's
 *   stage: 1 stay, 5 go on, 7 leave.
 * Entry: the picture. Exit: nothing; it frees itself when it is out.
 */
void CoursePictureTenthUpdate(CoursePicture *o) {
    if (course >= o->picture && o->y != Y_SHOWN) {
        o->state = GO_DOWN;
    } else if (course < o->picture && o->y != Y_HIDDEN) {
        o->state = GO_UP;
    } else if (o->state < STAY) {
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
            o->state = STAY;
        }
        if (riders[0].menu_stage == 7) {
            o->state = LEAVE;
        }
        break;
    case STAY:
        if (riders[0].menu_stage == 5) {
            o->state = REST;
        }
        if (riders[0].menu_stage == 7) {
            o->state = LEAVE;
        }
        break;
    case LEAVE:
        o->x += 0x20;
        break;
    }
    if (o->state == LEAVE && o->x >= 0x94) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, CoursePictureTenthDraw, o);
    }
}

/*
 * @routine 800205E0 CoursePictureTenthInit
 * WHAT IT DOES: Sets up the tenth course's picture, above the screen. Nothing
 *   is known to reach it.
 * HOW: Its place and which picture it shows, then on as CoursePictureTenthUpdate.
 * Entry: the picture. Exit: nothing.
 */
void CoursePictureTenthInit(CoursePicture *o) {
    o->x = -8;
    o->y = Y_HIDDEN;
    o->picture = 9;
    o->timer = 0;
    o->state = STILL;
    ObjectSetUpdate(o, CoursePictureTenthUpdate);
}

/*
 * @routine 80020624 CoursePictureReturnDraw
 * WHAT IT DOES: Draws the picture of the way back to the main menu, the
 *   list's last entry.
 * HOW: The last picture of the table, cut in 21 tiles as the others and
 *   clipped to 160 by 73 around the middle.
 * Entry: the picture. Exit: nothing.
 */
void CoursePictureReturnDraw(ReturnPicture *o) {
    s32 i;

    for (i = 0; i < 16; i++) {
        SheetSpriteDrawFullInWindow(o->x + (i & 3) * 32, o->y + (i / 4) * 32, SPRITES, course_picture_tiles[RETURN_PICTURE].main[i], 0, 0x100, 0xA0, 0x49);
    }
    for (i = 0; i < 2; i++) {
        SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + i * 64, SPRITES, course_picture_tiles[RETURN_PICTURE].right[i], 0, 0x100, 0xA0, 0x49);
        SheetSpriteDrawFullInWindow(o->x + i * 64, o->y + 0x80, SPRITES, course_picture_tiles[RETURN_PICTURE].bottom[i], 0, 0x100, 0xA0, 0x49);
    }
    SheetSpriteDrawFullInWindow(o->x + 0x80, o->y + 0x80, SPRITES, course_picture_tiles[RETURN_PICTURE].corner, 0, 0x100, 0xA0, 0x49);
}

/*
 * @routine 80020818 CoursePictureReturnUpdate
 * WHAT IT DOES: Moves the picture of the way back: down when the cursor is on
 *   the list's last entry, up when it is not, out when the menu is left.
 * HOW: It lands like a shutter: up and down by 8, 4, 2 and 1. It rests, and
 *   counts itself in scene_signal, only when the bounce is over.
 * Entry: the picture. Exit: nothing; it frees itself when it is out.
 */
void CoursePictureReturnUpdate(ReturnPicture *o) {
    if (course == course_count&& o->y != Y_SHOWN && o->state < BOUNCE_UP) {
        o->state = GO_DOWN;
    } else if (course != course_count&& o->y != Y_HIDDEN && o->state < BOUNCE_UP) {
        o->state = GO_UP;
    } else if (o->state < STAY) {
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
            o->state = BOUNCE_UP;
            o->bounce = 8;
        }
        break;
    case REST:
        scene_signal++;
        if (riders[0].menu_stage == 1) {
            o->state = STAY;
        }
        if (riders[0].menu_stage == 7) {
            o->state = LEAVE;
        }
        break;
    case STAY:
        if (riders[0].menu_stage == 5) {
            o->state = REST;
        }
        if (riders[0].menu_stage == 7) {
            o->state = LEAVE;
        }
        break;
    case LEAVE:
        o->x += 0x20;
        break;
    case BOUNCE_UP:
        o->y -= o->bounce;
        o->state = BOUNCE_DOWN;
        break;
    case BOUNCE_DOWN:
        o->y += o->bounce;
        o->bounce = o->bounce / 2;
        if (o->bounce == 0) {
            o->state = REST;
        } else {
            o->state = BOUNCE_UP;
        }
        break;
    }
    if (o->state == LEAVE && o->x >= 0x94) {
        ObjectFree(o);
    } else {
        DrawQueueAdd(&front_draw_list, CoursePictureReturnDraw, o);
    }
}

/*
 * @routine 80020AA0 CoursePictureReturnInit
 * WHAT IT DOES: Sets up the picture of the way back, above the screen.
 * HOW: Its place and state, then on as CoursePictureReturnUpdate.
 * Entry: the picture. Exit: nothing.
 */
void CoursePictureReturnInit(ReturnPicture *o) {
    o->x = -8;
    o->y = Y_HIDDEN;
    o->picture = 0;
    o->timer = 0;
    o->state = STILL;
    ObjectSetUpdate(o, CoursePictureReturnUpdate);
}
