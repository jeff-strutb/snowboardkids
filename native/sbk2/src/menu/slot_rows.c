/* The rows of the screen where a saved game is picked: each slot's number and
 * course marks, the window that speaks of the Rumble Pak, and its words. */
#include "sbk2.h"
#include "menu.h"

TASK_FITS(SlotLabel);
TASK_FITS(SlotRow);
TASK_FITS(SlotNumbers);

/* The window that asks for the Rumble Pak. */
typedef struct PakWindow {
    /* 0x00 */ LitSprite *tiles;
    /* 0x04 */ Sprite mark;
} PakWindow;
TASK_FITS(PakWindow);

typedef struct SlotHelp {
    /* 0x00 */ Letters title;
    /* 0x14 */ Letters help;
} SlotHelp;
TASK_FITS(SlotHelp);

enum { MARKS = 15, NEW_GAME = SAVE_SLOTS };
enum { TAP_A = 0x8000, PANEL_WIDTH = 288, PANEL_HEIGHT = 48 };
enum { TILES_ACROSS = 11, TILES_DOWN = 5, TILES = TILES_ACROSS * TILES_DOWN };
/* of slot_row_texts; from 0 on the titles, by SaveSlots.message */
enum { TEXT_EMPTY = 3, TEXT_PUT_IN = 4, TEXT_LEAVE_IN = 5, ROW_TEXTS = 15 };

/* where the window with the words starts from, and where it comes to rest */
#define NAME_OUT (-224)
#define NAME_REST (-40)

extern u16 frame_counter; /* counts the steps */
extern u16 slot_number_pictures[];
extern u16 slot_panel_tiles[]; /* runs of the same tile: picture, count, flip; ends with 0xFFFF */
extern const u16 *slot_row_texts[ROW_TEXTS];

/* The height of the window with the words. While it comes in it starts above a window that is higher
 * than the console's screen too. */
static s16 NameTop(const SaveSlots *scene) {
    if (scene->state > SLOTS_NAME_RISE) {
        return scene->name_y;
    }
    return scene->name_y + (s32)(ScreenTop() * (NAME_REST - scene->name_y) / (NAME_REST - NAME_OUT));
}

/*
 * @routine 800333E0 SlotLabelInit
 * WHAT IT DOES: Starts the label of a slot.
 * HOW: Loads the screen's pictures and gives them to all thirteen pieces.
 * Entry: the label. Exit: nothing.
 */
void SlotLabelInit(SlotLabel *label) {
    const SpriteSheet *sheet;
    s32 i;

    SceneMemory();
    sheet = LoadPacked(FILE_COURSE_MARKS);
    TaskSetEnd(SlotLabelEnd);
    for (i = 0; i < 13; i++) {
        label->pieces[i].sheet = sheet;
    }
    TaskSetStep(SlotLabelDraw);
}

/*
 * @routine 80033458 SlotLabelDraw
 * WHAT IT DOES: Draws the label of a slot.
 * HOW: Bright and wide when the slot is picked, dim and a little narrower when not. Piece 6 carries the
 *      slot's number (the last slot shows the number of the picked one), the pieces from 7 on are
 *      turned over. A slot just chosen flashes every second step.
 * Entry: the label. Exit: nothing.
 */
