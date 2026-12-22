/* The town between the races: its scene, from the load to the leaving through
 * a door. */
#include "sbk2.h"

typedef struct Camera {
    /* 0x00 */ s32 pad00;
    /* 0x04 */ u8 pad04[0xD6];
    /* 0xDA */ u16 id;
    /* 0xDC */ u8 padDC[0xFC];
} Camera; /* 0x1D8 */
/* the town's own memory */
typedef struct Town {
    /* 0x000 */ Camera camera;
    /* 0x1D8 */ Camera front;     /* for what is drawn over it */
    /* 0x3B0 */ Xform figure;     /* where the walker stands and how he is turned */
    /* 0x3D0 */ Vec3i figure_at;
    /* 0x3DC */ void *letters;
    /* 0x3E0 */ void *window;
    /* 0x3E4 */ void *paths;
    /* 0x3E8 */ s16 cleared_half;
    /* 0x3EC */ s32 x;
    /* 0x3F0 */ s32 z;
    /* 0x3F4 */ s16 turn;         /* the way round the town, seen from its middle */
    /* 0x3F8 */ s32 radius;       /* and how far from it */
    /* 0x3FC */ u16 face;
    /* 0x3FE */ s16 body_radius;
    /* 0x400 */ u8 motion;
    /* 0x401 */ u8 motion_done;
    /* 0x402 */ u8 pad402;
    /* 0x403 */ u8 look;
    /* 0x404 */ u8 turning;       /* he turns about on the spot */
    /* 0x405 */ u8 pad405[3];
    /* 0x408 */ s32 person_x[2];  /* the people who stand in the way */
    /* 0x410 */ s32 person_z[2];
    /* 0x418 */ s16 person_radius[2];
    /* 0x41C */ s32 person_count;
    /* 0x420 */ u8 pad420[4];
    /* 0x424 */ u8 at_door;
    /* 0x425 */ u8 door;
    /* 0x426 */ u8 speed;
    /* 0x427 */ u8 leaving;       /* the door and 1, 0xFF for out at one of the two ends */
    /* 0x428 */ u8 cleared_byte;
    /* 0x429 */ u8 wait;
    /* 0x42A */ u8 talk;
    /* 0x42B */ u8 talks_to;
    /* 0x42C */ u8 pad42C[2];
    /* 0x42E */ u8 mark_ends;
} Town; /* 0x430 */

typedef struct SceneLight {
    /* 0x00 */ u8 color[4];
    /* 0x04 */ s8 direction[4];
} SceneLight; /* 0x08 */

extern u8 town_house;    /* the door to come out of or gone into, from 1 on; 0 for none */
extern s16 walker_radius[]; /* how thick each rider is */

/* files in the cartridge */
extern u8 town_paths_file[];
extern u8 town_paths_file_end[];
extern u8 town_letters_file[];
extern u8 town_letters_file_end[];

void TownWaitLoad(void);
void TownUpdate(void);
void TownTellHouse(void);
void TownTellLeft(void);
void TownPlaceStart(void *);
void TownPlaceReady(void *place);
void TownPlaceDraw(void *place);
void TownPlaceEnd(void *place);
void TownWalkWait(void *);
void TownFigureStart(void *);
void TownCameraStart(void *);
void TownDoorStart(void *);
void PhoneBoxStart(void *);
void ClockTowerStart(void *);
void TownFarModelStart(void *);
void TownPeopleInit(void *);
void DoorSignsInit(void *);
void TownExitWatchInit(void *);

void PlaceLight();
void PlaceOpen();
void PlaceClose();
void PlaceDraw();
void MenuViewFullScreen();
void *LettersLoad();
s32 RomLoadsLeft(void);
void SongPlay();
void SongFadeOut();
void SceneEnd();
void SceneSetResult();
void SceneSetStep();
void SceneMakeTasks();
void *TaskStart();
void TaskSetStep();
void TaskSetEnd();
void TaskEndKind();
void TaskEndKindId();
void ViewFade();
void ViewRemove();

/*
 * @routine 80016EA0 TownStart
 * WHAT IT DOES: Makes the town.
 * HOW: Two cameras, the tasks of the walker, his figure, the camera, the scenery, the people and the doors, and the files.
 * Entry: nothing. Exit: nothing.
 */
