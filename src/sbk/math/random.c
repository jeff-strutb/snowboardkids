/* Chance: a table of 256 bytes read in a ring from three places at once, so a
 * recorded race draws the same numbers again. */
#include "sbk.h"

extern u8 random_table[256];
extern u16 random_place;
extern u16 random_course_place;
extern s16 frame_counter;

void RandomRestartCourse(void);

/*
 * @routine 800430D0 RandomDraw
 * WHAT IT DOES: Draws a random number for things that do not touch the race.
 * HOW: Steps its own place in the table by one, by two while frame_counter is 0.
 * Entry: nothing. Exit: 0 to 255.
 */
s32 RandomDraw(void) {
    random_place++;
    if (frame_counter == 0) {
        random_place++;
    }
    random_place &= 0xFF;
    return random_table[random_place];
}

/*
 * @routine 80043120 RandomDrawCourse
 * WHAT IT DOES: Draws a random number for things on the course.
 * HOW: Steps random_course_place round the table; every race starts it at 0.
 * Entry: nothing. Exit: 0 to 255.
 */
s32 RandomDrawCourse(void) {
    random_course_place++;
    random_course_place &= 0xFF;
    return random_table[random_course_place];
}

/*
 * @routine 80043154 RandomRestartCourse
 * WHAT IT DOES: Starts the course's random numbers again.
 * HOW: Sets their place to 0.
 * Entry: nothing. Exit: nothing.
 */
void RandomRestartCourse(void) {
    random_course_place = 0;
}

/*
 * @routine 80043160 RandomDrawRider
 * WHAT IT DOES: Draws a random number for one rider.
 * HOW: Each rider steps a place of its own round the table, rider_random_place.
 * Entry: the rider. Exit: 0 to 255.
 */
s32 RandomDrawRider(Player *player) {
    player->rider_random_place++;
    return random_table[player->rider_random_place];
}

/*
 * @routine 80043184 RandomRestart
 * WHAT IT DOES: Starts the random numbers again for a recorded race.
 * HOW: Sets the frame count frame_counter and both places to 0.
 * Entry: nothing. Exit: nothing.
 */
void RandomRestart(void) {
    frame_counter = 0;
    random_place = 0;
    RandomRestartCourse();
}
