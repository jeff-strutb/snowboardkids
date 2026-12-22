/* Using what a rider has got: his weapon (weapon, weapon_shots shots left) and his item
 * (item). A player does it with a button; for the others it is drawn by lot how
 * long they wait and whether they do it, by a table with rows from bold to shy. */
#include "sbk2.h"

typedef struct Race {
    /* 0x00 */ u8 pad00[0x10];
    /* 0x10 */ Player *riders;
    /* 0x14 */ u8 pad14[0x4A];
    /* 0x5E */ u8 rider_count;
    /* 0x5F */ u8 pad5F[5];
    /* 0x64 */ u8 order[8]; /* the riders, first to last */
} Race;

/* How one who is not a player uses one thing. */
typedef struct UseOdds {
    u8 chance; /* of 256, when the time has come */
    u8 wait;   /* frames between two tries; in the first entry how much of it chance takes away for weapons */
    u8 extra;  /* a second chance, for some; in the first entry as wait, for items */
    u8 pad;
} UseOdds;

enum { FIRST_ITEM_ODDS = 6 };

/* the items */
enum {
    ITEM_ON_ALL = 1, ITEM_ON_ONE, ITEM_THREE, ITEM_SLOW_GLIDE, ITEM_JET,
    ITEM_UNSEEN, ITEM_7, ITEM_ON_LEADER, ITEM_FALL_ON_ALL, ITEM_TEN
};

#define WAIT_START 0x100
#define IN_REACH 0x5000000
#define WHOLE_TURN 0x2000
#define BUTTON_WEAPON 0x2000
#define BUTTON_ITEM 0x4000

extern UseOdds use_odds[][17];

u8 RandomNext(void);
s32 TaskRoom(s32 kind);
s16 DirectionOfLine(s32 x, s32 z);
s32 LengthFlat(s32 x, s32 z);
s32 FallingWeightMake(Player *from, Player *to, s16 delay);
s32 HauntingGhostSend(Player *from, Player *to, s16 delay);
s32 CoinThiefSend(Player *from, Player *to, s16 delay);
s32 WornFanMake(Player *p);
s32 WornRocketMake(Player *p);
s32 WornModelMake(Player *p);
s32 LaidRockMake(Player *p);
s32 WeaponShotThrow(s32 weapon, s32 rider, s32 way);
void SoundAt(Vec3i *at, s32 sound);
void VoiceFastHelper(Player *p);
s32 ItemWantsToFire(Player *p);
s32 ItemWantsToUse(Player *p);

/*
 * @routine 80058BB0 ItemGiveFastHelper
 * WHAT IT DOES: Gives a rider the fast one of the two helpers on his back.
 * HOW: back_helper says which he has: 3 or 4, by his flag 2. It lasts 90 frames.
 * Entry: the rider. Exit: 1 when he got it, 0 when he has one or there is no room.
 */
s32 ItemGiveFastHelper(Player *p) {
    if (p->back_helper == 0) {
        if (WornRocketMake(p) != 0) {
            if (p->rider_flags & 2) {
                p->back_helper = 4;
            } else {
                p->back_helper = 3;
            }
            p->helper_time = 90;
            return 1;
        }
    }
    return 0;
}

/*
 * @routine 80058C10 ItemGiveLongHelper
 * WHAT IT DOES: Gives a rider the helper of item 10.
 * HOW: It lasts 300 frames.
 * Entry: the rider. Exit: 1 when he got it, 0 when he has it or there is no room.
 */
s32 ItemGiveLongHelper(Player *p) {
    if (p->long_helper == 0) {
        if (WornModelMake(p) != 0) {
            p->long_helper = 1;
            p->long_helper_time = 300;
            return 1;
        }
    }
    return 0;
}

/*
 * @routine 80058C64 ItemGiveSlowHelper
 * WHAT IT DOES: Gives a rider the slow one of the two helpers on his back.
 * HOW: back_helper says which he has: 1 or 2, by his flag 2. It lasts 180 frames.
 * Entry: the rider. Exit: 1 when he got it, 0 when he has one or there is no room.
 */
s32 ItemGiveSlowHelper(Player *p) {
    if (p->back_helper == 0) {
        if (WornFanMake(p) != 0) {
            if (p->rider_flags & 2) {
                p->back_helper = 2;
            } else {
                p->back_helper = 1;
            }
            p->helper_time = 180;
            return 1;
        }
    }
    return 0;
}

