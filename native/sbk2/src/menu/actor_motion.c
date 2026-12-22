/* How the figures of the story scenes move: walking to a place, turning on the
 * spot, sliding, circling, falling and growing. A scene's script starts one of
 * these motions, and each tick runs its
 * part of a step of it: places and turns go on by half, speeds change and frames are
 * counted once in a step, so that each step ends where the console had it. */
#include "sbk2.h"
#include "cutscene.h"

/* What a figure is doing; ActorMover.state. */
enum {
    MOTION_REST = 0,
    MOTION_WALK = 1,
    MOTION_ARRIVE = 3,   /* walk, then turn the last way with a slide */
    MOTION_TURN = 4,
    MOTION_GLIDE = 5,    /* speed that follows a wished speed */
    MOTION_CIRCLE = 6,
    MOTION_JUMP = 7,
    MOTION_BACKWARD = 8,
    MOTION_SETTLE = 9,   /* stand up from the slide's lean */
    MOTION_THROWN = 10,
    MOTION_SPIN = 11
};

enum { FULL_TURN = 0x1FFF, HALF_TURN = 0x1000, QUARTER_TURN = 0x800 };

#define ABS(x) ((x) < 0 ? -(x) : (x))
#define FIX_MUL(a, b) (((a) >> 8) * ((b) >> 8))
#define FIX_DIV(a, b) (((a) << 8) / ((b) >> 8))

/* the places a figure's board or feet leave marks from */
#define IS_BOARD_KIND(model) ((model)->kind == 0xA || (model)->kind == 0x3D || (model)->kind == 0x3C || \
                              ((model)->kind == 0x12 && (model)->signal == 1))

extern s32 pads_held[];      /* buttons held */
extern s32 pads_pressed[];      /* buttons just pressed */
extern s8 pads_stick_y[];       /* the sticks, up and down */
extern s8 pads_stick_x[];       /* the sticks, left and right */
extern Vec3i board_corners[4];   /* the corners of a board, front pair and rear pair */
extern Vec3i long_board_corners[4];   /* the same for the long form of kind 0x12 */

/*
 * @routine 860B6610 ActorMotionFrames
 * WHAT IT DOES: Tells how many frames a figure's motion takes in all. Nothing is known to call it.
 * HOW: Reads it.
 * Entry: the motion. Exit: the frames.
 */
s16 ActorMotionFrames(ActorMover *motion) {
    return motion->all_frames;
}

/*
 * @routine 860B6618 ActorTurnDistance
 * WHAT IT DOES: Tells how far it is from one turn to another.
 * HOW: Way 0 takes the shorter side, 1 always goes up, -1 always goes down; any other way gives the plain difference, 0 to 0x1FFF.
 * Entry: the motion (not used), the way, the turn to reach, the turn to start at. Exit: the signed distance, 0x2000 for a full turn.
 */
s16 ActorTurnDistance(ActorMover *motion, s16 way, s16 to, s16 from) {
    s16 plain;
    s16 distance;

    to &= FULL_TURN;
    from &= FULL_TURN;
    plain = to - from;
    distance = plain & FULL_TURN;
    switch (way) {
    case 0:
        if (distance > HALF_TURN) {
            if (from < to) {
                distance = to - 0x2000 - from;
            } else {
                distance = plain;
            }
        }
        break;
    case 1:
        if (from < to) {
            distance = plain;
        } else {
            distance = to + 0x2000 - from;
        }
        break;
    case -1:
        if (to < from) {
            distance = plain;
        } else {
            distance = to - 0x2000 - from;
        }
        break;
    }
    return distance;
}

/*
 * @routine 860B66B4 ActorMotionClear
 * WHAT IT DOES: Clears a figure's motion.
 * HOW: Everything to 0, the size to 1, the shape to no turn.
 * Entry: the motion. Exit: nothing.
 */
void ActorMotionClear(ActorMover *motion) {
    motion->shape = identity_matrix;
    motion->state = MOTION_REST;
    motion->at.x = 0;
    motion->at.y = 0;
    motion->at.z = 0;
    motion->goal.x = 0;
    motion->goal.y = 0;
    motion->goal.z = 0;
    motion->speed.x = 0;
    motion->speed.y = 0;
    motion->speed.z = 0;
    motion->scale.x = 0x10000;
    motion->scale.y = 0x10000;
    motion->scale.z = 0x10000;
    motion->scale_goal.x = 0x10000;
    motion->scale_goal.y = 0x10000;
    motion->scale_goal.z = 0x10000;
    motion->scale_step.x = 0;
    motion->scale_step.y = 0;
    motion->scale_step.z = 0;
    motion->turn = 0;
    motion->turn_goal = 0;
    motion->spin = 0;
    motion->frames = 0;
    motion->all_frames = 0;
    motion->pitch = 0;
    motion->roll = 0;
    motion->phase = 0;
    motion->last_turn = 0;
    motion->lean = 0;
}

/*
 * @routine 860B6760 ActorShapeMake
 * WHAT IT DOES: Makes the matrix a figure is drawn with from its turns, size and place.
 * HOW: Roll, then turn, then pitch, all under the scale. While it leans in a slide the lean takes the roll's place, on the side it turns to.
 * Entry: the motion. Exit: nothing; motion->shape is set.
 */
void ActorShapeMake(ActorMover *motion) {
    Xform turn;
    Xform roll;
    Xform pitch;
    Xform all;
    Xform rolled;
    Xform scale;
    s16 angle;

    turn = identity_matrix;
    roll = identity_matrix;
    pitch = identity_matrix;
    all = identity_matrix;
    rolled = identity_matrix;
    scale = identity_matrix;
    angle = 0;
    if (motion->lean != 0) {
        if (motion->last_spin < 0) {
            angle = motion->lean;
        } else if (motion->last_spin > 0) {
            angle = -motion->lean;
        }
    } else {
        angle = motion->roll;
    }
    TurnZ(&roll, angle);
    TurnY(&turn, motion->turn);
    TurnX(&pitch, motion->pitch);
    XformJoin(&roll, &turn, &rolled);
    XformJoin(&pitch, &rolled, &all);
    TurnScale(&scale, motion->scale.x / 8, motion->scale.y / 8, motion->scale.z / 8);
    XformJoin(&scale, &all, &motion->shape);
    motion->shape.t.x = motion->at.x;
    motion->shape.t.y = motion->at.y;
    motion->shape.t.z = motion->at.z;
}

