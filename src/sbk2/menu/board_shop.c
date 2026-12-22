/* The shop: choosing one of the nine places for a board, three to a kind, and
 * buying a board for it from the row of boards on sale. */
#include "sbk2.h"

/* what the game carries from screen to screen */
typedef struct GameInfo {
    /* 0x00 */ s32 money;
    /* 0x04 */ u8 mode;       /* 0 the story; the title sets 0xFE and 0xFF for two others */
    /* 0x05 */ u8 pad05[2];
    /* 0x07 */ u8 course;
    /* 0x08 */ u8 player_count;
    /* 0x09 */ u8 rider[4];
    /* 0x0D */ u8 pad0D[8];
    /* 0x15 */ u8 pad15[4];   /* one for each player, 0 when the rider changes */
    /* 0x19 */ u8 pad19;
    /* 0x1A */ u8 pad1A[4];
    /* 0x1E */ u8 pad1E[5];
    /* 0x23 */ u8 scene;      /* a scene to be shown, 0 for none */
    /* 0x24 */ u8 pad24;
    /* 0x25 */ u8 pad25;
} GameInfo;
extern GameInfo *session;
/* what is saved */
typedef struct Progress {
    /* 0x00 */ u8 pad00[8];
    /* 0x08 */ s32 pad08;
    /* 0x0C */ s32 pad0C;
    /* 0x10 */ u8 course[16];      /* 0 closed, 1 won, 4 lost, 5 newly open */
    /* 0x20 */ u8 course_seen[16]; /* not 0: it may be chosen outside the story */
    /* 0x30 */ u8 board[18];       /* the boards owned, from 1 on, 0 for none */
    /* 0x42 */ u8 more_board[9];
    /* 0x4B */ u8 special_board[3];
    /* 0x4E */ u8 rider_open[3];
    /* 0x51 */ u8 pad51;
    /* 0x52 */ u8 pad52[8];
} Progress;
extern Progress *saved_game;
typedef struct Camera {
    /* 0x00 */ s32 pad00;
    /* 0x04 */ u8 pad04[0xD6];
    /* 0xDA */ u16 id;
    /* 0xDC */ u8 padDC[0xFC];
} Camera; /* 0x1D8 */
/* the buttons newly pressed, for each player; the stick counts as the cross */
extern s32 pads_pressed[];
#define PRESSED_A 0x8000
#define PRESSED_B 0x4000
#define PRESSED_START 0x1000
#define PRESSED_UP 0x10800
#define PRESSED_DOWN 0x20400
#define PRESSED_RIGHT 0x40100
#define PRESSED_LEFT 0x80200
enum { SOUND_MOVE = 0x2B, SOUND_CHOOSE = 0x2C, SOUND_GO = 0x2D, SOUND_BACK = 0x2E };

#define PLACES 3         /* for boards, of each kind */
#define ROWS 4           /* boards on the screen at once */
#define PLAIN_BOARDS 13  /* always on sale */

/* 0x7A8 */
typedef struct BoardShop {
    /* 0x000 */ Camera camera[4];
    /* 0x760 */ void *shop_letters;
    /* 0x764 */ void *back_picture;
    /* 0x768 */ void *design_pictures;
    /* 0x76C */ void *window_frames;
    /* 0x770 */ void *number_letters;
    /* 0x774 */ void *window;
    /* 0x778 */ void *coin_pictures;
    /* 0x77C */ u16 timer;
    /* 0x77E */ u16 saying;        /* what the window says */
    /* 0x780 */ u8 pad780[4];
    /* 0x784 */ u8 shown[ROWS];    /* the boards on the screen, by their row in stock */
    /* 0x788 */ u8 stock[16];
    /* 0x798 */ u8 stock_count;
    /* 0x799 */ u8 cursor;         /* in shown */
    /* 0x79A */ u8 leaving;
    /* 0x79B */ u8 state;
    /* 0x79C */ u8 way;            /* the last move: 1 on, 2 back in the row of boards */
    /* 0x79D */ s8 sliding;
    /* 0x79E */ u8 place_new;      /* of nine */
    /* 0x79F */ u8 place_old;
    /* 0x7A0 */ u8 gone;           /* the board that leaves the screen */
    /* 0x7A1 */ s8 kind;
    /* 0x7A2 */ s8 slot;           /* of the kind's three */
    /* 0x7A3 */ u8 interrupt;
    /* 0x7A4 */ u8 words;
    /* 0x7A5 */ u8 pad7A5[3];
} BoardShop;

