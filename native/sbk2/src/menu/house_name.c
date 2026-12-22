/* The name of a house, shown where its scene has nothing else yet. */
#include "sbk2.h"

TASK_FITS(Label);

extern u8 town_house;           /* the house, from 1 on */
extern char house_names[][20];   /* a row before the first of the names, as houses count from 1 */

/*
 * @routine 80019CD0 HouseNameStart
 * WHAT IT DOES: Takes the name of the house entered.
 * HOW: From a table of 20 letters each.
 * Entry: the task's work. Exit: nothing.
 */
void HouseNameStart(Label *title) {
    title->x = -40;
    title->y = 0;
    title->palette = 0;
    title->text = house_names[town_house];
    TaskSetStep(HouseNameDraw);
}

/*
 * @routine 80019D24 HouseNameDraw
 * WHAT IT DOES: Shows the house's name.
 * HOW: Hands it to the text drawing in every tick.
 * Entry: the task's work. Exit: nothing.
 */
void HouseNameDraw(Label *title) {
    DrawAdd(0, 7, SmallLettersDraw, title);
}
