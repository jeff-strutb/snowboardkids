/* The helicopter that flies over two of the courses. Each stretch of its flight
 * is a routine of its own that names the speeds it wants: turning rotor, climb,
 * speed ahead and turn. Four small routines bring the present ones closer a
 * step a frame, and HelicopterMove moves it. The laps start the stretches. */
#include "sbk.h"

extern u8 helicopter_body_dl[];
extern u8 helicopter_rotor_dl[];

#ifndef G_MW_SEGMENT
#endif

typedef struct Helicopter {
    OBJECT_HEAD(Helicopter);
    Vec3i pos;             /* 0x18 */
    s32 climb;             /* 0x24 */
    s32 speed;             /* 0x28: straight ahead */
    s16 heading;           /* 0x2C: 0x1000 is a full turn */
    s16 bank;              /* 0x2E */
    s16 pitch;             /* 0x30 */
    s16 lean;              /* 0x32: 0 to 0x800, grows while it gathers speed */
    s16 turn;              /* 0x34: added to heading each frame */
    s16 rotor;             /* 0x36: the rotor's angle */
    s16 rotor_speed;       /* 0x38 */
    s16 timer;             /* 0x3A */
    Mtx *body_mtx;         /* 0x3C */
    Mtx *rotor_mtx;        /* 0x40 */
    s8 ready;              /* 0x44: the matrices are made */
} Helicopter;

#define FULL_SPEED 0x100000
#define ROTOR_FAST 0x130
#define ROTOR_SLOW 0x30

extern s16 loaded_blocks[];         /* handles of the loaded files */
extern s16 course;           /* the course */
extern Gfx *gfx_next;          /* where the display list goes on */
extern void *scene_draw_list_5;
extern u8 first_view_of_frame;            /* set while matrices are to be made anew */

void *MemoryAddress(s32 handle);
void DrawQueueAdd();
Mtx *MatrixMake(Xform *x);
s32 ViewDrawsPoint(Vec3i *pos);
void ObjectSetUpdate();
s32 Sine(s16 angle);
s32 Cosine(s16 angle);
void TurnY(Xform *x, s16 angle);
void TurnZXY(Xform *x, s16 pitch, s16 heading, s16 bank);
void XformJoin(Xform *a, Xform *b, Xform *out);

/*
 * @routine 8005616C HelicopterDraw
 * WHAT IT DOES: Draws the helicopter, body and rotor, when it can be seen.
 * HOW: The body's matrix is its pitch, heading and bank at its place; the
 *   rotor's is a turn about the upright and a lift, on top of that. Nothing
 *   sets the flag that says they are made, so they are made at every call.
 *   Both lists lie in segment 2.
 * Entry: the object. Exit: nothing.
 */
