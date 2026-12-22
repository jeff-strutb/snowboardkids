/* The riders who stand and move on the title screen, and what two of them do
 * when a button code is right. */
#include "sbk2.h"

typedef struct Camera {
    /* 0x00 */ s32 pad00;
    /* 0x04 */ u8 pad04[0xD6];
    /* 0xDA */ u16 id;
    /* 0xDC */ u8 padDC[0xFC];
} Camera; /* 0x1D8 */
/* the title menu's own memory */
typedef struct TitleMenu {
    /* 0x000 */ Camera camera;
    /* 0x1D8 */ Camera front;
    /* 0x3B0 */ void *backdrop;
    /* 0x3B4 */ void *letters;
    /* 0x3B8 */ u16 timer;
    /* 0x3BA */ u8 pad3BA;
    /* 0x3BB */ u8 cursor;
    /* 0x3BC */ u8 line_count;
    /* 0x3BD */ u8 page;          /* 0 the modes, 1 new game or saved game */
    /* 0x3BE */ u8 pad3BE;
    /* 0x3BF */ u8 code_a;        /* how far each of the two button codes has come */
    /* 0x3C0 */ u8 code_b;
    /* 0x3C1 */ u8 music_wait;
    /* 0x3C2 */ u8 pad3C2[6];
} TitleMenu; /* 0x3C8 */

typedef struct TitleRider {
    /* 0x00 */ void *model;
    /* 0x04 */ Xform place;
    /* 0x24 */ s32 rise;     /* how fast he leaves the screen */
    /* 0x28 */ u16 *step;    /* the next motion of the row he goes through */
    /* 0x2C */ u16 motion;
    /* 0x2E */ u8 row;
    /* 0x2F */ u8 who;
    /* 0x30 */ u8 pad30;
    /* 0x31 */ u8 wait;
    /* 0x32 */ u8 phase;
} TitleRider;

#define ROW_END 0xFFFF

extern u16 *title_rider_motions[]; /* the two rows of motions, each closed by ROW_END */
extern Xform title_rider_places[]; /* where each rider stands */

void TitleRiderReady(TitleRider *rider);
void TitleRiderUpdate(TitleRider *rider);
void TitleRiderBeforeFlight(TitleRider *rider);
void TitleRiderFlight(TitleRider *rider);
void TitleRiderBeforeAnswer(TitleRider *rider);
void TitleRiderAnswer(TitleRider *rider);
void TitleRiderEnd(TitleRider *rider);

void ActorSetPlace();
void ActorSetFace(void *model, s8 look);
void *ActorMakePlain();
void *ActorFree(void *model);
void ActorPlay(void *model, s16 motion);
s32 ActorStep();
void ActorDraw();
void TaskSetStep();
void TaskSetEnd();
void TaskEnd(void);

/*
 * @routine 800168F4 TitleRiderStart
 * WHAT IT DOES: Makes a rider of the title.
 * HOW: Models 50 and on, one for each; begins with the first row of motions.
 * Entry: the task's work, with who it is. Exit: nothing.
 */
void TitleRiderStart(TitleRider *rider) {
    TitleMenu *menu = SceneMemory();

    rider->model = ActorMakePlain(rider->who + 50, &menu->front);
    TaskSetEnd(TitleRiderEnd);
    rider->phase = 0;
    rider->rise = 0x8000;
    rider->row = 0;
    rider->step = title_rider_motions[0];
    rider->wait = 0;
    TaskSetStep(TitleRiderReady);
}

/*
 * @routine 80016964 TitleRiderReady
 * WHAT IT DOES: Puts a rider in his place when his model is loaded.
 * HOW: Takes the place from a table and starts the first motion.
 * Entry: the task's work. Exit: nothing.
 */
void TitleRiderReady(TitleRider *rider) {
    SceneMemory();
    ActorSetPlace(rider->model, &title_rider_places[rider->who]);
    rider->place = title_rider_places[rider->who];
    rider->motion = *rider->step;
    rider->step++;
    ActorPlay(rider->model, rider->motion);
    ActorDraw(rider->model);
    TaskSetStep(TitleRiderUpdate);
}

/*
 * @routine 80016A00 TitleRiderUpdate
 * WHAT IT DOES: Moves a rider of the title.
 * HOW: Goes through his row of motions and then takes the other row, with another face. The second row starts the music that waits.
 *      Riders 6 and 5 do something of their own when the first or the second code is right.
 * Entry: the task's work. Exit: nothing.
 */
