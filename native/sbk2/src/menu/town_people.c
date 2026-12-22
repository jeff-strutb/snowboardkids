/* The person who walks about in the town: chosen, set on a path, taken away at
 * its end and brought back with something else to do. */
#include "sbk2.h"
#include "town.h"

#define FIRST_PERSON 0x50 /* the townspeople in the list of models */
#define CHANCES 16
#define NO_PATH 4         /* the path number of the acts that are not for a second walk */

extern u8 town_act_chances[][CHANCES];   /* what a person may do */
extern s16 town_act_paths[];           /* the path of an act */
extern s32 town_act_speeds[];           /* the speed of an act */
extern s16 town_act_movements[];           /* its movement */
extern void (*town_act_starts[])(Townsperson *w); /* its routine */
extern s16 town_person_radii[];           /* how wide a person is */

/*
 * @routine 80028600 TownPersonInit
 * WHAT IT DOES: Makes a person of the town: the task's first run.
 * HOW: Draws something to do from the person's sixteen chances and makes the model for it. In some acts the person does not stop for the player.
 * Entry: the task, with who it is. Exit: nothing.
 */
void TownPersonInit(Townsperson *w) {
    Town *scene;

    scene = SceneMemory();
    if (TickWhole()) {
        scene->person_radius[0] = town_person_radii[w->who];
        w->act = town_act_chances[w->who][RandomNextSecond() & (CHANCES - 1)];
        scene->person_act = w->act;
        if (w->act == 5 || w->act == 11) {
            if (w->act == 5) {
                w->model = ActorMake(w->who + FIRST_PERSON, &scene->camera, 0, -1, 0, 5);
                scene->heedless = 0;
            } else {
                w->model = ActorMake(w->who + FIRST_PERSON, &scene->camera, 0, 0, 0, 5);
                scene->heedless = 1;
            }
        } else if (w->act < 11 || w->act == 16) {
            w->model = ActorMakePlain(w->who + FIRST_PERSON, &scene->camera);
            scene->heedless = 0;
        } else {
            w->model = ActorMake(w->who + FIRST_PERSON, &scene->camera, 0, 0, 0, -1);
            scene->heedless = 1;
        }
        TaskSetEnd(TownPersonEnd);
    }
    if (TickLast()) {
        TaskSetStep(TownPersonWaitTown);
    }
}

/*
 * @routine 80028744 TownPersonReturn
 * WHAT IT DOES: Brings the person back with something else to do.
 * HOW: Draws until the act is one with a path of the common kind, then makes the model as TownPersonInit does.
 * Entry: the task. Exit: nothing.
 */
void TownPersonReturn(Townsperson *w) {
    Town *scene;

    scene = SceneMemory();
    if (TickWhole()) {
        do {
            w->act = town_act_chances[w->who][RandomNextSecond() & (CHANCES - 1)];
        } while (town_act_paths[w->act] == NO_PATH);
        scene->person_act = w->act;
        if (w->act == 5 || w->act == 11) {
            if (w->act == 5) {
                w->model = ActorMake(w->who + FIRST_PERSON, &scene->camera, 0, -1, 0, 5);
                scene->heedless = 0;
            } else {
                w->model = ActorMake(w->who + FIRST_PERSON, &scene->camera, 0, 0, 0, 5);
                scene->heedless = 1;
            }
        } else if (w->act < 11 || w->act == 16) {
            w->model = ActorMakePlain(w->who + FIRST_PERSON, &scene->camera);
            scene->heedless = 0;
        } else {
            w->model = ActorMake(w->who + FIRST_PERSON, &scene->camera, 0, 0, 0, -1);
            scene->heedless = 1;
        }
    }
    if (TickLast()) {
        TaskSetStep(TownPersonWaitTown);
    }
}

/*
 * @routine 800288A0 TownPersonWaitTown
 * WHAT IT DOES: Waits until the town is ready for the person.
 * HOW: Watches the scene's flag.
 * Entry: nothing. Exit: nothing.
 */
