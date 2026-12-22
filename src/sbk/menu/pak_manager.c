/* The screen that lists the notes on a Controller Pak and erases them: its
 * buttons, the list, the free space, the backgrounds, and its two windows. */
#include "sbk.h"

#define FULL_SIZE 0x20          /* a tile's width and height at its own size */
#define BRIGHT 0x100
#define HALF_BRIGHT 0x80
#define DIM 0x60
#define FADE_SPEED 0x28
#define NOTE_ROWS 5             /* notes on show at a time */
#define NAME_LENGTH 16
#define SMALL_FONT 8            /* the small font's palette */
#define BLOCK_SIZE 256          /* bytes in one page of a pak */

/* places in the table of loaded files */
#define SHEET_SCREEN 33
#define SHEET_ANSWERS 36
#define SHEET_BACKDROP 38
#define SHEET_WINDOW 41

/* the window's frame, tile by tile */
enum {
    TOP_LEFT = 2,
    TOP,
    TOP_RIGHT,
    LEFT,
    RIGHT,
    BOTTOM_LEFT,
    BOTTOM,
    BOTTOM_RIGHT,
    MIDDLE = 11
};

/* the screen's own tiles */
#define TILE_JOB_FIRST 1
#define TILE_JOB_SECOND 2
#define TILE_REPLY_FIRST 3
#define TILE_REPLY_SECOND 4
#define TILE_BUTTON_CURSOR 5
#define TILE_ROW_CURSOR 6       /* and 7, its right half */
#define TILE_PROMPT 5           /* and 6: the button to press, blinking */

/* the answers' tiles */
#define TILE_CURSOR 0x12
#define TILE_FIRST 0x17
#define TILE_SECOND 0x18

/* codes in a text */
#define TEXT_SPACE 0xFFFE
#define TEXT_END 0xFFFF
#define GLYPH_POINT 0x2C

/* which part of the screen the player is in */
enum {
    PICK_JOB,
    PICK_NOTE,
    PICK_REPLY,
    PICK_SURE
};

enum {
    NOTICE_OPENING,
    NOTICE_PROMPT,
    NOTICE_CLOSING,
    NOTICE_GONE
};

/* What the pak says of a note, as osPfsFileState gives it. */
typedef struct {
    u32 file_size;      /* 0x00 */
    u32 game_code;      /* 0x04: four letters */
    u16 company_code;   /* 0x08: two letters, 0 for an empty place */
    u8 ext_name[4];     /* 0x0A */
    u8 game_name[NAME_LENGTH]; /* 0x0E */
} PakNote; /* 0x20 */

typedef struct {
    u8 job;             /* 0x00: the button chosen at the top */
    u8 note;            /* 0x01: the note under the cursor */
    u8 reply;           /* 0x02: the button chosen at the bottom */
    u8 part;            /* 0x03: PICK_JOB and on */
    u8 row;             /* 0x04: the cursor's row in the list */
    u8 scrolled;
} PakScreen;

/* A row of two buttons. */
typedef struct ButtonRow {
    OBJECT_HEAD(ButtonRow);
    s16 x;              /* 0x18 */
    s16 y;              /* 0x1A */
    s16 brightness;     /* 0x1C: the cursor's */
    u16 timer;          /* 0x1E */
} ButtonRow;

typedef struct SpaceCount {
    OBJECT_HEAD(SpaceCount);
    s16 notes_x;        /* 0x18 */
    s16 notes_y;        /* 0x1A */
    s16 pages_x;        /* 0x1C */
    s16 pages_y;        /* 0x1E */
} SpaceCount;

typedef struct NoteList {
    OBJECT_HEAD(NoteList);
    s16 number_x;       /* 0x18 */
    s16 number_y;       /* 0x1A */
    s16 name_x;         /* 0x1C */
    s16 name_y;         /* 0x1E */
    s16 game_x;         /* 0x20 */
    s16 game_y;         /* 0x22 */
    s16 company_x;      /* 0x24 */
    s16 company_y;      /* 0x26 */
    s16 pages_x;        /* 0x28 */
    s16 pages_y;        /* 0x2A */
    s16 cursor_x;       /* 0x2C */
    s16 cursor_y;       /* 0x2E */
    s16 brightness;     /* 0x30: the cursor's */
    u16 timer;          /* 0x32 */
} NoteList;

