/* The signs over the town's doors: a sheet that opens with the house's name when
 * the walker stands at the door, and an arrow at the two ways out of the town. */
#include "sbk2.h"

enum { SIGN_OPENS = 0, SIGN_SETTLES = 1, SIGN_SHOWN = 2, SIGN_SHUTS = 5, SIGN_GONE = 6 };
enum { FIRST_WAY_OUT = 10, SHOP_WITH_LOW_SIGN = 8 };

enum {
    TEXT_THIN_SPACE = 0xFFFB,
    TEXT_COLOR = 0xFFFC,
    TEXT_NEW_LINE = 0xFFFD,
    TEXT_SPACE = 0xFFFE,
    TEXT_END = 0xFFFF
};
enum { SPACE_WIDTH = 4, THIN_SPACE_WIDTH = 4, WIDE_LETTER = 12 };

/* A picture on the screen that can be turned over and tinted. */
typedef struct {
    /* 0x0 */ s16 x, y;
    /* 0x4 */ void *sheet;
    /* 0x8 */ u16 picture;
    /* 0xA */ u16 shade;
    /* 0xC */ u8 flip;
    /* 0xD */ u8 color;
    /* 0xE */ u8 alpha;
    /* 0xF */ u8 padF;
} Sprite; /* 0x10 */

/* One of any size: 0x400 is its own, more is smaller. */
typedef struct {
    /* 0x00 */ s16 x, y;
    /* 0x04 */ void *sheet;
    /* 0x08 */ u16 picture;
    /* 0x0A */ u16 scale_x;
    /* 0x0C */ u16 scale_y;
    /* 0x0E */ u16 turn;
    /* 0x10 */ u16 shade;
    /* 0x12 */ u8 flip;
    /* 0x13 */ u8 color;
} ScaledSprite; /* 0x14 */

/* A line in the game's own letters, as LettersDrawLine draws it. */
typedef struct {
    /* 0x00 */ s16 x, y;
    /* 0x04 */ u16 *text;
    /* 0x08 */ void *sheet;
    /* 0x0C */ u16 shade;
    /* 0x0E */ u16 alpha;
    /* 0x10 */ u8 palette;
    /* 0x11 */ u8 limit;
} Letters; /* 0x14 */

typedef struct {
    /* 0x000 */ u8 pad000[0x3F4];
    /* 0x3F4 */ s16 turn;    /* the walker's way round the town, seen from its middle */
    /* 0x3F6 */ u8 pad3F6[2];
    /* 0x3F8 */ s32 radius;  /* and how far from it */
    /* 0x3FC */ u8 pad3FC[0x28];
    /* 0x424 */ u8 at_door;
    /* 0x425 */ u8 door;
} Town;

/* Watches the doors and puts a sign up. */
typedef struct {
    /* 0x0 */ u8 shown;
} SignWatch;

typedef struct {
    /* 0x00 */ ScaledSprite parts[4];
    /* 0x50 */ Letters name;
    /* 0x64 */ u16 timer;
    /* 0x66 */ u16 blink;
    /* 0x68 */ u16 shade;
    /* 0x6A */ s16 scale_x;
    /* 0x6C */ s16 scale_y;
    /* 0x6E */ s16 unread_scale_x;
    /* 0x70 */ s16 unread_scale_y;
    /* 0x72 */ u8 state;
    /* 0x73 */ u8 door;
} DoorSign;

typedef struct {
    /* 0x00 */ Sprite sprite;
    /* 0x10 */ u8 door;
    /* 0x11 */ u8 step;
    /* 0x12 */ u8 wait;
} WayOutArrow;

typedef struct {
    /* 0x0 */ u8 door;
    /* 0x1 */ u8 unk1;
} WaysOut;

typedef struct { s32 x, z; } DoorPlace;

/* packed pictures in the cartridge, each from its start to its end */
extern u8 town_letters_file[];
extern u8 town_letters_file_end[];

extern DoorPlace door_sign_places[];
extern s16 door_sign_corners[];
extern u16 *door_sign_names[];

void SheetSpriteDrawScaledLit();
void SheetSpriteDrawLit();
void LettersDrawLine();
void *LettersLoad(u8 which);
void ScreenPlaceFind(s32 *column, s32 *row, Vec3i *place);
void *TaskStart(void (*update)(), u8 kind, u8 id, u8 priority);
void TaskSetStep();
void TaskSetEnd();
void TaskEnd(void);
void DrawAdd(u16 layer, s32 priority, void (*draw)(), void *data);

