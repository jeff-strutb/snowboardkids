/* The window about the Rumble Pak: what each player's pad holds, the messages
 * while it is looked for, and the question at the end. */
#include "sbk.h"

#define FULL_SIZE 0x20          /* a tile's width and height at its own size */
#define BRIGHT 0x100
#define DIM 0x60
#define FADE_SPEED 0x28
#define COLUMNS 14
#define ROWS 3
#define PADS 4
#define MESSAGE_LENGTH 52

/* places in the table of loaded files */
#define SHEET_ANSWERS 33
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

/* the answers' tiles */
#define TILE_PROMPT 5           /* and 6: the button to press, blinking */
#define TILE_CURSOR 0x12
#define TILE_FIRST 0x17
#define TILE_SECOND 0x18

/* codes in a text */
#define TEXT_COLOUR 0xFFFC      /* the next code is the palette */
#define TEXT_END 0xFFFF
#define GLYPH_P 0x19

enum {
    WINDOW_OPENING,
    WINDOW_PROMPT,
    WINDOW_MESSAGE,
    WINDOW_PROMPT_ONLY,
    WINDOW_CLOSING,
    WINDOW_GONE,
    WINDOW_HIDDEN,
    WINDOW_PLAIN,
    WINDOW_PADS,                /* the list of the four pads */
    WINDOW_QUESTION             /* "THIS OK?" */
};

typedef struct RumbleWindow {
    OBJECT_HEAD(RumbleWindow);
    s16 x;              /* 0x18 */
    s16 y;              /* 0x1A */
    s16 brightness;     /* 0x1C: the window's */
    s16 glow;           /* 0x1E: the cursor's */
    u16 timer;          /* 0x20 */
    u8 state;           /* 0x22 */
    u16 message;        /* 0x24 */
} RumbleWindow;

/* What the screen and its window tell each other. */
typedef struct {
    u8 pad00;
    u8 pad01;
    u8 state;           /* 0x02 */
    u16 message;        /* 0x04 */
    u16 wait;           /* 0x06 */
    u8 wait_only;       /* 0x08 */
    u8 choice;          /* 0x09: 0 the first answer, 1 the second */
} RumbleOrder;

extern s16 loaded_blocks[];        /* which loaded file each kind of picture is */
extern RumbleOrder rumble_order;
extern u8 player_count;           /* the players */
extern u8 pad_has_rumble[PADS];     /* 1: a pad with a Rumble Pak */
extern u16 rumble_messages[][MESSAGE_LENGTH];
extern u16 text_not_used[];        /* "NOT USED" */
extern u16 text_no_entry[];        /* "NO ENTRY" */
extern u16 text_rumble_pak[];        /* "RUMBLE PAK" */
extern void *front_draw_list;        /* the list of things to draw */

void *MemoryAddress(s32 file);
void SheetSpriteDraw(s16 x, s16 y, void *sheet, u16 tile, s32 width, s32 height, s32 flip, s32 palette);
void SheetSpriteDrawLit(s16 x, s16 y, void *sheet, u16 tile, s32 width, s32 height, s32 flip, s32 brightness, s32 palette);
void TextDrawColour(s16 x, s16 y, u16 *text, s32 small, s32 brightness, s32 palette);
void DrawQueueAdd();
void ObjectSetUpdate();
void ObjectFree();

/*
 * @routine 800305B8 RumbleWindowDraw
 * WHAT IT DOES: Draws the Rumble Pak window with what its state asks for: the
 *   list of the four pads, or a message, and with it the answers or the button.
 * HOW: The list needs more room, so its top is 8 higher and its bottom 8 lower
 *   than the message's. A pad past the players is "NO ENTRY" and dim.
 * Entry: self, the window. Exit: nothing.
 */
