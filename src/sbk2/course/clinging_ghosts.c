/* The ghosts of course 9: they rise from the ground in two rooms when
 * a rider comes in, drift about and hang on to whom they touch. */
#include "sbk2.h"

/* a flat picture turned to the view, as the drawing routines take it */
typedef struct Sprite {
    /* 0x00 */ Vtx *corners;
    /* 0x04 */ Vec3i at;
    /* 0x10 */ void *image;
    /* 0x14 */ void *palette;
    /* 0x18 */ u8 size[2];
    /* 0x1A */ u8 alpha;
    /* 0x1B */ u8 pad1B[5];
} Sprite; /* 0x20 */

typedef struct Race {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *riders;
    /* 0x14 */ u8 pad14[0x1C];
    /* 0x30 */ u8 ground[0x2E];   /* what the ground routines work on */
    /* 0x5E */ u8 rider_count;
    /* 0x5F */ u8 pad5F[0x17];
    /* 0x76 */ u8 paused;
} Race;

typedef struct Ghost {
    /* 0x00 */ void *pictures;
    /* 0x04 */ Sprite sprite;
    /* 0x24 */ Vec3i at;
    /* 0x30 */ Vec3i speed;
    /* 0x3C */ s16 room;      /* 0 or 1 */
    /* 0x3E */ s16 cell;      /* the piece of ground it is on */
    /* 0x40 */ s16 wait;      /* until the next picture */
    /* 0x42 */ s16 life;
    /* 0x44 */ s16 step;      /* in the list of pictures */
    /* 0x46 */ u8 dimming;
} Ghost;

typedef struct GhostMaker {
    s16 room;
    s16 wait;
} GhostMaker;

typedef struct PictureStep {
    s8 frames;
    s8 picture;
} PictureStep;

typedef struct FloorSpot {
    s32 x, z;
} FloorSpot;

extern Vtx ghost_corners[];
extern PictureStep ghost_pictures[];
extern FloorSpot ghost_first_room[];   /* the first room's places */
extern FloorSpot ghost_second_room[];   /* the second room's */
extern Vec3i ghost_no_speed;         /* no speed */

void *TaskStart();
void TaskSetStep();
void TaskRunStep();
void TaskSetEnd();
void TaskEnd(void);
void *EffectPicturesLoad(void);
u8 RandomNext(void);
void PointTurnY(Vec3i *v, s16 turn, Vec3i *to);
s32 GroundCellFind(void *ground, u16 cell, Vec3i *at);
void GroundWallsPush(void *ground, u16 cell, Vec3i *at, s32 radius, Vec3i *push);
s32 GroundHeightGet(void *ground, u16 cell, Vec3i *at, s32 above);
Player *TouchFindHit(Vec3i *at, s32 owner, s32 radius);
void HauntingGhostSetOn(Player *rider);
void WorldPictureSetFrame();
void FadedPictureShow();
void ClingingGhostEnd(Ghost *o);
void ClingingGhostAppear(Ghost *o);
void ClingingGhostDrift(Ghost *o);
void ClingingGhostFade(Ghost *o);
void ClingingGhostMakerRun(GhostMaker *o);

/*
 * @routine 8B0BB2B0 ClingingGhostDraw
 * WHAT IT DOES: Draws a ghost.
 * HOW: Runs through a list of pictures with their times; a time of 0 ends the list and it starts over.
 * Entry: the ghost. Exit: nothing.
 */
void ClingingGhostDraw(Ghost *o) {
    s32 i;

    o->wait--;
    if (o->wait == 0) {
        WorldPictureSetFrame(&o->sprite, o->pictures, ghost_pictures[o->step].picture);
        o->wait = ghost_pictures[o->step].frames;
        o->step++;
        if (ghost_pictures[o->step].frames == 0) {
            o->step = 0;
        }
    }
    o->sprite.at = o->at;
    for (i = 0; i < 4; i++) {
        FadedPictureShow(i, &o->sprite);
    }
}

/*
 * @routine 8B0BB388 ClingingGhostStart
 * WHAT IT DOES: Starts a ghost, unseen at first.
 * HOW: Its speed and direction come from chance. It lives for 60 frames.
 * Entry: the ghost, its room and place filled in. Exit: nothing.
 */
void ClingingGhostStart(Ghost *o) {
    Vec3i speed;
    s32 chance;

    speed = ghost_no_speed;
    SceneMemory();
    o->pictures = EffectPicturesLoad();
    o->sprite.corners = ghost_corners;
    o->sprite.alpha = 0;
    chance = RandomNext();
    speed.z = (chance << 10) + 0x20000;
    chance = RandomNext();
    PointTurnY(&speed, chance << 5, &o->speed);
    if (o->room == 0) {
        o->cell = 0x1A;
    } else {
        o->cell = 0x58;
    }
    o->wait = 1;
    o->step = 0;
    o->life = 60;
    TaskSetEnd(ClingingGhostEnd);
    TaskRunStep(ClingingGhostAppear);
}

/*
 * @routine 8B0BB45C ClingingGhostEnd
 * WHAT IT DOES: Gives back the pictures of a ghost.
 * HOW: Frees them.
 * Entry: the ghost. Exit: nothing.
 */
void ClingingGhostEnd(Ghost *o) {
    o->pictures = BlockFree(o->pictures);
}

