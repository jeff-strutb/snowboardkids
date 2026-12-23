/* One tick of every rider of the race: the order they take their turns in, their
 * input and top speed, the blows they have taken, and how they start. */
#include "ride.h"

enum { RIDERS_MAX = 4, RECORD_MOST = 0x1000 };
enum { GROUND_GAINS_COINS = 0xE, GROUND_LOSES_COINS = 0xD, GROUND_HURTS = 0xF };    /* board */

/* How a computer rider uses his things (weapon/item_use.c). The first entry of a row is no
 * thing's: its first number is what the riders of that row are made slower by. */
typedef struct UseOdds {
    u8 chance;
    u8 wait;
    u8 extra;
    u8 pad;
} UseOdds;

extern u16 frame_counter;                   /* counts steps */
extern s8 pads_stick_y[];                   /* each controller's stick, up */
extern s8 pads_stick_x[];                   /* and across */
extern s32 pads_held[];                     /* and buttons */
extern s32 pads_pressed[];
extern s32 (*rider_states[])(Player *);
extern Vec3i rider_middle;
extern s32 place_speed_gains[];             /* what the place in the race adds to the top speed */
extern s16 replay_lengths[];                /* how many steps a demo's input lasts */
extern s32 start_places_x[];                /* where riders start, across the course */
extern UseOdds use_odds[][17];

static RecordedInput recorded[RIDERS_MAX][RECORD_MOST];     /* what the riders did in a demo that is recorded */

/* A rider's stick and buttons, by whoever steers him: a pad, a demo's file, or a pad that is written down. */
static void RiderInput(Player *p, const Race *race) {
    RecordedInput *record;
    s32 pad;

    pad = p->rider_number;
    if (TickWhole()) {
        p->stick_across_last = p->stick_across;
        p->stick_along_last = p->stick_along;
        p->buttons_last = p->buttons_held;
    }
    switch (p->input_kind) {
    case INPUT_PLAYER:
        p->stick_across = pads_stick_x[pad] / 4;
        p->stick_along = pads_stick_y[pad] / 4;
        p->buttons_held = pads_held[pad];
        if (p->rider_flags & AT_GOAL) {
            p->buttons_held = 0;
            p->stick_across = 0;
            p->stick_along = 0;
        }
        break;
    case INPUT_REPLAY:
        if (race->waiting == 0 && TickWhole()) {
            if (p->replay_frame < replay_lengths[p->replay_number]) {
                p->stick_across = p->replay_input[p->replay_frame].stick_x;
                p->stick_along = p->replay_input[p->replay_frame].stick_y;
                p->buttons_held = p->replay_input[p->replay_frame].buttons;
                p->replay_frame++;
            } else {
                p->stick_across = 0;
                p->stick_along = 0;
                p->buttons_held = 0;
            }
        }
        break;
    case INPUT_RECORD:
        if (race->waiting == 0 && TickWhole()) {
            if (p->replay_frame < replay_lengths[p->replay_number] && p->replay_frame < RECORD_MOST) {
                record = &recorded[pad][p->replay_frame];
                p->stick_across = record->stick_x = pads_stick_x[pad] / 4;
                p->stick_along = record->stick_y = pads_stick_y[pad] / 4;
                p->buttons_held = record->buttons = pads_held[pad];
                p->replay_frame++;
            } else {
                p->stick_across = 0;
                p->stick_along = 0;
                p->buttons_held = 0;
            }
        }
        break;
    }
    if (!TickWhole()) {
        p->buttons_pressed = 0;
        return;
    }
    p->buttons_pressed = p->buttons_held & ~p->buttons_last;
    if (tick_rate != 1 && p->input_kind == INPUT_PLAYER && !(p->rider_flags & AT_GOAL)) {
        /* what was pressed and let go again between two steps */
        p->buttons_pressed |= pads_pressed[pad];
    }
}

