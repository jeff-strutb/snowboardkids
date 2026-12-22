/* The way through the menus: which screen follows which. The main task starts
 * each screen as a task of its own, waits for it, and then looks at what the
 * screen left in scene_signal and at what was chosen. */
#include "sbk.h"
#include "save.h"

#define COURSES 11
#define PLACES 5

extern u8 last_course_won;       /* the last course was won */
extern u8 menu_mode;       /* what was chosen: 0 battle, 1 skill, 2 time trial, 3, 4 */
extern u8 rumble_pads;
extern s16 course;      /* the course */
extern u8 player_count;       /* how many play */
extern u8 replay_on;
extern u8 skill_game;       /* which of the skill games */
extern s32 scene_signal;      /* what a screen left: 1 go back */

void RumbleFind(u16 controller);
void TitleToDemo(void);
void PlayerCountSetup(void);
void RiderSelectSetup(void);
void GameSelectSetup(void);
void CourseSelectSetup(void);
void CourseSelectFromGame(void);
void BoardSelectSetup(void);
void SkillMenuOpen(void);
void PakSaveOpen(void);
void ShopOpen(void);
void ContinueScreenOpen(void);
void EndingScreenOpen(void);
void LevelSceneStart(void);
void SongStop(s32 speed);
void LapChoiceInit(void);
void TaskSetStep(void (*scene)(void), s32 which);
void TaskStart(s32 group, void (*scene)(void), s32 priority);
void TaskPause(s32 group);
void TaskEnd(s32 group);
void MenuFlowFirst(void);
void MenuFlowFirstAgain(void);
void MenuFlowAfterFirst(void);
void MenuFlowGroup(void);
void MenuFlowAfterGroup(void);
void MenuFlowModeAgain(void);
void MenuFlowMode(void);
void MenuFlowAfterMode(void);
void MenuFlowSkill(void);
void MenuFlowAfterSkill(void);
void MenuFlowFourthChoice(void);
void MenuFlowFifthChoice(void);
void MenuFlowAfterFifthChoice(void);
void MenuFlowCourse(void);
void MenuFlowAfterCourse(void);
void MenuFlowToTitle(void);
void MenuFlowGroupRaceChoice(void);

/*
 * @routine 80073140 MenuFlowNewGame
 * WHAT IT DOES: Begins a game from the title: fresh records, nothing chosen.
 * HOW: Every table gets its first times, points and riders; the runs that are
 *   kept are forgotten. The places won stay as they are.
 * Entry: nothing. Exit: nothing.
 */
void MenuFlowNewGame(void) {
    s32 track;
    s32 place;

    for (track = 0; track < COURSES; track++) {
        for (place = 0; place < PLACES; place++) {
            save_records[0].trial_times[track][place].minutes = 3;
            save_records[0].trial_times[track][place].seconds = 59;
            save_records[0].trial_times[track][place].fraction = 0;
            save_records[0].speed_times[track][place].minutes = 3;
            save_records[0].speed_times[track][place].seconds = 0;
            save_records[0].speed_times[track][place].fraction = 0;
            save_records[0].trial_riders[track][place] = place;
            save_records[0].shots[track][place] = 0;
            save_records[0].shot_riders[track][place] = place;
            save_records[0].speed_riders[track][place] = place;
            save_records[0].trick_points[track][place] = 0;
            save_records[0].trick_riders[track][place] = place;
        }
        save_records[0].lap_times[track].minutes = 1;
        save_records[0].lap_times[track].seconds = 24;
        save_records[0].lap_times[track].fraction = 0;
        save_records[0].prize_record[track] = 0;
    }
    save_records[0].runs[0].size = 0;
    save_records[0].runs[1].size = 0;
    save_records[0].runs[2].size = 0;
    save_records[0].runs[3].size = 0;
    save_records[0].runs[4].size = 0;
    save_records[0].runs[5].size = 0;
    save_records[0].runs[6].size = 0;
    save_records[0].runs[7].size = 0;
    save_records[0].runs[8].size = 0;
    player_count = 1;
    skill_game = 0;
    riders[0].chosen_character = 0;
    riders[1].chosen_character = 0;
    riders[2].chosen_character = 0;
    riders[3].chosen_character = 0;
    riders[0].chosen_board = 0;
    riders[1].chosen_board = 0;
    riders[2].chosen_board = 0;
    riders[3].chosen_board = 0;
    riders[0].chosen_design = 0;
    riders[1].chosen_design = 0;
    riders[2].chosen_design = 0;
    riders[3].chosen_design = 0;
    riders[0].money = 0;
    riders[1].money = 0;
    riders[2].money = 0;
    riders[3].money = 0;
    riders[0].races_won = 0;
    riders[1].races_won = 0;
    riders[2].races_won = 0;
    riders[3].races_won = 0;
    course = 0;
    menu_mode = 0;
    replay_on = 0;
    TaskSetStep(MenuFlowFirst, 0);
}

