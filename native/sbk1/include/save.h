/* save.h: the game a player keeps. There is one for each controller. The Controller
 * Pak has the same fields in the same order, each number with its high byte first;
 * system/controller_pak.c turns one into the other. */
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
} RaceTime;

/* The best run on a course, packed: where it lies in run_data. */
typedef struct PackedRun {
    u16 size;               /* in words, 0 when there is none */
    u16 start;
} PackedRun;

/* A list of riders beside a list of results has the board's kind in the low
 * three bits and the character above them. */
typedef struct SaveGame {
    s32 checksum;
    s32 money;
    s32 prize_record[SAVE_COURSES];   /* most coins in one race, to 99999 */
    u8 best_place[SAVE_COURSES];      /* 0 none yet, else 1 to 3 */
    s8 boards[12];                    /* each board's design, -1 when it is not owned */
    u8 extras;                        /* 1 the hidden rider */
    u8 courses_open;                  /* how many of the later courses, 0 to 3 */
    RaceTime trial_times[SAVE_COURSES][SAVE_PLACES];
    RaceTime lap_times[SAVE_COURSES];
    RaceTime speed_times[SAVE_COURSES][SAVE_PLACES];   /* the speed game */
    PackedRun runs[SAVE_RUNS];        /* courses 0 to 6, 8 and 9 */
    u16 run_data[SAVE_RUN_WORDS];     /* the runs, end to end */
    u16 trick_points[SAVE_COURSES][SAVE_PLACES];       /* the trick game */
    u8 trick_riders[SAVE_COURSES][SAVE_PLACES];
    u8 trial_riders[SAVE_COURSES][SAVE_PLACES];
    u8 shots[SAVE_COURSES][SAVE_PLACES];               /* the shot game: snowmen hit */
    u8 shot_riders[SAVE_COURSES][SAVE_PLACES];
    u8 speed_riders[SAVE_COURSES][SAVE_PLACES];
    u8 specials_on_sale;              /* a bit for each on sale, three up: it was told */
    u8 spare[0x20];                   /* cleared, not used; only the first 8 are on the pak */
} SaveGame;

extern SaveGame save_records[4];

#endif