/*
 * @routine 860B68F4 ActorSizeSet
 * WHAT IT DOES: Gives a figure a size at once. Nothing is known to call it.
 * HOW: Sets the size and the size it grows to.
 * Entry: the motion, the size along x, y and z, 0x10000 for 1. Exit: nothing.
 */
void ActorSizeSet(ActorMover *motion, s32 x, s32 y, s32 z) {
    motion->scale.x = motion->scale_goal.x = x;
    motion->scale.y = motion->scale_goal.y = y;
    motion->scale.z = motion->scale_goal.z = z;
}

/*
 * @routine 860B6910 ActorMoveByPad
 * WHAT IT DOES: Lets a controller move a figure about, as someone building a scene would. Nothing is known to call it.
 * HOW: The stick moves it as seen from the view. With Z it turns, with R it rises, with L it tilts; Z and R put height and tilt back, L, R and Z turn it by a quarter.
 * Entry: the motion, the camera. Exit: nothing.
 */
void ActorMoveByPad(ActorMover *motion, CutsceneCamera *view) {
    s32 sine;
    s32 cosine;
    s32 across;
    s32 away;

    if ((pads_held[0] & 0x30) == 0x30 && (pads_pressed[0] & 0x2000)) {
        motion->turn_goal = motion->turn = (motion->turn + QUARTER_TURN) & FULL_TURN;
    } else if ((pads_held[0] & 0x2010) == 0x2010) {
        motion->at.y = 0;
        motion->pitch = 0;
        motion->roll = 0;
    } else if (pads_held[0] & 0x2000) {
        motion->turn -= TickPart(pads_stick_x[0] * 4);
    } else if (pads_held[0] & 0x10) {
        motion->at.y += TickPart(pads_stick_y[0] * 0x1000);
    } else if (pads_held[0] & 0x20) {
        motion->pitch += TickPart(pads_stick_y[0] * 4);
        motion->roll += TickPart(pads_stick_x[0] * 4);
    } else {
        sine = Sine(view->tilt) * 4;
        cosine = Cosine(view->tilt) * 4;
        across = pads_stick_x[0] * 0x1000;
        away = -pads_stick_y[0] * 0x1000;
        motion->at.x += TickPart(FIX_MUL(cosine, across) + FIX_MUL(sine, away));
        motion->at.z += TickPart(-(sine >> 8) * (across >> 8) + FIX_MUL(cosine, away));
    }
}

/*
 * @routine 860B6AB8 ActorTurnStart
 * WHAT IT DOES: Sets a figure turning the short way to where it shall look.
 * HOW: Pace 0 turns 0x100 a step, pace 1 0xAA. The turn is put back by what this tick adds first. Pace 2, which had no value, turns by nothing.
 * Entry: the motion, the pace. Exit: nothing.
 */
void ActorTurnStart(ActorMover *motion, s16 pace) {
    s32 distance;
    s32 step;

    distance = ActorTurnDistance(motion, 0, motion->turn_goal, motion->turn);
    switch (pace) {
    case 0:
        step = 0x100;
        break;
    case 1:
        step = 0xAA;
        break;
    default:
        step = 0;
        break;
    }
    if (distance > 0) {
        motion->spin = step;
        motion->turn -= TickPart(step);
    } else if (distance < 0) {
        motion->spin = -step;
        motion->turn += TickPart(step);
    } else {
        motion->spin = 0;
    }
}

/*
 * @routine 860B6B6C ActorTurnStartSlow
 * WHAT IT DOES: Sets a figure turning the short way at the slower pace. Nothing is known to call it.
 * HOW: As ActorTurnStart with pace 1.
 * Entry: the motion. Exit: nothing.
 */
void ActorTurnStartSlow(ActorMover *motion) {
    s32 distance;

    distance = ActorTurnDistance(motion, 0, motion->turn_goal, motion->turn);
    if (distance > 0) {
        motion->spin = 0xAA;
        motion->turn -= TickPart(0xAA);
    } else if (distance < 0) {
        motion->spin = -0xAA;
        motion->turn += TickPart(0xAA);
    } else {
        motion->spin = 0;
    }
}

/*
 * @routine 860B6BDC ActorPutUpright
 * WHAT IT DOES: Puts a figure at a place, upright.
 * HOW: ActorPut with no pitch and no roll.
 * Entry: the motion, the place, the turn. Exit: nothing.
 */
void ActorPutUpright(ActorMover *motion, s32 x, s32 y, s32 z, s16 turn) {
    ActorPut(motion, x, y, z, turn, 0, 0);
}

/*
 * @routine 860B6C04 ActorPut
 * WHAT IT DOES: Puts a figure at a place, at rest.
 * HOW: Place and goal are the same, speeds and frames are cleared; its size stays.
 * Entry: the motion, the place, the turn, the pitch, the roll. Exit: nothing.
 */
void ActorPut(ActorMover *motion, s32 x, s32 y, s32 z, s16 turn, s16 pitch, s16 roll) {
    motion->state = MOTION_REST;
    motion->at.x = x;
    motion->at.y = y;
    motion->at.z = z;
    motion->goal.x = x;
    motion->goal.y = y;
    motion->goal.z = z;
    motion->speed.x = 0;
    motion->speed.y = 0;
    motion->speed.z = 0;
    motion->scale_step.x = 0;
    motion->scale_step.y = 0;
    motion->scale_step.z = 0;
    motion->spin = 0;
    motion->frames = 0;
    motion->all_frames = 0;
    motion->phase = 0;
    motion->last_turn = 0;
    motion->lean = 0;
    motion->turn_goal = motion->turn = turn & FULL_TURN;
    motion->pitch = pitch;
    motion->roll = roll;
    ActorTurnStart(motion, 0);
}

/*
 * @routine 860B6C8C ActorWalkEvenly
 * WHAT IT DOES: Sends a figure walking to a place. Nothing is known to call it.
 * HOW: ActorWalkTo at an even speed.
 * Entry: the motion, the model, the place, the frames, the turn when the place is where it stands. Exit: nothing.
 */
