/* inputs.c: what riders do in the demos, and the intro's riders as they were at its cuts. */
#include "records.h"
#include "race.h"

#define INPUT 4                 /* bytes of a step's input on the cartridge */

void InputsConvert(s32 file) {
    const u8 *data;
    const u8 *from;
    RecordedInput *out;
    u32 size;
    u32 i;

    data = RecordBytes(file, INPUT, &size);
    if (size % INPUT != 0) {
        conv_stop("the inputs of file %d have %u bytes", file, size);
    }
    sbk_pack_begin(file);
    out = sbk_pack_alloc(size / INPUT * sizeof(*out));
    for (i = 0; i < size / INPUT; i++) {
        from = data + i * INPUT;
        out[i].stick_x = from[0];
        out[i].stick_y = from[1];
        out[i].buttons = sbk_rd16(from + 2);
    }
    sbk_pack_end(out);
}

/* ---- the cuts ------------------------------------------------------------------------ */

/* A rider in a snapshot is the last part of his record on the console, from his place on:
 * this says where each field of ours stood there. The bones follow by themselves; the two
 * pointers the target begins with are left out, they have no meaning here. */
#define SNAPSHOT_START 0x434
#define SNAPSHOT_END 0xBE8
#define SNAPSHOT (SNAPSHOT_END - SNAPSHOT_START)
#define RIDERS 4                /* to a cut */

#define BONES_AT 0x488          /* BODY_PARTS records: two Xforms, two halfwords, the key's number */
#define BONE 0x48

typedef struct SnapshotField {
    u16 to;
    u16 from;                   /* in the console's record */
    u8 size;                    /* of a number */
    u8 count;
} SnapshotField;

