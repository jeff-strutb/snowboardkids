/* What a shot or a trap does to a rider: spun round, thrown up, frozen,
 * flattened, haunted, sent up under a parachute. */
#include "sbk.h"

#define KEPT_FLAGS 0xFE0C1FFB /* the flags that outlive a change of state */
#define FL_IN_AIR 0x1
#define FL_OFF_GROUND 0x200
#define FL_BACKWARD 0x400

#define GRAVITY 0xA000
#define HALF_TURN 0x800
#define IN_AIR(gain) (p->flags & FL_IN_AIR ? (gain) : 0) /* what weight takes off his speed while he falls */

extern s16 frame_counter;        /* counts ticks */

/*
 * @routine 80094288 RiderSlideFree
 * WHAT IT DOES: State 0xA of a rider: he slides on out of control for a
 *   second, facing the way he slides.
 * HOW: His heading is taken from his speed each tick. The drop is added to
 *   his height twice, so he falls twice as fast as he should, and what he fell is his
 *   speed in the next frame, so that it doubles; at 60 it grows by the root of two a tick in the
 *   air, while on the snow, which stops him in every tick, half of his weight counts. The
 *   time starts again while the surface under him is of kind 3.
 * Entry: the rider. Exit: nothing; state is 0 or 1 at the end.
 */
void RiderSlideFree(Player *p) {
    if (p->state_step == 0) {
        p->state_step++;
        p->flags &= ~FL_OFF_GROUND;
        p->flags &= KEPT_FLAGS;
        p->flags |= 0x1006000;
        if (p->motion != 0x12) {
            RiderMotionStart(p, 0x12);
        }
        p->state_timer = TICKS(29) + 1;
        p->stance_height = 0;
    }
    RiderMotionLoop(p);
    RiderLeanIntoTurn(p, p->speed_along, 0);
    p->speed.y -= tick_hz != 30 && (p->flags & FL_IN_AIR) ? (s32)(GRAVITY * 0.585786) : TickStep(GRAVITY);
    p->speed_limit = 0x80000;
    RiderLimitSpeed(&p->speed, p);
    if (!(p->flags & FL_IN_AIR)) {
        RiderPushAndFrictionPlain(p, 0, 0, 0, 0);
        p->board_sound_volume = 0x100;
        p->board_sound = 8;
        p->board_sound_pitch = 0.0f;
    }
    if (p->flags & FL_IN_AIR) {
        p->flags |= FL_OFF_GROUND;
    } else {
        p->flags &= ~FL_OFF_GROUND;
    }
    if (tick_hz == 30) {
        p->pos.y += p->speed.y * 2;
    } else {
        p->pos.y += (s32)(p->speed.y * 0.707107);
    }
    p->rise_limit = 0;
    p->pos.x += TickStep(p->speed.x);
    p->pos.z += TickStep(p->speed.z);
    p->heading = DirectionOfLine(p->speed.x, p->speed.z);
    if (p->flags & FL_BACKWARD) {
        p->heading += HALF_TURN;
    }
    if (p->surface != 3) {
        p->state_timer--;
        if (p->state_timer == 0) {
            p->flags &= KEPT_FLAGS;
            if (p->flags & FL_IN_AIR) {
                p->state = 1;
                p->state_step = 0;
                p->state_part = 0;
            } else {
                p->state = 0;
                p->state_step = 0;
                p->state_part = 0;
            }
        }
    } else {
        p->state_timer = TICKS(30);
    }
    p->rumble_time = 4;
    p->rumble_pattern = 2;
}

/*
 * @routine 80094480 RiderLieHit
 * WHAT IT DOES: State 0xC of a rider: he lies where a blow left him, sliding
 *   to a stop, until his time is up.
 * HOW: TICKS(30) less an eighth for each rider ahead of him; each button
 *   pressed takes TICKS(1) more off. The time only starts once he is on the ground. Then
 *   he gets up (state 8).
 * Entry: the rider. Exit: nothing; state changes at the end.
 */