void ActorWalkEvenly(ActorMover *motion, Actor *model, s32 x, s32 y, s32 z, s16 frames, s16 turn) {
    ActorWalkTo(motion, model, x, y, z, frames, turn, 0, 1);
}

/*
 * @routine 860B6CD8 ActorWalkTo
 * WHAT IT DOES: Sends a figure to a place in a number of frames, looking the way it goes.
 * HOW: One frame more than asked, at least 1. How 0 walks at an even speed; how 1 only sets the wished speed, which the real one then follows. A turn of more than a third of the circle is halved by a jump of half a turn, which the caller hides with a turning pose.
 * Entry: the motion, the model (not used), the place, the frames, the turn to take when the place is where it stands, how, and how slowly the speed follows. Exit: 0, or 1 or 2 when it was turned round, for the side.
 */
s32 ActorWalkTo(ActorMover *motion, Actor *model, s32 x, s32 y, s32 z, s16 frames, s16 turn, s8 how, s8 ease) {
    s32 dx;
    s32 dy;
    s32 dz;
    s32 distance;
    s32 flipped;

    flipped = 0;
    frames++;
    if (frames <= 0) {
        frames = 1;
    }
    motion->goal.x = x;
    motion->goal.y = y;
    motion->goal.z = z;
    motion->frames = frames;
    motion->all_frames = frames;
    motion->lean = 0;
    dx = motion->goal.x - motion->at.x;
    dy = motion->goal.y - motion->at.y;
    dz = motion->goal.z - motion->at.z;
    if (how == 0) {
        motion->state = MOTION_WALK;
        motion->speed.x = dx / frames;
        motion->speed.y = dy / frames;
        motion->speed.z = dz / frames;
    } else if (how == 1) {
        motion->state = MOTION_GLIDE;
        motion->ease = ease;
        motion->wished_speed.x = dx / frames;
        motion->wished_speed.y = dy / frames;
        motion->wished_speed.z = dz / frames;
    }
    if (dx == 0 && dz == 0) {
        motion->turn_goal = turn;
    } else {
        motion->turn_goal = (DirectionOfLine(dx, dz) + HALF_TURN) & FULL_TURN;
    }
    distance = ActorTurnDistance(motion, 0, motion->turn_goal, motion->turn);
    if (ABS(distance) > 0xAAA) {
        flipped = 2;
        motion->turn = (motion->turn + HALF_TURN) & FULL_TURN;
        if (distance > 0) {
            flipped = 1;
        }
    }
    ActorTurnStart(motion, 0);
    if (how == 1) {
        motion->wished_spin = motion->spin;
        motion->spin = 0;
    }
    return flipped;
}

/*
 * @routine 860B6FA4 ActorWalkTurning
 * WHAT IT DOES: Sends a figure to a place while it turns evenly to a given way.
 * HOW: Way and turn are each shared out over the frames, one more than asked.
 * Entry: the motion, the model (not used), the place, the frames, the turn at the end. Exit: 0.
 */
s32 ActorWalkTurning(ActorMover *motion, Actor *model, s32 x, s32 y, s32 z, s16 frames, s16 turn) {
    frames++;
    if (frames <= 0) {
        frames = 1;
    }
    motion->goal.x = x;
    motion->goal.y = y;
    motion->goal.z = z;
    motion->frames = frames;
    motion->all_frames = frames;
    motion->lean = 0;
    motion->turn_goal = turn;
    motion->state = MOTION_WALK;
    motion->speed.x = (motion->goal.x - motion->at.x) / frames;
    motion->speed.y = (motion->goal.y - motion->at.y) / frames;
    motion->speed.z = (motion->goal.z - motion->at.z) / frames;
    motion->wished_spin = motion->spin = ActorTurnDistance(motion, 0, turn, motion->turn) / frames;
    return 0;
}

/*
 * @routine 860B7128 ActorWalkAndSlide
 * WHAT IT DOES: Sends a figure to a place where it slides round to look a last way.
 * HOW: It walks as in ActorWalkTo with the slower pace, and the last turn is planned at 0x55 a frame: last_frames before the end it begins.
 * Entry: the motion, the model (not used), the place, the frames, the last way, the pose, whether turning has its own pose, how it slows down. Exit: nothing.
 */
void ActorWalkAndSlide(ActorMover *motion, Actor *model, s32 x, s32 y, s32 z, s16 frames, s16 last_turn, s16 pose, s8 turn_step, s8 slowing) {
    s32 dx;
    s32 dy;
    s32 dz;
    s32 distance;

    frames++;
    if (frames <= 0) {
        frames = 1;
    }
    motion->goal.x = x;
    motion->goal.y = y;
    motion->goal.z = z;
    motion->phase = 0;
    motion->frames = frames;
    motion->all_frames = frames;
    motion->last_turn = last_turn;
    motion->lean = 0;
    motion->pose = pose;
    motion->turn_step = turn_step;
    motion->slowing = slowing;
    dx = motion->goal.x - motion->at.x;
    dy = motion->goal.y - motion->at.y;
    dz = motion->goal.z - motion->at.z;
    motion->state = MOTION_ARRIVE;
    motion->speed.x = dx / frames;
    motion->speed.y = dy / frames;
    motion->speed.z = dz / frames;
    if (dx != 0 || dz != 0) {
        motion->turn_goal = (DirectionOfLine(dx, dz) + HALF_TURN) & FULL_TURN;
    }
    ActorTurnStart(motion, 1);
    distance = ActorTurnDistance(motion, 0, motion->last_turn, motion->turn_goal);
    if (ABS(distance) > HALF_TURN) {
        distance = motion->turn - motion->turn_goal;
    }
    if (distance > 0) {
        motion->last_spin = 0x55;
        motion->last_frames = ABS(distance) / 0x55;
    } else if (distance < 0) {
        motion->last_spin = -0x55;
        motion->last_frames = ABS(distance) / 0x55;
    } else {
        motion->last_frames = 0;
    }
}

