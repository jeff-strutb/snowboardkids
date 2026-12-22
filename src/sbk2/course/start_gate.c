/* The gate at the start: its frame, the bar that opens when the race begins,
 * and the lamps. */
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
    /* 0x18 */ void *pad18;
    /* 0x1C */ void *pad1C;
    /* 0x20 */ void *pad20;
    /* 0x24 */ s32 pad24;
    /* 0x28 */ u8 *pad28;
    /* 0x2C */ s32 targets;
    /* 0x30 */ void *ground[5];
    /* 0x44 */ u8 *pad44;
    /* 0x48 */ u8 *pad48;
    /* 0x4C */ s32 timer;
    /* 0x50 */ u32 frame;
    /* 0x54 */ s32 pad54;
    /* 0x58 */ s16 pad58;
    /* 0x5A */ u8 targets_hit;
    /* 0x5B */ u8 pad5B;
    /* 0x5C */ u8 course;
    /* 0x5D */ u8 view_count;
    /* 0x5E */ u8 rider_count;
    /* 0x5F */ u8 human_count;
    /* 0x60 */ u8 pad60;
    /* 0x61 */ u8 demo_ends;
    /* 0x62 */ u8 pad62;
    /* 0x63 */ u8 goal_state;
    /* 0x64 */ u8 order[4];
    /* 0x68 */ u8 pad68[0xC];
    /* 0x74 */ u8 last_lap;
    /* 0x75 */ u8 pad75;
    /* 0x76 */ u8 paused;
    /* 0x77 */ u8 choice;
    /* 0x78 */ s8 pad78;
    /* 0x79 */ u8 waiting;
    /* 0x7A */ u8 mode;
    /* 0x7B */ u8 over;
    /* 0x7C */ u8 results;
    /* 0x7D */ u8 lost;
    /* 0x7E */ u8 pad7E;
    /* 0x7F */ u8 demo;
    /* 0x80 */ u8 pad80[2];
    /* 0x82 */ u8 snapshot;
    /* 0x83 */ u8 pad83;
    /* 0x84 */ u8 pad84;
    /* 0x85 */ u8 shot;
    /* 0x86 */ u8 boss;
    /* 0x87 */ u8 pad87;
} Race; /* 0x88 */

/* what a model is drawn from: its lists, one for each of the passes */
typedef struct ModelParts {
    /* 0x0 */ void *unk0;
    /* 0x4 */ void *solid;
    /* 0x8 */ void *clear;
    /* 0xC */ void *overlay;
} ModelParts; /* 0x10 */

/* a model that stands in the course */
typedef struct Model {
    /* 0x00 */ Xform place;
    /* 0x20 */ ModelParts *parts;
    /* 0x24 */ void *lists;
    /* 0x28 */ void *textures;
    /* 0x2C */ s32 more_pictures;
    /* 0x30 */ s32 pad30;
    /* 0x34 */ u8 pad34[7];
    /* 0x3B */ u8 alpha;
} Model; /* 0x3C */

/* what is known of a course */
typedef struct Course {
    /* 0x00 */ s32 gate_x;
    /* 0x04 */ s32 gate_z;
    /* 0x08 */ u16 gate_turn;
} Course;

enum { GATE_WAIT = 0, GATE_OPENS = 1, GATE_STAYS = 2, GATE_CLOSES = 3, GATE_DONE = 4 };
enum { START_NOW = 3 }; /* Race.goal_state: the last step of the start's signal */

typedef struct StartGate {
    /* 0x00 */ Model frame;
    /* 0x3C */ Model bar;
    /* 0x78 */ Model lamps;
    /* 0xB4 */ s16 angle;
    /* 0xB6 */ s16 state;
    /* 0xB8 */ s16 wait;
} StartGate;

extern Vec3i start_gate_offset;
extern Xform identity_matrix; /* no turn and no move */

void TaskSetStep();
void TaskSetEnd();
Course *CourseFactsFind();
void *CourseLoadPlainFile();
void *CourseLoadThirdFile();
ModelParts *CourseThirdRecord();
u16 GroundChainEnd();
void TurnY(void *turn, u16 angle);
void TurnZ(void *turn, u16 angle);
void XformJoin();
void PointTurnY(Vec3i *v, s16 angle, Vec3i *turned);
void SoundAt();
void SeenModelShow();
void StartGateRun(StartGate *gate);
void StartGateFree(StartGate *gate);

