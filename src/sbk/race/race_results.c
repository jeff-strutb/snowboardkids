/* After the goal: whether the result is a good one, its place in the records,
 * the panel for the kind of race, and the wait until it is left. */
#include "sbk.h"
#include "save.h"

#define COURSES 11
#define PLACES 5
#define SECOND 0x6400
#define MINUTE (60 * SECOND)
#define LAST_COURSE 8

typedef struct Task {
    /* 0x00 */ u8 pad00[0x18];
    /* 0x18 */ s32 frames;
    /* 0x1C */ s32 step;
    /* 0x20 */ s32 hold;
} Task;

#define RUN_FRAMES 0x1194 /* 2 minutes 30 seconds */

/* A run as it is recorded, frame by frame. */
typedef struct Run {
    /* 0x00 */ s32 frame;
    /* 0x04 */ s32 length;
    /* 0x08 */ s8 good; /* 0 when the run did not fit */
    /* 0x09 */ s8 course;
    /* 0x0A */ s8 character;
    /* 0x0B */ s8 board;
    /* 0x0C */ s8 design;
    /* 0x000D */ s8 stick_x[RUN_FRAMES];
    /* 0x11A1 */ s8 stick_y[RUN_FRAMES];
    /* 0x2335 */ u8 buttons[RUN_FRAMES];
} Run; /* 0x34CC */

extern u8 last_course_won;        /* the last course was won */
extern u8 draw_wait_length;        /* the screen is split */
extern s16 screen_dark;      /* how dark the screen is, 0 to 0xFF */
extern u8 rumble_on;
extern u8 menu_mode;        /* 0 battle, 1 skill, 2 time trial */
extern s16 loaded_blocks[];     /* the memory blocks things were loaded to */
extern s16 course;       /* the course */
extern u8 player_count;        /* how many play */
extern u8 skill_game;        /* the skill game: 0 speed, 1 shots, 2 tricks */
extern u8 result_kind;        /* 1 a good result, 2 a bad one */
extern u8 result_player;        /* the player with a good result, from 1, or 0 */
extern s8 result_best;        /* the best time of all; -1 when its run was kept */
extern RaceTime clock_up;  /* the time of the race */
extern RaceTime lap_time;  /* its best lap */
extern u8 time_up;        /* the skill game was not finished */
extern s32 scene_signal;       /* what is over so far, by bits: 0x20 the panel may be left */
extern Task *current_task;     /* the task being run */
extern u8 drawing_off;

s32 BestRunKeep(void);
void *MemoryAddress(s16 block);
void MenuSnowInit(Object *);
void PrizeScreenInit(Object *);
void StandingsInit(Object *);
void LapScreenInit(Object *);
void HitScreenInit(Object *);
void FanScreenInit(Object *);
void TrickScreenInit(Object *);
void PlacePictureUpdate(Object *);
Object *ObjectMake();
Object *ObjectMakeWithArg();
void SongPlay(s32 song);
void SongStop(s32 speed);
void SoundsSilence(void);
s32 SongBusy(void);
void RaceFrameOutside(void);
void ReplayInit(void);
void RaceEnd(void);
void TaskSetStep(void (*scene)(void), s32 which);
void ResultRecord(void);
void ResultWait(void);
void ResultFadeOut(void);

/*
 * @routine 80076054 ResultJudge
 * WHAT IT DOES: Judges the race: whether a player won, or the result has a
 *   place in the records.
 * HOW: In a battle the player on place 0 counts, the last of them if there are
 *   more. Else the result is held against the five on record; a skill game not
 *   finished has no place. With a good one the winner's song starts.
 * Entry: nothing. Exit: nothing.
 */