/* A picture laid out in tiles, as TileMapOpen sets it up. */
typedef struct {
    s16 x;              /* 0x00 */
    s16 y;              /* 0x02 */
    s16 tile_width;     /* 0x04 */
    s16 tile_height;    /* 0x06 */
    s16 columns;        /* 0x08 */
    s16 rows;           /* 0x0A */
    s16 window_x;           /* 0x0C: the part of the screen it may fill */
    s16 window_y;            /* 0x0E */
    s16 window_width;          /* 0x10 */
    s16 window_height;         /* 0x12 */
    void *texels;
    void *map;
    void *tiles;
    void *palettes;
    s16 unread;
} TileMap; /* 0x28 */

typedef struct Backdrop {
    OBJECT_HEAD(Backdrop);
    s16 columns;        /* 0x18 */
    s16 rows;           /* 0x1A */
    TileMap map;        /* 0x1C */
} Backdrop;

typedef struct NoticeWindow {
    OBJECT_HEAD(NoticeWindow);
    s16 x;              /* 0x18 */
    s16 y;              /* 0x1A */
    s16 brightness;     /* 0x1C */
    u16 timer;          /* 0x1E */
    u8 state;           /* 0x20 */
} NoticeWindow;

typedef struct SureWindow {
    OBJECT_HEAD(SureWindow);
    s16 x;              /* 0x18 */
    s16 y;              /* 0x1A */
    u16 brightness;     /* 0x1C: the cursor's */
    u16 cursor;         /* 0x1E */
    u8 timer;           /* 0x20 */
} SureWindow;

extern s16 loaded_blocks[];        /* which loaded file each kind of picture is */
extern PakScreen pak_screen;
extern u8 erase_failed_state;           /* the notice window's state */
extern PakNote pak_notes[];    /* the pak's notes */
extern s32 pak_free_bytes;          /* the pak's free bytes */
extern s32 pak_free_notes;          /* the notes that can still be made on it */
extern u16 text_are_you_sure[];        /* "ARE YOU SURE?" */
extern u16 text_could_not_erase[];        /* "COULD NOT ERASE THE NOTE." */
extern void *back_draw_list;        /* the list of backgrounds to draw */
extern void *front_draw_list;        /* the list of things to draw */

void *MemoryAddress(s32 file);
void SheetSpriteDraw(s16 x, s16 y, void *sheet, u16 tile, s32 width, s32 height, s32 flip, s32 palette);
void SheetSpriteDrawLit(s16 x, s16 y, void *sheet, u16 tile, s32 width, s32 height, s32 flip, u16 brightness, s32 palette);
void TileMapDraw(TileMap *map, u8 solid, s16 columns, s16 rows);
void TextDrawColour(s16 x, s16 y, u16 *text, s32 small, s32 brightness, s32 palette);
void TileMapOpen(TileMap *map, void *file);
void DrawQueueAdd();
void ObjectSetUpdate();
void ObjectFree();

/*
 * @routine 80030EF0 PakJobButtonsDraw
 * WHAT IT DOES: Draws the two buttons at the top of the pak screen.
 * HOW: The chosen one is bright, the other half as bright, and the glowing
 *   cursor lies over the chosen one.
 * Entry: self, the row of buttons. Exit: nothing.
 */
void PakJobButtonsDraw(ButtonRow *self) {
    void *sheet;
    u16 brightness;

    if (pak_screen.job == 0) {
        brightness = BRIGHT;
    } else {
        brightness = HALF_BRIGHT;
    }
    sheet = MemoryAddress(loaded_blocks[SHEET_SCREEN]);
    SheetSpriteDrawLit(self->x, self->y, sheet, TILE_JOB_FIRST, FULL_SIZE, FULL_SIZE, 0, brightness, 0);
    if (brightness == BRIGHT) {
        brightness = HALF_BRIGHT;
    } else {
        brightness = BRIGHT;
    }
    sheet = MemoryAddress(loaded_blocks[SHEET_SCREEN]);
    SheetSpriteDrawLit(self->x + 0x70, self->y, sheet, TILE_JOB_SECOND, FULL_SIZE, FULL_SIZE, 0, brightness, 0);
    sheet = MemoryAddress(loaded_blocks[SHEET_SCREEN]);
    SheetSpriteDrawLit(self->x + pak_screen.job * 0x70, self->y, sheet, TILE_BUTTON_CURSOR, FULL_SIZE, FULL_SIZE, 0, self->brightness, 0);
}

