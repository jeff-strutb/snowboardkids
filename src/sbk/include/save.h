/* save.h: the game a player keeps, as it lies in memory and on the Controller
 * Pak. There is one for each controller. */
#ifndef SAVE_H
#define SAVE_H

#define SAVE_COURSES 11
#define SAVE_PLACES 5       /* the best five are listed */
#define SAVE_RUNS 9
#define SAVE_RUN_WORDS 0x3A80

/* A time as the clocks and the records keep it. */
typedef struct RaceTime {
    s8 minutes;
    s8 seconds;
    s16 fraction;           /* hundredths of a second in 8.8, 0x6400 to a second */
} RaceTime; /* 4 */

/* The best run on a course, packed: where it lies in run_data. */
typedef struct PackedRun {
    u16 size;               /* in words, 0 when there is none */
    u16 start;
} PackedRun; /* 4 */

/* A list of riders beside a list of results has the board's kind in the low
 * three bits and the character above them. */
typedef struct SaveGame {
    /* 0x0000 */ s32 checksum;
    /* 0x0004 */ s32 money;
    /* 0x0008 */ s32 prize_record[SAVE_COURSES];   /* most coins in one race, to 99999 */
    /* 0x0034 */ u8 best_place[SAVE_COURSES];      /* 0 none yet, else 1 to 3 */
    /* 0x003F */ s8 boards[12];                    /* each board's design, -1 when it is not owned */
    /* 0x004B */ u8 extras;                        /* 1 the hidden rider */
    /* 0x004C */ u8 courses_open;                  /* how many of the later courses, 0 to 3 */
    /* 0x004E */ RaceTime trial_times[SAVE_COURSES][SAVE_PLACES];
    /* 0x012A */ RaceTime lap_times[SAVE_COURSES];
    /* 0x0156 */ RaceTime speed_times[SAVE_COURSES][SAVE_PLACES];   /* the speed game */
    /* 0x0232 */ PackedRun runs[SAVE_RUNS];        /* courses 0 to 6, 8 and 9 */
    /* 0x0256 */ u16 run_data[SAVE_RUN_WORDS];     /* the runs, end to end */
    /* 0x7756 */ u16 trick_points[SAVE_COURSES][SAVE_PLACES];       /* the trick game */
    /* 0x77C4 */ u8 trick_riders[SAVE_COURSES][SAVE_PLACES];
    /* 0x77FB */ u8 trial_riders[SAVE_COURSES][SAVE_PLACES];
    /* 0x7832 */ u8 shots[SAVE_COURSES][SAVE_PLACES];               /* the shot game: snowmen hit */
    /* 0x7869 */ u8 shot_riders[SAVE_COURSES][SAVE_PLACES];
    /* 0x78A0 */ u8 speed_riders[SAVE_COURSES][SAVE_PLACES];
    /* 0x78D7 */ u8 specials_on_sale;              /* a bit for each on sale, three up: it was told */
    /* 0x78D8 */ u8 spare[0x20];                   /* cleared, not used; not on the pak from 0x78E0 on */
} SaveGame; /* 0x78F8 */

extern SaveGame save_records[4];

#endif
