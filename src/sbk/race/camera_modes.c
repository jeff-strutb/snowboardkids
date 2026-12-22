/* The camera's modes: the ride behind a rider, the view before the start, the
 * turn around him at the goal, and the slides between two given views. Each
 * mode has a routine that starts it; most run the mode's own routine at once
 * and leave it in the camera for the next frames. */
#include "sbk.h"

typedef struct Camera {
    u16 rider;               /* 0x00: the one it follows */
    u16 mode;                /* 0x02 */
    s16 pitch;               /* 0x04 */
    s16 yaw;                 /* 0x06 */
    s16 roll;                /* 0x08 */
    Vec3i target;            /* 0x0C: what it looks at */
    Vec3i eye;               /* 0x18: where it is */
    s32 nearer;              /* 0x24: how much closer than usual */
    s32 raise;               /* 0x28: how far it is moved along its own up */
    void (*update)(void);    /* 0x2C */
    Xform view;              /* 0x30: from the course to the view */
    Mtx facing;              /* 0x50: turns flat things to the view */
    s16 pad90;
    s16 angle;               /* 0x92: around the target */
    Vec3i ear;               /* 0x94: where sounds are heard from */
    s16 timer;               /* 0xA0 */
    s16 padA2;
    s32 speed;               /* 0xA4 */
    s32 height;              /* 0xA8 */
    s8 shown;               /* 0xAC */
} Camera; /* 0xB0 */

typedef struct {
    u8 pad00[0x2C];
    Vec3i eye;               /* 0x2C: where the camera goes for the start */
    u8 pad38[0x10];
} CourseViews; /* 0x48 */

typedef struct {
    s16 frames;              /* how long it moves */
    Vec3i from;              /* 0x04 */
    s16 from_pitch;          /* 0x10 */
    s16 from_yaw;            /* 0x12 */
    Vec3i to;                /* 0x14 */
    s16 to_pitch;            /* 0x20 */
    s16 to_yaw;              /* 0x22 */
} Slide; /* 0x24 */

extern CourseViews course_info[];
extern s16 camera_goal_turns[];       /* turns to try around a finished rider */
extern u8 camera_goal_eighths[];        /* the eighth of the circle each lies in */
extern Slide camera_slides[];     /* one for each mode from 8 on */
extern Camera *current_camera;     /* the camera being run */
extern s32 camera_fixed_x;         /* where the standing camera is */
extern s32 camera_fixed_y;
extern s32 camera_fixed_z;
extern s16 course;         /* the course */
extern s8 rider_count;          /* how many ride */
extern u8 race_paused;          /* the race is paused */
extern s32 scene_signal;         /* what the race waits for, one bit each */

s32 DirectionOfLine(s32 dx, s32 dz);
s32 DirectionBetween(s32 x0, s32 z0, s32 x1, s32 z1);
void CameraViewByAngles(void);
void CameraViewByTarget(void);
void CameraViewByTargetChase(void);
s32 GroundCellFind(s32 node, s32 x, s32 z);
s32 GroundHeight(s16 node, s32 x, s32 z);
s32 Sine(s16 angle);
s32 Cosine(s16 angle);
void TurnY(Xform *m, s16 turn);
void TurnPoint(Xform *m, Vec3i *in, Vec3i *out);
s32 SquareRoot(s64 square);
void CameraChaseRun(void);
void CameraStartRun(void);
void CameraWatchRun(void);
void CameraGoalRun(void);
void CameraGoalOrbit(void);
void CameraFixedRun(void);

/*
 * @routine 8006E2B4 CameraIdleInit
 * WHAT IT DOES: Mode 0: the camera is left as it is.
 * HOW: Empty; it is the first entry of the table of modes.
 * Entry: nothing. Exit: nothing.
 */
void CameraIdleInit(void) {
}

/*
 * @routine 8006E2BC CameraIdleRun
 * WHAT IT DOES: Nothing. Nothing is known to reach it.
 * HOW: Empty, like the routine before it.
 * Entry: nothing. Exit: nothing.
 */
