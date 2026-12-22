/* The six houses of the town with a door to walk in at. */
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
    /* 0x3E4 */ void *pad3E4;
    /* 0x3E8 */ s16 pad3E8;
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
    /* 0x428 */ u8 pad428;
    /* 0x429 */ u8 wait;
    /* 0x42A */ u8 pad42A;
    /* 0x42B */ u8 talks_to;
    /* 0x42C */ u8 pad42C[2];
    /* 0x42E */ u8 pad42E;
} Town; /* 0x430 */
/* a house's door: which one, and its name for the screen */
typedef struct TownDoor {
    /* 0x00 */ u8 which;
    /* 0x01 */ u8 cleared_at_start;
    /* 0x02 */ u8 pad02[2];
    /* 0x04 */ s16 x;
    /* 0x06 */ s16 y;
    /* 0x08 */ s16 palette;
    /* 0x0C */ char *name;
} TownDoor;

/* between which turns round the town a door is reached */
typedef struct DoorRange { s16 end, start; } DoorRange;
extern DoorRange town_door_ranges[];
extern char town_door_names[][20]; /* the names of the houses */

#define FULL_TURN 0x2000

void TownDoorCheck(TownDoor *door);
void TaskSetStep();

/*
 * @routine 80018CB0 TownDoorStart
 * WHAT IT DOES: Sets up one of the six houses.
 * HOW: Notes its number, name and the place of the name.
 * Entry: the task's work, with the number. Exit: nothing.
 */
void TownDoorStart(TownDoor *door) {
    door->cleared_at_start = 0;
    door->x = 0;
    door->y = -104;
    door->palette = 0;
    door->name = town_door_names[door->which];
    TaskSetStep(TownDoorCheck);
}

/*
 * @routine 80018D04 TownDoorCheck
 * WHAT IT DOES: Tells whether the walker is at one of the six houses.
 * HOW: He must be near the houses and between two turns round the town, and face it.
 * Entry: the task's work. Exit: the mark and the door's number in the town's memory.
 */
void TownDoorCheck(TownDoor *door) {
    Town *town = SceneMemory();
    s16 turn;
    s32 face;

    if (town->radius > 0x6E0000) {
        turn = town->turn;
        if (turn > FULL_TURN / 2) {
            turn -= FULL_TURN;
        }
        if (turn < *&town_door_ranges[door->which].end && turn > *&town_door_ranges[door->which].start) {
            face = town->face;
            if (face > 0xC00 && face < 0x1400) {
                town->at_door = 1;
                town->door = door->which;
            }
        }
    }
}
