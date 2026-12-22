/* A fan on an actor's back in a cutscene: it grows, turns, and after some
 * frames lets go, flies up and drops. */
#include "sbk2.h"

/* One drawn piece: where it stands and the lists that draw it. */
typedef struct Part {
    /* 0x00 */ Xform m;
    /* 0x20 */ void *lists;
    /* 0x24 */ void *shapes;
    /* 0x28 */ void *pictures;
    /* 0x2C */ s32 more_pictures;
    /* 0x30 */ u8 pad30[0xB];
    /* 0x3B */ u8 alpha;
} Part; /* 0x3C */

/* A view: a part of the screen with its own list of things to draw. */
typedef struct View {
    /* 0x00 */ u8 pad00[0x16];
    /* 0x16 */ s16 number;
    /* 0x18 */ u8 pad18[0xC2];
    /* 0xDA */ u16 light;
} View;

/* A figure of a cutscene, animated and drawn from its parts. */
typedef struct Figure {
    /* 0x00 */ struct Part *parts;
    /* 0x04 */ u8 pad04[0xC];
    /* 0x10 */ View *view;
    /* 0x14 */ s16 pad14;
    /* 0x16 */ s16 pad16;
    /* 0x18 */ Xform m;
} Figure;

#define FAN_PART 16             /* the part of a figure it sits on */
#define FAN_SPIN 0x300
#define FAN_FULL_SIZE 0x2000

typedef struct RocketFan {
    /* 0x00 */ Part body;
    /* 0x3C */ Part blades;
    /* 0x78 */ Figure *figure;
    /* 0x7C */ s32 rise;
    /* 0x80 */ u16 turn;
    /* 0x82 */ u16 spin;
    /* 0x84 */ s16 size;
    /* 0x86 */ s16 frames;
} RocketFan;

extern u8 rocket_fan_shapes_file[], rocket_fan_shapes_file_end[];  /* the shapes in the ROM */
extern u8 rocket_fan_pictures_file[], rocket_fan_pictures_file_end[];  /* the pictures in the ROM */
extern u8 rocket_fan_body_lists[];
extern u8 rocket_fan_blade_lists[];
extern Xform turn_scratch;

void ModelShow();
void *TaskStart();
void TaskSetStep();
void TaskRunStep();
void TaskSetEnd();
void TaskEnd();
void TurnY(Xform *to, u16 angle);
void TurnZ(Xform *to, u16 angle);
void TurnScale(Xform *m, s16 x, s16 y, s16 z);
void XformJoin(Xform *a, Xform *b, Xform *to);
void RocketFanCarried(RocketFan *fan);
void RocketFanLoose(RocketFan *fan);
void RocketFanFree(RocketFan *fan);

/*
 * @routine 860B4CD0 RocketFanInit
 * WHAT IT DOES: Sets a fan up: loads its two parts, which share shapes and pictures.
 * HOW: It begins at a sixteenth of its size.
 * Entry: the fan. Exit: nothing.
 */
void RocketFanInit(RocketFan *fan) {
    fan->body.lists = rocket_fan_body_lists;
    fan->body.shapes = LoadPlain(rocket_fan_shapes_file, rocket_fan_shapes_file_end);
    fan->body.pictures = LoadPacked(rocket_fan_pictures_file, rocket_fan_pictures_file_end, 0xA10);
    fan->body.more_pictures = 0;
    fan->blades.lists = rocket_fan_blade_lists;
    fan->blades.shapes = fan->body.shapes;
    fan->blades.pictures = fan->body.pictures;
    fan->blades.more_pictures = 0;
    fan->size = 0x200;
    TaskSetEnd(RocketFanFree);
    TaskRunStep(RocketFanCarried);
}

/*
 * @routine 860B4D74 RocketFanCarried
 * WHAT IT DOES: A fan on an actor's back: grows to its full size and turns, until its frames are over.
 * HOW: Follows the figure's part and puts the blades on the body.
 * Entry: the fan. Exit: nothing.
 */
void RocketFanCarried(RocketFan *fan) {
    Xform m;

    TurnY(&turn_scratch, fan->turn);
    XformJoin(&turn_scratch, &fan->figure->parts[FAN_PART].m, &fan->body.m);
    TurnScale(&fan->body.m, fan->size, fan->size, fan->size);
    fan->spin += FAN_SPIN;
    TurnZ(&m, fan->spin);
    m.t.x = 0;
    m.t.y = 0xBB333;
    m.t.z = -0x160000;
    XformJoin(&m, &fan->body.m, &fan->blades.m);
    ModelShow(0, &fan->body);
    ModelShow(0, &fan->blades);
    if (fan->frames != 0) {
        fan->frames--;
        if (fan->size != FAN_FULL_SIZE) {
            fan->size += 0x200;
        }
    } else {
        fan->rise = 0x40000;
        TaskSetStep(RocketFanLoose);
    }
}

/*
 * @routine 860B4E7C RocketFanLoose
 * WHAT IT DOES: A fan that has let go: goes up, slows and falls, and ends when it falls fast enough.
 * HOW: Its speed goes down by the same amount each frame.
 * Entry: the fan. Exit: nothing.
 */
void RocketFanLoose(RocketFan *fan) {
    Xform m;

    fan->rise -= 0x8000;
    if (fan->rise <= -0x80000) {
        TaskEnd();
    }
    fan->body.m.t.y += fan->rise;
    TurnZ(&m, fan->spin);
    m.t.x = 0;
    m.t.y = 0xBB333;
    m.t.z = -0x160000;
    XformJoin(&m, &fan->body.m, &fan->blades.m);
    ModelShow(0, &fan->body);
    ModelShow(0, &fan->blades);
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
void RocketFanMake(Figure *figure, s16 frames) {
    RocketFan *fan;

    fan = TaskStart(RocketFanInit, 1, 0, 0x64);
    if (fan != NULL) {
        fan->figure = figure;
        fan->turn = 0;
        fan->frames = frames;
    }
}
