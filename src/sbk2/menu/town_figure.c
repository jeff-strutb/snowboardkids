/* The figure that walks about the town: the first player's rider. */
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
typedef struct Camera {
    /* 0x00 */ s32 pad00;
    /* 0x04 */ u8 pad04[0xD6];
    /* 0xDA */ u16 id;
    /* 0xDC */ u8 padDC[0xFC];
} Camera; /* 0x1D8 */
/* the town's own memory */
typedef struct Town {
    /* 0x000 */ Camera camera;
    /* 0x1D8 */ Camera front;     /* for what is drawn over it */
    /* 0x3B0 */ Xform figure;     /* where the walker stands and how he is turned */
    /* 0x3D0 */ Vec3i figure_at;
    /* 0x3DC */ void *letters;
    /* 0x3E0 */ void *window;
    /* 0x3E4 */ void *pad3E4;
    /* 0x3E8 */ s16 pad3E8;
    /* 0x3EC */ s32 x;
    /* 0x3F0 */ s32 z;
    /* 0x3F4 */ s16 turn;         /* the way round the town, seen from its middle */
    /* 0x3F8 */ s32 radius;       /* and how far from it */
    /* 0x3FC */ u16 face;
    /* 0x3FE */ s16 body_radius;
    /* 0x400 */ u8 motion;
    /* 0x401 */ u8 motion_done;
    /* 0x402 */ u8 pad402;
    /* 0x403 */ u8 look;
    /* 0x404 */ u8 turning;       /* he turns about on the spot */
    /* 0x405 */ u8 pad405[3];
    /* 0x408 */ s32 person_x[2];  /* the people who stand in the way */
    /* 0x410 */ s32 person_z[2];
    /* 0x418 */ s16 person_radius[2];
    /* 0x41C */ s32 person_count;
    /* 0x420 */ u8 pad420[4];
    /* 0x424 */ u8 at_door;
    /* 0x425 */ u8 door;
    /* 0x426 */ u8 speed;
    /* 0x427 */ u8 leaving;       /* the door and 1, 0xFF for out at one of the two ends */
    /* 0x428 */ u8 pad428;
    /* 0x429 */ u8 wait;
    /* 0x42A */ u8 pad42A;
    /* 0x42B */ u8 talks_to;
    /* 0x42C */ u8 pad42C[2];
    /* 0x42E */ u8 pad42E;
} Town; /* 0x430 */

typedef struct TownFigure {
    /* 0x00 */ void *model;
    /* 0x04 */ u8 motion;
    /* 0x05 */ u8 look;
} TownFigure;

void TownFigureWait(TownFigure *figure);
void TownFigureReady(TownFigure *figure);
void TownFigureUpdate(TownFigure *figure);
void TownFigureEnd(TownFigure *figure);

void ActorSetPlace();
void ActorSetLowFlag();
void ActorClearLowFlag();
void ActorSetFace(void *model, s8 look);
void *ActorMakePlain();
void *ActorFree(void *model);
void ActorPlay(void *model, s16 motion);
void ActorStartMotion(void *model, s16 motion, s16 next, s8 times, s16 way, s8 forced);
s32 ActorStep();
void ActorDraw();
void TaskSetStep();
void TaskSetEnd();

/*
 * @routine 80018800 TownFigureStart
 * WHAT IT DOES: Makes the walker's figure.
 * HOW: Models 80 and on, one for each rider.
 * Entry: the task's work. Exit: nothing.
 */
void TownFigureStart(TownFigure *figure) {
    Town *town = SceneMemory();

    figure->model = ActorMakePlain(session->rider[0] + 80, town);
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

    if (town->wait == 0) {
        figure->look = 0;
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

    ActorClearLowFlag(figure->model);
    ActorSetPlace(figure->model, &town->figure);
    figure->motion = town->motion;
    ActorPlay(figure->model, town->motion);
    ActorDraw(figure->model);
    TaskSetStep(TownFigureUpdate);
}

/*
 * @routine 80018904 TownFigureUpdate
 * WHAT IT DOES: Moves the figure with the walker.
 * HOW: Takes over his place, face and motion each frame; walking and running go on from the frame the other was at.
 *      Turning about is not broken off: when it ends, the walker's motion follows.
 * Entry: the task's work. Exit: nothing.
 */
void TownFigureUpdate(TownFigure *figure) {
    Town *town = SceneMemory();
    s32 done;

    ActorSetPlace(figure->model, &town->figure);
    if (town->look != figure->look) {
        figure->look = town->look;
        ActorSetFace(figure->model, figure->look);
    }
    if (town->motion != figure->motion && figure->motion != 1) {
        figure->motion = town->motion;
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
