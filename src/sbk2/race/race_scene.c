/* The race's scene: how it is set up, its flow from the start to the goal and
 * the results, the pause, the demos, and its end. */
#include "sbk2.h"

/* a view of the frame: what part of the screen it covers and what is drawn into it */
typedef struct View {
    s32 pad000[0x76];
} View; /* 0x1D8 */

/* the memory of the race's scene */
typedef struct Race {
    /* 0x00 */ View *screen;       /* the whole screen */
    /* 0x04 */ View *panels;       /* one view for each person playing: the display, */
    /* 0x08 */ View *worlds;       /* the course, */
    /* 0x0C */ View *skies;        /* and what lies behind it */
    /* 0x10 */ Player *players;
    /* 0x14 */ u8 *snapshots;      /* the demo's riders as they were at its cuts */
    /* 0x18 */ void *course_things_pictures;
    /* 0x1C */ void *common_shapes;
    /* 0x20 */ void *common_pictures;
    /* 0x24 */ s32 pad24;
    /* 0x28 */ u8 *places_file;
    /* 0x2C */ s32 pad2C;
    /* 0x30 */ void *ground[5];
    /* 0x44 */ u8 *corners;
    /* 0x48 */ u8 *spots;
    /* 0x4C */ s32 timer;
    /* 0x50 */ u32 frame;
    /* 0x54 */ s32 pad54;
    /* 0x58 */ s16 places_left;
    /* 0x5A */ u8 targets_hit;
    /* 0x5B */ u8 free_slots;
    /* 0x5C */ u8 course;
    /* 0x5D */ u8 view_count;
    /* 0x5E */ u8 rider_count;
    /* 0x5F */ u8 human_count;
    /* 0x60 */ u8 gates_to_start;
    /* 0x61 */ u8 demo_ends;
    /* 0x62 */ u8 pad62;
    /* 0x63 */ u8 pad63;
    /* 0x64 */ u8 order[4];
    /* 0x68 */ u8 pad68[0xC];
    /* 0x74 */ u8 last_lap;
    /* 0x75 */ u8 goal_rank;
    /* 0x76 */ u8 paused;
    /* 0x77 */ u8 choice;
    /* 0x78 */ s8 message;
    /* 0x79 */ u8 waiting;
    /* 0x7A */ u8 mode;
    /* 0x7B */ u8 over;
    /* 0x7C */ u8 results;
    /* 0x7D */ u8 lost;
    /* 0x7E */ u8 in_time;
    /* 0x7F */ u8 demo;
    /* 0x80 */ u8 pad80[2];
    /* 0x82 */ u8 snapshot;
    /* 0x83 */ u8 no_coins;
    /* 0x84 */ u8 no_boxes;
    /* 0x85 */ u8 shot;
    /* 0x86 */ u8 boss;
    /* 0x87 */ u8 pad87;
} Race; /* 0x88 */

/* what the menus chose */
typedef struct Settings {
    /* 0x00 */ u8 pad00[4];
    /* 0x04 */ u8 kind;      /* SETTINGS_ below */
    /* 0x05 */ u8 demo;
    /* 0x06 */ u8 pad06;
    /* 0x07 */ u8 course;
    /* 0x08 */ u8 players;
    /* 0x09 */ u8 riders[4];
    /* 0x0D */ u8 boards[4];
    /* 0x11 */ u8 board_designs[4];
    /* 0x15 */ u8 colors[4];
    /* 0x19 */ u8 laps;
    /* 0x1A */ u8 pad1A[5];
    /* 0x1F */ u8 no_coins;
    /* 0x20 */ u8 no_shops;
    /* 0x21 */ u8 pad21[3];
    /* 0x24 */ u8 boss;
} Settings;

/* what is known of a course */
typedef struct Course {
    /* 0x00 */ u8 pad00[0x18];
    /* 0x18 */ u8 light[8];
    /* 0x20 */ u8 shade[4];
    /* 0x24 */ u8 red;
    /* 0x25 */ u8 green;
    /* 0x26 */ u8 blue;
    /* 0x28 */ s16 music;
} Course; /* 0x2C */

/* a piece of code to be copied in */
typedef struct Overlay {
    /* 0x00 */ void *rom;
    /* 0x04 */ void *rom_end;
    /* 0x08 */ void *code;
    /* 0x0C */ void *text;
    /* 0x10 */ void *text_end;
    /* 0x14 */ void *data;
    /* 0x18 */ void *data_end;
    /* 0x1C */ void *bss;
    /* 0x20 */ void *bss_end;
} Overlay; /* 0x24 */

/* when a demo cuts to the next snapshot of its riders, and to the next shot */
typedef struct SnapshotCut {
    u16 frame;
    u16 snapshot;
} SnapshotCut;

typedef struct ShotCut {
    u16 frame;
    s16 shot;
} ShotCut;

enum { SETTINGS_STORY = 0, SETTINGS_VERSUS = 1, SETTINGS_DEMO = 2, SETTINGS_INTRO = 3 };

/* Race.mode */
enum {
    MODE_RACE = 0,
    MODE_BOSS_7 = 1,
    MODE_BOSS_3 = 2,
    MODE_BOSS_11 = 3,
    MODE_COINS = 4,
    MODE_SHOTS = 5,
    MODE_TRICKS = 6,
    MODE_VERSUS = 8,
    MODE_LESSON = 9,
    MODE_DEMO = 0xA,
    MODE_INTRO = 0xB
};

enum { COURSE_INTRO = 0xB, HUMANS_MAX = 4, RIDER_KINDS = 6 };
enum { BUTTON_A = 0x8000, BUTTON_START = 0x1000 };
enum { PAUSE_NONE = 0, PAUSE_MENU = 1, PAUSE_12 = 0xC };
enum { WORLD_VIEW = 0x64 };
enum { REACHED_GOAL = 0x80000 }; /* in rider_flags */

extern u8 race_code_rom[], race_code_rom_end[]; /* the race's own code in the ROM */
extern u8 RiderSetState[], race_code[], race_data[], race_code_end[], race_bss[], race_bss_end[], race_data_end[];
extern u8 intro_snapshots_rom[], intro_snapshots_rom_end[]; /* the snapshots of the intro */
extern u8 race_corners_file[], race_corners_file_end[];
extern u8 course_shared_file_2[], course_shared_file_2_end[];

extern u8 course_opponents[][4];                 /* who rides against the player on a course */
extern u8 course_opponent_dress[];
extern u8 course_opponent_boards[][RIDER_KINDS][4];    /* a course's computer riders: the board, its colour, the skill against one and against more */
extern u8 boss_race_boards[];
extern s32 first_prizes[], second_prizes[], third_prizes[]; /* the money for the first, second and third place on a course */
extern u8 board_ranks[];
extern Overlay course_overlays[];
extern u8 intro_light[], intro_shade[];
extern SnapshotCut intro_snapshot_cuts[];
extern ShotCut intro_shot_cuts[];
extern u8 race_result;   /* how the race ended, for the scene that made it */
extern u8 reset_seen;
extern Settings *session;
extern s32 pads_pressed[]; /* the buttons just pressed, for each controller */

