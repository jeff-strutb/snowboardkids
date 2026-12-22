/* The board shop's keeper. */
#include "sbk2.h"
#include "shop.h"

#define FIX(n) ((n) * 0x10000)
#define KEEPER 0x3A
#define ACT_STAND 4

typedef struct Keeper {
    /* 0x00 */ Actor *model;
    /* 0x04 */ Xform place;
    /* 0x24 */ u16 act;
    /* 0x26 */ u8 talk;  /* what he is saying, 0 for nothing */
} Keeper;
TASK_FITS(Keeper);

extern u16 board_shop_speeches[]; /* for each thing he says the first movement and how many */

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
    if (TickLast()) {
        TaskSetStep(BoardShopKeeperUpdate);
    }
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
    if (TickLast() && shop->talk != 0) {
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