/* what BoardShop.state holds */
enum {
    SHOP_GREET = 0, SHOP_FIRST = 1, SHOP_KIND = 2, SHOP_SLIDE = 3, SHOP_KIND_TAKEN = 4, SHOP_SLOT = 5,
    SHOP_SLOT_TAKEN = 7, SHOP_OPEN = 12, SHOP_ROW_COMES = 15, SHOP_BOARD = 16, SHOP_ROW_GOES = 17,
    SHOP_ROLL = 18, SHOP_ROLLING = 19, SHOP_BOARD_TAKEN = 20, SHOP_ASK = 25, SHOP_YES = 26,
    SHOP_HAND_OVER = 27, SHOP_PAY = 28, SHOP_THANK = 29, SHOP_BYE = 50
};

extern u16 shop_board_prices[]; /* the prices */

/* files in the cartridge */
extern u8 coin_file[];
extern u8 number_letters_file[];
extern u8 coin_file_end[];
extern u8 number_letters_file_end[];
extern u8 shop_frames_sheet[];
extern u8 shop_frames_sheet_end[];
extern u8 shop_letters_sheet[];
extern u8 shop_letters_sheet_end[];
extern u8 paint_shop_picture[];
extern u8 designs_sheet[];
extern u8 paint_shop_picture_end[];
extern u8 designs_sheet_end[];

void BoardShopWaitLoad(void);
void BoardShopOpen(void);
void BoardShopUpdate(void);
void BoardShopGoodbye(void);
void BoardShopFade(void);
void BoardShopClose(void);
void BoardShopTell(void);
u8 BoardShopCountOwned(void);
void BoardShopRollRow(void);

void MenuViewFullScreen();
void PlayerMoneyAdd();
void PaintRevealStart(void *);
void PaintSparksStart(void *);
void PaintShopBoardStart(void *);
void PaintShopOldBoardStart(void *);
void PaintShopKeeperStart(void *);
void PaintShopRoomLoad(void *);
void PaintShopArrowsStart(void *);
void PaintShopKindStart(void *);
void PaintShopLevelStart(void *);
void PaintShopQuestionStart(void *);
void PaintShopMoneyStart(void *);
void PaintListStart(void *);
void PaintListLeaverStart(void *);
void PaintShopWordsStart(void *);
void PaintShopWindowStart(void *);
void *LettersLoad();
s32 RomLoadsLeft(void);
void ChannelPlayFullLowEcho();
void SoundOnceFullLowEcho();
void SceneEnd();
void SceneSetResult();
void SceneSetStep();
void SceneMakeTasks();
void *TaskStart();
void XformOrbit();
void ViewSetPlace();
void ViewGroupSetCamera(u16 camera, void *view);
void ViewFade();
s32 ViewFadeLeft();
void ViewRemove();

/*
 * @routine 8001A110 BoardShopStart
 * WHAT IT DOES: Makes the shop.
 * HOW: Four cameras, seven files and the first tasks. On sale are thirteen boards and those of the three special ones that were earned.
 * Entry: nothing. Exit: nothing.
 */