void SlotLabelDraw(SlotLabel *label) {
    SaveSlots *scene;
    u16 step;
    u16 gap;
    s16 x;
    s32 shade;
    s32 priority;
    s32 i;

    scene = SceneMemory();
    if (scene->state < SLOTS_WINDOW_OPEN && (scene->slot == label->slot || label->slot == NEW_GAME)) {
        step = 16;
        gap = 72;
        x = -144;
        shade = 0xFF;
    } else {
        step = 15;
        gap = 72;
        x = -138;
        shade = 0x60;
    }
    if (scene->state == SLOTS_SLIDE_IN) {
        step = 16;
        gap = 72;
        x = -144;
        shade = 0xFF;
    }
    x += scene->shift[label->slot];
    for (i = 0; i < 13; i++) {
        if (i == 7) {
            x += gap;
        } else {
            x += step;
        }
        priority = 0;
        if (i == 6) {
            x -= step >> 1;
            label->pieces[6].frame = slot_number_pictures[i] + label->slot;
            if (label->slot == NEW_GAME) {
                label->pieces[6].frame = slot_number_pictures[i] + scene->slot;
            }
            priority = 1;
        } else {
            label->pieces[i].frame = slot_number_pictures[i];
        }
        label->pieces[i].x = x;
        label->pieces[i].y = -24;
        label->pieces[i].palette = label->slot + 1;
        if (label->slot == NEW_GAME) {
            label->pieces[i].palette = scene->slot + 1;
        }
        label->pieces[i].bright = shade;
        if (i >= 7) {
            label->pieces[i].flip = 1;
        } else {
            label->pieces[i].flip = 0;
        }
        if (label->slot == scene->slot && scene->state == SLOTS_CHOSEN && (scene->timer & 1)) {
            label->pieces[i].palette = 0xFF;
        }
        DrawAdd(label->slot + 9, priority, SheetSpriteDrawLit, &label->pieces[i]);
    }
    if (scene->state == SLOTS_CHOOSE && label->slot < NEW_GAME) {
        if (TapRow(label->slot + 9, -PANEL_WIDTH / 2, -PANEL_HEIGHT / 2, PANEL_WIDTH, PANEL_HEIGHT, label->slot, scene->slot, TAP_A)) {
            scene->slot = label->slot;
        }
    }
}

/*
 * @routine 8003365C SlotLabelEnd
 * WHAT IT DOES: Ends the label.
 * HOW: Gives the pictures back.
 * Entry: the label. Exit: nothing.
 */
void SlotLabelEnd(SlotLabel *label) {
    label->pieces[0].sheet = BlockFree(label->pieces[0].sheet);
}

/*
 * @routine 80033688 SlotPakWindowInit
 * WHAT IT DOES: Starts the window that asks for the Rumble Pak, and the mark in its corner.
 * HOW: Fills 55 tiles, 11 across and 5 down, from the list of runs at slot_panel_tiles.
 * Entry: the window. Exit: nothing.
 */
void SlotPakWindowInit(PakWindow *window) {
    SaveSlots *scene;
    const SpriteSheet *sheet;
    u16 place;
    u16 picture;
    s32 i;
    s32 j;

    scene = SceneMemory();
    sheet = LoadPacked(FILE_COURSE_MARKS);
    TaskSetEnd(SlotPakWindowEnd);
    window->tiles = TaskGetBlock(TILES * sizeof(LitSprite));
    for (i = 0; i < TILES; i++) {
        window->tiles[i].sheet = sheet;
        window->tiles[i].bright = 0xFF;
        window->tiles[i].palette = 0;
    }
    place = 0;
    for (i = 0; slot_panel_tiles[i * 3] != 0xFFFF; i++) {
        picture = slot_panel_tiles[i * 3];
        for (j = 0; j < slot_panel_tiles[i * 3 + 1]; j++) {
            window->tiles[place].frame = picture;
            window->tiles[place].flip = slot_panel_tiles[i * 3 + 2];
            place++;
        }
    }
    window->mark.x = scene->name_x + 152;
    window->mark.y = NameTop(scene) + 56;
    window->mark.sheet = sheet;
    window->mark.frame = 19;
    TaskSetStep(SlotPakWindowDraw);
}

/*
 * @routine 80033800 SlotPakWindowDraw
 * WHAT IT DOES: Draws the window and its blinking mark.
 * HOW: The tiles follow the scene's place. The mark changes between two pictures every eighth step
 *      and does not shake with the window while the player is waited for.
 * Entry: the window. Exit: nothing.
 */