void DoorSignsWatch(SignWatch *watch);
void DoorSignInit(DoorSign *sign);
void DoorSignRun(DoorSign *sign);
void DoorSignEnd(DoorSign *sign);
void TownExitArrowInit(WayOutArrow *arrow);
void TownExitArrowDraw(WayOutArrow *arrow);
void TownExitArrowEnd(WayOutArrow *arrow);
void TownExitWatchRun(WaysOut *ways);
void DoorSignTextShift(s16 *x, s16 *y, u16 *text);

/*
 * @routine 80036250 DoorSignsInit
 * WHAT IT DOES: Starts watching the doors.
 * HOW: No sign is up.
 * Entry: the watch. Exit: nothing.
 */
void DoorSignsInit(SignWatch *watch) {
    watch->shown = FALSE;
    TaskSetStep(DoorSignsWatch);
}

/*
 * @routine 80036274 DoorSignsWatch
 * WHAT IT DOES: Puts a sign up when the walker comes to a door.
 * HOW: Doors 0 to 9 get a sign with a name, the two ways out an arrow. The next one waits until he has
 *      left the door.
 * Entry: the watch. Exit: nothing.
 */
void DoorSignsWatch(SignWatch *watch) {
    Town *town;
    DoorSign *sign;
    WayOutArrow *arrow;

    town = SceneMemory();
    if (town->at_door) {
        if (!watch->shown) {
            if (town->door < FIRST_WAY_OUT) {
                sign = TaskStart(DoorSignInit, 0, 0, 100);
                if (sign != NULL) {
                    sign->door = town->door;
                }
            } else {
                arrow = TaskStart(TownExitArrowInit, 0, 0, 100);
                if (arrow != NULL) {
                    arrow->door = town->door;
                }
            }
            watch->shown = TRUE;
        }
    } else {
        watch->shown = FALSE;
    }
}

/*
 * @routine 80036328 DoorSignInit
 * WHAT IT DOES: Starts a door's sign.
 * HOW: Loads its four parts and the letters. The sign begins at a sixteenth of its size.
 * Entry: the sign. Exit: nothing.
 */
void DoorSignInit(DoorSign *sign) {
    void *sheet;
    void *letters;
    s32 i;

    sheet = LoadPacked(town_letters_file, town_letters_file_end, 0x3108);
    letters = LettersLoad(1);
    TaskSetEnd(DoorSignEnd);
    sign->unread_scale_x = 0x2CC;
    sign->unread_scale_y = 0x2CC;
    sign->scale_x = 0x4000;
    sign->scale_y = 0x4000;
    sign->state = SIGN_OPENS;
    sign->timer = 0;
    sign->blink = 0;
    sign->shade = 0xFF;
    for (i = 0; i < 4; i++) {
        sign->parts[i].x = 0;
        sign->parts[i].y = 0;
        sign->parts[i].picture = i;
        sign->parts[i].color = 0;
        sign->parts[i].flip = 0;
        sign->parts[i].turn = 0;
        sign->parts[i].shade = 0xFF;
        sign->parts[i].scale_x = 0x400;
        sign->parts[i].scale_y = 0x400;
        sign->parts[i].sheet = sheet;
    }
    sign->name.sheet = letters;
    sign->name.shade = 0xFF;
    sign->name.palette = 5;
    sign->name.alpha = 0xFF;
    TaskSetStep(DoorSignRun);
}

/*
 * @routine 80036424 DoorSignRun
 * WHAT IT DOES: Runs and draws a door's sign.
 * HOW: It grows past its size, settles at it, then trembles by a dot and changes its pictures every eight
 *      frames. When the walker leaves the door it shrinks away. It hangs where the door's place is on the
 *      screen, and the name is written over it from the sixth frame on.
 * Entry: the sign. Exit: nothing.
 */
