/* The gate at the start: its frame, the bar that opens when the race begins,
 * and the lamps. */
#include "course_things.h"

enum { GATE_WAIT = 0, GATE_OPENS = 1, GATE_STAYS = 2, GATE_CLOSES = 3, GATE_DONE = 4 };

typedef struct StartGate {
    /* 0x00 */ Model frame;
    /* 0x3C */ Model bar;
    /* 0x78 */ Model lamps;
    /* 0xB4 */ s16 angle;
    /* 0xB6 */ s16 state;
    /* 0xB8 */ s16 wait;
} StartGate;
TASK_FITS(StartGate);

extern Vec3i start_gate_offset;

/*
 * @routine 800409B4 StartGateInit
 * WHAT IT DOES: Puts the gate up at the course's start.
 * HOW: The ground gives the height and the direction, the course's record the place and a turn of its own. The bar and the lamps hang from the frame.
 * Entry: its work. Exit: nothing.
 */
void StartGateInit(StartGate *gate) {
    Race *race;
    const CourseFacts *course;
    Xform hang;
    Vec3i start;
    u16 angle;

    race = SceneMemory();
    course = CourseFactsFind(race->course);
    gate->frame.lists = CourseThirdRecord(race->course) + 5;
    gate->frame.shapes = CourseLoadPlainFile(race->course);
    gate->frame.pictures = CourseLoadThirdFile(race->course);
    gate->frame.paint = NULL;
    angle = GroundChainEnd(&race->ground, &start);
    TurnY(&gate->frame.at, angle + course->end_turn);
    PointTurnY(&start_gate_offset, angle + course->end_turn, &gate->frame.at.t);
    gate->frame.at.t.x += course->end_x;
    gate->frame.at.t.z += course->end_z;
    gate->frame.at.t.y = start.y;
    gate->bar.lists = CourseThirdRecord(race->course) + 6;
    gate->bar.shapes = gate->frame.shapes;
    gate->bar.pictures = gate->frame.pictures;
    gate->bar.paint = NULL;
    hang = identity_matrix;
    hang.t.y = 0x180000;
    XformJoin(&hang, &gate->frame.at, &gate->bar.at);
    gate->lamps.shapes = gate->frame.shapes;
    gate->lamps.pictures = gate->frame.pictures;
    gate->lamps.paint = NULL;
    hang.t.y = 0x160000;
    hang.t.z = 0xA3333;
    XformJoin(&hang, &gate->frame.at, &gate->lamps.at);
    gate->angle = 0;
    gate->state = GATE_WAIT;
    TaskSetEnd(StartGateFree);
    TaskSetStep(StartGateRun);
}

/*
 * @routine 80040B4C StartGateRun
 * WHAT IT DOES: Opens the gate's bar when the riders are let on the course, closes it again and draws the gate.
 * HOW: The bar turns by 0x80 a step up to a quarter less a half, waits ten steps and comes back twice as fast. The lamps have another model at the last step of the signal.
 * Entry: its work. Exit: nothing.
 */
void StartGateRun(StartGate *gate) {
    Race *race;
    Xform hang;
    s32 i;

    race = SceneMemory();
    switch (gate->state) {
    case GATE_WAIT:
        if (!TickWhole() || race->lift != LIFT_TAKEN) {
            break;
        }
        gate->state++;
        SoundAt(&gate->frame.at.t, 0xA);
        /* it opens in this step already */
    case GATE_OPENS:
        if (race->paused == 0) {
            gate->angle -= TickPart(0x80);
        }
        if (gate->angle == -0x800) {
            gate->state++;
            gate->wait = 10;
        }
        TurnZ(&hang, gate->angle);
        hang.t.x = 0;
        hang.t.y = 0xC0000;
        hang.t.z = 0;
        XformJoin(&hang, &gate->frame.at, &gate->bar.at);
        break;
    case GATE_STAYS:
        if (TickLast()) {
            if (race->paused == 0) {
                gate->wait--;
            }
            if (gate->wait == 0) {
                gate->state++;
            }
        }
        break;
    case GATE_CLOSES:
        if (race->paused == 0) {
            gate->angle += TickPart(0x100);
        }
        if (gate->angle == 0) {
            gate->state++;
        }
        TurnZ(&hang, gate->angle);
        hang.t.x = 0;
        hang.t.y = 0xC0000;
        hang.t.z = 0;
        XformJoin(&hang, &gate->frame.at, &gate->bar.at);
        break;
    case GATE_DONE:
        if (race->lift != LIFT_TAKEN) {
            gate->state = GATE_WAIT;
        }
        break;
    }
    if (race->lift == LIFT_TAKEN) {
        gate->lamps.lists = CourseThirdRecord(race->course) + 7;
    } else {
        gate->lamps.lists = CourseThirdRecord(race->course) + 8;
    }
    for (i = 0; i < VIEWS; i++) {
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
    gate->frame.shapes = BlockFree(gate->frame.shapes);
    gate->frame.pictures = BlockFree(gate->frame.pictures);
}