void RiderLieHit(Player *p) {
    if (p->state_step == 0) {
        p->state_step++;
        RiderMotionStart(p, 0x14);
        p->flags &= KEPT_FLAGS;
        p->flags &= ~FL_OFF_GROUND;
        p->flags |= 0x1022000;
        p->stance_height = 0;
        p->state_value = 0;
        p->state_timer = TICKS(30) - p->place * TICKS(30) / 8;
        p->rumble_time = 1;
        p->rumble_pattern = 0;
    }
    RiderLeanIntoTurn(p, 0, 0);
    p->speed.y -= TickStep(GRAVITY);
    if (!(p->flags & FL_IN_AIR)) {
        RiderPushAndFrictionPlain(p, 0, 0x6000, 0x6000, 0x6000);
    }
    RiderMove(p, IN_AIR(GRAVITY));
    if (!(p->flags & FL_IN_AIR)) {
        RiderBoardSound(p);
        if (p->board_sound != 6 && p->board_sound != 0x1E) {
            p->board_sound_pitch = -6.0f;
        }
    }
    if (!(p->flags & FL_IN_AIR)) {
        p->state_timer = p->state_timer - TICKS(RiderStruggleCount(p)) - 1;
        if (p->state_timer < 0) {
            p->state_timer = 0;
        }
        if (RiderMotionOnce(p)) {
            p->flags &= ~FL_OFF_GROUND;
            if (p->state_timer == 0) {
                p->state = 8;
                p->state_step = 0;
                p->state_part = 0;
            }
        }
    } else {
        p->flags |= FL_OFF_GROUND;
        RiderMotionStart(p, 0x14);
        RiderMotionOnce(p);
        p->state_timer = TICKS(30);
        p->state_value = 7;
        if (!(p->flags & FL_IN_AIR)) {
            p->rumble_time = 1;
            p->rumble_pattern = 0;
        }
    }
}

/*
 * @routine 8009469C RiderFallBack
 * WHAT IT DOES: State 0xB of a rider: he falls over backwards and slides.
 * HOW: In the air a sixteenth of his level speed goes in two ticks, on the
 *   ground the snow brakes him. Once the animation is over and he is on the ground
 *   he lies (state 0xC).
 * Entry: the rider. Exit: nothing; state changes at the end.
 */
void RiderFallBack(Player *p) {
    if (p->state_step == 0) {
        p->state_step++;
        RiderMotionStart(p, 0x13);
        p->flags &= KEPT_FLAGS;
        p->flags |= 0x22200;
        p->pitch = 0;
        RiderLeanIntoTurn(p, 0, 0);
        p->stance_height = 0;
        p->rumble_time = 3;
        p->rumble_pattern = 0;
    }
    p->speed_limit = 0x60000;
    RiderLimitSpeed(&p->speed, p);
    p->speed.y -= TickStep(p->air_gravity);
    if (!(p->flags & FL_IN_AIR)) {
        RiderPushAndFrictionPlain(p, 0, 0x4000, 0x4000, 0x4000);
    } else {
        p->speed.x = tick_hz == 30 ? p->speed.x - p->speed.x / 16 : TickKeep(p->speed.x, 15, 16);
        p->speed.z = tick_hz == 30 ? p->speed.z - p->speed.z / 16 : TickKeep(p->speed.z, 15, 16);
    }
    RiderMove(p, IN_AIR(p->air_gravity));
    if (RiderMotionOnce(p) && !(p->flags & FL_IN_AIR)) {
        p->state = 0xC;
        p->state_step = 0;
        p->state_part = 0;
    }
}

/*
 * @routine 80094808 RiderBlownUp
 * WHAT IT DOES: State 0x1A of a rider: he is shot straight up, trailing
 *   smoke in every second of the console's frames, and comes down again.
 * HOW: Starts with an upward speed of 0x80000 and no level movement. After
 *   TICKS(20) he goes to lying (state 0xC) as soon as he is on the ground.
 * Entry: the rider. Exit: nothing; state changes at the end.
 */