void DoorSignRun(DoorSign *sign) {
    Vec3i place;
    s32 column;
    s32 row;
    s16 x;
    s16 y;
    Town *town;
    s16 step;
    s16 scale;
    u8 priority;
    s32 part_x;
    s32 part_y;
    s32 i;

    town = SceneMemory();
    priority = sign->state < SIGN_SHUTS;
    row = 0;
    column = 0;
    y = 0;
    x = 0;
    switch (sign->state) {
    case SIGN_OPENS:
        sign->timer++;
        step = sign->scale_x - 0x300;
        step /= 10;
        step *= 7;
        if (step != 0) {
            sign->scale_x -= step;
        } else {
            sign->scale_x = 0x300;
            sign->state = SIGN_SETTLES;
        }
        sign->scale_y = sign->scale_x;
        break;
    case SIGN_SETTLES:
        step = 0x400 - sign->scale_x;
        step /= 10;
        step *= 8;
        if (step != 0) {
            sign->scale_x += step;
        } else {
            sign->scale_x = 0x400;
            sign->shade = 0xFF;
            sign->state = SIGN_SHOWN;
        }
        sign->scale_y = sign->scale_x;
        break;
    case SIGN_SHOWN:
        sign->blink = (sign->blink + 1) & 15;
        if (sign->blink >= 8) {
            x = -1;
            y = -1;
        }
        break;
    case SIGN_SHUTS:
        scale = sign->scale_x;
        step = scale / 10;
        step *= 6;
        sign->scale_x = scale + step;
        if (sign->scale_x >= 0x4000) {
            sign->state = SIGN_GONE;
        }
        break;
    case SIGN_GONE:
        TaskEnd();
        break;
    }
    if (sign->state != SIGN_GONE) {
        place.x = *&door_sign_places[sign->door].x;
        place.z = *&door_sign_places[sign->door].z;
        if (town->door == SHOP_WITH_LOW_SIGN) {
            place.y = 0x400000;
        } else {
            place.y = 0x480000;
        }
        ScreenPlaceFind(&column, &row, &place);
        for (i = 0; i < 4; i++) {
            part_x = (door_sign_corners[i * 2] << 10) / sign->scale_x;
            part_y = (door_sign_corners[i * 2 + 1] << 10) / sign->scale_y;
            sign->parts[i].x = part_x + column + (s16)(x - 160);
            sign->parts[i].y = part_y + row + (s16)(y - 120);
            sign->parts[i].scale_x = sign->scale_x;
            sign->parts[i].scale_y = sign->scale_y;
            sign->parts[i].shade = (u8)sign->shade;
            if (sign->state == SIGN_SHOWN) {
                sign->parts[i].picture = i;
                sign->parts[i].flip = 0;
                if (sign->blink >= 9) {
                    sign->parts[i].picture = i + 4;
                }
            }
            DrawAdd(8, priority, SheetSpriteDrawScaledLit, &sign->parts[i]);
        }
        if (sign->timer >= 6) {
            sign->name.text = door_sign_names[sign->door];
            DoorSignTextShift(&x, &y, sign->name.text);
            sign->name.x = column - (s16)(x + 160);
            sign->name.y = row - (s16)(y + 136);
            DrawAdd(8, priority + 1, LettersDrawLine, &sign->name);
        }
        if (!town->at_door) {
            sign->state = SIGN_SHUTS;
            sign->timer = 0;
        }
    }
}

/*
 * @routine 80036848 DoorSignEnd
 * WHAT IT DOES: Ends a door's sign.
 * HOW: Gives the parts and the letters back.
 * Entry: the sign. Exit: nothing.
 */
void DoorSignEnd(DoorSign *sign) {
    sign->parts[0].sheet = BlockFree(sign->parts[0].sheet);
    sign->name.sheet = BlockFree(sign->name.sheet);
}

/*
 * @routine 80036880 TownExitArrowInit
 * WHAT IT DOES: Starts the arrow at a way out of the town.
 * HOW: The one at the second way out is turned over.
 * Entry: the arrow. Exit: nothing.
 */
void TownExitArrowInit(WayOutArrow *arrow) {
    void *sheet;

    sheet = LoadPacked(town_letters_file, town_letters_file_end, 0x3108);
    TaskSetEnd(TownExitArrowEnd);
    arrow->sprite.picture = 8;
    arrow->sprite.shade = 0xFF;
    arrow->sprite.x = 0;
    arrow->sprite.y = 0;
    arrow->sprite.sheet = sheet;
    arrow->sprite.color = 0;
    if (arrow->door == 11) {
        arrow->sprite.flip = 1;
    } else {
        arrow->sprite.flip = 0;
    }
    arrow->step = 0;
    arrow->wait = 0;
    TaskSetStep(TownExitArrowDraw);
}

