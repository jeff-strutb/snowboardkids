/* The board shop's keeper. */
#include "sbk2.h"

#define FIX(n) ((n) * 0x10000)
#define KEEPER 0x3A
#define ACT_STAND 4

typedef struct {
    /* 0x000 */ u8 pad000[0xDA];
    /* 0x0DA */ u16 id;
    /* 0x0DC */ u8 pad0DC[0xFC];
} View; /* 0x1D8 */

/* the scene's memory, in board_shop_scene.c */
typedef struct {
    /* 0x000 */ View views[3];
    /* 0x588 */ void *files[6];
    /* 0x5A0 */ Xform turned;
    /* 0x5C0 */ u16 timer;
    /* 0x5C2 */ u16 turn;
    /* 0x5C4 */ u8 pad5C4;
    /* 0x5C5 */ u8 state;
    /* 0x5C6 */ u8 scroll;    /* 1 to the left, 2 to the right */
    /* 0x5C7 */ u8 arrived;   /* how many boards have finished sliding */
    /* 0x5C8 */ s8 cursor;
    /* 0x5C9 */ u8 count;
    /* 0x5CA */ u8 boards[12]; /* the ones for sale, 0x80 added once sold */
    /* 0x5D6 */ u8 talk;      /* what the shopkeeper has to say, 0 once said */
    /* 0x5D7 */ u8 rows_open; /* how far the window of the board's strengths is open */
    /* 0x5D8 */ u8 greeting;  /* the shopkeeper's words are shown */
} Shop; /* 0x5E0 */

typedef struct {
    /* 0x00 */ void *model;
    /* 0x04 */ Xform place;
    /* 0x24 */ u16 act;
    /* 0x26 */ u8 talk;  /* what he is saying, 0 for nothing */
} Keeper;

extern u16 board_shop_speeches[]; /* for each thing he says the first movement and how many */
extern Xform identity_matrix;  /* no turn, no place */

void ActorSetPlace(void *model, Xform *place);
void *ActorMakePlain(s32 what, void *view);
void *ActorFree(void *model);
void ActorPlay(void *model, s16 act);
s32 ActorStep(void *model);
void ActorDraw(void *model);
void TaskSetStep();
void TaskSetEnd();
void TurnY(Xform *to, u16 turn);

void BoardShopKeeperFirst();
void BoardShopKeeperUpdate();
void BoardShopKeeperEnd();

/*
 * @routine 8002EF3C BoardShopKeeperStart
 * WHAT IT DOES: Makes the shopkeeper.
 * HOW: Places him on the right, a little turned to the counter.
 * Entry: the task. Exit: nothing.
 */
void BoardShopKeeperStart(Keeper *k) {
    Shop *shop;

    shop = SceneMemory();
    k->model = ActorMakePlain(KEEPER, &shop->views[0]);
    k->place = identity_matrix;
    k->place.t.x = FIX(0x20);
    k->place.t.y = FIX(-0x20);
    k->place.t.z = FIX(8);
    k->act = ACT_STAND;
    k->talk = 0;
    TurnY(&k->place, 0x1E00);
    TaskSetEnd(BoardShopKeeperEnd);
    TaskSetStep(BoardShopKeeperFirst);
}

/*
 * @routine 8002EFD8 BoardShopKeeperFirst
 * WHAT IT DOES: Shows the shopkeeper for the first time.
 * HOW: Gives the model its place and movement.
 * Entry: the task. Exit: nothing.
 */
void BoardShopKeeperFirst(Keeper *k) {
    ActorSetPlace(k->model, &k->place);
    ActorPlay(k->model, k->act);
    ActorDraw(k->model);
    TaskSetStep(BoardShopKeeperUpdate);
}

/*
 * @routine 8002F024 BoardShopKeeperUpdate
 * WHAT IT DOES: Moves the shopkeeper, who talks when the scene wants him to.
 * HOW: A speech is a row of movements; after the last he stands again. What the scene asks for is taken and cleared.
 * Entry: the task. Exit: the shop's talk, 0.
 */
void BoardShopKeeperUpdate(Keeper *k) {
    Shop *shop;
    u16 first;
    u16 end;

    shop = SceneMemory();
    ActorSetPlace(k->model, &k->place);
    if (ActorStep(k->model) != 0) {
        if (k->talk != 0) {
            k->act++;
            first = board_shop_speeches[(k->talk - 1) * 2];
            end = first + board_shop_speeches[(k->talk - 1) * 2 + 1];
            if (k->act == end) {
                k->talk = 0;
                k->act = ACT_STAND;
            }
            ActorPlay(k->model, k->act);
        }
    }
    ActorDraw(k->model);
    if (shop->talk != 0) {
        k->talk = shop->talk;
        k->act = board_shop_speeches[(shop->talk - 1) * 2];
        ActorPlay(k->model, k->act);
        shop->talk = 0;
    }
}

/*
 * @routine 8002F110 BoardShopKeeperEnd
 * WHAT IT DOES: Gives the shopkeeper's model back.
 * HOW: Frees it.
 * Entry: the task. Exit: nothing.
 */
void BoardShopKeeperEnd(Keeper *k) {
    ActorFree(k->model);
}
