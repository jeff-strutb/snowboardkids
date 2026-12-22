/* The hurt rider: what each kind of blow does to it, one routine for each, from
 * the first frame till it is on its board again. */
#include "sbk2.h"

/* what lies ready for a race; only the pushes are used here */
typedef struct RaceData {
    /* 0x000 */ u8 pad000[0xB4];
    /* 0x0B4 */ Vec3i push[4];     /* what a boost adds to the speed in a frame */
    /* 0x0E4 */ Vec3i in_front;    /* from a rider to where the stars of a blow are shown */
    /* 0x0F0 */ u8 pad0F0[0xE4];
    /* 0x1D4 */ Vec3i ground_push[2]; /* as push, on the third kind of ground */
} RaceData;

typedef struct Ground { void *parts[5]; } Ground;

/* the memory of the race's scene */
typedef struct Race {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *players;
    /* 0x14 */ u8 pad14[0x18];
    /* 0x2C */ s32 pad2C;
    /* 0x30 */ Ground ground;
    /* 0x44 */ u8 *pad44;
    /* 0x48 */ RaceData *data;
    /* 0x4C */ u8 pad4C[0xE];
    /* 0x5A */ u8 targets_hit;
    /* 0x5B */ u8 pad5B;
    /* 0x5C */ u8 course;
    /* 0x5D */ u8 view_count;
    /* 0x5E */ u8 rider_count;
    /* 0x5F */ u8 pad5F[4];
    /* 0x63 */ u8 lift;            /* counts down while a rider keeps the lift */
    /* 0x64 */ u8 order[4];        /* the riders by place */
    /* 0x68 */ u8 pad68[0xC];
    /* 0x74 */ u8 last_lap;
    /* 0x75 */ u8 pad75;
    /* 0x76 */ u8 paused;
    /* 0x77 */ u8 pad77[2];
    /* 0x79 */ u8 waiting;         /* the start signal is not out yet */
    /* 0x7A */ u8 mode;
    /* 0x7B */ u8 over;
    /* 0x7C */ u8 pad7C;
    /* 0x7D */ u8 lost;
} Race;

enum {
    MODE_RACE = 0, MODE_BOSS_7 = 1, MODE_BOSS_3 = 2, MODE_BOSS_11 = 3, MODE_COINS = 4, MODE_SHOTS = 5,
    MODE_TRICKS = 6, MODE_VERSUS = 8, MODE_LESSON = 9, MODE_DEMO = 0xA, MODE_INTRO = 0xB
};

/* a rider's field read with the sign it has here */
#define S8(field) (*(s8 *)&(field))
#define S16(field) (*(s16 *)&(field))
#define U16(field) (*(u16 *)&(field))

/* rider_flags */
#define AIRBORNE 0x1
#define BACKWARDS 0x2             /* rides with the other end of the board ahead */
#define HALF_SPEED 0x10
#define NEAR_WALLS 0x20           /* the walls let it come closer for a while */
#define ON_SLOPE 0x40             /* is tilted as the ground is in this frame */
#define ON_LIFT 0x180             /* does not touch the others, nor the course */
#define TUMBLES 0x800             /* the body is turned by a flip */
#define IN_TRICK 0x1000
#define IN_FLIP 0x4000
#define IN_GRAB 0x8000
#define WAS_AIRBORNE 0x10000
#define ON_WALL 0x20000
#define AT_GOAL 0x80000
#define SPECIAL_WON 0x100000
#define FAR_BEHIND 0x1000000

#define FULL_TURN 0x2000
#define HALF_TURN 0x1000
#define TURN_MASK 0x1FFF

/* rider_state_kind while a rider is hurt */
enum {
    HURT_SHOVED = 0, HURT_SHOVED_BACK = 1, HURT_THROWN = 2, HURT_LYING = 3, HURT_GETS_UP = 4, HURT_SLIDES = 5, HURT_LOST_BALANCE = 6,
    HURT_THROWN_FAR = 7, HURT_LYING_LONG = 8, HURT_OFF_COURSE = 9, HURT_OFF_COURSE_LIES = 0xA, HURT_PUT_BACK = 0xB, HURT_SET_DOWN = 0xC,
    HURT_GETS_UP_LATE = 0xD, HURT_PARACHUTE = 0xE, HURT_HELD = 0xF, HURT_DROPS = 0x10, HURT_WRAPPED = 0x11, HURT_SLIDES_ON = 0x12,
    HURT_BLOWN_AWAY = 0x13, HURT_BLOWN_SLIDES = 0x14, HURT_CARRIED_UP = 0x15, HURT_FLATTENED = 0x16
};
enum { STATE_HURT = 2 };          /* rider_state */

/* hurt_flags: what others see of it */
#define DOWN 0x1
#define SLIDES 0x2
#define NO_BALANCE 0x4
#define OFF_COURSE 0x8
#define FLATTENED 0x10
#define ON_PARACHUTE 0x20
#define HELD 0x40
#define WRAPPED 0x80
#define PUSHED 0x100
#define BLOWN 0x200
#define CARRIED 0x400

enum { SET_FREE = 0x1 };          /* shell_touched: what holds the rider has gone */
enum { GROUND_NO_FALL = 1 };      /* ground_kind: the kind of ground where a rider does not fall */
enum { MOTION_OVER = 0xFFFF };    /* pose: the next motion starts without a passage */
enum { FALL = 0x6000 };           /* what each frame takes from the way up */
enum { FACE_HURT = 3 };