/*
 * @routine 8B0BB488 ClingingGhostMove
 * WHAT IT DOES: Moves a ghost over the floor and tells when it must go.
 * HOW: It must go when it leaves the floor of its room, touches a wall or its time is up.
 * Entry: the ghost. Exit: 1 if it must go, else 0 (always 0 while the race is paused).
 */
s32 ClingingGhostMove(Ghost *o) {
    Vec3i push;
    Race *race;
    s32 leaves;

    race = SceneMemory();
    leaves = 0;
    if (race->paused == 0) {
        o->at.x += o->speed.x;
        o->at.z += o->speed.z;
        o->cell = GroundCellFind(race->ground, o->cell, &o->at);
        GroundWallsPush(race->ground, o->cell, &o->at, 0x80000, &push);
        o->at.y = GroundHeightGet(race->ground, o->cell, &o->at, 0x100000) + 0x180000;
        if (o->room == 0) {
            if (o->cell != 0x1A) {
                leaves = 1;
            }
        } else {
            if (o->cell < 0x58 || o->cell > 0x59) {
                leaves = 1;
            }
        }
        if (push.x != 0 || push.z != 0) {
            leaves = 1;
        }
        if (o->life == 0) {
            leaves = 1;
        } else {
            o->life--;
        }
    }
    return leaves;
}

/*
 * @routine 8B0BB5B0 ClingingGhostAppear
 * WHAT IT DOES: A ghost comes into sight.
 * HOW: Its alpha rises by 16 a frame to 0xE0.
 * Entry: the ghost. Exit: nothing.
 */
void ClingingGhostAppear(Ghost *o) {
    o->sprite.alpha += 0x10;
    if (o->sprite.alpha == 0xE0) {
        o->dimming = 1;
        TaskSetStep(ClingingGhostDrift);
    }
    if (ClingingGhostMove(o) != 0) {
        TaskSetStep(ClingingGhostFade);
    }
    ClingingGhostDraw(o);
}

/*
 * @routine 8B0BB620 ClingingGhostDrift
 * WHAT IT DOES: A ghost drifts about, flickering, until it touches a rider or must go.
 * HOW: Its alpha swings between 0x40 and 0xE0. At most three ghosts hang on to one rider.
 * Entry: the ghost. Exit: nothing.
 */
void ClingingGhostDrift(Ghost *o) {
    Player *rider;

    if (o->dimming != 0) {
        o->sprite.alpha -= 0x10;
        if (o->sprite.alpha <= 0x40) {
            o->dimming = 0;
        }
    } else {
        o->sprite.alpha += 0x10;
        if (o->sprite.alpha >= 0xE0) {
            o->dimming = 1;
        }
    }
    if (ClingingGhostMove(o) != 0) {
        TaskSetStep(ClingingGhostFade);
    }
    rider = TouchFindHit(&o->at, -1, 0x100000);
    if (rider != NULL) {
        if (rider->ghost_count < 3) {
            HauntingGhostSetOn(rider);
        }
        TaskSetStep(ClingingGhostFade);
    }
    ClingingGhostDraw(o);
}

/*
 * @routine 8B0BB6F4 ClingingGhostFade
 * WHAT IT DOES: A ghost fades away.
 * HOW: The task ends when its alpha is 0.
 * Entry: the ghost. Exit: nothing.
 */
void ClingingGhostFade(Ghost *o) {
    o->sprite.alpha -= 0x10;
    if (o->sprite.alpha == 0) {
        TaskEnd();
    } else {
        ClingingGhostMove(o);
        ClingingGhostDraw(o);
    }
}

/*
 * @routine 8B0BB74C ClingingGhostMakerStart
 * WHAT IT DOES: Starts the task that makes the ghosts.
 * HOW: The first one may come after 20 frames.
 * Entry: the task. Exit: nothing.
 */
void ClingingGhostMakerStart(GhostMaker *o) {
    o->room = 0;
    o->wait = 20;
    TaskSetStep(ClingingGhostMakerRun);
}

/*
 * @routine 8B0BB778 ClingingGhostMakerRun
 * WHAT IT DOES: Makes ghosts in the rooms the riders are in.
 * HOW: Looks at the two rooms in turn. If any rider is in or near the room, a ghost starts at one of its eight places.
 * Entry: the task. Exit: nothing.
 */
void ClingingGhostMakerRun(GhostMaker *o) {
    Race *race;
    Ghost *ghost;
    s32 i;

    race = SceneMemory();
    if (race->paused == 0) {
        if (o->wait == 0) {
            for (i = 0; i < race->rider_count; i++) {
                if (o->room == 0) {
                    if (race->riders[i].ground_cell >= 0x18 && race->riders[i].ground_cell <= 0x1D) {
                        break;
                    }
                } else {
                    if (race->riders[i].ground_cell >= 0x53 && race->riders[i].ground_cell <= 0x5A) {
                        break;
                    }
                }
            }
            if (i < race->rider_count) {
                ghost = TaskStart(ClingingGhostStart, 0, 0, 0xDC);
                if (ghost != NULL) {
                    if (o->room == 0) {
                        ghost->room = 0;
                        i = RandomNext() & 7;
                        ghost->at.x = ghost_first_room[i].x;
                        ghost->at.z = ghost_first_room[i].z;
                    } else {
                        ghost->room = 1;
                        i = RandomNext() & 7;
                        ghost->at.x = ghost_second_room[i].x;
                        ghost->at.z = ghost_second_room[i].z;
                    }
                }
            }
            o->wait = 4;
            o->room = (o->room + 1) & 1;
        } else {
            o->wait--;
        }
    }
}
