/* The marks for a board's three qualities on the board menu: stars for one or
 * two players, numbers for more. */
#include "menu.h"

enum { STATS_FADE_IN, STATS_HOLD, STATS_FADE_OUT, STATS_END, STATS_GONE };

#define PLAYERS 4
#define KINDS 3
#define FLOW_LEAVE 9
#define SHEET_SELECT 0x21
#define SHEET_WINDOW 0x24
#define FULL_SIZE 0x20
#define OPAQUE 0x100
#define HALF_WIDTH 0x8C
#define STAR 0x25

typedef struct BoardStats {
    OBJECT_HEAD(BoardStats);
    s16 x[PLAYERS];
    s16 y[PLAYERS];
    s16 alpha;
    u8 state;
} BoardStats;
OBJECT_FITS(BoardStats);

extern u8 board_marks[24];     /* three marks, 1 to 3, for each of the three kinds */
extern s16 board_marks_places[3][4];  /* where the marks stand, x and y */
extern s16 board_marks_number_places[2][4];  /* where a player's number stands */
extern u8 player_count;
extern MenuFlow *current_task;

/*
 * @routine 800263D8 BoardStatsDraw
 * WHAT IT DOES: Draws the marks of the board under each player's cursor.
 * HOW: The first level's three boards and the special ones each have their own
 *   line; the special ones show question marks. A single player's marks are hidden
 *   once he has chosen and while the cursor is on the way back.
 * Entry: the marks. Exit: nothing.
 */
void BoardStatsDraw(Object *arg) {
    BoardStats *o = (BoardStats *)arg;
    s32 player;
    s32 i;
    u16 n;
    u16 board;
    char text[4];

    if (player_count < 3) {
        n = 0x10;
    } else {
        n = 0x11;
    }
    for (player = 0; player < player_count; player++) {
        if ((player_count >= 2 || riders[player].menu_stage == 0) && (player_count >= 2 || (player_count == 1 && board_menu.way_back == 0))) {
            if (riders[player].chosen_board >= 9 && riders[player].chosen_board < 12) {
                board = riders[player].chosen_board;
            } else {
                board = riders[player].chosen_board % KINDS;
            }
            SheetSpriteDrawLit(o->x[player], o->y[player], MemoryAddress(loaded_blocks[SHEET_SELECT]), n, FULL_SIZE, FULL_SIZE, 0, o->alpha, 0);
            if (player_count < 3) {
                if (board >= 9) {
                    AsciiTextDraw(o->x[player] + 0x38, o->y[player], (u8 *)"?", 0, o->alpha);
                } else {
                    for (i = 0; i < board_marks[board * 3]; i++) {
                        SheetSpriteDrawLit(o->x[player] + i * 0xC + 0x38, o->y[player] - 2, MemoryAddress(loaded_blocks[SHEET_WINDOW]), STAR, FULL_SIZE, FULL_SIZE, 0, o->alpha, 0);
                    }
                }
                if (board >= 9) {
                    AsciiTextDraw(o->x[player] + 0x38, o->y[player] + 0xC, (u8 *)"?", 0, o->alpha);
                } else {
                    for (i = 0; i < board_marks[board * 3 + 1]; i++) {
                        SheetSpriteDrawLit(o->x[player] + i * 0xC + 0x38, o->y[player] + 0xA, MemoryAddress(loaded_blocks[SHEET_WINDOW]), STAR, FULL_SIZE, FULL_SIZE, 0, o->alpha, 0);
                    }
                }
                if (board >= 9) {
                    AsciiTextDraw(o->x[player] + 0x38, o->y[player] + 0x18, (u8 *)"?", 0, o->alpha);
                } else {
                    for (i = 0; i < board_marks[board * 3 + 2]; i++) {
                        SheetSpriteDrawLit(o->x[player] + i * 0xC + 0x38, o->y[player] + 0x16, MemoryAddress(loaded_blocks[SHEET_WINDOW]), STAR, FULL_SIZE, FULL_SIZE, 0, o->alpha, 0);
                    }
                }
            } else {
                if (board >= 9) {
                    text[0] = '?';
                    text[1] = 0;
                }
                if (board < 9) {
                    sprintf(text, "%d", board_marks[board * 3]);
                }
                AsciiTextDraw(o->x[player] + 0x34, o->y[player], (u8 *)text, 0, o->alpha);
                if (board < 9) {
                    sprintf(text, "%d", board_marks[board * 3 + 1]);
                }
                AsciiTextDraw(o->x[player] + 0x34, o->y[player] + 8, (u8 *)text, 0, o->alpha);
                if (board < 9) {
                    sprintf(text, "%d", board_marks[board * 3 + 2]);
                }
                AsciiTextDraw(o->x[player] + 0x34, o->y[player] + 0x10, (u8 *)text, 0, o->alpha);
            }
            if (player_count >= 2) {
                if (player_count == 2) {
                    i = 0;
                } else {
                    i = 1;
                }
                if (player == 0 && MachineTouched()) {
                    /* (the picture says to press B) */
                    AsciiTextDraw(board_marks_number_places[i][0], board_marks_number_places[i][1], (u8 *)"TAP <\nTO CANCEL", 0, o->alpha);
                    continue;
                }
                SheetSpriteDrawLit(board_marks_number_places[i][(player & 1) * 2] + (player >= 2) * HALF_WIDTH, board_marks_number_places[i][(player & 1) * 2 + 1], MemoryAddress(loaded_blocks[SHEET_SELECT]), 0x12, FULL_SIZE, FULL_SIZE, 0, o->alpha, 0);
            }
        }
    }
}

