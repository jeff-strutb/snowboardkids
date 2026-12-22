/* The models on the screen where riders and boards are chosen: each player's
 * board, which turns in its window and slides out for the next one, and each
 * player's rider, who comes in when the board is taken. */
#include "sbk2.h"

#define PLAYERS 4
#define VIEWS 13
#define SLIDE_STEP 0x100000 /* how far a model slides in a frame */
#define CIRCLE 0x2000       /* a full turn, and one in a sine */
#define RIDER_SEVENTH 7     /* the rider whose model stands elsewhere in the list */
#define MODEL_SEVENTH 0x39
#define LIT 0xFF
#define SHADED 0x80

/* What a player is doing (ChoiceScene.state). */
enum {
    CHOOSE_GO = 0,
    CHOOSE_SURE = 1,
    CHOOSE_KIND_MOVED = 4,
    CHOOSE_BOARD_MOVED = 9,
    CHOOSE_NEW_COLOR = 16,
    CHOOSE_BACK_TO_BOARD = 17
};

typedef struct View {
    /* 0x000 */ u8 pad000[0xDA];
    /* 0x0DA */ u16 id;
    /* 0x0DC */ u8 pad0DC[0xFC];
} View; /* 0x1D8 */

typedef struct ChoiceScene {
    /* 0x0000 */ View views[VIEWS];
    /* 0x17F8 */ Xform stage[PLAYERS]; /* where a player's models stand */
    /* 0x1878 */ u8 pad1878[8];
    /* 0x1880 */ u16 angle[PLAYERS];   /* a rider's */
    /* 0x1888 */ u16 turn[PLAYERS];    /* a board's */
    /* 0x1890 */ u8 pad1890[8];
    /* 0x1898 */ u16 state[PLAYERS];
    /* 0x18A0 */ u16 timer[PLAYERS];
    /* 0x18A8 */ u8 kind[PLAYERS];     /* the boards go in kinds of three */
    /* 0x18AC */ u8 old_kind[PLAYERS];
    /* 0x18B0 */ u8 item[PLAYERS];     /* which of its kind */
    /* 0x18B4 */ u8 old_item[PLAYERS];
    /* 0x18B8 */ s8 color[PLAYERS];
    /* 0x18BC */ s8 old_color[PLAYERS];
    /* 0x18C0 */ u8 side[PLAYERS];     /* the one the new model comes in from */
    /* 0x18C4 */ u8 arrived[PLAYERS];  /* how many models have ended their slide */
    /* 0x18C8 */ u8 shade[PLAYERS];
    /* 0x18CC */ u8 choices;
    /* 0x18CD */ u8 pad18CD[5];
    /* 0x18D2 */ u8 choice[PLAYERS];
    /* 0x18D6 */ u8 pad18D6[0xA];
} ChoiceScene; /* 0x18E0 */

/* A model of one part, as the drawing routines take it. */
typedef struct ModelPart {
    /* 0x00 */ Xform at;
    /* 0x20 */ void *lists;
    /* 0x24 */ void *shapes; /* the three that are loaded */
    /* 0x28 */ void *pictures;
    /* 0x2C */ void *colors;
    /* 0x30 */ s32 pad30;
    /* 0x34 */ u8 light[3];
    /* 0x37 */ u8 pad37;
    /* 0x38 */ u8 dark[3];
    /* 0x3B */ u8 alpha;
} ModelPart; /* 0x3C */

/* A board on show. */
typedef struct ShownBoard {
    /* 0x00 */ ModelPart part;
    /* 0x3C */ Xform tilt;
    /* 0x5C */ Xform place;
    /* 0x7C */ Xform stage;
    /* 0x9C */ s32 start_x;
    /* 0xA0 */ u8 shade;
    /* 0xA1 */ u8 player;
    /* 0xA2 */ u8 board;
} ShownBoard;

/* A rider on show. */
typedef struct ShownRider {
    /* 0x00 */ void *model;
    /* 0x04 */ Xform place;
    /* 0x24 */ s32 start_x;
    /* 0x28 */ u8 player;
} ShownRider;