enum {
    ANIM_RIDE = 0, ANIM_SHOVED_BACK = 7, ANIM_SHOVED = 8, ANIM_THROWN = 9, ANIM_LIES = 0xA, ANIM_GETS_UP = 0xB, ANIM_SLIDES = 0xC,
    ANIM_THROWN_FAR = 0xE, ANIM_LIES_LONG = 0xF, ANIM_GETS_UP_LATE = 0x10, ANIM_CALLS = 0x11, ANIM_WAITS = 0x12
};
enum { SOUND_BLOW = 0xD, SOUND_FALL = 0x25, SOUND_FLATTENED = 0x34 };

#define POS(p) ((Vec3i *)&(p)->place_x)
#define LAST_POS(p) ((Vec3i *)&(p)->last_place_x)
#define SPEED(p) ((Vec3i *)&(p)->speed_x)
#define BLOW(p) ((Vec3i *)&(p)->asked_push_x)

/* a flattened rider's size, and for how many frames */
typedef struct Squash {
    s16 time;
    u16 size;
} Squash;

extern s32 (*hurt_parts[])(Player *);
extern Vec3i slide_least;           /* the slowest slide, along the board */
extern Vec3i put_back_place;           /* where on a piece of the course a rider is put back */
extern Squash flat_sizes[];

s32 LyingModelMake(Player *p);
void EnclosingModelMake(Player *p);
s32 HeldModelMake(Player *p);
s32 WhirlingModelMake(Player *p);
void OverheadSignMake(Player *p);
s32 DroppedItemMake(Vec3i *at, u16 piece, Vec3i *speed, s32 second, s32 item);
void RiderPuffMakeStar(Player *p);
void RiderPuffMakeGround(Player *p, s32 ground);
void ShotEndPuffMake(Vec3i *at);
void RiderRingMakeGround(Player *p, s32 ground);
void SoundAt(Vec3i *at, s32 sound);
void VoiceOneOfTwo(Player *p);
s16 CourseWayAt(Player *p);
void RiderMoveRepeat(Player *p, s32 motion);
s32 RiderMoveOnce(Player *p, s32 motion);
void RiderFaceSet(Player *p, s32 face, s32 frames);
s32 RiderStruggle(Player *p);
s32 GroundCellFind(Ground *ground, u16 piece, Vec3i *at);
s32 GroundFloorHeight(Ground *ground, u16 piece, Vec3i *at);
void GroundFloorKind(Ground *ground, u16 piece, Vec3i *at, u8 *kind, u8 *way);
s16 GroundCellEnds(Ground *ground, u16 piece, Vec3i *corner, Vec3i *side);
s32 GroundCellNext(Ground *ground, u16 piece);
s32 GroundKindGroup(s32 kind);
void PointTurnY(Vec3i *from, s16 angle, Vec3i *to);
s32 SquareRootLong(s64 square);
s32 LengthOfLine(s32 x, s32 y, s32 z);
s16 DirectionOfLine(s32 x, s32 z);
void ViewFadeById(u16 view, s32 dark, s32 frames);
u8 RandomNext(void);
void RiderSetPart(Player *p, s32 part);
void RiderRideOn(Player *p);
void RiderMove(Player *p);
void RiderMoveFreely(Player *p);
void BodyStraighten(Player *p);
void BodyStraightenInAir(Player *p);
s32 BoardFriction(Player *p, s32 ahead, s32 back, s32 across);
void RumbleStart(Player *p, s32 how);

/*
 * @routine 820B468C HurtRun
 * WHAT IT DOES: Runs a hurt rider.
 * HOW: Each kind of blow, and each stage after it, has its routine.
 * Entry: the rider. Exit: true when the new step is to run in this frame too.
 */
s32 HurtRun(Player *p) {
    return hurt_parts[p->rider_state_kind](p);
}

/*
 * @routine 820B46BC HurtByTrick
 * WHAT IT DOES: Makes a rider fall that has landed in the middle of a trick.
 * HOW: Puts it straight into the slide that a blow would lead to, with a cry, and ends the trick.
 * Entry: the rider. Exit: nothing.
 */
void HurtByTrick(Player *p) {
    p->rider_state = STATE_HURT;
    p->rider_state_kind = HURT_SLIDES;
    p->rider_state_step = 0;
    p->rider_state_part = 0;
    p->helper_time = 0;
    p->long_helper_time = 0;
    p->unseen_time = 0;
    p->rider_flags &= ~(IN_TRICK | IN_FLIP | IN_GRAB);
    VoiceOneOfTwo(p);
}

/*
 * @routine 820B470C HurtShoved
 * WHAT IT DOES: Shoves a rider.
 * HOW: The first frame takes the speed of the blow, with stars where it came from. Then the rider slows down fast while it turns back to the
 *   way the course goes. When the motion is over it rides on with half its speed limit.
 * Entry: the rider. Exit: 0.
 */