/* The blow asked for puts a rider into the part of STATE_HURT that shows it. */
static void RiderTakeBlow(Player *p, const Race *race) {
    Vec3i stars;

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
        PointTurnY(&race->spots[SPOT_STARS], DirectionOfLine(p->asked_push.x, p->asked_push.z), &stars);
        stars.x += p->place.x;
        stars.z += p->place.z;
        stars.y = p->place.y + 0x100000;
        ShotEndPuffMake(&stars);
        SoundAt(&p->place, 0xD);
        /* fallthrough */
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

/* What the first player, or the one who plays at this machine, has on a touch screen: the race's joystick and buttons while he rides, a tap for A once he
 * is through the goal. The pause and the windows of a lesson are menus, and so is a demo. */
static void RaceTouchTell(const Race *race) {
    const Player *p;
    s32 shows;

    p = &race->riders[NetMe()];
    if (race->mode >= MODE_DEMO || race->paused != 0 || NetPauseLine() >= 0) {
        MachineTouchScreen(TOUCH_MENU, TOUCH_NO_BACK);
        return;
    }
    if (p->rider_flags & AT_GOAL) {
        MachineTouchScreen(TOUCH_SCENE, 0);
        return;
    }
    shows = 0;
    if ((p->rider_flags & AIRBORNE) && p->rider_state == STATE_RIDE &&
        (p->rider_state_kind == RIDE_IN_AIR || p->rider_state_kind == RIDE_JUMP)) {
        shows |= TOUCH_IN_AIR;
        if (!(p->rider_flags & IN_FLIP)) {
            shows |= TOUCH_CAN_GRAB;
        }
    }
    if (p->item != 0) {
        shows |= TOUCH_HAS_ITEM;
    }
    if (p->weapon_shots != 0) {
        shows |= TOUCH_HAS_SHOTS;
    }
    MachineTouchHolds(p->weapon, p->item, p->weapon_shots);
    MachineTouchScreen(TOUCH_RACE, shows);
}

/*
 * WHAT IT DOES: Hands the riders of those who have left a race over the network to the computer.
 * HOW: He rides on as the computer's riders do, on the ways the course has for his number; the race does not wait for
 *   him at the goal. All machines are told of it for the same tick.
 * Entry: the race. Exit: nothing.
 */
static void LeaversTakeOver(Race *race) {
    Player *p;
    s32 i;

    if (!NetRaceOn()) {
        return;
    }
    for (i = 0; i < race->human_count; i++) {
        p = &race->riders[i];
        if (p->is_computer == 0 && NetPlayerGone(i)) {
            p->is_computer = 1;
            p->buttons_held = 0;
            p->buttons_pressed = 0;
            p->stick_across = 0;
            p->stick_along = 0;
            if (p->course_ways != NULL) {
                p->ways = p->course_ways->riders[p->rider_number];
            }
        }
    }
}

/*
 * @routine 820B0334 RidersRun
 * WHAT IT DOES: Runs all riders of the race for a tick.
 * HOW: Not while the race is paused. The rider nearest to the end of the lap goes first; only those on the last piece of the
 *   course are measured, the others count as far off. Each goes to the routine of its kind, a boss to the one its course brings.
 * Entry: nothing. Exit: nothing.
 */
void RidersRun(void *task) {
    s32 distance[RIDERS_MAX];
    u8 turns[RIDERS_MAX];
    Race *race;
    const CourseFacts *end;
    s32 i;
    s32 j;
    s32 far;
    u8 who;

    race = SceneMemory();
    if (TickWhole() && race->lift == LIFT_READY) {
        race->lift = LIFT_FREE;
    }
    RaceTouchTell(race);
    if (race->paused != 0) {
        return;
    }
    LeaversTakeOver(race);
    race->targets = NULL;
    end = CourseFactsFind(race->course);
    for (i = 0; i < race->rider_count; i++) {
        distance[i] = 0x7FFFFFFF;
        if (GroundCellNumber(&race->ground, race->riders[i].ground_cell) == 0) {
            distance[i] = LengthFlat(race->riders[i].place.x - end->end_x, race->riders[i].place.z - end->end_z);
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
        switch (race->riders[i].boss) {
        case KIND_RIDER:
            RiderRun(&race->riders[i]);
            break;
        case KIND_BOSS_7:
            CourseBossRun(&race->riders[i]);
            break;
        case KIND_BOSS_3:
            TurretBossRun(&race->riders[i]);
            break;
        case KIND_BOSS_11:
            TwoFormBossRun(&race->riders[i]);
            break;
        }
    }
}

/*
 * WHAT IT DOES: Finds a rider's speed, that of a whole step, from the place he had a tick ago.
 * HOW: What his last tick would make in a step. For one who has come down out of the air since the last step it is the way of
 *   both its ticks: what the snow took of his fall counts once, as on the console. By the last tick alone he would lose
 *   all of his fall or next to nothing, by which of the two he came down in, and with it the speed he takes along down the slope.
 * Entry: the rider. Exit: his speed; last_place is his place.
 */
static void RiderSpeedFind(Player *p) {
    Vec3i way;

    way.x = p->place.x - p->last_place.x;
    way.y = p->place.y - p->last_place.y;
    way.z = p->place.z - p->last_place.z;
    p->last_place = p->place;
    p->speed.x = way.x * tick_rate;
    p->speed.y = way.y * tick_rate;
    p->speed.z = way.z * tick_rate;
    if (tick_rate == 1) {
        return;
    }
    if (!TickWhole()) {
        p->first_way = way;
        return;
    }
    if (p->step_in_air != 0 && !(p->rider_flags & AIRBORNE) && p->rider_state == STATE_RIDE) {
        p->speed.x = p->first_way.x + way.x;
        p->speed.y = p->first_way.y + way.y;
        p->speed.z = p->first_way.z + way.z;
    }
    p->step_in_air = p->rider_flags & AIRBORNE;
}

/*
 * @routine 820B05B8 RiderRun
 * WHAT IT DOES: Runs one rider for a tick.
 * HOW: Takes the speed, that of a whole step, from the place he had a tick ago. Reads the controller, or a demo's input, or writes one. Works out the top
 *   speed: the rider's own, less for a weak computer rider, more behind the first or far behind the one ahead, half when so marked, more on
 *   a boost, a quarter less for each hit he still feels; the speed limit follows it slowly. In the first tick of a step a blow puts him into the
 *   hurt state, his times count, and his board may give or take coins. Then the state's routines run until one is content, and the turns are put
 *   together for the body.
 * Entry: the rider. Exit: nothing.
 */
void RiderRun(Player *p) {
    Xform board;
    Xform whole;
    Race *race;
    const Player *first;
    const Player *ahead;
    s32 change;
    s32 way;
    s32 other_way;
    s32 i;

    race = SceneMemory();
    RiderSpeedFind(p);
    if (p->is_computer == 0) {
        RiderInput(p, race);
    }
    if (TickWhole() && p->turn_round_wait != 0) {
        p->turn_round_wait--;
    }
    p->gravity = p->gravity_own;
    if (p->long_helper != 0) {
        p->gravity = 0x3000;
    }
    p->top_speed_goal = p->stat_speed;
    if (p->is_computer != 0) {
        p->top_speed_goal -= use_odds[p->use_odds_row][0].chance * 0x202;
    }
    change = place_speed_gains[p->rank] - p->place_gain;
    first = &race->riders[race->order[0]];
    other_way = (race->last_lap - first->lap) * 0x2000 + first->course_left;
    way = (race->last_lap - p->lap) * 0x2000 + p->course_left;
    if (way - other_way > 0x3A8) {
        change += 0x8000;
    }
    p->rider_flags &= ~FAR_BEHIND;
    if (p->rank == race->rider_count - 1 && p->rank != 0) {
        ahead = &race->riders[race->order[p->rank - 1]];
        other_way = (race->last_lap - ahead->lap) * 0x2000 + ahead->course_left;
        if (way - other_way > 0x750) {
            p->rider_flags |= FAR_BEHIND;
        }
    }
    p->place_gain += StepToward(change, 0x80, 0x100);
    p->top_speed_goal += p->place_gain;
    if (p->rider_flags & AT_WALL) {
        p->top_speed_goal /= 2;
    }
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
    if (p->top_speed_goal > 0x180000) {
        p->top_speed_goal = 0x180000;
    }
    if (p->top_speed_goal < 0) {
        p->top_speed_goal = 0;
    }
    for (i = 0; i < p->ghost_count; i++) {
        p->top_speed_goal -= p->top_speed_goal >> 2;
    }
    p->top_speed += StepToward(p->top_speed_goal - p->top_speed, 0x600, 0x1000);
    if (p->back_helper >= 5 && p->top_speed < p->top_speed_goal) {
        p->top_speed = p->top_speed_goal;
    }
    if (p->rider_state == STATE_LIFT) {
        p->helper_time = 0;
        p->long_helper_time = 0;
    } else if (TickWhole() && p->hit_kind != BLOW_NONE) {
        RiderTakeBlow(p, race);
    }
    if (TickWhole()) {
        p->hit_kind = BLOW_NONE;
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
    }
    p->rider_flags &= ~(WAS_AIRBORNE | TUMBLES);
    if (p->rider_flags & AIRBORNE) {
        p->rider_flags |= WAS_AIRBORNE;
    }
    if (TickWhole()) {
        if (p->face_time != 0) {
            p->face_time--;
        } else if (p->ghost_count != 0) {
            RiderFaceSet(p, 2, 0);
        } else {
            RiderFaceSet(p, 0, 0);
        }
    }
    do {
    } while (rider_states[p->rider_state](p) != 0);
    if (TickWhole()) {
        p->warnings = 0;
        p->rider_flags &= ~ON_WALL;
    }
    TurnZ(&p->lean, p->roll);
    TurnXY(&p->slope, p->pitch_angle, p->board_tilt);
    TurnY(&p->heading, p->turn);
    XformJoin(&p->lean, &p->slope, &board);
    XformJoin(&board, &p->heading, &whole);
    whole.t.x -= p->heading.t.x;
    whole.t.y -= p->heading.t.y;
    whole.t.z -= p->heading.t.z;
    PointThroughXform(&rider_middle, &whole, &p->body_middle);
    p->target.offset = p->body_middle;
    p->target.at = &p->place;
    TouchAddTarget(&p->target);
}

/*
 * @routine 820B0F14 RiderInit
 * WHAT IT DOES: Puts a rider at the start.
 * HOW: The first state of all. Finds the place on the course, a little past the start's corner and across it by the rider's number (in the
 *   middle when alone), stands the rider on the ground there, facing down the course. Puts the model's parts together, the board without a model yet, and
 *   starts the motions. Gives a person's rider a camera and a display, a computer rider the plan of the course. The lesson
 *   of the shooting game and the intro hand out weapons. Goes on to waiting for the signal.
 * Entry: the rider. Exit: 1, run the new state at once.
 */
s32 RiderInit(Player *p) {
    Vec3i corner;
    Vec3i side;
    Race *race;
    const ModelLists *lists;
    s32 i;

    race = SceneMemory();
    p->heading = identity_matrix;
    TurnY(&p->heading, p->turn);
    p->slope = identity_matrix;
    p->lean = identity_matrix;
    p->place.x = start_places_x[p->rider_number];
    if (race->rider_count == 1) {
        p->place.x = 0;
    }
    GroundCellEnds(&race->ground, 0, &corner, &side);
    p->place.z = corner.z + 0x200000;
    p->ground_cell = GroundFindCell(p, &race->ground, 0, &p->place);
    p->place.y = GroundHeightGet(&race->ground, p->ground_cell, &p->place);
    p->last_place = p->place;
    DrawCutRange(p, sizeof(Player));
    p->speed.x = 0;
    p->speed.y = 0;
    p->speed.z = 0;
    p->turn = 0x1000;
    p->rider_flags |= AIRBORNE;
    RiderSetStats(p);
    lists = RiderListsFind(p->body_kind, p->body_dress);
    for (i = 0; i < BODY_PARTS; i++) {
        p->parts[i].at = identity_matrix;
        if (i != BODY_BOARD) {
            p->parts[i].lists = &lists[i];
            p->parts[i].shapes = p->body_shapes;
            p->parts[i].pictures = p->body_pictures;
            p->parts[i].paint = NULL;
        }
    }
    p->parts[BODY_BOARD].lists = BoardListsFind(p->board);      /* (the cartridge has the first board's, which is the same place in any board's file) */
    p->parts[BODY_BOARD].shapes = p->board_shapes;
    p->parts[BODY_BOARD].pictures = p->board_pictures;
    p->parts[BODY_BOARD].paint = p->board_paint;
    p->pose = 0;
    p->limb_count = MotionBoneCount(p->motions, 0);
    for (i = 0; i < p->limb_count; i++) {
        BoneMotionStart(p->motions, p->pose, i, &p->bones[i]);
    }
    p->rider_state = STATE_RIDE;
    p->rider_state_kind = RIDE_AT_START;
    p->body_middle.x = 0;
    p->body_middle.y = 0xA0000;
    p->body_middle.z = 0;
    p->ball_radius = 0xA0000;
    p->target.offset = p->body_middle;
    p->target.radius = p->ball_radius;
    p->target.rider = p->rider_number;
    if (p->by_computer == 0 && (race->mode != MODE_INTRO || p->rider_number == 0)) {
        ChaseCameraMake(p->rider_number);
        OverheadMarkMake(p);
    }
    if (p->by_computer != 0 && p->course_ways != NULL) {
        p->ways = p->course_ways->riders[p->rider_number];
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