void TownStart(void) {
    Town *town = SceneGetMemory(sizeof(Town));
    Xform unused;
    s16 tenth;
    s16 radius;
    u8 *door;
    s32 i;

    SongPlay(4);
    town->cleared_half = 0;
    town->cleared_byte = 0;
    town->leaving = 0;
    town->wait = 99;
    town->door = 0;
    town->at_door = 0;
    town->mark_ends = 0;
    town->figure_at.x = 0;
    town->figure_at.y = 0;
    town->figure_at.z = 0;
    town->talk = 0;
    radius = walker_radius[0];
    tenth = radius / 10;
    town->look = 0xFF;
    town->body_radius = radius - tenth * 2;
    SceneMakeTasks(48, 10, 20, 0, 0, 0, 0, 0);
    MenuViewFullScreen(&town->camera, 0, 10, 0);
    MenuViewFullScreen(&town->front, 8, 15, 1);
    TaskStart(TownWalkWait, 0, 0, 0x5A);
    TaskStart(TownFigureStart, 0, 0, 0x5B);
    TaskStart(TownPeopleInit, 0, 0, 0x5B);
    TaskStart(TownFarModelStart, 0, 0, 0x5C);
    TaskStart(TownPlaceStart, 0, 0, 0x5D);
    TaskStart(TownCameraStart, 0, 0, 0x62);
    for (i = 0; i < 6; i++) {
        door = TaskStart(TownDoorStart, 0, 0, 0x64);
        *door = i;
    }
    TaskStart(PhoneBoxStart, 0, 0, 0x64);
    TaskStart(ClockTowerStart, 0, 0, 0x64);
    TaskStart(TownExitWatchInit, 0, 0, 0x64);
    TaskStart(DoorSignsInit, 0, 0, 0x64);
    town->paths = LoadPlain(town_paths_file, town_paths_file_end);
    town->letters = LoadPacked(town_letters_file, town_letters_file_end, 0x3108);
    town->window = LettersLoad(1);
    ViewFade(0, 0xFF, 0);
    SceneSetStep(TownWaitLoad);
}

/*
 * @routine 80017110 TownWaitLoad
 * WHAT IT DOES: Lets the town come up when all of it is loaded.
 * HOW: Counts a wait down, waits for the loads and starts the fade.
 * Entry: nothing. Exit: nothing.
 */
void TownWaitLoad(void) {
    Town *town = SceneMemory();

    if (town->wait != 0) {
        town->wait--;
    } else if (RomLoadsLeft() == 0) {
        ViewFade(0, 0, 0x10);
        SceneSetStep(TownUpdate);
    }
}

/*
 * @routine 8001716C TownUpdate
 * WHAT IT DOES: Keeps the town until the walker leaves it.
 * HOW: Ends the window's tasks when they are done with; on leaving gives everything back and notes the door.
 * Entry: nothing. Exit: the door, for the scene behind it.
 */
void TownUpdate(void) {
    Town *town = SceneMemory();

    if (town->mark_ends != 0) {
        if (town->mark_ends == 2) {
            TaskEndKindId(2, 1);
        } else {
            TaskEndKind(2);
        }
        town->mark_ends = 0;
    }
    if (town->leaving != 0) {
        SongFadeOut(10);
        ViewRemove(&town->camera);
        ViewRemove(&town->front);
        town->paths = BlockFree(town->paths);
        town->letters = BlockFree(town->letters);
        town->window = BlockFree(town->window);
        if (town->leaving == 0xFF) {
            SceneEnd(TownTellLeft);
        } else {
            town_house = town->door + 1;
            SceneEnd(TownTellHouse);
        }
    }
}

/*
 * @routine 80017248 TownTellHouse
 * WHAT IT DOES: Tells the parent scene that a house was entered.
 * HOW: Result 1.
 * Entry: nothing. Exit: nothing.
 */
void TownTellHouse(void) {
    SceneSetResult(1);
}

/*
 * @routine 80017264 TownTellLeft
 * WHAT IT DOES: Tells the parent scene that the walker left the town.
 * HOW: Result 0xFF.
 * Entry: nothing. Exit: nothing.
 */
void TownTellLeft(void) {
    SceneSetResult(0xFF);
}

/*
 * @routine 80017280 TownPlaceStart
 * WHAT IT DOES: Makes the town's scenery and its light.
 * HOW: Place 0 of the table of places.
 * Entry: the task's work. Exit: nothing.
 */
void TownPlaceStart(void *place) {
    Town *town = SceneMemory();
    SceneLight light[3];
    u8 ambient[4];

    PlaceOpen(place, 0, &town->camera);
    TaskSetEnd(TownPlaceEnd);
    PlaceLight(place, light, ambient);
    TaskSetStep(TownPlaceReady);
}

/*
 * @routine 800172DC TownPlaceReady
 * WHAT IT DOES: Shortens the wait for the town once its scenery is loaded.
 * HOW: Leaves two frames of it.
 * Entry: the task's work. Exit: nothing.
 */
void TownPlaceReady(void *place) {
    Town *town = SceneMemory();

    town->wait = 2;
    TaskSetStep(TownPlaceDraw);
}

/*
 * @routine 8001730C TownPlaceDraw
 * WHAT IT DOES: Shows the town's scenery each frame.
 * HOW: Hands it on.
 * Entry: the task's work. Exit: nothing.
 */
void TownPlaceDraw(void *place) {
    PlaceDraw(place);
}

/*
 * @routine 80017328 TownPlaceEnd
 * WHAT IT DOES: Gives the scenery's files back.
 * HOW: Hands it on when the task ends.
 * Entry: the task's work. Exit: nothing.
 */
void TownPlaceEnd(void *place) {
    PlaceClose(place);
}