void TitleRiderUpdate(TitleRider *rider) {
    TitleMenu *menu = SceneMemory();
    s32 done;
    u16 next;

    done = ActorStep(rider->model);
    ActorDraw(rider->model);
    if (done != 0) {
        next = *rider->step;
        rider->step++;
        if (next == ROW_END) {
            rider->row = (rider->row + 1) & 1;
            rider->step = title_rider_motions[rider->row];
            next = *rider->step;
            rider->step++;
            if (rider->row == 1) {
                if (menu->music_wait != 0) {
                    menu->music_wait = 1;
                }
                if (rider->who != 5) {
                    if (rider->who != 4) {
                        ActorSetFace(rider->model, 0);
                    } else {
                        ActorSetFace(rider->model, 4);
                    }
                }
            } else {
                ActorSetFace(rider->model, -1);
            }
        }
        rider->motion = next;
        ActorPlay(rider->model, next);
    }
    if (rider->who == 6 && menu->code_b == 0xF0) {
        TaskSetStep(TitleRiderBeforeFlight);
    } else if (rider->who == 5 && menu->code_a == 0xF0) {
        TaskSetStep(TitleRiderBeforeAnswer);
    }
}

/*
 * @routine 80016B68 TitleRiderBeforeFlight
 * WHAT IT DOES: Leads the seventh rider to his leaving after the longer code.
 * HOW: Lets the row of motions end, or stops it after motion 4, and starts motion 8.
 * Entry: the task's work. Exit: nothing.
 */
void TitleRiderBeforeFlight(TitleRider *rider) {
    s32 done;

    SceneMemory();
    done = ActorStep(rider->model);
    ActorDraw(rider->model);
    if (done != 0) {
        if (rider->motion == 4) {
            ActorPlay(rider->model, 8);
            TaskSetStep(TitleRiderFlight);
        } else {
            if (*rider->step != ROW_END) {
                rider->motion = *rider->step;
                rider->step++;
            } else {
                rider->motion = 8;
                TaskSetStep(TitleRiderFlight);
            }
            ActorPlay(rider->model, rider->motion);
        }
    }
}

/*
 * @routine 80016C28 TitleRiderFlight
 * WHAT IT DOES: Lets the seventh rider fly off the top of the title.
 * HOW: Motion 9 after motion 8, then up, nine hundredths faster each frame, until he is far enough up.
 * Entry: the task's work. Exit: nothing.
 */
void TitleRiderFlight(TitleRider *rider) {
    s32 done;

    SceneMemory();
    done = ActorStep(rider->model);
    ActorDraw(rider->model);
    switch (rider->phase) {
    case 0:
        if (done != 0) {
            ActorPlay(rider->model, 9);
            rider->phase = 1;
        }
        break;
    case 1:
        rider->rise = rider->rise + rider->rise / 100 * 9;
        rider->place.t.y += rider->rise;
        ActorSetPlace(rider->model, &rider->place);
        if (rider->place.t.y >= 0x580000) {
            TaskEnd();
        }
        break;
    }
}

/*
 * @routine 80016D0C TitleRiderBeforeAnswer
 * WHAT IT DOES: Leads the sixth rider to his own motion after the shorter code.
 * HOW: As TitleRiderBeforeFlight, and has his face change 17 frames later.
 * Entry: the task's work. Exit: nothing.
 */
void TitleRiderBeforeAnswer(TitleRider *rider) {
    s32 done;

    SceneMemory();
    done = ActorStep(rider->model);
    ActorDraw(rider->model);
    if (done != 0) {
        if (rider->motion == 4) {
            rider->motion = 8;
            rider->wait = 17;
            ActorPlay(rider->model, 8);
            TaskSetStep(TitleRiderAnswer);
        } else {
            if (*rider->step != ROW_END) {
                rider->motion = *rider->step;
                rider->step++;
            } else {
                rider->motion = 8;
                rider->wait = 17;
                TaskSetStep(TitleRiderAnswer);
            }
            ActorPlay(rider->model, rider->motion);
        }
    }
}

/*
 * @routine 80016DE0 TitleRiderAnswer
 * WHAT IT DOES: Shows the sixth rider's own motion.
 * HOW: Motion 9 follows motion 8; the face changes when the wait is over.
 * Entry: the task's work. Exit: nothing.
 */
void TitleRiderAnswer(TitleRider *rider) {
    s32 done;

    done = ActorStep(rider->model);
    ActorDraw(rider->model);
    if (done != 0 && rider->motion == 8) {
        rider->motion++;
        ActorPlay(rider->model, rider->motion);
    }
    if (rider->wait != 0) {
        rider->wait--;
        if (rider->wait == 0) {
            ActorSetFace(rider->model, 2);
        }
    }
}

/*
 * @routine 80016E70 TitleRiderEnd
 * WHAT IT DOES: Gives a rider's model back.
 * HOW: Frees it when the task ends.
 * Entry: the task's work. Exit: nothing.
 */
void TitleRiderEnd(TitleRider *rider) {
    rider->model = ActorFree(rider->model);
}
