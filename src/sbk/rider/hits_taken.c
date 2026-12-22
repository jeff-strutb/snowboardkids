/* What a hit does to a rider. All that touched him in a frame is in the bits of
 * touches; each bit asks for a hit by number, the highest number wins, and the
 * winner sets the state the rider goes to. */
#include "sbk.h"

/* The states a hit puts a rider in, as state has them. */
#define STATE_TUMBLE 4
#define STATE_BUMPED 3
#define SOUND_BUMP 0x14

/* Whether a player's camera is shown: byte 0xAC of each, so the rest of this
 * record lies in the next camera. */
typedef struct ShownFlag {
    s8 shown;
    u8 pad01[0xAF];
} ShownFlag; /* 0xB0 */

extern ShownFlag camera_shown[];
extern s32 hit_asked;          /* the hit that wins this frame, 0 for none */
extern s32 hit_way;          /* the way he was pushed */
extern s32 hit_force;          /* half of how hard */
extern s32 hit_push_x;          /* the push itself */
extern s32 hit_push_z;

s32 DirectionOfLine(s32 dx, s32 dz);
s32 GroundSprayKind(s32 ground);
void HitBurstMakeAtRider(s16 rider, s16 way, s32 kind, s32 height, s32 ahead);
s32 SoundPlay(s32 sound, s32 loud);
void SoundRequestOnce(s16 sound, Vec3i *at, s16 loud, s16 pitch);
s32 GroundHeight(s32 at, s32 x, s32 z);
s32 GroundKind(s32 at, s32 x, s32 z);
s32 RiderShout(Player *p, s16 what);
u32 SquareRoot(s64 square);

/*
 * @routine 80084F50 HitAsk5
 * WHAT IT DOES: Asks for hit 5: a rider bumped hard from behind while he slides.
 * HOW: Refused in the states of flags 0x379000. Unless flag 0x400000 is set the push must
 *   also be a hard one and come from behind, within an eighth turn of where he
 *   faces; flag 0x400, riding backwards, turns that round.
 * Entry: the rider. Exit: 1 when he is spared, else 0.
 */
s32 HitAsk5(Player *p) {
    s16 way;

    if (p->flags & 0x379000) {
        return 1;
    }
    if (!(p->flags & 0x400000)) {
        way = (hit_way - p->heading + 0x800) & 0xFFF;
        if (p->flags & 0x400) {
            way += 0x800;
        }
        way = (way + 0x200) & 0xFFF;
        if (hit_force < 0x30000 || way > 0x400) {
            return 1;
        }
    }
    if (hit_asked < 5) {
        hit_asked = 5;
    }
    return 0;
}

/*
 * @routine 80085010 HitAsk6
 * WHAT IT DOES: Asks for hit 6: as hit 5, for the touch of bit 0x800.
 * HOW: Refused in the states of flags 0x379000. Unless flag 0x400000 is set the push must
 *   also be a hard one and come from behind, within an eighth turn of where he
 *   faces; flag 0x400, riding backwards, turns that round.
 * Entry: the rider. Exit: 1 when he is spared, else 0.
 */
s32 HitAsk6(Player *p) {
    s16 way;

    if (p->flags & 0x379000) {
        return 1;
    }
    if (!(p->flags & 0x400000)) {
        way = (hit_way - p->heading + 0x800) & 0xFFF;
        if (p->flags & 0x400) {
            way += 0x800;
        }
        way = (way + 0x200) & 0xFFF;
        if (hit_force < 0x30000 || way > 0x400) {
            return 1;
        }
    }
    if (hit_asked < 6) {
        hit_asked = 6;
    }
    return 0;
}

/*
 * @routine 800850D0 HitAsk7
 * WHAT IT DOES: Asks for hit 7, for the touch of bit 4.
 * HOW: Refused in any state of flags 0x37d000. Raises the hit to 7 unless
 *   a higher one is already there.
 * Entry: the rider. Exit: 1 when he is spared, else 0.
 */
s32 HitAsk7(Player *p) {
    if (p->flags & 0x37d000) {
        return 1;
    }
    if (hit_asked < 7) {
        hit_asked = 7;
    }
    return 0;
}

/*
 * @routine 80085118 HitAsk11
 * WHAT IT DOES: Asks for hit 11: a shot, bit 8.
 * HOW: Refused in any state of flags 0x77d000. Raises the hit to 11 unless
 *   a higher one is already there.
 * Entry: the rider. Exit: 1 when he is spared, else 0.
 */