void BoardShopStart(void) {
    BoardShop *shop = SceneGetMemory(sizeof(BoardShop));
    Xform view;
    s32 i;

    SceneMakeTasks(20, 0, 0, 0, 0, 0, 0, 0);
    shop->timer = 0;
    shop->cursor = 0;
    shop->leaving = 0;
    shop->slot = 0;
    shop->kind = 0;
    shop->place_old = 0;
    shop->place_new = 0;
    shop->saying = 0;
    shop->state = SHOP_GREET;
    MenuViewFullScreen(&shop->camera[0], 0, 10, 0);
    MenuViewFullScreen(&shop->camera[1], 2, 20, 0);
    MenuViewFullScreen(&shop->camera[2], 8, 20, 1);
    MenuViewFullScreen(&shop->camera[3], 9, 5, 1);
    XformOrbit(&view, 0, 0, 0x580000, 0, 0, 0);
    ViewGroupSetCamera(shop->camera[0].id, &view);
    ViewGroupSetCamera(shop->camera[1].id, &view);
    shop->shop_letters = LoadPacked(shop_letters_sheet, shop_letters_sheet_end, 0x8A08);
    shop->back_picture = LoadPacked(paint_shop_picture, paint_shop_picture_end, 0x14410);
    shop->design_pictures = LoadPacked(designs_sheet, designs_sheet_end, 0x9488);
    shop->window_frames = LoadPacked(shop_frames_sheet, shop_frames_sheet_end, 0x1548);
    shop->number_letters = LoadPacked(number_letters_file, number_letters_file_end, 0x508);
    shop->coin_pictures = LoadPacked(coin_file, coin_file_end, 0x388);
    shop->window = LettersLoad(1);
    for (i = 0; i < ROWS; i++) {
        shop->shown[i] = i;
    }
    shop->stock_count = 0;
    for (i = 0; i < PLAIN_BOARDS; i++) {
        shop->stock_count++;
        shop->stock[i] = i;
    }
    for (i = 0; i < 3; i++) {
        if (saved_game->special_board[i] != 0) {
            shop->stock_count++;
            shop->stock[i + PLAIN_BOARDS] = saved_game->special_board[i];
        }
    }
    TaskStart(PaintShopKeeperStart, 0, 0, 0x63);
    TaskStart(PaintShopBoardStart, 0, 0, 0x5A);
    TaskStart(PaintShopRoomLoad, 0, 0, 0x5A);
    TaskStart(PaintShopQuestionStart, 0, 0, 0x5A);
    ViewFade(0, 0xFF, 0);
    shop->words = 0;
    shop->timer = 2;
    SceneSetStep(BoardShopWaitLoad);
}

/*
 * @routine 8001A3D8 BoardShopWaitLoad
 * WHAT IT DOES: Lets the shop come up when all of it is loaded.
 * HOW: Two frames, then waits for the loads and starts the fade.
 * Entry: nothing. Exit: nothing.
 */
void BoardShopWaitLoad(void) {
    BoardShop *shop = SceneMemory();

    if (shop->timer != 0) {
        shop->timer--;
    } else if (RomLoadsLeft() == 0) {
        ViewFade(0, 0, 0x10);
        SceneSetStep(BoardShopOpen);
    }
}

/*
 * @routine 8001A434 BoardShopOpen
 * WHAT IT DOES: Opens the shop when the fade is over.
 * HOW: Makes the window's task and hands over to the choosing.
 * Entry: nothing. Exit: nothing.
 */
void BoardShopOpen(void) {
    if (ViewFadeLeft(0) == 0) {
        TaskStart(PaintShopMoneyStart, 0, 0, 0x5A);
        SceneSetStep(BoardShopUpdate);
    }
}

/*
 * @routine 8001A478 BoardShopUpdate
 * WHAT IT DOES: Serves in the shop.
 * HOW: First the kind of board and then one of its three places, both to the side; then a board, up and down a row that goes round;
 *      then A to buy and B not to. Paying puts the board into the place chosen. Tasks of the shop's things move some of the states on.
 * Entry: nothing. Exit: nothing.
 */