void HelicopterDraw(Helicopter *o) {
    s32 unused1;
    Xform spin;
    Xform body;
    Xform rotor;
    s32 unused2;

    if (first_view_of_frame != 0) {
        o->ready = 0;
    }
    if (ViewDrawsPoint(&o->pos) != 0) {
        if (o->ready == 0) {
            TurnY(&spin, o->rotor);
            spin.x = 0;
            spin.y = 0x600000;
            spin.z = 0;
            TurnZXY(&body, o->pitch, o->heading + 0x800, o->bank);
            body.x = o->pos.x;
            body.y = o->pos.y;
            body.z = o->pos.z;
            XformJoin(&spin, &body, &rotor);
            o->body_mtx = MatrixMake(&body);
            o->rotor_mtx = MatrixMake(&rotor);
        }
        if (o->rotor_mtx != NULL) {
            gDPPipeSync(gfx_next++);
            gSPSegment(gfx_next++, 2, MemoryAddress(loaded_blocks[10]));
            gSPSegment(gfx_next++, 3, MemoryAddress(loaded_blocks[11]));
            gSPMatrix(gfx_next++, o->body_mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
            gSPDisplayList(gfx_next++, helicopter_body_dl);
            gSPMatrix(gfx_next++, o->rotor_mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
            gSPDisplayList(gfx_next++, helicopter_rotor_dl);
        }
    }
}

/*
 * @routine 80056348 HelicopterEaseRotor
 * WHAT IT DOES: Brings the rotor's speed closer to the one wanted.
 * HOW: By 4 a frame at most.
 * Entry: the object, the speed wanted. Exit: nothing.
 */
void HelicopterEaseRotor(Helicopter *o, s16 wanted) {
    s16 step;

    step = wanted - o->rotor_speed;
    if (step > 4) {
        step = 4;
    }
    if (step < -4) {
        step = -4;
    }
    o->rotor_speed += step;
}

/*
 * @routine 8005638C HelicopterEaseClimb
 * WHAT IT DOES: Brings the climb closer to the one wanted.
 * HOW: By 0x2000 a frame at most.
 * Entry: the object, the climb wanted. Exit: nothing.
 */
void HelicopterEaseClimb(Helicopter *o, s32 wanted) {
    s32 step;

    step = wanted - o->climb;
    if (step > 0x2000) {
        step = 0x2000;
    }
    if (step < -0x2000) {
        step = -0x2000;
    }
    o->climb += step;
}

/*
 * @routine 800563C4 HelicopterEaseSpeed
 * WHAT IT DOES: Brings the speed ahead closer to the one wanted and leans the
 *   helicopter to suit.
 * HOW: By 0x2000 a frame at most. Moving and not slowing down it leans on, up
 *   to 0x800; else it comes back.
 * Entry: the object, the speed wanted. Exit: nothing.
 */
void HelicopterEaseSpeed(Helicopter *o, s32 wanted) {
    s32 step;

    step = wanted - o->speed;
    if (step > 0x2000) {
        step = 0x2000;
    }
    if (step < -0x2000) {
        step = -0x2000;
    }
    if (step >= 0 && o->speed != 0) {
        if (o->lean < 0x800) {
            o->lean += 0x28;
        }
    } else {
        if (o->lean != 0) {
            o->lean -= 0x28;
        }
    }
    o->speed += step;
}

/*
 * @routine 80056444 HelicopterEaseTurn
 * WHAT IT DOES: Brings the turn closer to the one wanted and banks to suit.
 * HOW: By 4 a frame at most; the bank goes an eighth of the way to twice the
 *   turn, to the other side.
 * Entry: the object, the turn wanted. Exit: nothing.
 */
void HelicopterEaseTurn(Helicopter *o, s16 wanted) {
    s16 step;

    step = wanted - o->turn;
    if (step > 4) {
        step = 4;
    }
    if (step < -4) {
        step = -4;
    }
    o->turn += step;
    o->bank += (-o->turn * 2 - o->bank) >> 3;
}

/*
 * @routine 800564A8 HelicopterMove
 * WHAT IT DOES: Moves the helicopter by its speeds and has it drawn.
 * HOW: Turns rotor and heading, climbs, and goes ahead along the heading by its
 *   sine and cosine. The pitch follows the lean along a cosine.
 * Entry: the object. Exit: nothing.
 */
void HelicopterMove(Helicopter *o) {
    s32 across;
    s32 along;

    o->rotor += o->rotor_speed;
    o->heading += o->turn;
    o->pos.y += o->climb;
    across = Sine(o->heading);
    along = Cosine(o->heading);
    o->pos.x += (s64)-o->speed * across / 0x1000;
    o->pos.z += (s64)-o->speed * along / 0x1000;
    o->pitch = 0x80 - (Sine(o->lean + 0x400) + 0x1000) / 64;
    DrawQueueAdd(&scene_draw_list_5, HelicopterDraw, o);
}

/*
 * @routine 800565E8 HelicopterThreeFlyThird
 * WHAT IT DOES: Course 3, the last stretch: flies off level in a slow turn, for good.
 * HOW: Speeds only.
 * Entry: the object. Exit: nothing.
 */
void HelicopterThreeFlyThird(Helicopter *o) {
    HelicopterEaseRotor(o, ROTOR_FAST);
    HelicopterEaseClimb(o, 0);
    HelicopterEaseSpeed(o, FULL_SPEED);
    HelicopterEaseTurn(o, 10);
    HelicopterMove(o);
}

/*
 * @routine 8005663C HelicopterThreeAwaitThird
 * WHAT IT DOES: Course 3: holds the helicopter ready for its last flight until the
 *   first rider is on lap 2.
 * HOW: Sets the place and speeds again each frame; nothing draws it meanwhile.
 * Entry: the object. Exit: nothing.
 */
void HelicopterThreeAwaitThird(Helicopter *o) {
    o->pos.x = -0x4AE5EC5D;
    o->pos.y = -0x2F17A4BD;
    o->pos.z = -0x659BAD9C;
    o->pitch = 0;
    o->heading = 0x17A0;
    o->bank = 0;
    o->rotor_speed = ROTOR_FAST;
    o->turn = 0;
    o->climb = 0;
    o->speed = FULL_SPEED;
    o->timer = 0;
    if (riders[0].lap == 2) {
        ObjectSetUpdate(o, HelicopterThreeFlyThird);
    }
}

/*
 * @routine 800566C0 HelicopterThreeFlySecond
 * WHAT IT DOES: Course 3: flies down and a little to the side until its time is up.
 * HOW: Then HelicopterThreeAwaitThird takes it away.
 * Entry: the object. Exit: nothing.
 */
void HelicopterThreeFlySecond(Helicopter *o) {
    HelicopterEaseRotor(o, ROTOR_FAST);
    HelicopterEaseClimb(o, -0x20000);
    HelicopterEaseSpeed(o, FULL_SPEED);
    HelicopterEaseTurn(o, -3);
    HelicopterMove(o);
    o->timer--;
    if (o->timer == 0) {
        ObjectSetUpdate(o, HelicopterThreeAwaitThird);
    }
}

/*
 * @routine 8005673C HelicopterThreeAwaitSecond
 * WHAT IT DOES: Course 3: holds the helicopter ready for its second flight until
 *   the first rider is on lap 1.
 * HOW: Sets the place and speeds again each frame; nothing draws it meanwhile.
 * Entry: the object. Exit: nothing.
 */
void HelicopterThreeAwaitSecond(Helicopter *o) {
    o->pos.x = 0x5CA84CF;
    o->pos.y = 0xD0C976;
    o->pos.z = -0x55C25B6;
    o->pitch = 0;
    o->heading = 0x15E0;
    o->bank = 0;
    o->rotor_speed = ROTOR_FAST;
    o->turn = 0;
    o->climb = 0;
    o->speed = FULL_SPEED;
    o->timer = 0x154;
    if (riders[0].lap == 1) {
        ObjectSetUpdate(o, HelicopterThreeFlySecond);
    }
}

/*
 * @routine 800567C4 HelicopterThreeFlyOn
 * WHAT IT DOES: Course 3: flies straight on until its time is up.
 * HOW: Then HelicopterThreeAwaitSecond takes it away.
 * Entry: the object. Exit: nothing.
 */
void HelicopterThreeFlyOn(Helicopter *o) {
    HelicopterEaseRotor(o, ROTOR_FAST);
    HelicopterEaseClimb(o, 0);
    HelicopterEaseSpeed(o, FULL_SPEED);
    HelicopterEaseTurn(o, 0);
    HelicopterMove(o);
    o->timer--;
    if (o->timer == 0) {
        ObjectSetUpdate(o, HelicopterThreeAwaitSecond);
    }
}

/*
 * @routine 80056840 HelicopterThreeFlyTurn
 * WHAT IT DOES: Course 3: flies a sharp turn.
 * HOW: For 42 frames, then straight on for 150.
 * Entry: the object. Exit: nothing.
 */
void HelicopterThreeFlyTurn(Helicopter *o) {
    HelicopterEaseRotor(o, ROTOR_FAST);
    HelicopterEaseClimb(o, 0);
    HelicopterEaseSpeed(o, FULL_SPEED);
    HelicopterEaseTurn(o, 0x30);
    HelicopterMove(o);
    o->timer--;
    if (o->timer == 0) {
        o->timer = 150;
        ObjectSetUpdate(o, HelicopterThreeFlyOn);
    }
}

/*
 * @routine 800568C0 HelicopterThreeTakeOff
 * WHAT IT DOES: Course 3: takes off, straight ahead and up.
 * HOW: For 106 frames, then the turn. The timer counts before the move.
 * Entry: the object. Exit: nothing.
 */
void HelicopterThreeTakeOff(Helicopter *o) {
    HelicopterEaseRotor(o, ROTOR_FAST);
    HelicopterEaseClimb(o, 0x20000);
    HelicopterEaseSpeed(o, FULL_SPEED);
    HelicopterEaseTurn(o, 0);
    o->timer--;
    HelicopterMove(o);
    if (o->timer == 0) {
        o->timer = 42;
        ObjectSetUpdate(o, HelicopterThreeFlyTurn);
    }
}

/*
 * @routine 80056940 HelicopterThreeStand
 * WHAT IT DOES: Course 3: stands with its rotor gathering speed until the first
 *   rider comes by.
 * HOW: The rider's part of the course, path_piece, is to be 0x35.
 * Entry: the object. Exit: nothing.
 */
void HelicopterThreeStand(Helicopter *o) {
    HelicopterEaseRotor(o, ROTOR_FAST);
    HelicopterMove(o);
    if (riders[0].path_piece == 0x35) {
        o->timer = 106;
        ObjectSetUpdate(o, HelicopterThreeTakeOff);
    }
}

/*
 * @routine 80056998 HelicopterThreeInit
 * WHAT IT DOES: Course 3: puts the helicopter on the ground, rotor still.
 * HOW: Leaves speed as the empty object had it, 0.
 * Entry: the object. Exit: nothing.
 */
void HelicopterThreeInit(Helicopter *o) {
    o->pos.x = -0x193BA0B0;
    o->pos.y = -0x12C36305;
    o->pos.z = -0x2EB3297E;
    o->pitch = 0;
    o->heading = 0x1610;
    o->bank = 0;
    o->rotor_speed = 0;
    o->turn = 0;
    o->climb = 0;
    o->timer = 30;
    ObjectSetUpdate(o, HelicopterThreeStand);
}

/*
 * @routine 80056A04 HelicopterSixFly
 * WHAT IT DOES: Course 6, the last stretch: flies off level in a turn, for good.
 * HOW: Speeds only.
 * Entry: the object. Exit: nothing.
 */
void HelicopterSixFly(Helicopter *o) {
    HelicopterEaseRotor(o, ROTOR_FAST);
    HelicopterEaseClimb(o, 0);
    HelicopterEaseSpeed(o, FULL_SPEED);
    HelicopterEaseTurn(o, 0x18);
    HelicopterMove(o);
}

/*
 * @routine 80056A58 HelicopterSixPlaceInAir
 * WHAT IT DOES: Course 6: puts the helicopter in the air for its last flight.
 * HOW: Rotor from rest, full speed ahead at once.
 * Entry: the object. Exit: nothing.
 */
void HelicopterSixPlaceInAir(Helicopter *o) {
    o->pos.x = -0xFB6429E;
    o->pos.y = -0xF17878F;
    o->pos.z = -0x25F821D0;
    o->pitch = 0;
    o->heading = 0x1070;
    o->bank = 0;
    o->rotor_speed = 0;
    o->turn = 0;
    o->climb = 0;
    o->speed = FULL_SPEED;
    o->timer = 30;
    ObjectSetUpdate(o, HelicopterSixFly);
}

/*
 * @routine 80056ACC HelicopterSixStandFast
 * WHAT IT DOES: Course 6: stands with its rotor gathering speed until the first
 *   rider is on lap 2.
 * HOW: Then HelicopterSixPlaceInAir takes it to where it flies.
 * Entry: the object. Exit: nothing.
 */
void HelicopterSixStandFast(Helicopter *o) {
    HelicopterEaseRotor(o, ROTOR_FAST);
    HelicopterMove(o);
    if (riders[0].lap == 2) {
        ObjectSetUpdate(o, HelicopterSixPlaceInAir);
    }
}

/*
 * @routine 80056B1C HelicopterSixPlaceAgain
 * WHAT IT DOES: Course 6: puts the helicopter back on the ground, rotor still.
 * HOW: As HelicopterSixInit did, a little higher.
 * Entry: the object. Exit: nothing.
 */
void HelicopterSixPlaceAgain(Helicopter *o) {
    o->pos.x = -0x54B03A8A;
    o->pos.y = -0x1EC0438D;
    o->pos.z = -0x2D4D9BDD;
    o->pitch = 0;
    o->heading = 0xDF0;
    o->bank = 0;
    o->rotor_speed = 0;
    o->turn = 0;
    o->climb = 0;
    o->timer = 30;
    ObjectSetUpdate(o, HelicopterSixStandFast);
}

/*
 * @routine 80056B88 HelicopterSixStandSlow
 * WHAT IT DOES: Course 6: stands with its rotor turning slowly until the first
 *   rider is on lap 1.
 * HOW: Then HelicopterSixPlaceAgain.
 * Entry: the object. Exit: nothing.
 */
void HelicopterSixStandSlow(Helicopter *o) {
    HelicopterEaseRotor(o, ROTOR_SLOW);
    HelicopterMove(o);
    if (riders[0].lap == 1) {
        ObjectSetUpdate(o, HelicopterSixPlaceAgain);
    }
}

/*
 * @routine 80056BD8 HelicopterSixInit
 * WHAT IT DOES: Course 6: puts the helicopter on the ground, rotor still.
 * HOW: Leaves speed as the empty object had it, 0.
 * Entry: the object. Exit: nothing.
 */
void HelicopterSixInit(Helicopter *o) {
    o->pos.x = -0x54B03A8A;
    o->pos.y = -0x1F31238D;
    o->pos.z = -0x2D4D9BDD;
    o->pitch = 0;
    o->heading = 0xDF0;
    o->bank = 0;
    o->rotor_speed = 0;
    o->turn = 0;
    o->climb = 0;
    o->timer = 30;
    ObjectSetUpdate(o, HelicopterSixStandSlow);
}

/*
 * @routine 80056C44 HelicopterInit
 * WHAT IT DOES: Starts the helicopter of courses 3 and 6.
 * HOW: On another course nothing follows and the object idles.
 * Entry: the object. Exit: nothing.
 */
void HelicopterInit(Helicopter *o) {
    if (course == 3) {
        ObjectSetUpdate(o, HelicopterThreeInit);
    }
    if (course == 6) {
        ObjectSetUpdate(o, HelicopterSixInit);
    }
}