void CameraIdleRun(void) {
}

/*
 * @routine 8006E2C4 CameraChaseInit
 * WHAT IT DOES: Mode 1: puts the camera behind the rider and follows him.
 * HOW: The eye goes 0x400000 back from the rider, turned as he is; with bit
 *   10 of flags he rides the other way round and it goes to the other side.
 *   Then the following routine is set and run once.
 * Entry: the camera in current_camera. Exit: nothing.
 */
void CameraChaseInit(void) {
    Xform m;
    Vec3i in;
    Vec3i out;

    in.y = 0;
    in.x = 0;
    in.z = 0x400000;
    if ((riders[current_camera->rider].flags & 0x400) != 0) {
        in.z = -0x400000;
    }
    TurnY(&m, riders[current_camera->rider].heading);
    TurnPoint(&m, &in, &out);
    current_camera->target.x = riders[current_camera->rider].above.x;
    current_camera->target.y = riders[current_camera->rider].above.y;
    current_camera->target.z = riders[current_camera->rider].above.z;
    current_camera->eye.x = riders[current_camera->rider].above.x + out.x;
    current_camera->eye.y = riders[current_camera->rider].above.y + out.y;
    current_camera->eye.z = riders[current_camera->rider].above.z + out.z;
    current_camera->ear.x = riders[current_camera->rider].pos.x;
    current_camera->ear.y = riders[current_camera->rider].pos.y;
    current_camera->ear.z = riders[current_camera->rider].pos.z;
    current_camera->nearer = 0;
    current_camera->raise = 0x12C0000;
    current_camera->update = CameraChaseRun;
    current_camera->update();
}

/*
 * @routine 8006E534 CameraChaseRun
 * WHAT IT DOES: Follows the rider like something pulled on a string.
 * HOW: The target goes half the way to the rider. The eye stays where it is
 *   unless it is too close or too far: first it is kept 0x400000 away along
 *   the ground, then between 0x458000 and 0x460000 in all, less what nearer
 *   takes off. It is held 0x40000 under the ground's height at least, unless
 *   bit 12 of flags is set. With bit 11 set, raise sinks to 0 and nearer
 *   grows to 0x280000, a sixth of the way each frame.
 * Entry: the camera in current_camera. Exit: nothing.
 */
