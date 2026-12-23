/* The race's scene: how it is set up, its flow from the start to the goal and
 * the results, the pause, the demos, and its end. The scene moves nothing that is seen: its
 * routines count and decide on whole steps and do nothing in the ticks between. */
#include "panels.h"

/* when the intro cuts to the next snapshot of its riders, and to the next shot */
typedef struct SnapshotCut {
    u16 frame;
    u16 snapshot;
} SnapshotCut;

typedef struct ShotCut {
    u16 frame;
    s16 shot;       /* below 0: none, the riders' own cameras */
} ShotCut;

enum { COURSE_INTRO = 0xB, RIDER_KINDS = 6 };
enum { BUTTON_A = 0x8000, BUTTON_START = 0x1000 };
enum { STICK_OR_DOWN = 0x20400, STICK_OR_UP = 0x10800 };
enum { BOSS_BEATEN = 0x100000 }; /* in rider_flags */
enum { INTRO_CUT_RIDERS = 4 };

extern u8 course_opponents[][4];                 /* who rides against the player on a course */
extern u8 course_opponent_dress[];
extern u8 course_opponent_boards[][RIDER_KINDS][4];    /* a course's computer riders: the board, its colour, the skill against one and against more */
extern u8 boss_race_boards[];
extern s32 first_prizes[], second_prizes[], third_prizes[]; /* the money for the first, second and third place on a course */
extern u8 board_ranks[];
extern LightSource intro_light[1];
extern u8 intro_shade[];
extern SnapshotCut intro_snapshot_cuts[];
extern ShotCut intro_shot_cuts[];
extern u8 race_result;   /* how the race ended, for the scene that made it */
extern u8 reset_seen;
extern s32 pads_pressed[]; /* the buttons just pressed, for each controller */
extern Scene scene_list;  /* its next is the first scene */

static const Race *race_now;    /* the race that is on, or NULL */
static u8 race_asked;           /* how the pause menu wants it ended: RACE_AGAIN or RACE_GIVEN_UP; else 0 */

/*
 * @routine 8003D560 RaceSceneInit
 * WHAT IT DOES: Sets up a race: the course, the mode, the laps, who rides and on what.
 * HOW: Puts the race's own variables and the course's back to their first values. What the menus chose gives the mode: a story
 *   race, whose course may have a game of its own, a race between players, a demo or the intro. Every rider not chosen by a player comes from the course's table; one
 *   that is there twice is changed for a rider not yet taken, by chance. In a race between players the computer riders get
 *   boards as good as the best one of the players.
 * Entry: nothing. Exit: nothing.
 */
