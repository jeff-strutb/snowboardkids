/* The person who walks about in the town: chosen, set on a path, taken away at
 * its end and brought back with something else to do. */
#include "sbk2.h"

#define FIRST_PERSON 0x50 /* the townspeople in the list of models */
#define CHANCES 16
#define NO_PATH 4         /* the path number of the acts that are not for a second walk */

/* Where a person walks and how: the part the walking works on by itself. */
typedef struct Walker {
    /* 0x00 */ Xform at;
    /* 0x20 */ s32 speed;
    /* 0x24 */ s16 *path;  /* how many points, then x and z of each, in whole units */
    /* 0x28 */ s16 angle;  /* the way the model looks */
    /* 0x2A */ s16 heading; /* the way it goes */
    /* 0x2C */ s16 talk_angle;
    /* 0x2E */ s16 talk_target; /* the way to the player; on turning back, the step of it */
    /* 0x30 */ s16 start_angle;
    /* 0x32 */ u8 turns_down; /* turning goes to the lower angles */
    /* 0x33 */ u8 moved_through; /* a movement has come to its end */
    /* 0x34 */ u8 forward;
    /* 0x35 */ u8 count;
    /* 0x36 */ u8 next;    /* the point it goes to */
    /* 0x37 */ u8 pad37;
} Walker; /* 0x38 */

/* A person of the town. */
typedef struct Townsperson {
    /* 0x00 */ void *model;
    /* 0x04 */ Walker walk;
    /* 0x3C */ void (*resume)(); /* what to go on with after a talk */
    /* 0x40 */ Vec3i mark_place;
    /* 0x4C */ u16 *movements;   /* those of what is being said, 0xFFFF at the end */
    /* 0x50 */ s16 movement;
    /* 0x52 */ s16 shown;        /* the movement the model has been given */
    /* 0x54 */ s16 before_stop;
    /* 0x56 */ s16 before_talk;
    /* 0x58 */ s16 usual;
    /* 0x5A */ s16 timer;
    /* 0x5C */ u8 who;
    /* 0x5D */ u8 act;
    /* 0x5E */ u8 state;
    /* 0x5F */ u8 state_before_talk;
    /* 0x60 */ u8 pad60;
    /* 0x61 */ u8 last_state;
    /* 0x62 */ s8 rounds;        /* how often the movement has come to its end */
} Townsperson;

typedef struct TownScene {
    /* 0x000 */ u8 views[2][0x1D8];
    /* 0x3B0 */ u8 pad3B0[0x34];
    /* 0x3E4 */ s16 *paths;
    /* 0x3E8 */ u8 pad3E8[4];
    /* 0x3EC */ s32 player_x;
    /* 0x3F0 */ s32 player_z;
    /* 0x3F4 */ u8 pad3F4[0x14];
    /* 0x408 */ Vec3i person_place;
    /* 0x414 */ u8 pad414[4];
    /* 0x418 */ s16 person_radius;
    /* 0x41A */ u8 pad41A[2];
    /* 0x41C */ s32 person_here;
    /* 0x420 */ u8 person;
    /* 0x421 */ u8 heedless;  /* the person does not stop for the player */
    /* 0x422 */ u8 person_gone;
    /* 0x423 */ u8 pad423[6];
    /* 0x429 */ u8 waiting;
    /* 0x42A */ u8 talk;      /* the step of a talk: the player's side high, the person's low */
    /* 0x42B */ u8 pad42B;
    /* 0x42C */ u8 duo;
    /* 0x42D */ u8 person_act;
    /* 0x42E */ u8 mark_ends;
    /* 0x42F */ u8 pad42F;
} TownScene; /* 0x430 */

extern Xform identity_matrix;           /* no turn, no move */
extern u8 town_act_chances[][CHANCES];   /* what a person may do */
extern s16 town_act_paths[];           /* the path of an act */
extern u16 town_path_lengths[];           /* how many points the paths have */
extern s32 town_act_speeds[];           /* the speed of an act */
extern s16 town_act_movements[];           /* its movement */
extern void (*town_act_starts[])();     /* its routine */
extern s16 town_person_radii[];           /* how wide a person is */

u8 RandomNextSecond(void);
void *ActorMake();
void *ActorMakePlain();
void *ActorFree(void *model);
void ActorShowHeld(void *model, s8 shown);
void GrowingMarkShowAs(void *model, s16 time, u8 kind, u8 id, u8 priority);
s16 DirectionBetween(s32 from_x, s32 from_z, s32 to_x, s32 to_z);
void TaskSetStep();
void TaskSetEnd();
void TownPersonReturn(Townsperson *w);
void TownPersonWaitTown(void);
void TownPersonStart(Townsperson *w);
void TownPersonPause(Townsperson *w);
void TownPersonEnd(Townsperson *w);

