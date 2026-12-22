/* The flight over the course under the cursor: the view follows the course from one
 * piece of its ground to the next, down for a while and then back up. */
#include "sbk2.h"
#include "menu.h"

#define COURSE_VIEW 2     /* which of the scene's views shows the course */
#define TALL_COURSE 5     /* flown over higher at first */
#define NEAR_COURSE 9     /* flown over lower */
#define WHOLE_TURN 0x2000
#define LOOK_AHEAD 0x5000 /* how far before the model the view looks */
#define MOST_DROP 0x24CC0 /* the height falls no faster than this in a step */
#define CHOSEN(scene) ((scene)->courses[(scene)->cursor])

typedef struct Flight {
    /* 0x00 */ Vec3i pos;
    /* 0x0C */ Vec3i look;
    /* 0x18 */ Ground ground;
    /* 0x2C */ Actor *model;
    /* 0x30 */ Xform place;
    /* 0x50 */ u16 look_segment;
    /* 0x52 */ u16 segment;
    /* 0x54 */ u16 search_turn; /* where CourseFlightGroundTop begins */
    /* 0x56 */ u16 turn;
    /* 0x5A */ u16 turn_to;
    /* 0x5C */ s32 speed;
    /* 0x60 */ s32 distance;
    /* 0x64 */ s32 height;
    /* 0x68 */ s32 height2; /* over the tall course, where it changes */
    /* 0x6C */ s16 step;
    /* 0x72 */ u16 timer;
    /* 0x74 */ u16 lift;    /* steps until height2 stops changing */
    /* 0x76 */ u8 way;      /* which way round it turns */
} Flight;
TASK_FITS(Flight);

extern const u16 course_flight_frames[];  /* how many steps the flight down takes, by course */
extern const u8 course_flight_starts[];   /* the piece of ground it starts from, by course */

/*
 * @routine 8001F6A0 CourseFlightInit
 * WHAT IT DOES: Starts the flight over the course under the cursor.
 * HOW: Sets where it begins and how high it goes, makes the model that is flown and asks for the course's ground.
 * Entry: the task's work. Exit: nothing.
 */
void CourseFlightInit(Flight *self) {
    CourseSelect *scene;

    scene = SceneMemory();
    self->segment = course_flight_starts[CHOSEN(scene)];
    self->pos.x = self->pos.y = self->pos.z = 0;
    self->turn = 0;
    self->model = ActorMakePlain(6, &scene->views[COURSE_VIEW]);
    self->look_segment = course_flight_starts[CHOSEN(scene)];
    self->speed = 0x2E000;
    self->distance = 0x800000;
    self->look.x = self->look.y = self->look.z = 0;
    self->search_turn = 0;
    self->lift = 0;
    self->height = 0xA00000;
    self->height2 = 0xA00000;
    if (CHOSEN(scene) == NEAR_COURSE) {
        self->height -= 0x500000;
    } else if (CHOSEN(scene) == TALL_COURSE) {
        self->lift = 480;
    }
    self->timer = 0;
    self->ground.file = CourseLoadFirstFile(CHOSEN(scene));
    TaskSetEnd(CourseFlightEnd);
    TaskSetStep(CourseFlightPlace);
}

/*
 * Turns the flight a little to where it aims: how far is settled for a whole step.
 */
static void CourseFlightTurn(Flight *self) {
    s16 now;
    s16 aim;
    s16 away;

    now = self->turn;
    aim = self->turn_to;
    if (now == aim) {
        return;
    }
    if (TickWhole()) {
        away = __builtin_abs(now - aim);
        if (away >= 0x100) {
            self->step = 6;
        } else if (away < 2) {
            self->step = away;
        } else {
            self->step = 2;
        }
    }
    if (self->way != 0) {
        self->turn -= TickPart(self->step);
    } else {
        self->turn += TickPart(self->step);
    }
    self->turn &= WHOLE_TURN - 1;
}

/*
 * Gives the view its place: some way behind the flight, looking at the point ahead.
 */
static void CourseFlightSee(Flight *self) {
    Xform out;
    Xform tilt;
    Xform facing;
    CourseSelect *scene;

    scene = SceneMemory();
    XformLookAt(&self->look, &self->pos, &facing);
    tilt = identity_matrix;
    tilt.t.z = self->distance;
    XformJoin(&tilt, &facing, &out);
    ViewGroupSetCamera(scene->views[COURSE_VIEW].group, &out);
}