typedef struct GameChoice {
    /* 0x00 */ u8 pad00[4];
    /* 0x04 */ u8 mode;
    /* 0x05 */ u8 pad05[3];
    /* 0x08 */ u8 players;
    /* 0x09 */ u8 riders[PLAYERS];
    /* 0x0D */ u8 boards[PLAYERS];
} GameChoice;

typedef struct Belongings {
    /* 0x00 */ u8 pad00[0x30];
    /* 0x30 */ u8 boards[0x12]; /* 0 when it is not owned, else its color and 1 */
} Belongings;

extern GameChoice *session;
extern Belongings *saved_game;
extern Xform identity_matrix;  /* no turn, no move */
extern s32 choice_slide_ends[];  /* where a model waits beside the window: by players, by side */

void TaskSetStep();
void TaskRunStep();
void TaskSetEnd();
void TaskEnd(void);
void TurnY(void *to, u16 angle);
void TurnZ(void *to, s32 angle);
void TurnYX(void *to, s32 angle_x, s32 angle_y);
s32 Sine(s16 angle);
s32 Cosine(s16 angle);
void XformJoin();
void *BoardListsFind(s16 board);
void *BoardModelLoad(s16 board);
void *BoardPicturesLoad(s16 board);
void *BoardPaintLoad(s16 color);
void LitSingleShow();
void ModelShow();
void *ActorMake(s32 kind, View *view, s8 set, s8 board, s8 colors, s16 held);
void *ActorFree(void *model);
void ActorSetPlace();
void ActorPlay(void *model, s16 anim);
s32 ActorStep(void *model);
void ActorDraw(void *model);
void ChoiceBoardSetLight(ShownBoard *w, u8 player);
void ChoiceBoardShow(ShownBoard *w);
void ChoiceBoardReload(ShownBoard *w);
void ChoiceBoardReplace(ShownBoard *w);
void ChoiceBoardSlideIn(ShownBoard *w);
void ChoiceBoardWaitMoveOver(ShownBoard *w);
void ChoiceBoardEnd(ShownBoard *w);
void ChoiceOldBoardSlideOut(ShownBoard *w);
void ChoiceOldBoardEnd(ShownBoard *w);
void ChoiceRiderFirstFrame(ShownRider *w);
void ChoiceRiderTurn(ShownRider *w);
void ChoiceRiderPickColor(ShownRider *w);
void ChoiceRiderRemake(ShownRider *w);
void ChoiceRiderRecolor(ShownRider *w);
void ChoiceRiderSetAside(ShownRider *w);
void ChoiceRiderSlideIn(ShownRider *w);
void ChoiceRiderWaitMoveOver(ShownRider *w);
void ChoiceRiderEnd(ShownRider *w);
void ChoiceOldRiderFirstFrame(ShownRider *w);
void ChoiceOldRiderSlideOut(ShownRider *w);
void ChoiceOldRiderEnd(ShownRider *w);

/*
 * @routine 80023E30 ChoiceBoardInit
 * WHAT IT DOES: Puts a player's board on show: the task's first run.
 * HOW: Tilts it, sets it a little back from the middle, loads its shapes, pictures and colors and takes over the light of the player's window.
 * Entry: the task, with its player. Exit: nothing.
 */
void ChoiceBoardInit(ShownBoard *w) {
    Xform turned;
    Xform leaned;
    ChoiceScene *scene;
    u8 color;
    u8 board;

    scene = SceneMemory();
    w->place = identity_matrix;
    w->tilt = w->place;
    leaned = w->tilt;
    turned = leaned;
    TurnYX(&turned, 0x1000, 0x800);
    TurnZ(&leaned, 0x1F00);
    XformJoin(&turned, &leaned, &w->tilt);
    w->place.t.x = (Sine(0x1800) * -0x1600 / CIRCLE) << 8;
    w->place.t.z = (Cosine(0x1800) * -0x1600 / CIRCLE) << 8;
    turned.t = w->place.t;
    XformJoin(&w->tilt, &w->place, &turned);
    XformJoin(&turned, &scene->stage[w->player], w);
    board = session->boards[w->player];
    w->board = board;
    color = *(saved_game->boards + board) - 1;
    w->part.lists = BoardListsFind(board);
    w->part.shapes = BoardModelLoad(board);
    w->part.pictures = BoardPicturesLoad(board);
    w->part.colors = BoardPaintLoad(color);
    w->part.light[0] = LIT;
    w->part.light[1] = LIT;
    w->part.light[2] = LIT;
    w->part.dark[0] = SHADED;
    w->part.dark[1] = SHADED;
    w->part.dark[2] = SHADED;
    w->shade = scene->shade[w->player];
    TaskSetEnd(ChoiceBoardEnd);
    TaskSetStep(ChoiceBoardShow);
}