/*
 * @routine 860B734C ActorTurnTo
 * WHAT IT DOES: Turns a figure on the spot, the short way.
 * HOW: The frames follow from the distance and the pace. A large turn starts from half a turn on, as in ActorWalkTo, but the frames still count the whole of it.
 * Entry: the motion, the model (not used), the turn. Exit: 0, or 1 or 2 when it was turned round, for the side.
 */
s32 ActorTurnTo(ActorMover *motion, Actor *model, s16 turn) {
    s32 distance;
    s32 flipped;

    flipped = 0;
    motion->turn_goal = turn;
    motion->state = MOTION_TURN;
    motion->speed.x = 0;
    motion->speed.y = 0;
    motion->speed.z = 0;
    distance = ActorTurnDistance(motion, 0, turn, motion->turn);
    if (ABS(distance) > 0xAAA) {
        flipped = 2;
        motion->turn = (motion->turn + HALF_TURN) & FULL_TURN;
        if (distance > 0) {
            flipped = 1;
        }
    }
    ActorTurnStart(motion, 0);
    if (motion->spin != 0) {
        motion->frames = ABS(distance) / ABS(motion->spin);
    } else {
        motion->frames = 0;
    }
    motion->all_frames = motion->frames;
    return flipped;
}

/*
 * @routine 860B7450 ActorTurnInFrames
 * WHAT IT DOES: Turns a figure on the spot in a number of frames, on a chosen side.
 * HOW: A large turn starts from half a turn on. The spin is held to 0x100 a frame and the frames made longer for it.
 * Entry: the motion, the model (not used), the turn, the way as in ActorTurnDistance, the frames. Exit: 0, or 1 or 2 when it was turned round, for the side.
 */
s32 ActorTurnInFrames(ActorMover *motion, Actor *model, s16 turn, s16 way, s16 frames) {
    s32 distance;
    s32 left;
    s32 spin;
    s32 needed;
    s32 flipped;

    flipped = 0;
    motion->state = MOTION_TURN;
    motion->speed.x = 0;
    motion->speed.y = 0;
    motion->speed.z = 0;
    motion->turn_goal = turn;
    distance = ActorTurnDistance(motion, way, turn, motion->turn);
    if (ABS(distance) > 0xAAA) {
        flipped = 2;
        motion->turn = (motion->turn + HALF_TURN) & FULL_TURN;
        if (distance > 0) {
            flipped = 1;
        }
    }
    left = ActorTurnDistance(motion, 0, motion->turn_goal, motion->turn);
    motion->frames = frames;
    motion->all_frames = frames;
    if (frames != 0) {
        motion->spin = left / frames;
        spin = motion->spin;
        if (ABS(spin) > 0x100) {
            spin = spin == 0 ? 0 : spin < 0 ? -0x100 : 0x100;
            motion->spin = spin;
            needed = ABS(left) / 0x100;
            motion->frames = needed;
            motion->all_frames = needed;
        }
    } else {
        motion->spin = 0;
    }
    return flipped;
}

/*
 * @routine 860B75C4 ActorSpin
 * WHAT IT DOES: Lets a figure spin on the spot for some frames.
 * HOW: The spin is the pace times the way, 1 or -1.
 * Entry: the motion, the model (not used), the turn, the way, the frames, the pace. Exit: 0.
 */
s32 ActorSpin(ActorMover *motion, Actor *model, s16 turn, s16 way, s16 frames, s16 pace) {
    motion->state = MOTION_SPIN;
    motion->speed.x = 0;
    motion->speed.y = 0;
    motion->speed.z = 0;
    motion->turn_goal = turn;
    motion->frames = frames;
    motion->all_frames = frames;
    if (frames != 0) {
        motion->spin = pace * way;
    } else {
        motion->spin = 0;
    }
    return 0;
}

/*
 * @routine 860B7620 ActorCircle
 * WHAT IT DOES: Lets a figure go round the middle of the scene.
 * HOW: Its angle comes from where it stands and the radius from one side divided by the sine or cosine of it, whichever is not 0. It looks a quarter turn off, the way it goes.
 * Entry: the motion, the step of the angle, the frames, -1 for no end, a mode that is only kept. Exit: nothing.
 */
void ActorCircle(ActorMover *motion, s32 step, s16 frames, s16 mode) {
    s32 sine;
    s32 cosine;

    motion->state = MOTION_CIRCLE;
    motion->circle_step = step;
    motion->circle_mode = mode;
    motion->frames = frames;
    motion->all_frames = frames;
    motion->angle = (DirectionOfLine(motion->at.x, motion->at.z) + HALF_TURN) & FULL_TURN;
    cosine = Cosine(motion->angle) << 2;
    if (cosine == 0) {
        sine = Sine(motion->angle) << 2;
        motion->radius = __builtin_abs(FIX_DIV(motion->at.x, sine));
    } else {
        motion->radius = __builtin_abs(FIX_DIV(motion->at.z, cosine));
    }
    if (motion->circle_step > 0) {
        motion->turn_goal = (motion->angle + QUARTER_TURN) & FULL_TURN;
    } else if (motion->circle_step < 0) {
        motion->turn_goal = (motion->angle - QUARTER_TURN) & FULL_TURN;
    }
}

/*
 * @routine 860B7760 ActorGrowX
 * WHAT IT DOES: Lets a figure grow or shrink along x.
 * HOW: Shares the difference out over the frames, or sets it at once.
 * Entry: the motion, the size, the frames. Exit: nothing.
 */
void ActorGrowX(ActorMover *motion, s32 size, s16 frames) {
    if (frames > 0) {
        motion->scale_step.x = (size - motion->scale.x) / frames;
        motion->scale_goal.x = size;
    } else {
        motion->scale.x = size;
        motion->scale_goal.x = size;
        motion->scale_step.x = 0;
    }
}

/*
 * @routine 860B77C4 ActorGrowY
 * WHAT IT DOES: Lets a figure grow or shrink along y.
 * HOW: As ActorGrowX.
 * Entry: the motion, the size, the frames. Exit: nothing.
 */
void ActorGrowY(ActorMover *motion, s32 size, s16 frames) {
    if (frames > 0) {
        motion->scale_step.y = (size - motion->scale.y) / frames;
        motion->scale_goal.y = size;
    } else {
        motion->scale.y = size;
        motion->scale_goal.y = size;
        motion->scale_step.y = 0;
    }
}