/*
 * @routine 8001F7C8 CourseFlightPlace
 * WHAT IT DOES: Puts the view over the start of the course.
 * HOW: Finds the parts of the ground, stands over the end of the first piece facing along it, and looks at a point further on.
 * Entry: the task's work. Exit: nothing.
 */
void CourseFlightPlace(Flight *self) {
    Vec3i from;
    Vec3i to;
    CourseSelect *scene;

    if (!TickLast()) {
        return;
    }
    scene = SceneMemory();
    GroundInit(&self->ground);
    GroundCellEnds(&self->ground, self->segment, &from, &to);
    self->place = identity_matrix;
    self->pos = to;
    self->pos.y = GroundFloorHeight(&self->ground, self->segment, &self->pos);
    if (CHOSEN(scene) == TALL_COURSE) {
        self->pos.y += self->height2;
    } else {
        self->pos.y += self->height;
    }
    self->place.t = self->pos;
    TurnY(&self->place, self->turn);
    ActorSetPlace(self->model, &self->place);
    ActorPlay(self->model, 0x90);
    self->turn = (DirectionBetween(from.x, from.z, to.x, to.z) - 0x1000) & (WHOLE_TURN - 1);
    self->turn_to = self->turn;
    self->way = 0;
    self->look.x = (Sine(self->turn) * LOOK_AHEAD / 0x2000) << 8;
    self->look.z = (Cosine(self->turn) * LOOK_AHEAD / 0x2000) << 8;
    self->look.x += self->pos.x;
    self->look.z += self->pos.z;
    self->look_segment = GroundCellFind(&self->ground, self->look_segment, &self->look);
    self->look.y = GroundFloorHeight(&self->ground, self->look_segment, &self->look);
    self->look.y += self->height;
    CourseFlightSee(self);
    DrawCut(&scene->views[COURSE_VIEW]);
    TaskSetStep(CourseFlightDown);
}

/*
 * @routine 8001FA00 CourseFlightDown
 * WHAT IT DOES: Flies down the course, one tick of it.
 * HOW: Turns a little toward the way the piece of ground leads, moves on, and aims anew when it comes to another piece. The height follows the ground but falls only slowly. After as many steps as the course is given it stops.
 * Entry: the task's work. Exit: nothing.
 */
void CourseFlightDown(Flight *self) {
    Vec3i from;
    Vec3i to;
    CourseSelect *scene;
    s32 frames;
    s32 left;
    s32 low;
    s32 y;
    u16 next;

    scene = SceneMemory();
    if (self->lift != 0) {
        left = self->lift - 1;
        if (left < 270) {
            self->height2 += TickPart(0x2000);
        }
        if (TickLast()) {
            self->lift = left;
        }
    }
    CourseFlightTurn(self);
    from.x = (Sine(self->turn) * (self->speed >> 8) / 0x2000) << 8;
    from.z = (Cosine(self->turn) * (self->speed >> 8) / 0x2000) << 8;
    self->pos.x -= TickPart(from.x);
    self->pos.z -= TickPart(from.z);
    next = GroundCellFind(&self->ground, self->segment, &self->pos);
    if (next != self->segment && TickLast()) {
        self->segment = next;
        GroundCellEnds(&self->ground, self->segment, &from, &to);
        self->turn_to = (DirectionBetween(from.x, from.z, self->pos.x, self->pos.z) - 0x1000) & (WHOLE_TURN - 1);
        if (((self->turn_to - self->turn) & (WHOLE_TURN - 1)) > WHOLE_TURN / 2) {
            self->way = 1;
        } else {
            self->way = 0;
        }
    }
    if (CHOSEN(scene) == TALL_COURSE) {
        low = self->pos.y - self->height2 - TickPart(MOST_DROP);
    } else {
        low = self->pos.y - self->height - TickPart(MOST_DROP);
    }
    y = GroundFloorHeight(&self->ground, next, &self->pos);
    self->pos.y = low;
    if (low < y) {
        self->pos.y = y;
    }
    if (CHOSEN(scene) == TALL_COURSE) {
        self->pos.y += self->height2;
    } else {
        self->pos.y += self->height;
    }
    self->place.t = self->pos;
    TurnY(&self->place, self->turn);
    ActorSetPlace(self->model, &self->place);
    self->look.x = (Sine(self->turn) * LOOK_AHEAD / 0x2000) << 8;
    self->look.z = (Cosine(self->turn) * LOOK_AHEAD / 0x2000) << 8;
    self->look.x += self->pos.x;
    self->look.z += self->pos.z;
    low = self->look.y - self->height - TickPart(MOST_DROP);
    self->look_segment = GroundCellFind(&self->ground, self->look_segment, &self->look);
    self->look.y = GroundFloorHeight(&self->ground, self->look_segment, &self->look);
    if (self->look.y < low) {
        self->look.y = low;
    }
    self->look.y += self->height;
    CourseFlightSee(self);
    frames = course_flight_frames[CHOSEN(scene)];
    if (self->timer < frames && TickLast()) {
        self->timer++;
        if (self->timer == frames) {
            self->timer = 0;
            if (CHOSEN(scene) == TALL_COURSE) {
                self->lift = 270;
            }
            TaskSetStep(CourseFlightRestLow);
        }
    }
}