/*
 * @routine 80026A54 BoardStatsUpdate
 * WHAT IT DOES: Fades the marks in, and out when the menu ends.
 * HOW: Steps by the first rider's menu_stage and the menu's flow.
 * Entry: the marks. Exit: nothing.
 */
void BoardStatsUpdate(Object *arg) {
    BoardStats *o = (BoardStats *)arg;

    switch (o->state) {
    case STATS_FADE_IN:
        o->alpha += TickStep(0x26);
        if (o->alpha >= OPAQUE) {
            o->alpha = OPAQUE;
            o->state = STATS_HOLD;
        }
        break;
    case STATS_HOLD:
        if (riders[0].menu_stage == 3) {
            o->state = STATS_FADE_OUT;
        }
        if (current_task->flow == FLOW_LEAVE) {
            o->state = STATS_GONE;
        }
        break;
    case STATS_FADE_OUT:
        o->alpha -= TickStep(0x40);
        if (o->alpha <= 0) {
            o->alpha = 0;
            o->state = STATS_END;
        }
        break;
    case STATS_END:
        o->state = STATS_GONE;
        break;
    }
    if (o->state == STATS_GONE) {
        ObjectFree(arg);
        BoardMenuPartEnded(5);
    } else {
        DrawQueueAdd(&front_draw_list, BoardStatsDraw, arg);
    }
}

/*
 * @routine 80026B88 BoardStatsInit
 * WHAT IT DOES: Starts the marks, clear, at their places.
 * HOW: Players 2 and 3 have theirs in the right half.
 * Entry: the object. Exit: nothing.
 */
void BoardStatsInit(Object *arg) {
    BoardStats *o = (BoardStats *)arg;
    s32 player;
    s32 layout;

    if (player_count < 3) {
        layout = player_count - 1;
    } else {
        layout = 2;
    }
    for (player = 0; player < player_count; player++) {
        o->x[player] = board_marks_places[layout][(player & 1) * 2] + (player >= 2) * HALF_WIDTH;
        o->y[player] = board_marks_places[layout][(player & 1) * 2 + 1];
    }
    o->alpha = 0;
    o->state = STATS_FADE_IN;
    ObjectSetUpdate(arg, BoardStatsUpdate);
}