/*
 * @routine 80024048 ChoiceBoardShow
 * WHAT IT DOES: Shows a player's board while it is being chosen.
 * HOW: Follows the light of the window; it turns by the board's angle on the last entry and by the rider's elsewhere. When the kind or the board has moved on it gives its files back and gets the new board: slid in after a move, in place otherwise.
 * Entry: the task. Exit: nothing.
 */
void ChoiceBoardShow(ShownBoard *w) {
    Xform at;
    ChoiceScene *scene;
    u8 board;

    scene = SceneMemory();
    if (w->shade != scene->shade[w->player]) {
        w->shade = scene->shade[w->player];
        ChoiceBoardSetLight(w, w->player);
    }
    board = scene->item[w->player] + scene->kind[w->player] * 3;
    at = identity_matrix;
    at.t = w->place.t;
    if (scene->choice[w->player] == scene->choices - 1 && scene->state[w->player] != CHOOSE_SURE) {
        TurnY(&w->place, scene->turn[w->player]);
    } else {
        TurnY(&w->place, CIRCLE - scene->angle[w->player]);
    }
    XformJoin(&w->tilt, &w->place, &at);
    XformJoin(&at, &scene->stage[w->player], w);
    if (scene->state[w->player] == CHOOSE_KIND_MOVED || scene->state[w->player] == CHOOSE_BOARD_MOVED) {
        w->part.shapes = BlockFree(w->part.shapes);
        w->part.pictures = BlockFree(w->part.pictures);
        w->part.colors = BlockFree(w->part.colors);
        TaskSetStep(ChoiceBoardReplace);
    } else if (board != w->board) {
        w->board = board;
        w->part.shapes = BlockFree(w->part.shapes);
        w->part.pictures = BlockFree(w->part.pictures);
        w->part.colors = BlockFree(w->part.colors);
        TaskSetStep(ChoiceBoardReload);
    } else {
        LitSingleShow(w->player, w);
    }
}

/*
 * @routine 80024220 ChoiceBoardReload
 * WHAT IT DOES: Gets the files of another board that stands in the same place.
 * HOW: Loads them by the board's number and by the color it is owned in.
 * Entry: the task. Exit: nothing.
 */
void ChoiceBoardReload(ShownBoard *w) {
    u8 color = saved_game->boards[w->board] - 1;

    w->part.lists = BoardListsFind(w->board);
    w->part.shapes = BoardModelLoad(w->board);
    w->part.pictures = BoardPicturesLoad(w->board);
    w->part.colors = BoardPaintLoad(color);
    TaskSetStep(ChoiceBoardShow);
}

/*
 * @routine 80024298 ChoiceBoardReplace
 * WHAT IT DOES: Gets the board that has been moved to and sets it beside the window, ready to slide in.
 * HOW: Takes the player's stage, but its x from the table, on the side the move came from.
 * Entry: the task. Exit: nothing.
 */
void ChoiceBoardReplace(ShownBoard *w) {
    Xform at;
    ChoiceScene *scene;
    u8 color;
    u8 board;

    scene = SceneMemory();
    w->stage = scene->stage[w->player];
    w->start_x = w->stage.t.x = choice_slide_ends[session->players * 2 + scene->side[w->player]];
    board = scene->item[w->player] + scene->kind[w->player] * 3;
    w->board = board;
    color = saved_game->boards[board] - 1;
    w->part.lists = BoardListsFind(board);
    w->part.shapes = BoardModelLoad(board);
    w->part.pictures = BoardPicturesLoad(board);
    w->part.colors = BoardPaintLoad(color);
    at = identity_matrix;
    at.t = w->place.t;
    TurnY(&w->place, scene->turn[w->player]);
    XformJoin(&w->tilt, &w->place, &at);
    XformJoin(&at, &w->stage, w);
    TaskSetStep(ChoiceBoardSlideIn);
}