void SlotPakWindowDraw(PakWindow *window) {
    SaveSlots *scene;
    s32 row;
    s32 column;
    s32 x;
    s32 y;
    s16 top;

    scene = SceneMemory();
    top = NameTop(scene);
    y = 0;
    for (row = 0; row < TILES_DOWN; row++) {
        x = 0;
        for (column = 0; column < TILES_ACROSS; column++) {
            window->tiles[row * TILES_ACROSS + column].x = scene->name_x + x;
            window->tiles[row * TILES_ACROSS + column].y = top + y;
            DrawAdd(8, 0, SheetSpriteDrawLit, &window->tiles[row * TILES_ACROSS + column]);
            x += 16;
        }
        y += 16;
    }
    if (scene->state == SLOTS_NAME_SHOW || scene->state == SLOTS_NAME_AGAIN) {
        window->mark.y = scene->name_rest + 56;
    } else {
        window->mark.y = top + 56;
    }
    if (TickWhole() && (frame_counter & 7) == 0) {
        window->mark.frame++;
        if (window->mark.frame >= 21) {
            window->mark.frame = 19;
        }
    }
    DrawAdd(8, 1, SheetSpriteDraw, &window->mark);
}

/*
 * @routine 80033974 SlotPakWindowEnd
 * WHAT IT DOES: Ends the window.
 * HOW: Gives the pictures and the tiles back.
 * Entry: the window. Exit: nothing.
 */
void SlotPakWindowEnd(PakWindow *window) {
    window->mark.sheet = BlockFree(window->mark.sheet);
    window->tiles = BlockFree(window->tiles);
}

/*
 * @routine 800339AC SlotMarksInit
 * WHAT IT DOES: Starts the fifteen course marks of a slot's row.
 * HOW: A course that was not won has its mark put off the screen.
 * Entry: the row. Exit: nothing.
 */
void SlotMarksInit(SlotRow *row) {
    SaveSlots *scene;
    s16 y;
    s32 i;

    scene = SceneMemory();
    row->marks = TaskGetBlock(MARKS * sizeof(LitSprite));
    row->sheet = LoadPacked(FILE_COURSE_MARKS);
    row->used = scene->used[row->slot];
    TaskSetEnd(SlotMarksEnd);
    for (i = 0; i < MARKS; i++) {
        y = scene->slots[row->slot].courses[i] ? -8 : -144;
        row->marks[i].x = i * 16 - 120;
        row->marks[i].y = y;
        row->marks[i].sheet = row->sheet;
        row->marks[i].frame = 5;
        row->marks[i].bright = 0xFF;
        row->marks[i].palette = 0;
        row->marks[i].flip = 0;
    }
    row->blink = 0;
    TaskSetStep(SlotMarksDraw);
}

/*
 * @routine 80033AE4 SlotMarksDraw
 * WHAT IT DOES: Draws the course marks of a slot's row.
 * HOW: The picked slot's won marks swell from bright to dark and back over 32 steps, the others and the
 *      marks of courses not won stay dim. A dim row stands closer together, a chosen one flashes.
 * Entry: the row. Exit: nothing.
 */