void RomLoadOverlay();
void SceneSetMark(u8 mark);
void RandomRestart(void);
u8 RandomNext(void);
void SceneMakeTasks();
void SceneSetStep();
void SceneRunStep();
void SceneEnd();
void SceneSetResult(s16 result);
void *TaskStart();
s32 TaskRoom();
void TaskEndAll(void);
void TaskEndKindId(u8 kind, u8 id);
Course *CourseFactsFind();
void *CourseLoadFirstFile();
void *CommonLoadPlainFile();
void *CommonLoadPackedFile();
void GroundInit();
void SoundSetReach();
void ViewAdd(View *view, View *after, u16 id, s32 priority, s32 pad10);
void ViewSetPlace(View *view, s16 x, s16 y, s16 left, s16 top, s16 right, s16 bottom);
void ViewSetScale(View *view, f32 x, f32 y);
void ViewSetLens(View *view, f32 angle, f32 aspect, f32 near, f32 far);
void PictureRateSet();
void ViewSetGroup(View *view, u16 id);
void ViewGroupSetLights(u16 id, s32 count, void *lights, void *shade);
void ViewGroupSetFog(u16 id, s32 near, s32 far, s32 red, s32 green, s32 blue);
void ViewFade();
void ViewSetFadeColour();
void ViewClearColour();
void ViewKeepColour();
void ViewRemove();
s32 ViewFadeLeft();
void RiderFilesLoad();
void RiderFilesFree();
void RidersRun();
void RidersFinishFrame();
void LessonsLoad();
void PauseWindowInit();
void CourseSceneryMake();
void CourseThingsMake();
void RacePanelsMake();
void PushStartMake();
s32 RomLoadsLeft();
void StartCameraMake(void);
void DemoShotMake();
void SongPlay();
void SongFadeOut();
void MusicStopSounds();
void SoundOnceFullLowEcho();
void StartSignalMake();
void RumbleStopAll();
void PlayerMoneyAdd();
void UnfoldingSignMake();
void FallingPictureMakerMake();
void HitCountMake();
void TrickPointsMake();
void GoalClockInit();
void BonusPanelInit();
void CoinsWonInit();
void GoalPlaceInit();
void RaceSceneMakeViews(void);
void RaceSceneLoadGround(void);
void RaceSceneFindGround(void);
void RaceSceneLoadRiders(void);
void RaceSceneMakeTasks(void);
void RaceSceneShow(void);
void RaceSceneMakeSignals(void);
void RaceSceneStart(void);
void RaceSceneRun(void);
void BossRaceEndCourse7(void);
void BossRaceEndOthers(void);
void BossRaceLeave(void);
void CoinGameEnd(void);
void CoinGameShowResults(void);
void CoinGameLeave(void);
void CoinGameLeaveLost(void);
void ShootingGameEnd(void);
void ShootingGameShowResults(void);
void ShootingGameLeave(void);
void ShootingGameLeaveLost(void);
void TrickGameEnd(void);
void TrickGameShowResults(void);
void TrickGameLeave(void);
void TrickGameLeaveLost(void);
void PlainRaceEnd(void);
void PlainRacePayPrize(void);
void PlainRaceLeave(void);
void VersusRaceEnd(void);
void VersusRaceLeave(void);
void LessonRaceEnd(void);
void LessonRaceLeave(void);
void RaceSceneTakeDown(void);
void RaceSceneTellResult(void);

/*
 * @routine 8003D560 RaceSceneInit
 * WHAT IT DOES: Sets up a race: the course, the mode, the laps, who rides and on what.
 * HOW: Copies in the race's code and the course's. The settings give the mode: a story race whose course has a game of its
 *   own, a race between players, a demo or the intro. Every rider not chosen by a player comes from the course's table; one
 *   that is there twice is changed for a rider not yet taken, by chance. In a race between players the computer riders get
 *   boards as good as the best one of the players.
 * Entry: nothing. Exit: nothing.
 */
