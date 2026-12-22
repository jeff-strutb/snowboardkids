/* The models on the screen where riders and boards are chosen: each player's
 * board, which turns in its window and slides out for the next one, and each
 * player's rider, who comes in when the board is taken.
 *
 * They turn and slide in every tick. What follows from a change of the player's
 * state is done in the last tick of a step, so that each routine begins with a
 * whole step. */
#include "sbk2.h"
#include "menu.h"

#define SLIDE_STEP 0x100000 /* how far a model slides in a step, at 4 by 3 */
#define SCREEN_WIDTH 320
#define CIRCLE 0x2000       /* a full turn, and one in a sine */
#define TURN_MOST 0x200     /* what turns farther than this at once has jumped */
#define RIDER_SEVENTH 7     /* the rider whose model stands elsewhere in the list */
#define MODEL_SEVENTH 0x39
#define MOTION_STAND 0x90
#define MOTION_STAND_SEVENTH 4
#define LIT 0xFF
#define SHADED 0x80

/* What a player is doing (RiderSelect.state). */
enum {
    CHOOSE_GO = 0,
    CHOOSE_SURE = 1,
    CHOOSE_KIND_MOVED = 4,
    CHOOSE_BOARD_MOVED = 9,
    CHOOSE_NEW_COLOR = 16,
    CHOOSE_BACK_TO_BOARD = 17
};

TASK_FITS(ShownRider);
TASK_FITS(ShownBoard);

extern s32 choice_slide_ends[];  /* where a model waits beside the window: by players, by side */

/*
 * WHAT IT DOES: Tells how far a model slides in a step.
 * HOW: As much farther as the window is wider than 4 by 3, so that a slide takes the same time and
 *   begins and ends out of sight.
 * Entry: nothing. Exit: the way, an even number.
 */
static s32 SlideStep(void) {
    s32 width;

    width = ScreenRight() - ScreenLeft();
    if (width < SCREEN_WIDTH) {
        width = SCREEN_WIDTH;
    }
    return (s32)((s64)SLIDE_STEP * width / SCREEN_WIDTH) & ~1;
}

/*
 * WHAT IT DOES: Finds the place beside a player's window where a slide begins or ends.
 * HOW: The table's last row, four players', lies on the cartridge where the next table begins by its name. It is the
 *   same as three players', which is read for it.
 * Entry: the side, 0 the right and 1 the left, how far the model slides in a step. Exit: its x.
 */
static s32 SlideEnd(s32 side, s32 step) {
    s32 players;

    players = session->players < 4 ? session->players : 3;
    return choice_slide_ends[players * 2 + side] / SLIDE_STEP * step;
}

/*
 * WHAT IT DOES: Tells whether something turned farther than it ever does in a step.
 * Entry: the two angles. Exit: 1 or 0.
 */
static s32 TurnJumped(u16 from, u16 to) {
    s32 way;

    way = (to - from) & (CIRCLE - 1);
    return way > TURN_MOST && way < CIRCLE - TURN_MOST;
}

/*
 * WHAT IT DOES: Tells which board a player's window is to show.
 * Entry: the scene's memory, the player. Exit: the board.
 */
static u8 BoardWanted(const RiderSelect *scene, s32 player) {
    return scene->board[player] + scene->rider[player] * 3;
}

/*
 * WHAT IT DOES: Gives a board on show the files of a board.
 * HOW: Loads its shapes and pictures by its number and the paint of the design it is owned in.
 * Entry: the task, the board. Exit: nothing.
 */
static void BoardFilesTake(ShownBoard *w, u8 board) {
    u8 paint;

    paint = saved_game->boards[board] - 1;
    w->part.lists = BoardListsFind(board);
    w->part.shapes = BoardModelLoad(board);
    w->part.pictures = BoardPicturesLoad(board);
    w->part.paint = BoardPaintLoad(paint);
}

/*
 * WHAT IT DOES: Gives the files of a board on show back.
 * Entry: the task. Exit: nothing.
 */
static void BoardFilesGive(ShownBoard *w) {
    w->part.shapes = BlockFree(w->part.shapes);
    w->part.pictures = BlockFree(w->part.pictures);
    w->part.paint = BlockFree(w->part.paint);
}

/*
 * WHAT IT DOES: Turns a board on show about its middle and puts it on a stage.
 * Entry: the task, the angle, the stage. Exit: the model's place.
 */