/*
 * @routine 800732C4 MenuFlowFirst
 * WHAT IT DOES: Shows the screen that comes after the title.
 * HOW: Sets where to go on, starts the screen as a task and waits for it.
 * Entry: nothing. Exit: nothing.
 */
void MenuFlowFirst(void) {
    TaskSetStep(MenuFlowAfterFirst, 0);
    TaskStart(4, PlayerCountSetup, 100);
    TaskPause(2);
}

/*
 * @routine 80073308 MenuFlowFirstAgain
 * WHAT IT DOES: Shows that screen again, for one who came back to it.
 * HOW: Sets where to go on, starts the screen as a task and waits for it.
 * Entry: nothing. Exit: nothing.
 */
void MenuFlowFirstAgain(void) {
    TaskSetStep(MenuFlowAfterFirst, 0);
    TaskStart(4, RiderSelectSetup, 100);
    TaskPause(2);
}

/*
 * @routine 8007334C MenuFlowAfterFirst
 * WHAT IT DOES: Goes on by how many play.
 * HOW: Two or more go to MenuFlowGroup, one to MenuFlowMode.
 * Entry: nothing. Exit: nothing.
 */
void MenuFlowAfterFirst(void) {
    if (player_count >= 2) {
        TaskSetStep(MenuFlowGroup, 0);
    } else {
        TaskSetStep(MenuFlowMode, 0);
    }
}

/*
 * @routine 8007339C MenuFlowGroup
 * WHAT IT DOES: Shows the screen that only two or more players see.
 * HOW: Sets where to go on, starts the screen as a task and waits for it.
 * Entry: nothing. Exit: nothing.
 */
void MenuFlowGroup(void) {
    TaskSetStep(MenuFlowAfterGroup, 0);
    TaskStart(4, CourseSelectFromGame, 100);
    TaskPause(2);
}

/*
 * @routine 800733E0 MenuFlowAfterGroup
 * WHAT IT DOES: Goes on from MenuFlowGroup, or back.
 * HOW: By what the screen left.
 * Entry: nothing. Exit: nothing.
 */
void MenuFlowAfterGroup(void) {
    if (scene_signal == 0) {
        TaskSetStep(MenuFlowCourse, 0);
    } else {
        scene_signal = 0;
        TaskSetStep(MenuFlowFirstAgain, 0);
    }
}

/*
 * @routine 80073434 MenuFlowModeAgain
 * WHAT IT DOES: Shows the choice of what to play, for one who came back to it.
 * HOW: Where it goes on hangs on what was chosen before: from the skill games
 *   it goes to theirs.
 * Entry: nothing. Exit: nothing.
 */
void MenuFlowModeAgain(void) {
    if (menu_mode == 1) {
        TaskSetStep(MenuFlowAfterSkill, 0);
    } else {
        TaskSetStep(MenuFlowAfterMode, 0);
    }
    TaskStart(4, CourseSelectSetup, 100);
    TaskPause(2);
}

/*
 * @routine 800734A0 MenuFlowMode
 * WHAT IT DOES: Shows the choice of what to play.
 * HOW: Sets where to go on, starts the screen as a task and waits for it.
 * Entry: nothing. Exit: nothing.
 */
void MenuFlowMode(void) {
    TaskSetStep(MenuFlowAfterMode, 0);
    TaskStart(4, GameSelectSetup, 100);
    TaskPause(2);
}

/*
 * @routine 800734E4 MenuFlowAfterMode
 * WHAT IT DOES: Goes on to what was chosen, or back.
 * HOW: A switch on the choice.
 * Entry: nothing. Exit: nothing.
 */
void MenuFlowAfterMode(void) {
    if (scene_signal == 1) {
        scene_signal = 0;
        TaskSetStep(MenuFlowFirstAgain, 0);
    } else {
        switch (menu_mode) {
        case 0:
        case 2:
            TaskSetStep(MenuFlowCourse, 0);
            break;
        case 1:
            TaskSetStep(MenuFlowSkill, 0);
            break;
        case 3:
            TaskSetStep(MenuFlowFourthChoice, 0);
            break;
        case 4:
            TaskSetStep(MenuFlowFifthChoice, 0);
            break;
        }
    }
}

/*
 * @routine 800735B4 MenuFlowSkill
 * WHAT IT DOES: Shows the choice of a skill game.
 * HOW: Sets where to go on, starts the screen as a task and waits for it.
 * Entry: nothing. Exit: nothing.
 */
void MenuFlowSkill(void) {
    TaskSetStep(MenuFlowAfterSkill, 0);
    TaskStart(4, SkillMenuOpen, 100);
    TaskPause(2);
}

/*
 * @routine 800735F8 MenuFlowAfterSkill
 * WHAT IT DOES: Goes on from the skill games, or back.
 * HOW: By what the screen left: 1 goes back.
 * Entry: nothing. Exit: nothing.
 */
void MenuFlowAfterSkill(void) {
    if (scene_signal == 1) {
        scene_signal = 0;
        TaskSetStep(MenuFlowMode, 0);
    } else {
        TaskSetStep(MenuFlowCourse, 0);
    }
}