/*
 * @routine 80031038 PakJobButtonsRun
 * WHAT IT DOES: Runs the top buttons: their cursor glows while the player picks
 *   between them and holds still once he is past them.
 * HOW: The brightness falls for 16 frames and rises for 16.
 * Entry: self, the row of buttons. Exit: nothing.
 */
void PakJobButtonsRun(ButtonRow *self) {
    switch (pak_screen.part) {
    case PICK_JOB:
        if (self->timer < 16) {
            self->brightness -= 8;
        } else {
            self->brightness += 8;
        }
        self->timer = (self->timer + 1) & 0x1F;
        break;
    case PICK_NOTE:
    case PICK_REPLY:
        self->brightness = BRIGHT;
        self->timer = 0;
        break;
    }
    DrawQueueAdd(&front_draw_list, PakJobButtonsDraw, self);
}

/*
 * @routine 800310EC PakJobButtonsInit
 * WHAT IT DOES: Sets the top buttons up.
 * HOW: Their place and full brightness.
 * Entry: self, the row of buttons. Exit: nothing.
 */
void PakJobButtonsInit(ButtonRow *self) {
    self->x = -0x68;
    self->y = -0x44;
    self->brightness = BRIGHT;
    self->timer = 0;
    ObjectSetUpdate(self, PakJobButtonsRun);
}

/*
 * @routine 8003112C PakReplyButtonsDraw
 * WHAT IT DOES: Draws the two buttons at the bottom of the pak screen.
 * HOW: Both are half bright until the player gets to them; then the chosen one
 *   is bright and has the cursor over it.
 * Entry: self, the row of buttons. Exit: nothing.
 */
void PakReplyButtonsDraw(ButtonRow *self) {
    void *sheet;
    u16 first;
    u16 second;

    if (pak_screen.part == PICK_REPLY) {
        if (pak_screen.reply == 0) {
            first = BRIGHT;
            second = HALF_BRIGHT;
        } else {
            first = HALF_BRIGHT;
            second = BRIGHT;
        }
    } else {
        first = HALF_BRIGHT;
        second = HALF_BRIGHT;
    }
    sheet = MemoryAddress(loaded_blocks[SHEET_SCREEN]);
    SheetSpriteDrawLit(self->x, self->y, sheet, TILE_REPLY_FIRST, FULL_SIZE, FULL_SIZE, 0, first, 0);
    sheet = MemoryAddress(loaded_blocks[SHEET_SCREEN]);
    SheetSpriteDrawLit(self->x + 0x70, self->y, sheet, TILE_REPLY_SECOND, FULL_SIZE, FULL_SIZE, 0, second, 0);
    if (pak_screen.part == PICK_REPLY) {
        sheet = MemoryAddress(loaded_blocks[SHEET_SCREEN]);
        SheetSpriteDrawLit(self->x + pak_screen.reply * 0x70, self->y, sheet, TILE_BUTTON_CURSOR, FULL_SIZE, FULL_SIZE, 0, self->brightness, 0);
    }
}

/*
 * @routine 80031294 PakReplyButtonsRun
 * WHAT IT DOES: Runs the bottom buttons: their cursor glows while the player
 *   picks between them.
 * HOW: The brightness falls for 16 frames and rises for 16.
 * Entry: self, the row of buttons. Exit: nothing.
 */
void PakReplyButtonsRun(ButtonRow *self) {
    switch (pak_screen.part) {
    case PICK_JOB:
        break;
    case PICK_NOTE:
        break;
    case PICK_REPLY:
        if (self->timer < 16) {
            self->brightness -= 8;
        } else {
            self->brightness += 8;
        }
        self->timer = (self->timer + 1) & 0x1F;
        break;
    }
    DrawQueueAdd(&front_draw_list, PakReplyButtonsDraw, self);
}

/*
 * @routine 80031330 PakReplyButtonsInit
 * WHAT IT DOES: Sets the bottom buttons up.
 * HOW: Their place and full brightness.
 * Entry: self, the row of buttons. Exit: nothing.
 */
