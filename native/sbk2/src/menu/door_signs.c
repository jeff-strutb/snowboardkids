/* The signs over the town's doors: a sheet that opens with the house's name when
 * the walker stands at the door, and an arrow at the two ways out of the town. */
#include "sbk2.h"
#include "town.h"

enum { SIGN_OPENS = 0, SIGN_SETTLES = 1, SIGN_SHOWN = 2, SIGN_SHUTS = 5, SIGN_GONE = 6 };
enum { FIRST_WAY_OUT = 10, SHOP_WITH_LOW_SIGN = 8 };

enum { SPACE_WIDTH = 4, THIN_SPACE_WIDTH = 4, WIDE_LETTER = 12 };

/* Watches the doors and puts a sign up. */
typedef struct SignWatch {
    /* 0x0 */ u8 shown;
} SignWatch;

typedef struct DoorSign {
    /* 0x00 */ ScaledSprite parts[4];
    /* 0x50 */ Letters name;
    /* 0x64 */ u16 timer;
    /* 0x66 */ u16 blink;
    /* 0x68 */ u16 bright;
    /* 0x6A */ s16 scale_x;
    /* 0x6C */ s16 scale_y;
    s16 step;                   /* how its scale changes in this step, */
    u8 next;                    /* and the state it has after it */
    /* 0x72 */ u8 state;
    /* 0x73 */ u8 door;
} DoorSign;

typedef struct WayOutArrow {
    /* 0x00 */ LitSprite sprite;
    /* 0x10 */ u8 door;
    /* 0x11 */ u8 step;
    /* 0x12 */ u8 wait;
} WayOutArrow;

typedef struct WaysOut {
    /* 0x0 */ u8 door;
} WaysOut;

typedef struct SignPlace { s32 x, z; } SignPlace;

TASK_FITS(SignWatch);
TASK_FITS(DoorSign);
TASK_FITS(WayOutArrow);
TASK_FITS(WaysOut);

extern SignPlace door_sign_places[];
extern s16 door_sign_corners[];
extern const u16 *door_sign_names[];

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

    if (!TickWhole()) {
        return;
    }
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
 * HOW: Loads its four parts and the letters. The sign begins at a sixteenth of its size. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the sign. Exit: nothing.
 */
void DoorSignInit(DoorSign *sign) {
    const SpriteSheet *sheet;
    const SpriteSheet *letters;
    s32 i;

    if (!TickLast()) {
        return;
    }
    sheet = LoadPacked(FILE_TOWN_LETTERS);
    letters = LettersLoad(1);
    TaskSetEnd(DoorSignEnd);
    sign->scale_x = 0x4000;
    sign->scale_y = 0x4000;
    sign->state = SIGN_OPENS;
    sign->timer = 0;
    sign->blink = 0;
    sign->bright = 0xFF;
    for (i = 0; i < 4; i++) {
        sign->parts[i].x = 0;
        sign->parts[i].y = 0;
        sign->parts[i].frame = i;
        sign->parts[i].palette = 0;
        sign->parts[i].flip = 0;
        sign->parts[i].turn = 0;
        sign->parts[i].bright = 0xFF;
        sign->parts[i].scale_x = 0x400;
        sign->parts[i].scale_y = 0x400;
        sign->parts[i].sheet = sheet;
    }
    sign->name.sheet = letters;
    sign->name.bright = 0xFF;
    sign->name.palette = 5;
    sign->name.alpha = 0xFF;
    TaskSetStep(DoorSignRun);
}

/*
 * WHAT IT DOES: Works out what a door's sign does in a step.
 * HOW: It goes seven or eight tenths of the way to its size, and what is left at once when that is nothing any more.
 * Entry: the sign. Exit: its step, its next state, its timer and blink.
 */
static void DoorSignStep(DoorSign *sign) {
    s16 step;

    sign->step = 0;
    sign->next = sign->state;
    switch (sign->state) {
    case SIGN_OPENS:
        sign->timer++;
        step = (sign->scale_x - 0x300) / 10 * 7;
        if (step != 0) {
            sign->step = -step;
        } else {
            sign->step = 0x300 - sign->scale_x;
            sign->next = SIGN_SETTLES;
        }
        break;
    case SIGN_SETTLES:
        step = (0x400 - sign->scale_x) / 10 * 8;
        if (step != 0) {
            sign->step = step;
        } else {
            sign->step = 0x400 - sign->scale_x;
            sign->bright = 0xFF;
            sign->next = SIGN_SHOWN;
        }
        break;
    case SIGN_SHOWN:
        sign->blink = (sign->blink + 1) & 15;
        break;
    case SIGN_SHUTS:
        sign->step = sign->scale_x / 10 * 6;
        if (sign->scale_x + sign->step >= 0x4000) {
            sign->next = SIGN_GONE;
        }
        break;
    case SIGN_GONE:
        TaskEnd();
        break;
    }
}