/*
 * @routine 860B7828 ActorGrowZ
 * WHAT IT DOES: Lets a figure grow or shrink along z.
 * HOW: As ActorGrowX.
 * Entry: the motion, the size, the frames. Exit: nothing.
 */
void ActorGrowZ(ActorMover *motion, s32 size, s16 frames) {
    if (frames > 0) {
        motion->scale_step.z = (size - motion->scale.z) / frames;
        motion->scale_goal.z = size;
    } else {
        motion->scale.z = size;
        motion->scale_goal.z = size;
        motion->scale_step.z = 0;
    }
}

/*
 * @routine 860B788C ActorJump
 * WHAT IT DOES: Lets a figure jump the way it looks.
 * HOW: The speed is split by the turn; the climb and its pull are given.
 * Entry: the motion, the speed, the climb, the pull. Exit: nothing.
 */
void ActorJump(ActorMover *motion, s32 speed, s32 climb, s32 pull) {
    motion->state = MOTION_JUMP;
    motion->speed.x = (speed >> 8) * (Sine(motion->turn) >> 4);
    motion->speed.y = climb;
    motion->speed.z = (speed >> 8) * (Cosine(motion->turn) >> 4);
    motion->pull = pull;
}

/*
 * @routine 860B7914 ActorWalkBackward
 * WHAT IT DOES: Sends a figure to a place walking backward.
 * HOW: As an even walk, but it looks away from where it goes.
 * Entry: the motion, the place, the frames. Exit: nothing.
 */
void ActorWalkBackward(ActorMover *motion, s32 x, s32 y, s32 z, s16 frames) {
    s32 dx;
    s32 dy;
    s32 dz;

    frames++;
    if (frames <= 0) {
        frames = 1;
    }
    motion->goal.x = x;
    motion->goal.y = y;
    motion->goal.z = z;
    motion->frames = frames;
    motion->all_frames = frames;
    motion->lean = 0;
    dx = motion->goal.x - motion->at.x;
    dy = motion->goal.y - motion->at.y;
    dz = motion->goal.z - motion->at.z;
    motion->state = MOTION_BACKWARD;
    motion->speed.x = dx / frames;
    motion->speed.y = dy / frames;
    motion->speed.z = dz / frames;
    if (dx != 0 || dz != 0) {
        motion->turn_goal = DirectionOfLine(dx, dz) & FULL_TURN;
    }
    ActorTurnStart(motion, 0);
}

/*
 * @routine 860B7A60 ActorSlideTo
 * WHAT IT DOES: Slides a figure to a place without turning it.
 * HOW: An even walk whose turn goal is the turn it has.
 * Entry: the motion, the model (not used), the place, the frames. Exit: nothing.
 */
void ActorSlideTo(ActorMover *motion, Actor *model, s32 x, s32 y, s32 z, s16 frames) {
    frames++;
    if (frames <= 0) {
        frames = 1;
    }
    motion->goal.x = x;
    motion->goal.y = y;
    motion->goal.z = z;
    motion->frames = frames;
    motion->all_frames = frames;
    motion->lean = 0;
    motion->spin = 0;
    motion->wished_spin = 0;
    motion->state = MOTION_WALK;
    motion->turn_goal = motion->turn;
    motion->speed.x = (motion->goal.x - motion->at.x) / frames;
    motion->speed.y = (motion->goal.y - motion->at.y) / frames;
    motion->speed.z = (motion->goal.z - motion->at.z) / frames;
}

/*
 * @routine 860B7B70 ActorThrow
 * WHAT IT DOES: Throws a figure to a place in an arc.
 * HOW: x and z are shared out over the frames; the climb and the pull that bends it are given.
 * Entry: the motion, the place, the frames, the climb, the pull. Exit: nothing.
 */
void ActorThrow(ActorMover *motion, Vec3i *to, s16 frames, s32 climb, s32 pull) {
    if (frames == 0) {
        frames = 1;
    }
    motion->frames = motion->all_frames = frames;
    motion->state = MOTION_THROWN;
    motion->goal.x = to->x;
    motion->goal.y = to->y;
    motion->goal.z = to->z;
    motion->wished_speed.x = motion->speed.x = (to->x - motion->at.x) / frames;
    motion->wished_speed.y = motion->speed.y = climb;
    motion->wished_speed.z = motion->speed.z = (to->z - motion->at.z) / frames;
    motion->pull = pull;
}

/* a place somewhere between two corners; i is the share */
#define PICK_BETWEEN(place, a, b)                                        \
{                                                                        \
    i = RandomNext();                                                 \
    (place).x = (b).x + (s32)((s64)((a).x - (b).x) * i / 0xFF);          \
    (place).y = (b).y + (s32)((s64)((a).y - (b).y) * i / 0xFF);          \
    (place).z = (b).z + (s32)((s64)((a).z - (b).z) * i / 0xFF);          \
}

/*
 * @routine 860B7C48 ActorSnowFly
 * WHAT IT DOES: Lets the snow fly up where a moving figure's board touches it.
 * HOW: The faster it goes the more, up to 8. One flake starts between the two front corners of the board and one between the rear ones, or both at one end in the two sliding poses. A figure on foot, one that is hidden or one above the ground leaves none; boards of some kinds have flakes of their own.
 * Entry: the motion, the model. Exit: 0.
 */