s32 HurtShoved(Player *p) {
    Vec3i stars;
    Race *race;
    s16 angle;
    s16 turn;

    race = SceneMemory();
    if (p->rider_state_step == 0) {
        U16(p->pose) = MOTION_OVER;
        p->hurt_flags = 0;
        p->speed_x = p->asked_push_x;
        p->speed_z = p->asked_push_z;
        p->rider_state_step++;
        angle = DirectionOfLine(-p->asked_push_x, -p->asked_push_z);
        PointTurnY(&race->data->in_front, angle, &stars);
        stars.x += p->place_x;
        stars.z += p->place_z;
        stars.y = p->place_y + 0x100000;
        SoundAt(POS(p), SOUND_BLOW);
        ShotEndPuffMake(&stars);
    }
    turn = (CourseWayAt(p) - p->turn) & TURN_MASK;
    if (turn > HALF_TURN) {
        turn -= FULL_TURN;
    }
    if (turn > 0x100) {
        turn = 0x100;
    }
    if (turn < -0x100) {
        turn = -0x100;
    }
    p->turn += turn;
    p->speed_y -= FALL;
    p->speed_x -= p->speed_x >> 4;
    p->speed_z -= p->speed_z >> 4;
    BodyStraightenInAir(p);
    RiderMove(p);
    if (RiderMoveOnce(p, ANIM_SHOVED)) {
        p->top_speed /= 2;
        RiderRideOn(p);
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B48AC HurtShovedBack
 * WHAT IT DOES: Shoves a rider the other way.
 * HOW: As HurtShoved, with its own motion.
 * Entry: the rider. Exit: 0.
 */
s32 HurtShovedBack(Player *p) {
    Vec3i stars;
    Race *race;
    s16 angle;
    s16 turn;

    race = SceneMemory();
    if (p->rider_state_step == 0) {
        U16(p->pose) = MOTION_OVER;
        p->hurt_flags = 0;
        p->speed_x = p->asked_push_x;
        p->speed_z = p->asked_push_z;
        p->rider_state_step++;
        angle = DirectionOfLine(-p->asked_push_x, -p->asked_push_z);
        PointTurnY(&race->data->in_front, angle, &stars);
        stars.x += p->place_x;
        stars.z += p->place_z;
        stars.y = p->place_y + 0x100000;
        SoundAt(POS(p), SOUND_BLOW);
        ShotEndPuffMake(&stars);
    }
    turn = (CourseWayAt(p) - p->turn) & TURN_MASK;
    if (turn > HALF_TURN) {
        turn -= FULL_TURN;
    }
    if (turn > 0x100) {
        turn = 0x100;
    }
    if (turn < -0x100) {
        turn = -0x100;
    }
    p->turn += turn;
    p->speed_y -= FALL;
    p->speed_x -= p->speed_x >> 4;
    p->speed_z -= p->speed_z >> 4;
    BodyStraightenInAir(p);
    RiderMove(p);
    if (RiderMoveOnce(p, ANIM_SHOVED_BACK)) {
        p->top_speed /= 2;
        RiderRideOn(p);
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B4A4C HurtThrown
 * WHAT IT DOES: Throws a rider through the air.
 * HOW: It keeps most of its speed and falls. On the ground again after the motion it lies there.
 * Entry: the rider. Exit: 0.
 */
s32 HurtThrown(Player *p) {
    p->hurt_flags = DOWN;
    p->rider_flags |= NEAR_WALLS;
    p->speed_y -= FALL;
    p->speed_x -= p->speed_x >> 6;
    p->speed_z -= p->speed_z >> 6;
    BodyStraighten(p);
    RiderMove(p);
    if (RiderMoveOnce(p, ANIM_THROWN) && !(p->rider_flags & AIRBORNE)) {
        RiderSetPart(p, HURT_LYING);
    }
    p->rider_flags |= WAS_AIRBORNE;
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B4B08 HurtLie
 * WHAT IT DOES: Lets a thrown rider lie.
 * HOW: It hits the ground with a sound and a splash, once more each time it has left it, and is braked hard. After its frames, and slow
 *   enough, it gets up.
 * Entry: the rider. Exit: 0.
 */
s32 HurtLie(Player *p) {
    if (p->rider_state_step == 0) {
        p->state_wait = 20;
        p->rider_state_step++;
    }
    p->hurt_flags = DOWN;
    p->rider_flags |= NEAR_WALLS | ON_SLOPE;
    p->speed_y -= FALL;
    if (p->rider_flags & AIRBORNE) {
        U16(p->pose) = MOTION_OVER;
        p->state_wait = 10;
        p->rider_state_part = 0;
        p->speed_x -= p->speed_x >> 5;
        p->speed_z -= p->speed_z >> 5;
    } else {
        if (p->rider_state_part == 0) {
            p->rider_state_part++;
            RumbleStart(p, 0);
            SoundAt(POS(p), SOUND_FALL);
            RiderRingMakeGround(p, p->ground_tint & 0xF);
        }
        BoardFriction(p, 0x8000, 0x8000, 0x8000);
    }
    BodyStraighten(p);
    RiderMove(p);
    if (RiderMoveOnce(p, ANIM_LIES) && !(p->rider_flags & AIRBORNE)) {
        if (p->state_wait == 0) {
            if (SquareRootLong((s64)p->speed_x * p->speed_x + (s64)p->speed_z * p->speed_z) < 0x20000) {
                p->hurt_flags = 0;
                RiderSetPart(p, HURT_GETS_UP);
            }
        } else {
            p->state_wait--;
        }
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B4CB8 HurtGetUp
 * WHAT IT DOES: Lets a rider get up.
 * HOW: On the spot, turning back to the way the course goes. For fifteen frames it still lies as the ground does. After the motion it rides on.
 * Entry: the rider. Exit: 0.
 */
s32 HurtGetUp(Player *p) {
    s16 turn;

    if (p->rider_state_step == 0) {
        p->hurt_flags = 0;
        p->state_wait = 15;
        p->rider_state_step++;
        if (p->speed_y > 0) {
            p->speed_y = 0;
        }
    }
    if (p->state_wait != 0) {
        p->state_wait--;
        p->rider_flags |= ON_SLOPE;
    }
    turn = (CourseWayAt(p) - p->turn) & TURN_MASK;
    if (turn > HALF_TURN) {
        turn -= FULL_TURN;
    }
    if (turn > 0x100) {
        turn = 0x100;
    }
    if (turn < -0x100) {
        turn = -0x100;
    }
    p->turn += turn;
    p->speed_x = 0;
    p->speed_z = 0;
    p->speed_y -= FALL;
    BodyStraighten(p);
    RiderMove(p);
    if (RiderMoveOnce(p, ANIM_GETS_UP)) {
        RiderRideOn(p);
    }
    return 0;
}

/*
 * @routine 820B4DB8 HurtSlide
 * WHAT IT DOES: Slides a fallen rider down the course.
 * HOW: With little friction and the face the way it slides, and never quite to a stop. A moved stick or a pressed button shortens the thirty
 *   frames. Then it is thrown once more before it lies.
 * Entry: the rider. Exit: 0.
 */
s32 HurtSlide(Player *p) {
    if (p->rider_state_step == 0) {
        p->state_wait = 30;
        p->rider_state_step++;
    }
    p->hurt_flags = DOWN | SLIDES;
    p->rider_flags |= NEAR_WALLS | ON_SLOPE;
    p->speed_y -= FALL;
    if (p->rider_flags & AIRBORNE) {
        p->speed_x -= p->speed_x >> 5;
        p->speed_z -= p->speed_z >> 5;
    } else {
        BoardFriction(p, 0x100, 0x100, 0x100);
        RiderPuffMakeGround(p, p->ground_tint & 0xF);
    }
    if (LengthOfLine(p->speed_x, p->speed_y, p->speed_z) < 0x10000) {
        if (p->rider_flags & BACKWARDS) {
            PointTurnY(&slide_least, p->turn + HALF_TURN, SPEED(p));
        } else {
            PointTurnY(&slide_least, p->turn, SPEED(p));
        }
    }
    p->turn = DirectionOfLine(-p->speed_x, -p->speed_z);
    if (p->rider_flags & BACKWARDS) {
        p->turn += HALF_TURN;
    }
    BodyStraighten(p);
    RiderMove(p);
    RiderMoveRepeat(p, ANIM_SLIDES);
    if (p->state_wait == 0) {
        RiderSetPart(p, HURT_THROWN);
    } else {
        p->state_wait -= RiderStruggle(p);
        if (p->state_wait < 0) {
            p->state_wait = 0;
        }
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B4F5C HurtLoseBalance
 * WHAT IT DOES: Lets a rider that has lost its balance slide until it falls.
 * HOW: After ten frames on the ground it slides as a fallen one; on one kind of ground it never falls. The count is meant to start at 0 in the
 *   first frame, but the test is the wrong way round: what is left of the count from before is used, and the start is put off for good.
 * Entry: the rider. Exit: 0.
 */
s32 HurtLoseBalance(Player *p) {
    if (p->rider_state_step != 0) {
        p->state_wait = 0;
        p->rider_state_step++;
    }
    p->hurt_flags = DOWN | SLIDES | NO_BALANCE;
    p->rider_flags |= NEAR_WALLS | ON_SLOPE;
    if (p->speed_y > 0) {
        p->speed_y = 0;
    }
    p->speed_y -= FALL;
    if (p->rider_flags & AIRBORNE) {
        p->speed_x -= p->speed_x >> 5;
        p->speed_z -= p->speed_z >> 5;
    } else {
        BoardFriction(p, 0x100, 0x100, 0x100);
        RiderPuffMakeGround(p, p->ground_tint & 0xF);
    }
    p->turn = DirectionOfLine(-p->speed_x, -p->speed_z);
    if (p->rider_flags & BACKWARDS) {
        p->turn += HALF_TURN;
    }
    BodyStraighten(p);
    RiderMove(p);
    RiderMoveRepeat(p, ANIM_SLIDES);
    if (p->ground_kind != GROUND_NO_FALL) {
        if (!(p->rider_flags & AIRBORNE)) {
            p->state_wait++;
            if (p->state_wait > 10) {
                RiderSetPart(p, HURT_SLIDES);
            }
        }
    } else {
        p->state_wait = 0;
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B50C0 HurtThrownFar
 * WHAT IT DOES: Throws a rider far.
 * HOW: The blow gives the direction as well as the speed. Stars and a sound in the first frame, then as HurtThrown, but it lies longer after it.
 * Entry: the rider. Exit: 0.
 */
s32 HurtThrownFar(Player *p) {
    Vec3i stars;
    Race *race;

    race = SceneMemory();
    if (p->rider_state_step == 0) {
        p->rider_state_step++;
        p->turn = p->asked_way;
        PointTurnY(BLOW(p), p->turn, SPEED(p));
        if (p->rider_flags & BACKWARDS) {
            p->turn += HALF_TURN;
        }
        PointTurnY(&race->data->in_front, p->turn, &stars);
        stars.x += p->place_x;
        stars.z += p->place_z;
        stars.y = p->place_y + 0x140000;
        SoundAt(POS(p), SOUND_BLOW);
        ShotEndPuffMake(&stars);
    }
    p->hurt_flags = DOWN;
    p->rider_flags |= NEAR_WALLS;
    p->speed_y -= FALL;
    p->speed_x -= p->speed_x >> 6;
    p->speed_z -= p->speed_z >> 6;
    BodyStraighten(p);
    RiderMove(p);
    if (RiderMoveOnce(p, ANIM_THROWN_FAR) && !(p->rider_flags & AIRBORNE)) {
        RiderSetPart(p, HURT_LYING_LONG);
    }
    p->rider_flags |= WAS_AIRBORNE;
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B5234 HurtLieLong
 * WHAT IT DOES: Lets a rider lie that was thrown far.
 * HOW: As HurtLie, but it gets up when its frames are over, however fast it still is.
 * Entry: the rider. Exit: 0.
 */
s32 HurtLieLong(Player *p) {
    if (p->rider_state_step == 0) {
        p->speed_y = 0;
        p->state_wait = 20;
        p->rider_state_step++;
    }
    p->hurt_flags = DOWN;
    p->rider_flags |= NEAR_WALLS | ON_SLOPE;
    p->speed_y -= FALL;
    if (p->rider_flags & AIRBORNE) {
        U16(p->pose) = MOTION_OVER;
        p->state_wait = 10;
        p->rider_state_part = 0;
        p->speed_x -= p->speed_x >> 5;
        p->speed_z -= p->speed_z >> 5;
    } else {
        if (p->rider_state_part == 0) {
            p->rider_state_part++;
            RumbleStart(p, 0);
            SoundAt(POS(p), SOUND_FALL);
            RiderRingMakeGround(p, p->ground_tint & 0xF);
        }
        BoardFriction(p, 0x8000, 0x8000, 0x8000);
    }
    BodyStraighten(p);
    RiderMove(p);
    if (RiderMoveOnce(p, ANIM_LIES_LONG) && !(p->rider_flags & AIRBORNE)) {
        if (p->state_wait == 0) {
            p->hurt_flags = 0;
            RiderSetPart(p, HURT_GETS_UP_LATE);
        } else {
            p->state_wait--;
        }
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B5394 HurtOffCourse
 * WHAT IT DOES: Stops a rider that has left the course.
 * HOW: Half its speed goes in each frame, and the friction is high. After the motion it lies.
 * Entry: the rider. Exit: 0.
 */
s32 HurtOffCourse(Player *p) {
    if (p->rider_state_step == 0) {
        p->rider_state_step++;
        SoundAt(POS(p), SOUND_BLOW);
    }
    p->hurt_flags = OFF_COURSE;
    p->rider_flags |= NEAR_WALLS;
    if (p->speed_y > 0) {
        p->speed_y = 0;
    }
    p->speed_x /= 2;
    p->speed_z /= 2;
    p->speed_y -= FALL;
    BoardFriction(p, 0x8000, 0x8000, 0x8000);
    BodyStraighten(p);
    RiderMove(p);
    if (RiderMoveOnce(p, ANIM_THROWN_FAR)) {
        RiderSetPart(p, HURT_OFF_COURSE_LIES);
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B5478 HurtOffCourseLie
 * WHAT IT DOES: Lets a rider lie that has left the course.
 * HOW: Its frames begin when the motion is over; then it is put back.
 * Entry: the rider. Exit: 0.
 */
s32 HurtOffCourseLie(Player *p) {
    if (p->rider_state_step == 0) {
        p->speed_y = 0;
        p->state_wait = 20;
        p->rider_state_step++;
        if (!(p->rider_flags & AIRBORNE)) {
            SoundAt(POS(p), SOUND_FALL);
            RiderRingMakeGround(p, p->ground_tint & 0xF);
        }
    }
    p->hurt_flags = OFF_COURSE;
    p->rider_flags |= NEAR_WALLS | ON_SLOPE;
    if (p->speed_y > 0) {
        p->speed_y = 0;
    }
    p->speed_x /= 2;
    p->speed_y -= FALL;
    p->speed_z /= 2;
    BoardFriction(p, 0x8000, 0x8000, 0x8000);
    BodyStraighten(p);
    RiderMove(p);
    if (RiderMoveOnce(p, ANIM_LIES_LONG) && !(p->rider_flags & AIRBORNE)) {
        if (p->state_wait == 0) {
            RiderSetPart(p, HURT_PUT_BACK);
        } else {
            p->state_wait--;
        }
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B55B4 HurtPutBack
 * WHAT IT DOES: Puts a rider back on the course.
 * HOW: First it calls for help. Its picture then goes dark for sixteen frames and comes back when the rider hangs above the middle of the
 *   piece of the course it was beside. Pieces where nobody may be put are passed over, one after the other.
 * Entry: the rider. Exit: 0.
 */
s32 HurtPutBack(Player *p) {
    Vec3i corner;
    Vec3i side;
    Vec3i off;
    Vec3i turned;
    u8 kind;
    u8 way;
    Race *race;
    s16 angle;

    p->hurt_flags = OFF_COURSE;
    p->rider_flags |= NEAR_WALLS | ON_SLOPE;
    p->speed_x = 0;
    p->speed_z = 0;
    p->speed_y -= FALL;
    BodyStraighten(p);
    RiderMove(p);
    if (p->rider_state_step == 0) {
        if (RiderMoveOnce(p, ANIM_CALLS)) {
            p->state_wait = 32;
            p->rider_state_step++;
            OverheadSignMake(p);
        }
    } else {
        RiderMoveRepeat(p, ANIM_WAITS);
        p->state_wait--;
        if (p->state_wait == 16) {
            ViewFadeById(p->rider_number, 0xFF, 16);
        }
        if (p->state_wait == 0) {
            race = SceneMemory();
            angle = GroundCellEnds(&race->ground, p->ground_cell, &corner, &side);
            off.x = p->place_x - corner.x;
            off.y = p->place_y - corner.y;
            off.z = p->place_z - corner.z;
            PointTurnY(&off, -angle, &turned);
            turned.x = 0;
            PointTurnY(&turned, angle, &off);
            p->place_x = off.x + corner.x;
            p->place_z = off.z + corner.z;
            p->ground_cell = GroundCellFind(&race->ground, p->ground_cell, POS(p));
            GroundFloorKind(&race->ground, p->ground_cell, POS(p), &kind, &way);
            while (GroundKindGroup(kind) != 0) {
                p->ground_cell = GroundCellNext(&race->ground, p->ground_cell);
                angle = GroundCellEnds(&race->ground, p->ground_cell, &corner, &side);
                PointTurnY(&put_back_place, angle, &off);
                p->place_x = corner.x + off.x;
                p->place_z = corner.z + off.z;
                GroundFloorKind(&race->ground, p->ground_cell, POS(p), &kind, &way);
            }
            p->hurt_flags = OFF_COURSE;
            p->rider_flags &= ~BACKWARDS;
            p->place_y = GroundFloorHeight(&race->ground, p->ground_cell, POS(p)) + 0x600000;
            *LAST_POS(p) = *POS(p);
            p->turn = angle + HALF_TURN;
            p->camera_reset = 1;
            p->pitch_angle = 0;
            p->board_tilt = 0;
            p->roll = 0;
            p->state_wait = 30;
            ViewFadeById(p->rider_number, 0, 16);
            RiderSetPart(p, HURT_SET_DOWN);
        }
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B58B8 HurtSetDown
 * WHAT IT DOES: Sets a rider down that is put back on the course.
 * HOW: It sinks evenly for its frames, then rides on.
 * Entry: the rider. Exit: 1 when it rides on, else 0.
 */
s32 HurtSetDown(Player *p) {
    s32 again;

    p->state_wait--;
    if (p->state_wait != 0) {
        p->hurt_flags = OFF_COURSE;
        p->place_y -= 0x10000;
        BodyStraighten(p);
        RiderMoveRepeat(p, ANIM_RIDE);
        RiderFaceSet(p, FACE_HURT, 0);
        again = 0;
    } else {
        p->hurt_flags = 0;
        RiderRideOn(p);
        again = 1;
    }
    return again;
}

/*
 * @routine 820B5938 HurtGetUpLate
 * WHAT IT DOES: Lets a rider get up that was thrown far.
 * HOW: As HurtGetUp, with its own motion, which starts without a passage.
 * Entry: the rider. Exit: 0.
 */
s32 HurtGetUpLate(Player *p) {
    s16 turn;

    if (p->rider_state_step == 0) {
        p->hurt_flags = 0;
        p->state_wait = 15;
        p->rider_state_step++;
        if (p->speed_y > 0) {
            p->speed_y = 0;
        }
        U16(p->pose) = MOTION_OVER;
    }
    if (p->state_wait != 0) {
        p->state_wait--;
        p->rider_flags |= ON_SLOPE;
    }
    turn = (CourseWayAt(p) - p->turn) & TURN_MASK;
    if (turn > HALF_TURN) {
        turn -= FULL_TURN;
    }
    if (turn > 0x100) {
        turn = 0x100;
    }
    if (turn < -0x100) {
        turn = -0x100;
    }
    p->turn += turn;
    p->speed_x = 0;
    p->speed_z = 0;
    p->speed_y -= FALL;
    BodyStraighten(p);
    RiderMove(p);
    if (RiderMoveOnce(p, ANIM_GETS_UP_LATE)) {
        RiderRideOn(p);
    }
    return 0;
}

/*
 * @routine 820B5A40 HurtParachute
 * WHAT IT DOES: Lets a rider float down on a parachute.
 * HOW: Up at first, and the parachute opens at the top. From there it sinks slowly, a little faster when its player moves the stick or presses
 *   something, and turns round and round. On the ground, after five frames, it gets up.
 * Entry: the rider. Exit: 0.
 */
s32 HurtParachute(Player *p) {
    if (p->rider_state_step == 0) {
        p->rider_state_step++;
        p->speed_y = 0xA0000;
        p->hurt_flags = ON_PARACHUTE;
        p->state_wait = 5;
        U16(p->pose) = MOTION_OVER;
        p->rider_flags |= NEAR_WALLS;
    }
    if (p->speed_y > 0) {
        p->speed_y -= 0x8000;
    } else {
        if (p->rider_state_step == 1 && LyingModelMake(p)) {
            p->rider_state_step++;
        }
        p->speed_y -= 0x800;
        if (RiderStruggle(p) != 1) {
            p->speed_y += 0x100;
        }
    }
    p->speed_x -= p->speed_x >> 6;
    p->speed_z -= p->speed_z >> 6;
    BodyStraightenInAir(p);
    p->turn += 0x40;
    RiderMoveFreely(p);
    RiderMoveOnce(p, ANIM_THROWN);
    if (p->state_wait == 0 || --p->state_wait == 0) {
        if (!(p->rider_flags & AIRBORNE)) {
            RiderSetPart(p, HURT_GETS_UP);
        }
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B5B90 HurtHeld
 * WHAT IT DOES: Holds a rider fast on the spot.
 * HOW: Something is put round it. It drops out after thirty frames, sooner when its player moves the stick or presses something, and at once
 *   when what holds it has gone.
 * Entry: the rider. Exit: 0.
 */
s32 HurtHeld(Player *p) {
    if (p->rider_state_step == 0) {
        p->rider_state_step++;
        if (p->speed_y > 0) {
            p->speed_y = 0;
        }
        p->hurt_flags = HELD;
        p->state_wait = 30;
        U16(p->pose) = MOTION_OVER;
        p->rider_flags |= NEAR_WALLS;
        p->shell_touched &= ~SET_FREE;
        RiderMoveOnce(p, ANIM_THROWN_FAR);
    }
    if (p->rider_state_step == 1) {
        EnclosingModelMake(p);
        p->rider_state_step++;
    }
    p->speed_x = 0;
    p->speed_z = 0;
    p->speed_y -= FALL;
    BodyStraighten(p);
    RiderMoveFreely(p);
    if (p->shell_touched & SET_FREE) {
        p->state_wait = 0;
    }
    if (p->state_wait == 0) {
        RumbleStart(p, 4);
        RiderSetPart(p, HURT_DROPS);
    } else {
        p->state_wait -= RiderStruggle(p);
        if (p->state_wait < 0) {
            p->state_wait = 0;
        }
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B5CB8 HurtDrop
 * WHAT IT DOES: Drops a rider that was held or carried up.
 * HOW: As HurtThrownFar after its first frame, but the ground has no say in the speed.
 * Entry: the rider. Exit: 0.
 */
s32 HurtDrop(Player *p) {
    p->hurt_flags = DOWN;
    p->rider_flags |= NEAR_WALLS;
    p->speed_y -= FALL;
    p->speed_x -= p->speed_x >> 6;
    p->speed_z -= p->speed_z >> 6;
    BodyStraighten(p);
    RiderMoveFreely(p);
    if (RiderMoveOnce(p, ANIM_THROWN_FAR) && !(p->rider_flags & AIRBORNE)) {
        RiderSetPart(p, HURT_LYING_LONG);
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B5D68 HurtWrapped
 * WHAT IT DOES: Lets a rider go on with something wrapped round it.
 * HOW: It slides down the course as usual but cannot steer. It is free after 120 frames, sooner when its player moves the stick or presses something.
 * Entry: the rider. Exit: 0.
 */
s32 HurtWrapped(Player *p) {
    if (p->rider_state_step == 0) {
        p->state_wait = 120;
        p->rider_state_step++;
    }
    if (p->rider_state_step == 1 && HeldModelMake(p)) {
        p->rider_state_step++;
    }
    p->hurt_flags = WRAPPED;
    p->speed_y -= p->gravity;
    BodyStraighten(p);
    if (p->rider_flags & AIRBORNE) {
        p->speed_x -= p->speed_x >> 7;
        p->speed_z -= p->speed_z >> 7;
    } else {
        BoardFriction(p, 0x200, 0x200, p->friction_across);
    }
    RiderMove(p);
    RiderMoveOnce(p, ANIM_RIDE);
    if (p->state_wait == 0) {
        p->hurt_flags = 0;
        RumbleStart(p, 4);
        RiderRideOn(p);
    } else {
        p->state_wait -= RiderStruggle(p);
        if (p->state_wait < 0) {
            p->state_wait = 0;
        }
    }
    return 0;
}

/*
 * @routine 820B5E90 HurtSlideOn
 * WHAT IT DOES: Slides a rider down the course that something has made fall.
 * HOW: As HurtSlide, without the snow it throws up, and it may come to a stop.
 * Entry: the rider. Exit: 0.
 */
s32 HurtSlideOn(Player *p) {
    if (p->rider_state_step == 0) {
        p->state_wait = 30;
        p->rider_state_step++;
    }
    p->hurt_flags = PUSHED | SLIDES;
    p->rider_flags |= NEAR_WALLS | ON_SLOPE;
    p->speed_y -= FALL;
    if (p->rider_flags & AIRBORNE) {
        p->speed_x -= p->speed_x >> 5;
        p->speed_z -= p->speed_z >> 5;
    } else {
        BoardFriction(p, 0x100, 0x100, 0x100);
    }
    p->turn = DirectionOfLine(-p->speed_x, -p->speed_z);
    if (p->rider_flags & BACKWARDS) {
        p->turn += HALF_TURN;
    }
    BodyStraighten(p);
    RiderMove(p);
    RiderMoveRepeat(p, ANIM_SLIDES);
    if (p->state_wait == 0) {
        RiderSetPart(p, HURT_THROWN);
    } else {
        p->state_wait -= RiderStruggle(p);
        if (p->state_wait < 0) {
            p->state_wait = 0;
        }
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B5FC4 HurtBlownAway
 * WHAT IT DOES: Blows a rider away.
 * HOW: The speed is the blow's, but no more than a limit, and high up. Bits of something fly off in about every second frame. On the ground
 *   after the motion it slides on.
 * Entry: the rider. Exit: 0.
 */
s32 HurtBlownAway(Player *p) {
    s32 speed;

    if (p->rider_state_step == 0) {
        p->rider_state_step++;
        p->speed_x = p->asked_push_x;
        p->speed_z = p->asked_push_z;
        speed = SquareRootLong((s64)p->speed_x * p->speed_x + (s64)p->speed_z * p->speed_z);
        if (speed > 0x60000) {
            p->speed_x = (s64)p->speed_x * 0x60000 / speed;
            p->speed_z = (s64)p->speed_z * 0x60000 / speed;
        }
        p->speed_y = 0x90000;
        U16(p->pose) = MOTION_OVER;
    }
    p->hurt_flags = BLOWN;
    p->rider_flags |= NEAR_WALLS;
    p->speed_y -= 0x9000;
    p->speed_x -= p->speed_x >> 6;
    p->speed_z -= p->speed_z >> 6;
    BodyStraighten(p);
    RiderMoveFreely(p);
    if (RiderMoveOnce(p, ANIM_THROWN) && !(p->rider_flags & AIRBORNE)) {
        RiderSetPart(p, HURT_BLOWN_SLIDES);
    }
    if (RandomNext() & 1) {
        RiderPuffMakeStar(p);
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B6194 HurtBlownSlide
 * WHAT IT DOES: Slides a rider down the course that was blown away.
 * HOW: As HurtSlideOn, and the bits still fly.
 * Entry: the rider. Exit: 0.
 */
s32 HurtBlownSlide(Player *p) {
    if (p->rider_state_step == 0) {
        p->state_wait = 30;
        p->rider_state_step++;
    }
    p->hurt_flags = BLOWN | SLIDES;
    p->rider_flags |= NEAR_WALLS | ON_SLOPE;
    p->speed_y -= FALL;
    if (p->rider_flags & AIRBORNE) {
        p->speed_x -= p->speed_x >> 5;
        p->speed_z -= p->speed_z >> 5;
    } else {
        BoardFriction(p, 0x100, 0x100, 0x100);
    }
    p->turn = DirectionOfLine(-p->speed_x, -p->speed_z);
    if (p->rider_flags & BACKWARDS) {
        p->turn += HALF_TURN;
    }
    BodyStraighten(p);
    RiderMove(p);
    RiderMoveRepeat(p, ANIM_SLIDES);
    if (p->state_wait == 0) {
        RiderSetPart(p, HURT_THROWN);
    } else {
        p->state_wait -= RiderStruggle(p);
        if (p->state_wait < 0) {
            p->state_wait = 0;
        }
    }
    if (RandomNext() & 1) {
        RiderPuffMakeStar(p);
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B62E4 HurtCarriedUp
 * WHAT IT DOES: Carries a rider up into the air.
 * HOW: Something takes hold of it, and it rises faster and faster, turning. Fast enough, it is let go and drops, and loses one of its two
 *   items: either one when it has both.
 * Entry: the rider. Exit: 0.
 */
s32 HurtCarriedUp(Player *p) {
    if (p->rider_state_step == 0) {
        p->rider_state_step++;
        p->state_wait = 0x8000;
        U16(p->pose) = MOTION_OVER;
        RiderMoveOnce(p, ANIM_THROWN_FAR);
    }
    if (p->rider_state_step == 1 && WhirlingModelMake(p)) {
        p->rider_state_step++;
    }
    p->hurt_flags = CARRIED;
    p->rider_flags |= NEAR_WALLS;
    p->speed_x = 0;
    p->speed_y = p->state_wait;
    p->speed_z = 0;
    p->state_wait += 0x8000;
    BodyStraightenInAir(p);
    p->turn += 0x200;
    RiderMoveFreely(p);
    if (p->state_wait >= 0x80000) {
        if (p->item != 0 && p->weapon != 0) {
            if (RandomNext() & 1) {
                if (DroppedItemMake(POS(p), p->ground_cell, SPEED(p), 0, p->weapon)) {
                    p->weapon = 0;
                    p->weapon_shots = 0;
                }
            } else {
                if (DroppedItemMake(POS(p), p->ground_cell, SPEED(p), 1, p->item)) {
                    p->item = 0;
                }
            }
        } else if (p->weapon != 0) {
            if (DroppedItemMake(POS(p), p->ground_cell, SPEED(p), 0, p->weapon)) {
                p->weapon = 0;
                p->weapon_shots = 0;
            }
        } else if (p->item != 0) {
            if (DroppedItemMake(POS(p), p->ground_cell, SPEED(p), 1, p->item)) {
                p->item = 0;
            }
        }
        RiderSetPart(p, HURT_DROPS);
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}

/*
 * @routine 820B6488 HurtFlattened
 * WHAT IT DOES: Flattens a rider.
 * HOW: A row of sizes, each with its frames, says how flat it is; a time of -1 ends it, and the rider gets up. Moving the stick or pressing
 *   something shortens each.
 * Entry: the rider. Exit: 0.
 */
s32 HurtFlattened(Player *p) {
    if (p->rider_state_step == 0) {
        p->rider_state_step++;
        p->state_wait = 0;
        p->speed_y = 0;
        U16(p->pose) = MOTION_OVER;
        RiderMoveOnce(p, ANIM_GETS_UP);
        SoundAt(POS(p), SOUND_FLATTENED);
        if (!(p->rider_flags & AIRBORNE)) {
            RiderRingMakeGround(p, p->ground_tint & 0xF);
        }
    }
    if (p->state_wait == 0) {
        p->state_wait = flat_sizes[p->rider_state_part].time;
        p->squash_height = flat_sizes[p->rider_state_part].size;
        p->rider_state_part++;
    } else {
        p->state_wait -= RiderStruggle(p);
        if (p->state_wait < 0) {
            p->state_wait = 0;
        }
    }
    p->hurt_flags = FLATTENED;
    p->rider_flags |= ON_SLOPE;
    p->speed_x = 0;
    p->speed_z = 0;
    p->speed_y -= FALL;
    BodyStraighten(p);
    RiderMoveFreely(p);
    if (p->state_wait == -1) {
        p->hurt_flags = 0;
        RiderSetPart(p, HURT_GETS_UP);
    }
    RiderFaceSet(p, FACE_HURT, 0);
    return 0;
}