void RaceSceneInit(void) {
    Race *race;
    u8 taken[12];
    u8 unused[0x10];
    u8 *bytes;
    s32 i;
    s32 j;
    u8 count;
    u8 best;

    RomLoadOverlay(race_code_rom, race_code_rom_end, RiderSetState, race_code, race_code_end, race_data, race_data_end, race_bss, race_bss_end);
    SceneSetMark(0x37);
    race = SceneGetMemory(sizeof(Race));
    bytes = (u8 *)race;
    for (i = 0; i < (s32)sizeof(Race); i++) {
        bytes[i] = 0;
    }
    race_result = 2;
    race->goal_rank = 0x7F;
    race->waiting = 2;
    race->no_coins = 0;
    race->no_boxes = 0;
    race->places_left = 0x7FFF;
    switch (session->kind) {
    case SETTINGS_STORY:
        race->course = session->course;
        race->last_lap = session->laps - 1;
        race->boss = session->boss;
        switch (race->course) {
        default:
            race->view_count = session->players;
            race->human_count = session->players;
            race->rider_count = 4;
            if (race->boss != 0) {
                race->no_coins = 1;
            }
            break;
        case 7:
            race->mode = MODE_BOSS_7;
            race->view_count = 1;
            race->human_count = 1;
            race->rider_count = 2;
            race->last_lap = 0;
            break;
        case 3:
            race->mode = MODE_BOSS_3;
            race->view_count = 1;
            race->human_count = 1;
            race->rider_count = 2;
            race->last_lap = 0;
            break;
        case 11:
            race->mode = MODE_BOSS_11;
            race->view_count = 1;
            race->human_count = 1;
            race->rider_count = 2;
            race->last_lap = 0;
            break;
        case 12:
            race->mode = MODE_COINS;
            race->view_count = 1;
            race->human_count = 1;
            race->rider_count = 1;
            race->last_lap = 0;
            break;
        case 13:
            race->mode = MODE_SHOTS;
            race->view_count = 1;
            race->human_count = 1;
            race->rider_count = 1;
            race->last_lap = 0;
            break;
        case 14:
            race->mode = MODE_TRICKS;
            race->view_count = 1;
            race->human_count = 1;
            race->rider_count = 1;
            race->last_lap = 0;
            break;
        case 15:
            race->mode = MODE_LESSON;
            race->view_count = 1;
            race->human_count = 1;
            race->rider_count = 2;
            race->last_lap = 1;
            race->over = 1;
            break;
        }
        break;
    case SETTINGS_VERSUS:
        race->course = session->course;
        race->last_lap = session->laps - 1;
        race->mode = MODE_VERSUS;
        race->view_count = session->players;
        race->human_count = session->players;
        race->rider_count = 4;
        race->over = 1;
        race->no_coins = session->no_coins;
        race->no_boxes = session->no_shops;
        break;
    case SETTINGS_DEMO:
        RandomRestart();
        race->mode = MODE_DEMO;
        race->demo = session->demo;
        switch (race->demo) {
        case 0:
            race->course = 0;
            race->last_lap = 2;
            race->view_count = 1;
            race->human_count = 1;
            race->rider_count = 4;
            break;
        case 1:
            race->course = 1;
            race->last_lap = 2;
            race->view_count = 2;
            race->human_count = 2;
            race->rider_count = 4;
            break;
        case 2:
            race->course = 5;
            race->last_lap = 2;
            race->view_count = 4;
            race->human_count = 4;
            race->rider_count = 4;
            break;
        }
        break;
    case SETTINGS_INTRO:
        RandomRestart();
        race->mode = MODE_INTRO;
        race->demo = 0;
        race->course = 2;
        race->last_lap = 2;
        race->human_count = 4;
        race->rider_count = 4;
        switch (race->demo) {
        case 0:
        case 1:
            race->view_count = 1;
            race->snapshots = LoadPacked(intro_snapshots_rom, intro_snapshots_rom_end, 0xB8E0);
            break;
        }
        break;
    }
    if (course_overlays[race->course].rom != NULL) {
        RomLoadOverlay(course_overlays[race->course].rom, course_overlays[race->course].rom_end, course_overlays[race->course].code, course_overlays[race->course].text,
                      course_overlays[race->course].text_end, course_overlays[race->course].data, course_overlays[race->course].data_end, course_overlays[race->course].bss,
                      course_overlays[race->course].bss_end);
    }
    race->screen = TaskGetBlock(sizeof(View));
    race->panels = TaskGetBlock(race->view_count * sizeof(View));
    race->worlds = TaskGetBlock(race->view_count * sizeof(View));
    race->skies = TaskGetBlock(race->view_count * sizeof(View));
    race->players = TaskGetBlock(race->rider_count * sizeof(Player));
    for (i = 0; i < race->rider_count; i++) {
        bytes = (u8 *)&race->players[i];
        for (j = 0; j < (s32)sizeof(Player); j++) {
            bytes[j] = 0;
        }
        race->players[i].rider_number = i;
        race->order[i] = i;
    }
    for (i = 0; i < 12; i++) {
        taken[i] = 0;
    }
    if (race->mode < MODE_LESSON) {
        for (i = 0; i < race->human_count; i++) {
            race->players[i].body_kind = session->riders[i];
            race->players[i].body_dress = session->colors[i];
            race->players[i].board = session->boards[i];
            race->players[i].board_colour = session->board_designs[i];
        }
    }
    for (i = race->human_count; i < race->rider_count; i++) {
        race->players[i].body_kind = course_opponents[race->course][i];
        race->players[i].body_dress = course_opponent_dress[race->course];
        race->players[i].by_computer = 1;
        race->players[i].is_computer = 1;
    }
    switch (session->kind) {
    case SETTINGS_STORY:
        switch (race->course) {
        case 7:
            race->players[1].boss = 1;
            race->players[1].body_kind = 9;
            break;
        case 3:
            race->players[1].boss = 2;
            race->players[1].body_kind = 10;
            break;
        case 11:
            race->players[1].boss = 3;
            race->players[1].body_kind = 11;
            break;
        case 15:
            race->players[0].body_kind = 0;
            race->players[0].body_dress = 0;
            race->players[0].board = 0;
            race->players[0].board_colour = 0;
            break;
        }
        break;
    case SETTINGS_VERSUS:
        break;
    case SETTINGS_DEMO:
        switch (race->demo) {
        case 0:
            race->players[0].body_kind = 0;
            race->players[0].body_dress = 0;
            race->players[0].board = 0;
            race->players[0].board_colour = 0;
            race->players[0].input_kind = 1;
            race->players[0].replay_number = 0;
            break;
        case 1:
            for (i = 0; i < 2; i++) {
                race->players[i].body_kind = i;
                race->players[i].body_dress = 1;
                race->players[i].board = 0;
                race->players[i].board_colour = i;
                race->players[i].input_kind = 1;
                race->players[i].replay_number = i + 1;
            }
            break;
        case 2:
            for (i = 0; i < 4; i++) {
                race->players[i].body_kind = i;
                race->players[i].body_dress = 1;
                race->players[i].board = 0;
                race->players[i].board_colour = i;
                race->players[i].input_kind = 1;
                race->players[i].replay_number = i + 3;
            }
            break;
        }
        break;
    case SETTINGS_INTRO:
        race->players[0].body_kind = 0;
        race->players[1].body_kind = 3;
        race->players[2].body_kind = 5;
        race->players[3].body_kind = 2;
        for (i = 0; i < 4; i++) {
            race->players[i].body_dress = 0;
            race->players[i].board = 0;
            race->players[i].board_colour = i;
            race->players[i].replay_number = i + 7;
            if (race->demo == 3) {
                race->players[i].input_kind = 2;
            } else {
                race->players[i].input_kind = 1;
            }
        }
        break;
    }
    for (i = 0; i < race->rider_count; i++) {
        taken[race->players[i].body_kind]++;
    }
    for (i = race->human_count; i < race->rider_count; i++) {
        if (taken[race->players[i].body_kind] >= 2) {
            taken[race->players[i].body_kind]--;
            count = 0;
            for (j = 0; j < RIDER_KINDS; j++) {
                if (taken[j] == 0) {
                    unused[count] = j;
                    count++;
                }
            }
            race->players[i].body_kind = unused[RandomNext() % count];
            taken[race->players[i].body_kind]++;
        }
    }
    for (i = race->human_count; i < race->rider_count; i++) {
        if (race->players[i].body_kind < RIDER_KINDS) {
            race->players[i].board = course_opponent_boards[race->course][race->players[i].body_kind][0];
            race->players[i].board_colour = course_opponent_boards[race->course][race->players[i].body_kind][1];
            if (race->human_count == 1) {
                race->players[i].use_odds_row = course_opponent_boards[race->course][race->players[i].body_kind][2];
            } else {
                race->players[i].use_odds_row = course_opponent_boards[race->course][race->players[i].body_kind][3];
            }
            if (race->boss != 0) {
                race->players[i].board = 2;
                if (i == 1) {
                    race->players[1].board = boss_race_boards[race->course];
                }
            }
        } else {
            race->players[i].board = 0xD;
            race->players[i].board_colour = 5;
            race->players[i].use_odds_row = 7;
            if (race->mode == MODE_VERSUS) {
                race->players[i].use_odds_row = 5;
            }
            if (race->players[i].body_kind != 6) {
                race->players[i].board = 9;
                if (race->mode == MODE_VERSUS) {
                    race->players[i].use_odds_row = 5;
                } else {
                    race->players[i].use_odds_row = 0;
                    race->players[i].board = 1;
                }
            }
        }
        if (race->boss != 0) {
            race->players[i].use_odds_row = 7;
        }
    }
    if (race->mode == MODE_VERSUS) {
        best = 0;
        for (i = 0; i < race->human_count; i++) {
            if (best < board_ranks[race->players[i].board]) {
                best = board_ranks[race->players[i].board];
            }
        }
        for (i = race->human_count; i < race->rider_count; i++) {
            if (race->players[i].board >= 9) {
                if (best == 4) {
                    race->players[i].board = 0x10;
                }
                if (best == 5) {
                    race->players[i].board = 0x11;
                }
            } else if (best < 3) {
                race->players[i].board = best + race->players[i].board / 3 * 3;
            } else {
                if (best == 3) {
                    race->players[i].board = 9;
                }
                if (best == 4) {
                    race->players[i].board = 0x10;
                }
                if (best == 5) {
                    race->players[i].board = 0x11;
                }
            }
        }
    }
    race->free_slots = 0x28;
    switch (race->mode) {
    default:
        SceneMakeTasks(0x50, 0x1E, 0x50, 0x28, 0xA, 0xA, 0xA, 0xA);
        break;
    case MODE_BOSS_3:
        SceneMakeTasks(0x50, 0x1E, 0x50, 0x28, 0xA, 0x1E, 0, 0);
        break;
    case MODE_BOSS_7:
    case MODE_BOSS_11:
        SceneMakeTasks(0x50, 0x1E, 0x50, 0x3C, 0xA, 0x14, 0, 0);
        race->free_slots = 0x3C;
        break;
    case MODE_SHOTS:
        SceneMakeTasks(0x50, 0x1E, 0x50, 0x28, 0x1E, 0, 0, 0);
        break;
    }
    reset_seen = 1;
    ViewFade(0, 0xFF, 0);
    SceneRunStep(RaceSceneMakeViews);
}

/*
 * @routine 8003E4F0 RaceSceneMakeViews
 * WHAT IT DOES: Makes the race's views and divides the screen among the people playing.
 * HOW: Each has three, one drawn over the other: the sky, the course, the display. Two players have halves, three and four quarters.
 *   The course's record gives the light and the haze.
 * Entry: nothing. Exit: nothing.
 */