static const SnapshotField snapshot_fields[] = {
    {offsetof(Player, place), 0x434, 4, 3},
    {offsetof(Player, last_place), 0x440, 4, 3},
    {offsetof(Player, speed), 0x44C, 4, 3},
    {offsetof(Player, ground_normal), 0x458, 4, 3},
    {offsetof(Player, step_speed), 0x464, 4, 3},
    {offsetof(Player, step_place), 0x470, 4, 3},
    {offsetof(Player, step_offset), 0x47C, 4, 3},
    {offsetof(Player, whole.m), 0x950, 2, 9},
    {offsetof(Player, whole.t), 0x964, 4, 3},
    {offsetof(Player, heading.m), 0x970, 2, 9},
    {offsetof(Player, heading.t), 0x984, 4, 3},
    {offsetof(Player, slope.m), 0x990, 2, 9},
    {offsetof(Player, slope.t), 0x9A4, 4, 3},
    {offsetof(Player, lean.m), 0x9B0, 2, 9},
    {offsetof(Player, lean.t), 0x9C4, 4, 3},
    {offsetof(Player, flip.m), 0x9D0, 2, 9},
    {offsetof(Player, flip.t), 0x9E4, 4, 3},
    {offsetof(Player, stance.m), 0x9F0, 2, 9},
    {offsetof(Player, stance.t), 0xA04, 4, 3},
    {offsetof(Player, shadow), 0xA10, 4, 27},
    {offsetof(Player, aim), 0xA7C, 4, 3},
    {offsetof(Player, padA88), 0xA88, 4, 1},
    {offsetof(Player, pose), 0xA8C, 2, 1},
    {offsetof(Player, pitch_angle), 0xA8E, 2, 1},
    {offsetof(Player, board_tilt), 0xA90, 2, 1},
    {offsetof(Player, roll), 0xA92, 2, 1},
    {offsetof(Player, turn), 0xA94, 2, 1},
    {offsetof(Player, flip_angle), 0xA96, 2, 1},
    {offsetof(Player, spin_angle), 0xA98, 2, 1},
    {offsetof(Player, spare_angle), 0xA9A, 2, 1},
    {offsetof(Player, turret_pitch), 0xA9C, 2, 1},
    {offsetof(Player, turret_turn), 0xA9E, 2, 1},
    {offsetof(Player, stat_speed), 0xAA0, 4, 1},
    {offsetof(Player, top_speed_goal), 0xAA4, 4, 1},
    {offsetof(Player, top_speed), 0xAA8, 4, 1},
    {offsetof(Player, place_gain), 0xAAC, 4, 1},
    {offsetof(Player, friction_across), 0xAB0, 4, 1},
    {offsetof(Player, gravity_own), 0xAB4, 4, 1},
    {offsetof(Player, gravity), 0xAB8, 4, 1},
    {offsetof(Player, jump_strength), 0xABC, 4, 1},
    {offsetof(Player, stat_steer), 0xAC0, 1, 1},
    {offsetof(Player, stat_grip), 0xAC1, 1, 1},
    {offsetof(Player, hit_kind), 0xAC2, 2, 1},
    {offsetof(Player, asked_way), 0xAC4, 2, 1},
    {offsetof(Player, asked_push), 0xAC8, 4, 3},
    {offsetof(Player, body_middle), 0xAD4, 4, 3},
    {offsetof(Player, ball_radius), 0xAE0, 4, 1},
    {offsetof(Player, ball_middles), 0xAE4, 4, 18},
    {offsetof(Player, ball_radii), 0xB2C, 4, 6},
    {offsetof(Player, lift_place), 0xB44, 4, 3},
    {offsetof(Player, target.offset), 0xB58, 4, 3},
    {offsetof(Player, target.radius), 0xB64, 4, 1},
    {offsetof(Player, target.rider), 0xB68, 1, 1},
    {offsetof(Player, coins), 0xB6C, 4, 1},
    {offsetof(Player, points), 0xB70, 4, 1},
    {offsetof(Player, lift_pitch), 0xB74, 2, 1},
    {offsetof(Player, weapon_wait), 0xB76, 2, 1},
    {offsetof(Player, item_wait), 0xB78, 2, 1},
    {offsetof(Player, stick_across), 0xB7A, 1, 1},
    {offsetof(Player, stick_along), 0xB7B, 1, 1},
    {offsetof(Player, buttons_held), 0xB7C, 2, 1},
    {offsetof(Player, buttons_pressed), 0xB7E, 2, 1},
    {offsetof(Player, stick_across_last), 0xB80, 1, 1},
    {offsetof(Player, stick_along_last), 0xB81, 1, 1},
    {offsetof(Player, buttons_last), 0xB82, 2, 1},
    {offsetof(Player, rider_flags), 0xB84, 4, 1},
    {offsetof(Player, hurt_flags), 0xB88, 4, 1},
    {offsetof(Player, state_wait), 0xB8C, 4, 1},
    {offsetof(Player, boss_time), 0xB90, 4, 1},
    {offsetof(Player, ground_cell), 0xB94, 2, 1},
    {offsetof(Player, cell_along), 0xB96, 2, 1},
    {offsetof(Player, course_left), 0xB98, 2, 1},
    {offsetof(Player, helper_time), 0xB9A, 2, 1},
    {offsetof(Player, arrival), 0xB9C, 2, 1},
    {offsetof(Player, squash_height), 0xB9E, 2, 1},
    {offsetof(Player, stretch_width), 0xBA0, 2, 1},
    {offsetof(Player, stretch_height), 0xBA2, 2, 1},
    {offsetof(Player, unseen_time), 0xBA4, 2, 1},
    {offsetof(Player, long_helper_time), 0xBA6, 2, 1},
    {offsetof(Player, replay_frame), 0xBA8, 2, 1},
    {offsetof(Player, jump_points), 0xBAA, 2, 1},
    {offsetof(Player, jump_coins), 0xBAC, 2, 1},
    {offsetof(Player, jump_spins), 0xBAE, 2, 1},
    {offsetof(Player, slab_pitch), 0xBB0, 2, 1},
    {offsetof(Player, slab_turn), 0xBB2, 2, 1},
    {offsetof(Player, ball_count), 0xBB4, 1, 1},
    {offsetof(Player, jump_spin_count), 0xBB5, 1, 1},
    {offsetof(Player, jump_grabs), 0xBB6, 1, 1},
    {offsetof(Player, limb_count), 0xBB7, 1, 1},
    {offsetof(Player, rider_number), 0xBB8, 1, 1},
    {offsetof(Player, body_kind), 0xBB9, 1, 1},
    {offsetof(Player, body_dress), 0xBBA, 1, 1},
    {offsetof(Player, board), 0xBBB, 1, 1},
    {offsetof(Player, board_colour), 0xBBC, 1, 1},
    {offsetof(Player, rider_state), 0xBBD, 1, 1},
    {offsetof(Player, rider_state_kind), 0xBBE, 1, 1},
    {offsetof(Player, rider_state_step), 0xBBF, 1, 1},
    {offsetof(Player, rider_state_part), 0xBC0, 1, 1},
    {offsetof(Player, shadow_is_new), 0xBC1, 1, 1},
    {offsetof(Player, turn_round_wait), 0xBC2, 1, 1},
    {offsetof(Player, camera_reset), 0xBC3, 1, 1},
    {offsetof(Player, rank), 0xBC4, 1, 1},
    {offsetof(Player, lap), 0xBC5, 1, 1},
    {offsetof(Player, goal_place), 0xBC6, 1, 1},
    {offsetof(Player, by_computer), 0xBC7, 1, 1},
    {offsetof(Player, wall_room_steps), 0xBC8, 1, 1},
    {offsetof(Player, ground_kind), 0xBC9, 1, 1},
    {offsetof(Player, in_tunnel), 0xBCA, 1, 1},
    {offsetof(Player, ground_1_steps), 0xBCB, 1, 1},
    {offsetof(Player, ground_tint), 0xBCC, 1, 1},
    {offsetof(Player, next_spin), 0xBCD, 1, 1},
    {offsetof(Player, shell_touched), 0xBCE, 1, 1},
    {offsetof(Player, ghost_count), 0xBCF, 1, 1},
    {offsetof(Player, back_helper), 0xBD0, 1, 1},
    {offsetof(Player, long_helper), 0xBD1, 1, 1},
    {offsetof(Player, weapon), 0xBD2, 1, 1},
    {offsetof(Player, weapon_shots), 0xBD3, 1, 1},
    {offsetof(Player, item), 0xBD4, 1, 1},
    {offsetof(Player, grab_step), 0xBD5, 1, 1},
    {offsetof(Player, grab_motion), 0xBD6, 1, 1},
    {offsetof(Player, grab_next), 0xBD7, 1, 1},
    {offsetof(Player, goods_new), 0xBD8, 1, 1},
    {offsetof(Player, boss), 0xBD9, 1, 1},
    {offsetof(Player, is_computer), 0xBDA, 1, 1},
    {offsetof(Player, boss_health), 0xBDB, 1, 1},
    {offsetof(Player, computer_trick), 0xBDC, 1, 1},
    {offsetof(Player, use_odds_row), 0xBDD, 1, 1},
    {offsetof(Player, warnings), 0xBDE, 1, 1},
    {offsetof(Player, rumble_pattern), 0xBDF, 1, 1},
    {offsetof(Player, rumble_running), 0xBE0, 1, 1},
    {offsetof(Player, rumble_length), 0xBE1, 1, 1},
    {offsetof(Player, rumble_frame), 0xBE2, 1, 1},
    {offsetof(Player, input_kind), 0xBE3, 1, 1},
    {offsetof(Player, replay_number), 0xBE4, 1, 1},
    {offsetof(Player, item_decided), 0xBE5, 1, 1},
    {offsetof(Player, face), 0xBE6, 1, 1},
    {offsetof(Player, face_time), 0xBE7, 1, 1},
};