void ResultJudge(void) {
    s32 place;
    s32 time;
    s32 record;

    last_course_won = 0;
    draw_wait_length = 0;
    result_player = 0;
    result_best = 0;
    switch (menu_mode) {
    case 0:
        result_kind = 1;
        for (place = 0; place < player_count; place++) {
            if (riders[place].place == 0) {
                result_player = place + 1;
            }
        }
        break;
    case 2:
        time = clock_up.fraction + clock_up.seconds * SECOND + clock_up.minutes * MINUTE;
        for (place = 0; place < PLACES; place++) {
            record = save_records[0].trial_times[course][place].fraction + save_records[0].trial_times[course][place].seconds * SECOND + save_records[0].trial_times[course][place].minutes * MINUTE;
            if (time < record) {
                break;
            }
        }
        if (place < PLACES) {
            result_kind = 1;
            result_player = 1;
            if (place == 0) {
                result_best = 1;
            }
        } else {
            result_kind = 2;
        }
        break;
    case 1:
        switch (skill_game) {
        case 2:
            for (place = 0; place < PLACES; place++) {
                if (save_records[0].trick_points[course][place] < riders[0].trick_points) {
                    break;
                }
            }
            if (time_up != 0) {
                place = PLACES;
            }
            if (place < PLACES) {
                result_kind = 1;
                result_player = 1;
            } else {
                result_kind = 2;
            }
            break;
        case 1:
            for (place = 0; place < PLACES; place++) {
                if (save_records[0].shots[course][place] < riders[0].targets_hit) {
                    break;
                }
            }
            if (time_up != 0) {
                place = PLACES;
            }
            if (place < PLACES) {
                result_kind = 1;
                result_player = 1;
            } else {
                result_kind = 2;
            }
            break;
        case 0:
            time = clock_up.fraction + clock_up.seconds * SECOND + clock_up.minutes * MINUTE;
            for (place = 0; place < PLACES; place++) {
                record = save_records[0].speed_times[course][place].fraction + save_records[0].speed_times[course][place].seconds * SECOND + save_records[0].speed_times[course][place].minutes * MINUTE;
                if (time < record) {
                    break;
                }
            }
            if (time_up != 0) {
                place = PLACES;
            }
            if (place < PLACES) {
                result_kind = 1;
                result_player = 1;
            } else {
                result_kind = 2;
            }
            break;
        }
        break;
    }
    current_task->step = 60;
    TaskSetStep(ResultRecord, 0);
    if (result_player != 0) {
        SongPlay(6);
        if (player_count == 1 && menu_mode == 0) {
            ObjectMakeWithArg(PlacePictureUpdate, 6, 100, 0xA9);
        }
        ObjectMakeWithArg(MenuSnowInit, 5, 100, result_player - 1);
    }
    RaceFrameOutside();
}

/*
 * @routine 80076490 ResultRecord
 * WHAT IT DOES: Waits, then shows the result's panel and writes the result into
 *   the records.
 * HOW: It waits until every player has come to rest and at least a second went
 *   by; after a good result also until the song has ended. The panel is told
 *   the place. The records below move down one, the last falls out. A best time
 *   takes its best lap along. A panel that cannot be made is tried again the
 *   next frame. A battle against others counts who won, up to 99.
 * Entry: nothing. Exit: nothing.
 */