void RaceSceneMakeViews(void) {
    Race *race;
    Course *course;
    s32 i;

    race = SceneMemory();
    course = CourseFactsFind(race->course);
    SoundSetReach(0x60, 0x1400);
    ViewAdd(race->screen, NULL, 0xC, 0x1E, 0);
    ViewSetPlace(race->screen, 0, 0, -0xA0, -0x78, 0xA0, 0x78);
    for (i = 0; i < race->view_count; i++) {
        ViewAdd(&race->skies[i], NULL, i + 4, 5, 1);
        ViewAdd(&race->worlds[i], &race->skies[i], i, 0xA, 1);
        ViewAdd(&race->panels[i], &race->worlds[i], i + 8, 0x14, 0);
        ViewSetGroup(&race->worlds[i], i + WORLD_VIEW);
        ViewSetGroup(&race->skies[i], i + WORLD_VIEW);
        if (race->mode == MODE_INTRO) {
            ViewGroupSetLights(i + WORLD_VIEW, 1, intro_light, intro_shade);
        } else {
            ViewGroupSetLights(i + WORLD_VIEW, 1, course->light, course->shade);
        }
        if (race->course != COURSE_INTRO) {
            ViewGroupSetFog(i + WORLD_VIEW, 0x3E3, 0x3E7, course->red, course->green, course->blue);
        } else {
            ViewGroupSetFog(i + WORLD_VIEW, 0x384, 0x3E7, course->red, course->green, course->blue);
        }
    }
    switch (race->view_count) {
    case 1:
        ViewSetPlace(race->skies, 0, 0, -0xA0, -0x78, 0xA0, 0x78);
        ViewSetPlace(race->worlds, 0, 0, -0xA0, -0x78, 0xA0, 0x78);
        ViewSetPlace(race->panels, 0, 0, -0xA0, -0x78, 0xA0, 0x78);
        if (race->course != COURSE_INTRO) {
            ViewSetLens(race->worlds, 70.0f, 1.3333334f, 20.0f, 3800.0f);
            ViewSetLens(race->skies, 70.0f, 1.3333334f, 20.0f, 10000.0f);
        } else {
            ViewSetLens(race->worlds, 70.0f, 1.3333334f, 20.0f, 2000.0f);
            ViewSetLens(race->skies, 70.0f, 1.3333334f, 20.0f, 10000.0f);
        }
        break;
    case 2:
        PictureRateSet(1);
        ViewSetPlace(&race->skies[0], 0, -0x35, -0xA0, -0x34, 0xA0, 0x34);
        ViewSetPlace(&race->skies[1], 0, 0x35, -0xA0, -0x34, 0xA0, 0x34);
        for (i = 0; i < 2; i++) {
            ViewSetPlace(&race->worlds[i], 0, 0, -0xA0, -0x34, 0xA0, 0x34);
            ViewSetPlace(&race->panels[i], 0, 0, -0xA0, -0x34, 0xA0, 0x34);
            ViewSetScale(&race->worlds[i], 1.0f, 0.5f);
            ViewSetScale(&race->skies[i], 1.0f, 0.5f);
            if (race->course != COURSE_INTRO) {
                ViewSetLens(&race->worlds[i], 70.0f, 2.6666667f, 20.0f, 3000.0f);
                ViewSetLens(&race->skies[i], 70.0f, 2.6666667f, 20.0f, 10000.0f);
            } else {
                ViewSetLens(&race->worlds[i], 70.0f, 2.6666667f, 20.0f, 2000.0f);
                ViewSetLens(&race->skies[i], 70.0f, 2.6666667f, 20.0f, 10000.0f);
            }
        }
        break;
    case 3:
        PictureRateSet(1);
        ViewSetPlace(&race->skies[0], -0x49, -0x35, -0x48, -0x34, 0x48, 0x34);
        ViewSetPlace(&race->skies[1], -0x49, 0x35, -0x48, -0x34, 0x48, 0x34);
        ViewSetPlace(&race->skies[2], 0x49, -0x35, -0x48, -0x34, 0x48, 0x34);
        for (i = 0; i < 3; i++) {
            ViewSetPlace(&race->worlds[i], 0, 0, -0x48, -0x34, 0x48, 0x34);
            ViewSetPlace(&race->panels[i], 0, 0, -0x48, -0x34, 0x48, 0x34);
            ViewSetScale(&race->worlds[i], 0.5f, 0.5f);
            ViewSetScale(&race->skies[i], 0.5f, 0.5f);
            if (race->course != COURSE_INTRO) {
                ViewSetLens(&race->worlds[i], 70.0f, 1.3333334f, 20.0f, 3000.0f);
                ViewSetLens(&race->skies[i], 70.0f, 1.3333334f, 20.0f, 10000.0f);
            } else {
                ViewSetLens(&race->worlds[i], 70.0f, 1.3333334f, 20.0f, 2000.0f);
                ViewSetLens(&race->skies[i], 70.0f, 1.3333334f, 20.0f, 10000.0f);
            }
        }
        break;
    case 4:
        PictureRateSet(1);
        ViewSetPlace(&race->skies[0], -0x49, -0x35, -0x48, -0x34, 0x48, 0x34);
        ViewSetPlace(&race->skies[1], -0x49, 0x35, -0x48, -0x34, 0x48, 0x34);
        ViewSetPlace(&race->skies[2], 0x49, -0x35, -0x48, -0x34, 0x48, 0x34);
        ViewSetPlace(&race->skies[3], 0x49, 0x35, -0x48, -0x34, 0x48, 0x34);
        for (i = 0; i < 4; i++) {
            ViewSetPlace(&race->worlds[i], 0, 0, -0x48, -0x34, 0x48, 0x34);
            ViewSetPlace(&race->panels[i], 0, 0, -0x48, -0x34, 0x48, 0x34);
            ViewSetScale(&race->worlds[i], 0.5f, 0.5f);
            ViewSetScale(&race->skies[i], 0.5f, 0.5f);
            if (race->course != COURSE_INTRO) {
                ViewSetLens(&race->worlds[i], 70.0f, 1.3333334f, 20.0f, 3000.0f);
                ViewSetLens(&race->skies[i], 70.0f, 1.3333334f, 20.0f, 10000.0f);
            } else {
                ViewSetLens(&race->worlds[i], 70.0f, 1.3333334f, 20.0f, 2000.0f);
                ViewSetLens(&race->skies[i], 70.0f, 1.3333334f, 20.0f, 10000.0f);
            }
        }
        break;
    }
    SceneRunStep(RaceSceneLoadGround);
}

/*
 * @routine 8003EDA0 RaceSceneLoadGround
 * WHAT IT DOES: Loads the course's ground.
 * HOW: Asks for the file and goes on in the same frame; the scene waits for the load.
 * Entry: nothing. Exit: nothing.
 */
void RaceSceneLoadGround(void) {
    Race *race;

    race = SceneMemory();
    race->ground[0] = CourseLoadFirstFile(race->course);
    race->places_file = LoadPacked(race_corners_file, race_corners_file_end, 0x16E0);
    SceneRunStep(RaceSceneFindGround);
}

/*
 * @routine 8003EDF8 RaceSceneFindGround
 * WHAT IT DOES: Finds the parts of the files just loaded.
 * HOW: The first two words of the second file are the places of its two parts.
 * Entry: nothing. Exit: nothing.
 */
void RaceSceneFindGround(void) {
    Race *race;

    race = SceneMemory();
    GroundInit(race->ground);
    race->corners = race->places_file + ((s32 *)race->places_file)[0];
    race->spots = race->places_file + ((s32 *)race->places_file)[1];
    SceneRunStep(RaceSceneLoadRiders);
}

/*
 * @routine 8003EE50 RaceSceneLoadRiders
 * WHAT IT DOES: Loads the riders and what all races use.
 * HOW: One call for each rider, then three files.
 * Entry: nothing. Exit: nothing.
 */