/*
 * @routine 80028600 TownPersonInit
 * WHAT IT DOES: Makes a person of the town: the task's first run.
 * HOW: Draws something to do from the person's sixteen chances and makes the model for it. In some acts the person does not stop for the player.
 * Entry: the task, with who it is. Exit: nothing.
 */
void TownPersonInit(Townsperson *w) {
    TownScene *scene;

    scene = SceneMemory();
    scene->person_radius = town_person_radii[w->who];
    w->act = town_act_chances[w->who][RandomNextSecond() & (CHANCES - 1)];
    scene->person_act = w->act;
    if (w->act == 5 || w->act == 11) {
        if (w->act == 5) {
            w->model = ActorMake(w->who + FIRST_PERSON, scene, 0, -1, 0, 5);
            scene->heedless = 0;
        } else {
            w->model = ActorMake(w->who + FIRST_PERSON, scene, 0, 0, 0, 5);
            scene->heedless = 1;
        }
    } else if (w->act < 11 || w->act == 16) {
        w->model = ActorMakePlain(w->who + FIRST_PERSON, scene);
        scene->heedless = 0;
    } else {
        w->model = ActorMake(w->who + FIRST_PERSON, scene, 0, 0, 0, -1);
        scene->heedless = 1;
    }
    TaskSetEnd(TownPersonEnd);
    TaskSetStep(TownPersonWaitTown);
}

/*
 * @routine 80028744 TownPersonReturn
 * WHAT IT DOES: Brings the person back with something else to do.
 * HOW: Draws until the act is one with a path of the common kind, then makes the model as TownPersonInit does.
 * Entry: the task. Exit: nothing.
 */
void TownPersonReturn(Townsperson *w) {
    TownScene *scene;

    scene = SceneMemory();
    do {
        w->act = town_act_chances[w->who][RandomNextSecond() & (CHANCES - 1)];
    } while (town_act_paths[w->act] == NO_PATH);
    scene->person_act = w->act;
    if (w->act == 5 || w->act == 11) {
        if (w->act == 5) {
            w->model = ActorMake(w->who + FIRST_PERSON, scene, 0, -1, 0, 5);
            scene->heedless = 0;
        } else {
            w->model = ActorMake(w->who + FIRST_PERSON, scene, 0, 0, 0, 5);
            scene->heedless = 1;
        }
    } else if (w->act < 11 || w->act == 16) {
        w->model = ActorMakePlain(w->who + FIRST_PERSON, scene);
        scene->heedless = 0;
    } else {
        w->model = ActorMake(w->who + FIRST_PERSON, scene, 0, 0, 0, -1);
        scene->heedless = 1;
    }
    TaskSetStep(TownPersonWaitTown);
}

/*
 * @routine 800288A0 TownPersonWaitTown
 * WHAT IT DOES: Waits until the town is ready for the person.
 * HOW: Watches the scene's flag.
 * Entry: nothing. Exit: nothing.
 */
void TownPersonWaitTown(void) {
    TownScene *scene;

    scene = SceneMemory();
    if (scene->waiting == 0) {
        TaskSetStep(TownPersonStart);
    }
}

/*
 * @routine 800288D4 TownPersonStart
 * WHAT IT DOES: Sets the person at one end of the act's path.
 * HOW: Finds the path by going over the ones before it, draws the end it starts from, looks at the next point, and takes speed, movement and routine from the act's tables.
 * Entry: the task. Exit: nothing.
 */
void TownPersonStart(Townsperson *w) {
    TownScene *scene;
    s32 number;
    s32 i;
    u8 second;

    scene = SceneMemory();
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
    w->walk.path = scene->paths;
    for (i = 0; i < number; i++) {
        w->walk.path += town_path_lengths[i] * 2 + 1;
    }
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
    scene->person_place.x = w->walk.at.t.x;
    scene->person_place.z = w->walk.at.t.z;
    scene->person_gone = 0;
    TaskSetStep(town_act_starts[w->act]);
}

/*
 * @routine 80028AEC TownPersonLeave
 * WHAT IT DOES: Takes the person away at the end of the path.
 * HOW: Gives the model back and draws a wait of 15 to 46 frames.
 * Entry: the task. Exit: nothing.
 */
void TownPersonLeave(Townsperson *w) {
    TownScene *scene;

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
    if (--w->timer == 0) {
        w->timer = 0;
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