void SlotMarksDraw(SlotRow *row) {
    SaveSlots *scene;
    u16 shade;
    s32 level;
    s32 i;

    scene = SceneMemory();
    if (scene->state >= SLOTS_WINDOW_OPEN) {
        shade = 0x60;
        row->blink = 0;
    } else if (scene->state == SLOTS_SLIDE_IN) {
        shade = 0xFF;
    } else if (scene->slot == row->slot) {
        if (scene->state < SLOTS_CHOSEN) {
            shade = 0xFE;
        } else {
            shade = 0xFF;
            row->blink = 0;
        }
    } else {
        row->blink = 0;
        shade = row->slot == NEW_GAME ? 0xFE : 0x60;
    }
    for (i = 0; i < MARKS; i++) {
        level = shade;
        if (level == 0xFE) {
            if (row->slot != NEW_GAME) {
                if (scene->slots[row->slot].courses[i] == 1) {
                    if (row->blink < 16) {
                        row->marks[i].bright = level - (row->blink + 1) * 8;
                    } else if (row->blink != 31) {
                        row->marks[i].bright = row->blink * 8 | 6;
                    } else {
                        row->marks[i].bright = level;
                    }
                } else {
                    row->marks[i].bright = 0x60;
                }
            } else {
                if (scene->slots[NEW_GAME].courses[i] == 1) {
                    row->marks[i].bright = level;
                } else {
                    row->marks[i].bright = 0x60;
                }
            }
        } else {
            row->marks[i].bright = shade;
            if (shade == 0xFF && scene->state != SLOTS_CHOSEN) {
                if (scene->slots[row->slot].courses[i] == 1) {
                    row->marks[i].bright = 0xFE;
                } else {
                    row->marks[i].bright = 0x60;
                }
            } else if (shade == 0x60) {
                if (scene->slots[row->slot].courses[i] != 1) {
                    row->marks[i].bright = 0x30;
                }
            }
        }
        if (shade != 0x60) {
            row->marks[i].x = i * 16 - 120 + scene->shift[row->slot];
        } else {
            row->marks[i].x = i * 15 - 114 + scene->shift[row->slot];
        }
        row->marks[i].palette = 0;
        if (scene->state == SLOTS_CHOSEN && row->slot == scene->slot && (scene->timer & 1)) {
            row->marks[i].palette = 0xFF;
        }
        DrawAdd(row->slot + 9, 0, SheetSpriteDrawLit, &row->marks[i]);
    }
    if (shade == 0xFE && row->slot != NEW_GAME) {
        if (TickWhole()) {
            row->blink = (row->blink + 1) & 31;
        }
    } else {
        row->blink = 0;
    }
}

/*
 * @routine 80033E08 SlotMarksEnd
 * WHAT IT DOES: Ends a row's course marks.
 * HOW: Gives the pictures and the marks back.
 * Entry: the row. Exit: nothing.
 */
void SlotMarksEnd(SlotRow *row) {
    row->sheet = BlockFree(row->sheet);
    row->marks = BlockFree(row->marks);
}

/*
 * @routine 80033E40 SlotEmptyInit
 * WHAT IT DOES: Starts the line of text an empty slot shows.
 * HOW: Loads the letters and sets the line up.
 * Entry: the row. Exit: nothing.
 */
void SlotEmptyInit(SlotRow *row) {
    SaveSlots *scene;

    scene = SceneMemory();
    row->sheet = LettersLoad(1);
    row->used = scene->used[row->slot];
    TaskSetEnd(SlotEmptyEnd);
    row->line.x = -38;
    row->line.y = -4;
    row->line.text = slot_row_texts[TEXT_EMPTY];
    row->line.sheet = row->sheet;
    row->line.bright = 0xFF;
    row->line.palette = 0;
    row->line.alpha = 0xFF;
    row->blink = 0;
    TaskSetStep(SlotEmptyDraw);
}

/*
 * @routine 80033EDC SlotEmptyDraw
 * WHAT IT DOES: Draws the line of an empty slot.
 * HOW: Bright while the slot is picked or is the last one, dim otherwise and while a window is up.
 * Entry: the row. Exit: nothing.
 */
void SlotEmptyDraw(SlotRow *row) {
    SaveSlots *scene;

    scene = SceneMemory();
    if ((row->slot != scene->slot && row->slot != NEW_GAME) || scene->state >= SLOTS_WINDOW_OPEN) {
        row->line.bright = 0x60;
    } else {
        row->line.bright = 0xFF;
    }
    row->line.x = -38 + scene->shift[row->slot];
    DrawAdd(row->slot + 9, 0, LettersDrawLine, &row->line);
}

/*
 * @routine 80033F50 SlotEmptyEnd
 * WHAT IT DOES: Ends the line.
 * HOW: Gives the letters back.
 * Entry: the row. Exit: nothing.
 */
void SlotEmptyEnd(SlotRow *row) {
    row->sheet = BlockFree(row->sheet);
}

