/* The game a player starts with. */
#include "sbk.h"
#include "save.h"

#define COURSES 11
#define PLACES 5
#define FIRST_LISTED 9       /* the course the lists begin with */
#define FIRST_WHO 0x10

extern u8 title_code_entered;                     /* the code was entered: everything is open */
extern s8 new_game_race_times[COURSES][PLACES][3]; /* minutes, seconds, hundredths */
extern s8 new_game_lap_times[COURSES][3];
extern s8 new_game_speed_times_course_9[PLACES][3];
extern s8 new_game_speed_times[2 * PLACES * 3];
extern u8 new_game_shot_counts[2][PLACES];
extern u16 new_game_points[PLACES];
extern s8 all_boards[12];                 /* all the boards */

void SaveNewGame(s32 pad);

/*
 * @routine 800045D8 SaveNewGame
 * WHAT IT DOES: Gives a player a new game.
 * HOW: No money, three boards, and in every table of records the times and
 *   counts the game comes with, held by the five first riders. The course 9
 *   has its own second times and counts. When the code was entered at the
 *   title everything is open and all twelve boards are there.
 * Entry: pad. Exit: nothing; save_records[pad].
 */
void SaveNewGame(s32 pad) {
    s32 i;
    s32 j;

    save_records[pad].checksum = 0;
    save_records[pad].money = 0;
    for (i = 0; i < COURSES; i++) {
        save_records[pad].prize_record[i] = 0;
        save_records[pad].best_place[i] = 0;
    }
    for (i = 0; i < 3; i++) {
        save_records[pad].boards[i] = i;
    }
    for (i = 3; i < 12; i++) {
        save_records[pad].boards[i] = -1;
    }
    save_records[pad].extras = 0;
    save_records[pad].courses_open = 0;
    save_records[pad].specials_on_sale = 0;
    for (j = 0; j < COURSES; j++) {
        for (i = 0; i < PLACES; i++) {
            save_records[pad].trial_times[j][i].minutes = new_game_race_times[j][i][0];
            save_records[pad].trial_times[j][i].seconds = new_game_race_times[j][i][1];
            save_records[pad].trial_times[j][i].fraction = new_game_race_times[j][i][2] << 8;
            save_records[pad].trial_riders[j][i] = FIRST_WHO;
            save_records[pad].trial_riders[j][i] += i;
            if (j == FIRST_LISTED) {
                save_records[pad].speed_times[j][i].minutes = new_game_speed_times_course_9[i][0];
                save_records[pad].speed_times[j][i].seconds = new_game_speed_times_course_9[i][1];
                save_records[pad].speed_times[j][i].fraction = new_game_speed_times_course_9[i][2] << 8;
            } else {
                save_records[pad].speed_times[j][i].minutes = new_game_speed_times[i * 3 + (j & 1) * 15];
                save_records[pad].speed_times[j][i].seconds = new_game_speed_times[i * 3 + (j & 1) * 15 + 1];
                save_records[pad].speed_times[j][i].fraction = new_game_speed_times[i * 3 + (j & 1) * 15 + 2] << 8;
            }
            save_records[pad].speed_riders[j][i] = FIRST_WHO;
            save_records[pad].speed_riders[j][i] += i;
            if (j == FIRST_LISTED) {
                save_records[pad].shots[j][i] = new_game_shot_counts[0][i];
            } else {
                save_records[pad].shots[j][i] = new_game_shot_counts[1][i];
            }
            save_records[pad].shot_riders[j][i] = i;
            save_records[pad].trick_points[j][i] = new_game_points[i];
            save_records[pad].trick_riders[j][i] = i;
        }
        save_records[pad].lap_times[j].minutes = new_game_lap_times[j][0];
        save_records[pad].lap_times[j].seconds = new_game_lap_times[j][1];
        save_records[pad].lap_times[j].fraction = new_game_lap_times[j][2];
    }
    save_records[pad].runs[0].size = 0;
    save_records[pad].runs[1].size = 0;
    save_records[pad].runs[2].size = 0;
    save_records[pad].runs[3].size = 0;
    save_records[pad].runs[4].size = 0;
    save_records[pad].runs[5].size = 0;
    save_records[pad].runs[6].size = 0;
    save_records[pad].runs[7].size = 0;
    save_records[pad].runs[8].size = 0;
    for (i = 0; i < 0x20; i++) {
        save_records[pad].spare[i] = 0;
    }
    if (title_code_entered == 1) {
        for (i = 0; i < COURSES; i++) save_records[pad].best_place[i] = 1;
        for (i = 0; i < 12; i++) save_records[pad].boards[i] = all_boards[i];
        save_records[pad].extras = 1;
        save_records[pad].courses_open = 3;
        save_records[pad].specials_on_sale = 0x3F;
    }
}
