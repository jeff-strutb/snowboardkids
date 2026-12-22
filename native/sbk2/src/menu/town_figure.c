/* The figure that walks about the town: the first player's rider. */
#include "sbk2.h"
#include "town.h"

typedef struct TownFigure {
    /* 0x00 */ Actor *model;
    /* 0x04 */ u8 motion;
    /* 0x05 */ u8 look;
    u8 placed;              /* he has been shown where he comes in */
} TownFigure;
TASK_FITS(TownFigure);

/*
 * @routine 80018800 TownFigureStart
 * WHAT IT DOES: Makes the walker's figure.
 * HOW: Models 80 and on, one for each rider.
 * Entry: the task's work. Exit: nothing.
 */
void TownFigureStart(TownFigure *figure) {
    Town *town = SceneMemory();

    figure->model = ActorMakePlain(session->riders[0] + 80, &town->camera);
    TaskSetEnd(TownFigureEnd);
    TaskSetStep(TownFigureWait);
}

/*
 * @routine 80018858 TownFigureWait
 * WHAT IT DOES: Holds the figure until the town is there.
 * HOW: Waits for its count to run out.
 * Entry: the task's work. Exit: nothing.
 */
void TownFigureWait(TownFigure *figure) {
    Town *town = SceneMemory();

    if (town->wait == 0 && TickLast()) {
        figure->look = 0;
        figure->placed = 0;
        TaskSetStep(TownFigureReady);
    }
}

/*
 * @routine 80018898 TownFigureReady
 * WHAT IT DOES: Shows the figure for the first time.
 * HOW: Puts it where the walker is and starts his motion.
 * Entry: the task's work. Exit: nothing.
 */
void TownFigureReady(TownFigure *figure) {
    Town *town = SceneMemory();

    ActorSetPlace(figure->model, &town->figure);
    if (TickWhole()) {
        ActorClearLowFlag(figure->model);
        figure->motion = town->motion;
        ActorPlay(figure->model, town->motion);
    }
    ActorDraw(figure->model);
    if (TickLast()) {
        TaskSetStep(TownFigureUpdate);
    }
}

/*
 * @routine 80018904 TownFigureUpdate
 * WHAT IT DOES: Moves the figure with the walker.
 * HOW: Takes over his place and face in every tick and his motion in every step; walking and running go on from where the other was.
 *      Turning about is not broken off: when it ends, the walker's motion follows.
 * Entry: the task's work. Exit: nothing.
 */
void TownFigureUpdate(TownFigure *figure) {
    Town *town = SceneMemory();
    s32 done;

    ActorSetPlace(figure->model, &town->figure);
    if (!figure->placed) {
        ActorCut(figure->model);
        figure->placed = 1;
    }
    if (town->look != figure->look) {
        figure->look = town->look;
        ActorSetFace(figure->model, figure->look);
    }
    if (TickWhole() && town->motion != figure->motion && figure->motion != 1) {
        figure->motion = town->motion;
        if (town->motion == 1) {
            ActorCut(figure->model); /* the half turn is made at once: the motion hides it */
        }
        if (town->motion == 2 || town->motion == 4) {
            ActorStartMotion(figure->model, town->motion, -1, -1, -1, 0);
        } else {
            ActorPlay(figure->model, town->motion);
        }
    }
    done = ActorStep(figure->model);
    ActorDraw(figure->model);
    if (done != 0) {
        town->motion_done = 1;
        if (figure->motion == 1) {
            town->turning = 0;
            figure->motion = town->motion;
            if (town->motion == 2 || town->motion == 4) {
                ActorStartMotion(figure->model, town->motion, -1, -1, -1, 0);
            } else {
                ActorPlay(figure->model, town->motion);
            }
        }
    }
}

/*
 * @routine 80018A5C TownFigureEnd
 * WHAT IT DOES: Gives the figure's model back.
 * HOW: Hides it and frees it when the task ends.
 * Entry: the task's work. Exit: nothing.
 */
void TownFigureEnd(TownFigure *figure) {
    ActorSetLowFlag(figure->model);
    figure->model = ActorFree(figure->model);
}
