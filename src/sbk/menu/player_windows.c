/* The players' windows on the board menu for two to four players. */
#include "sbk.h"

enum { WINDOW_ENTER, WINDOW_HOLD, WINDOW_LEAVE, WINDOW_OUT };

#define PLAYERS 4
#define STEPS 0x18
#define SHEET_SMALL 0x1F
#define SHEET_SELECT 0x21
#define FULL_SIZE 0x20
#define OPAQUE 0x100
#define UNUSED_ALPHA 0xC0
#define TILE 0x10

typedef struct PlayerWindows {
    OBJECT_HEAD(PlayerWindows);
    /* 0x18 */ s16 x[PLAYERS];
    /* 0x20 */ s16 y[PLAYERS];
    /* 0x28 */ s16 home_x[PLAYERS];
    /* 0x30 */ s16 step_x[PLAYERS];
    /* 0x38 */ s16 step_y[PLAYERS];
    /* 0x40 */ s16 out_x;
    /* 0x42 */ u16 run[PLAYERS];
    /* 0x4A */ u16 rise[PLAYERS];
    /* 0x52 */ u16 sum[PLAYERS];
    /* 0x5A */ u8 state[PLAYERS];
} PlayerWindows;

extern Object *menu_object_b;
extern Object *menu_object_c;
extern s16 loaded_blocks[];
extern u8 player_count;
extern void *front_draw_list;

void SheetSpriteDrawLit(s16 x, s16 y, void *sheet, u16 n, u16 width, u16 height, u8 flip, u16 alpha, u8 color);
void AsciiTextDraw(s16 x, s16 y, char *text, u16 color, u16 alpha);
void BoardModelsInit(Object *arg);
void BoardNextModelsInit(Object *arg);
void BoardListInit(Object *arg);
void *MemoryAddress(s32 handle);
void DrawQueueAdd(void *list, void (*draw)(Object *), Object *o);
Object *ObjectMake(void (*update)(Object *), u16 pool, s32 priority);
void ObjectSetUpdate(Object *o, void (*update)(Object *));
int sprintf(char *out, const char *format, ...);

/*
 * @routine 80028354 PlayerWindowsDraw
 * WHAT IT DOES: Draws the windows: a frame of tiles in each player's colour with
 *   his number. With three players the fourth window is dim and marked as empty.
 * HOW: Two wide windows for two players, else four narrow ones. The top edge,
 *   the two sides and the bottom edge are laid tile by tile.
 * Entry: the windows. Exit: nothing.
 */
void PlayerWindowsDraw(Object *arg) {
    PlayerWindows *o = (PlayerWindows *)arg;
    s32 i;
    s32 k;
    s32 tiles;
    s32 across;
    s32 windows;
    char number[4];
    u16 alpha;
    u8 color;

    if (player_count == 2) {
        windows = 2;
    } else {
        windows = 4;
    }
    for (i = 0; i < windows; i++) {
        if (i == player_count) {
            alpha = UNUSED_ALPHA;
        } else {
            alpha = OPAQUE;
        }
        if (i == 0) {
            color = 2;
        } else {
            color = i + 5;
        }
        SheetSpriteDrawLit(o->x[i], o->y[i], MemoryAddress(loaded_blocks[SHEET_SELECT]), 0x22, FULL_SIZE, FULL_SIZE, 0, alpha, color);
        if (player_count == 2) {
            tiles = 11;
        } else {
            tiles = 3;
        }
        across = 0x38;
        for (k = 0; k < tiles; k++) {
            SheetSpriteDrawLit(o->x[i] + across, o->y[i], MemoryAddress(loaded_blocks[SHEET_SELECT]), 0x23, FULL_SIZE, FULL_SIZE, 0, alpha, color);
            across += TILE;
        }
        SheetSpriteDrawLit(o->x[i] + across, o->y[i], MemoryAddress(loaded_blocks[SHEET_SELECT]), 0x24, FULL_SIZE, FULL_SIZE, 0, alpha, color);
        if (player_count == 2) {
            across = 0xF8;
        } else {
            across = 0x78;
        }
        for (k = 0; k < 4; k++) {
            SheetSpriteDrawLit(o->x[i], o->y[i] + k * TILE + 0x10, MemoryAddress(loaded_blocks[SHEET_SELECT]), 0x25, FULL_SIZE, FULL_SIZE, 0, alpha, color);
            SheetSpriteDrawLit(o->x[i] + across, o->y[i] + k * TILE + 0x10, MemoryAddress(loaded_blocks[SHEET_SELECT]), 0x26, FULL_SIZE, FULL_SIZE, 0, alpha, color);
        }
        SheetSpriteDrawLit(o->x[i], o->y[i] + 0x50, MemoryAddress(loaded_blocks[SHEET_SELECT]), 0x27, FULL_SIZE, FULL_SIZE, 0, alpha, color);
        if (player_count == 2) {
            tiles = 14;
        } else {
            tiles = 6;
        }
        for (k = 0; k < tiles; k++) {
            SheetSpriteDrawLit(o->x[i] + k * TILE + 0x10, o->y[i] + 0x50, MemoryAddress(loaded_blocks[SHEET_SELECT]), 0x28, FULL_SIZE, FULL_SIZE, 0, alpha, color);
        }
        SheetSpriteDrawLit(o->x[i] + across - 8, o->y[i] + 0x50, MemoryAddress(loaded_blocks[SHEET_SELECT]), 0x29, FULL_SIZE, FULL_SIZE, 0, alpha, color);
        sprintf(number, "%d", i + 1);
        AsciiTextDraw(o->x[i] + 0x34, o->y[i] + 2, number, 0, alpha);
        if (alpha == UNUSED_ALPHA) {
            SheetSpriteDrawLit(o->x[i] + 2, o->y[i] + 0x24, MemoryAddress(loaded_blocks[SHEET_SMALL]), 0x90, FULL_SIZE, FULL_SIZE, 0, 0xF0, 0);
        }
    }
}