void RumbleWindowDraw(RumbleWindow *self) {
    void *sheet;
    s32 i;
    s32 j;
    s32 margin;
    s32 brightness;
    u16 number[5];
    u16 *use;

    if (self->state == WINDOW_PADS) {
        margin = 8;
    } else {
        margin = 0;
    }
    sheet = MemoryAddress(loaded_blocks[SHEET_WINDOW]);
    SheetSpriteDrawLit(self->x - 4, self->y - margin - 4, sheet, TOP_LEFT, FULL_SIZE, FULL_SIZE, 0, self->brightness, 0);
    sheet = MemoryAddress(loaded_blocks[SHEET_WINDOW]);
    SheetSpriteDrawLit(self->x + 0xD4, self->y - margin - 4, sheet, TOP_RIGHT, FULL_SIZE, FULL_SIZE, 0, self->brightness, 0);
    for (i = 0; i < COLUMNS; i++) {
        sheet = MemoryAddress(loaded_blocks[SHEET_WINDOW]);
        SheetSpriteDrawLit(self->x + i * 16, self->y - margin - 4, sheet, TOP, FULL_SIZE, FULL_SIZE, 0, self->brightness, 0);
        sheet = MemoryAddress(loaded_blocks[SHEET_WINDOW]);
        SheetSpriteDrawLit(self->x + i * 16, self->y + margin + 0x24, sheet, BOTTOM, FULL_SIZE, FULL_SIZE, 0, self->brightness, 0);
    }
    sheet = MemoryAddress(loaded_blocks[SHEET_WINDOW]);
    SheetSpriteDrawLit(self->x - 4, self->y + margin + 0x24, sheet, BOTTOM_LEFT, FULL_SIZE, FULL_SIZE, 0, self->brightness, 0);
    sheet = MemoryAddress(loaded_blocks[SHEET_WINDOW]);
    SheetSpriteDrawLit(self->x + 0xD4, self->y + margin + 0x24, sheet, BOTTOM_RIGHT, FULL_SIZE, FULL_SIZE, 0, self->brightness, 0);
    for (i = 0; i < ROWS; i++) {
        sheet = MemoryAddress(loaded_blocks[SHEET_WINDOW]);
        SheetSpriteDrawLit(self->x - 4, self->y + i * 16, sheet, LEFT, FULL_SIZE, FULL_SIZE, 0, self->brightness, 0);
        sheet = MemoryAddress(loaded_blocks[SHEET_WINDOW]);
        SheetSpriteDrawLit(self->x + 0xD4, self->y + i * 16, sheet, RIGHT, FULL_SIZE, FULL_SIZE, 0, self->brightness, 0);
        for (j = 0; j < COLUMNS; j++) {
            sheet = MemoryAddress(loaded_blocks[SHEET_WINDOW]);
            SheetSpriteDrawLit(self->x + j * 16, self->y + i * 16, sheet, MIDDLE, FULL_SIZE, FULL_SIZE, 0, self->brightness, 0);
        }
    }
    if (self->state == WINDOW_PADS) {
        for (i = 0; i < PADS; i++) {
            number[0] = TEXT_COLOUR;
            number[1] = 7;
            number[2] = i + 1;
            number[3] = GLYPH_P;
            number[4] = TEXT_END;
            if (i < player_count) {
                if (pad_has_rumble[i] == 1) {
                    use = text_rumble_pak;
                } else {
                    use = text_not_used;
                }
                brightness = (u16)self->brightness;
            } else {
                use = text_no_entry;
                brightness = DIM;
            }
            TextDrawColour(self->x + 0x10, self->y - margin + i * 16, number, 0, brightness, 0);
            TextDrawColour(self->x + 0x40, self->y - margin + i * 16, use, 0, brightness, 0);
        }
    } else {
        TextDrawColour(self->x, self->y, rumble_messages[self->message], 0, self->brightness, 0);
    }
    if (self->state == WINDOW_QUESTION) {
        if (rumble_order.choice == 0) {
            brightness = BRIGHT;
        } else {
            brightness = DIM;
        }
        sheet = MemoryAddress(loaded_blocks[SHEET_ANSWERS]);
        SheetSpriteDrawLit(self->x + 0x4C, self->y + 0x10, sheet, TILE_FIRST, FULL_SIZE, FULL_SIZE, 0, brightness, 0);
        if (brightness == BRIGHT) {
            brightness = DIM;
        } else {
            brightness = BRIGHT;
        }
        sheet = MemoryAddress(loaded_blocks[SHEET_ANSWERS]);
        SheetSpriteDrawLit(self->x + 0x4C, self->y + 0x20, sheet, TILE_SECOND, FULL_SIZE, FULL_SIZE, 0, brightness, 0);
        sheet = MemoryAddress(loaded_blocks[SHEET_ANSWERS]);
        SheetSpriteDrawLit(self->x + 0x4C, self->y + rumble_order.choice * 16 + 0x10, sheet, TILE_CURSOR, FULL_SIZE, FULL_SIZE, 0, self->glow, 0);
    }
    if (self->state == WINDOW_PROMPT || self->state == WINDOW_PROMPT_ONLY || self->state == WINDOW_PADS) {
        sheet = MemoryAddress(loaded_blocks[SHEET_ANSWERS]);
        SheetSpriteDraw(self->x + 0xD0, self->y + margin + 0x20, sheet, (self->timer >= 8) + TILE_PROMPT, FULL_SIZE, FULL_SIZE, 0, 0);
    }
}

