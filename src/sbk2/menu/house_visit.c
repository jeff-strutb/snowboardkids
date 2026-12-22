/* A visit to one of the town's houses: the scene between the town and the
 * house's own. */
#include "sbk2.h"

typedef struct HouseVisit {
    /* 0x00 */ s16 cleared_half;
    /* 0x02 */ u8 cleared_byte;
} HouseVisit; /* 0x04 */

extern u8 town_house;               /* the house, from 1 on */
extern void (*house_scenes[])(void);  /* the houses' scenes, from 1 on */
extern s16 house_result;              /* what the house told */

void HouseVisitWait(void);
void HouseVisitTell(void);
void SongPlay();
void SongFadeOut();
void SceneStartChild();
void SceneEnd();
void SceneSetResult();
void SceneSetStep();

/*
 * @routine 80018DC0 HouseVisitStart
 * WHAT IT DOES: Goes into a house.
 * HOW: Starts the houses' music, but not for house 4, which has its own, and makes the house's scene from a table.
 * Entry: nothing. Exit: nothing.
 */
void HouseVisitStart(void) {
    HouseVisit *visit = SceneGetMemory(sizeof(HouseVisit));

    visit->cleared_byte = 0;
    visit->cleared_half = 0;
    if (town_house != 4) {
        SongPlay(2);
    }
    SceneStartChild(house_scenes[town_house], 0x5A);
    SceneSetStep(HouseVisitWait);
}

/*
 * @routine 80018E2C HouseVisitWait
 * WHAT IT DOES: Ends the visit when the house's scene is over.
 * HOW: Waits for the child's result, keeps it and lets the music fade.
 * Entry: nothing. Exit: nothing.
 */
void HouseVisitWait(void) {
    s16 told;

    SceneMemory();
    told = SceneTakeResult();
    if (told != 0) {
        SongFadeOut(10);
        house_result = told;
        SceneEnd(HouseVisitTell);
    }
}

/*
 * @routine 80018E80 HouseVisitTell
 * WHAT IT DOES: Tells the parent scene what the house told.
 * HOW: Passes it on.
 * Entry: nothing. Exit: nothing.
 */
void HouseVisitTell(void) {
    SceneSetResult(house_result);
}
