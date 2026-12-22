/* One frame of every rider of the race: the order they take their turns in,
 * their input and top speed, the blows they have taken, and how they start. */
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
    /* 0x2C */ s32 targets;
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

enum { RIDERS_MAX = 4, PART_COUNT = 17, HIDDEN_PART = 16 };
enum { LIFT_READY = 2 };
enum { KIND_NORMAL = 0, KIND_BOSS_7 = 1, KIND_BOSS_3 = 2, KIND_BOSS_11 = 3 };       /* boss */
enum { INPUT_PLAYER = 0, INPUT_REPLAY = 1, INPUT_RECORD = 2 };                      /* input_kind */
enum { STATE_START = 0, STATE_RIDE = 1, STATE_HURT = 2, STATE_LIFT = 3 };           /* rider_state */
enum { GROUND_GAINS_COINS = 0xE, GROUND_LOSES_COINS = 0xD, GROUND_HURTS = 0xF };    /* board */

/* hit_kind: what has hit a rider; what the rider does then is the part of STATE_HURT */
enum {
    BLOW_SHOVED = 1, BLOW_SHOVED_BACK = 2, BLOW_THROWN = 3, BLOW_THROWN_FAR = 4, BLOW_KNOCKED_OVER = 49, BLOW_FALL = 50,
    BLOW_SLIDE = 51, BLOW_PARACHUTE = 52, BLOW_HELD = 53, BLOW_CARRIED_UP = 54, BLOW_WRAPPED = 60, BLOW_BLOWN_AWAY = 61,
    BLOW_FLATTENED = 62, BLOW_LOST_BALANCE = 80, BLOW_OFF_COURSE = 100
};

/* a direction to the stick and the buttons, as a demo keeps them */
typedef struct Input {
    s8 stick_x, stick_y;
    s16 buttons;
} Input;

/* where a course's goal or lift is */
typedef struct Place {
    s32 x, z;
    u16 heading;
} Place;

/* what a computer rider is made slower by, for each skill */
typedef struct Skill {
    u8 slower;
    u8 pad01[0x43];
} Skill; /* 0x44 */

/* one part of a rider's model */
typedef struct Part {
    /* 0x00 */ Xform turn;
    /* 0x20 */ void *model;
    /* 0x24 */ s32 vertices;
    /* 0x28 */ s32 textures;
    /* 0x2C */ s32 more_pictures;
    /* 0x30 */ s32 pad30[3];
} Part; /* 0x3C */

typedef struct Motion { s32 words[0x12]; } Motion; /* 0x48 */

/* the records in a Player that its own record leaves out */
typedef struct Body {
    /* 0x000 */ u8 pad000[0x38];
    /* 0x038 */ Part parts[PART_COUNT];
    /* 0x434 */ u8 pad434[0x54];
    /* 0x488 */ Motion motions[17];
    /* 0x950 */ u8 pad950[0x20];
    /* 0x970 */ Xform heading;
    /* 0x990 */ Xform tilt;
    /* 0x9B0 */ Xform pitch;
    /* 0x9D0 */ Xform flip;
    /* 0x9F0 */ Xform whole;
    /* 0xA10 */ u8 padA10[0xC4];
    /* 0xAD4 */ Vec3i middle;      /* of the body, from the place it stands at */
    /* 0xAE0 */ s32 size;
    /* 0xAE4 */ u8 padAE4[0x6C];
    /* 0xB50 */ s32 target;        /* what shots and others look for: here starts its record */
    /* 0xB54 */ Vec3i *target_at;
    /* 0xB58 */ Vec3i target_middle;
    /* 0xB64 */ s32 target_size;
} Body;

#define BODY(p) ((Body *)(p))
#define POS(p) ((Vec3i *)&(p)->place_x)
#define LAST_POS(p) ((Vec3i *)&(p)->last_place_x)
#define REPLAY(p) ((Input *)(p)->replay_input)

extern u8 empty_model[];            /* a model with nothing in it */
extern Xform identity_matrix;           /* no turn, no way */
extern u16 frame_counter;             /* counts frames */
extern s8 pads_stick_y[];            /* each controller's stick, up */
extern s8 pads_stick_x[];            /* and across */
extern s32 pads_held[];           /* and buttons */
extern s32 (*rider_states[])(Player *);
extern Vec3i rider_middle;
extern s32 place_speed_gains[];           /* what the place in the race adds to the top speed */
extern s16 replay_lengths[];           /* how many frames a demo's input lasts */
extern s32 start_places_x[];           /* where riders start, across the course */
extern Skill use_odds[];

