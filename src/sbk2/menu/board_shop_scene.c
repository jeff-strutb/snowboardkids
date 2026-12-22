/* The board shop: its scene, from loading to leaving, and buying a board. What
 * stands in it is drawn by tasks of their own. */
#include "sbk2.h"

enum { BUTTON_A = 0x8000, BUTTON_B = 0x4000, BUTTON_START = 0x1000 };
#define PRESS_RIGHT 0x40100 /* the pad or the stick */
#define PRESS_LEFT 0x80200

#define SHOWN_AT_ONCE 3
#define SOLD_OUT 0x80 /* added to a board's number once it is bought */

enum {
    SHOP_CHOOSE = 1,
    SHOP_SLIDE = 2,
    SHOP_PICKED = 3,
    SHOP_ASK = 4,
    SHOP_PAID = 5,
    SHOP_HAND_OVER = 6,
    SHOP_TOO_DEAR = 7,
    SHOP_IS_SOLD = 8,
    SHOP_LEAVE = 9,
    SHOP_OPENING = 20
};

typedef struct View {
    /* 0x000 */ u8 pad000[0xDA];
    /* 0x0DA */ u16 id;
    /* 0x0DC */ u8 pad0DC[0xFC];
} View; /* 0x1D8 */

typedef struct Shop {
    /* 0x000 */ View views[3];
    /* 0x588 */ void *files[6];
    /* 0x5A0 */ Xform turned; /* the board under the cursor turns round */
    /* 0x5C0 */ u16 timer;
    /* 0x5C2 */ u16 turn;
    /* 0x5C4 */ u8 pad5C4;
    /* 0x5C5 */ u8 state;
    /* 0x5C6 */ u8 scroll;   /* 1 to the left, 2 to the right */
    /* 0x5C7 */ u8 arrived;  /* how many boards have finished sliding */
    /* 0x5C8 */ s8 cursor;
    /* 0x5C9 */ u8 count;
    /* 0x5CA */ u8 boards[12];
    /* 0x5D6 */ u8 talk;     /* what the shopkeeper has to say, 0 once said */
    /* 0x5D7 */ u8 said;
    /* 0x5D8 */ u8 greeting;
    /* 0x5D9 */ u8 pad5D9[7];
} Shop; /* 0x5E0 */

typedef struct SaveData {
    /* 0x00 */ u8 mark[8];
    /* 0x08 */ s32 checksum;
    /* 0x0C */ s32 money;
    /* 0x10 */ u8 courses[16];
    /* 0x20 */ u8 battle_courses[16];
    /* 0x30 */ u8 boards[18];
    /* 0x42 */ u8 pad42[0x1A];
} SaveData; /* 0x5C */

typedef struct Game {
    /* 0x00 */ s32 money;
} Game;

typedef struct BoardTask {
    /* 0x00 */ u8 pad00[0x61];
    /* 0x61 */ u8 board;
    /* 0x62 */ u8 place;
} BoardTask;

extern s32 board_sale_costs[];      /* what each board costs */
extern Xform identity_matrix;      /* no turn, no move */
extern SaveData *saved_game;
extern Game *session;
extern u32 pads_pressed[];      /* the buttons pressed in this frame, by pad */
extern u8 coin_file[], number_letters_file[], number_letters_file_end[], shop_frames_sheet[], window_marks_sheet[], window_marks_sheet_end[];
extern u8 shop_frames_sheet_end[], coin_file_end[]; /* where the file before ends */
extern u8 shop_letters_sheet[], shop_letters_sheet_end[], board_shop_picture[], board_shop_picture_end[];

void MenuViewFullScreen();
s32 BoardShopListBoards(u8 *boards);
s32 RomLoadsLeft(void);
void PlayerMoneyAdd(s32 change);
void ChannelPlayFullLowEcho();
void SceneEnd();
void SceneSetResult();
void SceneSetStep();
void SceneMakeTasks();
void *TaskStart();
void TaskEndKind();
void TurnY(Xform *turned, u16 turn);
void XformOrbit();
void ViewGroupSetCamera(u16 id, Xform *place);
void ViewFade();
s32 ViewFadeLeft();
void ViewRemove();
void BoardShopKeeperStart();
void BoardShopBoardStart();
void BoardShopSpareStart();
void BoardShopRoomLoad();
void BoardShopArrowsStart();
void BoardShopNameStart();
void BoardShopLevelStart();
void BoardShopQuestionStart();
void BoardShopMoneyStart();
void BoardShopPriceStart();
void BoardShopStrengthsStart();
void BoardShopSoldStart();
void BoardShopGreetingStart();
void BoardSaleWaitLoad(void);
void BoardSaleGreet(void);
void BoardSaleGreeted(void);
void BoardSaleEmptyWait(void);
void BoardSaleChoose(void);
void BoardSaleGoodbye(void);
void BoardSaleClose(void);
void BoardSaleReturn(void);