s32 HitAsk11(Player *p) {
    if (p->flags & 0x77d000) {
        return 1;
    }
    if (hit_asked < 11) {
        hit_asked = 11;
    }
    return 0;
}

/*
 * @routine 80085160 HitAsk10
 * WHAT IT DOES: Asks for hit 10, for the touch of bit 0x400.
 * HOW: Refused in any state of flags 0x77d000. Raises the hit to 10 unless
 *   a higher one is already there.
 * Entry: the rider. Exit: 1 when he is spared, else 0.
 */
s32 HitAsk10(Player *p) {
    if (p->flags & 0x77d000) {
        return 1;
    }
    if (hit_asked < 10) {
        hit_asked = 10;
    }
    return 0;
}

/*
 * @routine 800851A8 HitAsk12
 * WHAT IT DOES: Asks for hit 12: a shot, bit 0x80.
 * HOW: Refused in any state of flags 0x77d000. Raises the hit to 12 unless
 *   a higher one is already there.
 * Entry: the rider. Exit: 1 when he is spared, else 0.
 */
s32 HitAsk12(Player *p) {
    if (p->flags & 0x77d000) {
        return 1;
    }
    if (hit_asked < 12) {
        hit_asked = 12;
    }
    return 0;
}

/*
 * @routine 800851F0 HitAsk13
 * WHAT IT DOES: Asks for hit 13: a shot, bit 0x100.
 * HOW: Refused in any state of flags 0x77d000. Raises the hit to 13 unless
 *   a higher one is already there.
 * Entry: the rider. Exit: 1 when he is spared, else 0.
 */
s32 HitAsk13(Player *p) {
    if (p->flags & 0x77d000) {
        return 1;
    }
    if (hit_asked < 13) {
        hit_asked = 13;
    }
    return 0;
}

/*
 * @routine 80085238 HitAsk8
 * WHAT IT DOES: Asks for hit 8: a rider with flag 0x800 touched by another or by a wall.
 * HOW: Refused in the states of flags 0x43000, and unless flag 0x800 is set.
 *   Raises the hit to 8 unless a higher one is already there.
 * Entry: the rider. Exit: 1 when he is spared, else 0.
 */
s32 HitAsk8(Player *p) {
    if (p->flags & 0x43000) {
        return 1;
    }
    if (!(p->flags & 0x800)) {
        return 1;
    }
    if (hit_asked < 8) {
        hit_asked = 8;
    }
    return 0;
}

/*
 * @routine 80085290 HitAsk9
 * WHAT IT DOES: Asks for hit 9: a rider with flag 0x800 touched by what bit 4 stands for.
 * HOW: Refused in the states of flags 0x43000, and unless flag 0x800 is set.
 *   Raises the hit to 9 unless a higher one is already there.
 * Entry: the rider. Exit: 1 when he is spared, else 0.
 */
s32 HitAsk9(Player *p) {
    if (p->flags & 0x43000) {
        return 1;
    }
    if (!(p->flags & 0x800)) {
        return 1;
    }
    if (hit_asked < 9) {
        hit_asked = 9;
    }
    return 0;
}

/*
 * @routine 800852E8 HitAsk2
 * WHAT IT DOES: Asks for hit 2: a rider pushed from the front or the back.
 * HOW: Refused in the states of flags 0x43000, for a light push, and for one
 *   more than a quarter turn from where he comes from; flag 0x400, riding
 *   backwards, turns that round.
 * Entry: the rider. Exit: 1 when he is spared, else 0.
 */
s32 HitAsk2(Player *p) {
    s16 way;

    if (p->flags & 0x43000) {
        return 1;
    }
    way = (hit_way - p->heading + 0x800) & 0xFFF;
    if (p->flags & 0x400) {
        way += 0x800;
    }
    way = (way + 0x400) & 0xFFF;
    if (hit_force < 0x14000 || way > 0x800) {
        return 1;
    }
    if (hit_asked < 2) {
        hit_asked = 2;
    }
    return 0;
}

/*
 * @routine 800853A0 HitAsk1
 * WHAT IT DOES: Asks for hit 1, the lightest.
 * HOW: Refused in any state of flags 0x43000. Raises the hit to 1 unless
 *   a higher one is already there.
 * Entry: the rider. Exit: 1 when he is spared, else 0.
 */