void CameraChaseRun(void) {
    s32 level;
    s32 dx;
    s32 dy;
    s32 dz;
    s32 x;
    s32 y;
    s32 z;
    s32 distance;

    if (race_paused == 0) {
        current_camera->target.x += (riders[current_camera->rider].above.x - current_camera->target.x) >> 1;
        current_camera->target.y += (riders[current_camera->rider].above.y - current_camera->target.y) >> 1;
        current_camera->target.z += (riders[current_camera->rider].above.z - current_camera->target.z) >> 1;
        x = current_camera->eye.x;
        y = current_camera->eye.y;
        z = current_camera->eye.z;
        dx = current_camera->target.x - current_camera->eye.x;
        dy = current_camera->target.y - current_camera->eye.y;
        dz = current_camera->target.z - current_camera->eye.z;
        distance = SquareRoot((s64)dx * dx + (s64)dz * dz);
        if (distance == 0) {
            distance = 1;
            dz = 1;
        }
        if (distance < 0x400000) {
            dx = (s64)dx * 0x400000 / distance;
            dz = (s64)dz * 0x400000 / distance;
            x = current_camera->target.x - dx;
            z = current_camera->target.z - dz;
        }
        distance = SquareRoot((s64)dx * dx + (s64)dy * dy + (s64)dz * dz);
        if (0x460000 - current_camera->nearer < distance) {
            dx = (s64)dx * (0x460000 - current_camera->nearer) / distance;
            dy = (s64)dy * (0x460000 - current_camera->nearer) / distance;
            dz = (s64)dz * (0x460000 - current_camera->nearer) / distance;
            x = current_camera->target.x - dx;
            y = current_camera->target.y - dy;
            z = current_camera->target.z - dz;
        } else if (distance < 0x458000 - current_camera->nearer) {
            dx = (s64)dx * (0x458000 - current_camera->nearer) / distance;
            dy = (s64)dy * (0x458000 - current_camera->nearer) / distance;
            dz = (s64)dz * (0x458000 - current_camera->nearer) / distance;
            x = current_camera->target.x - dx;
            y = current_camera->target.y - dy;
            z = current_camera->target.z - dz;
        }
        if ((riders[current_camera->rider].flags & 0x1000) == 0) {
            level = GroundCellFind(riders[current_camera->rider].path_piece, x, z);
            level = GroundHeight(level, x, z) - 0x40000;
            if (y < level) {
                y = level;
            }
        }
        current_camera->eye.x += x - current_camera->eye.x;
        current_camera->eye.y += y - current_camera->eye.y;
        current_camera->eye.z += z - current_camera->eye.z;
        level = 0x12C0000;
        if ((riders[current_camera->rider].flags & 0x800) != 0) {
            level = 0;
        }
        level -= current_camera->raise;
        if (level > 0x96000) {
            level = 0x96000;
        }
        if (level < 0) {
            level /= 6;
        }
        current_camera->raise += level;
        level = 0;
        if ((riders[current_camera->rider].flags & 0x800) != 0) {
            level = 0x280000;
        }
        level -= current_camera->nearer;
        if (level < -0x14000) {
            level = -0x14000;
        }
        if (level > 0) {
            level /= 6;
        }
        current_camera->nearer += level;
    }
    current_camera->ear.x = riders[current_camera->rider].pos.x;
    current_camera->ear.y = riders[current_camera->rider].pos.y;
    current_camera->ear.z = riders[current_camera->rider].pos.z;
    CameraViewByTargetChase();
}

/*
 * @routine 8006EC64 CameraFrozenInit
 * WHAT IT DOES: Mode 2: the camera is left as it is.
 * HOW: Empty; it is the third entry of the table of modes.
 * Entry: nothing. Exit: nothing.
 */
void CameraFrozenInit(void) {
}

/*
 * @routine 8006EC6C CameraFrozenRun
 * WHAT IT DOES: Nothing. Nothing is known to reach it.
 * HOW: Empty, like the routine before it.
 * Entry: nothing. Exit: nothing.
 */
void CameraFrozenRun(void) {
}

/*
 * @routine 8006EC74 CameraStartInit
 * WHAT IT DOES: Mode 3: starts the camera's way to its place at the start.
 * HOW: Sets the routine and runs it once.
 * Entry: the camera in current_camera. Exit: nothing.
 */
void CameraStartInit(void) {
    current_camera->update = CameraStartRun;
    current_camera->update();
}

/*
 * @routine 8006ECBC CameraStartRun
 * WHAT IT DOES: Moves the camera to the course's place, looking at the rider.
 * HOW: The target goes half the way to him; raise goes toward 0x640000 by
 *   0x10000 at most, the eye by 0xC000 at most along each axis.
 * Entry: the camera in current_camera. Exit: nothing.
 */
void CameraStartRun(void) {
    s32 step;

    if (race_paused == 0) {
        current_camera->target.x += (riders[current_camera->rider].above.x - current_camera->target.x) >> 1;
        current_camera->target.y += (riders[current_camera->rider].above.y - current_camera->target.y) >> 1;
        current_camera->target.z += (riders[current_camera->rider].above.z - current_camera->target.z) >> 1;
        step = 0x640000 - current_camera->raise;
        if (step > 0x10000) {
            step = 0x10000;
        }
        if (step < -0x10000) {
            step = -0x10000;
        }
        current_camera->raise += step;
        step = course_info[course].eye.x - current_camera->eye.x;
        if (step > 0xC000) {
            step = 0xC000;
        }
        if (step < -0xC000) {
            step = -0xC000;
        }
        current_camera->eye.x += step;
        step = course_info[course].eye.y - current_camera->eye.y;
        if (step > 0xC000) {
            step = 0xC000;
        }
        if (step < -0xC000) {
            step = -0xC000;
        }
        current_camera->eye.y += step;
        step = course_info[course].eye.z - current_camera->eye.z;
        if (step > 0xC000) {
            step = 0xC000;
        }
        if (step < -0xC000) {
            step = -0xC000;
        }
        current_camera->eye.z += step;
    }
    CameraViewByTarget();
}