void PakReplyButtonsInit(ButtonRow *self) {
    self->x = -0x68;
    self->y = 0x48;
    self->brightness = BRIGHT;
    self->timer = 0;
    ObjectSetUpdate(self, PakReplyButtonsRun);
}

/*
 * @routine 80031370 PakSpaceDraw
 * WHAT IT DOES: Draws how many notes and how many pages the pak has room for.
 * HOW: Fills a text with spaces and writes the digits into it from the last
 *   place back: two places for the notes, three for the pages.
 * Entry: self, the count. Exit: nothing.
 */
void PakSpaceDraw(SpaceCount *self) {
    s32 i;
    u16 text[4];
    s32 value;
    s32 j;
    s32 unused[2];

    i = 0;
    do {
        text[i] = TEXT_SPACE;
        i++;
    } while (i < 4);
    value = pak_free_notes;
    j = i = 0;
    do {
        text[1 - j] = value % 10;
        value /= 10;
        j++;
    } while (value != 0);
    text[2] = TEXT_END;
    TextDrawColour(self->notes_x, self->notes_y, text, 1, BRIGHT, SMALL_FONT);
    i = 0;
    do {
        text[i] = TEXT_SPACE;
        i++;
    } while (i < 4);
    value = pak_free_bytes / BLOCK_SIZE;
    j = i = 0;
    do {
        text[2 - j] = value % 10;
        value /= 10;
        j++;
    } while (value != 0);
    text[3] = TEXT_END;
    TextDrawColour(self->pages_x, self->pages_y, text, 1, BRIGHT, SMALL_FONT);
}

/*
 * @routine 800314E0 PakSpaceRun
 * WHAT IT DOES: Has the free space drawn each frame.
 * HOW: Puts it on the drawing list.
 * Entry: self, the count. Exit: nothing.
 */
void PakSpaceRun(SpaceCount *self) {
    DrawQueueAdd(&front_draw_list, PakSpaceDraw, self);
}

/*
 * @routine 80031510 PakSpaceInit
 * WHAT IT DOES: Sets the count of free space up.
 * HOW: The places of its two numbers, on one line.
 * Entry: self, the count. Exit: nothing.
 */
void PakSpaceInit(SpaceCount *self) {
    self->notes_x = -0x24;
    self->notes_y = 0x34;
    self->pages_x = 0x5C;
    self->pages_y = 0x34;
    ObjectSetUpdate(self, PakSpaceRun);
}

/*
 * @routine 80031550 PakNoteListDraw
 * WHAT IT DOES: Draws five of the pak's notes: number, name, game code, company
 *   code and size in pages, and the cursor.
 * HOW: The first note on show is the chosen one less the cursor's row. The
 *   pak's own letters lie 16 past the font's; what is not a digit or a capital
 *   in a code is a space. An extension letter goes behind a point after the
 *   name. The chosen note is bright while the player picks one.
 * Entry: self, the list. Exit: nothing.
 */
