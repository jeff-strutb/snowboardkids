/* The thing with two wings at the start of a course: how it is set up, and how
 * it flaps. */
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
    /* 0x63 */ u8 pad63;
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
    /* 0x00 */ s32 start_x;
    /* 0x04 */ s32 start_z;
    /* 0x08 */ u16 start_turn;
} Course;

typedef struct Flier {
    /* 0x00 */ Model body;
    /* 0x3C */ Model left_wing;
    /* 0x78 */ Model right_wing;
    /* 0xB4 */ s32 padB4[4];
    /* 0xC4 */ s16 set_at_start;
    /* 0xC6 */ s16 cleared_at_start;
    /* 0xC8 */ u16 turn;
    /* 0xCA */ s16 flap;
} Flier;

extern Vec3i flapping_wings_offset; /* where it stands from the start */

void TaskRunStep();
void TaskSetEnd();
Course *CourseFactsFind();
void *CourseLoadPlainFile();
void *CourseLoadThirdFile();
ModelParts *CourseThirdRecord();
s32 GroundChainEnd();
void SeenModelShow();
s32 Sine(s16 angle);
void TurnY(void *turn, u16 angle);
void TurnZ(void *turn, u16 angle);
void XformJoin();
void PointTurn();
void LiftFlyerCarryLevel();
void LiftFlyerFree();

/*
 * @routine 80044578 FlappingWingsDraw
 * WHAT IT DOES: Flaps the wings and draws the thing.
 * HOW: Each wing turns by a sine of the flap about its joint on the body, the right one the other way round.
 * Entry: its work. Exit: nothing.
 */
void FlappingWingsDraw(Flier *flier) {
    Xform joint;
    s32 i;

    flier->flap += 0x100;
    TurnZ(&joint, Sine(flier->flap) >> 5);
    joint.t.x = -0x8B6F6;
    joint.t.y = -0x67FF9;
    joint.t.z = 0xCB326;
    XformJoin(&joint, &flier->body.place, &flier->left_wing.place);
    TurnZ(&joint, -(Sine(flier->flap) >> 5));
    joint.t.x = 0x8B6F6;
    joint.t.y = -0x67FF9;
    joint.t.z = 0xCB326;
    XformJoin(&joint, &flier->body.place, &flier->right_wing.place);
    for (i = 0; i < 4; i++) {
        SeenModelShow(i, &flier->body);
        SeenModelShow(i, &flier->left_wing);
        SeenModelShow(i, &flier->right_wing);
    }
}

/*
 * @routine 80044684 FlappingWingsInit
 * WHAT IT DOES: Puts the thing with wings at the start.
 * HOW: The ground gives the height and the direction, the record of the course the place; from there it is moved by flapping_wings_offset in its own directions.
 * Entry: its work. Exit: nothing.
 */
void FlappingWingsInit(Flier *flier) {
    Race *race;
    Course *course;
    Vec3i start;
    Vec3i from_start;
    s32 angle;

    race = SceneMemory();
    angle = GroundChainEnd(race->ground, &start) + 0x800;
    course = CourseFactsFind(race->course);
    flier->body.parts = CourseThirdRecord(race->course) + 1;
    flier->body.lists = CourseLoadPlainFile(race->course);
    flier->body.textures = CourseLoadThirdFile(race->course);
    flier->body.more_pictures = 0;
    flier->left_wing.parts = CourseThirdRecord(race->course) + 9;
    flier->left_wing.lists = flier->body.lists;
    flier->left_wing.textures = flier->body.textures;
    flier->left_wing.more_pictures = 0;
    flier->right_wing.parts = CourseThirdRecord(race->course) + 10;
    flier->right_wing.lists = flier->body.lists;
    flier->right_wing.textures = flier->body.textures;
    flier->right_wing.more_pictures = 0;
    angle += course->start_turn;
    flier->turn = angle;
    TurnY(&flier->body.place, angle);
    flier->cleared_at_start = 0;
    PointTurn(&flapping_wings_offset, &flier->body.place, &from_start);
    flier->body.place.t.x = course->start_x + from_start.x;
    flier->body.place.t.z = course->start_z + from_start.z;
    flier->body.place.t.y = start.y + from_start.y;
    flier->set_at_start = 0x30;
    TaskSetEnd(LiftFlyerFree);
    TaskRunStep(LiftFlyerCarryLevel);
}