static void BoardPlace(ShownBoard *w, u16 angle, const Xform *stage) {
    Xform at;

    at = identity_matrix;
    at.t = w->place.t;
    TurnY(&w->place, angle);
    XformJoin(&w->tilt, &w->place, &at);
    XformJoin(&at, stage, &w->part.at);
}

/*
 * @routine 80023E30 ChoiceBoardInit
 * WHAT IT DOES: Puts a player's board on show: the task's first run.
 * HOW: Tilts it, sets it a little back from the middle, loads its shapes, pictures and colors and takes over the light of the player's window. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the task, with its player. Exit: nothing.
 */
void ChoiceBoardInit(ShownBoard *w) {
    Xform turned;
    Xform leaned;
    RiderSelect *scene;

    if (!TickLast()) {
        return;
    }
    scene = SceneMemory();
    w->place = identity_matrix;
    w->tilt = w->place;
    leaned = w->tilt;
    turned = leaned;
    TurnYX(&turned, 0x1000, 0x800);
    TurnZ(&leaned, 0x1F00);
    XformJoin(&turned, &leaned, &w->tilt);
    w->place.t.x = (Sine(0x1800) * -0x1600 / CIRCLE) * 0x100;
    w->place.t.z = (Cosine(0x1800) * -0x1600 / CIRCLE) * 0x100;
    turned.t = w->place.t;
    XformJoin(&w->tilt, &w->place, &turned);
    XformJoin(&turned, &scene->turned[w->player], &w->part.at);
    w->board = session->boards[w->player];
    BoardFilesTake(w, w->board);
    w->part.light[0] = LIT;
    w->part.light[1] = LIT;
    w->part.light[2] = LIT;
    w->part.shade[0] = SHADED;
    w->part.shade[1] = SHADED;
    w->part.shade[2] = SHADED;
    w->shade = scene->flash[w->player];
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
    RiderSelect *scene;
    u16 angle;
    u8 board;

    scene = SceneMemory();
    if (w->shade != scene->flash[w->player]) {
        w->shade = scene->flash[w->player];
        ChoiceBoardSetLight(w, w->player);
    }
    board = BoardWanted(scene, w->player);
    if (scene->menu[w->player] == scene->entries - 1 && scene->state[w->player] != CHOOSE_SURE) {
        angle = scene->spin[w->player];
    } else {
        angle = CIRCLE - scene->turn[w->player];
    }
    if (TurnJumped(w->angle, angle) || TurnJumped(w->turn, scene->turn[w->player])) {
        DrawCut(&w->part);
    }
    w->angle = angle;
    w->turn = scene->turn[w->player];
    BoardPlace(w, angle, &scene->turned[w->player]);
    if (scene->state[w->player] == CHOOSE_KIND_MOVED || scene->state[w->player] == CHOOSE_BOARD_MOVED) {
        if (TickLast()) {
            BoardFilesGive(w);
            TaskSetStep(ChoiceBoardReplace);
        }
    } else if (board != w->board) {
        if (TickLast()) {
            w->board = board;
            BoardFilesGive(w);
            TaskSetStep(ChoiceBoardReload);
        }
    } else {
        LitSingleShow(w->player, &w->part);
    }
}

/*
 * @routine 80024220 ChoiceBoardReload
 * WHAT IT DOES: Gets the files of another board that stands in the same place.
 * HOW: Loads them by the board's number and by the color it is owned in. Nothing is seen of it yet, so it only
 *   runs in the last tick of a step.
 * Entry: the task. Exit: nothing.
 */
void ChoiceBoardReload(ShownBoard *w) {
    if (!TickLast()) {
        return;
    }
    BoardFilesTake(w, w->board);
    TaskSetStep(ChoiceBoardShow);
}

/*
 * @routine 80024298 ChoiceBoardReplace
 * WHAT IT DOES: Gets the board that has been moved to and sets it beside the window, ready to slide in.
 * HOW: Takes the player's stage, but its x from the table, on the side the move came from. Nothing is seen of it
 *   yet, so it only runs in the last tick of a step.
 * Entry: the task. Exit: nothing.
 */
void ChoiceBoardReplace(ShownBoard *w) {
    RiderSelect *scene;

    if (!TickLast()) {
        return;
    }
    scene = SceneMemory();
    w->stage = scene->turned[w->player];
    w->step = SlideStep();
    w->start_x = w->stage.t.x = SlideEnd(scene->direction[w->player], w->step);
    if (w->start_x > 0) {
        w->step = -w->step;
    }
    w->board = BoardWanted(scene, w->player);
    BoardFilesTake(w, w->board);
    BoardPlace(w, scene->spin[w->player], &w->stage);
    TaskSetStep(ChoiceBoardSlideIn);
}