void RaceSceneLoadRiders(void) {
    Race *race;
    s32 i;

    race = SceneMemory();
    for (i = 0; i < race->rider_count; i++) {
        RiderFilesLoad(&race->players[i]);
    }
    race->course_things_pictures = LoadPacked(course_shared_file_2, course_shared_file_2_end, 0x5E28);
    race->common_shapes = CommonLoadPlainFile();
    race->common_pictures = CommonLoadPackedFile();
    SceneRunStep(RaceSceneMakeTasks);
}

/*
 * @routine 8003EEEC RaceSceneMakeTasks
 * WHAT IT DOES: Makes the race's tasks: the riders, what stands on the course, the display.
 * HOW: The lesson has one more, from its own code; a demo has a line of text instead of the display.
 * Entry: nothing. Exit: nothing.
 */
void RaceSceneMakeTasks(void) {
    Race *race;

    race = SceneMemory();
    race->gates_to_start = 0;
    TaskStart(RidersRun, 0, 0, 1);
    TaskStart(RidersFinishFrame, 0, 0, 0x64);
    TaskStart(PauseWindowInit, 0, 0, 0xC8);
    CourseSceneryMake(race->course);
    CourseThingsMake(race->course, race->human_count);
    RacePanelsMake();
    if (race->mode == MODE_LESSON) {
        TaskStart(LessonsLoad, 0, 0, 0xC8);
    }
    if (race->mode >= MODE_DEMO) {
        PushStartMake(0, 0x28, 0, 0, 0xC, 6);
    }
    SceneSetStep(RaceSceneShow);
}

/*
 * @routine 8003EFDC RaceSceneShow
 * WHAT IT DOES: Shows the race once everything is loaded.
 * HOW: One person sees the camera turn round the start first, with the music for it. Then the screen comes up, but not yet in the intro.
 * Entry: nothing. Exit: nothing.
 */
void RaceSceneShow(void) {
    Race *race;

    race = SceneMemory();
    if (RomLoadsLeft() == 0) {
        if (race->mode < MODE_LESSON) {
            reset_seen = 0;
        }
        if (race->human_count == 1 && race->mode < MODE_DEMO) {
            StartCameraMake();
            race->waiting = 2;
            SongPlay(7);
        } else {
            race->waiting = 1;
        }
        race->timer = 0x10;
        if (race->mode != MODE_INTRO) {
            ViewFade(0, 0, 0x10);
        } else {
            race->timer = 0;
        }
        ViewKeepColour(0);
        SceneSetStep(RaceSceneMakeSignals);
    }
}

/*
 * @routine 8003F0AC RaceSceneMakeSignals
 * WHAT IT DOES: Makes the start's signal for each person once the camera is done.
 * HOW: Waits for the timer, then until one thing is left to wait for. waiting counts the signals; a demo has none.
 * Entry: nothing. Exit: nothing.
 */
void RaceSceneMakeSignals(void) {
    Race *race;
    s32 i;

    race = SceneMemory();
    if (race->timer == 0) {
        if (race->waiting == 1) {
            race->waiting = 0;
            if (race->mode < MODE_DEMO) {
                for (i = 0; i < race->human_count; i++) {
                    StartSignalMake(&race->players[i]);
                    race->waiting++;
                }
            }
            if (race->mode == MODE_INTRO) {
                race->waiting = 1;
            }
            SceneSetStep(RaceSceneStart);
        }
    } else {
        race->timer--;
    }
}

/*
 * @routine 8003F178 RaceSceneStart
 * WHAT IT DOES: Starts the race and its music when nothing is waited for any more.
 * HOW: The course's record gives the music; the intro has its own and does not wait.
 * Entry: nothing. Exit: nothing.
 */
void RaceSceneStart(void) {
    Race *race;
    Course *course;

    race = SceneMemory();
    if (race->waiting == 0 || race->mode == MODE_INTRO) {
        course = CourseFactsFind(race->course);
        if (race->mode == MODE_INTRO) {
            SongPlay(0x20);
        } else {
            SongPlay(course->music);
        }
        SceneSetStep(RaceSceneRun);
    }
}

/*
 * @routine 8003F1F0 RaceSceneTakeSnapshot
 * WHAT IT DOES: Puts the intro's four riders where the next snapshot has them.
 * HOW: A snapshot is the last 0x7B4 bytes of each rider's record, one rider after the other.
 * Entry: nothing. Exit: nothing.
 */
void RaceSceneTakeSnapshot(void) {
    Race *race;
    u8 *to;
    u8 *from;
    u32 size;
    u32 i;

    race = SceneMemory();
    size = sizeof(Player) - 0x434;
    to = (u8 *)&race->players[0].place_x;
    from = race->snapshots + size * (intro_snapshot_cuts[race->snapshot].snapshot * 4);
    for (i = 0; i < size; i++) {
        to[i] = from[i];
    }
    to = (u8 *)&race->players[1].place_x;
    from = race->snapshots + size * (intro_snapshot_cuts[race->snapshot].snapshot * 4 + 1);
    for (i = 0; i < size; i++) {
        to[i] = from[i];
    }
    to = (u8 *)&race->players[2].place_x;
    from = race->snapshots + size * (intro_snapshot_cuts[race->snapshot].snapshot * 4 + 2);
    for (i = 0; i < size; i++) {
        to[i] = from[i];
    }
    to = (u8 *)&race->players[3].place_x;
    from = race->snapshots + size * (intro_snapshot_cuts[race->snapshot].snapshot * 4 + 3);
    for (i = 0; i < size; i++) {
        to[i] = from[i];
    }
}

/*
 * @routine 8003F368 RaceSceneRun
 * WHAT IT DOES: The race itself: the pause and its menu, and the wait for the end each mode has.
 * HOW: START opens the pause; the stick moves among three choices, and START takes one: go on, or leave the race with 1 or 2 as its
 *   end. The other nine values set the pause to their own number, but nothing chooses them. A race ends when all people
 *   are through the goal, one against a boss or a game when the first is. A demo ends after 0x349 frames or with
 *   START. The intro cuts to its snapshots and shots at the frames its tables give.
 * Entry: nothing. Exit: nothing.
 */