/*
 * @routine 8001FE64 CourseFlightRestLow
 * WHAT IT DOES: Stands still at the lower end of the flight.
 * HOW: For 150 steps.
 * Entry: the task's work. Exit: nothing.
 */
void CourseFlightRestLow(Flight *self) {
    if (!TickLast()) {
        return;
    }
    self->timer++;
    if (self->timer == 150) {
        self->timer = 0;
        TaskSetStep(CourseFlightTurnBack);
    }
}

/*
 * @routine 8001FEB4 CourseFlightTurnBack
 * WHAT IT DOES: Turns round for the flight back up.
 * HOW: Half a turn at once; the view stays where it is, since it still looks at the same point. The way to turn from there is the shorter one toward the near end of the piece of ground.
 * Entry: the task's work. Exit: nothing.
 */
void CourseFlightTurnBack(Flight *self) {
    Vec3i from;
    Vec3i to;

    if (!TickLast()) {
        return;
    }
    self->segment = GroundCellFind(&self->ground, self->segment, &self->pos);
    GroundCellEnds(&self->ground, self->segment, &from, &to);
    self->turn_to = (DirectionBetween(to.x, to.z, self->pos.x, self->pos.z) - 0x1000) & (WHOLE_TURN - 1);
    self->turn = (self->turn + WHOLE_TURN / 2) & (WHOLE_TURN - 1);
    if (((self->turn_to - self->turn) & (WHOLE_TURN - 1)) > WHOLE_TURN / 2) {
        self->way = 1;
    } else {
        self->way = 0;
    }
    CourseFlightSee(self);
    TaskSetStep(CourseFlightUp);
}

/*
 * @routine 8001FFE4 CourseFlightUp
 * WHAT IT DOES: Flies back up the course, one tick of it.
 * HOW: Like the flight down, but it aims at the other end of each piece of ground and looks backward. It ends when the point looked at comes to the piece before the first.
 * Entry: the task's work. Exit: nothing.
 */
void CourseFlightUp(Flight *self) {
    Vec3i from;
    Vec3i to;
    CourseSelect *scene;
    s32 low;
    s32 y;
    u16 next;
    s16 back;

    scene = SceneMemory();
    if (self->lift != 0) {
        self->height2 -= TickPart(0x2000);
        if (TickLast()) {
            self->lift--;
        }
    }
    CourseFlightTurn(self);
    from.x = (Sine(self->turn) * (self->speed >> 8) / 0x2000) << 8;
    from.z = (Cosine(self->turn) * (self->speed >> 8) / 0x2000) << 8;
    self->pos.x -= TickPart(from.x);
    self->pos.z -= TickPart(from.z);
    next = GroundCellFind(&self->ground, self->segment, &self->pos);
    if (next != self->segment && TickLast()) {
        self->segment = next;
        GroundCellEnds(&self->ground, self->segment, &from, &to);
        self->turn_to = (DirectionBetween(to.x, to.z, self->pos.x, self->pos.z) - 0x1000) & (WHOLE_TURN - 1);
        if (((self->turn_to - self->turn) & (WHOLE_TURN - 1)) > WHOLE_TURN / 2) {
            self->way = 1;
        } else {
            self->way = 0;
        }
    }
    if (CHOSEN(scene) == TALL_COURSE) {
        low = self->pos.y - self->height2 - TickPart(MOST_DROP);
    } else {
        low = self->pos.y - self->height - TickPart(MOST_DROP);
    }
    y = GroundFloorHeight(&self->ground, next, &self->pos);
    self->pos.y = low;
    if (low < y) {
        self->pos.y = y;
    }
    if (CHOSEN(scene) == TALL_COURSE) {
        self->pos.y += self->height2;
    } else {
        self->pos.y += self->height;
    }
    self->place.t = self->pos;
    TurnY(&self->place, self->turn);
    ActorSetPlace(self->model, &self->place);
    back = (self->turn + WHOLE_TURN / 2) & (WHOLE_TURN - 1);
    self->look.x = (Sine(back) * LOOK_AHEAD / 0x2000) << 8;
    self->look.z = (Cosine(back) * LOOK_AHEAD / 0x2000) << 8;
    self->look.x += self->pos.x;
    self->look.z += self->pos.z;
    low = self->look.y - self->height - TickPart(MOST_DROP);
    self->look_segment = GroundCellFind(&self->ground, self->look_segment, &self->look);
    self->look.y = GroundFloorHeight(&self->ground, self->look_segment, &self->look);
    if (self->look.y < low) {
        self->look.y = low;
    }
    self->look.y += self->height;
    CourseFlightSee(self);
    if (TickLast() && self->look_segment == course_flight_starts[CHOSEN(scene)] - 1) {
        self->timer = 0;
        TaskSetStep(CourseFlightRestHigh);
    }
}