void PakNoteListDraw(NoteList *self) {
    void *sheet;
    s32 row;
    s32 i;
    s32 digit;
    s32 x;
    s32 brightness;
    s32 name_end;
    s32 pages;
    u16 number[4];
    u16 name[NAME_LENGTH + 3];
    u16 code[5];
    PakNote *entry;
    u16 note;
    u8 c;

    if (pak_screen.row == 0) {
        note = pak_screen.note;
    } else if (pak_screen.row == NOTE_ROWS - 1) {
        note = pak_screen.note - (NOTE_ROWS - 1);
    } else {
        note = pak_screen.note - pak_screen.row;
    }
    for (row = 0; row < NOTE_ROWS; row++) {
        if (pak_screen.part <= PICK_JOB) {
            brightness = 0xE0;
        } else if (note == pak_screen.note) {
            brightness = BRIGHT;
        } else {
            brightness = 0xE0;
        }
        if (note < 9) {
            number[0] = TEXT_SPACE;
            x = -4;
        } else {
            x = 0;
            number[0] = 1;
        }
        number[1] = (note + 1) % 10;
        number[2] = TEXT_END;
        TextDrawColour(self->number_x + x, self->number_y + row * 16, number, 1, brightness, SMALL_FONT);
        entry = &pak_notes[note];
        if (entry->company_code != 0) {
            name_end = 0;
            for (i = 0; i < NAME_LENGTH; i++) {
                c = pak_notes[note].game_name[i];
                if (c == 0 && name_end == 0) {
                    name_end = i;
                }
                if (c < 16) {
                    name[i] = TEXT_SPACE;
                } else {
                    name[i] = c - 16;
                }
            }
            name[NAME_LENGTH] = TEXT_SPACE;
            name[NAME_LENGTH + 1] = TEXT_SPACE;
            c = entry->ext_name[0];
            if (c != 0) {
                if (name_end == 0) {
                    name_end = NAME_LENGTH;
                }
                name[name_end] = GLYPH_POINT;
                name[name_end + 1] = c - 16;
            }
            name[NAME_LENGTH + 2] = TEXT_END;
            TextDrawColour(self->name_x, self->name_y + row * 16, name, 1, brightness, SMALL_FONT);
            for (i = 0; i < 4; i++) {
                c = pak_notes[note].game_code >> (24 - i * 8);
                c &= 0xFF;
                if (c < '0' || c > 'Z') {
                    code[i] = TEXT_SPACE;
                } else if (c >= 'A') {
                    code[i] = c - 'A' + 10;
                } else if (c > '9') {
                    code[i] = TEXT_SPACE;
                } else {
                    code[i] = c - '0';
                }
            }
            code[4] = TEXT_END;
            TextDrawColour(self->game_x, self->game_y + row * 16, code, 1, brightness, SMALL_FONT);
            for (i = 0; i < 2; i++) {
                c = entry->company_code >> (8 - i * 8);
                c &= 0xFF;
                if (c < '0' || c > 'Z') {
                    code[i] = TEXT_SPACE;
                } else if (c >= 'A') {
                    code[i] = c - 'A' + 10;
                } else if (c > '9') {
                    code[i] = TEXT_SPACE;
                } else {
                    code[i] = c - '0';
                }
            }
            code[2] = TEXT_END;
            TextDrawColour(self->company_x, self->company_y + row * 16, code, 1, brightness, SMALL_FONT);
            i = 0;
            do {
                number[i] = TEXT_SPACE;
                i++;
            } while (i < 3);
            pages = entry->file_size / BLOCK_SIZE;
            digit = i = 0;
            do {
                number[2 - digit] = pages % 10;
                pages /= 10;
                digit++;
            } while (pages != 0);
            number[3] = TEXT_END;
            TextDrawColour(self->pages_x, self->pages_y + row * 16, number, 1, brightness, SMALL_FONT);
        }
        note++;
    }
    if (pak_screen.part != PICK_JOB) {
        sheet = MemoryAddress(loaded_blocks[SHEET_SCREEN]);
        SheetSpriteDrawLit(self->cursor_x, self->cursor_y + pak_screen.row * 16, sheet, TILE_ROW_CURSOR, FULL_SIZE, FULL_SIZE, 0, self->brightness, 0);
        sheet = MemoryAddress(loaded_blocks[SHEET_SCREEN]);
        SheetSpriteDrawLit(self->cursor_x + 0x80, self->cursor_y + pak_screen.row * 16, sheet, TILE_ROW_CURSOR + 1, FULL_SIZE, FULL_SIZE, 0, self->brightness, 0);
    }
}

/*
 * @routine 80031A88 PakNoteListRun
 * WHAT IT DOES: Runs the list of notes: its cursor glows while the player picks
 *   a note and holds still otherwise.
 * HOW: The brightness falls for 16 frames and rises for 16.
 * Entry: self, the list. Exit: nothing.
 */
void PakNoteListRun(NoteList *self) {
    if (pak_screen.part == PICK_NOTE) {
        if (self->timer < 16) {
            self->brightness -= 9;
        } else {
            self->brightness += 9;
        }
        self->timer = (self->timer + 1) & 0x1F;
    } else {
        self->brightness = BRIGHT;
        self->timer = 0;
    }
    DrawQueueAdd(&front_draw_list, PakNoteListDraw, self);
}

/*
 * @routine 80031B24 PakNoteListInit
 * WHAT IT DOES: Sets the list of notes up.
 * HOW: The places of its columns on the first row, and the cursor's.
 * Entry: self, the list. Exit: nothing.
 */