/*
 * @routine 80073650 MenuFlowFourthChoice
 * WHAT IT DOES: Shows the screen of the fourth choice, and then the choice
 *   again.
 * HOW: Sets where to go on, starts the screen as a task and waits for it.
 * Entry: nothing. Exit: nothing.
 */
void MenuFlowFourthChoice(void) {
    TaskSetStep(MenuFlowMode, 0);
    TaskStart(4, ShopOpen, 100);
    TaskPause(2);
}

/*
 * @routine 80073694 MenuFlowFifthChoice
 * WHAT IT DOES: Shows the screen of the fifth choice.
 * HOW: Sets where to go on, starts the screen as a task and waits for it.
 * Entry: nothing. Exit: nothing.
 */
void MenuFlowFifthChoice(void) {
    rumble_pads = 0;
    TaskSetStep(MenuFlowAfterFifthChoice, 0);
    TaskStart(4, PakSaveOpen, 100);
    TaskPause(2);
}

/*
 * @routine 800736E0 MenuFlowAfterFifthChoice
 * WHAT IT DOES: Goes back from the fifth choice, or leaves for the title.
 * HOW: By what the screen left: 1 goes back.
 * Entry: nothing. Exit: nothing.
 */
void MenuFlowAfterFifthChoice(void) {
    if (scene_signal == 1) {
        scene_signal = 0;
        TaskSetStep(MenuFlowMode, 0);
    } else {
        TaskSetStep(MenuFlowToTitle, 0);
    }
}

/*
 * @routine 80073738 MenuFlowCourse
 * WHAT IT DOES: Shows the choice of the course.
 * HOW: Sets where to go on, starts the screen as a task and waits for it.
 * Entry: nothing. Exit: nothing.
 */
void MenuFlowCourse(void) {
    TaskSetStep(MenuFlowAfterCourse, 0);
    TaskStart(4, BoardSelectSetup, 100);
    TaskPause(2);
}

/*
 * @routine 8007377C MenuFlowAfterCourse
 * WHAT IT DOES: Goes on from the choice of the course to the race, or back.
 * HOW: Back to the screen the players came from, by how many they are.
 * Entry: nothing. Exit: nothing.
 */
void MenuFlowAfterCourse(void) {
    if (scene_signal == 1) {
        scene_signal = 0;
        if (player_count >= 2) {
            TaskSetStep(MenuFlowGroup, 0);
        } else {
            TaskSetStep(MenuFlowModeAgain, 0);
        }
    } else {
        TaskSetStep(LapChoiceInit, 0);
    }
}

/*
 * @routine 800737FC MenuFlowToTitle
 * WHAT IT DOES: Leaves for the title.
 * HOW: Stops the motors and the song, starts the title and ends its own group.
 * Entry: nothing. Exit: nothing.
 */
void MenuFlowToTitle(void) {
    RumbleFind(0);
    RumbleFind(1);
    RumbleFind(2);
    RumbleFind(3);
    SongStop(0);
    TaskStart(3, TitleToDemo, 100);
    TaskEnd(2);
}

/*
 * @routine 80073858 MenuFlowAfterGroupRace
 * WHAT IT DOES: Shows the screen that follows a race of two or more.
 * HOW: Sets where to go on, starts the screen as a task and waits for it.
 * Entry: nothing. Exit: nothing.
 */
void MenuFlowAfterGroupRace(void) {
    TaskSetStep(MenuFlowGroupRaceChoice, 0);
    TaskStart(4, ContinueScreenOpen, 100);
    TaskPause(2);
}

/*
 * @routine 8007389C MenuFlowGroupRaceChoice
 * WHAT IT DOES: Goes on after a race of two or more: again, or to the title.
 * HOW: By what the screen left: 1 is the title.
 * Entry: nothing. Exit: nothing.
 */
void MenuFlowGroupRaceChoice(void) {
    if (scene_signal == 1) {
        scene_signal = 0;
        TaskSetStep(MenuFlowToTitle, 0);
    } else {
        TaskSetStep(MenuFlowFirstAgain, 0);
    }
}

/*
 * @routine 800738F4 MenuFlowCourseWon
 * WHAT IT DOES: Shows the pictures for a course that was won, and then the
 *   choice again.
 * HOW: Only when last_course_won says so.
 * Entry: nothing. Exit: nothing.
 */
void MenuFlowCourseWon(void) {
    TaskSetStep(MenuFlowMode, 0);
    if (last_course_won != 0) {
        TaskStart(4, EndingScreenOpen, 100);
        TaskPause(2);
    }
}

/*
 * @routine 80073944 MenuFlowAfterOwnRace
 * WHAT IT DOES: Shows the screen that follows a race of one.
 * HOW: Sets where to go on, starts the screen as a task and waits for it.
 * Entry: nothing. Exit: nothing.
 */
void MenuFlowAfterOwnRace(void) {
    TaskSetStep(MenuFlowCourseWon, 0);
    TaskStart(4, LevelSceneStart, 100);
    TaskPause(2);
}
