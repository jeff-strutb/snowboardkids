/* The SELECTION COMPLETE signs over the windows of the players who have chosen
 * their boards. */
#include "sbk.h"

#define PLAYERS 4
#define SHEET_WINDOW 0x24
#define FULL_SIZE 0x20
#define OPAQUE 0x100
#define BOARD_TAKEN 4
#define ALL_CHOSEN 0x10

typedef struct DoneSigns {
    OBJECT_HEAD(DoneSigns);
    /* 0x18 */ s16 x;
    /* 0x1A */ s16 y;
    /* 0x1C */ u16 alpha[PLAYERS]; /* 0 no sign */
} DoneSigns;

/* The windows' boards, as board_models.c makes them. */
typedef struct BoardModels {
    OBJECT_HEAD(BoardModels);
    /* 0x018 */ u8 pad018[0xE8];
    /* 0x100 */ u8 state[PLAYERS];
} BoardModels;

extern u16 selection_complete_text[]; /* "SELECTION COMPLETE." */
extern u8 board_menu_leave_frames;
extern BoardModels *menu_object_b;
extern BoardModels *menu_object_c;
extern s16 loaded_blocks[];
extern u8 player_count;
extern void *front_draw_list;

void SheetSpriteDrawLit(s16 x, s16 y, void *sheet, u16 n, u16 width, u16 height, u8 flip, u16 alpha, u8 color);
void TextDrawColour(s16 x, s16 y, u16 *text, u8 small, u16 alpha, u16 arg);
void *MemoryAddress(s32 handle);
void DrawQueueAdd(void *list, void (*draw)(Object *), Object *o);
void ObjectFree(Object *o);
void ObjectSetUpdate(Object *o, void (*update)(Object *));

/*
 * @routine 80028C68 BoardDoneSignsDraw
 * WHAT IT DOES: Draws the signs that are there, each with its text.
 * HOW: With two players a sign is four pieces wide and lies under the other,
 *   with more it is two pieces and stands in the player's quarter.
 * Entry: the signs. Exit: nothing.
 */
void BoardDoneSignsDraw(Object *arg) {
    DoneSigns *o = (DoneSigns *)arg;
    s32 player;

    for (player = 0; player < player_count; player++) {
        if (o->alpha[player] != 0) {
            if (player_count == 2) {
                SheetSpriteDrawLit(o->x, o->y + player * 0x64, MemoryAddress(loaded_blocks[SHEET_WINDOW]), 0, FULL_SIZE, FULL_SIZE, 0, o->alpha[player], 0);
                SheetSpriteDrawLit(o->x + 0x40, o->y + player * 0x64, MemoryAddress(loaded_blocks[SHEET_WINDOW]), 1, FULL_SIZE, FULL_SIZE, 0, o->alpha[player], 0);
                SheetSpriteDrawLit(o->x + 0x78, o->y + player * 0x64, MemoryAddress(loaded_blocks[SHEET_WINDOW]), 1, FULL_SIZE, FULL_SIZE, 0, o->alpha[player], 0);
                SheetSpriteDrawLit(o->x + 0xB0, o->y + player * 0x64, MemoryAddress(loaded_blocks[SHEET_WINDOW]), 2, FULL_SIZE, FULL_SIZE, 0, o->alpha[player], 0);
                TextDrawColour(o->x + 0x2E, o->y + player * 0x64 + 0xC, selection_complete_text, 0, o->alpha[player], 0);
            } else {
                SheetSpriteDrawLit(o->x + (player >= 2) * 0x8C, o->y + (player & 1) * 0x64, MemoryAddress(loaded_blocks[SHEET_WINDOW]), 8, FULL_SIZE, FULL_SIZE, 0, o->alpha[player], 0);
                SheetSpriteDrawLit(o->x + (player >= 2) * 0x8C + 0x40, o->y + (player & 1) * 0x64, MemoryAddress(loaded_blocks[SHEET_WINDOW]), 9, FULL_SIZE, FULL_SIZE, 0, o->alpha[player], 0);
                TextDrawColour(o->x + (player >= 2) * 0x8C + 0x24, o->y + (player & 1) * 0x64 + 3, selection_complete_text, 1, o->alpha[player], 0);
            }
        }
    }
}

/*
 * @routine 80028FF0 BoardDoneSignsUpdate
 * WHAT IT DOES: Brings up a player's sign once his board is taken and removes
 *   it when he goes back; ends the menu when all have chosen.
 * HOW: Alpha 1 starts the fade in. When board_menu_leave_frames is 0x10 every player's menu_stage becomes 3.
 * Entry: the signs. Exit: nothing; the object is freed at the end.
 */
void BoardDoneSignsUpdate(Object *arg) {
    DoneSigns *o = (DoneSigns *)arg;
    s32 player;
    BoardModels *taken = menu_object_b;
    BoardModels *second = menu_object_c;

    for (player = 0; player < player_count; player++) {
        if (o->alpha[player] == 0) {
            if (taken != NULL && (taken->state[player] == BOARD_TAKEN || second->state[player] == BOARD_TAKEN)) {
                o->alpha[player] = 1;
            }
        } else {
            if (o->alpha[player] != OPAQUE) {
                o->alpha[player] += 0x30;
                if (o->alpha[player] >= OPAQUE) {
                    o->alpha[player] = OPAQUE;
                }
            }
            if (riders[player].menu_stage == 1) {
                o->alpha[player] = 0;
            }
        }
    }
    if (board_menu_leave_frames == ALL_CHOSEN) {
        ObjectFree(arg);
        for (player = 0; player < player_count; player++) {
            riders[player].menu_stage = 3;
        }
    } else {
        DrawQueueAdd(&front_draw_list, BoardDoneSignsDraw, arg);
    }
}

/*
 * @routine 8002916C BoardDoneSignsInit
 * WHAT IT DOES: Starts the signs, none of them there yet.
 * HOW: The first sign's place depends on whether two or more windows stand.
 * Entry: the object. Exit: nothing.
 */
void BoardDoneSignsInit(Object *arg) {
    DoneSigns *o = (DoneSigns *)arg;
    s32 player;

    if (player_count == 2) {
        o->x = -0x6E;
        o->y = -0x4C;
    } else {
        o->x = -0x8C;
        o->y = -0x46;
    }
    for (player = 0; player < player_count; player++) {
        o->alpha[player] = 0;
    }
    ObjectSetUpdate(arg, BoardDoneSignsUpdate);
}

/*
 * @routine 800291F0 BoardMenuPartEnded
 * WHAT IT DOES: Nothing: the parts of the board menu call it as they end, each
 *   with its number.
 * HOW: Returns.
 * Entry: the part, 1 to 8. Exit: nothing.
 */
void BoardMenuPartEnded(s32 part) {
}