s32 HitAsk1(Player *p) {
    if (p->flags & 0x43000) {
        return 1;
    }
    if (hit_asked < 1) {
        hit_asked = 1;
    }
    return 0;
}

/*
 * @routine 800853E4 HitAsk14
 * WHAT IT DOES: Asks for hit 14: the ground kinds 3 and 8 do it.
 * HOW: Refused in any state of flags 0x345001. Raises the hit to 14 unless
 *   a higher one is already there.
 * Entry: the rider. Exit: 1 when he is spared, else 0.
 */
s32 HitAsk14(Player *p) {
    if (p->flags & 0x345001) {
        return 1;
    }
    if (hit_asked < 14) {
        hit_asked = 14;
    }
    return 0;
}

/*
 * @routine 8008542C HitAsk15
 * WHAT IT DOES: Asks for hit 15: a shot, bit 0x10.
 * HOW: Refused in any state of flags 0x775000. Raises the hit to 15 unless
 *   a higher one is already there.
 * Entry: the rider. Exit: 1 when he is spared, else 0.
 */
s32 HitAsk15(Player *p) {
    if (p->flags & 0x775000) {
        return 1;
    }
    if (hit_asked < 15) {
        hit_asked = 15;
    }
    return 0;
}

/*
 * @routine 80085474 HitAsk16
 * WHAT IT DOES: Asks for hit 16, for the touch of bit 0x20.
 * HOW: Refused in the states of flags 0x375000, and while flatten_guard or flicker_timer counts.
 * Entry: the rider. Exit: 1 when he is spared, else 0.
 */
s32 HitAsk16(Player *p) {
    if (p->flags & 0x375000) {
        return 1;
    }
    if (p->flatten_guard != 0) {
        return 1;
    }
    if (p->flicker_timer != 0) {
        return 1;
    }
    if (hit_asked < 16) {
        hit_asked = 16;
    }
    return 0;
}

/*
 * @routine 800854E8 HitAsk17
 * WHAT IT DOES: Asks for hit 17, for the touch of bit 0x1000.
 * HOW: Refused in the states of flags 0x375000, and while flicker_timer counts.
 * Entry: the rider. Exit: 1 when he is spared, else 0.
 */
s32 HitAsk17(Player *p) {
    if (p->flags & 0x375000) {
        return 1;
    }
    if (p->flicker_timer != 0) {
        return 1;
    }
    if (hit_asked < 17) {
        hit_asked = 17;
    }
    return 0;
}

/*
 * @routine 80085544 HitAsk3
 * WHAT IT DOES: Asks for hit 3: a shot, bit 0x40.
 * HOW: Refused in any state of flags 0x775000. Raises the hit to 3 unless
 *   a higher one is already there.
 * Entry: the rider. Exit: 1 when he is spared, else 0.
 */
s32 HitAsk3(Player *p) {
    if (p->flags & 0x775000) {
        return 1;
    }
    if (hit_asked < 3) {
        hit_asked = 3;
    }
    return 0;
}

/*
 * @routine 8008558C HitAsk4
 * WHAT IT DOES: Asks for hit 4, for the touch of bit 0x2000.
 * HOW: Refused in any state of flags 0x775000. Raises the hit to 4 unless
 *   a higher one is already there.
 * Entry: the rider. Exit: 1 when he is spared, else 0.
 */
s32 HitAsk4(Player *p) {
    if (p->flags & 0x775000) {
        return 1;
    }
    if (hit_asked < 4) {
        hit_asked = 4;
    }
    return 0;
}

/*
 * @routine 800855D4 HitAsk18
 * WHAT IT DOES: Asks for hit 18: the ground kinds 6, 12 and 16 do it.
 * HOW: Refused in any state of flags 0x41001. Raises the hit to 18 unless
 *   a higher one is already there.
 * Entry: the rider. Exit: 1 when he is spared, else 0.
 */
s32 HitAsk18(Player *p) {
    if (p->flags & 0x41001) {
        return 1;
    }
    if (hit_asked < 18) {
        hit_asked = 18;
    }
    return 0;
}

/*
 * @routine 8008561C HitAsk19
 * WHAT IT DOES: Asks for hit 19: the ground kinds 7, 14 and 15 do it.
 * HOW: Refused in any state of flags 0x41001. Raises the hit to 19 unless
 *   a higher one is already there.
 * Entry: the rider. Exit: 1 when he is spared, else 0.
 */
s32 HitAsk19(Player *p) {
    if (p->flags & 0x41001) {
        return 1;
    }
    if (hit_asked < 19) {
        hit_asked = 19;
    }
    return 0;
}

