/* The flying lift of the second course: a body with two beating wings that
 * takes a rider up at the end of a lap and sets him down at the start.
 * flapping_wings.c sets it up and draws it. */
#include "course_things.h"

extern Vec3i lift_flyer_speed; /* how far it flies in a step */

/* Hands the lift's place and pitch to its rider. */
static void LiftFlyerHold(LiftFlyer *o) {
    o->rider->lift_place = o->body.at.t;
    o->rider->lift_pitch = o->pitch;
}

/*
 * @routine 800447D4 LiftFlyerCarryLevel
 * WHAT IT DOES: The flying lift comes in level and carries its rider along.
 * HOW: Moves it forward by its turn, hands its place and pitch to the rider; after the wait it climbs for 180 steps.
 * Entry: the task. Exit: nothing.
 */
void LiftFlyerCarryLevel(LiftFlyer *o) {
    Vec3i step;
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        PointTurn(&lift_flyer_speed, &o->body.at, &step);
        o->body.at.t.x += TickPart(step.x);
        o->body.at.t.z += TickPart(step.z);
        LiftFlyerHold(o);
        if (TickLast()) {
            if (o->wait != 0) {
                o->wait--;
            } else {
                o->wait = 180;
                TaskSetStep(LiftFlyerClimb);
            }
        }
    }
    FlappingWingsDraw(o);
}

/*
 * @routine 80044888 LiftFlyerClimb
 * WHAT IT DOES: The flying lift climbs away.
 * HOW: Pitches up by 0x10 a step as far as 0x400; 18 steps before the end it sets bit 8 of the rider's lift flags.
 * Entry: the task. Exit: the rider's place, pitch and flags.
 */
void LiftFlyerClimb(LiftFlyer *o) {
    Vec3i step;
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        if (o->pitch != -0x400) {
            o->pitch -= TickPart(0x10);
        }
        TurnXY(&o->body.at, o->pitch, o->turn);
        PointTurn(&lift_flyer_speed, &o->body.at, &step);
        PlaceMove(&o->body.at.t, &step);
        LiftFlyerHold(o);
        if (TickLast()) {
            if (o->wait != 0) {
                o->wait--;
                if (o->wait == 18) {
                    o->rider->shell_touched |= 8;
                }
            } else {
                TaskSetStep(LiftFlyerToTop);
            }
        }
    }
    FlappingWingsDraw(o);
}

/*
 * @routine 80044990 LiftFlyerToTop
 * WHAT IT DOES: Moves the flying lift to the top of the course, ready to come in there.
 * HOW: Adds up the way it will fly while its speed falls to 0, and starts that far back, so that it stops at the right place.
 * Entry: the task. Exit: bit 2 of the rider's lift flags.
 */
void LiftFlyerToTop(LiftFlyer *o) {
    Vec3i step;
    Vec3i way;
    Race *race;
    const CourseFacts *facts;
    s32 i;

    race = SceneMemory();
    facts = CourseFactsFind(race->course);
    o->rider->shell_touched |= 2;
    o->pitch = -0x300;
    o->wait = 90;
    o->turn = 0x1000;
    TurnXY(&o->body.at, o->pitch, o->turn);
    o->body.at.t.x = facts->top.x - 0x300000;
    o->body.at.t.y = facts->top.y;
    o->body.at.t.z = facts->top.z + 0x200000;
    o->speed.x = o->speed.y = o->speed.z = 0;
    way.x = 0;
    way.y = 0;
    way.z = 0;
    for (i = 0; i < 90; i++) {
        o->speed.z += 0x2000;
        way.z += o->speed.z;
    }
    PointTurn(&way, &o->body.at, &step);
    o->body.at.t.x -= step.x;
    o->body.at.t.y -= step.y;
    o->body.at.t.z -= step.z;
    DrawCut(&o->body);
    DrawCut(&o->left_wing);
    DrawCut(&o->right_wing);
    TaskRunStep(LiftFlyerArrive);
}

/*
 * @routine 80044AB8 LiftFlyerArrive
 * WHAT IT DOES: The flying lift comes in at the top of the course.
 * HOW: Its speed falls by 0x2000 a step; when it is slow it levels out. At rest it sets bit 4 of the rider's lift flags.
 * Entry: the task. Exit: the rider's place, pitch and flags.
 */
void LiftFlyerArrive(LiftFlyer *o) {
    Vec3i step;
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        if (o->speed.z <= 0x20000) {
            if (o->pitch != 0) {
                o->pitch += TickPart(0x40);
            }
            TurnXY(&o->body.at, o->pitch, o->turn);
        }
        PointTurn(&o->speed, &o->body.at, &step);
        PlaceMove(&o->body.at.t, &step);
        LiftFlyerHold(o);
        if (TickLast()) {
            if (o->speed.z != 0) {
                o->speed.z -= 0x2000;
            } else {
                o->wait = 4;
                o->rider->shell_touched |= 4;
                TaskSetStep(LiftFlyerHover);
            }
        }
    }
    FlappingWingsDraw(o);
}

/*
 * @routine 80044BBC LiftFlyerHover
 * WHAT IT DOES: The flying lift hangs still for a moment while the rider lets go.
 * HOW: Goes on giving him its place until the wait is over.
 * Entry: the task. Exit: nothing.
 */
void LiftFlyerHover(LiftFlyer *o) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        if (TickLast()) {
            o->wait--;
            if (o->wait == 0) {
                TaskSetStep(LiftFlyerDrop);
            }
        }
        LiftFlyerHold(o);
    }
    FlappingWingsDraw(o);
}

/*
 * @routine 80044C38 LiftFlyerDrop
 * WHAT IT DOES: The flying lift, empty now, drops out of sight.
 * HOW: Falls faster and faster and ends when its speed is past -0x100000.
 * Entry: the task. Exit: nothing.
 */
void LiftFlyerDrop(LiftFlyer *o) {
    Race *race;

    race = SceneMemory();
    if (race->paused == 0) {
        if (TickWhole()) {
            o->speed.y -= 0x8000;
            if (o->speed.y < -0x100000) {
                TaskEnd();
            }
        }
        o->body.at.t.y += TickPart(o->speed.y);
    }
    FlappingWingsDraw(o);
}

/*
 * @routine 80044CA4 LiftFlyerFree
 * WHAT IT DOES: Gives back what the flying lift had loaded.
 * HOW: Frees the two files its pieces share.
 * Entry: the task. Exit: nothing.
 */
void LiftFlyerFree(LiftFlyer *o) {
    o->body.shapes = BlockFree(o->body.shapes);
    o->body.pictures = BlockFree(o->body.pictures);
}

/*
 * @routine 80044CDC LiftFlyerMake
 * WHAT IT DOES: Sends the flying lift for a rider.
 * HOW: Makes its task.
 * Entry: the rider. Exit: the task's work, or NULL when there is no room.
 */
LiftFlyer *LiftFlyerMake(Player *rider) {
    LiftFlyer *o;

    o = TaskStart(FlappingWingsInit, 0, 0, 0x32);
    if (o != NULL) {
        o->rider = rider;
    }
    return o;
}