void RaceSceneRun(void) {
    Race *race;
    s32 pressed;
    s32 i;
    s32 done;
    s32 spare[8]; /* never used */

    race = SceneMemory();
    switch (race->mode) {
    default:
        pressed = 0;
        for (i = 0; i < race->human_count; i++) {
            pressed |= pads_pressed[i];
        }
        if (race->paused != PAUSE_NONE) {
            switch (race->paused) {
            case PAUSE_MENU:
                if (pressed & 0x20400) {
                    if (race->choice != 2) {
                        race->choice++;
                    } else {
                        race->choice = 0;
                    }
                    SoundOnceFullLowEcho(0x2B);
                }
                if (pressed & 0x10800) {
                    if (race->choice == 0) {
                        race->choice = 2;
                    } else {
                        race->choice--;
                    }
                    SoundOnceFullLowEcho(0x2B);
                }
                if (pressed & BUTTON_START) {
                    switch (race->choice) {
                    case 0:
                        race->paused = PAUSE_NONE;
                        break;
                    case 1:
                        race_result = 1;
                    case 2:
                        ViewFade(0, 0xFF, 0x10);
                        SongFadeOut(0x3C);
                        SceneSetStep(RaceSceneTakeDown);
                        SoundOnceFullLowEcho(0x2E);
                        break;
                    case 3:
                        race->paused = 3;
                        break;
                    case 4:
                        race->paused = 4;
                        break;
                    case 5:
                        race->paused = 5;
                        break;
                    case 6:
                        race->paused = 6;
                        break;
                    case 7:
                        race->paused = 7;
                        break;
                    case 8:
                        race->paused = 8;
                        break;
                    case 9:
                        race->paused = 9;
                        break;
                    case 10:
                        race->paused = 10;
                        break;
                    case 11:
                        race->paused = 11;
                        break;
                    }
                }
                break;
            default:
                if (pads_pressed[0] & BUTTON_START) {
                    race->paused = PAUSE_NONE;
                }
                break;
            case PAUSE_12:
                if (race->message == -1) {
                    race->paused = PAUSE_NONE;
                    race->message = 0;
                }
                break;
            }
        } else {
            race->frame++;
            switch (race->mode) {
            case MODE_RACE:
                done = 0;
                for (i = 0; i < race->human_count; i++) {
                    if (race->players[i].rider_flags & REACHED_GOAL) {
                        done++;
                    }
                }
                if (race->human_count == done) {
                    race->timer = 0x3C;
                    SceneSetStep(PlainRaceEnd);
                    return;
                }
                break;
            case MODE_BOSS_7:
                if (race->players->rider_flags & REACHED_GOAL) {
                    SongFadeOut(0x3C);
                    race->timer = 0x1E;
                    SceneSetStep(BossRaceEndCourse7);
                    return;
                }
                break;
            case MODE_BOSS_3:
            case MODE_BOSS_11:
                if (race->players->rider_flags & REACHED_GOAL) {
                    SongFadeOut(0x3C);
                    race->timer = 0x1E;
                    SceneSetStep(BossRaceEndOthers);
                    return;
                }
                break;
            case MODE_VERSUS:
                done = 0;
                for (i = 0; i < race->human_count; i++) {
                    if (race->players[i].rider_flags & REACHED_GOAL) {
                        done++;
                    }
                }
                if (race->human_count == done) {
                    race->timer = 0x1E;
                    SongFadeOut(0x3C);
                    SceneSetStep(VersusRaceEnd);
                    return;
                }
                break;
            case MODE_LESSON:
                done = 0;
                for (i = 0; i < race->human_count; i++) {
                    if (race->players[i].rider_flags & REACHED_GOAL) {
                        done++;
                    }
                }
                if (race->human_count == done) {
                    race->timer = 0x1E;
                    SongFadeOut(0x3C);
                    SceneSetStep(LessonRaceEnd);
                    return;
                }
                break;
            case MODE_COINS:
                if (race->players->rider_flags & REACHED_GOAL) {
                    if (race->lost != 0) {
                        race->over = 1;
                    }
                    race->timer = 0x3C;
                    SongFadeOut(0x3C);
                    SceneSetStep(CoinGameEnd);
                    return;
                }
                break;
            case MODE_SHOTS:
                if (race->players->rider_flags & REACHED_GOAL) {
                    if (race->lost != 0) {
                        race->over = 1;
                    }
                    race->timer = 0x3C;
                    SongFadeOut(0x3C);
                    SceneSetStep(ShootingGameEnd);
                    return;
                }
                break;
            case MODE_TRICKS:
                if (race->players->rider_flags & REACHED_GOAL) {
                    if (race->lost != 0) {
                        race->over = 1;
                    }
                    race->timer = 0x3C;
                    SongFadeOut(0x3C);
                    SceneSetStep(TrickGameEnd);
                    return;
                }
                break;
            }
            if (pressed & BUTTON_START) {
                race->choice = 0;
                race->paused = race->paused == PAUSE_NONE;
                SoundOnceFullLowEcho(0x2B);
                RumbleStopAll();
            }
            if (race->message == 1) {
                race->paused = PAUSE_12;
                race->choice = 0;
            }
        }
        break;
    case MODE_DEMO:
        race->frame++;
        if (race->frame >= 0x349) {
            race_result = 1;
            ViewFade(0, 0xFF, 0x10);
            SongFadeOut(0x3C);
            SceneSetStep(RaceSceneTakeDown);
        } else if (pads_pressed[0] & BUTTON_START) {
            race_result = 2;
            ViewFade(0, 0xFF, 0x10);
            SongFadeOut(0x3C);
            SceneSetStep(RaceSceneTakeDown);
        }
        break;
    case MODE_INTRO:
        if (race->paused == PAUSE_NONE) {
            if (race->frame == 0) {
                ViewFade(0, 0, 8);
            }
            race->frame++;
        }
        race->waiting = 0;
        switch (race->demo) {
        case 0:
        case 1:
            if (intro_snapshot_cuts[race->snapshot].frame == race->frame) {
                RaceSceneTakeSnapshot();
                race->snapshot++;
            }
            if (intro_shot_cuts[race->shot].frame == race->frame) {
                TaskEndKindId(0, 2);
                if (intro_shot_cuts[race->shot].shot >= 0) {
                    DemoShotMake(intro_shot_cuts[race->shot].shot);
                }
                race->shot++;
            }
            switch (race->demo_ends) {
            case 0:
                if (race->frame >= 0x39E) {
                    race_result = 2;
                    ViewSetFadeColour(0, 0xFF, 0xFF, 0xFF);
                    ViewFade(0, 0xFF, 0x10);
                    SongFadeOut(0x20);
                    SceneSetStep(RaceSceneTakeDown);
                } else if (pads_pressed[0] & BUTTON_START) {
                    race_result = 2;
                    ViewSetFadeColour(0, 0, 0, 0);
                    ViewFade(0, 0xFF, 0x10);
                    SongFadeOut(0x20);
                    race->demo_ends++;
                }
                break;
            case 1:
                if (ViewFadeLeft(0) == 0) {
                    SceneSetStep(RaceSceneTakeDown);
                }
                break;
            }
            break;
        case 2:
        case 3:
            break;
        }
        break;
    }
}

/*
 * @routine 8003FA78 BossRaceEndCourse7
 * WHAT IT DOES: Ends the race against the boss of course 7.
 * HOW: Won when the player was first through the goal: 3 as the race's end and the music for it, else 4.
 * Entry: nothing. Exit: nothing.
 */
void BossRaceEndCourse7(void) {
    Race *race;

    race = SceneMemory();
    if (--race->timer == 0) {
        if (race->players->rank == 0) {
            race_result = 3;
            SongPlay(8);
        } else {
            race_result = 4;
            SongPlay(9);
        }
        race->timer = 0x96;
        race->over = 1;
        SceneSetStep(BossRaceLeave);
    }
}

/*
 * @routine 8003FB00 BossRaceEndOthers
 * WHAT IT DOES: Ends the race against the bosses of courses 3 and 11.
 * HOW: As BossRaceEndCourse7, but won when the boss is beaten (0x100000 in its state).
 * Entry: nothing. Exit: nothing.
 */
void BossRaceEndOthers(void) {
    Race *race;

    race = SceneMemory();
    if (--race->timer == 0) {
        if (race->players[1].rider_flags & 0x100000) {
            race_result = 3;
            SongPlay(8);
        } else {
            race_result = 4;
            SongPlay(9);
        }
        race->timer = 0x96;
        race->over = 1;
        SceneSetStep(BossRaceLeave);
    }
}

/*
 * @routine 8003FB90 BossRaceLeave
 * WHAT IT DOES: Leaves a race against a boss after a while.
 * HOW: Counts the timer down, then fades the screen and the music out and goes on with RaceSceneTakeDown.
 * Entry: nothing. Exit: nothing.
 */
void BossRaceLeave(void) {
    Race *race;

    race = SceneMemory();
    if (--race->timer == 0) {
        ViewFade(0, 0xFF, 0x10);
        SongFadeOut(0x3C);
        SceneSetStep(RaceSceneTakeDown);
    }
}

/*
 * @routine 8003FBE0 CoinGameEnd
 * WHAT IT DOES: Ends the game of course 12.
 * HOW: Won unless lost is set: 5 as the race's end, or 9 when in_time is set too, the music for it and 5000 of money. Else 6.
 * Entry: nothing. Exit: nothing.
 */