/*
 * @routine 80020418 CourseFlightRestHigh
 * WHAT IT DOES: Stands still at the upper end, then turns round and flies down again.
 * HOW: After 90 steps, by half a turn at once.
 * Entry: the task's work. Exit: nothing.
 */
void CourseFlightRestHigh(Flight *self) {
    Vec3i from;
    Vec3i to;
    CourseSelect *scene;

    if (!TickLast()) {
        return;
    }
    scene = SceneMemory();
    self->timer++;
    if (self->timer == 90) {
        self->timer = 0;
        self->segment = GroundCellFind(&self->ground, self->segment, &self->pos);
        GroundCellEnds(&self->ground, self->segment, &from, &to);
        self->turn_to = (DirectionBetween(from.x, from.z, self->pos.x, self->pos.z) - 0x1000) & (WHOLE_TURN - 1);
        self->turn = (self->turn + WHOLE_TURN / 2) & (WHOLE_TURN - 1);
        self->way = 0;
        if (((self->turn_to - self->turn) & (WHOLE_TURN - 1)) > WHOLE_TURN / 2) {
            self->way = 1;
        }
        TaskSetStep(CourseFlightDown);
        if (CHOSEN(scene) == TALL_COURSE) {
            self->lift = 480;
        }
    }
}

/*
 * @routine 80020528 CourseFlightEnd
 * WHAT IT DOES: Clears up after the flight.
 * HOW: Gives the ground's file back and ends the model.
 * Entry: the task's work. Exit: nothing.
 */
void CourseFlightEnd(Flight *self) {
    self->ground.file = BlockFree(self->ground.file);
    ActorFree(self->model);
}

/*
 * @routine 8002055C CourseFlightGroundTop
 * WHAT IT DOES: Finds the highest ground round the point the view looks at. Nothing is known to reach it.
 * HOW: Asks the ground at four points a quarter turn apart, further out on one course.
 * Entry: the task's work. Exit: the height, at least that of the point looked at.
 */
s32 CourseFlightGroundTop(Flight *self) {
    Vec3i at;
    CourseSelect *scene;
    s32 top;
    s32 y;
    s32 reach;
    s32 i;
    s16 turn;

    scene = SceneMemory();
    top = self->look.y;
    turn = (self->search_turn - 0x400) & (WHOLE_TURN - 1);
    reach = 0x500;
    if (CHOSEN(scene) == NEAR_COURSE) {
        reach = 0x5000;
    }
    for (i = 0; i < 4; i++) {
        turn = (turn + WHOLE_TURN / 4) & (WHOLE_TURN - 1);
        at.x = (Sine(turn) * reach / 0x2000) << 8;
        at.z = (Cosine(turn) * reach / 0x2000) << 8;
        at.x += self->look.x;
        at.z += self->look.z;
        y = GroundFloorHeight(&self->ground, GroundCellFind(&self->ground, self->look_segment, &at), &at);
        if (top < y) {
            top = y;
        }
    }
    return top;
}