/*
 * @routine 80024414 ChoiceBoardSlideIn
 * WHAT IT DOES: Slides a player's new board in.
 * HOW: A step a frame from the side it started on until it is in the middle, then counts it as arrived.
 * Entry: the task. Exit: nothing.
 */
void ChoiceBoardSlideIn(ShownBoard *w) {
    Xform at;
    ChoiceScene *scene;
    s32 step;

    scene = SceneMemory();
    step = w->start_x > 0 ? -SLIDE_STEP : SLIDE_STEP;
    at = identity_matrix;
    at.t = w->place.t;
    w->stage.t.x += step;
    TurnY(&w->place, scene->turn[w->player]);
    XformJoin(&w->tilt, &w->place, &at);
    XformJoin(&at, &w->stage, w);
    LitSingleShow(w->player, w);
    if (w->stage.t.x == 0) {
        scene->arrived[w->player]++;
        TaskRunStep(ChoiceBoardWaitMoveOver);
    }
}

/*
 * @routine 80024518 ChoiceBoardWaitMoveOver
 * WHAT IT DOES: Shows the board that has slid in until the move is over.
 * HOW: Draws it turning on its stage while the player's state is still that of a move.
 * Entry: the task. Exit: nothing.
 */
void ChoiceBoardWaitMoveOver(ShownBoard *w) {
    Xform at;
    ChoiceScene *scene;

    scene = SceneMemory();
    at = identity_matrix;
    at.t = w->place.t;
    TurnY(&w->place, scene->turn[w->player]);
    XformJoin(&w->tilt, &w->place, &at);
    XformJoin(&at, &w->stage, w);
    LitSingleShow(w->player, w);
    if (scene->state[w->player] != CHOOSE_KIND_MOVED && scene->state[w->player] != CHOOSE_BOARD_MOVED) {
        TaskSetStep(ChoiceBoardShow);
    }
}

/*
 * @routine 80024600 ChoiceBoardEnd
 * WHAT IT DOES: Gives back the files of the board on show when its task ends.
 * HOW: Frees the three of them.
 * Entry: the task. Exit: nothing.
 */
void ChoiceBoardEnd(ShownBoard *w) {
    w->part.shapes = BlockFree(w->part.shapes);
    w->part.pictures = BlockFree(w->part.pictures);
    w->part.colors = BlockFree(w->part.colors);
}

/*
 * @routine 80024644 ChoiceOldBoardInit
 * WHAT IT DOES: Puts up the board a player has just left, to slide out while the new one comes in: the task's first run.
 * HOW: Sets it up as ChoiceBoardInit does, on a stage of its own, with the old kind and the old one of that kind.
 * Entry: the task, with its player. Exit: nothing.
 */
void ChoiceOldBoardInit(ShownBoard *w) {
    Xform turned;
    Xform leaned;
    Xform at;
    ChoiceScene *scene;
    u8 color;
    u8 board;

    scene = SceneMemory();
    at = identity_matrix;
    w->place = at;
    w->tilt = w->place;
    leaned = w->tilt;
    turned = leaned;
    w->stage = scene->stage[w->player];
    TurnYX(&turned, 0x1000, 0x800);
    TurnZ(&leaned, 0x1F00);
    XformJoin(&turned, &leaned, &w->tilt);
    TurnY(&w->place, scene->turn[w->player]);
    XformJoin(&w->tilt, &w->place, &at);
    XformJoin(&at, &w->stage, w);
    board = scene->old_item[w->player] + scene->old_kind[w->player] * 3;
    color = saved_game->boards[board] - 1;
    w->part.lists = BoardListsFind(board);
    w->part.shapes = BoardModelLoad(board);
    w->part.pictures = BoardPicturesLoad(board);
    w->part.colors = BoardPaintLoad(color);
    TaskSetEnd(ChoiceOldBoardEnd);
    TaskRunStep(ChoiceOldBoardSlideOut);
}

/*
 * @routine 80024810 ChoiceOldBoardSlideOut
 * WHAT IT DOES: Slides the old board out.
 * HOW: A step a frame to the side away from the new one. When it is there it counts as arrived and the task ends.
 * Entry: the task. Exit: nothing.
 */