void PakNoteListInit(NoteList *self) {
    self->number_x = -0x84;
    self->number_y = -0x20;
    self->name_x = -0x6A;
    self->name_y = -0x20;
    self->game_x = 0x2C;
    self->game_y = -0x20;
    self->company_x = 0x54;
    self->company_y = -0x20;
    self->pages_x = 0x69;
    self->pages_y = -0x20;
    self->cursor_x = -0x84;
    self->cursor_y = -0x1F;
    self->brightness = BRIGHT;
    self->timer = 0;
    ObjectSetUpdate(self, PakNoteListRun);
}

/*
 * @routine 80031BA0 PakBackdropDraw
 * WHAT IT DOES: Draws the pak screen's background.
 * HOW: Hands its tiles to TileMapDraw.
 * Entry: self, the background. Exit: nothing.
 */
void PakBackdropDraw(Backdrop *self) {
    TileMapDraw(&self->map, 0, self->columns, self->rows);
}

/*
 * @routine 80031BD4 PakBackdropRun
 * WHAT IT DOES: Has the background drawn each frame.
 * HOW: Puts it on the backgrounds' drawing list.
 * Entry: self, the background. Exit: nothing.
 */
void PakBackdropRun(Backdrop *self) {
    DrawQueueAdd(&back_draw_list, PakBackdropDraw, self);
}

/*
 * @routine 80031C04 PakBackdropInit
 * WHAT IT DOES: Sets the pak screen's background up.
 * HOW: Reads the loaded picture's layout and moves it 16 across and down.
 * Entry: self, the background. Exit: nothing.
 */
void PakBackdropInit(Backdrop *self) {
    TileMapOpen(&self->map, MemoryAddress(loaded_blocks[SHEET_BACKDROP]));
    self->map.x = 16;
    self->map.y = 16;
    self->columns = self->map.columns;
    self->rows = self->map.rows;
    ObjectSetUpdate(self, PakBackdropRun);
}

/*
 * @routine 80031C6C LonePictureDraw
 * WHAT IT DOES: Draws the background of the screen LogoOpen makes.
 * HOW: Hands its tiles to TileMapDraw, with 1 where the pak screen has 0.
 * Entry: self, the background. Exit: nothing.
 */
void LonePictureDraw(Backdrop *self) {
    TileMapDraw(&self->map, 1, self->columns, self->rows);
}

/*
 * @routine 80031CA0 LonePictureRun
 * WHAT IT DOES: Has that background drawn each frame.
 * HOW: Puts it on the backgrounds' drawing list.
 * Entry: self, the background. Exit: nothing.
 */
void LonePictureRun(Backdrop *self) {
    DrawQueueAdd(&back_draw_list, LonePictureDraw, self);
}

/*
 * @routine 80031CD0 LonePictureInit
 * WHAT IT DOES: Sets the background of the screen LogoOpen makes up.
 * HOW: Reads the loaded picture's layout and moves it 16 across and 32 down.
 * Entry: self, the background. Exit: nothing.
 */
void LonePictureInit(Backdrop *self) {
    TileMapOpen(&self->map, MemoryAddress(loaded_blocks[SHEET_BACKDROP]));
    self->map.x = 16;
    self->map.y = 32;
    self->columns = self->map.columns;
    self->rows = self->map.rows;
    ObjectSetUpdate(self, LonePictureRun);
}

/*
 * @routine 80031D3C EraseFailedDraw
 * WHAT IT DOES: Draws the window that says "COULD NOT ERASE THE NOTE."
 * HOW: Its frame is four wide tiles of one sheet. The button to press blinks
 *   once the window is open.
 * Entry: self, the window. Exit: nothing.
 */