/*
 * @routine 800409B4 StartGateInit
 * WHAT IT DOES: Puts the gate up at the course's start.
 * HOW: The ground gives the height and the direction, the course's record the place and a turn of its own. The bar and the lamps hang from the frame.
 * Entry: its work. Exit: nothing.
 */
void StartGateInit(StartGate *gate) {
    Race *race;
    Course *course;
    Xform hang;
    Vec3i start;
    u16 angle;

    race = SceneMemory();
    course = CourseFactsFind(race->course);
    gate->frame.parts = CourseThirdRecord(race->course) + 5;
    gate->frame.lists = CourseLoadPlainFile(race->course);
    gate->frame.textures = CourseLoadThirdFile(race->course);
    gate->frame.more_pictures = 0;
    angle = GroundChainEnd(race->ground, &start);
    TurnY(&gate->frame.place, angle + course->gate_turn);
    PointTurnY(&start_gate_offset, angle + course->gate_turn, &gate->frame.place.t);
    gate->frame.place.t.x += course->gate_x;
    gate->frame.place.t.z += course->gate_z;
    gate->frame.place.t.y = start.y;
    gate->bar.parts = CourseThirdRecord(race->course) + 6;
    gate->bar.lists = gate->frame.lists;
    gate->bar.textures = gate->frame.textures;
    gate->bar.more_pictures = gate->frame.more_pictures;
    hang = identity_matrix;
    hang.t.y = 0x180000;
    XformJoin(&hang, &gate->frame.place, &gate->bar.place);
    gate->lamps.lists = gate->frame.lists;
    gate->lamps.textures = gate->frame.textures;
    gate->lamps.more_pictures = gate->frame.more_pictures;
    hang.t.y = 0x160000;
    hang.t.z = 0xA3333;
    XformJoin(&hang, &gate->frame.place, &gate->lamps.place);
    gate->angle = 0;
    gate->state = GATE_WAIT;
    TaskSetEnd(StartGateFree);
    TaskSetStep(StartGateRun);
}

/*
 * @routine 80040B4C StartGateRun
 * WHAT IT DOES: Opens the gate's bar when the race starts, closes it again and draws the gate.
 * HOW: The bar turns by 0x80 a frame up to a quarter less a half, waits ten frames and comes back twice as fast. The lamps have another model at the last step of the signal.
 * Entry: its work. Exit: nothing.
 */
void StartGateRun(StartGate *gate) {
    Race *race;
    Xform hang;
    s32 i;

    race = SceneMemory();
    switch (gate->state) {
    case GATE_WAIT:
        if (race->goal_state != START_NOW) {
            break;
        }
        gate->state++;
        SoundAt(&gate->frame.place.t, 0xA);
    case GATE_OPENS:
        if (race->paused == 0) {
            gate->angle -= 0x80;
        }
        if (gate->angle == -0x800) {
            gate->state++;
            gate->wait = 10;
        }
        TurnZ(&hang, gate->angle);
        hang.t.x = 0;
        hang.t.y = 0xC0000;
        hang.t.z = 0;
        XformJoin(&hang, &gate->frame.place, &gate->bar.place);
        break;
    case GATE_STAYS:
        if (race->paused == 0) {
            gate->wait--;
        }
        if (gate->wait == 0) {
            gate->state++;
        }
        break;
    case GATE_CLOSES:
        if (race->paused == 0) {
            gate->angle += 0x100;
        }
        if (gate->angle == 0) {
            gate->state++;
        }
        TurnZ(&gate->bar.place, gate->angle);
        TurnZ(&hang, gate->angle);
        hang.t.x = 0;
        hang.t.y = 0xC0000;
        hang.t.z = 0;
        XformJoin(&hang, &gate->frame.place, &gate->bar.place);
        break;
    case GATE_DONE:
        if (race->goal_state != START_NOW) {
            gate->state = GATE_WAIT;
        }
        break;
    }
    if (race->goal_state == START_NOW) {
        gate->lamps.parts = CourseThirdRecord(race->course) + 7;
    } else {
        gate->lamps.parts = CourseThirdRecord(race->course) + 8;
    }
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &gate->frame);
        SeenModelShow(i, &gate->bar);
        SeenModelShow(i, &gate->lamps);
    }
}

/*
 * @routine 80040D48 StartGateFree
 * WHAT IT DOES: Gives the gate's files back when it ends.
 * HOW: The three models share them.
 * Entry: its work. Exit: nothing.
 */
void StartGateFree(StartGate *gate) {
    gate->frame.lists = BlockFree(gate->frame.lists);
    gate->frame.textures = BlockFree(gate->frame.textures);
}