void RaceSceneInit(void) {
    Race *race;
    u8 taken[12];
    u8 unused[0x10];
    s32 i;
    s32 j;
    u8 count;
    u8 best;

    OverlayEnter(OVERLAY_RACE);
    NetRaceSeed();
    SceneSetMark(0x37);
    race = SceneGetMemory(sizeof(Race));
    memset(race, 0, sizeof(Race));
    race_now = race;
    race_asked = 0;
    race_result = RACE_GIVEN_UP;
    race->goal_rank = 0x7F;
    race->waiting = 2;
    race->no_coins = 0;
    race->no_boxes = 0;
    race->places_left = 0x7FFF;
    switch (session->mode) {
    case PLAY_STORY:
        race->course = session->course;
        race->last_lap = session->laps - 1;
        race->again = session->again;
        switch (race->course) {
        default:
            race->view_count = session->players;
            race->human_count = session->players;
            race->rider_count = 4;
            if (race->again != 0) {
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
    case PLAY_BATTLE:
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
    case PLAY_DEMO:
        TickRateSet(1); /* it was recorded at one tick a step */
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
    case PLAY_FIRST_DEMO:
        TickRateSet(1);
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
            race->snapshots = LoadPacked(FILE_INTRO_CUTS);
            break;
        }
        break;
    }
    OverlayEnter(OverlayOfCourse(race->course));
    race->sharers = NetRaceOn() ? 1 : race->human_count;
    race->views_shown = NetRaceOn() ? 1 : race->view_count;
    race->screen = TaskGetBlock(sizeof(View));
    race->panels = TaskGetBlock(race->view_count * sizeof(View));
    race->worlds = TaskGetBlock(race->view_count * sizeof(View));
    race->skies = TaskGetBlock(race->view_count * sizeof(View));
    race->riders = TaskGetBlock(race->rider_count * sizeof(Player));
    for (i = 0; i < race->rider_count; i++) {
        memset(&race->riders[i], 0, sizeof(Player));
        race->riders[i].rider_number = i;
        race->order[i] = i;
    }
    for (i = 0; i < 12; i++) {
        taken[i] = 0;
    }
    if (race->mode < MODE_LESSON) {
        for (i = 0; i < race->human_count; i++) {
            race->riders[i].body_kind = session->riders[i];
            race->riders[i].body_dress = session->colors[i];
            race->riders[i].board = session->boards[i];
            race->riders[i].board_colour = session->board_levels[i];
        }
    }
    for (i = race->human_count; i < race->rider_count; i++) {
        race->riders[i].body_kind = course_opponents[race->course][i];
        race->riders[i].body_dress = course_opponent_dress[race->course];
        race->riders[i].by_computer = 1;
        race->riders[i].is_computer = 1;
    }
    switch (session->mode) {
    case PLAY_STORY:
        switch (race->course) {
        case 7:
            race->riders[1].boss = KIND_BOSS_7;
            race->riders[1].body_kind = 9;
            break;
        case 3:
            race->riders[1].boss = KIND_BOSS_3;
            race->riders[1].body_kind = 10;
            break;
        case 11:
            race->riders[1].boss = KIND_BOSS_11;
            race->riders[1].body_kind = 11;
            break;
        case 15:
            race->riders[0].body_kind = 0;
            race->riders[0].body_dress = 0;
            race->riders[0].board = 0;
            race->riders[0].board_colour = 0;
            break;
        }
        break;
    case PLAY_BATTLE:
        break;
    case PLAY_DEMO:
        switch (race->demo) {
        case 0:
            race->riders[0].body_kind = 0;
            race->riders[0].body_dress = 0;
            race->riders[0].board = 0;
            race->riders[0].board_colour = 0;
            race->riders[0].input_kind = INPUT_REPLAY;
            race->riders[0].replay_number = 0;
            break;
        case 1:
            for (i = 0; i < 2; i++) {
                race->riders[i].body_kind = i;
                race->riders[i].body_dress = 1;
                race->riders[i].board = 0;
                race->riders[i].board_colour = i;
                race->riders[i].input_kind = INPUT_REPLAY;
                race->riders[i].replay_number = i + 1;
            }
            break;
        case 2:
            for (i = 0; i < 4; i++) {
                race->riders[i].body_kind = i;
                race->riders[i].body_dress = 1;
                race->riders[i].board = 0;
                race->riders[i].board_colour = i;
                race->riders[i].input_kind = INPUT_REPLAY;
                race->riders[i].replay_number = i + 3;
            }
            break;
        }
        break;
    case PLAY_FIRST_DEMO:
        race->riders[0].body_kind = 0;
        race->riders[1].body_kind = 3;
        race->riders[2].body_kind = 5;
        race->riders[3].body_kind = 2;
        for (i = 0; i < 4; i++) {
            race->riders[i].body_dress = 0;
            race->riders[i].board = 0;
            race->riders[i].board_colour = i;
            race->riders[i].replay_number = i + 7;
            if (race->demo == 3) {
                race->riders[i].input_kind = INPUT_RECORD;
            } else {
                race->riders[i].input_kind = INPUT_REPLAY;
            }
        }
        break;
    }
    for (i = 0; i < race->rider_count; i++) {
        taken[race->riders[i].body_kind]++;
    }
    for (i = race->human_count; i < race->rider_count; i++) {
        if (taken[race->riders[i].body_kind] >= 2) {
            taken[race->riders[i].body_kind]--;
            count = 0;
            for (j = 0; j < RIDER_KINDS; j++) {
                if (taken[j] == 0) {
                    unused[count] = j;
                    count++;
                }
            }
            race->riders[i].body_kind = unused[RandomNext() % count];
            taken[race->riders[i].body_kind]++;
        }
    }
    for (i = race->human_count; i < race->rider_count; i++) {
        if (race->riders[i].body_kind < RIDER_KINDS) {
            race->riders[i].board = course_opponent_boards[race->course][race->riders[i].body_kind][0];
            race->riders[i].board_colour = course_opponent_boards[race->course][race->riders[i].body_kind][1];
            if (race->human_count == 1) {
                race->riders[i].use_odds_row = course_opponent_boards[race->course][race->riders[i].body_kind][2];
            } else {
                race->riders[i].use_odds_row = course_opponent_boards[race->course][race->riders[i].body_kind][3];
            }
            if (race->again != 0) {
                race->riders[i].board = 2;
                if (i == 1) {
                    race->riders[1].board = boss_race_boards[race->course];
                }
            }
        } else {
            race->riders[i].board = 0xD;
            race->riders[i].board_colour = 5;
            race->riders[i].use_odds_row = 7;
            if (race->mode == MODE_VERSUS) {
                race->riders[i].use_odds_row = 5;
            }
            if (race->riders[i].body_kind != 6) {
                race->riders[i].board = 9;
                if (race->mode == MODE_VERSUS) {
                    race->riders[i].use_odds_row = 5;
                } else {
                    race->riders[i].use_odds_row = 0;
                    race->riders[i].board = 1;
                }
            }
        }
        if (race->again != 0) {
            race->riders[i].use_odds_row = 7;
        }
    }
    if (race->mode == MODE_VERSUS) {
        best = 0;
        for (i = 0; i < race->human_count; i++) {
            if (best < board_ranks[race->riders[i].board]) {
                best = board_ranks[race->riders[i].board];
            }
        }
        for (i = race->human_count; i < race->rider_count; i++) {
            if (race->riders[i].board >= 9) {
                if (best == 4) {
                    race->riders[i].board = 0x10;
                }
                if (best == 5) {
                    race->riders[i].board = 0x11;
                }
            } else if (best < 3) {
                race->riders[i].board = best + race->riders[i].board / 3 * 3;
            } else {
                if (best == 3) {
                    race->riders[i].board = 9;
                }
                if (best == 4) {
                    race->riders[i].board = 0x10;
                }
                if (best == 5) {
                    race->riders[i].board = 0x11;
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
    ViewFade(NULL, 0xFF, 0);
    SceneRunStep(RaceSceneMakeViews);
}

/* Gives a person's three views their part of the screen: one of so many columns and rows. What
 * lies at an edge of the console's screen reaches the window's; one dot is left free in the middle. */
static void PlayerViewsPlace(Race *race, s32 number, s32 column, s32 columns, s32 row, s32 rows) {
    s16 x;
    s16 y;
    s16 left;
    s16 top;
    s16 right;
    s16 bottom;
    f32 far;

    x = 0;
    left = -0xA0;
    right = 0xA0;
    if (columns == 2) {
        x = column == 0 ? -0x50 : 0x50;
        left = column == 0 ? -0x50 : -0x4F;
        right = column == 0 ? 0x4F : 0x50;
    }
    y = 0;
    top = -0x78;
    bottom = 0x78;
    if (rows == 2) {
        y = row == 0 ? -0x3C : 0x3C;
        top = row == 0 ? -0x3C : -0x3B;
        bottom = row == 0 ? 0x3B : 0x3C;
    }
#ifdef CONSOLE_VIEWS
    /* the console's halves and quarters, with their border: only to compare the port with the original (tools/box/lockstep.py) */
    if (columns == 2) {
        x = column == 0 ? -0x49 : 0x49;
        left = -0x48;
        right = 0x48;
    }
    if (rows == 2) {
        y = row == 0 ? -0x35 : 0x35;
        top = -0x34;
        bottom = 0x34;
    }
#endif
    ViewSetPlace(&race->skies[number], x, y, left, top, right, bottom);
    ViewSetPlace(&race->worlds[number], 0, 0, left, top, right, bottom);
    ViewSetPlace(&race->panels[number], 0, 0, left, top, right, bottom);
    if (rows == 2) {
        ViewSetScale(&race->worlds[number], 1.0f / columns, 0.5f);
        ViewSetScale(&race->skies[number], 1.0f / columns, 0.5f);
    }
    far = race->views_shown == 1 ? 3800.0f : 3000.0f;
    if (race->course == COURSE_INTRO) {
        far = 2000.0f;
    }
    ViewSetLens(&race->worlds[number], 70.0f, 1.3333334f * rows / columns, 20.0f, far);
    ViewSetLens(&race->skies[number], 70.0f, 1.3333334f * rows / columns, 20.0f, 10000.0f);
    race->worlds[number].goes_near = 1;
    race->skies[number].goes_near = 1;
}

/*
 * @routine 8003E4F0 RaceSceneMakeViews
 * WHAT IT DOES: Makes the race's views and divides the screen among the people playing.
 * HOW: Each has three, one drawn over the other: the sky, the course, the display. Two players have halves, three and four quarters,
 *   the first two at the left. They fill the screen; the console left a border round quarters and halves.
 *   Over a network each machine has the views of all, for the game goes by some of what they do, every one as large
 *   as the window, and draws only those of its own player. The course's record gives the light and the haze.
 * Entry: nothing. Exit: nothing.
 */
void RaceSceneMakeViews(void) {
    Race *race;
    const CourseFacts *course;
    s32 i;

    race = SceneMemory();
    course = CourseFactsFind(race->course);
    SoundSetReach(0x60, 0x1400);
    ViewAdd(race->screen, NULL, VIEW_SCREEN, 0x1E, 0);
    ViewSetPlace(race->screen, 0, 0, -0xA0, -0x78, 0xA0, 0x78);
    for (i = 0; i < race->view_count; i++) {
        ViewAdd(&race->skies[i], NULL, i + VIEW_SKIES, 5, 1);
        ViewAdd(&race->worlds[i], &race->skies[i], i + VIEW_WORLDS, 0xA, 1);
        ViewAdd(&race->panels[i], &race->worlds[i], i + VIEW_PANELS, 0x14, 0);
        ViewSetGroup(&race->worlds[i], i + VIEW_GROUP);
        ViewSetGroup(&race->skies[i], i + VIEW_GROUP);
        if (race->mode == MODE_INTRO) {
            ViewGroupSetLights(i + VIEW_GROUP, 1, intro_light, intro_shade);
        } else {
            ViewGroupSetLights(i + VIEW_GROUP, 1, &course->light, course->shade);
        }
        ViewGroupSetFog(i + VIEW_GROUP, race->course == COURSE_INTRO ? 0x384 : 0x3E3, 0x3E7, course->fog_red, course->fog_green,
                        course->fog_blue);
        if (NetRaceOn()) {
            PlayerViewsPlace(race, i, 0, 1, 0, 1);
            race->skies[i].hidden = race->worlds[i].hidden = race->panels[i].hidden = i != NetMe();
        } else if (race->view_count < 3) {
            PlayerViewsPlace(race, i, 0, 1, i, race->view_count);
        } else {
            PlayerViewsPlace(race, i, i >> 1, 2, i & 1, 2);
        }
    }
    SceneRunStep(RaceSceneLoadGround);
}

/*
 * @routine 8003EDA0 RaceSceneLoadGround
 * WHAT IT DOES: Loads the course's ground.
 * HOW: Asks for the file and the one with the corners, and goes on in the same tick; the scene waits a step for them.
 * Entry: nothing. Exit: nothing.
 */
void RaceSceneLoadGround(void) {
    Race *race;

    race = SceneMemory();
    race->ground.file = CourseLoadFirstFile(race->course);
    race->corners_file = LoadPacked(FILE_RACE_CORNERS);
    SceneRunStep(RaceSceneFindGround);
}

/*
 * @routine 8003EDF8 RaceSceneFindGround
 * WHAT IT DOES: Finds the parts of the files just loaded.
 * HOW: The corners and the spots are taken out of their file; nobody writes in them.
 * Entry: nothing. Exit: nothing.
 */
void RaceSceneFindGround(void) {
    Race *race;

    race = SceneMemory();
    GroundInit(&race->ground);
    race->corners = (Vtx *)race->corners_file->corners;
    race->spots = (Vec3i *)race->corners_file->spots;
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
        RiderFilesLoad(&race->riders[i]);
    }
    race->panel_sheet = LoadPacked(FILE_COURSE_PANEL_SPRITES);
    race->things_shapes = CommonLoadPlainFile();
    race->things_pictures = CommonLoadPackedFile();
    SceneRunStep(RaceSceneMakeTasks);
}

/*
 * @routine 8003EEEC RaceSceneMakeTasks
 * WHAT IT DOES: Makes the race's tasks: the riders, what stands on the course, the display.
 * HOW: The practice course has one more, for its lessons; a demo has a line of text too.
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
        PushStartMake(0, 0x28, 0, 0, VIEW_SCREEN, 6);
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

    if (!TickWhole()) {
        return;
    }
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
            ViewFade(NULL, 0, 0x10);
        } else {
            race->timer = 0;
        }
        ViewKeepColour(NULL);
        SceneSetStep(RaceSceneMakeSignals);
    }
}

/*
 * WHAT IT DOES: Ends a race over the network that cannot go on: the host is gone or has quit it, or the machines do
 *   not agree any more.
 * Entry: nothing. Exit: 1 when it does; the race is then on its way out.
 */
static s32 RaceBrokenOff(void) {
    if (!NetRaceBroken()) {
        return FALSE;
    }
    race_result = RACE_GIVEN_UP;
    ViewFade(NULL, 0xFF, 0x10);
    SongFadeOut(0x3C);
    SceneSetStep(RaceSceneTakeDown);
    return TRUE;
}

/*
 * WHAT IT DOES: Ends a race that is broken off, or that the pause menu was told to leave or to begin again.
 * HOW: As the cartridge's own pause window does it (RaceSceneRun).
 * Entry: nothing. Exit: 1 when it does; the race is then on its way out.
 */
static s32 RaceAskedOut(void) {
    if (RaceBrokenOff()) {
        return TRUE;
    }
    if (race_asked == 0) {
        return FALSE;
    }
    race_result = race_asked;
    race_asked = 0;
    ViewFade(NULL, 0xFF, 0x10);
    SongFadeOut(0x3C);
    SceneSetStep(RaceSceneTakeDown);
    return TRUE;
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

    if (!TickWhole()) {
        return;
    }
    race = SceneMemory();
    if (RaceAskedOut()) {
        return;
    }
    if (race->timer == 0) {
        if (race->waiting == 1) {
            race->waiting = 0;
            if (race->mode < MODE_DEMO) {
                for (i = 0; i < race->human_count; i++) {
                    StartSignalMake(&race->riders[i]);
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
    const CourseFacts *course;

    if (!TickWhole()) {
        return;
    }
    race = SceneMemory();
    if (RaceAskedOut()) {
        return;
    }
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
 * HOW: A snapshot has the four riders' records; all from place on is copied, but for the two pointers among it.
 * Entry: nothing. Exit: nothing.
 */
void RaceSceneTakeSnapshot(void) {
    Race *race;
    Player *rider;
    const Player *from;
    HitTarget target;
    s32 i;

    race = SceneMemory();
    from = &race->snapshots->riders[intro_snapshot_cuts[race->snapshot].snapshot * INTRO_CUT_RIDERS];
    for (i = 0; i < INTRO_CUT_RIDERS; i++) {
        rider = &race->riders[i];
        target = rider->target;
        memcpy(&rider->place, &from[i].place, sizeof(Player) - offsetof(Player, place));
        rider->target.next = target.next;
        rider->target.at = target.at;
        DrawCutRange(rider, sizeof(Player));
    }
}

/* Whether all people are through the goal. One who has left a race over the network is not waited for. */
static s32 AllInGoal(const Race *race) {
    s32 i;

    for (i = 0; i < race->human_count; i++) {
        if (!(race->riders[i].rider_flags & REACHED_GOAL) && race->riders[i].is_computer == 0) {
            return FALSE;
        }
    }
    return TRUE;
}

/*
 * WHAT IT DOES: Tells whether a race goes on now.
 * Entry: nothing. Exit: 1 or 0.
 */
s32 RaceGoes(void) {
    return race_now != NULL;
}

/*
 * WHAT IT DOES: Forgets the race that was on, when all scenes are dropped at once.
 */
void RaceForget(void) {
    race_now = NULL;
    race_asked = 0;
}

/*
 * WHAT IT DOES: Tells whether the race that is on can be left: from the first look at the course to the goal.
 * HOW: By the step of its scene. The demos and the intro have a button of their own.
 * Entry: nothing. Exit: 1 or 0.
 */
s32 RaceMayLeave(void) {
    const Scene *scene;

    if (race_now == NULL || race_now->mode >= MODE_DEMO) {
        return FALSE;
    }
    for (scene = scene_list.next; scene != NULL; scene = scene->next) {
        if (scene->update == RaceSceneMakeSignals || scene->update == RaceSceneStart || scene->update == RaceSceneRun) {
            return TRUE;
        }
    }
    return FALSE;
}

/*
 * WHAT IT DOES: Has the race left, or begun again, with its next step.
 * HOW: One over the network the host ends for all, who are in the lobby again; anyone else leaves the network game,
 *   and the others race on. It cannot be begun anew.
 * Entry: 1 for the same race again. Exit: nothing.
 */
void RaceLeave(s32 again) {
    if (!RaceMayLeave()) {
        return;
    }
    if (NetRaceOn() && NetMe() != 0) {
        NetRaceLeave();
    } else if (NetRaceOn()) {
        NetRaceQuit();
    } else {
        race_asked = again ? RACE_AGAIN : RACE_GIVEN_UP;
    }
}

/*
 * WHAT IT DOES: Sums up the race as it stands, for the machines of a network to compare (system/net_play.c).
 * HOW: Of what decides how it goes on: where the riders are, how fast they are, what they have, and the race's own
 *   counts. Nothing that has to do with who looks on, and no address.
 * Entry: the sum so far. Exit: the sum.
 */
u32 RaceSum(u32 sum) {
    const Race *race;
    const Player *p;
    s32 i;

    race = race_now;
    if (race == NULL) {
        return sum;
    }
#define ADD(value) (sum = (sum ^ (u32)(value)) * 0x01000193)
    ADD(race->frame);
    ADD(race->timer);
    ADD(race->paused);
    ADD(race->waiting);
    for (i = 0; i < race->rider_count; i++) {
        p = &race->riders[i];
        ADD(race->order[i]);
        ADD(p->place.x);
        ADD(p->place.y);
        ADD(p->place.z);
        ADD(p->speed.x);
        ADD(p->speed.y);
        ADD(p->speed.z);
        ADD(p->turn);
        ADD(p->rider_flags);
        ADD(p->rider_state);
        ADD(p->lap);
        ADD(p->course_left);
        ADD(p->coins);
        ADD(p->item);
        ADD(p->weapon);
        ADD(p->weapon_shots);
    }
#undef ADD
    return sum;
}

/*
 * @routine 8003F368 RaceSceneRun
 * WHAT IT DOES: The race itself: the pause and its menu, and the wait for the end each mode has.
 * HOW: START opens the pause; the stick moves among three choices, and START takes one: go on, or leave the race with 1 or 2 as its
 *   end. A race ends when all people are through the goal, one against a boss or a game when the first is. A demo ends after
 *   0x349 steps or with START. The intro cuts to its snapshots and shots at the steps its tables give.
 * Entry: nothing. Exit: nothing.
 */
void RaceSceneRun(void) {
    Race *race;
    s32 pressed;
    s32 i;

    if (!TickWhole()) {
        return;
    }
    race = SceneMemory();
    if (RaceAskedOut()) {
        return;
    }
    switch (race->mode) {
    default:
        pressed = 0;
        for (i = 0; i < race->human_count; i++) {
            pressed |= pads_pressed[i];
        }
        if (race->paused != PAUSE_NONE) {
            switch (race->paused) {
            case PAUSE_MENU:
                if (pressed & STICK_OR_DOWN) {
                    if (race->choice != 2) {
                        race->choice++;
                    } else {
                        race->choice = 0;
                    }
                    SoundOnceFullLowEcho(0x2B);
                }
                if (pressed & STICK_OR_UP) {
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
                        race_result = RACE_AGAIN;
                        /* falls through */
                    case 2:
                        ViewFade(NULL, 0xFF, 0x10);
                        SongFadeOut(0x3C);
                        SceneSetStep(RaceSceneTakeDown);
                        SoundOnceFullLowEcho(0x2E);
                        break;
                    }
                }
                break;
            default:
                if (pads_pressed[0] & BUTTON_START) {
                    race->paused = PAUSE_NONE;
                }
                break;
            case PAUSE_MESSAGE:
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
                if (AllInGoal(race)) {
                    race->timer = 0x3C;
                    SceneSetStep(PlainRaceEnd);
                    return;
                }
                break;
            case MODE_BOSS_7:
                if (race->riders->rider_flags & REACHED_GOAL) {
                    SongFadeOut(0x3C);
                    race->timer = 0x1E;
                    SceneSetStep(BossRaceEndCourse7);
                    return;
                }
                break;
            case MODE_BOSS_3:
            case MODE_BOSS_11:
                if (race->riders->rider_flags & REACHED_GOAL) {
                    SongFadeOut(0x3C);
                    race->timer = 0x1E;
                    SceneSetStep(BossRaceEndOthers);
                    return;
                }
                break;
            case MODE_VERSUS:
                if (AllInGoal(race)) {
                    race->timer = 0x1E;
                    SongFadeOut(0x3C);
                    SceneSetStep(VersusRaceEnd);
                    return;
                }
                break;
            case MODE_LESSON:
                if (AllInGoal(race)) {
                    race->timer = 0x1E;
                    SongFadeOut(0x3C);
                    SceneSetStep(LessonRaceEnd);
                    return;
                }
                break;
            case MODE_COINS:
                if (race->riders->rider_flags & REACHED_GOAL) {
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
                if (race->riders->rider_flags & REACHED_GOAL) {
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
                if (race->riders->rider_flags & REACHED_GOAL) {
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
            if ((pressed & BUTTON_START) && MachineControlsShown()) {
                for (i = 0; !(pads_pressed[i] & BUTTON_START); i++) {
                }
                PauseMenuAsk(i);
            } else if (pressed & BUTTON_START) {
                race->choice = 0;
                race->paused = race->paused == PAUSE_NONE;
                SoundOnceFullLowEcho(0x2B);
                RumbleStopAll();
            }
            if (race->message == 1) {
                race->paused = PAUSE_MESSAGE;
                race->choice = 0;
            }
        }
        break;
    case MODE_DEMO:
        race->frame++;
        if (race->frame >= 0x349) {
            race_result = RACE_AGAIN;
            ViewFade(NULL, 0xFF, 0x10);
            SongFadeOut(0x3C);
            SceneSetStep(RaceSceneTakeDown);
        } else if (pads_pressed[0] & BUTTON_START) {
            race_result = RACE_GIVEN_UP;
            ViewFade(NULL, 0xFF, 0x10);
            SongFadeOut(0x3C);
            SceneSetStep(RaceSceneTakeDown);
        }
        break;
    case MODE_INTRO:
        if (race->paused == PAUSE_NONE) {
            if (race->frame == 0) {
                ViewFade(NULL, 0, 8);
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
                    race_result = RACE_GIVEN_UP;
                    ViewSetFadeColour(NULL, 0xFF, 0xFF, 0xFF);
                    ViewFade(NULL, 0xFF, 0x10);
                    SongFadeOut(0x20);
                    SceneSetStep(RaceSceneTakeDown);
                } else if (pads_pressed[0] & BUTTON_START) {
                    race_result = RACE_GIVEN_UP;
                    ViewSetFadeColour(NULL, 0, 0, 0);
                    ViewFade(NULL, 0xFF, 0x10);
                    SongFadeOut(0x20);
                    race->demo_ends++;
                }
                break;
            case 1:
                if (ViewFadeLeft(NULL) == 0) {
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
 * HOW: Won when the player was first through the goal: RACE_WON as the race's end and the music for it, else RACE_LOST.
 * Entry: nothing. Exit: nothing.
 */
void BossRaceEndCourse7(void) {
    Race *race;

    if (!TickWhole()) {
        return;
    }
    race = SceneMemory();
    if (--race->timer == 0) {
        if (race->riders->rank == 0) {
            race_result = RACE_WON;
            SongPlay(8);
        } else {
            race_result = RACE_LOST;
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
 * HOW: As BossRaceEndCourse7, but won when the boss is beaten (BOSS_BEATEN in its state).
 * Entry: nothing. Exit: nothing.
 */
void BossRaceEndOthers(void) {
    Race *race;

    if (!TickWhole()) {
        return;
    }
    race = SceneMemory();
    if (--race->timer == 0) {
        if (race->riders[1].rider_flags & BOSS_BEATEN) {
            race_result = RACE_WON;
            SongPlay(8);
        } else {
            race_result = RACE_LOST;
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

    if (!TickWhole()) {
        return;
    }
    race = SceneMemory();
    if (--race->timer == 0) {
        ViewFade(NULL, 0xFF, 0x10);
        SongFadeOut(0x3C);
        SceneSetStep(RaceSceneTakeDown);
    }
}

/*
 * @routine 8003FBE0 CoinGameEnd
 * WHAT IT DOES: Ends the game of course 12.
 * HOW: Won unless lost is set: GAME_WON as the race's end, or COINS_WON_WELL when in_time is set too, the music for it and 5000 of money. Else GAME_LOST.
 * Entry: nothing. Exit: nothing.
 */
void CoinGameEnd(void) {
    Race *race;

    if (!TickWhole()) {
        return;
    }
    race = SceneMemory();
    if (race->timer == 0) {
        race->timer = 0xB4;
        if (race->lost == 0) {
            TaskEndKindId(0, 1);
            race_result = GAME_WON;
            if (race->in_time != 0) {
                race_result = COINS_WON_WELL;
            }
            SongPlay(8);
            UnfoldingSignMake(0x78);
            FallingPictureMakerMake(0, 0);
            race->over = 1;
            TaskStart(GoalClockInit, 1, 0, 0xE6);
            PlayerMoneyAdd(5000);
            SceneSetStep(CoinGameShowResults);
        } else {
            race_result = GAME_LOST;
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

    if (!TickWhole()) {
        return;
    }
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
    if (!TickWhole()) {
        return;
    }
    if (pads_pressed[0] & BUTTON_A) {
        ViewFade(NULL, 0xFF, 0x10);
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

    if (!TickWhole()) {
        return;
    }
    race = SceneMemory();
    if (--race->timer == 0) {
        ViewFade(NULL, 0xFF, 0x10);
        SongFadeOut(0x3C);
        SceneSetStep(RaceSceneTakeDown);
    }
}

/*
 * @routine 8003FDD4 ShootingGameEnd
 * WHAT IT DOES: Ends the game of shooting the targets.
 * HOW: Waits until no shot is in the air any more (all 30 tasks of kind 4 are free). The prize is 300 for each target. All 20
 *   win: GAME_WON and 10000 more, or SHOTS_WON_WELL and 20000 more when weapon_shots is 10. Fewer give GAME_LOST, and so does lost, without a prize.
 * Entry: nothing. Exit: nothing.
 */
void ShootingGameEnd(void) {
    Race *race;
    s32 prize;

    if (!TickWhole()) {
        return;
    }
    race = SceneMemory();
    if (race->timer == 0) {
        if (TaskRoom(4) == 0x1E) {
            if (race->lost == 0) {
                TaskEndKindId(0, 1);
                HitCountMake(1);
                prize = race->targets_hit * 300;
                if (race->targets_hit == 20) {
                    race_result = GAME_WON;
                    SongPlay(8);
                    if (race->riders->weapon_shots == 10) {
                        race_result = SHOTS_WON_WELL;
                        prize += 20000;
                    } else {
                        prize += 10000;
                    }
                    UnfoldingSignMake(0x78);
                    FallingPictureMakerMake(0, 0);
                } else {
                    race_result = GAME_LOST;
                    SongPlay(9);
                }
                race->over = 1;
                PlayerMoneyAdd(prize);
                SceneSetStep(ShootingGameShowResults);
            } else {
                race_result = GAME_LOST;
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

    if (!TickWhole()) {
        return;
    }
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
    if (!TickWhole()) {
        return;
    }
    if (pads_pressed[0] & BUTTON_A) {
        ViewFade(NULL, 0xFF, 0x10);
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

    if (!TickWhole()) {
        return;
    }
    race = SceneMemory();
    if (--race->timer == 0) {
        ViewFade(NULL, 0xFF, 0x10);
        SongFadeOut(0x3C);
        SceneSetStep(RaceSceneTakeDown);
    }
}

/*
 * @routine 80040010 TrickGameEnd
 * WHAT IT DOES: Ends the game of tricks.
 * HOW: The prize is 50 for each point. 300 points win: GAME_WON and 5000 more; with 600 the end is TRICKS_WON_WELL. Fewer give GAME_LOST, and so does lost, without a prize.
 * Entry: nothing. Exit: nothing.
 */
void TrickGameEnd(void) {
    Race *race;
    s32 prize;

    if (!TickWhole()) {
        return;
    }
    race = SceneMemory();
    if (race->timer == 0) {
        if (race->lost == 0) {
            TaskEndKindId(0, 1);
            TrickPointsMake(1);
            prize = race->riders->points * 50;
            if (race->riders->points >= 300) {
                race_result = GAME_WON;
                SongPlay(8);
                UnfoldingSignMake(0x78);
                FallingPictureMakerMake(0, 0);
                prize += 5000;
                if (race->riders->points >= 600) {
                    race_result = TRICKS_WON_WELL;
                }
            } else {
                race_result = GAME_LOST;
                SongPlay(9);
            }
            race->over = 1;
            PlayerMoneyAdd(prize);
            SceneSetStep(TrickGameShowResults);
        } else {
            race_result = GAME_LOST;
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

    if (!TickWhole()) {
        return;
    }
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
    if (!TickWhole()) {
        return;
    }
    if (pads_pressed[0] & BUTTON_A) {
        ViewFade(NULL, 0xFF, 0x10);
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

    if (!TickWhole()) {
        return;
    }
    race = SceneMemory();
    if (--race->timer == 0) {
        ViewFade(NULL, 0xFF, 0x10);
        SongFadeOut(0x3C);
        SceneSetStep(RaceSceneTakeDown);
    }
}

/*
 * @routine 80040238 PlainRaceEnd
 * WHAT IT DOES: Ends an ordinary race.
 * HOW: Waits, then makes the task that shows the places. The first place gives RACE_WON as the race's end and the music of the winner, the others RACE_LOST.
 * Entry: nothing. Exit: nothing.
 */
void PlainRaceEnd(void) {
    Race *race;

    if (!TickWhole()) {
        return;
    }
    race = SceneMemory();
    if (race->timer == 0) {
        TaskStart(GoalPlaceInit, 1, 0, 0xE6);
        race->timer = 0xB4;
        if (race->riders->rank == 0) {
            race_result = RACE_WON;
            SongPlay(8);
            FallingPictureMakerMake(0, 0);
            UnfoldingSignMake(0x78);
        } else {
            race_result = RACE_LOST;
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

    if (!TickWhole()) {
        return;
    }
    race = SceneMemory();
    if (--race->timer == 0) {
        race->results = 1;
        switch (race->riders->rank) {
        case 0:
            PlayerMoneyAdd(race->riders->coins);
            PlayerMoneyAdd(first_prizes[race->course]);
            break;
        case 1:
            PlayerMoneyAdd(race->riders->coins);
            PlayerMoneyAdd(second_prizes[race->course]);
            break;
        case 2:
            PlayerMoneyAdd(race->riders->coins);
            PlayerMoneyAdd(third_prizes[race->course]);
            break;
        case 3:
            race->riders->coins = 0;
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
    if (!TickWhole()) {
        return;
    }
    if (pads_pressed[0] & BUTTON_A) {
        ViewFade(NULL, 0xFF, 0x10);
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

    if (!TickWhole()) {
        return;
    }
    race = SceneMemory();
    if (RaceBrokenOff()) {
        return;
    }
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

    if (!TickWhole()) {
        return;
    }
    race = SceneMemory();
    if (RaceBrokenOff()) {
        return;
    }
    for (i = 0; i < race->human_count; i++) {
        if (pads_pressed[i] & BUTTON_A) {
            ViewFade(NULL, 0xFF, 0x10);
            SongFadeOut(0x3C);
            SceneSetStep(RaceSceneTakeDown);
            break;
        }
    }
}

/*
 * @routine 80040528 LessonRaceEnd
 * WHAT IT DOES: Ends the race of course 15.
 * HOW: Counts the timer down; the first place gives RACE_WON as the race's end, the others RACE_LOST. Then starts the music of the results.
 * Entry: nothing. Exit: nothing.
 */
void LessonRaceEnd(void) {
    Race *race;

    if (!TickWhole()) {
        return;
    }
    race = SceneMemory();
    if (--race->timer == 0) {
        if (race->riders->rank == 0) {
            race_result = RACE_WON;
        } else {
            race_result = RACE_LOST;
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

    if (!TickWhole()) {
        return;
    }
    race = SceneMemory();
    for (i = 0; i < race->human_count; i++) {
        if (pads_pressed[i] & BUTTON_A) {
            ViewFade(NULL, 0xFF, 0x10);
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

    if (!TickWhole()) {
        return;
    }
    race = SceneMemory();
    race_now = NULL;
    if (ViewFadeLeft(NULL) == 0) {
        ViewClearColour(NULL, 0, 0, 0);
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
            RiderFilesFree(&race->riders[i]);
        }
        ViewRemove(race->screen);
        BlockFree(race->riders);
        BlockFree(race->screen);
        BlockFree(race->panels);
        BlockFree(race->worlds);
        BlockFree(race->skies);
        BlockFree(race->ground.file);
        BlockFree(race->panel_sheet);
        BlockFree(race->things_shapes);
        BlockFree(race->things_pictures);
        BlockFree(race->corners_file);
        BlockFree(race->snapshots);
        TickRateSet(MachineTickRate());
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