/*
 * @routine 80058CC4 ItemMakeUnseen
 * WHAT IT DOES: Makes a rider unseen.
 * HOW: For 150 frames, with a sound.
 * Entry: the rider. Exit: 1 when he is now, 0 when he was already.
 */
s32 ItemMakeUnseen(Player *p) {
    if (p->unseen_time == 0) {
        p->unseen_time = 150;
        SoundAt((Vec3i *)&p->place_x, 0x48);
        return 1;
    }
    return 0;
}

/*
 * @routine 80058CFC ItemUseUpdate
 * WHAT IT DOES: Has a rider use his weapon and his item, when he wants to.
 * HOW: Fires a shot and counts it off. Then does what the item does: some go to all the others, one after the other; some to one, by lot or by the order they ride in; with nobody else to go to they go to himself. The item is only used up when it could be done. Last, boards and riders that have a helper by nature get it again.
 * Entry: the rider. Exit: nothing.
 */
void ItemUseUpdate(Player *p) {
    s32 others[2];
    Race *race;
    Player *target;
    s32 i;
    s32 slot;
    s32 n;

    race = SceneMemory();
    n = ItemWantsToFire(p);
    if (n >= 0 && WeaponShotThrow(p->weapon - 1, p->rider_number, n) != 0) {
        if (--p->weapon_shots == 0) {
            p->weapon = 0;
        }
    }
    if (ItemWantsToUse(p) != 0) {
        switch (p->item) {
        case ITEM_ON_ALL:
            n = race->rider_count - 1;
            if (n != 0) {
                if (TaskRoom(0) < n) {
                    break;
                }
                slot = 0;
                for (i = 0; i < race->rider_count; i++) {
                    if (p->rider_number != race->riders[i].rider_number) {
                        FallingWeightMake(p, &race->riders[i], slot);
                        slot += 4;
                    }
                }
            } else if (FallingWeightMake(p, p, 0) == 0) {
                break;
            }
            p->item = 0;
            SoundAt((Vec3i *)&p->place_x, 0x18);
            break;
        case ITEM_ON_ONE:
            target = p;
            if (RandomNext() != 0) {
                for (n = 0; n < race->rider_count; n++) {
                    if (race->riders[race->order[n]].rider_number != p->rider_number) {
                        target = &race->riders[race->order[n]];
                        if (target->goal_place == 0) {
                            break;
                        }
                    }
                }
            }
            if (HauntingGhostSend(p, target, 0) != 0) {
                p->item = 0;
            }
            break;
        case ITEM_THREE:
            RandomNext();
            if (TaskRoom(0) < 3) {
                break;
            }
            switch (race->rider_count) {
            case 1:
                for (i = 0; i < 3; i++) {
                    HauntingGhostSend(p, p, i * 8);
                }
                break;
            case 2:
                for (i = 0; i < race->rider_count; i++) {
                    if (p->rider_number != race->riders[i].rider_number) {
                        for (slot = 0; slot < 3; slot++) {
                            HauntingGhostSend(p, &race->riders[i], slot * 8);
                        }
                        break;
                    }
                }
                break;
            case 3:
                slot = 0;
                for (i = 0; i < race->rider_count; i++) {
                    if (p->rider_number != race->riders[race->order[i]].rider_number) {
                        others[slot] = race->order[i];
                        slot++;
                    }
                }
                HauntingGhostSend(p, &race->riders[others[0]], 0);
                HauntingGhostSend(p, &race->riders[others[0]], 8);
                HauntingGhostSend(p, &race->riders[others[1]], 16);
                break;
            case 4:
                slot = 0;
                for (i = 0; i < race->rider_count; i++) {
                    if (p->rider_number != race->riders[i].rider_number) {
                        HauntingGhostSend(p, &race->riders[i], slot);
                        slot += 8;
                    }
                }
                break;
            }
            p->item = 0;
            break;
        case ITEM_SLOW_GLIDE:
            if (ItemGiveSlowHelper(p) != 0) {
                p->item = 0;
            }
            if (p->back_helper == 0 && WornFanMake(p) != 0) {
                if (!(p->rider_flags & 2)) {
                    p->back_helper = 1;
                } else {
                    p->back_helper = 2;
                }
                p->helper_time = 180;
                p->item = 0;
            }
            break;
        case ITEM_JET:
            if (ItemGiveFastHelper(p) != 0) {
                p->item = 0;
                VoiceFastHelper(p);
            }
            break;
        case ITEM_UNSEEN:
            if (ItemMakeUnseen(p) != 0) {
                p->item = 0;
            }
            break;
        case ITEM_7:
            if (LaidRockMake(p) != 0) {
                p->item = 0;
            }
            break;
        case ITEM_ON_LEADER:
            target = p;
            n = RandomNext();
            i = (n == 0);
            if (n == 1) {
                i = 2;
            }
            if (i >= race->rider_count) {
                i = race->rider_count - 1;
            }
            slot = 0;
            for (n = 0; n < race->rider_count; n++) {
                if (race->riders[race->order[n]].rider_number != p->rider_number) {
                    target = &race->riders[race->order[n]];
                    if (slot >= i && target->goal_place == 0) {
                        break;
                    }
                    slot++;
                }
            }
            if (CoinThiefSend(p, target, 0) != 0) {
                p->item = 0;
            }
            break;
        case ITEM_FALL_ON_ALL:
            n = race->rider_count - 1;
            if (n != 0) {
                if (TaskRoom(0) < n) {
                    break;
                }
                slot = 0;
                for (i = 0; i < race->rider_count; i++) {
                    if (p->rider_number != race->riders[i].rider_number) {
                        CoinThiefSend(p, &race->riders[i], slot);
                        slot += 16;
                    }
                }
            } else if (CoinThiefSend(p, p, 0) == 0) {
                break;
            }
            p->item = 0;
            break;
        case ITEM_TEN:
            if (ItemGiveLongHelper(p) != 0) {
                p->item = 0;
            }
            break;
        }
    }
    if (p->ground_kind == 3) {
        ItemGiveFastHelper(p);
    }
    if (!(p->rider_flags & 0x80000)) {
        switch (p->board) {
        case 17:
            ItemGiveFastHelper(p);
            ItemGiveLongHelper(p);
            break;
        case 16:
            ItemGiveSlowHelper(p);
            break;
        case 15:
            ItemMakeUnseen(p);
            break;
        }
    }
}