/*
 * @routine 80085664 HitsSettle
 * WHAT IT DOES: Settles what a rider's touches this frame do to him.
 * HOW: Works out how hard and which way he was pushed, asks for a hit for each
 *   bit of touches and for the ground he is on, and puts him in the state of the
 *   hit that wins: he calls out, and for a shot the one who fired it (hit_by)
 *   gets his mark. HitAsk10 is asked twice, to no effect.
 * Entry: the rider. Exit: nothing; state to state_part are the new state, touches is
 *   cleared.
 */
void HitsSettle(Player *p) {
    s32 unused[2];

    hit_asked = 0;
    if (p->touches) {
        if (p->touches & 0x200) {
            if (p->feet_y < GroundHeight(p->path_piece, p->pos.x, p->pos.z) + 0xB0000) {
                p->touches |= 1;
            }
        }
        hit_push_x = p->rebound_x - p->speed.x;
        hit_push_z = p->rebound_z - p->speed.z;
        hit_force = SquareRoot((s64)hit_push_x * hit_push_x + (s64)hit_push_z * hit_push_z) >> 1;
        hit_way = DirectionOfLine(hit_push_x, hit_push_z);
        if (p->touches & 1) {
            if (HitAsk8(p) && HitAsk5(p) && HitAsk2(p)) {
                HitAsk1(p);
            }
        }
        if (p->touches & 2) {
            if (HitAsk8(p)) {
                HitAsk5(p);
            }
        }
        if (p->touches & 0x800) {
            HitAsk6(p);
        }
        if (p->touches & 0x400) {
            if (HitAsk10(p)) {
                HitAsk10(p);
            }
        }
        if (p->touches & 4) {
            if (HitAsk9(p)) {
                HitAsk7(p);
            }
        }
        if (p->touches & 8) {
            HitAsk11(p);
        }
        if (p->touches & 0x100) {
            HitAsk13(p);
        }
        if (p->touches & 0x10) {
            HitAsk15(p);
        }
        if (p->touches & 0x20) {
            HitAsk16(p);
        }
        if (p->touches & 0x1000) {
            HitAsk17(p);
        }
        if (p->touches & 0x40) {
            HitAsk3(p);
        }
        if (p->touches & 0x2000) {
            HitAsk4(p);
        }
        if (p->touches & 0x80) {
            HitAsk12(p);
        }
    }
    p->touches = 0;
    if (p->surface == 3 && p->last_surface == 3) {
        HitAsk14(p);
    }
    if (p->surface == 8) {
        HitAsk14(p);
    }
    if (p->surface == 6 || p->surface == 12 || p->surface == 16) {
        HitAsk18(p);
    }
    if (p->surface == 7 || p->surface == 14 || p->surface == 15) {
        HitAsk19(p);
    }
    if (hit_asked == 0) {
        return;
    }
    if (p->flags & 0x800) {
        p->trick_count = 0;
    }
    p->landing_wait = 0;
    switch (hit_asked) {
    case 5:
    case 6:
        if (hit_asked == 6) {
            if (camera_shown[p->number].shown) {
                SoundPlay(0x47, 50);
            }
        } else {
            RiderShout(p, 2);
        }
        p->state = STATE_TUMBLE;
        p->state_step = 0;
        p->state_part = 0;
        p->hit_heading = hit_way;
        p->push_x = p->rebound_x;
        p->push_z = p->rebound_z;
        if (p->is_ghost == 0) {
            SoundRequestOnce(SOUND_BUMP, &p->pos, 127, 50);
            HitBurstMakeAtRider(p->number, p->hit_heading, 0, p->height / 2, p->width);
        }
        break;
    case 8:
        RiderShout(p, 2);
        p->state = 0xE;
        p->state_step = 0;
        p->state_part = 0;
        if (p->is_ghost == 0) {
            SoundRequestOnce(SOUND_BUMP, &p->pos, 127, 50);
            HitBurstMakeAtRider(p->number, hit_way, 0, p->height / 2, p->width);
        }
        break;
    case 9:
        RiderShout(p, 2);
        p->state = 0xE;
        p->state_step = 0;
        p->state_part = 0;
        p->hit_heading = hit_way;
        p->push_x = p->rebound_x;
        p->push_z = p->rebound_z;
        break;
    case 2:
        RiderShout(p, 2);
        p->state = STATE_BUMPED;
        p->state_step = 0;
        p->state_part = 0;
        p->hit_heading = hit_way;
        p->push_x = p->rebound_x;
        p->push_z = p->rebound_z;
        if (p->is_ghost == 0) {
            SoundRequestOnce(SOUND_BUMP, &p->pos, 127, 50);
            HitBurstMakeAtRider(p->number, p->hit_heading, 1, p->height / 2, p->width);
        }
        break;
    case 1:
        p->speed_target = 0xC000;
        break;
    case 7:
        if (p->is_ghost == 0) {
            SoundRequestOnce(SOUND_BUMP, &p->pos, 127, 50);
            HitBurstMakeAtRider(p->number, 0, 1, p->height / 2, 0);
        }
    case 10:
        RiderShout(p, 2);
        p->state = 0xB;
        p->state_step = 0;
        p->state_part = 0;
        break;
    case 11:
        riders[p->hit_by & 3].hit_other = 1;
        if (riders[p->hit_by & 3].by_computer != 0) {
            RiderShout(p, 2);
        } else {
            RiderShout(p, 3);
        }
        p->state = 0x28;
        p->state_step = 0;
        p->state_part = 0;
        break;
    case 12:
        riders[p->hit_by & 3].hit_other = 1;
        if (riders[p->hit_by & 3].by_computer != 0) {
            RiderShout(p, 2);
        } else {
            RiderShout(p, 3);
        }
        p->state = 0x1a;
        p->state_step = 0;
        p->state_part = 0;
        break;
    case 13:
        riders[p->hit_by & 3].hit_other = 1;
        if (riders[p->hit_by & 3].by_computer != 0) {
            RiderShout(p, 2);
        } else {
            RiderShout(p, 3);
        }
        p->state = 0x1b;
        p->state_step = 0;
        p->state_part = 0;
        break;
    case 14:
        RiderShout(p, 4);
        p->state = 0xA;
        p->state_step = 0;
        p->state_part = 0;
        break;
    case 15:
        riders[p->hit_by & 3].hit_other = 1;
        if (riders[p->hit_by & 3].by_computer != 0) {
            RiderShout(p, 2);
        } else {
            RiderShout(p, 3);
        }
        p->state = 0x17;
        p->state_step = 0;
        p->state_part = 0;
        break;
    case 16:
    case 17:
        if (hit_asked == 17) {
            if (riders[p->hit_by & 3].by_computer != 0) {
                RiderShout(p, 2);
            } else {
                RiderShout(p, 3);
            }
        } else {
            RiderShout(p, 2);
        }
        if (p->is_ghost == 0) {
            HitBurstMakeAtRider(p->number, 0, 3, p->height / 2, 0);
        }
        p->state = 0x18;
        p->state_step = 0;
        p->state_part = 0;
        break;
    case 3:
        riders[p->hit_by & 3].hit_other = 1;
        if (riders[p->hit_by & 3].by_computer != 0) {
            RiderShout(p, 2);
        } else {
            RiderShout(p, 3);
        }
        p->state = 0x19;
        p->state_step = 0;
        p->state_part = 0;
        break;
    case 4:
        RiderShout(p, 2);
        p->state = 0x19;
        p->state_step = 0;
        p->state_part = 0;
        break;
    case 18:
        p->state = 6;
        p->state_step = 0;
        p->state_part = 0;
        if (GroundSprayKind(p->surface)) {
            p->state = 0x1C;
        }
        break;
    case 19:
        p->state = 9;
        p->state_step = 0;
        p->state_part = 0;
        break;
    }
}

/*
 * @routine 800860A0 RiderGroundIsSafe
 * WHAT IT DOES: Says whether a rider can be set down where he is.
 * HOW: Not on the ground kinds 3, 6, 7, 8, 12, 14, 15 and 16.
 * Entry: the rider. Exit: 1 if he can, else 0.
 */
s32 RiderGroundIsSafe(Player *p) {
    s32 ground;

    ground = GroundKind(p->path_piece, p->pos.x, p->pos.z);
    if (ground == 3) {
        return 0;
    }
    if (ground == 6) {
        return 0;
    }
    if (ground == 7) {
        return 0;
    }
    if (ground == 8) {
        return 0;
    }
    if (ground == 12) {
        return 0;
    }
    if (ground == 14) {
        return 0;
    }
    if (ground == 15) {
        return 0;
    }
    if (ground == 16) {
        return 0;
    }
    return 1;
}
