/* The riders who stand and move on the title screen, and what two of them do
 * when a button code is right. */
#include "sbk2.h"
#include "menu.h"

TASK_FITS(TitleRider);

#define ROW_END 0xFFFF
#define CODE_DONE 0xF0      /* what a code that is right leaves in the menu */
#define FLIGHT_END 0x580000 /* so high he is above the console's screen */

extern const u16 *title_rider_motions[2]; /* the two rows of motions, each closed by ROW_END */
extern Xform title_rider_places[7];       /* where each rider stands */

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
 * HOW: Takes the place from a table and starts the first motion, on a whole step, so that all of them move together.
 * Entry: the task's work. Exit: nothing.
 */
void TitleRiderReady(TitleRider *rider) {
    if (!TickWhole()) {
        return;
    }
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
    if (!TickLast()) {
        return;     /* the motion's end is told in the step's last tick, so what follows waits for it */
    }
    if (rider->who == 6 && menu->code_b == CODE_DONE) {
        TaskSetStep(TitleRiderBeforeFlight);
    } else if (rider->who == 5 && menu->code_a == CODE_DONE) {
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
 * HOW: Motion 9 after motion 8, then up, nine hundredths faster in each step, until he is far enough up: above a window that is
 *      higher than the console's screen too.
 * Entry: the task's work. Exit: nothing.
 */
void TitleRiderFlight(TitleRider *rider) {
    TitleMenu *menu = SceneMemory();
    s32 done;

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
        if (TickWhole()) {
            rider->rise = rider->rise + rider->rise / 100 * 9;
        }
        rider->place.t.y += TickPart(rider->rise);
        ActorSetPlace(rider->model, &rider->place);
        if (TickLast() && rider->place.t.y >= (s32)(FLIGHT_END * menu->front.tall)) {
            TaskEnd();
        }
        break;
    }
}

/*
 * @routine 80016D0C TitleRiderBeforeAnswer
 * WHAT IT DOES: Leads the sixth rider to his own motion after the shorter code.
 * HOW: As TitleRiderBeforeFlight, and has his face change 17 steps later.
 * Entry: the task's work. Exit: nothing.
 */
void TitleRiderBeforeAnswer(TitleRider *rider) {
    s32 done;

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
    if (rider->wait != 0 && TickWhole()) {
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