s16 ActorSnowFly(ActorMover *motion, Actor *model) {
    Xform place;
    Vec3i corners[4];
    Vec3i front;
    Vec3i rear;
    Vec3i speed;
    s32 shown;
    s32 count;
    s32 i;
    s16 result;

    result = 0;
    shown = 1;
    if (!TickWhole()) {
        return result;
    }
    if (model->kind == 0x12 && model->signal == 1) {
        for (i = 0; i < 4; i++) {
            PointThroughXform(&long_board_corners[i], &model->at, &corners[i]);
        }
    } else if (ActorHasBoard(model) == 0) {
        if (model->kind != 0xA && model->kind != 0x3D && model->kind != 0x3C) {
            shown = 0;
        } else if ((model->parts_shown & 1) == 0) {
            shown = 0;
        }
        place = model->at;
        for (i = 0; i < 4; i++) {
            PointThroughXform(&board_corners[i], &place, &corners[i]);
        }
    } else {
        for (i = 0; i < 4; i++) {
            PointThroughXform(&board_corners[i], &model->parts[PART_BOARD].at, &corners[i]);
        }
    }
    count = SquareRootLong((s64)motion->speed.x * motion->speed.x + (s64)motion->speed.y * motion->speed.y + (s64)motion->speed.z * motion->speed.z) >> 15;
    if (count == 0) {
        return result;
    }
    count--;
    if (count > 8) {
        count = 8;
    }
    if (IS_BOARD_KIND(model)) {
        if (motion->at.y <= 0x19998) {
            PICK_BETWEEN(front, corners[0], corners[1]);
            PICK_BETWEEN(rear, corners[2], corners[3]);
        } else {
            shown = 0;
        }
    } else if (model->motion == 0x78) {
        PICK_BETWEEN(front, corners[0], corners[1]);
        PICK_BETWEEN(rear, corners[0], corners[1]);
    } else if (model->motion == 0x77) {
        PICK_BETWEEN(front, corners[2], corners[3]);
        PICK_BETWEEN(rear, corners[2], corners[3]);
    } else if (motion->at.y <= 0x19998) {
        PICK_BETWEEN(front, corners[0], corners[1]);
        PICK_BETWEEN(rear, corners[2], corners[3]);
    } else {
        shown = 0;
    }
    if (shown != 0 && model->shown != 0) {
        speed.x = motion->speed.x;
        speed.y = motion->speed.y;
        speed.z = motion->speed.z;
        if (IS_BOARD_KIND(model)) {
            TwinGlowMake(&front, &rear, &speed);
        } else {
            TwinFlashMake(&front, &rear, &speed, count);
        }
    }
    return result;
}

/*
 * @routine 860B826C ActorWalkStep
 * WHAT IT DOES: One tick of a walk or a turn on the spot.
 * HOW: Adds speed and spin; the turn stops where it shall look, when it would go past it. At the end the speeds are cleared and the next pose is taken, if it does not repeat.
 * Entry: the motion, the model. Exit: 1 while it moves, 0 at the end.
 */
s16 ActorWalkStep(ActorMover *motion, Actor *model) {
    s16 distance;
    s16 moved;

    moved = 0;
    if (motion->frames > 0) {
        motion->at.x += TickPart(motion->speed.x);
        motion->at.y += TickPart(motion->speed.y);
        motion->at.z += TickPart(motion->speed.z);
        motion->turn += TickPart(motion->spin);
        distance = ActorTurnDistance(motion, 0, motion->turn_goal, motion->turn);
        if ((motion->spin > 0 && distance < 0) || (motion->spin < 0 && distance > 0)) {
            motion->spin = 0;
            motion->turn = motion->turn_goal;
        } else if (motion->spin == 0) {
            motion->turn = motion->turn_goal;
        }
        if (TickLast()) {
            motion->frames--;
        }
        moved = 1;
    } else {
        motion->speed.x = 0;
        motion->speed.y = 0;
        motion->speed.z = 0;
        motion->spin = 0;
        motion->turn = motion->turn_goal;
        if (model->next_motion != -1 && model->times <= 0) {
            ActorPlay(model, model->next_motion);
        }
        motion->state = MOTION_REST;
    }
    moved |= ActorSnowFly(motion, model);
    return moved;
}

/*
 * @routine 860B83B8 ActorSpinStep
 * WHAT IT DOES: One tick of a spin on the spot.
 * HOW: Adds the spin until the frames are over; it then looks wherever it came to.
 * Entry: the motion, the model. Exit: 1 while it spins, 0 at the end.
 */
s16 ActorSpinStep(ActorMover *motion, Actor *model) {
    s16 moved;

    moved = 0;
    if (motion->frames > 0) {
        motion->turn += TickPart(motion->spin);
        if (TickLast()) {
            motion->frames--;
        }
        moved = 1;
    } else {
        motion->spin = 0;
        if (model->next_motion != -1 && model->times <= 0) {
            ActorPlay(model, model->next_motion);
        }
        motion->state = MOTION_REST;
    }
    motion->turn_goal = motion->turn;
    return moved;
}

/*
 * @routine 860B844C ActorSlideStep
 * WHAT IT DOES: One tick of a walk that ends in a slide round.
 * HOW: Phase 0 walks until only the frames of the last turn are left. Phase 1 turns by the last spin and leans into it, up to 0x200, and stands up in the last 5 frames. The speed falls by a 32nd a frame in the last 5, or by a 12th in the last 19. The poses 0x77 and 0x78 are the slides to either side, 0x71 the turning step.
 * Entry: the motion, the model. Exit: 1 while it moves, 0 at the end.
 */