void CoinGameEnd(void) {
    Race *race;

    race = SceneMemory();
    if (race->timer == 0) {
        race->timer = 0xB4;
        if (race->lost == 0) {
            TaskEndKindId(0, 1);
            race_result = 5;
            if (race->in_time != 0) {
                race_result = 9;
            }
            SongPlay(8);
            UnfoldingSignMake(0x78);
            FallingPictureMakerMake(0, 0);
            race->over = 1;
            TaskStart(GoalClockInit, 1, 0, 0xE6);
            PlayerMoneyAdd(5000);
            SceneSetStep(CoinGameShowResults);
        } else {
            race_result = 6;
            SongPlay(9);
            race->over = 1;
            SceneSetStep(CoinGameLeaveLost);
        }
    } else {
        race->timer--;
    }
}

/*
 * @routine 8003FCD8 CoinGameShowResults
 * WHAT IT DOES: Shows the results of the game of course 12 after a while.
 * HOW: Counts the timer down, then makes the task that shows them and starts the music for it.
 * Entry: nothing. Exit: nothing.
 */
void CoinGameShowResults(void) {
    Race *race;

    race = SceneMemory();
    if (--race->timer == 0) {
        race->results = 1;
        TaskStart(BonusPanelInit, 1, 0, 0xE6);
        SongPlay(0xA);
        SceneSetStep(CoinGameLeave);
    }
}

/*
 * @routine 8003FD3C CoinGameLeave
 * WHAT IT DOES: Leaves the results of the game of course 12 when A is pressed.
 * HOW: Fades the screen and the music out and goes on with RaceSceneTakeDown.
 * Entry: nothing. Exit: nothing.
 */
void CoinGameLeave(void) {
    if (pads_pressed[0] & BUTTON_A) {
        ViewFade(0, 0xFF, 0x10);
        SongFadeOut(0x3C);
        SceneSetStep(RaceSceneTakeDown);
    }
}

/*
 * @routine 8003FD84 CoinGameLeaveLost
 * WHAT IT DOES: Leaves the game of course 12 when it is lost after a while.
 * HOW: Counts the timer down, then fades the screen and the music out and goes on with RaceSceneTakeDown.
 * Entry: nothing. Exit: nothing.
 */
void CoinGameLeaveLost(void) {
    Race *race;

    race = SceneMemory();
    if (--race->timer == 0) {
        ViewFade(0, 0xFF, 0x10);
        SongFadeOut(0x3C);
        SceneSetStep(RaceSceneTakeDown);
    }
}

/*
 * @routine 8003FDD4 ShootingGameEnd
 * WHAT IT DOES: Ends the game of shooting the targets.
 * HOW: Waits until no shot is in the air any more (all 30 tasks of kind 4 are free). The prize is 300 for each target. All 20
 *   win: 5 and 10000 more, or 7 and 20000 more when weapon_shots is 10. Fewer give 6, and so does lost, without a prize.
 * Entry: nothing. Exit: nothing.
 */
void ShootingGameEnd(void) {
    Race *race;
    s32 prize;

    race = SceneMemory();
    if (race->timer == 0) {
        if (TaskRoom(4) == 0x1E) {
            if (race->lost == 0) {
                TaskEndKindId(0, 1);
                HitCountMake(1);
                prize = race->targets_hit * 300;
                if (race->targets_hit == 20) {
                    race_result = 5;
                    SongPlay(8);
                    if (race->players->weapon_shots == 10) {
                        race_result = 7;
                        prize += 20000;
                    } else {
                        prize += 10000;
                    }
                    UnfoldingSignMake(0x78);
                    FallingPictureMakerMake(0, 0);
                } else {
                    race_result = 6;
                    SongPlay(9);
                }
                race->over = 1;
                PlayerMoneyAdd(prize);
                SceneSetStep(ShootingGameShowResults);
            } else {
                race_result = 6;
                SongPlay(9);
                race->over = 1;
                SceneSetStep(ShootingGameLeaveLost);
            }
            race->timer = 0xB4;
        }
    } else {
        race->timer--;
    }
}

/*
 * @routine 8003FF14 ShootingGameShowResults
 * WHAT IT DOES: Shows the results of the shooting game after a while.
 * HOW: Counts the timer down, then starts the music for it and makes the task that adds up the money.
 * Entry: nothing. Exit: nothing.
 */
void ShootingGameShowResults(void) {
    Race *race;

    race = SceneMemory();
    if (--race->timer == 0) {
        race->results = 1;
        SongPlay(0xA);
        TaskStart(CoinsWonInit, 1, 0, 0xE6);
        SceneSetStep(ShootingGameLeave);
    }
}

/*
 * @routine 8003FF78 ShootingGameLeave
 * WHAT IT DOES: Leaves the results of the shooting game when A is pressed.
 * HOW: Fades the screen and the music out and goes on with RaceSceneTakeDown.
 * Entry: nothing. Exit: nothing.
 */
void ShootingGameLeave(void) {
    if (pads_pressed[0] & BUTTON_A) {
        ViewFade(0, 0xFF, 0x10);
        SongFadeOut(0x3C);
        SceneSetStep(RaceSceneTakeDown);
    }
}

/*
 * @routine 8003FFC0 ShootingGameLeaveLost
 * WHAT IT DOES: Leaves the shooting game when it is lost after a while.
 * HOW: Counts the timer down, then fades the screen and the music out and goes on with RaceSceneTakeDown.
 * Entry: nothing. Exit: nothing.
 */
void ShootingGameLeaveLost(void) {
    Race *race;

    race = SceneMemory();
    if (--race->timer == 0) {
        ViewFade(0, 0xFF, 0x10);
        SongFadeOut(0x3C);
        SceneSetStep(RaceSceneTakeDown);
    }
}

/*
 * @routine 80040010 TrickGameEnd
 * WHAT IT DOES: Ends the game of tricks.
 * HOW: The prize is 50 for each point. 300 points win: 5 and 5000 more; with 600 the race's end is 8. Fewer give 6, and so does lost, without a prize.
 * Entry: nothing. Exit: nothing.
 */
void TrickGameEnd(void) {
    Race *race;
    s32 prize;

    race = SceneMemory();
    if (race->timer == 0) {
        if (race->lost == 0) {
            TaskEndKindId(0, 1);
            TrickPointsMake(1);
            prize = race->players->points * 50;
            if (race->players->points >= 300) {
                race_result = 5;
                SongPlay(8);
                UnfoldingSignMake(0x78);
                FallingPictureMakerMake(0, 0);
                prize += 5000;
                if (race->players->points >= 600) {
                    race_result = 8;
                }
            } else {
                race_result = 6;
                SongPlay(9);
            }
            race->over = 1;
            PlayerMoneyAdd(prize);
            SceneSetStep(TrickGameShowResults);
        } else {
            race_result = 6;
            SongPlay(9);
            race->over = 1;
            SceneSetStep(TrickGameLeaveLost);
        }
        race->timer = 0xB4;
    } else {
        race->timer--;
    }
}

/*
 * @routine 8004013C TrickGameShowResults
 * WHAT IT DOES: Shows the results of the game of tricks after a while.
 * HOW: Counts the timer down, then starts the music for it and makes the task that adds up the money.
 * Entry: nothing. Exit: nothing.
 */
void TrickGameShowResults(void) {
    Race *race;

    race = SceneMemory();
    if (--race->timer == 0) {
        race->results = 1;
        SongPlay(0xA);
        TaskStart(CoinsWonInit, 1, 0, 0xE6);
        SceneSetStep(TrickGameLeave);
    }
}

/*
 * @routine 800401A0 TrickGameLeave
 * WHAT IT DOES: Leaves the results of the game of tricks when A is pressed.
 * HOW: Fades the screen and the music out and goes on with RaceSceneTakeDown.
 * Entry: nothing. Exit: nothing.
 */