/*
 * @routine 80059394 ItemWantsToFire
 * WHAT IT DOES: Tells whether a rider fires his weapon now, and which way.
 * HOW: A player: with the button, backward when the stick is pulled down and held in the middle (stick_across 0 and stick_along -7). The others: when their wait is over they look for one before them, or behind them with weapon 5, and then fire by lot; a person (by_computer 0) is then fired at, one the computer plays only by a further lot and when no person is ahead. Weapons 3 and 5 are not used on one who is too near.
 * Entry: the rider. Exit: 0 forward, 1 backward, -1 not now.
 */
s32 ItemWantsToFire(Player *p) {
    Vec3i to;
    Race *race;
    Player *target;
    Player *other;
    s16 way;
    s16 turn;
    s32 distance;
    s32 nearest;
    s32 i;

    target = NULL;
    race = SceneMemory();
    way = 0;
    if (p->is_computer == 0) {
        if (p->weapon_shots != 0 && (p->buttons_pressed & BUTTON_WEAPON)) {
            return p->stick_across == 0 && p->stick_along == -7;
        }
        return -1;
    }
    if (p->weapon_shots == 0) {
        p->weapon_wait = WAIT_START;
        return -1;
    }
    if (p->weapon_wait > use_odds[p->use_odds_row][p->weapon].wait) {
        p->weapon_wait = use_odds[p->use_odds_row][p->weapon].wait;
        p->weapon_wait -= RandomNext() * use_odds[p->use_odds_row][0].wait / 255;
    }
    if (p->weapon_wait <= 0) {
        nearest = IN_REACH;
        for (i = 0; i < race->rider_count; i++) {
            other = &race->riders[i];
            if (other->rider_number != p->rider_number) {
                to.x = other->place_x - p->place_x;
                to.z = other->place_z - p->place_z;
                turn = (DirectionOfLine(-to.x, -to.z) - p->turn) & (WHOLE_TURN - 1);
                if (turn < 0x200 || turn > 0x1E00) {
                    if (to.x < IN_REACH && to.x > -IN_REACH && to.z < IN_REACH && to.z > -IN_REACH) {
                        distance = LengthFlat(to.x, to.z);
                        if ((p->weapon == 3 || p->weapon == 5) && distance < 0xA00000) {
                            distance = IN_REACH;
                        }
                        if (distance < nearest) {
                            target = other;
                            way = 0;
                        }
                    }
                } else if (p->weapon == 5) {
                    if (turn > 0xE00 && turn < 0x1200 && to.x < IN_REACH && to.x > -IN_REACH && to.z < IN_REACH && to.z > -IN_REACH) {
                        if (LengthFlat(to.x, to.z) < nearest) {
                            target = other;
                            way = 1;
                        }
                    }
                }
            }
        }
        p->weapon_wait = use_odds[p->use_odds_row][p->weapon].wait;
        p->weapon_wait -= RandomNext() * use_odds[p->use_odds_row][0].wait / 255;
        if (target != NULL) {
            if (RandomNext() < use_odds[p->use_odds_row][p->weapon].chance) {
                if (target->by_computer == 0) {
                    return way;
                }
                if (RandomNext() < use_odds[p->use_odds_row][p->weapon].extra) {
                    for (i = p->rank; i >= 0; i--) {
                        if (race->riders[race->order[i]].by_computer == 0) {
                            break;
                        }
                    }
                    if (i < 0) {
                        return way;
                    }
                }
            }
        }
    } else {
        p->weapon_wait--;
    }
    return -1;
}

