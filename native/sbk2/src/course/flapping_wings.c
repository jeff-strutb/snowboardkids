/* The thing with two wings at the start of a course: how it is set up, and how
 * it flaps. lift_flyer.c is how it flies. */
#include "course_things.h"

extern Vec3i flapping_wings_offset; /* where it stands from the start */

/*
 * @routine 80044578 FlappingWingsDraw
 * WHAT IT DOES: Flaps the wings and draws the thing.
 * HOW: Each wing turns by a sine of the beat about its joint on the body, the right one the other way round.
 * Entry: its work. Exit: nothing.
 */
void FlappingWingsDraw(LiftFlyer *flier) {
    Xform joint;
    s32 i;

    flier->beat += TickPart(0x100);
    TurnZ(&joint, Sine(flier->beat) >> 5);
    joint.t.x = -0x8B6F6;
    joint.t.y = -0x67FF9;
    joint.t.z = 0xCB326;
    XformJoin(&joint, &flier->body.at, &flier->left_wing.at);
    TurnZ(&joint, -(Sine(flier->beat) >> 5));
    joint.t.x = 0x8B6F6;
    joint.t.y = -0x67FF9;
    joint.t.z = 0xCB326;
    XformJoin(&joint, &flier->body.at, &flier->right_wing.at);
    for (i = 0; i < VIEWS; i++) {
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
void FlappingWingsInit(LiftFlyer *flier) {
    Race *race;
    const CourseFacts *course;
    Vec3i start;
    Vec3i from_start;
    s32 angle;

    race = SceneMemory();
    angle = GroundChainEnd(&race->ground, &start) + 0x800;
    course = CourseFactsFind(race->course);
    flier->body.lists = CourseThirdRecord(race->course) + 1;
    flier->body.shapes = CourseLoadPlainFile(race->course);
    flier->body.pictures = CourseLoadThirdFile(race->course);
    flier->body.paint = NULL;
    flier->left_wing.lists = CourseThirdRecord(race->course) + 9;
    flier->left_wing.shapes = flier->body.shapes;
    flier->left_wing.pictures = flier->body.pictures;
    flier->left_wing.paint = NULL;
    flier->right_wing.lists = CourseThirdRecord(race->course) + 10;
    flier->right_wing.shapes = flier->body.shapes;
    flier->right_wing.pictures = flier->body.pictures;
    flier->right_wing.paint = NULL;
    angle += course->end_turn;
    flier->turn = angle;
    TurnY(&flier->body.at, angle);
    flier->pitch = 0;
    PointTurn(&flapping_wings_offset, &flier->body.at, &from_start);
    flier->body.at.t.x = course->end_x + from_start.x;
    flier->body.at.t.z = course->end_z + from_start.z;
    flier->body.at.t.y = start.y + from_start.y;
    flier->wait = 0x30;
    TaskSetEnd(LiftFlyerFree);
    TaskRunStep(LiftFlyerCarryLevel);
}