void ResultRecord(void) {
    s32 place;
    s32 i;
    s32 done; /* a flag; also counts the riders once */
    s32 n;
    Object *panel;
    s32 time;
    s32 record;

    last_course_won = 0;
    draw_wait_length = 0;
    done = 1;
    for (n = 0; n < player_count; n++) {
        if ((riders[n].flags & 0x8000000) == 0) {
            done = 0;
        }
    }
    if (current_task->step != 0) {
        current_task->step--;
    } else {
        done = 1;
    }
    if (result_player != 0) {
        if (SongBusy() != 0) {
            done = 0;
        }
    }
    if (done != 0) {
        if (result_player == 0) {
            SongStop(4);
        }
        scene_signal |= 0x20;
        switch (menu_mode) {
        case 0:
            if (player_count == 1) {
                panel = ObjectMake(PrizeScreenInit, 6, 100);
                if (panel != NULL) {
                    if (riders->place != 3) {
                        if (save_records[0].best_place[course] == 0) {
                            save_records[0].best_place[course] = riders->place + 1;
                        } else if (riders->place + 1 < save_records[0].best_place[course]) {
                            save_records[0].best_place[course] = riders->place + 1;
                        }
                        if (save_records[0].prize_record[course] < riders->coins_earned) {
                            save_records[0].prize_record[course] = riders->coins_earned;
                        }
                    }
                    if (riders->place == 0) {
                        if (course == LAST_COURSE) {
                            last_course_won = 1;
                            save_records[0].specials_on_sale |= 1;
                            save_records[0].extras |= 1;
                        }
                    } else {
                        scene_signal |= 0x20;
                    }
                    current_task->frames = 10;
                    TaskSetStep(ResultWait, 0);
                }
            } else {
                panel = ObjectMake(StandingsInit, 6, 100);
                if (panel != NULL) {
                    for (done = 0; done < 4; done++) {
                        if (riders[done].place == 0) {
                            riders[done].races_won++;
                            if (riders[done].races_won >= 100) {
                                riders[done].races_won = 99;
                            }
                        }
                    }
                    done = 0;
                    for (n = 0; n < player_count; n++) {
                        if (riders[n].place == 0) {
                            done = 1;
                        }
                    }
                    if (done == 0) {
                        scene_signal |= 0x20;
                    }
                    current_task->frames = 10;
                    TaskSetStep(ResultWait, 0);
                }
            }
            break;
        case 2:
            panel = ObjectMake(LapScreenInit, 6, 100);
            if (panel != NULL) {
                time = clock_up.fraction + clock_up.seconds * SECOND + clock_up.minutes * MINUTE;
                for (place = 0; place < PLACES; place++) {
                    record = save_records[0].trial_times[course][place].fraction + save_records[0].trial_times[course][place].seconds * SECOND + save_records[0].trial_times[course][place].minutes * MINUTE;
                    if (time < record) {
                        break;
                    }
                }
                panel->arg = place;
                if (place < PLACES) {
                    for (i = PLACES - 2; i >= place; i--) {
                        save_records[0].trial_times[course][i + 1] = save_records[0].trial_times[course][i];
                        save_records[0].trial_riders[course][i + 1] = save_records[0].trial_riders[course][i];
                    }
                    save_records[0].trial_times[course][place] = clock_up;
                    save_records[0].trial_riders[course][place] = riders->board * 8 + riders->character;
                    if (place == 0) {
                        save_records[0].lap_times[course] = lap_time;
                    }
                }
                if (place < PLACES) {
                    result_kind = 1;
                } else {
                    result_kind = 2;
                    scene_signal |= 0x20;
                }
                current_task->frames = 10;
                TaskSetStep(ResultWait, 0);
            }
            break;
        case 1:
            switch (skill_game) {
            case 2:
                panel = ObjectMake(TrickScreenInit, 6, 100);
                if (panel != NULL) {
                    for (place = 0; place < PLACES; place++) {
                        if (save_records[0].trick_points[course][place] < riders->trick_points) {
                            break;
                        }
                    }
                    if (time_up != 0) {
                        place = PLACES;
                    }
                    panel->arg = place;
                    if (place < PLACES) {
                        for (i = PLACES - 2; i >= place; i--) {
                            save_records[0].trick_points[course][i + 1] = save_records[0].trick_points[course][i];
                            save_records[0].trick_riders[course][i + 1] = save_records[0].trick_riders[course][i];
                        }
                        save_records[0].trick_points[course][place] = riders->trick_points;
                        save_records[0].trick_riders[course][place] = riders->board * 8 + riders->character;
                    }
                    if (riders->trick_points >= 2000) {
                        save_records[0].specials_on_sale |= 2;
                    }
                    if (place < PLACES) {
                        result_kind = 1;
                    } else {
                        result_kind = 2;
                        scene_signal |= 0x20;
                    }
                    current_task->frames = 10;
                    TaskSetStep(ResultWait, 0);
                }
                break;
            case 1:
                panel = ObjectMake(HitScreenInit, 6, 100);
                if (panel != NULL) {
                    for (place = 0; place < PLACES; place++) {
                        if (save_records[0].shots[course][place] < riders->targets_hit) {
                            break;
                        }
                    }
                    if (time_up != 0) {
                        place = PLACES;
                    }
                    panel->arg = place;
                    if (place < PLACES) {
                        for (i = PLACES - 2; i >= place; i--) {
                            save_records[0].shots[course][i + 1] = save_records[0].shots[course][i];
                            save_records[0].shot_riders[course][i + 1] = save_records[0].shot_riders[course][i];
                        }
                        save_records[0].shots[course][place] = riders->targets_hit;
                        save_records[0].shot_riders[course][place] = riders->board * 8 + riders->character;
                    }
                    if (place < PLACES) {
                        result_kind = 1;
                    } else {
                        result_kind = 2;
                        scene_signal |= 0x20;
                    }
                    current_task->frames = 10;
                    TaskSetStep(ResultWait, 0);
                }
                break;
            case 0:
                panel = ObjectMake(FanScreenInit, 6, 100);
                if (panel != NULL) {
                    time = clock_up.fraction + clock_up.seconds * SECOND + clock_up.minutes * MINUTE;
                    for (place = 0; place < PLACES; place++) {
                        record = save_records[0].speed_times[course][place].fraction + save_records[0].speed_times[course][place].seconds * SECOND + save_records[0].speed_times[course][place].minutes * MINUTE;
                        if (time < record) {
                            break;
                        }
                    }
                    if (time_up != 0) {
                        place = PLACES;
                    }
                    panel->arg = place;
                    if (place < PLACES) {
                        for (i = PLACES - 2; i >= place; i--) {
                            save_records[0].speed_times[course][i + 1] = save_records[0].speed_times[course][i];
                            save_records[0].speed_riders[course][i + 1] = save_records[0].speed_riders[course][i];
                        }
                        save_records[0].speed_times[course][place] = clock_up;
                        save_records[0].speed_riders[course][place] = riders->board * 8 + riders->character;
                    }
                    if (place < PLACES) {
                        result_kind = 1;
                    } else {
                        result_kind = 2;
                        scene_signal |= 0x20;
                    }
                    current_task->frames = 10;
                    TaskSetStep(ResultWait, 0);
                }
                break;
            }
            break;
        }
    }
    if (result_player != 0) {
        ObjectMakeWithArg(MenuSnowInit, 5, 100, result_player - 1);
    }
    RaceFrameOutside();
}