void RiderBlownUp(Player *p) {
    if (p->state_step == 0) {
        p->state_step++;
        RiderMotionStart(p, 0x12);
        p->flags &= KEPT_FLAGS;
        p->flags |= 0x6204;
        p->pitch = 0;
        RiderLeanIntoTurn(p, 0, 0);
        p->stance_height = 0;
        p->speed.y = 0x80000;
        p->state_timer = TICKS(20);
    }
    if ((FRAMES(frame_counter) & 1) && TICK_WHOLE) {
        ObjectMakeRawWithArg(RiderSmokeInit, 5, 2, p->number);
    }
    p->speed.y -= TickStep(0x7000);
    RiderDrop(p, 0x7000);
    RiderMotionLoop(p);
    if (p->state_timer == 0) {
        if (!(p->flags & FL_IN_AIR)) {
            p->state = 0xC;
            p->state_step = 0;
            p->state_part = 0;
        }
    } else {
        p->state_timer--;
    }
    if (p->speed.y > 0) {
        p->rumble_time = 2;
        p->rumble_pattern = 3;
    }
}

/*
 * @routine 8009491C RiderSlideToFall
 * WHAT IT DOES: State 0xE of a rider: he slides on out of control for half a
 *   second, then falls.
 * HOW: As RiderSlideFree, the heading taken from the speed; at the end he
 *   lies (state 0xC).
 * Entry: the rider. Exit: nothing; state changes at the end.
 */
void RiderSlideToFall(Player *p) {
    if (p->state_step == 0) {
        p->state_step++;
        p->flags &= KEPT_FLAGS;
        p->flags |= 0x1006000;
        RiderMotionStart(p, 0x12);
        p->state_timer = TICKS(14) + 1;
        p->stance_height = 0;
    }
    RiderMotionLoop(p);
    RiderLeanIntoTurn(p, 0x10000, 0);
    p->speed.y -= TickStep(GRAVITY);
    RiderLimitSpeed(&p->speed, p);
    if (!(p->flags & FL_IN_AIR)) {
        p->flags &= ~FL_OFF_GROUND;
        RiderPushAndFrictionPlain(p, 0, 0, 0, 0);
        p->board_sound_volume = 0x100;
        p->board_sound = 8;
        p->board_sound_pitch = 0.0f;
    } else {
        p->flags |= FL_OFF_GROUND;
    }
    RiderMove(p, IN_AIR(GRAVITY));
    p->heading = DirectionOfLine(p->speed.x, p->speed.z);
    if (p->flags & FL_BACKWARD) {
        p->heading += HALF_TURN;
    }
    p->state_timer--;
    if (p->state_timer == 0) {
        p->state = 0xC;
        p->state_step = 0;
        p->state_part = 0;
    }
    p->rumble_time = 4;
    p->rumble_pattern = 2;
}

/*
 * @routine 80094A94 RiderFrozen
 * WHAT IT DOES: State 0x17 of a rider: he is frozen in a block of ice and breaks
 *   out.
 * HOW: TICKS(90) less an eighth for each rider ahead of him; each button
 *   pressed takes TICKS(1) more off. Then he flies off without a push (state 4).
 * Entry: the rider. Exit: nothing; state changes at the end.
 */
void RiderFrozen(Player *p) {
    if (p->state_step == 0) {
        p->state_step++;
        p->flags &= KEPT_FLAGS;
        p->flags |= 0x102000;
        RiderMotionStart(p, 0xE);
        p->state_timer = TICKS(90);
        p->stance_height = 0;
        RiderMotionLoop(p);
        p->speed.y = 0;
        ObjectMakeRawWithArg(IceBlockInit, 0, 0x64, p->number);
        p->state_timer -= p->state_timer * p->place / 8;
        p->rumble_time = 4;
        p->rumble_pattern = 0;
    }
    if (!(p->flags & FL_IN_AIR)) {
        p->flags &= ~FL_OFF_GROUND;
    } else {
        p->flags |= FL_OFF_GROUND;
    }
    RiderLeanIntoTurn(p, 0, 0);
    p->speed.y -= TickStep(GRAVITY);
    RiderDrop(p, IN_AIR(GRAVITY));
    p->state_timer = p->state_timer - TICKS(RiderStruggleCount(p)) - 1;
    if (p->state_timer < 0) {
        p->state_timer = 0;
    }
    if (p->state_timer == 0) {
        p->state = 4;
        p->state_step = 0;
        p->state_part = 0;
        p->push_x = 0;
        p->push_z = 0;
    }
}

