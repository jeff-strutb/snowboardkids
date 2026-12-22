/* The town between the races: its scene, from the load to the leaving through
 * a door. */
#include "sbk2.h"
#include "town.h"
#include "cutscene.h"

extern u8 town_house;    /* the door to come out of or gone into, from 1 on; 0 for none */
extern s16 walker_radius[]; /* how thick each rider is */

TASK_FITS(Backdrop);

/*
 * @routine 80016EA0 TownStart
 * WHAT IT DOES: Makes the town.
 * HOW: Two cameras, the tasks of the walker, his figure, the camera, the scenery, the people and the doors, and the files.
 * Entry: nothing. Exit: nothing.
 */
void TownStart(void) {
    Town *town = SceneGetMemory(sizeof(Town));
    s16 tenth;
    s16 radius;
    TownDoor *door;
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
    ViewClearColour(&town->camera, 100, 100, 100); /* the fog, where a wide window shows more than the town */
    MenuViewFullScreen(&town->front, 8, 15, 1);
    TaskStart(TownWalkWait, 0, 0, 0x5A);
    TaskStart(TownFigureStart, 0, 0, 0x5B);
    TaskStart(TownPeopleInit, 0, 0, 0x5B);
    TaskStart(TownFarModelStart, 0, 0, 0x5C);
    TaskStart(TownPlaceStart, 0, 0, 0x5D);
    TaskStart(TownCameraStart, 0, 0, 0x62);
    for (i = 0; i < 6; i++) {
        door = TaskStart(TownDoorStart, 0, 0, 0x64);
        door->which = i;
    }
    TaskStart(PhoneBoxStart, 0, 0, 0x64);
    TaskStart(ClockTowerStart, 0, 0, 0x64);
    TaskStart(TownExitWatchInit, 0, 0, 0x64);
    TaskStart(DoorSignsInit, 0, 0, 0x64);
    town->paths = LoadPlain(FILE_TOWN_PATHS);
    town->letters = LoadPacked(FILE_TOWN_LETTERS);
    town->window = LettersLoad(1);
    ViewFade(NULL, 0xFF, 0);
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

    MachineTouchScreen(TOUCH_MENU, TOUCH_NO_BACK);
    if (!TickWhole()) {
        return;
    }
    if (town->wait != 0) {
        town->wait--;
    } else if (RomLoadsLeft() == 0) {
        ViewFade(NULL, 0, 0x10);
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

    MachineTouchScreen(TOUCH_MENU, TOUCH_NO_BACK);      /* (while he walks he says otherwise) */
    if (!TickWhole()) {
        return;
    }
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
void TownPlaceStart(Backdrop *place) {
    Town *town = SceneMemory();
    LightSource light[3];
    u8 ambient[4];

    PlaceOpen(place, 0, &town->camera);
    TaskSetEnd(TownPlaceEnd);
    PlaceLight(place, light, ambient);
    TaskSetStep(TownPlaceReady);
}

/*
 * @routine 800172DC TownPlaceReady
 * WHAT IT DOES: Shortens the wait for the town once its scenery is loaded.
 * HOW: Leaves two steps of it.
 * Entry: the task's work. Exit: nothing.
 */
void TownPlaceReady(Backdrop *place) {
    Town *town = SceneMemory();

    town->wait = 2;
    TaskSetStep(TownPlaceDraw);
}

/*
 * @routine 8001730C TownPlaceDraw
 * WHAT IT DOES: Shows the town's scenery in every tick.
 * HOW: Hands it on.
 * Entry: the task's work. Exit: nothing.
 */
void TownPlaceDraw(Backdrop *place) {
    PlaceDraw(place);
}

/*
 * @routine 80017328 TownPlaceEnd
 * WHAT IT DOES: Gives the scenery's files back.
 * HOW: Hands it on when the task ends.
 * Entry: the task's work. Exit: nothing.
 */
void TownPlaceEnd(Backdrop *place) {
    PlaceClose(place);
}