/*
 * @routine 80077324 ResultWait
 * WHAT IT DOES: Keeps the panel up until it has been left.
 * HOW: When the winner's song has ended, the one of the panel starts. Bit 4 of
 *   scene_signal says it was left; ten frames later the song fades and it goes
 *   on.
 * Entry: nothing. Exit: nothing.
 */
void ResultWait(void) {
    if (SongBusy() == 0) {
        SongPlay(7);
        current_task->step = 60;
        scene_signal |= 0x20;
    }
    if (result_player != 0) {
        ObjectMakeWithArg(MenuSnowInit, 5, 100, result_player - 1);
    }
    RaceFrameOutside();
    if (scene_signal & 0x10) {
        current_task->frames--;
        if (current_task->frames == 0) {
            current_task->frames = 4;
            TaskSetStep(ResultFadeOut, 0);
            SongStop(20);
        }
    }
}

/*
 * @routine 80077400 ResultFadeOut
 * WHAT IT DOES: Darkens the screen and leaves the race.
 * HOW: A time trial goes on to its replay. The run of a best time is first
 *   given to BestRunKeep, which tells whether it could be kept.
 * Entry: nothing. Exit: nothing.
 */
void ResultFadeOut(void) {
    Run *run;

    draw_wait_length = 0;
    if (result_player != 0) {
        ObjectMakeWithArg(MenuSnowInit, 5, 100, result_player - 1);
    }
    RaceFrameOutside();
    rumble_on = 0;
    screen_dark += 16;
    if (screen_dark >= 0xFF) {
        screen_dark = 0xFF;
        current_task->frames--;
        if (current_task->frames == 0) {
            SoundsSilence();
            if (menu_mode == 2) {
                run = MemoryAddress(loaded_blocks[43]);
                if (run->good != 0 && result_best != 0 && BestRunKeep() != 0) {
                    result_best = -1;
                }
            }
            if (menu_mode == 2) {
                TaskSetStep(ReplayInit, 0);
            } else {
                drawing_off = 1;
                TaskSetStep(RaceEnd, 0);
            }
        }
    }
}