void EraseFailedDraw(NoticeWindow *self) {
    void *sheet;

    sheet = MemoryAddress(loaded_blocks[SHEET_ANSWERS]);
    SheetSpriteDrawLit(self->x, self->y, sheet, 0, FULL_SIZE, FULL_SIZE, 0, self->brightness, 0);
    sheet = MemoryAddress(loaded_blocks[SHEET_ANSWERS]);
    SheetSpriteDrawLit(self->x + 0x40, self->y, sheet, 1, FULL_SIZE, FULL_SIZE, 0, self->brightness, 0);
    sheet = MemoryAddress(loaded_blocks[SHEET_ANSWERS]);
    SheetSpriteDrawLit(self->x + 0x78, self->y, sheet, 1, FULL_SIZE, FULL_SIZE, 0, self->brightness, 0);
    sheet = MemoryAddress(loaded_blocks[SHEET_ANSWERS]);
    SheetSpriteDrawLit(self->x + 0xB0, self->y, sheet, 2, FULL_SIZE, FULL_SIZE, 0, self->brightness, 0);
    TextDrawColour(self->x + 4, self->y + 4, text_could_not_erase, 0, self->brightness, 0);
    if (self->state == NOTICE_PROMPT) {
        sheet = MemoryAddress(loaded_blocks[SHEET_ANSWERS]);
        SheetSpriteDraw(self->x + 0xD4, self->y + 0x24, sheet, (self->timer >= 8) + TILE_PROMPT, FULL_SIZE, FULL_SIZE, 0, 0);
    }
}

/*
 * @routine 80031F40 EraseFailedRun
 * WHAT IT DOES: Runs the "COULD NOT ERASE THE NOTE." window: fades it in, lets
 *   its button blink, and fades it out when the screen says so.
 * HOW: The state is copied from erase_failed_state when it differs and written back at
 *   the end. State 3 removes the window.
 * Entry: self, the window. Exit: erase_failed_state, the state it is in now.
 */
void EraseFailedRun(Object *arg) {
    NoticeWindow *self = (NoticeWindow *)arg;

    if (erase_failed_state != self->state) {
        self->state = erase_failed_state;
    }
    switch (self->state) {
    case NOTICE_OPENING:
        self->brightness += FADE_SPEED;
        if (self->brightness >= BRIGHT) {
            self->brightness = BRIGHT;
            self->state = NOTICE_PROMPT;
        }
        break;
    case NOTICE_PROMPT:
        self->timer = (self->timer + 1) & 0xF;
        break;
    case NOTICE_CLOSING:
        self->brightness -= FADE_SPEED;
        if (self->brightness <= 0) {
            self->brightness = 0;
            self->state = NOTICE_GONE;
        }
        break;
    case NOTICE_GONE:
        break;
    }
    erase_failed_state = self->state;
    if (self->state == NOTICE_GONE) {
        ObjectFree(arg);
    } else {
        DrawQueueAdd(&front_draw_list, EraseFailedDraw, arg);
    }
}

/*
 * @routine 8003205C EraseFailedInit
 * WHAT IT DOES: Sets the "COULD NOT ERASE THE NOTE." window up.
 * HOW: Its place, dark and opening.
 * Entry: self, the window. Exit: nothing.
 */
void EraseFailedInit(NoticeWindow *self) {
    self->x = -0x70;
    self->y = -0x1C;
    self->state = NOTICE_OPENING;
    self->brightness = 0;
    self->timer = 0;
    ObjectSetUpdate(self, EraseFailedRun);
}

/*
 * @routine 8003209C EraseSureDraw
 * WHAT IT DOES: Draws the "ARE YOU SURE?" window, its two answers and the cursor.
 * HOW: Corners first, then the top and bottom edges column by column, then the
 *   middle row by row. The answer under the cursor is bright, the other dim.
 * Entry: self, the window. Exit: nothing.
 */