s16 ActorSlideStep(ActorMover *motion, Actor *model) {
    s16 distance;
    s16 moved;
    s16 left;

    moved = 0;
    left = motion->phase == 0 ? motion->frames > motion->last_frames : motion->frames > 0;
    left = motion->frames - left;       /* the frames that are left after this step */
    motion->at.x += TickPart(motion->speed.x);
    motion->at.y += TickPart(motion->speed.y);
    motion->at.z += TickPart(motion->speed.z);
    switch (motion->phase) {
    case 0:
        if (motion->frames > motion->last_frames) {
            motion->turn += TickPart(motion->spin);
            distance = ActorTurnDistance(motion, 0, motion->turn_goal, motion->turn);
            if ((motion->spin > 0 && distance < 0) || (motion->spin < 0 && distance > 0)) {
                motion->spin = 0;
                motion->turn = motion->turn_goal;
            } else if (motion->spin == 0) {
                motion->turn = motion->turn_goal;
                motion->lean -= TickPart(0x40);
                if (motion->lean < 0) {
                    motion->lean = 0;
                }
            }
            if (TickLast()) {
                motion->frames--;
            }
        } else if (TickLast()) {
            motion->phase = 1;
            motion->turn = motion->turn_goal;
        }
        moved = 1;
        break;
    case 1:
        if (motion->frames > 0) {
            motion->turn += TickPart(motion->last_spin);
            distance = ActorTurnDistance(motion, 0, motion->last_turn, motion->turn);
            if ((motion->last_spin > 0 && distance < 0) || (motion->last_spin < 0 && distance > 0)) {
                motion->last_spin = 0;
                motion->turn = motion->last_turn;
            } else if (motion->frames < 6) {
                motion->lean -= TickEase(motion->lean, 32);
                if (motion->lean < 0) {
                    motion->lean = 0;
                }
            } else {
                motion->lean += TickPart(0x20);
                if (motion->lean > 0x200) {
                    motion->lean = 0x200;
                }
            }
            if (TickLast()) {
                motion->frames--;
            }
            moved = 1;
        } else {
            motion->state = MOTION_SETTLE;
            motion->turn_goal = motion->turn = motion->last_turn;
        }
        break;
    }
    switch (TickLast() ? motion->slowing : -1) {    /* the speed holds for a step */
    case 0:
        if (left < 6) {
            motion->speed.x += -motion->speed.x / 32;
            motion->speed.y += -motion->speed.y / 32;
            motion->speed.z += -motion->speed.z / 32;
        }
        break;
    case 1:
        if (left < 20) {
            motion->speed.x += -motion->speed.x / 12;
            motion->speed.y += -motion->speed.y / 12;
            motion->speed.z += -motion->speed.z / 12;
        }
        break;
    }
    if (!TickWhole()) {
        return moved;
    }
    if (motion->lean != 0) {
        switch (motion->phase) {
        case 0:
            if (model->motion != 0x71 || model->rounds != 0) {
                ActorPlayChain(model, motion->pose, model->next_motion, model->times, model->way_motion);
            }
            break;
        case 1:
            if (motion->last_spin < 0) {
                ActorPlayChain(model, 0x77, model->next_motion, model->times, model->way_motion);
            } else if (motion->last_spin > 0) {
                ActorPlayChain(model, 0x78, model->next_motion, model->times, model->way_motion);
            }
            break;
        }
    } else if (motion->spin != 0) {
        if (motion->turn_step != 0) {
            ActorPlayChain(model, 0x71, model->next_motion, model->times, model->way_motion);
        }
    } else if (model->motion != 0x71 || model->rounds != 0) {
        ActorPlayChain(model, motion->pose, model->next_motion, model->times, model->way_motion);
    }
    moved |= ActorSnowFly(motion, model);
    return moved;
}

/*
 * @routine 860B8874 ActorGlideStep
 * WHAT IT DOES: One tick of a glide, which starts and stops softly.
 * HOW: The speed goes a part of the way to the wished speed, the spin a 32nd. When the frames are over the wished speed is 0, and it rests once every speed is below 0x2000.
 * Entry: the motion, the model. Exit: 1 while it moves, 0 at the end.
 */
s16 ActorGlideStep(ActorMover *motion, Actor *model) {
    s16 distance;

    if (motion->frames == 0 && TickWhole()) {
        motion->wished_speed.x = motion->wished_speed.y = motion->wished_speed.z = 0;
        if (ABS(motion->speed.x) < 0x2000 && ABS(motion->speed.y) < 0x2000 && ABS(motion->speed.z) < 0x2000) {
            if (model->next_motion != -1 && model->times <= 0) {
                ActorPlay(model, model->next_motion);
            }
            motion->state = MOTION_REST;
            return 0;
        }
    }
    if (TickWhole()) {
        motion->speed.x += (motion->wished_speed.x - motion->speed.x) / motion->ease;
        motion->speed.y += (motion->wished_speed.y - motion->speed.y) / motion->ease;
        motion->speed.z += (motion->wished_speed.z - motion->speed.z) / motion->ease;
        motion->spin += (motion->wished_spin - motion->spin) / 32;
    }
    motion->at.x += TickPart(motion->speed.x);
    motion->at.y += TickPart(motion->speed.y);
    motion->at.z += TickPart(motion->speed.z);
    motion->turn += TickPart(motion->spin);
    distance = ActorTurnDistance(motion, 0, motion->turn_goal, motion->turn);
    if ((motion->spin > 0 && distance < 0) || (motion->spin < 0 && distance > 0)) {
        motion->spin = 0;
        motion->turn = motion->turn_goal;
    } else if (motion->spin == 0) {
        motion->turn = motion->turn_goal;
    }
    if (motion->frames > 0 && TickLast()) {
        motion->frames--;
    }
    return 1;
}

/*
 * @routine 860B8AC4 ActorCircleStep
 * WHAT IT DOES: One tick of going round the middle of the scene.
 * HOW: Steps the angle, puts the figure on the circle and lets it look along it. All_frames of -1 goes on for ever.
 * Entry: the motion, the model. Exit: 1.
 */
s16 ActorCircleStep(ActorMover *motion, Actor *model) {
    s32 sine;
    s32 cosine;
    s32 distance;

    if (motion->frames > 0 || motion->all_frames == -1) {
        motion->angle += TickPart(motion->circle_step);
        cosine = Cosine(motion->angle) * 4;
        sine = Sine(motion->angle) * 4;
        motion->at.z = FIX_MUL(cosine, motion->radius);
        motion->at.x = FIX_MUL(sine, motion->radius);
        if (motion->circle_step > 0) {
            motion->turn_goal = (motion->angle + QUARTER_TURN) & FULL_TURN;
        } else if (motion->circle_step < 0) {
            motion->turn_goal = (motion->angle - QUARTER_TURN) & FULL_TURN;
        }
        motion->turn += TickPart(motion->spin);
        distance = ActorTurnDistance(motion, 0, motion->turn_goal, motion->turn);
        if ((motion->spin > 0 && distance < 0) || (motion->spin < 0 && distance > 0)) {
            motion->spin = 0;
            motion->turn = motion->turn_goal;
        } else if (motion->spin == 0) {
            motion->turn = motion->turn_goal;
        }
    } else {
        if (model->next_motion != -1) {
            ActorPlay(model, model->next_motion);
        }
        motion->state = MOTION_REST;
    }
    if (motion->frames > 0 && TickLast()) {
        motion->frames--;
    }
    return 1;
}