static void NumbersConvert(u8 *to, const u8 *from, s32 size, s32 count) {
    u32 word;
    u16 half;
    s32 i;

    for (i = 0; i < count; i++) {
        switch (size) {
        case 4:
            word = sbk_rd32(from + i * 4);
            memcpy(to + i * 4, &word, 4);
            break;
        case 2:
            half = sbk_rd16(from + i * 2);
            memcpy(to + i * 2, &half, 2);
            break;
        default:
            to[i] = from[i];
            break;
        }
    }
}

static Xform XformRead(const u8 *from) {
    Xform out = {0};

    NumbersConvert((u8 *)out.m, from, 2, 9);
    out.t = Vec3iRead(from + 0x14);
    return out;
}

/* one behind the other, four riders to a cut */
void SnapshotsConvert(s32 file) {
    const u8 *data;
    const u8 *from;
    const u8 *bone;
    const SnapshotField *field;
    RiderSnapshots *out;
    Player *riders;
    u32 size;
    u32 j;
    s32 i;
    s32 k;

    data = RecordBytes(file, SNAPSHOT, &size);
    if (size % (SNAPSHOT * RIDERS) != 0) {
        conv_stop("the intro's cuts have %u bytes, and %u to a rider", size, SNAPSHOT);
    }
    sbk_pack_begin(file);
    out = sbk_pack_alloc(sizeof(*out));
    out->count = size / SNAPSHOT;
    riders = sbk_pack_alloc(out->count * sizeof(*riders));
    for (i = 0; i < out->count; i++) {
        from = data + i * SNAPSHOT - SNAPSHOT_START;    /* so that the console's offsets hold */
        for (j = 0; j < COUNT(snapshot_fields); j++) {
            field = &snapshot_fields[j];
            NumbersConvert((u8 *)&riders[i] + field->to, from + field->from, field->size, field->count);
        }
        for (k = 0; k < BODY_PARTS; k++) {
            bone = from + BONES_AT + k * BONE;
            riders[i].bones[k].from = XformRead(bone);
            riders[i].bones[k].now = XformRead(bone + 0x20);
            riders[i].bones[k].left = sbk_rd16(bone + 0x40);
            riders[i].bones[k].angle_left = sbk_rd16(bone + 0x42);
            riders[i].bones[k].key = sbk_rd16(bone + 0x44);
        }
    }
    out->riders = riders;
    sbk_pack_end(out);
}