/*
 * @routine 80024414 ChoiceBoardSlideIn
 * WHAT IT DOES: Slides a player's new board in.
 * HOW: A step's way in each step from the side it started on until it is in the middle, then counts it as arrived.
 * Entry: the task. Exit: nothing.
 */
void ChoiceBoardSlideIn(ShownBoard *w) {
    RiderSelect *scene;

    scene = SceneMemory();
    if (w->stage.t.x == w->start_x) {
        DrawCut(&w->part);      /* it was last drawn as the board before */
    }
    w->stage.t.x += TickPart(w->step);
    BoardPlace(w, scene->spin[w->player], &w->stage);
    LitSingleShow(w->player, &w->part);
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
    RiderSelect *scene;

    scene = SceneMemory();
    BoardPlace(w, scene->spin[w->player], &w->stage);
    w->angle = scene->spin[w->player];
    w->turn = scene->turn[w->player];
    LitSingleShow(w->player, &w->part);
    if (TickLast() && scene->state[w->player] != CHOOSE_KIND_MOVED && scene->state[w->player] != CHOOSE_BOARD_MOVED) {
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
    BoardFilesGive(w);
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
    RiderSelect *scene;

    scene = SceneMemory();
    w->place = identity_matrix;
    w->tilt = w->place;
    leaned = w->tilt;
    turned = leaned;
    w->stage = scene->turned[w->player];
    TurnYX(&turned, 0x1000, 0x800);
    TurnZ(&leaned, 0x1F00);
    XformJoin(&turned, &leaned, &w->tilt);
    BoardPlace(w, scene->spin[w->player], &w->stage);
    BoardFilesTake(w, scene->old_board[w->player] + scene->old_rider[w->player] * 3);
    w->step = SlideStep();
    w->start_x = SlideEnd((scene->direction[w->player] + 1) & 1, w->step);
    if (w->start_x < 0) {
        w->step = -w->step;
    }
    TaskSetEnd(ChoiceOldBoardEnd);
    TaskRunStep(ChoiceOldBoardSlideOut);
}

/*
 * @routine 80024810 ChoiceOldBoardSlideOut
 * WHAT IT DOES: Slides the old board out.
 * HOW: A step's way in each step to the side away from the new one. When it is there it counts as arrived and the task ends.
 * Entry: the task. Exit: nothing.
 */
void ChoiceOldBoardSlideOut(ShownBoard *w) {
    RiderSelect *scene;

    scene = SceneMemory();
    w->stage.t.x += TickPart(w->step);
    BoardPlace(w, scene->spin[w->player], &w->stage);
    if (w->stage.t.x == w->start_x) {
        scene->arrived[w->player]++;
        TaskEnd();
    } else {
        ModelShow(w->player, &w->part);
    }
}

/*
 * @routine 8002494C ChoiceOldBoardEnd
 * WHAT IT DOES: Gives back the files of the old board when its task ends.
 * HOW: Frees the three of them.
 * Entry: the task. Exit: nothing.
 */
void ChoiceOldBoardEnd(ShownBoard *w) {
    BoardFilesGive(w);
}

/*
 * WHAT IT DOES: Makes the model of a player's rider in the player's view.
 * HOW: The seventh rider's stands elsewhere in the list.
 * Entry: the task, the color. Exit: the model.
 */
static void RiderMake(ShownRider *w, s8 color) {
    RiderSelect *scene;
    s32 rider;

    scene = SceneMemory();
    rider = session->riders[w->player];
    if (rider == RIDER_SEVENTH) {
        rider = MODEL_SEVENTH;
    }
    w->model = ActorMake(rider, &scene->riders[w->player], color, -1, -1, -1);
}

/*
 * WHAT IT DOES: Starts the standing movement of a player's rider, which has another number for the seventh.
 * HOW: Only in the first tick of a step: the routines that call it run for one step.
 * Entry: the task. Exit: nothing.
 */
static void RiderStand(ShownRider *w) {
    if (TickWhole()) {
        ActorPlay(w->model, session->riders[w->player] == RIDER_SEVENTH ? MOTION_STAND_SEVENTH : MOTION_STAND);
    }
}

/*
 * WHAT IT DOES: Tells the display that a rider stands elsewhere at once.
 * Entry: the model. Exit: nothing.
 */
static void RiderCut(Actor *model) {
    DrawCutRange(model->parts, PART_MAX * sizeof(Model));
    DrawCutRange(model, sizeof(Actor));
    if (model->face_part != NULL) {
        DrawCut(model->face_part);
    }
}

/*
 * WHAT IT DOES: Puts a player's rider on the player's stage, turned by the rider's angle.
 * Entry: the task. Exit: the model's place.
 */
static void RiderPlace(ShownRider *w) {
    Xform at;
    RiderSelect *scene;

    scene = SceneMemory();
    if (w->jumps || TurnJumped(w->turn, scene->turn[w->player])) {
        RiderCut(w->model);
        w->jumps = 0;
    }
    w->turn = scene->turn[w->player];
    at = identity_matrix;
    TurnY(&w->place, CIRCLE - scene->turn[w->player]);
    XformJoin(&w->place, &scene->turned[w->player], &at);
    ActorSetPlace(w->model, &at);
}

/*
 * @routine 80024990 ChoiceRiderInit
 * WHAT IT DOES: Puts a player's rider on show: the task's first run.
 * HOW: Makes the rider's model in the player's view, in the color chosen, and sets it a little to one side, back and down. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the task, with its player. Exit: nothing.
 */
void ChoiceRiderInit(ShownRider *w) {
    RiderSelect *scene;

    if (!TickLast()) {
        return;
    }
    scene = SceneMemory();
    RiderMake(w, scene->color[w->player]);
    w->place = identity_matrix;
    w->place.t.x = (Sine(0x800) * -0x1600 / CIRCLE) * 0x100;
    w->place.t.z = (Cosine(0x800) * -0x1600 / CIRCLE) * 0x100;
    w->place.t.y = -0x100000;
    TaskSetEnd(ChoiceRiderEnd);
    TaskSetStep(ChoiceRiderFirstFrame);
}

/*
 * @routine 80024AAC ChoiceRiderFirstFrame
 * WHAT IT DOES: Shows a player's rider for the first step.
 * HOW: Turns it by the rider's angle, puts it on the player's stage and starts its standing movement, which has another number for the seventh rider.
 * Entry: the task. Exit: nothing.
 */
void ChoiceRiderFirstFrame(ShownRider *w) {
    RiderPlace(w);
    RiderStand(w);
    ActorDraw(w->model);
    if (TickLast()) {
        TaskSetStep(ChoiceRiderTurn);
    }
}

/*
 * @routine 80024BA0 ChoiceRiderTurn
 * WHAT IT DOES: Shows a player's rider, turning.
 * HOW: Turns, places, moves and draws the model. When a new color is chosen the model is given back, to be made again.
 * Entry: the task. Exit: nothing.
 */
void ChoiceRiderTurn(ShownRider *w) {
    RiderSelect *scene;

    scene = SceneMemory();
    RiderPlace(w);
    ActorStep(w->model);
    ActorDraw(w->model);
    if (TickLast() && scene->state[w->player] == CHOOSE_NEW_COLOR) {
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
    RiderSelect *scene;

    scene = SceneMemory();
    ActorStep(w->model);
    ActorDraw(w->model);
    if (!TickLast()) {
        return;
    }
    if (scene->state[w->player] == CHOOSE_NEW_COLOR) {
        ActorFree(w->model);
        TaskSetStep(ChoiceRiderRecolor);
    } else if (scene->state[w->player] == CHOOSE_GO) {
        w->place.t.x = -0x160000;
        ActorFree(w->model);
        TaskSetStep(ChoiceRiderRemake);
    } else if (scene->state[w->player] == CHOOSE_BACK_TO_BOARD) {
        w->place.t.x = -0x160000;
        w->jumps = 1;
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
    RiderSelect *scene;

    if (!TickLast()) {
        return;
    }
    scene = SceneMemory();
    RiderMake(w, scene->color[w->player]);
    TaskSetStep(ChoiceRiderFirstFrame);
}

/*
 * @routine 80024DCC ChoiceRiderRecolor
 * WHAT IT DOES: Makes a player's rider again in the new color, to slide in.
 * HOW: As ChoiceRiderInit makes the model.
 * Entry: the task. Exit: nothing.
 */
void ChoiceRiderRecolor(ShownRider *w) {
    RiderSelect *scene;

    if (!TickLast()) {
        return;
    }
    scene = SceneMemory();
    RiderMake(w, scene->color[w->player]);
    TaskSetStep(ChoiceRiderSetAside);
}

/*
 * @routine 80024E58 ChoiceRiderSetAside
 * WHAT IT DOES: Sets the rider in its new color beside the window.
 * HOW: Its x from the table, on the side the new color comes from; then its standing movement is started.
 * Entry: the task. Exit: nothing.
 */
void ChoiceRiderSetAside(ShownRider *w) {
    RiderSelect *scene;

    scene = SceneMemory();
    if (TickWhole()) {
        w->place = identity_matrix;
        w->step = SlideStep();
        w->place.t.x = SlideEnd(scene->direction[w->player], w->step);
        w->place.t.z = 0;
        w->place.t.y = -0x100000;
        w->start_x = w->place.t.x;
        if (w->start_x > 0) {
            w->step = -w->step;
        }
    }
    ActorSetPlace(w->model, &w->place);
    RiderStand(w);
    ActorDraw(w->model);
    if (TickLast()) {
        TaskSetStep(ChoiceRiderSlideIn);
    }
}

/*
 * @routine 80024F48 ChoiceRiderSlideIn
 * WHAT IT DOES: Slides the rider in its new color in.
 * HOW: A step's way in each step from the side it started on until it is in the middle, then counts it as arrived. At
 *   the console's rate the next routine runs at once and takes the movement on a second time.
 * Entry: the task. Exit: nothing.
 */
void ChoiceRiderSlideIn(ShownRider *w) {
    RiderSelect *scene;

    scene = SceneMemory();
    w->place.t.x += TickPart(w->step);
    ActorSetPlace(w->model, &w->place);
    ActorStep(w->model);
    ActorDraw(w->model);
    if (w->place.t.x == 0) {
        scene->arrived[w->player]++;
        if (tick_rate == 1) {
            TaskRunStep(ChoiceRiderWaitMoveOver);
        } else {
            TaskSetStep(ChoiceRiderWaitMoveOver);
        }
    }
}

/*
 * @routine 80024FEC ChoiceRiderWaitMoveOver
 * WHAT IT DOES: Shows the rider that has slid in until the change of color is over.
 * HOW: Moves and draws it while the player's state is still that of the change.
 * Entry: the task. Exit: nothing.
 */
void ChoiceRiderWaitMoveOver(ShownRider *w) {
    RiderSelect *scene;

    scene = SceneMemory();
    ActorStep(w->model);
    ActorDraw(w->model);
    if (TickLast() && scene->state[w->player] != CHOOSE_NEW_COLOR) {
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
 * HOW: Makes the model in the old color and sets it in the middle. It is seen from the next step on, so this is done in the last tick of one.
 * Entry: the task, with its player. Exit: nothing.
 */
void ChoiceOldRiderInit(ShownRider *w) {
    RiderSelect *scene;

    if (!TickLast()) {
        return;
    }
    scene = SceneMemory();
    RiderMake(w, scene->old_color[w->player]);
    w->place = identity_matrix;
    w->place.t.x = 0;
    w->place.t.z = 0;
    w->place.t.y = -0x100000;
    w->step = SlideStep();
    w->start_x = SlideEnd((scene->direction[w->player] + 1) & 1, w->step);
    if (w->start_x < 0) {
        w->step = -w->step;
    }
    TaskSetEnd(ChoiceOldRiderEnd);
    TaskSetStep(ChoiceOldRiderFirstFrame);
}

/*
 * @routine 80025130 ChoiceOldRiderFirstFrame
 * WHAT IT DOES: Shows the rider in the old color for the first step.
 * HOW: Places the model and starts its standing movement.
 * Entry: the task. Exit: nothing.
 */
void ChoiceOldRiderFirstFrame(ShownRider *w) {
    ActorSetPlace(w->model, &w->place);
    RiderStand(w);
    ActorDraw(w->model);
    if (TickLast()) {
        TaskSetStep(ChoiceOldRiderSlideOut);
    }
}

/*
 * @routine 800251AC ChoiceOldRiderSlideOut
 * WHAT IT DOES: Slides the rider in the old color out.
 * HOW: A step's way in each step to the side away from the new one. When it is there it counts as arrived and the task ends.
 * Entry: the task. Exit: nothing.
 */
void ChoiceOldRiderSlideOut(ShownRider *w) {
    RiderSelect *scene;

    scene = SceneMemory();
    w->place.t.x += TickPart(w->step);
    ActorSetPlace(w->model, &w->place);
    ActorStep(w->model);
    ActorDraw(w->model);
    if (w->place.t.x == w->start_x) {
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
