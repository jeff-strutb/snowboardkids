/* A car of course 0 that drives off when the first rider comes near. */
#include "sbk2.h"

/* A model that stands somewhere, as the drawing routines take it. */
typedef struct Model {
    /* 0x00 */ Xform place;
    /* 0x20 */ u8 *parts;       /* its lists of drawings, 0x10 bytes for each model */
    /* 0x24 */ void *shapes;
    /* 0x28 */ void *pictures;
    /* 0x2C */ s32 more_pictures;
    /* 0x30 */ s32 matrix;
    /* 0x34 */ s32 pad34;
    /* 0x38 */ s32 pad38;
} Model; /* 0x3C */

typedef struct Race {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *riders;
    /* 0x14 */ u8 pad14[0x34];
    /* 0x48 */ Vec3i *spots;
    /* 0x4C */ u8 pad4C[0x10];
    /* 0x5C */ u8 course;
    /* 0x5D */ u8 pad5D[0x2];
    /* 0x5F */ u8 human_count;
} Race;

typedef struct Car {
    /* 0x00 */ Vec3i front;
    /* 0x0C */ Vec3i back;
    /* 0x18 */ Model body;
    /* 0x54 */ Model *wheels;
    /* 0x58 */ Xform axles[4];    /* the wheels, seen from the body */
    /* 0xD8 */ s16 leg;           /* of its way */
    /* 0xDA */ s16 roll;          /* of its wheels */
} Car;

typedef struct FloorSpot {
    s32 x, z;
} FloorSpot;

extern FloorSpot passing_car_way[];    /* the points of its way */

void TaskSetStep();
void TaskSetEnd();
void *CourseLoadPlainFile(s32 course);
void *CourseLoadThirdFile(s32 course);
u8 *CourseThirdRecord(s32 course);
void SeenModelShow(s32 view, Model *model);
void TaskRunStep();
void TurnX(Xform *m, u16 pitch);
void TurnY(Xform *m, u16 turn);
void TurnXY(Xform *m, u16 pitch, u16 turn);
void XformJoin(Xform *first, Xform *then, Xform *out);
s32 SquareRootLong(s64 square);
s16 DirectionBetween(s32 x, s32 z, s32 from_x, s32 from_z);
void PassingCarWait(Car *o);
void PassingCarDrive(Car *o);
void PassingCarEnd(Car *o);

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
    o->body.parts = CourseThirdRecord(race->course) + 9 * 0x10;
    o->body.shapes = CourseLoadPlainFile(race->course);
    o->body.pictures = CourseLoadThirdFile(race->course);
    o->body.more_pictures = 0;
    o->leg = 0;
    o->wheels = TaskGetBlock(4 * sizeof(Model));
    for (i = 0; i < 4; i++) {
        o->wheels[i].parts = CourseThirdRecord(race->course) + 10 * 0x10;
        o->wheels[i].shapes = o->body.shapes;
        o->wheels[i].pictures = o->body.pictures;
        o->wheels[i].more_pictures = 0;
        o->axles[i].t = race->spots[i + 4];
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
 * HOW: The front goes 0x10000 a frame to the next of three points; at the last it slows down by seven eighths of the
 *   way left at once. The back is drawn after it at a distance of 0x200000, which turns the car. The wheels on one
 *   side are turned round and roll the other way. It drives on while the race is paused.
 * Entry: the task. Exit: nothing.
 */
void PassingCarDrive(Car *o) {
    s32 dx;
    s32 dz;
    s32 length;
    s32 view;
    s32 i;

    dx = passing_car_way[o->leg].x - o->front.x;
    dz = passing_car_way[o->leg].z - o->front.z;
    length = SquareRootLong((s64)dx * dx + (s64)dz * dz);
    if (length > 0x10000) {
        dx = (s64)dx * 0x10000 / length;
        dz = (s64)dz * 0x10000 / length;
        o->roll += 0x40;
    } else if (o->leg != 2) {
        o->leg++;
    } else {
        dx -= dx >> 3;
        dz -= dz >> 3;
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
    TurnY(&o->body.place, DirectionBetween(o->front.x, o->front.z, o->back.x, o->back.z));
    o->body.place.t.x = (o->back.x - o->front.x) / 2 + o->front.x;
    o->body.place.t.y = (o->back.y - o->front.y) / 2 + o->front.y;
    o->body.place.t.z = (o->back.z - o->front.z) / 2 + o->front.z;
    for (view = 0; view < 4; view++) {
        SeenModelShow(view, &o->body);
        for (i = 0; i < 4; i++) {
            if (i < 2) {
                TurnX(&o->axles[i], o->roll);
            } else {
                TurnXY(&o->axles[i], -o->roll, 0x1000);
            }
            XformJoin(&o->axles[i], &o->body.place, &o->wheels[i].place);
            SeenModelShow(view, &o->wheels[i]);
        }
    }
}

/*
 * @routine 910BB7D0 PassingCarEnd
 * WHAT IT DOES: Gives back the memory of the car.
 * HOW: Frees the shapes, the pictures and the wheels.
 * Entry: the task. Exit: nothing.
 */
void PassingCarEnd(Car *o) {
    o->body.shapes = BlockFree(o->body.shapes);
    o->body.pictures = BlockFree(o->body.pictures);
    o->wheels = BlockFree(o->wheels);
}
