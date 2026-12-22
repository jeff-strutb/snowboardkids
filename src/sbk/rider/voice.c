/* What a rider earns, shouts, and the point over its board. */
#include "sbk.h"

#define MONEY_LIMIT 100000
#define VOICE_VOLUME 0x7F
#define VOICE_PRIORITY 0x5A

extern s16 voice_trick_sounds[12];        /* sounds: two for each character */
extern s16 voice_big_trick_sounds[12];
extern s16 voice_hurt_sounds[12];
extern s16 voice_slide_sounds[6];         /* sounds: a character */
extern s16 voice_hit_other_sounds[6];
extern s16 voice_goal_sounds[6];
extern s16 voice_landed_sounds[6];

s32 RandomDraw(void);
void SoundRequestForRider(s16 sound, Vec3i *place, s16 volume, s16 priority, s32 rider, s32 flags);
void TurnXY(Xform *m, s16 x, s16 y);
void TurnPoint(Xform *m, Vec3i *in, Vec3i *out);

/*
 * @routine 8008BB5C RiderEarnMoney
 * WHAT IT DOES: Pays a rider.
 * HOW: Adds to both purses and stops each at 99999. A rider out of play gets nothing.
 * Entry: the rider, how much. Exit: coins, coins_earned.
 */
void RiderEarnMoney(Player *p, s32 amount) {
    if (p->takes_part != 0) {
        p->coins += amount;
        if (p->coins >= MONEY_LIMIT) {
            p->coins = MONEY_LIMIT - 1;
        }
        p->coins_earned += amount;
        if (p->coins_earned >= MONEY_LIMIT) {
            p->coins_earned = MONEY_LIMIT - 1;
        }
    }
}

/*
 * @routine 8008BBB8 RiderShout
 * WHAT IT DOES: Makes a rider shout, in its character's voice.
 * HOW: The first four kinds pick one of the character's two sounds by chance, the
 *   others have one each. Kind 3 is kind 2 with another last argument. A rider
 *   whose is_ghost is set stays silent.
 * Entry: the rider, the kind of shout, 0 to 7. Exit: nothing.
 */
void RiderShout(Player *p, s16 kind) {
    if (p->is_ghost == 0) {
        switch (kind) {
        case 0:
            SoundRequestForRider(voice_trick_sounds[(RandomDraw() & 1) + p->character * 2], &p->pos, VOICE_VOLUME, VOICE_PRIORITY, p->number, 0);
            break;
        case 1:
            SoundRequestForRider(voice_big_trick_sounds[(RandomDraw() & 1) + p->character * 2], &p->pos, VOICE_VOLUME, VOICE_PRIORITY, p->number, 0);
            break;
        case 2:
            SoundRequestForRider(voice_hurt_sounds[(RandomDraw() & 1) + p->character * 2], &p->pos, VOICE_VOLUME, VOICE_PRIORITY, p->number, 0);
            break;
        case 3:
            SoundRequestForRider(voice_hurt_sounds[(RandomDraw() & 1) + p->character * 2], &p->pos, VOICE_VOLUME, VOICE_PRIORITY, p->number, 0x60);
            break;
        case 4:
            SoundRequestForRider(voice_slide_sounds[p->character], &p->pos, VOICE_VOLUME, VOICE_PRIORITY, p->number, 0);
            break;
        case 5:
            SoundRequestForRider(voice_hit_other_sounds[p->character], &p->pos, VOICE_VOLUME, VOICE_PRIORITY, p->number, 0);
            break;
        case 6:
            SoundRequestForRider(voice_goal_sounds[p->character], &p->pos, VOICE_VOLUME, VOICE_PRIORITY, p->number, 0);
            break;
        case 7:
            SoundRequestForRider(voice_landed_sounds[p->character], &p->pos, VOICE_VOLUME, VOICE_PRIORITY, p->number, 0);
            break;
        }
    }
}

/*
 * @routine 8008BE1C RiderFindPointAbove
 * WHAT IT DOES: Finds the point over the board, 0xC0000 up along the rider.
 * HOW: Turns the straight-up offset by the rider's pitch and heading and adds its place.
 * Entry: the rider. Exit: above is the point.
 */
void RiderFindPointAbove(Player *p) {
    Xform turn;
    Vec3i up;
    Vec3i offset;

    TurnXY(&turn, p->pitch, p->heading);
    up.x = 0;
    up.y = 0xC0000;
    up.z = 0;
    TurnPoint(&turn, &up, &offset);
    p->above.x = p->pos.x + offset.x;
    p->above.y = p->pos.y + offset.y;
    p->above.z = p->pos.z + offset.z;
}