/*
 * @routine 8006EED4 CameraWatchInit
 * WHAT IT DOES: Mode 4: the camera stops and only turns after the rider.
 * HOW: Sets the routine and runs it once.
 * Entry: the camera in current_camera. Exit: nothing.
 */
void CameraWatchInit(void) {
    current_camera->update = CameraWatchRun;
    current_camera->update();
}

/*
 * @routine 8006EF1C CameraWatchRun
 * WHAT IT DOES: Looks after the rider from where the camera stands.
 * HOW: The target goes half the way to him each frame.
 * Entry: the camera in current_camera. Exit: nothing.
 */
void CameraWatchRun(void) {
    if (race_paused == 0) {
        current_camera->target.x += (riders[current_camera->rider].above.x - current_camera->target.x) >> 1;
        current_camera->target.y += (riders[current_camera->rider].above.y - current_camera->target.y) >> 1;
        current_camera->target.z += (riders[current_camera->rider].above.z - current_camera->target.z) >> 1;
    }
    CameraViewByTarget();
}

/*
 * @routine 8006EFF4 CameraGoalInit
 * WHAT IT DOES: Mode 5: the view of a rider at the goal.
 * HOW: Sets the routine and runs it once. The timer is set to 150, but the
 *   routine never looks at it.
 * Entry: the camera in current_camera. Exit: nothing.
 */
void CameraGoalInit(void) {
    current_camera->timer = 150;
    current_camera->update = CameraGoalRun;
    current_camera->update();
}

/*
 * @routine 8006F048 CameraGoalRun
 * WHAT IT DOES: Goes around the rider to a side where nobody is in the way.
 * HOW: Marks the eighths of the circle in which other riders stand within
 *   0x3C0000. Then it takes the first of eight turns that is free, the first
 *   being an eighth and a quarter off his back, and goes there by 0x20 a
 *   frame at most, half the way to a distance of 0x300000. If none were free
 *   it would read past the table; three others cannot fill it. Bit 5 of the
 *   race's flags starts the turn around him.
 * Entry: the camera in current_camera. Exit: nothing.
 */