void ChaseCameraMake(s32 number);
void OverheadMarkMake(Player *p);
void ShotEndPuffMake(Vec3i *at);
Place *CourseFactsFind(s32 course);
void SoundAt(Vec3i *at, s32 sound);
void RiderSetStats(Player *p);
void PurseAddCoins(Player *p, s32 coins);
void VoiceOneOfTwo(Player *p);
void VoiceTenth(Player *p);
void VoiceEleventh(Player *p);
void VoiceTwelfth(Player *p);
s32 GroundFindCell(Player *p, Ground *ground, u16 piece, Vec3i *at);
void TouchAddTarget(s32 *target);
s32 GroundHeightGet(Ground *ground, u16 piece, Vec3i *at, s32 height);
void RiderFaceSet(Player *p, s32 face, s32 frames);
s32 RiderListsFind(s16 character, s16 board);
void BoneMotionStart(s32 motions, s16 motion, s16 bone, Motion *to);
s32 MotionBoneCount(s32 motions, s16 motion);
s16 GroundCellNumber(Ground *ground, u16 piece);
s16 GroundCellEnds(Ground *ground, u16 piece, Vec3i *corner, Vec3i *side);
void TurnY(Xform *turn, u16 angle);
void TurnZ(Xform *turn, u16 angle);
void TurnXY(Xform *turn, u16 x, u16 z);
void XformJoin(Xform *first, Xform *then, Xform *both);
void PointThroughXform(Vec3i *from, Xform *by, Vec3i *to);
void PointTurnY(Vec3i *from, s16 angle, Vec3i *to);
s32 LengthFlat(s32 x, s32 z);
s16 DirectionOfLine(s32 x, s32 z);
void RiderRun(Player *p);
void RumbleStart(Player *p, s32 how);
void CourseBossRun(Player *p);
void TwoFormBossRun(Player *p);
void TurretBossRun(Player *p);

/*
 * @routine 820B0334 RidersRun
 * WHAT IT DOES: Runs all riders of the race for a frame.
 * HOW: Not while the race is paused. The rider nearest to the end of the lap goes first; only those on the last piece of the
 *   course are measured, the others count as far off. Each goes to the routine of its kind, a boss to the one its course brings.
 * Entry: nothing. Exit: nothing.
 */
void RidersRun(void) {
    s32 distance[RIDERS_MAX];
    u8 turns[RIDERS_MAX];
    Race *race;
    Place *end;
    s32 i;
    s32 j;
    s32 far;
    u8 who;

    race = SceneMemory();
    if (race->lift == LIFT_READY) {
        race->lift = 0;
    }
    if (race->paused != 0) {
        return;
    }
    race->targets = 0;
    end = CourseFactsFind(race->course);
    for (i = 0; i < race->rider_count; i++) {
        distance[i] = 0x7FFFFFFF;
        if (GroundCellNumber(&race->ground, race->players[i].ground_cell) == 0) {
            distance[i] = LengthFlat(race->players[i].place_x - end->x, race->players[i].place_z - end->z);
        }
    }
    for (i = 0; i < race->rider_count; i++) {
        turns[i] = i;
    }
    for (i = 0; i < race->rider_count - 1; i++) {
        for (j = i; j < race->rider_count; j++) {
            if (distance[i] > distance[j]) {
                far = distance[i];
                distance[i] = distance[j];
                distance[j] = far;
                who = turns[i];
                turns[i] = turns[j];
                turns[j] = who;
            }
        }
    }
    for (j = 0; j < race->rider_count; j++) {
        i = turns[j];
        switch (race->players[i].boss) {
        case KIND_NORMAL:
            RiderRun(&race->players[i]);
            break;
        case KIND_BOSS_7:
            CourseBossRun(&race->players[i]);
            break;
        case KIND_BOSS_3:
            TurretBossRun(&race->players[i]);
            break;
        case KIND_BOSS_11:
            TwoFormBossRun(&race->players[i]);
            break;
        }
    }
}

/*
 * @routine 820B05B8 RiderRun
 * WHAT IT DOES: Runs one rider for a frame.
 * HOW: Takes the speed from the place it had a frame ago. Reads the controller, or a demo's input, or writes one. Works out the top
 *   speed: the rider's own, less for a weak computer rider, more behind the first or far behind the one ahead, half when so marked, more on
 *   a boost, a quarter less for each hit it still feels; the speed limit follows it slowly. A blow puts it into the hurt state. The
 *   ground may give or take coins. Then the state's routines run until one is content, and the turns are put together for the body.
 * Entry: the rider. Exit: nothing.
 */