/*
 * @routine 800597C0 ItemWantsToUse
 * WHAT IT DOES: Tells whether a rider uses his item now.
 * HOW: A player: with the button. The others: when their wait is over, by lot; items that go to others not while flag 0x100 of the leader is set, being unseen when warnings says something is after him, and item 7 not from the fourth place.
 * Entry: the rider. Exit: 1 now, 0 not now.
 */
s32 ItemWantsToUse(Player *p) {
    Race *race;

    race = SceneMemory();
    if (p->is_computer == 0) {
        if (p->item != 0 && (p->buttons_pressed & BUTTON_ITEM)) {
            return 1;
        }
    } else if (p->item != 0) {
        if (p->item_wait > use_odds[p->use_odds_row][p->item + FIRST_ITEM_ODDS].wait) {
            p->item_wait = use_odds[p->use_odds_row][p->item + FIRST_ITEM_ODDS].wait;
            p->item_wait -= RandomNext() * use_odds[p->use_odds_row][0].extra / 255;
        }
        if (p->item_wait <= 0) {
            p->item_wait = use_odds[p->use_odds_row][p->item + FIRST_ITEM_ODDS].wait;
            p->item_wait -= RandomNext() * use_odds[p->use_odds_row][0].extra / 255;
            switch (p->item) {
            case ITEM_ON_ALL:
            case ITEM_ON_ONE:
            case ITEM_THREE:
                if (!(race->riders[race->order[0]].rider_flags & 0x100) && RandomNext() < use_odds[p->use_odds_row][p->item + FIRST_ITEM_ODDS].chance) {
                    return 1;
                }
                break;
            case ITEM_UNSEEN:
                if (p->warnings != 0) {
                    if (RandomNext() < use_odds[p->use_odds_row][p->item + FIRST_ITEM_ODDS].extra) {
                        return 1;
                    }
                } else {
                    if (RandomNext() < use_odds[p->use_odds_row][p->item + FIRST_ITEM_ODDS].chance) {
                        return 1;
                    }
                }
                break;
            case ITEM_7:
                if (p->rank < 3 && RandomNext() < use_odds[p->use_odds_row][p->item + FIRST_ITEM_ODDS].chance) {
                    return 1;
                }
                break;
            case ITEM_SLOW_GLIDE:
            case ITEM_JET:
            case ITEM_ON_LEADER:
            case ITEM_FALL_ON_ALL:
            case ITEM_TEN:
                if (RandomNext() < use_odds[p->use_odds_row][p->item + FIRST_ITEM_ODDS].chance) {
                    return 1;
                }
                break;
            }
        } else {
            p->item_wait--;
        }
    } else {
        p->item_wait = WAIT_START;
    }
    return 0;
}
