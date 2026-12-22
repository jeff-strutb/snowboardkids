/* Who is about in the town when it is entered: a person who walks a path, two
 * riders together, or nobody. */
#include "sbk2.h"

#define PRIORITY 0x5B
#define RIDER_CHANCES 8
#define DUO_CHANCES 10

typedef struct Townsperson {
    /* 0x00 */ u8 pad00[0x5C];
    /* 0x5C */ u8 who;
} Townsperson;

typedef struct Duo {
    /* 0x00 */ u8 pad00[0xD4];
    /* 0xD4 */ u8 scene;
} Duo;

typedef struct TownScene {
    /* 0x000 */ u8 pad000[0x41C];
    /* 0x41C */ s32 person_here;
    /* 0x420 */ u8 person;
    /* 0x421 */ u8 pad421[0xB];
    /* 0x42C */ u8 duo;
} TownScene;

typedef struct GameChoice {
    /* 0x00 */ u8 pad00[9];
    /* 0x09 */ u8 riders[4];
} GameChoice;

/* This task's own. */
typedef struct TownPeople {
    /* 0x00 */ u8 duo;
} TownPeople;

extern GameChoice *session;
extern u16 frame_counter;                 /* a number that keeps changing */
extern u8 town_duo_chances[][DUO_CHANCES];   /* the scenes for two, 1 and up, by the player's rider */
extern u8 town_person_chances[][RIDER_CHANCES]; /* the persons, 1 and up, 0 for nobody, by the player's rider */

u8 RandomNext(void);
u8 RandomNextSecond(void);
void *TaskStart();
void TaskSetStep();
void TaskEnd(void);
void TownPersonInit();
void DuoCreate();
void TownPeopleWait(void);

/*
 * @routine 80028480 TownPeopleInit
 * WHAT IT DOES: Chooses who is about in the town: the task's first run.
 * HOW: One time in eight it is two riders together, else a person from a table for the player's rider, or nobody. After the two riders it looks at the person's number as well, which has not been set then: a bug of the original.
 * Entry: the task. Exit: nothing.
 */
void TownPeopleInit(TownPeople *w) {
    TownScene *scene;
    Duo *duo;
    Townsperson *person;
    u8 who;

    scene = SceneMemory();
    scene->person_here = 0;
    scene->person = 0xFF;
    if ((RandomNext() & 7) == 7) {
        w->duo = town_duo_chances[session->riders[0]][RandomNextSecond() % DUO_CHANCES] - 1;
        duo = TaskStart(DuoCreate, 0, 0, PRIORITY);
        duo->scene = w->duo;
        scene->duo = w->duo;
    } else {
        who = town_person_chances[session->riders[0]][frame_counter & (RIDER_CHANCES - 1)];
        if (who != 0) {
            person = TaskStart(TownPersonInit, 0, 0, PRIORITY);
            person->who = who - 1;
            scene->person = who - 1;
        }
    }
    if (who != 0) {
        scene->person_here = 1;
        TaskSetStep(TownPeopleWait);
    } else {
        TaskEnd();
    }
}

/*
 * @routine 800285EC TownPeopleWait
 * WHAT IT DOES: Keeps the task alive while somebody is about.
 * HOW: Does nothing.
 * Entry: nothing. Exit: nothing.
 */
void TownPeopleWait(void) {
}