void RiderRun(Player *p) {
    Xform board;
    Xform whole;
    Vec3i stars;
    Race *race;
    s32 change;
    s32 way;
    s32 other_way;
    s32 i;

    race = SceneMemory();
    p->speed_x = p->place_x - p->last_place_x;
    p->speed_y = p->place_y - p->last_place_y;
    p->speed_z = p->place_z - p->last_place_z;
    *LAST_POS(p) = *POS(p);
    if (p->is_computer == 0) {
        p->stick_across_last = p->stick_across;
        p->stick_along_last = p->stick_along;
        p->buttons_last = p->buttons_held;
        switch (p->input_kind) {
        case INPUT_PLAYER:
            p->stick_across = pads_stick_x[p->rider_number] / 4;
            p->stick_along = pads_stick_y[p->rider_number] / 4;
            p->buttons_held = pads_held[p->rider_number];
            if (p->rider_flags & AT_GOAL) {
                p->buttons_held = 0;
                p->stick_across = 0;
                p->stick_along = 0;
            }
            break;
        case INPUT_REPLAY:
            if (race->waiting == 0) {
                if (p->replay_frame < replay_lengths[p->replay_number]) {
                    p->stick_across = REPLAY(p)[p->replay_frame].stick_x;
                    p->stick_along = REPLAY(p)[p->replay_frame].stick_y;
                    p->buttons_held = REPLAY(p)[p->replay_frame].buttons;
                    p->replay_frame++;
                } else {
                    p->stick_across = 0;
                    p->stick_along = 0;
                    p->buttons_held = 0;
                }
            }
            break;
        case INPUT_RECORD:
            if (race->waiting == 0) {
                if (p->replay_frame < replay_lengths[p->replay_number]) {
                    p->stick_across = REPLAY(p)[p->replay_frame].stick_x = pads_stick_x[p->rider_number] / 4;
                    p->stick_along = REPLAY(p)[p->replay_frame].stick_y = pads_stick_y[p->rider_number] / 4;
                    p->buttons_held = REPLAY(p)[p->replay_frame].buttons = pads_held[p->rider_number];
                    p->replay_frame++;
                } else {
                    p->stick_across = 0;
                    p->stick_along = 0;
                    p->buttons_held = 0;
                }
            }
            break;
        }
        p->buttons_pressed = p->buttons_held & ~p->buttons_last;
    }
    if (p->turn_round_wait != 0) {
        p->turn_round_wait--;
    }
    p->gravity = p->gravity_own;
    if (p->long_helper != 0) {
        p->gravity = 0x3000;
    }
    p->top_speed_goal = p->stat_speed;
    if (p->is_computer != 0) {
        p->top_speed_goal -= use_odds[p->use_odds_row].slower * 0x202;
    }
    change = place_speed_gains[p->rank] - p->place_gain;
    other_way = (race->last_lap - race->players[race->order[0]].lap) * 0x2000 + race->players[race->order[0]].course_left;
    way = (race->last_lap - p->lap) * 0x2000 + p->course_left;
    if (way - other_way > 0x3A8) {
        change += 0x8000;
    }
    p->rider_flags &= ~FAR_BEHIND;
    if (p->rank == race->rider_count - 1 && p->rank != 0) {
        other_way = (race->last_lap - race->players[race->order[p->rank - 1]].lap) * 0x2000
            + race->players[race->order[p->rank - 1]].course_left;
        if (way - other_way > 0x750) {
            p->rider_flags |= FAR_BEHIND;
        }
    }
    if (change > 0x100) {
        change = 0x100;
    }
    if (change < -0x80) {
        change = -0x80;
    }
    p->place_gain += change;
    p->top_speed_goal += p->place_gain;
    if (p->rider_flags & HALF_SPEED) {
        p->top_speed_goal /= 2;
    }
    if (p->back_helper != 0) {
        switch (p->back_helper) {
        case 1:
        case 2:
            p->top_speed_goal += 0x20000;
            break;
        case 5:
        case 6:
        case 7:
        case 8:
            p->top_speed_goal += 0x100000;
            break;
        }
    }
    if (p->top_speed_goal > 0x180000) {
        p->top_speed_goal = 0x180000;
    }
    if (p->top_speed_goal < 0) {
        p->top_speed_goal = 0;
    }
    for (i = 0; i < p->ghost_count; i++) {
        p->top_speed_goal -= p->top_speed_goal >> 2;
    }
    change = p->top_speed_goal - p->top_speed;
    if (change > 0x1000) {
        change = 0x1000;
    }
    if (change < -0x600) {
        change = -0x600;
    }
    p->top_speed += change;
    if (p->back_helper >= 5 && p->top_speed < p->top_speed_goal) {
        p->top_speed = p->top_speed_goal;
    }
    if (p->rider_state != STATE_LIFT) {
        if (p->hit_kind != 0) {
            p->rider_state = STATE_HURT;
            p->helper_time = 0;
            p->long_helper_time = 0;
            p->unseen_time = 0;
            switch (p->hit_kind) {
            case BLOW_SHOVED:
                p->rider_state_kind = 0;
                RumbleStart(p, 1);
                VoiceOneOfTwo(p);
                break;
            case BLOW_SHOVED_BACK:
                p->rider_state_kind = 1;
                RumbleStart(p, 1);
                VoiceOneOfTwo(p);
                break;
            case BLOW_THROWN:
                p->rider_state_kind = 2;
                RumbleStart(p, 2);
                VoiceOneOfTwo(p);
                break;
            case BLOW_KNOCKED_OVER:
                PointTurnY(&race->data->in_front, DirectionOfLine(p->asked_push_x, p->asked_push_z), &stars);
                stars.x += p->place_x;
                stars.z += p->place_z;
                stars.y = p->place_y + 0x100000;
                ShotEndPuffMake(&stars);
                SoundAt(POS(p), 0xD);
                /* and on */
            case BLOW_FALL:
                p->rider_state_kind = 5;
                RumbleStart(p, 3);
                VoiceOneOfTwo(p);
                break;
            case BLOW_LOST_BALANCE:
                p->rider_state_kind = 6;
                VoiceTwelfth(p);
                break;
            case BLOW_THROWN_FAR:
                p->rider_state_kind = 7;
                RumbleStart(p, 2);
                VoiceOneOfTwo(p);
                break;
            case BLOW_OFF_COURSE:
                p->rider_state_kind = 9;
                break;
            case BLOW_PARACHUTE:
                p->rider_state_kind = 0xE;
                RumbleStart(p, 3);
                VoiceOneOfTwo(p);
                break;
            case BLOW_HELD:
                p->rider_state_kind = 0xF;
                RumbleStart(p, 3);
                VoiceOneOfTwo(p);
                break;
            case BLOW_WRAPPED:
                p->rider_state_kind = 0x11;
                RumbleStart(p, 3);
                VoiceOneOfTwo(p);
                break;
            case BLOW_SLIDE:
                p->rider_state_kind = 0x12;
                RumbleStart(p, 3);
                VoiceOneOfTwo(p);
                break;
            case BLOW_BLOWN_AWAY:
                p->rider_state_kind = 0x13;
                RumbleStart(p, 5);
                VoiceOneOfTwo(p);
                break;
            case BLOW_CARRIED_UP:
                p->rider_state_kind = 0x15;
                RumbleStart(p, 6);
                VoiceEleventh(p);
                break;
            case BLOW_FLATTENED:
                p->rider_state_kind = 0x16;
                RumbleStart(p, 2);
                VoiceTenth(p);
                break;
            }
            p->rider_state_step = 0;
            p->rider_state_part = 0;
            p->rider_flags &= ~(IN_TRICK | IN_FLIP | IN_GRAB);
        }
    } else {
        p->helper_time = 0;
        p->long_helper_time = 0;
    }
    p->hit_kind = 0;
    if (p->unseen_time != 0) {
        p->unseen_time--;
        if (p->board == GROUND_HURTS && p->unseen_time < 11) {
            p->unseen_time++;
        }
    }
    if (race->waiting == 0 && (frame_counter & 3) == 0) {
        if (p->board == GROUND_GAINS_COINS) {
            PurseAddCoins(p, 1);
        }
        if (p->board == GROUND_LOSES_COINS) {
            PurseAddCoins(p, -1);
        }
    }
    p->rider_flags &= ~(WAS_AIRBORNE | TUMBLES);
    if (p->rider_flags & AIRBORNE) {
        p->rider_flags |= WAS_AIRBORNE;
    }
    if (p->face_time != 0) {
        p->face_time--;
    } else if (p->ghost_count != 0) {
        RiderFaceSet(p, 2, 0);
    } else {
        RiderFaceSet(p, 0, 0);
    }
    do {
    } while (rider_states[p->rider_state](p) != 0);
    p->warnings = 0;
    p->rider_flags &= ~ON_WALL;
    TurnZ(&BODY(p)->pitch, p->roll);
    TurnXY(&BODY(p)->tilt, p->pitch_angle, p->board_tilt);
    TurnY(&BODY(p)->heading, p->turn);
    XformJoin(&BODY(p)->pitch, &BODY(p)->tilt, &board);
    XformJoin(&board, &BODY(p)->heading, &whole);
    whole.t.x -= BODY(p)->heading.t.x;
    whole.t.y -= BODY(p)->heading.t.y;
    whole.t.z -= BODY(p)->heading.t.z;
    PointThroughXform(&rider_middle, &whole, &BODY(p)->middle);
    BODY(p)->target_middle = BODY(p)->middle;
    BODY(p)->target_at = POS(p);
    TouchAddTarget(&BODY(p)->target);
}