void BoardShopUpdate(void) {
    BoardShop *shop = SceneMemory();
    s32 i;
    Progress *saved;
    s32 row;
    s32 kind;
    s32 slot;
    s32 bought;
    s8 old;
    u8 places;

    switch (shop->state) {
    case SHOP_GREET:
        ChannelPlayFullLowEcho(0xEA, 1);
        shop->state = SHOP_FIRST;
        break;
    case SHOP_OPEN:
        TaskStart(PaintShopArrowsStart, 0, 0, 0x5A);
        TaskStart(PaintShopKindStart, 0, 0, 0x5A);
        TaskStart(PaintShopLevelStart, 0, 0, 0x5A);
        shop->words = 1;
        TaskStart(PaintShopWordsStart, 0, 0, 0x5A);
        TaskStart(PaintShopWindowStart, 0, 0, 0x5A);
        shop->state = SHOP_KIND;
        break;
    case SHOP_KIND:
        old = shop->kind;
        if (pads_pressed[0] & PRESSED_LEFT) {
            shop->way = 0;
            shop->kind--;
            if (shop->kind < 0) {
                shop->kind = 2;
            }
        } else if (pads_pressed[0] & PRESSED_RIGHT) {
            shop->way = 1;
            shop->kind++;
            if (shop->kind >= 3) {
                shop->kind = 0;
            }
        }
        if (old != shop->kind) {
            ChannelPlayFullLowEcho(SOUND_MOVE, 0);
            shop->place_old = old * PLACES;
            shop->state = SHOP_SLIDE;
            shop->sliding = 1;
            shop->slot = 0;
            shop->place_new = shop->kind * PLACES;
            TaskStart(PaintShopOldBoardStart, 0, 0, 0x5A);
        } else if (pads_pressed[0] & (PRESSED_A | PRESSED_START)) {
            ChannelPlayFullLowEcho(SOUND_CHOOSE, 0);
            shop->timer = 0;
            shop->state = SHOP_KIND_TAKEN;
        } else if (pads_pressed[0] & PRESSED_B) {
            shop->leaving = 1;
        }
        break;
    case SHOP_SLIDE:
        if (shop->sliding == 0) {
            shop->state = SHOP_KIND;
        } else if (shop->sliding == -2) {
            shop->state = SHOP_SLOT;
        }
        break;
    case SHOP_KIND_TAKEN:
    case SHOP_SLOT_TAKEN:
        shop->timer++;
        if (shop->timer == 17) {
            shop->timer = 0;
            if (shop->state == SHOP_SLOT_TAKEN) {
                shop->words = 0;
                shop->state = SHOP_ROW_COMES;
                shop->timer = 0;
                TaskStart(PaintListStart, 0, 0, 0x5A);
                for (i = 0; i < ROWS; i++) {
                    shop->shown[i] = i;
                }
            } else {
                shop->state = SHOP_SLOT;
            }
        }
        break;
    case SHOP_SLOT:
        places = BoardShopCountOwned();
        old = shop->slot;
        if (pads_pressed[0] & PRESSED_LEFT) {
            shop->way = 0;
            shop->slot--;
            if (shop->slot < 0) {
                shop->slot = places - 1;
            }
        } else if (pads_pressed[0] & PRESSED_RIGHT) {
            shop->way = 1;
            shop->slot++;
            if (shop->slot == places) {
                shop->slot = 0;
            }
        }
        if (old != shop->slot) {
            ChannelPlayFullLowEcho(SOUND_MOVE, 0);
            shop->state = SHOP_SLIDE;
            shop->sliding = -1;
            shop->place_old = old + shop->kind * PLACES;
            shop->place_new = shop->slot + shop->kind * PLACES;
            TaskStart(PaintShopOldBoardStart, 0, 0, 0x5A);
        } else if (pads_pressed[0] & (PRESSED_A | PRESSED_START)) {
            ChannelPlayFullLowEcho(SOUND_CHOOSE, 0);
            shop->timer = 0;
            shop->state = SHOP_SLOT_TAKEN;
        } else if (pads_pressed[0] & PRESSED_B) {
            SoundOnceFullLowEcho(SOUND_BACK);
            shop->state = SHOP_KIND;
        }
        break;
    case SHOP_ROW_COMES:
        if (shop->timer != 0) {
            shop->timer = 0;
            shop->cursor = 0;
            ViewSetPlace(&shop->camera[2], 0, 0, -152, -77, 151, 90);
            shop->state = SHOP_BOARD;
            shop->words = 2;
        }
        break;
    case SHOP_BOARD:
        old = shop->cursor;
        shop->way = 0;
        if (pads_pressed[0] & PRESSED_UP) {
            if (shop->cursor == 0) {
                shop->way = 2;
                shop->gone = shop->shown[ROWS - 1];
                BoardShopRollRow();
                shop->state = SHOP_ROLL;
            } else {
                shop->cursor--;
            }
        } else if (pads_pressed[0] & PRESSED_DOWN) {
            if (shop->cursor == ROWS - 1) {
                shop->way = 1;
                shop->gone = shop->shown[0];
                BoardShopRollRow();
                shop->state = SHOP_ROLL;
            } else {
                shop->cursor++;
            }
        }
        if (old != shop->cursor || shop->way != 0) {
            ChannelPlayFullLowEcho(SOUND_MOVE, 0);
            shop->timer = 0;
        } else if (pads_pressed[0] & PRESSED_B) {
            SoundOnceFullLowEcho(SOUND_BACK);
            shop->state = SHOP_ROW_GOES;
            shop->words = 0;
            shop->timer = 0;
            ViewSetPlace(&shop->camera[2], 0, 0, -152, -112, 151, 111);
        } else if (pads_pressed[0] & (PRESSED_A | PRESSED_START)) {
            if (session->money >= shop_board_prices[shop->stock[shop->shown[shop->cursor]]]) {
                ChannelPlayFullLowEcho(SOUND_CHOOSE, 0);
                shop->state = SHOP_BOARD_TAKEN;
                shop->saying = 1;
                shop->timer = 0;
            } else {
                shop->timer = shop->timer;
                ChannelPlayFullLowEcho(0xEC, 1);
                shop->saying = 2;
            }
        } else if (shop->timer < 5) {
            shop->timer++;
        }
        break;
    case SHOP_ROW_GOES:
        if (shop->timer != 0) {
            shop->state = SHOP_KIND;
            shop->words = 1;
        }
        break;
    case SHOP_ROLL:
        TaskStart(PaintListLeaverStart, 0, 0, 0x5A);
        shop->state = SHOP_ROLLING;
        break;
    case SHOP_BOARD_TAKEN:
        shop->timer++;
        if (shop->timer == 17) {
            ChannelPlayFullLowEcho(0xEF, 1);
            shop->timer = 0;
            shop->state = SHOP_ASK;
        }
        break;
    case SHOP_ASK:
        if (pads_pressed[0] & PRESSED_B) {
            SoundOnceFullLowEcho(SOUND_BACK);
            shop->state = SHOP_BOARD;
        } else if (pads_pressed[0] & PRESSED_A) {
            shop->state = SHOP_YES;
            shop->saying = 3;
            shop->words = 0;
            shop->interrupt = 1;
            TaskStart(PaintRevealStart, 0, 0, 0x59);
            TaskStart(PaintSparksStart, 0, 0, 0x5F);
        }
        break;
    case SHOP_YES:
        shop->state = SHOP_HAND_OVER;
        shop->timer = 0;
        break;
    case SHOP_HAND_OVER:
        if (shop->timer != 0) {
            shop->state = SHOP_PAY;
            shop->timer = 0;
            shop->saying = 1;
            row = shop->shown[shop->cursor];
            kind = shop->kind;
            saved = saved_game;
            slot = shop->slot;
            bought = shop->stock[row];
            saved->board[kind * PLACES + slot] = bought + 1;
        }
        break;
    case SHOP_PAY:
        shop->timer = 0;
        PlayerMoneyAdd(-shop_board_prices[shop->stock[shop->shown[shop->cursor]]]);
        shop->state = SHOP_THANK;
        break;
    case SHOP_THANK:
        ChannelPlayFullLowEcho(0xEB, 1);
        shop->state = SHOP_ROW_GOES;
        break;
    }
    if (shop->leaving != 0) {
        ChannelPlayFullLowEcho(0xED, 1);
        shop->saying = 1;
        shop->timer = 30;
        shop->state = SHOP_BYE;
        SceneSetStep(BoardShopGoodbye);
    }
}