/*
 * @routine 80094BEC RiderFlattened
 * WHAT IT DOES: State 0x18 of a rider: he is flattened and pops back into
 *   shape.
 * HOW: squash is the picture of his shape, TICKS(8) his full height. He stays
 *   flat for TICKS(90), less an eighth for each rider ahead of him and TICKS(1) for each
 *   button pressed, which also makes the shape twitch to 3. Then the shape runs to 7,
 *   starts again from 2, runs to 8, and he rides on.
 * Entry: the rider. Exit: nothing; state is 0 at the end.
 */
void RiderFlattened(Player *p) {
    s32 presses;

    p->board_roll = 0;
    RiderLeanIntoTurn(p, 0, 0);
    p->speed.y -= TickStep(GRAVITY);
    RiderDrop(p, IN_AIR(GRAVITY));
    if (!(p->flags & FL_IN_AIR)) {
        p->flags &= ~FL_OFF_GROUND;
    } else {
        p->flags |= FL_OFF_GROUND;
    }
    switch (p->state_step) {
    case 0:
        p->state_step++;
        p->flags &= KEPT_FLAGS;
        p->flags |= 0x1202000;
        p->squash = TICKS(1);
        RiderMotionStart(p, 1);
        p->state_timer = TICKS(90);
        p->stance_height = 0;
        RiderMotionLoop(p);
        p->speed.y = 0;
        p->state_timer -= p->state_timer * p->place / 8;
        p->rumble_time = 6;
        p->rumble_pattern = 0;
    case 1:
        if (p->squash != TICKS(1)) {
            p->squash--;
        }
        presses = RiderStruggleCount(p);
        if (presses != 0) {
            p->squash = TICKS(3);
        }
        p->state_timer = p->state_timer - TICKS(presses) - 1;
        if (p->state_timer < 0) {
            p->state_timer = 0;
        }
        if (p->state_timer == 0) {
            p->state_step++;
            p->squash = TICKS(1);
        }
        break;
    case 2:
        p->squash++;
        if (p->squash == TICKS(7)) {
            p->state_step++;
            p->squash = TICKS(2);
        }
        break;
    case 3:
        p->squash++;
        if (p->squash == TICKS(8)) {
            p->flags &= KEPT_FLAGS;
            p->state = 0;
            p->state_step = 0;
            p->state_part = 0;
            p->flatten_guard = TICKS(60);
        }
        break;
    }
}

/*
 * @routine 80094DF8 RiderHaunted
 * WHAT IT DOES: State 0x19 of a rider: a ghost holds him for up to eight seconds
 *   and he cannot steer.
 * HOW: Makes the ghost and slides on by himself. The time is
 *   less an eighth for each rider ahead of him, and each button pressed takes TICKS(1)
 *   more off.
 * Entry: the rider. Exit: nothing; state is 0 or 1 at the end.
 */
void RiderHaunted(Player *p) {
    if (p->state_step == 0) {
        p->state_step++;
        p->flags &= KEPT_FLAGS;
        p->flags |= 0x400000;
        p->state_timer = TICKS(240);
        RiderMotionStart(p, 1);
        RiderMotionLoop(p);
        ObjectMakeRawWithArg(SnowmanShellInit, 0, 0x3C, p->number);
        p->state_timer -= p->state_timer * p->place / 8;
        p->rumble_time = 4;
        p->rumble_pattern = 0;
    }
    if (!(p->flags & FL_IN_AIR)) {
        p->flags &= ~FL_OFF_GROUND;
        RiderLeanIntoTurn(p, p->speed_along, 0);
        p->speed.y -= TickStep(p->gravity);
        RiderPushAndFriction(p, 0, 0, p->friction_across, p->friction_ahead, p->friction_back);
    } else {
        p->flags |= FL_OFF_GROUND;
        p->speed.y -= TickStep(p->air_gravity);
        RiderLimitSpeed(&p->speed, p);
    }
    p->state_timer = p->state_timer - TICKS(RiderStruggleCount(p)) - 1;
    if (p->state_timer < 0) {
        p->state_timer = 0;
    }
    if (p->state_timer == 0) {
        if (!(p->flags & FL_OFF_GROUND)) {
            p->flags &= KEPT_FLAGS;
            p->state = 0;
            p->state_step = 0;
            p->state_part = 0;
        } else {
            p->flags &= KEPT_FLAGS;
            p->state = 1;
            p->state_step = 0;
            p->state_part = 0;
        }
    }
    RiderMove(p, IN_AIR(p->air_gravity));
    if (!(p->flags & FL_IN_AIR)) {
        RiderBoardSound(p);
    }
}