/*
 * @routine 800287EC PlayerWindowsUpdate
 * WHAT IT DOES: Moves the windows in along slanted lines and out the same way;
 *   makes the boards and the lists when the last window stands.
 * HOW: Each frame takes 0x18 steps of one dot across; a sum tells when a step down
 *   is due, as in drawing a line. A window leaves when its player's menu_stage is 4. When
 *   the first window is out all of them are stopped.
 * Entry: the windows. Exit: nothing; menu_object_b and menu_object_c get the boards. The object
 *   is not freed here.
 */
void PlayerWindowsUpdate(Object *arg) {
    PlayerWindows *o = (PlayerWindows *)arg;
    s32 i;
    s32 k;
    s32 j;
    s32 windows;
    s32 next;

    if (player_count == 2) {
        windows = 2;
    } else {
        windows = 4;
    }
    for (i = 0; i < windows; i++) {
        next = i + 1;
        switch (((PlayerWindows *)arg)->state[i]) {
        case WINDOW_ENTER:
            for (k = 0; k < STEPS; k++) {
                o->x[i] += o->step_x[i];
                o->sum[i] += o->rise[i];
                if (o->sum[i] >= o->run[i]) {
                    o->y[i] += o->step_y[i];
                    o->sum[i] -= o->run[i];
                }
                if (o->x[i] == o->home_x[i]) {
                    o->state[i] = WINDOW_HOLD;
                    if (windows == next) {
                        menu_object_b = ObjectMake(BoardModelsInit, 0, 0x62);
                        menu_object_c = ObjectMake(BoardNextModelsInit, 0, 0x62);
                        ObjectMake(BoardListInit, 0, 0x62);
                    }
                    break;
                }
            }
            break;
        case WINDOW_HOLD:
            if (riders[i].menu_stage == 4) {
                o->state[i] = WINDOW_LEAVE;
                o->sum[i] = 0;
            }
            break;
        case WINDOW_LEAVE:
            for (k = 0; k < STEPS; k++) {
                o->x[i] -= o->step_x[i];
                o->sum[i] += o->rise[i];
                if (o->sum[i] >= o->run[i]) {
                    o->y[i] -= o->step_y[i];
                    o->sum[i] -= o->run[i];
                }
                if (windows == next) {
                    if ((player_count == 2 && o->x[0] >= o->out_x) || (player_count >= 3 && o->out_x >= o->x[0])) {
                        for (j = 0; j < windows; j++) o->state[j] = WINDOW_OUT;
                        break;
                    }
                }
            }
            break;
        case WINDOW_OUT:
            break;
        }
    }
    DrawQueueAdd(&front_draw_list, PlayerWindowsDraw, arg);
}

/*
 * @routine 80028B0C PlayerWindowsInit
 * WHAT IT DOES: Starts the windows, out at the sides.
 * HOW: Two windows come from the right and the left, four in pairs from both
 *   sides. The slant is 0x68 down for 0x10E across, or for 0x90.
 * Entry: the object. Exit: nothing.
 */
void PlayerWindowsInit(PlayerWindows *o) {
    s32 i;

    if (player_count == 2) {
        o->out_x = 0xA0;
        o->x[0] = 0x90;
        o->y[0] = -0xC8;
        o->x[1] = -0x18C;
        o->y[1] = 0x6C;
        o->home_x[0] = -0x7E;
        o->home_x[1] = -0x7E;
        o->step_x[0] = -1;
        o->step_x[1] = 1;
        o->step_y[0] = 1;
        o->step_y[1] = -1;
        o->run[0] = 0x10E;
        o->run[1] = 0x10E;
        o->rise[0] = 0x68;
        o->rise[1] = 0x68;
    } else {
        o->out_x = -0x128;
        o->x[0] = -0x118;
        o->y[0] = -0xC8;
        o->x[1] = -0x118;
        o->y[1] = 0x6C;
        o->x[2] = 0x94;
        o->y[2] = -0xC8;
        o->x[3] = 0x94;
        o->y[3] = 0x6C;
        o->home_x[0] = -0x88;
        o->home_x[1] = -0x88;
        o->home_x[2] = 4;
        o->home_x[3] = 4;
        o->step_x[0] = 1;
        o->step_y[0] = 1;
        o->step_x[1] = 1;
        o->step_y[1] = -1;
        o->step_x[2] = -1;
        o->step_y[2] = 1;
        o->step_x[3] = -1;
        o->step_y[3] = -1;
        o->run[0] = 0x90;
        o->rise[0] = 0x68;
        o->run[1] = 0x90;
        o->rise[1] = 0x68;
        o->run[2] = 0x90;
        o->rise[2] = 0x68;
        o->run[3] = 0x90;
        o->rise[3] = 0x68;
    }
    for (i = 0; i < PLAYERS; i++) {
        o->sum[i] = 0;
        o->state[i] = WINDOW_ENTER;
    }
    ObjectSetUpdate(o, PlayerWindowsUpdate);
}