/*
 * @routine 860B8C3C ActorGrowStep
 * WHAT IT DOES: One tick of growing or shrinking.
 * HOW: Each of the three sizes steps to its goal and stops there.
 * Entry: the motion, the model (not used). Exit: nothing.
 */
void ActorGrowStep(ActorMover *motion, Actor *model) {
    if (motion->scale_step.x > 0) {
        motion->scale.x += TickPart(motion->scale_step.x);
        if (motion->scale.x > motion->scale_goal.x) {
            motion->scale.x = motion->scale_goal.x;
            motion->scale_step.x = 0;
        }
    } else if (motion->scale_step.x < 0) {
        motion->scale.x += TickPart(motion->scale_step.x);
        if (motion->scale.x < motion->scale_goal.x) {
            motion->scale.x = motion->scale_goal.x;
            motion->scale_step.x = 0;
        }
    }
    if (motion->scale_step.y > 0) {
        motion->scale.y += TickPart(motion->scale_step.y);
        if (motion->scale.y > motion->scale_goal.y) {
            motion->scale.y = motion->scale_goal.y;
            motion->scale_step.y = 0;
        }
    } else if (motion->scale_step.y < 0) {
        motion->scale.y += TickPart(motion->scale_step.y);
        if (motion->scale.y < motion->scale_goal.y) {
            motion->scale.y = motion->scale_goal.y;
            motion->scale_step.y = 0;
        }
    }
    if (motion->scale_step.z > 0) {
        motion->scale.z += TickPart(motion->scale_step.z);
        if (motion->scale.z > motion->scale_goal.z) {
            motion->scale.z = motion->scale_goal.z;
            motion->scale_step.z = 0;
        }
    } else if (motion->scale_step.z < 0) {
        motion->scale.z += TickPart(motion->scale_step.z);
        if (motion->scale.z < motion->scale_goal.z) {
            motion->scale.z = motion->scale_goal.z;
            motion->scale_step.z = 0;
        }
    }
}

/*
 * @routine 860B8D34 ActorJumpStep
 * WHAT IT DOES: One tick of a jump.
 * HOW: Adds the speed and the pull; it stands still where it comes down to height 0. The state stays.
 * Entry: the motion, the model (not used). Exit: 1.
 */
s16 ActorJumpStep(ActorMover *motion, Actor *model) {
    motion->at.x += TickPart(motion->speed.x);
    motion->at.y += TickPart(motion->speed.y);
    motion->at.z += TickPart(motion->speed.z);
    if (motion->speed.y < 0 && motion->at.y < 0) {
        motion->speed.x = 0;
        motion->speed.y = 0;
        motion->speed.z = 0;
        motion->at.y = 0;
        motion->pull = 0;
    }
    if (TickLast()) {
        motion->speed.y += motion->pull;
    }
    return 1;
}

/*
 * @routine 860B8DA8 ActorThrownStep
 * WHAT IT DOES: One tick of being thrown.
 * HOW: As a jump, but on the ground it goes on along x and z until the frames are over.
 * Entry: the motion, the model (not used). Exit: 1.
 */
s16 ActorThrownStep(ActorMover *motion, Actor *model) {
    motion->at.x += TickPart(motion->speed.x);
    motion->at.y += TickPart(motion->speed.y);
    motion->at.z += TickPart(motion->speed.z);
    if (motion->speed.y < 0 && motion->at.y < 0) {
        motion->speed.y = 0;
        motion->at.y = 0;
        motion->pull = 0;
    }
    if (TickLast()) {
        motion->speed.y += motion->pull;
    }
    if (!TickLast()) {
        return 1;
    }
    if (motion->frames == 0) {
        motion->state = MOTION_REST;
    } else {
        motion->frames--;
    }
    return 1;
}

/*
 * Takes a sixth of a figure's lean away in a step; below 10 it stands.
 */
static void ActorLeanLess(ActorMover *motion) {
    if (tick_rate == 1) {
        motion->lean += (-(motion->lean << 8) / 6) >> 8;
    } else {
        motion->lean -= TickEase(motion->lean, 6);
    }
    if (motion->lean < 10) {
        motion->lean = 0;
    }
}

/*
 * @routine 860B8E38 ActorMotionRun
 * WHAT IT DOES: Runs one tick of whatever a figure is doing.
 * HOW: Calls the step of its state, then lets it grow. At rest it stops at once and stands up from its lean by a sixth a frame; settling does the same and then takes the pose of standing.
 * Entry: the motion, the model. Exit: 1 while it moves; a spin and settling count as rest.
 */
s16 ActorMotionRun(ActorMover *motion, Actor *model) {
    s16 moved;

    moved = 0;
    switch (motion->state) {
    case MOTION_WALK:
    case 2:
    case MOTION_TURN:
    case MOTION_BACKWARD:
        moved = ActorWalkStep(motion, model);
        break;
    case MOTION_ARRIVE:
        moved = ActorSlideStep(motion, model);
        break;
    case MOTION_GLIDE:
        moved = ActorGlideStep(motion, model);
        break;
    case MOTION_CIRCLE:
        moved = ActorCircleStep(motion, model);
        break;
    case MOTION_JUMP:
        moved = ActorJumpStep(motion, model);
        break;
    case MOTION_SETTLE:
        motion->speed.x = 0;
        motion->speed.y = 0;
        motion->speed.z = 0;
        motion->spin = 0;
        motion->turn = motion->turn_goal;
        ActorLeanLess(motion);
        if (motion->lean == 0 && TickWhole()) {
            if (model != NULL) {
                ActorPlayThen(model, 0x79, model->next_motion, 1);
                motion->state = MOTION_REST;
            }
        }
        break;
    case MOTION_THROWN:
        moved = ActorThrownStep(motion, model);
        break;
    case MOTION_SPIN:
        ActorSpinStep(motion, model);
        break;
    case MOTION_REST:
    default:
        motion->speed.x = 0;
        motion->speed.y = 0;
        motion->speed.z = 0;
        motion->spin = 0;
        motion->turn = motion->turn_goal;
        ActorLeanLess(motion);
        break;
    }
    ActorGrowStep(motion, model);
    return moved;
}
