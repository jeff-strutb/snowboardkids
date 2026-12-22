/* The name of a house, shown where its scene has nothing else yet. */
#include "sbk2.h"

typedef struct HouseName {
    /* 0x00 */ s16 x;
    /* 0x02 */ s16 y;
    /* 0x04 */ s16 palette;
    /* 0x08 */ char *name;
} HouseName;

extern u8 town_house;           /* the house, from 1 on */
extern char house_names[][20];   /* a row before the first of the names, as houses count from 1 */

void HouseNameDraw(HouseName *title);
void SmallLettersDraw(void);
void TaskSetStep();
void DrawAdd();

/*
 * @routine 80019CD0 HouseNameStart
 * WHAT IT DOES: Takes the name of the house entered.
 * HOW: From a table of 20 letters each.
 * Entry: the task's work. Exit: nothing.
 */
void HouseNameStart(HouseName *title) {
    title->x = -40;
    title->y = 0;
    title->palette = 0;
    title->name = house_names[town_house];
    TaskSetStep(HouseNameDraw);
}

/*
 * @routine 80019D24 HouseNameDraw
 * WHAT IT DOES: Shows the house's name.
 * HOW: Hands it to the text drawing each frame.
 * Entry: the task's work. Exit: nothing.
 */
void HouseNameDraw(HouseName *title) {
    DrawAdd(0, 7, SmallLettersDraw, title);
}