/*
 * @routine 80036920 TownExitArrowDraw
 * WHAT IT DOES: Draws the arrow at a way out.
 * HOW: It goes through four pictures, eight frames each, and ends when the walker leaves.
 * Entry: the arrow. Exit: nothing.
 */
void TownExitArrowDraw(WayOutArrow *arrow) {
    Vec3i place;
    s32 column;
    s32 row;
    Town *town;

    town = SceneMemory();
    place.x = *&door_sign_places[arrow->door].x;
    place.z = *&door_sign_places[arrow->door].z;
    place.y = 0x4B0000;
    ScreenPlaceFind(&column, &row, &place);
    arrow->sprite.x = column - 160;
    arrow->sprite.y = row - 120;
    arrow->wait = (arrow->wait + 1) & 7;
    if (arrow->wait == 0) {
        arrow->step = (arrow->step + 1) & 3;
    }
    arrow->sprite.picture = arrow->step + 8;
    if (!town->at_door) {
        TaskEnd();
    } else {
        DrawAdd(8, 7, SheetSpriteDrawLit, &arrow->sprite);
    }
}

/*
 * @routine 80036A10 TownExitArrowEnd
 * WHAT IT DOES: Ends the arrow.
 * HOW: Gives its pictures back.
 * Entry: the arrow. Exit: nothing.
 */
void TownExitArrowEnd(WayOutArrow *arrow) {
    arrow->sprite.sheet = BlockFree(arrow->sprite.sheet);
}

/*
 * @routine 80036A3C TownExitWatchInit
 * WHAT IT DOES: Starts watching the two ways out of the town.
 * HOW: They are doors 10 and 11.
 * Entry: the watch. Exit: nothing.
 */
void TownExitWatchInit(WaysOut *ways) {
    ways->door = FIRST_WAY_OUT;
    ways->unk1 = 0;
    TaskSetStep(TownExitWatchRun);
}

/*
 * @routine 80036A68 TownExitWatchRun
 * WHAT IT DOES: Tells the town that the walker stands at a way out.
 * HOW: He does when he is far enough from the middle and far enough round to one side.
 * Entry: the watch. Exit: nothing.
 */
void TownExitWatchRun(WaysOut *ways) {
    Town *town;
    s16 turn;

    town = SceneMemory();
    if (town->radius > 0x400000) {
        turn = town->turn;
        if (turn > 0x1000) {
            turn -= 0x2000;
        }
        if (turn > 0x820) {
            town->at_door = TRUE;
            town->door = ways->door;
        } else if (turn < -0x844) {
            town->at_door = TRUE;
            town->door = ways->door + 1;
        }
    }
}

/*
 * @routine 80036AF8 DoorSignTextShift
 * WHAT IT DOES: Finds how far a text is to be moved to stand in the middle of a sign.
 * HOW: Adds up the letters' widths for each line and takes the widest; a line is 16 dots high. The room
 *      is 160 by 56 dots.
 * Entry: where to put the two distances, the text. Exit: both are written.
 */
void DoorSignTextShift(s16 *x, s16 *y, u16 *text) {
    u8 lines[16];
    u32 widest;
    u16 letter;
    u8 count;
    u8 line;
    u16 width;
    s32 i;

    widest = 0;
    letter = *text;
    count = 0;
    line = 0;
    while (letter != TEXT_END) {
        if (letter == TEXT_NEW_LINE) {
            lines[count] = line;
            line = 0;
            count++;
        } else if (letter == TEXT_SPACE || letter == TEXT_THIN_SPACE) {
            if (letter == TEXT_SPACE) {
                line += SPACE_WIDTH;
            } else {
                line += THIN_SPACE_WIDTH;
            }
        } else if (letter == TEXT_COLOR) {
            text++;
        } else {
            width = (letter & 0xF000) >> 12;
            if (width == 0) {
                line += WIDE_LETTER;
            } else {
                line += width;
            }
        }
        text++;
        letter = *text;
    }
    lines[count] = line;
    for (i = 0; i < count + 1; i++) {
        if (widest < lines[i]) {
            widest = lines[i];
        }
    }
    *x = 80 - (s32)(160 - widest) / 2;
    *y = 28 - ((56 - (count + 1) * 16) >> 1);
}