/*
 * @routine 8001BDC0 BoardSaleInit
 * WHAT IT DOES: Opens the board shop.
 * HOW: Sets up its memory, views and files, asks which boards are for sale, and makes a task for each of the up to three shown at once and for the rest of the room. With two boards for sale each stands one place further on.
 * Entry: nothing. Exit: nothing.
 */
void BoardSaleInit(void) {
    Xform place;
    Shop *shop;
    BoardTask *board;
    s32 count;
    s32 i;

    shop = SceneGetMemory(sizeof(Shop));
    SceneMakeTasks(0x44, 6, 0, 0, 0, 0, 0, 0);
    shop->timer = 0;
    shop->state = 0;
    shop->scroll = 0;
    shop->arrived = 0;
    shop->count = 0;
    shop->talk = 0;
    shop->greeting = 1;
    MenuViewFullScreen(&shop->views[0], 0, 10, 0);
    MenuViewFullScreen(&shop->views[1], 8, 15, 1);
    MenuViewFullScreen(&shop->views[2], 1, 8, 1);
    XformOrbit(&place, 0, 0, 0x600000, 0, 0, 0);
    ViewGroupSetCamera(shop->views[0].id, &place);
    ViewFade(NULL, 0xFF, 0);
    shop->turned = identity_matrix;
    shop->turn = 0;
    shop->files[0] = LoadPacked(shop_letters_sheet, shop_letters_sheet_end, 0x8A08);
    shop->files[1] = LoadPacked(window_marks_sheet, window_marks_sheet_end, 0x1B48);
    shop->files[2] = LoadPacked(board_shop_picture, board_shop_picture_end, 0x14410);
    shop->files[3] = LoadPacked(shop_frames_sheet, shop_frames_sheet_end, 0x1548);
    shop->files[4] = LoadPacked(number_letters_file, number_letters_file_end, 0x508);
    shop->files[5] = LoadPacked(coin_file, coin_file_end, 0x388);
    TaskStart(BoardShopKeeperStart, 0, 0, 0x5A);
    shop->count = BoardShopListBoards(shop->boards);
    if (shop->count >= SHOWN_AT_ONCE) {
        count = SHOWN_AT_ONCE;
    } else {
        count = shop->count;
    }
    for (i = 0; i < count; i++) {
        board = TaskStart(BoardShopBoardStart, 0, 0, 0x5A);
        if (board != NULL) {
            board->board = i;
            board->place = i;
            if (shop->count == 2) {
                board->place = i + 1;
            }
        }
    }
    if (shop->count >= SHOWN_AT_ONCE) {
        TaskStart(BoardShopSpareStart, 0, 0, 0x5A);
    }
    TaskStart(BoardShopRoomLoad, 0, 0, 0x5A);
    TaskStart(BoardShopMoneyStart, 0, 0, 0x5A);
    if (shop->count != 0) {
        TaskStart(BoardShopNameStart, 1, 0, 0x5A);
        TaskStart(BoardShopLevelStart, 1, 0, 0x5A);
        TaskStart(BoardShopQuestionStart, 0, 0, 0x5A);
    }
    if (count >= SHOWN_AT_ONCE) {
        shop->cursor = 1;
    } else {
        shop->cursor = 0;
    }
    SceneSetStep(BoardSaleWaitLoad);
}

/*
 * @routine 8001C0D8 BoardSaleWaitLoad
 * WHAT IT DOES: Waits until the shop is ready to be seen, then fades it in.
 * HOW: Lets three frames pass and then waits for the loads.
 * Entry: nothing. Exit: nothing.
 */
void BoardSaleWaitLoad(void) {
    Shop *shop;

    shop = SceneMemory();
    shop->timer++;
    if (shop->timer >= 3) {
        shop->timer = 2;
        if (RomLoadsLeft() == 0) {
            shop->timer = 0;
            ViewFade(NULL, 0, 14);
            SceneSetStep(BoardSaleGreet);
        }
    }
}

/*
 * @routine 8001C144 BoardSaleGreet
 * WHAT IT DOES: Lets the shopkeeper greet the player, or say that nothing is left.
 * HOW: Waits for the fade. With no board for sale the shop only waits for a button after that.
 * Entry: nothing. Exit: nothing.
 */