void ChoiceOldBoardSlideOut(ShownBoard *w) {
    Xform at;
    ChoiceScene *scene;
    s32 end;
    s32 step;

    scene = SceneMemory();
    end = choice_slide_ends[session->players * 2 + ((scene->side[w->player] + 1) & 1)];
    step = end < 0 ? -SLIDE_STEP : SLIDE_STEP;
    at = identity_matrix;
    at.t = w->place.t;
    w->stage.t.x += step;
    TurnY(&w->place, scene->turn[w->player]);
    XformJoin(&w->tilt, &w->place, &at);
    XformJoin(&at, &w->stage, w);
    if (w->stage.t.x == end) {
        scene->arrived[w->player]++;
        TaskEnd();
    } else {
        ModelShow(w->player, w);
    }
}

/*
 * @routine 8002494C ChoiceOldBoardEnd
 * WHAT IT DOES: Gives back the files of the old board when its task ends.
 * HOW: Frees the three of them.
 * Entry: the task. Exit: nothing.
 */
void ChoiceOldBoardEnd(ShownBoard *w) {
    w->part.shapes = BlockFree(w->part.shapes);
    w->part.pictures = BlockFree(w->part.pictures);
    w->part.colors = BlockFree(w->part.colors);
}

/*
 * @routine 80024990 ChoiceRiderInit
 * WHAT IT DOES: Puts a player's rider on show: the task's first run.
 * HOW: Makes the rider's model in the player's view, in the color chosen, and sets it a little to one side, back and down.
 * Entry: the task, with its player. Exit: nothing.
 */
void ChoiceRiderInit(ShownRider *w) {
    ChoiceScene *scene;
    s32 rider;

    scene = SceneMemory();
    rider = session->riders[w->player];
    if (rider == RIDER_SEVENTH) {
        w->model = ActorMake(MODEL_SEVENTH, &scene->views[w->player], scene->color[w->player], -1, -1, -1);
    } else {
        w->model = ActorMake(rider, &scene->views[w->player], scene->color[w->player], -1, -1, -1);
    }
    w->place = identity_matrix;
    w->place.t.x = (Sine(0x800) * -0x1600 / CIRCLE) << 8;
    w->place.t.z = (Cosine(0x800) * -0x1600 / CIRCLE) << 8;
    w->place.t.y = -0x100000;
    TaskSetEnd(ChoiceRiderEnd);
    TaskSetStep(ChoiceRiderFirstFrame);
}

/*
 * @routine 80024AAC ChoiceRiderFirstFrame
 * WHAT IT DOES: Shows a player's rider for the first frame.
 * HOW: Turns it by the rider's angle, puts it on the player's stage and starts its standing movement, which has another number for the seventh rider.
 * Entry: the task. Exit: nothing.
 */
void ChoiceRiderFirstFrame(ShownRider *w) {
    Xform at;
    ChoiceScene *scene;

    scene = SceneMemory();
    at = identity_matrix;
    TurnY(&w->place, CIRCLE - scene->angle[w->player]);
    XformJoin(&w->place, &scene->stage[w->player], &at);
    ActorSetPlace(w->model, &at);
    if (session->riders[w->player] == RIDER_SEVENTH) {
        ActorPlay(w->model, 4);
    } else {
        ActorPlay(w->model, 0x90);
    }
    ActorDraw(w->model);
    TaskSetStep(ChoiceRiderTurn);
}

/*
 * @routine 80024BA0 ChoiceRiderTurn
 * WHAT IT DOES: Shows a player's rider, turning.
 * HOW: Turns, places, moves and draws the model. When a new color is chosen the model is given back, to be made again.
 * Entry: the task. Exit: nothing.
 */
void ChoiceRiderTurn(ShownRider *w) {
    Xform at;
    ChoiceScene *scene;

    scene = SceneMemory();
    at = identity_matrix;
    TurnY(&w->place, CIRCLE - scene->angle[w->player]);
    XformJoin(&w->place, &scene->stage[w->player], &at);
    ActorSetPlace(w->model, &at);
    ActorStep(w->model);
    ActorDraw(w->model);
    if (scene->state[w->player] == CHOOSE_NEW_COLOR) {
        ActorFree(w->model);
        TaskSetStep(ChoiceRiderRecolor);
    }
}