/*
 * @routine 80036424 DoorSignRun
 * WHAT IT DOES: Runs and draws a door's sign.
 * HOW: It grows past its size, settles at it, then trembles by a dot and changes its pictures every eight
 *      steps. When the walker leaves the door it shrinks away. It hangs where the door's place is on the
 *      screen, and the name is written over it from the sixth step on.
 * Entry: the sign. Exit: nothing.
 */
void DoorSignRun(DoorSign *sign) {
    Vec3i place;
    s32 column;
    s32 row;
    s16 x;
    s16 y;
    Town *town;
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
    if (TickWhole()) {
        DoorSignStep(sign);
    }
    if (sign->state == SIGN_SHOWN) {
        if (sign->blink >= 8) {
            x = -1;
            y = -1;
        }
    } else if (sign->state == SIGN_SHUTS) {
        sign->scale_x += TickPart(sign->step);
    } else if (sign->state != SIGN_GONE) {
        sign->scale_x += TickPart(sign->step);
        sign->scale_y = sign->scale_x;
    }
    if (TickLast()) {
        sign->state = sign->next;
    }
    if (sign->state != SIGN_GONE) {
        place.x = door_sign_places[sign->door].x;
        place.z = door_sign_places[sign->door].z;
        if (town->door == SHOP_WITH_LOW_SIGN) {
            place.y = 0x400000;
        } else {
            place.y = 0x480000;
        }
        ScreenPlaceFind(&column, &row, &place);
        for (i = 0; i < 4; i++) {
            part_x = (door_sign_corners[i * 2] * 0x400) / sign->scale_x;
            part_y = (door_sign_corners[i * 2 + 1] * 0x400) / sign->scale_y;
            sign->parts[i].x = part_x + column + (s16)(x - 160);
            sign->parts[i].y = part_y + row + (s16)(y - 120);
            sign->parts[i].scale_x = sign->scale_x;
            sign->parts[i].scale_y = sign->scale_y;
            sign->parts[i].bright = (u8)sign->bright;
            if (sign->state == SIGN_SHOWN) {
                sign->parts[i].frame = i;
                sign->parts[i].flip = 0;
                if (sign->blink >= 9) {
                    sign->parts[i].frame = i + 4;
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
        if (TickLast() && !town->at_door) {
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
 * HOW: The one at the second way out is turned over. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the arrow. Exit: nothing.
 */
void TownExitArrowInit(WayOutArrow *arrow) {
    const SpriteSheet *sheet;

    if (!TickLast()) {
        return;
    }
    sheet = LoadPacked(FILE_TOWN_LETTERS);
    TaskSetEnd(TownExitArrowEnd);
    arrow->sprite.frame = 8;
    arrow->sprite.bright = 0xFF;
    arrow->sprite.x = 0;
    arrow->sprite.y = 0;
    arrow->sprite.sheet = sheet;
    arrow->sprite.palette = 0;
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
 * HOW: It goes through four pictures, eight steps each, and ends when the walker leaves.
 * Entry: the arrow. Exit: nothing.
 */
void TownExitArrowDraw(WayOutArrow *arrow) {
    Vec3i place;
    s32 column;
    s32 row;
    Town *town;

    town = SceneMemory();
    row = 0;
    column = 0;
    place.x = door_sign_places[arrow->door].x;
    place.z = door_sign_places[arrow->door].z;
    place.y = 0x4B0000;
    ScreenPlaceFind(&column, &row, &place);
    arrow->sprite.x = column - 160;
    arrow->sprite.y = row - 120;
    if (TickWhole()) {
        arrow->wait = (arrow->wait + 1) & 7;
        if (arrow->wait == 0) {
            arrow->step = (arrow->step + 1) & 3;
        }
    }
    arrow->sprite.frame = arrow->step + 8;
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
void DoorSignTextShift(s16 *x, s16 *y, const u16 *text) {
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
        } else if (letter == TEXT_COLOUR) {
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