void CameraGoalRun(void) {
    s32 taken;
    s32 i;
    s16 turn;
    s16 eighth;
    s16 now;
    s16 diff;
    s32 dx;
    s32 dz;
    s32 way; /* the direction seen from, then the distance */
    s32 sine;
    s32 cosine;

    if (race_paused == 0) {
        current_camera->target.x += (riders[current_camera->rider].above.x - current_camera->target.x) >> 1;
        current_camera->target.y += (riders[current_camera->rider].above.y - current_camera->target.y) >> 1;
        current_camera->target.z += (riders[current_camera->rider].above.z - current_camera->target.z) >> 1;
        taken = 0;
        turn = riders[current_camera->rider].heading - 0x300;
        for (i = 0; i < rider_count; i++) {
            if (i != current_camera->rider) {
                dx = riders[current_camera->rider].pos.x - riders[i].pos.x;
                dz = riders[current_camera->rider].pos.z - riders[i].pos.z;
                if ((s64)dx * dx + (s64)dz * dz < (s64)0x3C0000 * 0x3C0000) {
                    eighth = DirectionOfLine(dx, dz) + 0x800;
                    eighth = ((eighth - turn + 0x100) & 0xFFF) >> 9;
                    taken |= 1 << eighth;
                }
            }
        }
        for (i = 0; i < 8; i++) {
            if (((1 << camera_goal_eighths[i]) & taken) == 0) {
                break;
            }
        }
        turn += camera_goal_turns[i];
        way = DirectionBetween(current_camera->target.x, current_camera->target.z, current_camera->eye.x, current_camera->eye.z);
        now = way;
        diff = (turn - way) & 0xFFF;
        if (diff > 0x800) {
            diff -= 0x1000;
        }
        if (diff > 0x20) {
            diff = 0x20;
        }
        if (diff < -0x20) {
            diff = -0x20;
        }
        diff += now;
        current_camera->angle = diff;
        dx = current_camera->eye.x - current_camera->target.x;
        dz = current_camera->eye.z - current_camera->target.z;
        way = SquareRoot((s64)dx * dx + (s64)dz * dz);
        way = ((0x300000 - way) >> 1) + way;
        sine = Sine(diff);
        cosine = Cosine(diff);
        current_camera->eye.x = (s64)sine * -way / 0x1000 + current_camera->target.x;
        current_camera->eye.z = (s64)cosine * -way / 0x1000 + current_camera->target.z;
        current_camera->eye.y += (current_camera->target.y - current_camera->eye.y) >> 1;
        current_camera->raise += (0x960000 - current_camera->raise) >> 1;
        if ((scene_signal & 0x20) != 0) {
            current_camera->update = CameraGoalOrbit;
        }
    }
    current_camera->ear.x = riders[current_camera->rider].pos.x;
    current_camera->ear.y = riders[current_camera->rider].pos.y;
    current_camera->ear.z = riders[current_camera->rider].pos.z;
    CameraViewByTarget();
}

/*
 * @routine 8006F5B0 CameraGoalOrbit
 * WHAT IT DOES: Turns slowly around the rider.
 * HOW: The angle grows by 8 each frame, once around in 512. The distance
 *   goes a sixteenth of the way to 0x400000, the height to 0x100000 over
 *   the target.
 * Entry: the camera in current_camera. Exit: nothing.
 */
void CameraGoalOrbit(void) {
    s32 unused[2];
    s32 dx;
    s32 dz;
    s32 unused2;
    s32 distance;
    s32 sine;
    s32 cosine;
    s32 unused1;

    if (race_paused == 0) {
        current_camera->target.x += (riders[current_camera->rider].above.x - current_camera->target.x) >> 1;
        current_camera->target.y += (riders[current_camera->rider].above.y - current_camera->target.y) >> 1;
        current_camera->target.z += (riders[current_camera->rider].above.z - current_camera->target.z) >> 1;
        dx = current_camera->eye.x - current_camera->target.x;
        dz = current_camera->eye.z - current_camera->target.z;
        distance = SquareRoot((s64)dx * dx + (s64)dz * dz);
        distance = ((0x400000 - distance) >> 4) + distance;
        current_camera->angle += 8;
        sine = Sine(current_camera->angle);
        cosine = Cosine(current_camera->angle);
        current_camera->eye.x = (s64)sine * -distance / 0x1000 + current_camera->target.x;
        current_camera->eye.z = (s64)cosine * -distance / 0x1000 + current_camera->target.z;
        current_camera->eye.y += (current_camera->target.y - current_camera->eye.y + 0x100000) >> 4;
        current_camera->raise += (0x960000 - current_camera->raise) >> 1;
    }
    current_camera->ear.x = riders[current_camera->rider].pos.x;
    current_camera->ear.y = riders[current_camera->rider].pos.y;
    current_camera->ear.z = riders[current_camera->rider].pos.z;
    CameraViewByTarget();
}

/*
 * @routine 8006F8AC CameraRestInit
 * WHAT IT DOES: Mode 6: the camera is left as it is.
 * HOW: Empty; it is the seventh entry of the table of modes.
 * Entry: nothing. Exit: nothing.
 */
void CameraRestInit(void) {
}

