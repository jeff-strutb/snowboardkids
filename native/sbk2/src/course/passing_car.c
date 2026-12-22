/* A car of course 0 that drives off when the first rider comes near. */
#include "course_things.h"

typedef struct Car {
    /* 0x00 */ Vec3i front;
    /* 0x0C */ Vec3i back;
    /* 0x18 */ Model body;
    /* 0x54 */ Model wheels[4];
    /* 0x58 */ Xform axles[4];    /* the wheels, seen from the body */
    /* 0xD8 */ s16 leg;           /* of its way */
    /* 0xDA */ s16 roll;          /* of its wheels */
} Car;
TASK_FITS(Car);

enum { SPOT_WHEELS = 4 };         /* among the race's spots, four */

extern FloorSpot passing_car_way[];    /* the points of its way */

/*
 * @routine 910BB2B0 PassingCarLoad
 * WHAT IT DOES: Loads the car and its four wheels.
 * HOW: The wheels share the shapes and pictures of the body; where they sit is in the course's list of places. The
 *   course setup starts it on course 0.
 * Entry: the task. Exit: nothing.
 */
void PassingCarLoad(Car *o) {
    Race *race;
    s32 i;

    race = SceneMemory();
    o->body.lists = CourseThirdRecord(race->course) + 9;
    o->body.shapes = CourseLoadPlainFile(race->course);
    o->body.pictures = CourseLoadThirdFile(race->course);
    o->body.paint = NULL;
    o->leg = 0;
    for (i = 0; i < 4; i++) {
        o->wheels[i].lists = CourseThirdRecord(race->course) + 10;
        o->wheels[i].shapes = o->body.shapes;
        o->wheels[i].pictures = o->body.pictures;
        o->wheels[i].paint = NULL;
        o->axles[i].t = race->spots[SPOT_WHEELS + i];
    }
    TaskSetEnd(PassingCarEnd);
    TaskSetStep(PassingCarWait);
}

/*
 * @routine 910BB3D8 PassingCarWait
 * WHAT IT DOES: Waits for a player to come near, then puts the car on the road.
 * HOW: Near means on the piece of ground 0x3D or further.
 * Entry: the task. Exit: nothing.
 */
void PassingCarWait(Car *o) {
    Race *race;
    s32 i;

    if (!TickWhole()) {     /* nothing is seen of it, and it starts with a whole step */
        return;
    }
    race = SceneMemory();
    for (i = 0; i < race->human_count; i++) {
        if (race->riders[i].ground_cell >= 0x3D) {
            o->front.x = 0x1C84A5B9;
            o->front.y = 0x0B1F0000;
            o->front.z = 0x02C792C4;
            o->back.x = 0x1CE44F4D;
            o->back.y = 0x0B1F0000;
            o->back.z = 0x02E17D96;
            TaskRunStep(PassingCarDrive);
            break;
        }
    }
}

/*
 * @routine 910BB488 PassingCarDrive
 * WHAT IT DOES: Drives the car along its way and draws it.
 * HOW: The front goes 0x10000 a step to the next of three points; at the last it slows down by seven eighths of the
 *   way left at once. The back is drawn after it at a distance of 0x200000, which turns the car. The wheels on one
 *   side are turned round and roll the other way. It drives on while the race is paused.
 * Entry: the task. Exit: nothing.
 */
void PassingCarDrive(Car *o) {
    s32 dx;
    s32 dz;
    s32 length;
    s32 pace;
    s32 view;
    s32 i;

    dx = passing_car_way[o->leg].x - o->front.x;
    dz = passing_car_way[o->leg].z - o->front.z;
    length = SquareRootLong((s64)dx * dx + (s64)dz * dz);
    pace = TickPart(0x10000);
    if (length > pace) {
        dx = (s64)dx * pace / length;
        dz = (s64)dz * pace / length;
        o->roll += TickPart(0x40);
    } else if (o->leg != 2) {
        o->leg++;
    } else {
        dx -= TickKeep(dx, TICK_ONE >> 3);
        dz -= TickKeep(dz, TICK_ONE >> 3);
    }
    o->front.x += dx;
    o->front.z += dz;
    dx = o->back.x - o->front.x;
    dz = o->back.z - o->front.z;
    length = SquareRootLong((s64)dx * dx + (s64)dz * dz);
    dx = (s64)dx * 0x200000 / length;
    dz = (s64)dz * 0x200000 / length;
    o->back.x = dx + o->front.x;
    o->back.z = dz + o->front.z;
    TurnY(&o->body.at, DirectionBetween(o->front.x, o->front.z, o->back.x, o->back.z));
    o->body.at.t.x = (o->back.x - o->front.x) / 2 + o->front.x;
    o->body.at.t.y = (o->back.y - o->front.y) / 2 + o->front.y;
    o->body.at.t.z = (o->back.z - o->front.z) / 2 + o->front.z;
    for (i = 0; i < 4; i++) {
        if (i < 2) {
            TurnX(&o->axles[i], o->roll);
        } else {
            TurnXY(&o->axles[i], -o->roll, 0x1000);
        }
        XformJoin(&o->axles[i], &o->body.at, &o->wheels[i].at);
    }
    for (view = 0; view < VIEWS; view++) {
        SeenModelShow(view, &o->body);
        for (i = 0; i < 4; i++) {
            SeenModelShow(view, &o->wheels[i]);
        }
    }
}

/*
 * @routine 910BB7D0 PassingCarEnd
 * WHAT IT DOES: Gives back the memory of the car.
 * HOW: Frees the shapes and the pictures.
 * Entry: the task. Exit: nothing.
 */
void PassingCarEnd(Car *o) {
    o->body.shapes = BlockFree(o->body.shapes);
    o->body.pictures = BlockFree(o->body.pictures);
}