/*
 * @routine 80024C8C ChoiceRiderPickColor
 * WHAT IT DOES: Shows a player's rider in the middle of the window while colors are being chosen.
 * HOW: Moves and draws the model. For another color it is made again and slid in; when the player is through or goes back it is put to its old place.
 * Entry: the task. Exit: nothing.
 */
void ChoiceRiderPickColor(ShownRider *w) {
    ChoiceScene *scene;

    scene = SceneMemory();
    ActorStep(w->model);
    ActorDraw(w->model);
    if (scene->state[w->player] == CHOOSE_NEW_COLOR) {
        ActorFree(w->model);
        TaskSetStep(ChoiceRiderRecolor);
    } else if (scene->state[w->player] == CHOOSE_GO) {
        w->place.t.x = -0x160000;
        ActorFree(w->model);
        TaskSetStep(ChoiceRiderRemake);
    } else if (scene->state[w->player] == CHOOSE_BACK_TO_BOARD) {
        w->place.t.x = -0x160000;
        TaskSetStep(ChoiceRiderTurn);
    }
}

/*
 * @routine 80024D40 ChoiceRiderRemake
 * WHAT IT DOES: Makes a player's rider again, to stand in its old place.
 * HOW: As ChoiceRiderInit makes the model.
 * Entry: the task. Exit: nothing.
 */
void ChoiceRiderRemake(ShownRider *w) {
    ChoiceScene *scene;
    s32 rider;

    scene = SceneMemory();
    rider = session->riders[w->player];
    if (rider == RIDER_SEVENTH) {
        w->model = ActorMake(MODEL_SEVENTH, &scene->views[w->player], scene->color[w->player], -1, -1, -1);
    } else {
        w->model = ActorMake(rider, &scene->views[w->player], scene->color[w->player], -1, -1, -1);
    }
    TaskSetStep(ChoiceRiderFirstFrame);
}

/*
 * @routine 80024DCC ChoiceRiderRecolor
 * WHAT IT DOES: Makes a player's rider again in the new color, to slide in.
 * HOW: As ChoiceRiderInit makes the model.
 * Entry: the task. Exit: nothing.
 */
void ChoiceRiderRecolor(ShownRider *w) {
    ChoiceScene *scene;
    s32 rider;

    scene = SceneMemory();
    rider = session->riders[w->player];
    if (rider == RIDER_SEVENTH) {
        w->model = ActorMake(MODEL_SEVENTH, &scene->views[w->player], scene->color[w->player], -1, -1, -1);
    } else {
        w->model = ActorMake(rider, &scene->views[w->player], scene->color[w->player], -1, -1, -1);
    }
    TaskSetStep(ChoiceRiderSetAside);
}

/*
 * @routine 80024E58 ChoiceRiderSetAside
 * WHAT IT DOES: Sets the rider in its new color beside the window.
 * HOW: Its x from the table, on the side the new color comes from; then its standing movement is started.
 * Entry: the task. Exit: nothing.
 */
void ChoiceRiderSetAside(ShownRider *w) {
    ChoiceScene *scene;

    scene = SceneMemory();
    w->place = identity_matrix;
    w->place.t.x = choice_slide_ends[session->players * 2 + scene->side[w->player]];
    w->place.t.z = 0;
    w->place.t.y = -0x100000;
    w->start_x = w->place.t.x;
    ActorSetPlace(w->model, &w->place);
    if (session->riders[w->player] == RIDER_SEVENTH) {
        ActorPlay(w->model, 4);
    } else {
        ActorPlay(w->model, 0x90);
    }
    ActorDraw(w->model);
    TaskSetStep(ChoiceRiderSlideIn);
}

/*
 * @routine 80024F48 ChoiceRiderSlideIn
 * WHAT IT DOES: Slides the rider in its new color in.
 * HOW: A step a frame from the side it started on until it is in the middle, then counts it as arrived.
 * Entry: the task. Exit: nothing.
 */