/*
 * @routine 8006F8B4 CameraRestRun
 * WHAT IT DOES: Nothing. Nothing is known to reach it.
 * HOW: Empty, like the routine before it.
 * Entry: nothing. Exit: nothing.
 */
void CameraRestRun(void) {
}

/*
 * @routine 8006F8BC CameraFixedInit
 * WHAT IT DOES: Mode 7: puts the camera at a place given from outside.
 * HOW: Takes the place from camera_fixed_x on, hears from there too, then sets
 *   the routine and runs it once.
 * Entry: the camera in current_camera. Exit: nothing.
 */
void CameraFixedInit(void) {
    current_camera->eye.x = camera_fixed_x;
    current_camera->ear.x = current_camera->eye.x;
    current_camera->eye.y = camera_fixed_y;
    current_camera->ear.y = current_camera->eye.y;
    current_camera->eye.z = camera_fixed_z;
    current_camera->ear.z = current_camera->eye.z;
    current_camera->nearer = 0;
    current_camera->raise = 0;
    current_camera->update = CameraFixedRun;
    current_camera->update();
}

/*
 * @routine 8006F984 CameraFixedRun
 * WHAT IT DOES: Looks straight at the rider from where the camera stands.
 * HOW: The target is his own place, with no delay; paused or not.
 * Entry: the camera in current_camera. Exit: nothing.
 */
void CameraFixedRun(void) {
    current_camera->target.x = riders[current_camera->rider].above.x;
    current_camera->target.y = riders[current_camera->rider].above.y;
    current_camera->target.z = riders[current_camera->rider].above.z;
    CameraViewByTarget();
}

/*
 * @routine 8006FA20 CameraSlideRun
 * WHAT IT DOES: Slides the camera from one given view to another.
 * HOW: Place, pitch and yaw go in a straight line over the slide's frames,
 *   the angles by the shorter way round; at the end it stands still, though
 *   the timer goes on. Runs while paused too.
 * Entry: the camera in current_camera, its mode 8 or more. Exit: nothing.
 */
void CameraSlideRun(void) {
    s16 time;
    s16 diff;
    s32 unused;

    time = current_camera->timer;
    if (time > camera_slides[current_camera->mode - 8].frames) {
        time = camera_slides[current_camera->mode - 8].frames;
    }
    current_camera->eye.x = (s64)(camera_slides[current_camera->mode - 8].to.x - camera_slides[current_camera->mode - 8].from.x) * time / camera_slides[current_camera->mode - 8].frames + camera_slides[current_camera->mode - 8].from.x;
    current_camera->eye.y = (s64)(camera_slides[current_camera->mode - 8].to.y - camera_slides[current_camera->mode - 8].from.y) * time / camera_slides[current_camera->mode - 8].frames + camera_slides[current_camera->mode - 8].from.y;
    current_camera->eye.z = (s64)(camera_slides[current_camera->mode - 8].to.z - camera_slides[current_camera->mode - 8].from.z) * time / camera_slides[current_camera->mode - 8].frames + camera_slides[current_camera->mode - 8].from.z;
    diff = (camera_slides[current_camera->mode - 8].to_pitch - camera_slides[current_camera->mode - 8].from_pitch) & 0xFFF;
    if (diff > 0x800) {
        diff -= 0x1000;
    }
    diff = diff * time / camera_slides[current_camera->mode - 8].frames;
    current_camera->pitch = camera_slides[current_camera->mode - 8].from_pitch + diff;
    diff = (camera_slides[current_camera->mode - 8].to_yaw - camera_slides[current_camera->mode - 8].from_yaw) & 0xFFF;
    if (diff > 0x800) {
        diff -= 0x1000;
    }
    diff = diff * time / camera_slides[current_camera->mode - 8].frames;
    current_camera->yaw = camera_slides[current_camera->mode - 8].from_yaw + diff;
    current_camera->ear.x = current_camera->eye.x;
    current_camera->ear.y = current_camera->eye.y;
    current_camera->ear.z = current_camera->eye.z;
    current_camera->timer++;
    CameraViewByAngles();
}