/*
 * @routine 8001AC30 BoardShopGoodbye
 * WHAT IT DOES: Lets the shopkeeper say goodbye.
 * HOW: Waits half a second.
 * Entry: nothing. Exit: nothing.
 */
void BoardShopGoodbye(void) {
    BoardShop *shop = SceneMemory();

    shop->timer--;
    if (shop->timer == 0) {
        SceneSetStep(BoardShopFade);
    }
}

/*
 * @routine 8001AC70 BoardShopFade
 * WHAT IT DOES: Starts the shop's last fade.
 * HOW: The leaving's kind gives its speed.
 * Entry: nothing. Exit: nothing.
 */
void BoardShopFade(void) {
    BoardShop *shop = SceneMemory();

    if (shop->leaving != 0) {
        if (shop->leaving == 2) {
            ViewFade(0, 0xFF, 10);
        } else {
            ViewFade(0, 0xFF, 0x10);
        }
        SceneSetStep(BoardShopClose);
    }
}

/*
 * @routine 8001ACC8 BoardShopClose
 * WHAT IT DOES: Takes the shop down when the fade is over.
 * HOW: Ends the four cameras and gives the seven files back.
 * Entry: nothing. Exit: nothing.
 */
void BoardShopClose(void) {
    BoardShop *shop = SceneMemory();

    if (ViewFadeLeft(0) == 0) {
        ViewRemove(&shop->camera[0]);
        ViewRemove(&shop->camera[1]);
        ViewRemove(&shop->camera[2]);
        ViewRemove(&shop->camera[3]);
        shop->shop_letters = BlockFree(shop->shop_letters);
        shop->back_picture = BlockFree(shop->back_picture);
        shop->design_pictures = BlockFree(shop->design_pictures);
        shop->window_frames = BlockFree(shop->window_frames);
        shop->number_letters = BlockFree(shop->number_letters);
        shop->window = BlockFree(shop->window);
        shop->coin_pictures = BlockFree(shop->coin_pictures);
        SceneEnd(BoardShopTell);
    }
}