/*
 * @routine 80033F7C SlotNumbersInit
 * WHAT IT DOES: Starts the fifteen course numbers of a slot's row.
 * HOW: 1 to 9 are written in the small letters, the six after them have pictures of their own. The
 *      number of a course that was won is lower, off the row's mark; the others stand off the screen.
 * Entry: the row. Exit: nothing.
 */
void SlotNumbersInit(SlotNumbers *row) {
    SaveSlots *scene;
    const SpriteSheet *sheet;
    s16 y;
    s32 i;

    scene = SceneMemory();
    sheet = LoadPacked(FILE_COURSE_MARKS);
    TaskSetEnd(SlotNumbersEnd);
    for (i = 0; i < MARKS; i++) {
        y = scene->slots[row->slot].courses[i] == 0 ? -144 : 0;
        if (i < 9) {
            sprintf(row->digits[i], "%d", i + 1);
            row->numbers[i].x = i * 16 - 112;
            row->numbers[i].y = y;
            row->numbers[i].text = row->digits[i];
            row->numbers[i].palette = 0;
            row->numbers[i].bright = 0xFF;
        } else {
            row->wide[i - 9].x = i * 16 - 120;
            row->wide[i - 9].y = y;
            row->wide[i - 9].sheet = sheet;
            row->wide[i - 9].frame = i + 4;
            row->wide[i - 9].bright = 0xFF;
            row->wide[i - 9].palette = 0;
            row->wide[i - 9].flip = 0;
        }
    }
    TaskSetStep(SlotNumbersDraw);
}

/*
 * @routine 800340F4 SlotNumbersDraw
 * WHAT IT DOES: Draws the course numbers of a slot's row.
 * HOW: As the marks, without their swelling: bright for a won course of the picked slot, half dark for
 *      the others, and flashing when the slot has been chosen.
 * Entry: the row. Exit: nothing.
 */
void SlotNumbersDraw(SlotNumbers *row) {
    SaveSlots *scene;
    u16 shade;
    s32 i;

    scene = SceneMemory();
    if (scene->state >= SLOTS_WINDOW_OPEN) {
        shade = 0x60;
    } else if (scene->state == SLOTS_SLIDE_IN) {
        shade = 0xFF;
    } else if (scene->slot == row->slot) {
        shade = scene->state < SLOTS_CHOSEN ? 0xFE : 0xFF;
    } else {
        shade = row->slot == NEW_GAME ? 0xFE : 0x60;
    }
    for (i = 0; i < MARKS; i++) {
        if (i < 9) {
            row->numbers[i].bright = shade;
        } else {
            row->wide[i - 9].bright = shade;
        }
        if (shade == 0xFF && scene->state != SLOTS_CHOSEN) {
            if (scene->slots[row->slot].courses[i] == 1) {
                if (i < 9) {
                    row->numbers[i].bright = 0xFE;
                } else {
                    row->wide[i - 9].bright = 0xFE;
                }
            } else {
                if (i < 9) {
                    row->numbers[i].bright = 0x60;
                } else {
                    row->wide[i - 9].bright = 0x60;
                }
            }
        } else if (shade == 0x60) {
            if (scene->slots[row->slot].courses[i] != 1) {
                if (i < 9) {
                    row->numbers[i].bright = 0x30;
                } else {
                    row->wide[i - 9].bright = 0x30;
                }
            }
        }
        if (shade != 0x60) {
            if (i < 9) {
                row->numbers[i].x = i * 16 - 112 + scene->shift[row->slot];
            } else {
                row->wide[i - 9].x = i * 16 - 120 + scene->shift[row->slot];
            }
        } else {
            if (i < 9) {
                row->numbers[i].x = i * 15 - 106 + scene->shift[row->slot];
            } else {
                row->wide[i - 9].x = i * 15 - 114 + scene->shift[row->slot];
            }
        }
        if (i < 9) {
            row->numbers[i].palette = 0;
        } else {
            row->wide[i - 9].palette = 0;
        }
        if (scene->state == SLOTS_CHOSEN && row->slot == scene->slot && (scene->timer & 1)) {
            if (i < 9) {
                row->numbers[i].palette = 0xFF;
            } else {
                row->wide[i - 9].palette = 0xFF;
            }
        }
        if (i < 9) {
            DrawAdd(row->slot + 9, 1, SmallLettersDrawDark, &row->numbers[i]);
        } else {
            DrawAdd(row->slot + 9, 1, SheetSpriteDrawLit, &row->wide[i - 9]);
        }
    }
}