void TownPersonWaitTown(void *task) {
    Town *scene;

    scene = SceneMemory();
    if (scene->wait == 0 && TickLast()) {
        TaskSetStep(TownPersonStart);
    }
}

/*
 * @routine 800288D4 TownPersonStart
 * WHAT IT DOES: Sets the person at one end of the act's path.
 * HOW: Takes the path from the file, draws the end it starts from, looks at the next point, and takes speed, movement and routine from the act's tables.
 * Entry: the task. Exit: nothing.
 */
void TownPersonStart(Townsperson *w) {
    Town *scene;
    s32 number;
    u8 second;

    scene = SceneMemory();
    if (TickWhole()) {
        w->walk.at = identity_matrix;
        scene->mark_ends = 0;
        if (w->act == 5 || w->act == 11) {
            ActorShowHeld(w->model, 1);
        } else {
            ActorShowHeld(w->model, 0);
        }
        if (w->act == 13) {
            GrowingMarkShowAs(w->model, 0x7FFF, 2, 0, 0x5A);
        }
        number = town_act_paths[w->act];
        w->walk.path = scene->paths->paths[number];
        w->walk.count = *w->walk.path;
        w->walk.forward = RandomNextSecond() & 1;
        if (w->walk.forward) {
            w->walk.next = 0;
            second = 1;
        } else {
            second = w->walk.count - 2;
            w->walk.next = w->walk.count - 1;
        }
        w->walk.at.t.x = w->walk.path[w->walk.next * 2 + 1] << 16;
        w->walk.at.t.z = w->walk.path[w->walk.next * 2 + 2] << 16;
        w->walk.heading = w->walk.angle = DirectionBetween(w->walk.path[second * 2 + 1] << 16,
            w->walk.path[second * 2 + 2] << 16, w->walk.at.t.x, w->walk.at.t.z);
        w->walk.start_angle = w->walk.angle;
        w->walk.speed = town_act_speeds[w->act];
        w->shown = w->movement = town_act_movements[w->act];
        w->usual = w->movement;
        w->timer = 0;
        w->rounds = 0;
        scene->person_x[0] = w->walk.at.t.x;
        scene->person_z[0] = w->walk.at.t.z;
        scene->person_gone = 0;
    }
    if (TickLast()) {
        TaskSetStep(town_act_starts[w->act]);
    }
}

/*
 * @routine 80028AEC TownPersonLeave
 * WHAT IT DOES: Takes the person away at the end of the path.
 * HOW: Gives the model back and draws a wait of 15 to 46 steps. The mark over the person is at the model until the
 *   town ends it at the start of the next step, so this is done in the last tick of one.
 * Entry: the task. Exit: nothing.
 */
void TownPersonLeave(Townsperson *w) {
    Town *scene;

    if (!TickLast()) {
        return;
    }
    scene = SceneMemory();
    scene->person_gone = 1;
    scene->mark_ends = 1;
    w->model = ActorFree(w->model);
    w->timer = (RandomNextSecond() & 0x1F) + 15;
    TaskSetStep(TownPersonPause);
}

/*
 * @routine 80028B44 TownPersonPause
 * WHAT IT DOES: Waits before the person comes back.
 * HOW: Counts down.
 * Entry: the task. Exit: nothing.
 */
void TownPersonPause(Townsperson *w) {
    if (TickWhole()) {
        w->timer--;
    }
    if (w->timer == 0 && TickLast()) {
        TaskSetStep(TownPersonReturn);
    }
}

/*
 * @routine 80028B80 TownPersonEnd
 * WHAT IT DOES: Gives the person's model back when the task ends.
 * HOW: Hands it on.
 * Entry: the task. Exit: nothing.
 */
void TownPersonEnd(Townsperson *w) {
    w->model = ActorFree(w->model);
}
