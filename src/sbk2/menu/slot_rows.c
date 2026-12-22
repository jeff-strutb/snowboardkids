/* The rows of the screen where a saved game is picked: each slot's number and
 * course marks, the window that speaks of the Rumble Pak, and its words. */
#include "sbk2.h"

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

/* A plain picture on the screen. */
typedef struct {
    /* 0x0 */ s16 x, y;
    /* 0x4 */ void *sheet;
    /* 0x8 */ u16 picture;
    /* 0xA */ u8 shade;
    /* 0xB */ u8 padB;
} Picture; /* 0xC */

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

/* A line in the small letters. */
typedef struct {
    /* 0x0 */ s16 x, y;
    /* 0x4 */ u16 color;
    /* 0x6 */ u16 shade;
    /* 0x8 */ char *text;
} SmallText; /* 0xC */

/* What the screen shows of one saved game. */
typedef struct {
    /* 0x00 */ u8 pad00[0xC];
    /* 0x0C */ s32 money;
    /* 0x10 */ u8 courses[16]; /* 1 is a course that was won */
    /* 0x20 */ u8 pad20[0x3C];
} Slot; /* 0x5C */

typedef struct {
    /* 0x000 */ u8 pad000[0x938];
    /* 0x938 */ Slot slots[4]; /* the last is the game being played */
    /* 0xAA8 */ u8 padAA8[0x14];
    /* 0xABC */ s16 slide_x;
    /* 0xABE */ s16 window_x;
    /* 0xAC0 */ s16 window_y;
    /* 0xAC2 */ s16 moved_y;   /* where the lines stand while a question is up */
    /* 0xAC4 */ u16 frame;
    /* 0xAC6 */ u16 state;
    /* 0xAC8 */ u8 slot;       /* the one the cursor is on */
    /* 0xAC9 */ u8 title_on;
    /* 0xACA */ u8 padACA;
    /* 0xACB */ u8 title;
    /* 0xACC */ u8 padACC[2];
    /* 0xACE */ u8 used[4];
} SlotScene;

/* The slot's number, drawn in thirteen pieces. */
typedef struct {
    /* 0x00 */ Sprite pieces[13];
    /* 0xD0 */ u8 slot;
} SlotLabel;

/* The window that asks for the Rumble Pak. */
typedef struct {
    /* 0x00 */ Sprite *tiles;
    /* 0x04 */ Picture mark;
} PakWindow;

/* A row's course marks, or its line of text. */
typedef struct {
    /* 0x00 */ void *sheet;
    /* 0x04 */ Sprite *marks;
    /* 0x08 */ Letters line;
    /* 0x1C */ u8 slot;
    /* 0x1D */ u8 blink;
    /* 0x1E */ u8 used;
} SlotRow;

/* A row's course numbers: nine in small letters, six as pictures. */
typedef struct {
    /* 0x00 */ Sprite wide[6];
    /* 0x60 */ SmallText numbers[9];
    /* 0xCC */ char digits[9][4];
    /* 0xF0 */ u8 slot;
} SlotNumbers;

typedef struct {
    /* 0x00 */ Letters title;
    /* 0x14 */ Letters help;
} SlotHelp;

/* packed pictures in the cartridge, each from its start to its end */
extern u8 course_marks_file[];
extern u8 course_marks_file_end[];

extern u16 frame_counter; /* counts the frames */
extern u16 slot_number_pictures[];
extern u16 slot_panel_tiles[]; /* runs of the same tile: picture, count, flip; ends with 0xFFFF */
extern u16 *slot_row_texts[]; /* the texts: three titles, then the one of an empty slot */
extern u16 *slot_help_usual;
extern u16 *slot_help_other;

s32 sprintf(char *to, const char *format, ...);
s16 MessageWidth(u16 *text);
void SheetSpriteDraw();
void SheetSpriteDrawLit();
void SmallLettersDrawDark();
void LettersWrite(void *sheet, u16 *text, s16 x, s16 y, u8 shade, u8 alpha, u8 palette, u8 layer, u8 priority);
void LettersDrawLine();
void *LettersLoad(u8 which);
void TaskSetStep();
void TaskSetEnd();
void DrawAdd(u16 layer, s32 priority, void (*draw)(), void *data);

void SlotLabelDraw(SlotLabel *label);
void SlotLabelEnd(SlotLabel *label);
void SlotPakWindowDraw(PakWindow *window);
void SlotPakWindowEnd(PakWindow *window);
void SlotMarksDraw(SlotRow *row);
void SlotMarksEnd(SlotRow *row);
void SlotEmptyDraw(SlotRow *row);
void SlotEmptyEnd(SlotRow *row);
void SlotNumbersDraw(SlotNumbers *row);
void SlotNumbersEnd(SlotNumbers *row);
void SlotTitleDraw(SlotHelp *help);
void SlotTitleEnd(SlotHelp *help);