void BoardSaleGreet(void) {
    Shop *shop;

    shop = SceneMemory();
    if (ViewFadeLeft(NULL) == 0) {
        if (shop->count != 0) {
            shop->talk = 1;
            ChannelPlayFullLowEcho(0xEA, 1);
            SceneSetStep(BoardSaleGreeted);
        } else {
            shop->talk = 3;
            ChannelPlayFullLowEcho(0xEE, 1);
            SceneSetStep(BoardSaleEmptyWait);
            TaskStart(BoardShopSoldStart, 0, 0, 0x5A);
        }
    }
}

/*
 * @routine 8001C1E0 BoardSaleGreeted
 * WHAT IT DOES: Starts the choosing once the greeting is over.
 * HOW: Makes the tasks of the price, the money and the cursor, and the arrows when there are two boards or more.
 * Entry: nothing. Exit: nothing.
 */
void BoardSaleGreeted(void) {
    Shop *shop;

    shop = SceneMemory();
    if (shop->talk == 0) {
        shop->state = SHOP_OPENING;
        TaskStart(BoardShopPriceStart, 1, 0, 0x5A);
        TaskStart(BoardShopStrengthsStart, 1, 0, 0x5A);
        TaskStart(BoardShopGreetingStart, 0, 0, 0x5A);
        if (shop->count >= 2) {
            TaskStart(BoardShopArrowsStart, 1, 0, 0x5A);
        }
        SceneSetStep(BoardSaleChoose);
    }
}

/*
 * @routine 8001C28C BoardSaleEmptyWait
 * WHAT IT DOES: Leaves the empty shop at the press of a button.
 * HOW: Waits until all is said, then says goodbye and fades out.
 * Entry: nothing. Exit: nothing.
 */
void BoardSaleEmptyWait(void) {
    Shop *shop;

    shop = SceneMemory();
    if (shop->talk == 0 && (pads_pressed[0] & (BUTTON_A | BUTTON_B | BUTTON_START))) {
        ChannelPlayFullLowEcho(0xED, 1);
        shop->talk = 2;
        ViewFade(NULL, 0xFF, 16);
        SceneSetStep(BoardSaleClose);
    }
}

/*
 * @routine 8001C2FC BoardSaleChoose
 * WHAT IT DOES: Runs the shop: choosing a board, asking, paying and leaving.
 * HOW: By state. The cursor goes round only when there are three boards or more. The board under it turns unless it is sold. A bought board goes into the save data as the level its colour gives, the special ones as their own number, and is marked sold.
 * Entry: nothing. Exit: nothing.
 */