void EraseSureDraw(SureWindow *self) {
    void *sheet;
    s32 i;
    s32 j;
    s32 brightness;

    sheet = MemoryAddress(loaded_blocks[SHEET_WINDOW]);
    SheetSpriteDraw(self->x, self->y, sheet, TOP_LEFT, FULL_SIZE, FULL_SIZE, 0, 0);
    sheet = MemoryAddress(loaded_blocks[SHEET_WINDOW]);
    SheetSpriteDraw(self->x + 0x90, self->y, sheet, TOP_RIGHT, FULL_SIZE, FULL_SIZE, 0, 0);
    for (i = 0; i < 8; i++) {
        sheet = MemoryAddress(loaded_blocks[SHEET_WINDOW]);
        SheetSpriteDraw(self->x + i * 16 + 16, self->y, sheet, TOP, FULL_SIZE, FULL_SIZE, 0, 0);
        sheet = MemoryAddress(loaded_blocks[SHEET_WINDOW]);
        SheetSpriteDraw(self->x + i * 16 + 16, self->y + 0x30, sheet, BOTTOM, FULL_SIZE, FULL_SIZE, 0, 0);
    }
    sheet = MemoryAddress(loaded_blocks[SHEET_WINDOW]);
    SheetSpriteDraw(self->x, self->y + 0x30, sheet, BOTTOM_LEFT, FULL_SIZE, FULL_SIZE, 0, 0);
    sheet = MemoryAddress(loaded_blocks[SHEET_WINDOW]);
    SheetSpriteDraw(self->x + 0x90, self->y + 0x30, sheet, BOTTOM_RIGHT, FULL_SIZE, FULL_SIZE, 0, 0);
    for (i = 0; i < 2; i++) {
        sheet = MemoryAddress(loaded_blocks[SHEET_WINDOW]);
        SheetSpriteDraw(self->x, self->y + i * 16 + 16, sheet, LEFT, FULL_SIZE, FULL_SIZE, 0, 0);
        sheet = MemoryAddress(loaded_blocks[SHEET_WINDOW]);
        SheetSpriteDraw(self->x + 0x90, self->y + i * 16 + 16, sheet, RIGHT, FULL_SIZE, FULL_SIZE, 0, 0);
        for (j = 0; j < 8; j++) {
            sheet = MemoryAddress(loaded_blocks[SHEET_WINDOW]);
            SheetSpriteDraw(self->x + j * 16 + 16, self->y + i * 16 + 16, sheet, MIDDLE, FULL_SIZE, FULL_SIZE, 0, 0);
        }
    }
    TextDrawColour(self->x + 0x1C, self->y + 4, text_are_you_sure, 1, BRIGHT, 0);
    if (self->cursor == 0) {
        brightness = BRIGHT;
    } else {
        brightness = DIM;
    }
    sheet = MemoryAddress(loaded_blocks[SHEET_ANSWERS]);
    SheetSpriteDrawLit(self->x + 0x2C, self->y + 0x18, sheet, TILE_FIRST, FULL_SIZE, FULL_SIZE, 0, brightness, 0);
    if (brightness == BRIGHT) {
        brightness = DIM;
    } else {
        brightness = BRIGHT;
    }
    sheet = MemoryAddress(loaded_blocks[SHEET_ANSWERS]);
    SheetSpriteDrawLit(self->x + 0x2C, self->y + 0x28, sheet, TILE_SECOND, FULL_SIZE, FULL_SIZE, 0, brightness, 0);
    sheet = MemoryAddress(loaded_blocks[SHEET_ANSWERS]);
    SheetSpriteDrawLit(self->x + 0x2C, self->y + self->cursor * 16 + 0x18, sheet, TILE_CURSOR, FULL_SIZE, FULL_SIZE, 0, self->brightness, 0);
}

/*
 * @routine 80032534 EraseSureRun
 * WHAT IT DOES: Runs the "ARE YOU SURE?" window: follows the player's answer and
 *   makes the cursor glow until the screen leaves the question.
 * HOW: The brightness falls for 16 frames and rises for 16. The window goes as
 *   soon as pak_screen.part is not 3.
 * Entry: self, the window. Exit: nothing.
 */
void EraseSureRun(SureWindow *self) {
    self->cursor = pak_screen.reply;
    if (self->timer < 16) {
        self->brightness -= 9;
    } else {
        self->brightness += 9;
    }
    self->timer = (self->timer + 1) & 0x1F;
    if (pak_screen.part != PICK_SURE) {
        ObjectFree(self);
    } else {
        DrawQueueAdd(&front_draw_list, EraseSureDraw, self);
    }
}

/*
 * @routine 800325D0 EraseSureInit
 * WHAT IT DOES: Sets the "ARE YOU SURE?" window up.
 * HOW: Its place, the cursor on the second answer, full brightness.
 * Entry: self, the window. Exit: nothing.
 */
void EraseSureInit(SureWindow *self) {
    self->x = -0x54;
    self->y = -0x20;
    self->brightness = BRIGHT;
    self->cursor = 1;
    self->timer = 0;
    ObjectSetUpdate(self, EraseSureRun);
}