void TrickGameLeave(void) {
    if (pads_pressed[0] & BUTTON_A) {
        ViewFade(0, 0xFF, 0x10);
        SongFadeOut(0x3C);
        SceneSetStep(RaceSceneTakeDown);
    }
}

/*
 * @routine 800401E8 TrickGameLeaveLost
 * WHAT IT DOES: Leaves the game of tricks when it is lost after a while.
 * HOW: Counts the timer down, then fades the screen and the music out and goes on with RaceSceneTakeDown.
 * Entry: nothing. Exit: nothing.
 */
void TrickGameLeaveLost(void) {
    Race *race;

    race = SceneMemory();
    if (--race->timer == 0) {
        ViewFade(0, 0xFF, 0x10);
        SongFadeOut(0x3C);
        SceneSetStep(RaceSceneTakeDown);
    }
}

/*
 * @routine 80040238 PlainRaceEnd
 * WHAT IT DOES: Ends an ordinary race.
 * HOW: Waits, then makes the task that shows the places. The first place gives 3 as the race's end and the music of the winner, the others 4.
 * Entry: nothing. Exit: nothing.
 */
void PlainRaceEnd(void) {
    Race *race;

    race = SceneMemory();
    if (race->timer == 0) {
        TaskStart(GoalPlaceInit, 1, 0, 0xE6);
        race->timer = 0xB4;
        if (race->players->rank == 0) {
            race_result = 3;
            SongPlay(8);
            FallingPictureMakerMake(0, 0);
            UnfoldingSignMake(0x78);
        } else {
            race_result = 4;
            SongPlay(9);
        }
        TaskEndKindId(0, 1);
        race->over = 1;
        SceneSetStep(PlainRacePayPrize);
    } else {
        race->timer--;
    }
}

/*
 * @routine 80040304 PlainRacePayPrize
 * WHAT IT DOES: Pays the player of an ordinary race and shows the results.
 * HOW: The coins picked up and the course's prize for the place; the fourth loses the coins.
 * Entry: nothing. Exit: nothing.
 */
void PlainRacePayPrize(void) {
    Race *race;

    race = SceneMemory();
    if (--race->timer == 0) {
        race->results = 1;
        switch (race->players->rank) {
        case 0:
            PlayerMoneyAdd(race->players->coins);
            PlayerMoneyAdd(first_prizes[race->course]);
            break;
        case 1:
            PlayerMoneyAdd(race->players->coins);
            PlayerMoneyAdd(second_prizes[race->course]);
            break;
        case 2:
            PlayerMoneyAdd(race->players->coins);
            PlayerMoneyAdd(third_prizes[race->course]);
            break;
        case 3:
            race->players->coins = 0;
            break;
        }
        TaskStart(CoinsWonInit, 1, 0, 0xE6);
        SongPlay(0xA);
        SceneSetStep(PlainRaceLeave);
    }
}

/*
 * @routine 80040420 PlainRaceLeave
 * WHAT IT DOES: Leaves the results of an ordinary race when A is pressed.
 * HOW: Fades the screen and the music out and goes on with RaceSceneTakeDown.
 * Entry: nothing. Exit: nothing.
 */
void PlainRaceLeave(void) {
    if (pads_pressed[0] & BUTTON_A) {
        ViewFade(0, 0xFF, 0x10);
        SongFadeOut(0x3C);
        SceneSetStep(RaceSceneTakeDown);
    }
}

/*
 * @routine 80040468 VersusRaceEnd
 * WHAT IT DOES: Ends a race between players.
 * HOW: Counts the timer down, then starts the music of the results.
 * Entry: nothing. Exit: nothing.
 */
void VersusRaceEnd(void) {
    Race *race;

    race = SceneMemory();
    if (--race->timer == 0) {
        SongPlay(0xA);
        SceneSetStep(VersusRaceLeave);
    }
}

/*
 * @routine 800404A8 VersusRaceLeave
 * WHAT IT DOES: Leaves the results of a race between players when one of the people presses A.
 * HOW: Looks at each controller; the first one fades the screen and the music out and goes on with RaceSceneTakeDown.
 * Entry: nothing. Exit: nothing.
 */
void VersusRaceLeave(void) {
    Race *race;
    s32 i;

    race = SceneMemory();
    for (i = 0; i < race->human_count; i++) {
        if (pads_pressed[i] & BUTTON_A) {
            ViewFade(0, 0xFF, 0x10);
            SongFadeOut(0x3C);
            SceneSetStep(RaceSceneTakeDown);
            break;
        }
    }
}

/*
 * @routine 80040528 LessonRaceEnd
 * WHAT IT DOES: Ends the race of course 15.
 * HOW: Counts the timer down; the first place gives 3 as the race's end, the others 4. Then starts the music of the results.
 * Entry: nothing. Exit: nothing.
 */
void LessonRaceEnd(void) {
    Race *race;

    race = SceneMemory();
    if (--race->timer == 0) {
        if (race->players->rank == 0) {
            race_result = 3;
        } else {
            race_result = 4;
        }
        SongPlay(0xA);
        SceneSetStep(LessonRaceLeave);
    }
}

/*
 * @routine 80040588 LessonRaceLeave
 * WHAT IT DOES: Leaves the results of the race of course 15 when one of the people presses A.
 * HOW: Looks at each controller; the first one fades the screen and the music out and goes on with RaceSceneTakeDown.
 * Entry: nothing. Exit: nothing.
 */
void LessonRaceLeave(void) {
    Race *race;
    s32 i;

    race = SceneMemory();
    for (i = 0; i < race->human_count; i++) {
        if (pads_pressed[i] & BUTTON_A) {
            ViewFade(0, 0xFF, 0x10);
            SongFadeOut(0x3C);
            SceneSetStep(RaceSceneTakeDown);
            break;
        }
    }
}

/*
 * @routine 80040608 RaceSceneTakeDown
 * WHAT IT DOES: Takes the race down once the screen is dark.
 * HOW: Ends its tasks, closes the views and the riders, and gives every block of memory back.
 * Entry: nothing. Exit: nothing.
 */
void RaceSceneTakeDown(void) {
    Race *race;
    s32 i;

    race = SceneMemory();
    if (ViewFadeLeft(0) == 0) {
        ViewClearColour(0, 0, 0, 0);
        TaskEndAll();
        for (i = 0; i < race->view_count; i++) {
            ViewRemove(&race->panels[i]);
        }
        for (i = 0; i < race->view_count; i++) {
            ViewRemove(&race->worlds[i]);
        }
        for (i = 0; i < race->view_count; i++) {
            ViewRemove(&race->skies[i]);
        }
        for (i = 0; i < race->rider_count; i++) {
            RiderFilesFree(&race->players[i]);
        }
        ViewRemove(race->screen);
        BlockFree(race->players);
        BlockFree(race->screen);
        BlockFree(race->panels);
        BlockFree(race->worlds);
        BlockFree(race->skies);
        BlockFree(race->ground[0]);
        BlockFree(race->course_things_pictures);
        BlockFree(race->common_shapes);
        BlockFree(race->common_pictures);
        BlockFree(race->places_file);
        BlockFree(race->snapshots);
        PictureRateSet(0);
        MusicStopSounds(0x14);
        SceneEnd(RaceSceneTellResult);
        reset_seen = 1;
        RumbleStopAll();
    }
}

/*
 * @routine 800407B4 RaceSceneTellResult
 * WHAT IT DOES: Tells the scene that made the race how it ended.
 * HOW: Called when the race's memory is free again.
 * Entry: nothing. Exit: nothing.
 */
void RaceSceneTellResult(void) {
    SceneSetResult(race_result);
}