/*
 * @routine 800343D0 SlotNumbersEnd
 * WHAT IT DOES: Ends a row's course numbers.
 * HOW: Gives the pictures back.
 * Entry: the row. Exit: nothing.
 */
void SlotNumbersEnd(SlotNumbers *row) {
    row->wide[0].sheet = BlockFree(row->wide[0].sheet);
}

/*
 * @routine 800343FC SlotTitleInit
 * WHAT IT DOES: Starts the screen's title and the words about the Rumble Pak.
 * HOW: Loads the letters and sets up both lines.
 * Entry: the two lines. Exit: nothing.
 */
void SlotTitleInit(SlotHelp *help) {
    SaveSlots *scene;
    const SpriteSheet *sheet;

    scene = SceneMemory();
    sheet = LettersLoad(1);
    TaskSetEnd(SlotTitleEnd);
    help->title.x = -120;
    help->title.y = -96;
    help->title.sheet = sheet;
    help->title.bright = 0xFF;
    help->title.palette = 0;
    help->title.alpha = 0xFF;
    help->help.x = scene->name_x + 10;
    help->help.y = NameTop(scene) + 10;
    help->help.sheet = sheet;
    help->help.bright = 0xFF;
    help->help.palette = 4;
    help->help.alpha = 0xFF;
    TaskSetStep(SlotTitleDraw);
}

/*
 * @routine 800344A8 SlotTitleDraw
 * WHAT IT DOES: Writes the title in the middle and, from SLOTS_NAME_RISE on, what is to be done with the Rumble Pak.
 * HOW: First to put it in, from SLOTS_NAME_BACK on not to take it out; when A was pressed the words flash.
 * Entry: the two lines. Exit: nothing.
 */
void SlotTitleDraw(SlotHelp *help) {
    SaveSlots *scene;

    scene = SceneMemory();
    if (scene->state <= SLOTS_CONFIRM || scene->saving) {
        help->title.text = slot_row_texts[scene->message];
        help->title.x = (288 - MessageWidth(help->title.text)) / 2 - 144;
        LettersWrite(help->title.sheet, help->title.text, help->title.x, help->title.y, help->title.bright,
                      help->title.alpha, help->title.palette, 8, 0);
        /* (before their window has come in they would stand above the console's screen, but in a higher one) */
        if (scene->state >= SLOTS_NAME_RISE && scene->name_y > NAME_OUT) {
            if (scene->state >= SLOTS_NAME_BACK) {
                help->help.text = slot_row_texts[TEXT_LEAVE_IN];
            } else {
                help->help.text = slot_row_texts[TEXT_PUT_IN];
            }
            if (scene->state == SLOTS_NAME_SHOW || scene->state == SLOTS_NAME_AGAIN) {
                help->help.y = scene->name_rest + 10;
            } else {
                help->help.y = NameTop(scene) + 10;
            }
            if (scene->state < SLOTS_NAME_TAKEN || scene->state > SLOTS_NAME_BACK || (scene->timer & 1) == 0) {
                help->help.palette = 4;
            } else {
                help->help.palette = 0xFF;
            }
            LettersWrite(help->help.sheet, help->help.text, help->help.x, help->help.y, help->help.bright,
                          help->help.alpha, help->help.palette, 8, 0);
        }
    }
}

/*
 * @routine 80034640 SlotTitleEnd
 * WHAT IT DOES: Ends the title and the words.
 * HOW: Gives the letters back.
 * Entry: the two lines. Exit: nothing.
 */
void SlotTitleEnd(SlotHelp *help) {
    help->title.sheet = BlockFree(help->title.sheet);
}