/*
 * @routine 820B0F14 RiderInit
 * WHAT IT DOES: Puts a rider at the start.
 * HOW: The first state of all. Finds the place on the course, a little past the start's corner and across it by the rider's number (in the
 *   middle when alone), stands the rider on the ground there, facing down the course. Puts the model's parts together, the last of them hidden, and
 *   starts the motions. Gives a person's rider a camera and a display, a computer rider the plan of the course. The lesson
 *   of the shooting game and the intro hand out weapons. Goes on to waiting for the signal.
 * Entry: the rider. Exit: 1, run the new state at once.
 */
s32 RiderInit(Player *p) {
    Vec3i corner;
    Vec3i side;
    Race *race;
    s32 i;

    race = SceneMemory();
    BODY(p)->heading = identity_matrix;
    TurnY(&BODY(p)->heading, p->turn);
    BODY(p)->tilt = identity_matrix;
    BODY(p)->pitch = identity_matrix;
    p->place_x = start_places_x[p->rider_number];
    if (race->rider_count == 1) {
        p->place_x = 0;
    }
    GroundCellEnds(&race->ground, 0, &corner, &side);
    p->place_z = corner.z + 0x200000;
    p->ground_cell = GroundFindCell(p, &race->ground, 0, POS(p));
    p->place_y = GroundHeightGet(&race->ground, p->ground_cell, POS(p), 0x100000);
    *LAST_POS(p) = *POS(p);
    p->speed_x = 0;
    p->speed_y = 0;
    p->speed_z = 0;
    p->turn = 0x1000;
    p->rider_flags |= AIRBORNE;
    RiderSetStats(p);
    for (i = 0; i < PART_COUNT; i++) {
        BODY(p)->parts[i].turn = identity_matrix;
        if (i != HIDDEN_PART) {
            BODY(p)->parts[i].vertices = p->body_shapes;
            BODY(p)->parts[i].textures = p->body_pictures;
            BODY(p)->parts[i].more_pictures = 0;
            BODY(p)->parts[i].model = (void *)(RiderListsFind(p->body_kind, p->body_dress) + i * 0x10);
        } else {
            BODY(p)->parts[HIDDEN_PART].model = empty_model;
            BODY(p)->parts[HIDDEN_PART].vertices = p->board_shapes;
            BODY(p)->parts[HIDDEN_PART].textures = p->board_pictures;
            BODY(p)->parts[HIDDEN_PART].more_pictures = p->board_paint;
        }
    }
    p->pose = 0;
    p->limb_count = MotionBoneCount(p->motions, 0);
    for (i = 0; i < p->limb_count; i++) {
        BoneMotionStart(p->motions, p->pose, i, &BODY(p)->motions[i]);
    }
    p->rider_state = STATE_RIDE;
    p->rider_state_kind = 5;
    p->body_middle_x = 0;
    p->body_middle_y = 0xA0000;
    p->body_middle_z = 0;
    p->ball_radius = 0xA0000;
    BODY(p)->target_middle = BODY(p)->middle;
    p->target_radius = p->ball_radius;
    p->target_rider = p->rider_number;
    if (p->by_computer == 0 && (race->mode != MODE_INTRO || p->rider_number == 0)) {
        ChaseCameraMake(p->rider_number);
        OverheadMarkMake(p);
    }
    if (p->by_computer != 0 && p->course_ways != 0) {
        p->own_ways = p->course_ways + ((s32 *)p->course_ways)[p->rider_number];
    }
    p->rumble_pattern = -1;
    p->rumble_running = -1;
    p->rumble_length = 0;
    p->rumble_frame = 0;
    if (race->mode == MODE_SHOTS) {
        p->weapon = 7;
        p->weapon_shots = 30;
    }
    if (race->mode == MODE_INTRO) {
        switch (p->rider_number) {
        case 0:
            p->weapon = 2;
            p->weapon_shots = 3;
            p->item = 5;
            break;
        case 1:
            p->weapon = 1;
            p->weapon_shots = 3;
            p->item = 1;
            break;
        case 2:
            p->weapon = 1;
            p->weapon_shots = 3;
            p->item = 1;
            break;
        case 3:
            p->weapon = 3;
            p->weapon_shots = 3;
            p->item = 1;
            break;
        }
        p->coins = 3000;
    }
    return 1;
}