/*
 * @routine 80094FF4 RiderParachute
 * WHAT IT DOES: State 0x1B of a rider: he is thrown high up and drifts down
 *   slowly, turning, under a parachute.
 * HOW: Rises from a speed of 0x80000; at the top the parachute is made once,
 *   and from there he gains only 0x800 in two ticks and turns by 0x40. A sixty-fourth of
 *   the level speed goes in two ticks. state_value is 1 between two of the console's frames
 *   of the rise, which ends only at the end of one: he always drifts from the same height. On the ground he gets up (state 8).
 * Entry: the rider. Exit: nothing; state changes at the end.
 */
void RiderParachute(Player *p) {
    s32 pull;

    if (p->state_step == 0) {
        p->state_step++;
        RiderMotionStart(p, 0x13);
        p->flags &= KEPT_FLAGS;
        p->flags |= 0x822204;
        p->pitch = 0;
        p->stance_height = 0;
        p->speed.y = 0x80000;
        p->state_part = 0;
        if (tick_hz != 30) {
            p->state_value = 0;
        }
        p->rumble_time = 4;
        p->rumble_pattern = 0;
    }
    RiderLeanIntoTurn(p, 0, 0);
    if (p->speed.y > 0 || (tick_hz != 30 && p->state_part == 0 && p->state_value != 0)) {
        pull = 0x7000;
        if (tick_hz != 30) {
            p->state_value ^= 1;
        }
    } else {
        pull = 0x800;
        if (p->state_part == 0) {
            p->state_part++;
            ObjectMakeRawWithArg(ParachuteInit, 0, 3, p->number);
        }
        p->heading += TickStep(0x40);
    }
    p->speed.y -= TickStep(pull);
    p->speed.x = tick_hz == 30 ? p->speed.x - (p->speed.x >> 6) : TickKeep(p->speed.x, 63, 64);
    p->speed.z = tick_hz == 30 ? p->speed.z - (p->speed.z >> 6) : TickKeep(p->speed.z, 63, 64);
    RiderMove(p, pull);
    RiderMotionOnce(p);
    if (p->speed.y < 0 && !(p->flags & FL_IN_AIR)) {
        p->state = 8;
        p->state_step = 0;
        p->state_part = 0;
        p->flags &= ~FL_OFF_GROUND;
    }
}

/*
 * @routine 80095164 RiderSlideToFallLong
 * WHAT IT DOES: State 0x28 of a rider: as RiderSlideToFall, for 1 to 1.5 seconds.
 * HOW: The time is TICKS(30) and a sixteenth of a random byte.
 * Entry: the rider. Exit: nothing; state is 0xC at the end.
 */
void RiderSlideToFallLong(Player *p) {
    if (p->state_step == 0) {
        p->state_step++;
        p->flags &= KEPT_FLAGS;
        p->flags |= 0x1006000;
        RiderMotionStart(p, 0x12);
        p->state_timer = TICKS(29) + 1;
        p->state_timer += TICKS(RandomDraw() >> 4);
        p->stance_height = 0;
    }
    RiderMotionLoop(p);
    RiderLeanIntoTurn(p, 0x10000, 0);
    p->speed.y -= TickStep(GRAVITY);
    RiderLimitSpeed(&p->speed, p);
    if (!(p->flags & FL_IN_AIR)) {
        p->flags &= ~FL_OFF_GROUND;
        RiderPushAndFrictionPlain(p, 0, 0, 0, 0);
        p->flags &= ~FL_OFF_GROUND;
        p->board_sound_volume = 0x100;
        p->board_sound = 8;
        p->board_sound_pitch = 0.0f;
    } else {
        p->flags |= FL_OFF_GROUND;
    }
    RiderMove(p, IN_AIR(GRAVITY));
    p->heading = DirectionOfLine(p->speed.x, p->speed.z);
    if (p->flags & FL_BACKWARD) {
        p->heading += HALF_TURN;
    }
    p->state_timer--;
    if (p->state_timer == 0) {
        p->state = 0xC;
        p->state_step = 0;
        p->state_part = 0;
    }
    p->rumble_time = 4;
    p->rumble_pattern = 2;
}