/*
 * @routine 800333E0 SlotLabelInit
 * WHAT IT DOES: Starts the label of a slot.
 * HOW: Loads the screen's pictures and gives them to all thirteen pieces.
 * Entry: the label. Exit: nothing.
 */
void SlotLabelInit(SlotLabel *label) {
    void *sheet;
    s32 i;

    SceneMemory();
    sheet = LoadPacked(course_marks_file, course_marks_file_end, 0x2278);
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
 *      turned over. A slot just chosen flashes every second frame.
 * Entry: the label. Exit: nothing.
 */
void SlotLabelDraw(SlotLabel *label) {
    SlotScene *scene;
    u16 step;
    u16 gap;
    s16 x;
    s32 shade;
    s32 priority;
    s32 i;

    scene = SceneMemory();
    if (scene->state < 50 && (scene->slot == label->slot || label->slot == 3)) {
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
    if (scene->state == 0) {
        step = 16;
        gap = 72;
        x = -144;
        shade = 0xFF;
    }
    for (i = 0; i < 13; i++) {
        if (i == 7) {
            x += gap;
        } else {
            x += step;
        }
        priority = 0;
        if (i == 6) {
            x -= step >> 1;
            label->pieces[6].picture = slot_number_pictures[i] + label->slot;
            if (label->slot == 3) {
                label->pieces[6].picture = slot_number_pictures[i] + scene->slot;
            }
            priority = 1;
        } else {
            label->pieces[i].picture = slot_number_pictures[i];
        }
        label->pieces[i].x = x;
        label->pieces[i].y = -24;
        label->pieces[i].color = label->slot + 1;
        if (label->slot == 3) {
            label->pieces[i].color = scene->slot + 1;
        }
        label->pieces[i].shade = shade;
        if (i >= 7) {
            label->pieces[i].flip = 1;
        } else {
            label->pieces[i].flip = 0;
        }
        if (label->slot == scene->slot && scene->state == 2 && (scene->frame & 1)) {
            label->pieces[i].color = 0xFF;
        }
        DrawAdd(label->slot + 9, priority, SheetSpriteDrawLit, &label->pieces[i]);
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
    SlotScene *scene;
    void *sheet;
    u16 place;
    u16 picture;
    s32 i;
    s32 j;

    scene = SceneMemory();
    sheet = LoadPacked(course_marks_file, course_marks_file_end, 0x2278);
    TaskSetEnd(SlotPakWindowEnd);
    window->tiles = TaskGetBlock(55 * sizeof(Sprite));
    for (i = 0; i < 55; i++) {
        window->tiles[i].sheet = sheet;
        window->tiles[i].shade = 0xFF;
        window->tiles[i].color = 0;
    }
    place = 0;
    for (i = 0; slot_panel_tiles[i * 3] != 0xFFFF; i++) {
        picture = slot_panel_tiles[i * 3];
        for (j = 0; j < slot_panel_tiles[i * 3 + 1]; j++) {
            window->tiles[place].picture = picture;
            window->tiles[place].flip = slot_panel_tiles[i * 3 + 2];
            place++;
        }
    }
    window->mark.x = scene->window_x + 152;
    window->mark.y = scene->window_y + 56;
    window->mark.sheet = sheet;
    window->mark.picture = 19;
    TaskSetStep(SlotPakWindowDraw);
}

/*
 * @routine 80033800 SlotPakWindowDraw
 * WHAT IT DOES: Draws the window and its blinking mark.
 * HOW: The tiles follow the scene's place. The mark changes between two pictures every eighth frame
 *      and stands at the moved place in states 8 and 11.
 * Entry: the window. Exit: nothing.
 */
void SlotPakWindowDraw(PakWindow *window) {
    SlotScene *scene;
    s32 row;
    s32 column;
    s32 x;
    s32 y;

    scene = SceneMemory();
    y = 0;
    for (row = 0; row < 5; row++) {
        x = 0;
        for (column = 0; column < 11; column++) {
            window->tiles[row * 11 + column].x = scene->window_x + x;
            window->tiles[row * 11 + column].y = scene->window_y + y;
            DrawAdd(8, 0, SheetSpriteDrawLit, &window->tiles[row * 11 + column]);
            x += 16;
        }
        y += 16;
    }
    if (scene->state == 8 || scene->state == 11) {
        window->mark.y = scene->moved_y + 56;
    } else {
        window->mark.y = scene->window_y + 56;
    }
    if ((frame_counter & 7) == 0) {
        window->mark.picture++;
        if (window->mark.picture >= 21) {
            window->mark.picture = 19;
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
    SlotScene *scene;
    s16 y;
    s32 i;

    scene = SceneMemory();
    row->marks = TaskGetBlock(15 * sizeof(Sprite));
    row->sheet = LoadPacked(course_marks_file, course_marks_file_end, 0x2278);
    row->used = scene->used[row->slot];
    TaskSetEnd(SlotMarksEnd);
    for (i = 0; i < 15; i++) {
        y = scene->slots[row->slot].courses[i] ? -8 : -144;
        row->marks[i].x = i * 16 - 120;
        row->marks[i].y = y;
        row->marks[i].sheet = row->sheet;
        row->marks[i].picture = 5;
        row->marks[i].shade = 0xFF;
        row->marks[i].color = 0;
        row->marks[i].flip = 0;
    }
    row->blink = 0;
    TaskSetStep(SlotMarksDraw);
}

/*
 * @routine 80033AE4 SlotMarksDraw
 * WHAT IT DOES: Draws the course marks of a slot's row.
 * HOW: The picked slot's won marks swell from bright to dark and back over 32 frames, the others and the
 *      marks of courses not won stay dim. A dim row stands closer together, a chosen one flashes.
 * Entry: the row. Exit: nothing.
 */
void SlotMarksDraw(SlotRow *row) {
    SlotScene *scene;
    u16 shade;
    s32 level;
    s32 i;

    scene = SceneMemory();
    if (scene->state >= 50) {
        shade = 0x60;
        row->blink = 0;
    } else if (scene->state == 0) {
        shade = 0xFF;
    } else if (scene->slot == row->slot) {
        if (scene->state < 2) {
            shade = 0xFE;
        } else {
            shade = 0xFF;
            row->blink = 0;
        }
    } else {
        row->blink = 0;
        shade = row->slot == 3 ? 0xFE : 0x60;
    }
    for (i = 0; i < 15; i++) {
        level = shade;
        if (level == 0xFE) {
            if (row->slot != 3) {
                if (scene->slots[row->slot].courses[i] == 1) {
                    if (row->blink < 16) {
                        row->marks[i].shade = level - (row->blink + 1) * 8;
                    } else if (row->blink != 31) {
                        row->marks[i].shade = row->blink * 8 | 6;
                    } else {
                        row->marks[i].shade = level;
                    }
                } else {
                    row->marks[i].shade = 0x60;
                }
            } else {
                if (scene->slots[3].courses[i] == 1) {
                    row->marks[i].shade = level;
                } else {
                    row->marks[i].shade = 0x60;
                }
            }
        } else {
            row->marks[i].shade = shade;
            if (shade == 0xFF && scene->state != 2) {
                if (scene->slots[row->slot].courses[i] == 1) {
                    row->marks[i].shade = 0xFE;
                } else {
                    row->marks[i].shade = 0x60;
                }
            } else if (shade == 0x60) {
                if (scene->slots[row->slot].courses[i] != 1) {
                    row->marks[i].shade = 0x30;
                }
            }
        }
        if (shade != 0x60) {
            row->marks[i].x = i * 16 - 120;
        } else {
            row->marks[i].x = i * 15 - 114;
        }
        row->marks[i].color = 0;
        if (scene->state == 2 && row->slot == scene->slot && (scene->frame & 1)) {
            row->marks[i].color = 0xFF;
        }
        DrawAdd(row->slot + 9, 0, SheetSpriteDrawLit, &row->marks[i]);
    }
    if (shade == 0xFE && row->slot != 3) {
        row->blink = (row->blink + 1) & 31;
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
    SlotScene *scene;

    scene = SceneMemory();
    row->sheet = LettersLoad(1);
    row->used = scene->used[row->slot];
    TaskSetEnd(SlotEmptyEnd);
    row->line.x = -38;
    row->line.y = -4;
    row->line.text = slot_row_texts[3];
    row->line.sheet = row->sheet;
    row->line.shade = 0xFF;
    row->line.palette = 0;
    row->line.alpha = 0xFF;
    row->blink = 0;
    TaskSetStep(SlotEmptyDraw);
}

/*
 * @routine 80033EDC SlotEmptyDraw
 * WHAT IT DOES: Draws the line of an empty slot.
 * HOW: Bright while the slot is picked or is the last one, dim otherwise and from state 50 on.
 * Entry: the row. Exit: nothing.
 */
void SlotEmptyDraw(SlotRow *row) {
    SlotScene *scene;

    scene = SceneMemory();
    if ((row->slot != scene->slot && row->slot != 3) || scene->state >= 50) {
        row->line.shade = 0x60;
    } else {
        row->line.shade = 0xFF;
    }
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
    SlotScene *scene;
    void *sheet;
    s16 y;
    s32 i;

    scene = SceneMemory();
    sheet = LoadPacked(course_marks_file, course_marks_file_end, 0x2278);
    TaskSetEnd(SlotNumbersEnd);
    for (i = 0; i < 15; i++) {
        y = scene->slots[row->slot].courses[i] == 0 ? -144 : 0;
        if (i < 9) {
            sprintf(row->digits[i], "%d", i + 1);
            row->numbers[i].x = i * 16 - 112;
            row->numbers[i].y = y;
            row->numbers[i].text = row->digits[i];
            row->numbers[i].color = 0;
            row->numbers[i].shade = 0xFF;
        } else {
            row->wide[i - 9].x = i * 16 - 120;
            row->wide[i - 9].y = y;
            row->wide[i - 9].sheet = sheet;
            row->wide[i - 9].picture = i + 4;
            row->wide[i - 9].shade = 0xFF;
            row->wide[i - 9].color = 0;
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
    SlotScene *scene;
    u16 shade;
    s32 i;

    scene = SceneMemory();
    if (scene->state >= 50) {
        shade = 0x60;
    } else if (scene->state == 0) {
        shade = 0xFF;
    } else if (scene->slot == row->slot) {
        shade = scene->state < 2 ? 0xFE : 0xFF;
    } else {
        shade = row->slot == 3 ? 0xFE : 0x60;
    }
    for (i = 0; i < 15; i++) {
        if (i < 9) {
            row->numbers[i].shade = shade;
        } else {
            row->wide[i - 9].shade = shade;
        }
        if (shade == 0xFF && scene->state != 2) {
            if (scene->slots[row->slot].courses[i] == 1) {
                if (i < 9) {
                    row->numbers[i].shade = 0xFE;
                } else {
                    row->wide[i - 9].shade = 0xFE;
                }
            } else {
                if (i < 9) {
                    row->numbers[i].shade = 0x60;
                } else {
                    row->wide[i - 9].shade = 0x60;
                }
            }
        } else if (shade == 0x60) {
            if (scene->slots[row->slot].courses[i] != 1) {
                if (i < 9) {
                    row->numbers[i].shade = 0x30;
                } else {
                    row->wide[i - 9].shade = 0x30;
                }
            }
        }
        if (shade != 0x60) {
            if (i < 9) {
                row->numbers[i].x = i * 16 - 112;
            } else {
                row->wide[i - 9].x = i * 16 - 120;
            }
        } else {
            if (i < 9) {
                row->numbers[i].x = i * 15 - 106;
            } else {
                row->wide[i - 9].x = i * 15 - 114;
            }
        }
        if (i < 9) {
            row->numbers[i].color = 0;
        } else {
            row->wide[i - 9].color = 0;
        }
        if (scene->state == 2 && row->slot == scene->slot && (scene->frame & 1)) {
            if (i < 9) {
                row->numbers[i].color = 0xFF;
            } else {
                row->wide[i - 9].color = 0xFF;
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
    SlotScene *scene;
    void *sheet;

    scene = SceneMemory();
    sheet = LettersLoad(1);
    TaskSetEnd(SlotTitleEnd);
    help->title.x = -120;
    help->title.y = -96;
    help->title.sheet = sheet;
    help->title.shade = 0xFF;
    help->title.palette = 0;
    help->title.alpha = 0xFF;
    help->help.x = scene->window_x + 10;
    help->help.y = scene->window_y + 10;
    help->help.sheet = sheet;
    help->help.shade = 0xFF;
    help->help.palette = 4;
    help->help.alpha = 0xFF;
    TaskSetStep(SlotTitleDraw);
}

/*
 * @routine 800344A8 SlotTitleDraw
 * WHAT IT DOES: Writes the title in the middle and, from state 6 on, what is to be done with the Rumble Pak.
 * HOW: First to put it in, from state 10 on not to take it out; in states 9 and 10 the words flash.
 * Entry: the two lines. Exit: nothing.
 */
void SlotTitleDraw(SlotHelp *help) {
    SlotScene *scene;

    scene = SceneMemory();
    if (scene->state < 61 || scene->title_on) {
        help->title.text = slot_row_texts[scene->title];
        help->title.x = (288 - MessageWidth(help->title.text)) / 2 - 144;
        LettersWrite(help->title.sheet, help->title.text, help->title.x, help->title.y, help->title.shade,
                      help->title.alpha, help->title.palette, 8, 0);
        if (scene->state >= 6) {
            if (scene->state >= 10) {
                help->help.text = slot_help_other;
            } else {
                help->help.text = slot_help_usual;
            }
            if (scene->state == 8 || scene->state == 11) {
                help->help.y = scene->moved_y + 10;
            } else {
                help->help.y = scene->window_y + 10;
            }
            if (scene->state < 9 || scene->state > 10 || (scene->frame & 1) == 0) {
                help->help.palette = 4;
            } else {
                help->help.palette = 0xFF;
            }
            LettersWrite(help->help.sheet, help->help.text, help->help.x, help->help.y, help->help.shade,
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