void BoardSaleChoose(void) {
    Shop *shop;
    u8 leave;
    u8 old;
    u8 board; /* also how many boards slide */

    shop = SceneMemory();
    leave = 0;
    switch (shop->state) {
    case SHOP_CHOOSE:
        old = shop->cursor;
        if (pads_pressed[0] & PRESS_LEFT) {
            shop->cursor--;
            shop->scroll = 1;
            if (shop->cursor < 0) {
                if (shop->count >= SHOWN_AT_ONCE) {
                    shop->cursor = shop->count - 1;
                } else {
                    shop->cursor = old;
                    shop->scroll = 0;
                }
            }
        } else if (pads_pressed[0] & PRESS_RIGHT) {
            shop->cursor++;
            shop->scroll = 2;
            if (shop->cursor == shop->count) {
                if (shop->count >= SHOWN_AT_ONCE) {
                    shop->cursor = 0;
                } else {
                    shop->cursor = old;
                    shop->scroll = 0;
                }
            }
        }
        if (shop->cursor != old) {
            shop->state = SHOP_SLIDE;
            shop->arrived = 0;
            shop->turn = 0;
            ChannelPlayFullLowEcho(0x2B, 0);
        } else {
            board = shop->boards[shop->cursor];
            if (board < SOLD_OUT) {
                shop->turn += 0x10;
            } else {
                shop->turn = 0;
            }
            if (pads_pressed[0] & BUTTON_A) {
                if (board >= SOLD_OUT) {
                    shop->state = SHOP_IS_SOLD;
                    ChannelPlayFullLowEcho(0xEE, 1);
                    shop->talk = 3;
                } else if (session->money >= board_sale_costs[board]) {
                    shop->state = SHOP_PICKED;
                    shop->timer = 0;
                    shop->turn = 0;
                    ChannelPlayFullLowEcho(0x2C, 0);
                } else {
                    ChannelPlayFullLowEcho(0xEC, 1);
                    shop->talk = 3;
                    shop->state = SHOP_TOO_DEAR;
                }
            } else if (pads_pressed[0] & BUTTON_B) {
                leave = 1;
                shop->state = SHOP_LEAVE;
                shop->greeting = 0;
                TaskEndKind(1);
            }
        }
        shop->turn &= 0x1FFF;
        TurnY(&shop->turned, shop->turn);
        break;
    case SHOP_SLIDE:
        if (shop->count >= SHOWN_AT_ONCE) {
            board = SHOWN_AT_ONCE + 1;
        } else {
            board = shop->count;
        }
        if (shop->arrived == board) {
            shop->state = SHOP_CHOOSE;
        }
        break;
    case SHOP_PICKED:
        shop->timer++;
        if (shop->timer == 17) {
            shop->timer = 0;
            shop->state = SHOP_ASK;
            ChannelPlayFullLowEcho(0xEF, 1);
        }
        break;
    case SHOP_ASK:
        if (pads_pressed[0] & BUTTON_B) {
            ChannelPlayFullLowEcho(0x2E, 0);
            shop->state = SHOP_CHOOSE;
        } else if (pads_pressed[0] & BUTTON_A) {
            ChannelPlayFullLowEcho(0xEB, 1);
            shop->talk = 1;
            shop->state = SHOP_PAID;
        }
        break;
    case SHOP_PAID:
        shop->timer++;
        if (shop->timer == 17) {
            shop->timer = 0;
            shop->state = SHOP_HAND_OVER;
        }
        break;
    case SHOP_HAND_OVER:
        board = shop->boards[shop->cursor];
        shop->boards[shop->cursor] = board + SOLD_OUT;
        if (board < 9) {
            saved_game->boards[board] = board / 3 + 1;
        } else {
            saved_game->boards[board] = board + 7;
        }
        PlayerMoneyAdd(-board_sale_costs[shop->boards[shop->cursor] - SOLD_OUT]);
        shop->state = SHOP_CHOOSE;
        break;
    case SHOP_TOO_DEAR:
    case SHOP_IS_SOLD:
        shop->state = SHOP_CHOOSE;
        break;
    case SHOP_OPENING:
        shop->said++;
        if (shop->said == 3) {
            shop->state = SHOP_CHOOSE;
            TaskStart(BoardShopSoldStart, 0, 0, 0x5A);
        }
        break;
    }
    if (leave) {
        shop->talk = 2;
        ChannelPlayFullLowEcho(0xED, 1);
        shop->timer = 40;
        SceneSetStep(BoardSaleGoodbye);
    }
}

/*
 * @routine 8001C6E4 BoardSaleGoodbye
 * WHAT IT DOES: Lets the shopkeeper say goodbye before the shop fades out.
 * HOW: Counts the 40 frames down; the words are gone after one.
 * Entry: nothing. Exit: nothing.
 */
void BoardSaleGoodbye(void) {
    Shop *shop;

    shop = SceneMemory();
    shop->timer--;
    if (shop->timer == 0) {
        ViewFade(NULL, 0xFF, 16);
        SceneSetStep(BoardSaleClose);
    }
    if (shop->talk != 0) {
        shop->talk = 0;
    }
}

/*
 * @routine 8001C744 BoardSaleClose
 * WHAT IT DOES: Closes the shop once it is dark.
 * HOW: Ends its views, gives its files back and ends the scene.
 * Entry: nothing. Exit: nothing.
 */
void BoardSaleClose(void) {
    Shop *shop;

    shop = SceneMemory();
    if (ViewFadeLeft(NULL) == 0) {
        ViewRemove(&shop->views[0]);
        ViewRemove(&shop->views[1]);
        ViewRemove(&shop->views[2]);
        shop->files[0] = BlockFree(shop->files[0]);
        shop->files[1] = BlockFree(shop->files[1]);
        shop->files[2] = BlockFree(shop->files[2]);
        shop->files[3] = BlockFree(shop->files[3]);
        shop->files[4] = BlockFree(shop->files[4]);
        shop->files[5] = BlockFree(shop->files[5]);
        SceneEnd(BoardSaleReturn);
    }
}

/*
 * @routine 8001C7E8 BoardSaleReturn
 * WHAT IT DOES: Tells the scene that opened the shop that it is closed.
 * HOW: Its result is 1.
 * Entry: nothing. Exit: nothing.
 */
void BoardSaleReturn(void) {
    SceneSetResult(1);
}