void ChoiceRiderSlideIn(ShownRider *w) {
    ChoiceScene *scene;
    s32 step;

    scene = SceneMemory();
    step = w->start_x > 0 ? -SLIDE_STEP : SLIDE_STEP;
    w->place.t.x += step;
    ActorSetPlace(w->model, &w->place);
    ActorStep(w->model);
    ActorDraw(w->model);
    if (w->place.t.x == 0) {
        scene->arrived[w->player]++;
        TaskRunStep(ChoiceRiderWaitMoveOver);
    }
}

/*
 * @routine 80024FEC ChoiceRiderWaitMoveOver
 * WHAT IT DOES: Shows the rider that has slid in until the change of color is over.
 * HOW: Moves and draws it while the player's state is still that of the change.
 * Entry: the task. Exit: nothing.
 */
void ChoiceRiderWaitMoveOver(ShownRider *w) {
    ChoiceScene *scene;

    scene = SceneMemory();
    ActorStep(w->model);
    ActorDraw(w->model);
    if (scene->state[w->player] != CHOOSE_NEW_COLOR) {
        TaskSetStep(ChoiceRiderPickColor);
    }
}

/*
 * @routine 80025058 ChoiceRiderEnd
 * WHAT IT DOES: Gives the rider's model back when its task ends.
 * HOW: Hands it on.
 * Entry: the task. Exit: nothing.
 */
void ChoiceRiderEnd(ShownRider *w) {
    ActorFree(w->model);
}

/*
 * @routine 80025074 ChoiceOldRiderInit
 * WHAT IT DOES: Puts up the rider in the color just left, to slide out while the new one comes in: the task's first run.
 * HOW: Makes the model in the old color and sets it in the middle.
 * Entry: the task, with its player. Exit: nothing.
 */
void ChoiceOldRiderInit(ShownRider *w) {
    ChoiceScene *scene;
    s32 rider;

    scene = SceneMemory();
    rider = session->riders[w->player];
    if (rider == RIDER_SEVENTH) {
        w->model = ActorMake(MODEL_SEVENTH, &scene->views[w->player], scene->old_color[w->player], -1, -1, -1);
    } else {
        w->model = ActorMake(rider, &scene->views[w->player], scene->old_color[w->player], -1, -1, -1);
    }
    w->place = identity_matrix;
    w->place.t.x = 0;
    w->place.t.z = 0;
    w->place.t.y = -0x100000;
    TaskSetEnd(ChoiceOldRiderEnd);
    TaskSetStep(ChoiceOldRiderFirstFrame);
}

/*
 * @routine 80025130 ChoiceOldRiderFirstFrame
 * WHAT IT DOES: Shows the rider in the old color for the first frame.
 * HOW: Places the model and starts its standing movement.
 * Entry: the task. Exit: nothing.
 */
void ChoiceOldRiderFirstFrame(ShownRider *w) {
    SceneMemory();
    ActorSetPlace(w->model, &w->place);
    if (session->riders[w->player] == RIDER_SEVENTH) {
        ActorPlay(w->model, 4);
    } else {
        ActorPlay(w->model, 0x90);
    }
    ActorDraw(w->model);
    TaskSetStep(ChoiceOldRiderSlideOut);
}

/*
 * @routine 800251AC ChoiceOldRiderSlideOut
 * WHAT IT DOES: Slides the rider in the old color out.
 * HOW: A step a frame to the side away from the new one. When it is there it counts as arrived and the task ends.
 * Entry: the task. Exit: nothing.
 */
void ChoiceOldRiderSlideOut(ShownRider *w) {
    ChoiceScene *scene;
    s32 end;
    s32 step;

    scene = SceneMemory();
    end = choice_slide_ends[session->players * 2 + ((scene->side[w->player] + 1) & 1)];
    step = end < 0 ? -SLIDE_STEP : SLIDE_STEP;
    w->place.t.x += step;
    ActorSetPlace(w->model, &w->place);
    ActorStep(w->model);
    ActorDraw(w->model);
    if (w->place.t.x == end) {
        scene->arrived[w->player]++;
        TaskEnd();
    }
}

/*
 * @routine 80025280 ChoiceOldRiderEnd
 * WHAT IT DOES: Gives back the model of the rider in the old color when its task ends.
 * HOW: Hands it on.
 * Entry: the task. Exit: nothing.
 */
void ChoiceOldRiderEnd(ShownRider *w) {
    ActorFree(w->model);
}
