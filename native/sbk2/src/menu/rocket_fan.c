/* A fan on an actor's back in a cutscene: it grows, turns, and after some
 * frames lets go, flies up and drops. */
#include "sbk2.h"

#define FAN_SPIN 0x300
#define FAN_FULL_SIZE 0x2000

typedef struct RocketFan {
    /* 0x00 */ Model body;
    /* 0x3C */ Model blades;
    /* 0x78 */ Actor *figure;
    /* 0x7C */ s32 rise;
    /* 0x80 */ u16 turn;
    /* 0x82 */ u16 spin;
    /* 0x84 */ s16 size;
    /* 0x86 */ s16 frames;
} RocketFan;
TASK_FITS(RocketFan);

extern Xform turn_scratch;  /* a turn that is made as needed; its move is 0 */
extern ModelLists rocket_fan_body_lists;
extern ModelLists rocket_fan_blade_lists;

/*
 * @routine 860B4CD0 RocketFanInit
 * WHAT IT DOES: Sets a fan up: loads its two parts, which share shapes and pictures.
 * HOW: It begins at a sixteenth of its size.
 * Entry: the fan. Exit: nothing.
 */
void RocketFanInit(RocketFan *fan) {
    fan->body.lists = &rocket_fan_body_lists;
    fan->body.shapes = LoadPlain(FILE_ROCKET_FAN_SHAPES);
    fan->body.pictures = LoadPacked(FILE_ROCKET_FAN_PICTURES);
    fan->body.paint = NULL;
    fan->blades.lists = &rocket_fan_blade_lists;
    fan->blades.shapes = fan->body.shapes;
    fan->blades.pictures = fan->body.pictures;
    fan->blades.paint = NULL;
    fan->size = 0x200;
    TaskSetEnd(RocketFanFree);
    TaskRunStep(RocketFanCarried);
}

/*
 * Puts the blades on the body, turned as far as they are, and shows both.
 */
static void RocketFanShow(RocketFan *fan) {
    Xform m;

    TurnZ(&m, fan->spin);
    m.t.x = 0;
    m.t.y = 0xBB333;
    m.t.z = -0x160000;
    XformJoin(&m, &fan->body.at, &fan->blades.at);
    ModelShow(0, &fan->body);
    ModelShow(0, &fan->blades);
}

/*
 * @routine 860B4D74 RocketFanCarried
 * WHAT IT DOES: A fan on an actor's back: grows to its full size and turns, until its frames are over.
 * HOW: Follows the figure's part and puts the blades on the body.
 * Entry: the fan. Exit: nothing.
 */
void RocketFanCarried(RocketFan *fan) {
    TurnY(&turn_scratch, fan->turn);
    XformJoin(&turn_scratch, &fan->figure->parts[PART_BOARD].at, &fan->body.at);
    TurnScale(&fan->body.at, fan->size, fan->size, fan->size);
    fan->spin += TickPart(FAN_SPIN);
    RocketFanShow(fan);
    if (fan->frames != 0) {
        if (TickLast()) {
            fan->frames--;
        }
        if (fan->size != FAN_FULL_SIZE) {
            fan->size += TickPart(0x200);
        }
    } else if (TickLast()) {
        fan->rise = 0x40000;
        TaskSetStep(RocketFanLoose);
    }
}

/*
 * @routine 860B4E7C RocketFanLoose
 * WHAT IT DOES: A fan that has let go: goes up, slows and falls, and ends when it falls fast enough.
 * HOW: Its speed goes down by the same amount each step.
 * Entry: the fan. Exit: nothing.
 */
void RocketFanLoose(RocketFan *fan) {
    if (TickWhole()) {
        fan->rise -= 0x8000;
    }
    if (TickLast() && fan->rise <= -0x80000) {
        TaskEnd();
    }
    fan->body.at.t.y += TickPart(fan->rise);
    RocketFanShow(fan);
}

/*
 * @routine 860B4F28 RocketFanFree
 * WHAT IT DOES: Gives a fan's shapes and pictures back when its task ends.
 * HOW: Frees both.
 * Entry: the fan. Exit: nothing.
 */
void RocketFanFree(RocketFan *fan) {
    fan->body.shapes = BlockFree(fan->body.shapes);
    fan->body.pictures = BlockFree(fan->body.pictures);
}

/*
 * @routine 860B4F60 RocketFanMake
 * WHAT IT DOES: Puts a fan on a figure's back.
 * HOW: Makes its task.
 * Entry: the figure, how many frames it stays. Exit: nothing.
 */
void RocketFanMake(Actor *figure, s16 frames) {
    RocketFan *fan;

    fan = TaskStart(RocketFanInit, 1, 0, 0x64);
    if (fan != NULL) {
        fan->figure = figure;
        fan->turn = 0;
        fan->frames = frames;
    }
}