/*
 * @routine 80030CC4 RumbleWindowRun
 * WHAT IT DOES: Runs the Rumble Pak window: takes the screen's orders, fades in
 *   and out, and keeps the button blinking or the cursor glowing.
 * HOW: The state is copied from rumble_order when it differs and written back at
 *   the end, so the fades can go on to the next state by themselves. State 5
 *   removes the window.
 * Entry: self, the window. Exit: rumble_order.state, the state it is in now.
 */
void RumbleWindowRun(Object *arg) {
    RumbleWindow *self = (RumbleWindow *)arg;

    if (rumble_order.state != self->state) {
        self->state = rumble_order.state;
        self->message = rumble_order.message;
        self->timer = 0;
        self->glow = BRIGHT;
    }
    switch (self->state) {
    case WINDOW_OPENING:
        self->brightness += FADE_SPEED;
        if (self->brightness >= BRIGHT) {
            self->brightness = BRIGHT;
            if (rumble_order.wait_only == 1) {
                self->state = WINDOW_PROMPT_ONLY;
            } else {
                self->state = WINDOW_PROMPT;
            }
        }
        break;
    case WINDOW_PROMPT:
        self->timer = (self->timer + 1) & 0xF;
        break;
    case WINDOW_MESSAGE:
        self->timer = 0;
        break;
    case WINDOW_PROMPT_ONLY:
        self->timer = (self->timer + 1) & 0xF;
        break;
    case WINDOW_CLOSING:
        self->brightness -= FADE_SPEED;
        if (self->brightness <= 0) {
            self->brightness = 0;
            self->state = WINDOW_GONE;
        }
        break;
    case WINDOW_PLAIN:
        self->timer = 0;
        break;
    case WINDOW_PADS:
        self->timer = (self->timer + 1) & 0xF;
        break;
    case WINDOW_QUESTION:
        if (self->timer < 16) {
            self->glow -= 9;
        } else {
            self->glow += 9;
        }
        self->timer = (self->timer + 1) & 0x1F;
        break;
    }
    rumble_order.state = self->state;
    if (self->state == WINDOW_GONE) {
        ObjectFree(self);
    } else {
        DrawQueueAdd(&front_draw_list, RumbleWindowDraw, self);
    }
}

/*
 * @routine 80030EA8 RumbleWindowInit
 * WHAT IT DOES: Sets the Rumble Pak window up, dark until it is told to open.
 * HOW: Its place and state 6, in which it only waits.
 * Entry: self, the window. Exit: nothing.
 */
void RumbleWindowInit(RumbleWindow *self) {
    self->x = -0x70;
    self->y = -0x1C;
    self->state = WINDOW_HIDDEN;
    self->brightness = 0;
    self->timer = 0;
    self->message = 0;
    ObjectSetUpdate(self, RumbleWindowRun);
}