/*
 * @routine 8001AD80 BoardShopTell
 * WHAT IT DOES: Tells the parent scene that the shop was left.
 * HOW: Result 1.
 * Entry: nothing. Exit: nothing.
 */
void BoardShopTell(void) {
    SceneSetResult(1);
}

/*
 * @routine 8001AD9C BoardShopCountOwned
 * WHAT IT DOES: Counts the player's boards of the kind chosen.
 * HOW: Looks through the kind's three places.
 * Entry: nothing. Exit: how many are not empty.
 */
u8 BoardShopCountOwned(void) {
    BoardShop *shop = SceneMemory();
    s32 i;
    u8 count = 0;

    for (i = 0; i < PLACES; i++) {
        if (saved_game->board[shop->kind * PLACES + i] != 0) {
            count++;
        }
    }
    return count;
}

/*
 * @routine 8001ADFC BoardShopRollRow
 * WHAT IT DOES: Moves the row of boards on sale on by one.
 * HOW: Steps all four that are shown; the row goes round.
 * Entry: nothing. Exit: nothing.
 */
void BoardShopRollRow(void) {
    BoardShop *shop = SceneMemory();
    s32 i;
    s32 step;

    step = shop->way == 1 ? 1 : -1;
    for (i = 0; i < ROWS; i++) {
        shop->shown[i] += step;
        if ((s8)shop->shown[i] < 0) {
            shop->shown[i] = shop->stock_count - 1;
        } else if ((s8)shop->shown[i] == shop->stock_count) {
            shop->shown[i] = 0;
        }
    }
}
