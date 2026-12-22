/* Using what a rider carries: Z fires his shots, B uses his item. */
#include "sbk.h"

#define PAD_Z 0x2000
#define PAD_B 0x4000
#define REACH 0x6000000         /* a computer rider fires at a player nearer than this */
#define FIRE_AGAIN 10           /* frames between a computer rider's chances */

s32 RandomDraw(void);
s32 DirectionOfLine(s32 dx, s32 dz);
void ShotPlainInit(Object *o);
void ShotIceInit(Object *o);
void ShotSnowmanInit(Object *o);
void ShotBombInit(Object *o);
void ShotParachuteInit(Object *o);
void RockInit(Object *o);
void TargetShotInit(Object *o);
void MuzzleFlashInit(Object *o);
void GhostMake(s16 rider);
void PanMakeAll(s16 rider);
void RatFaceInit(Object *o);
Object *ObjectMakeRawWithArg(void (*update)(Object *), u16 pool, s32 priority, s32 arg);
void SoundRequestOnce(s16 sound, Vec3i *at, s16 loud, s16 pitch);
void FanGive(Player *p);

/*
 * @routine 800849E0 RiderShotFire
 * WHAT IT DOES: Lets a rider fire: the shot he carries, and the thing shots_left
 *   counts, whichever he has.
 * HOW: A player presses Z. A computer rider tries every ten frames, by the odds
 *   in his record, and only fires with a player before him within reach; then
 *   he waits a good while (the count is set to 194, which a signed byte holds
 *   as -62, and runs round). Each shot is an object in its rider's own pool.
 * Entry: the rider. Exit: nothing.
 */
void RiderShotFire(Player *p) {
    s32 fire;
    s32 i;
    s32 dx;
    s32 dz;
    s16 way;

    fire = 0;
    if (p->by_computer == 0) {
        if (p->pad_pressed & PAD_Z) {
            fire = 1;
        }
    } else {
        if (p->shot_wait == 0) {
            p->shot_wait = FIRE_AGAIN;
            if (p->shot_odds >= RandomDraw()) {
                fire = 1;
            }
        } else {
            p->shot_wait--;
        }
        if (fire != 0 && p->shot_count != 0) {
            fire = 0;
            for (i = 0; i < 4; i++) {
                if (riders[i].by_computer == 0) {
                    dx = riders[i].pos.x - p->pos.x;
                    dz = riders[i].pos.z - p->pos.z;
                    if (dx < REACH && dx > -REACH && dz < REACH && dz > -REACH) {
                        way = DirectionOfLine(dx, dz) & 0xFFF;
                        way = (way - p->heading) & 0xFFF;
                        if (way > 0xE00 || way < 0x200) {
                            fire = 1;
                            p->shot_wait = -62;
                        }
                    }
                }
            }
        }
    }
    if (fire != 0) {
        if (p->shot_count != 0) {
            if (p->shot == 1 && ObjectMakeRawWithArg(ShotPlainInit, p->number + 1, 60, p->number) != NULL) {
                ObjectMakeRawWithArg(MuzzleFlashInit, 5, 4, p->number);
                p->shot_count--;
            }
            if (p->shot == 2 && ObjectMakeRawWithArg(ShotParachuteInit, p->number + 1, 60, p->number) != NULL) {
                ObjectMakeRawWithArg(MuzzleFlashInit, 5, 4, p->number);
                p->shot_count--;
            }
            if (p->shot == 3 && ObjectMakeRawWithArg(ShotIceInit, p->number + 1, 60, p->number) != NULL) {
                ObjectMakeRawWithArg(MuzzleFlashInit, 5, 4, p->number);
                p->shot_count--;
            }
            if (p->shot == 4 && ObjectMakeRawWithArg(ShotSnowmanInit, p->number + 1, 60, p->number) != NULL) {
                ObjectMakeRawWithArg(MuzzleFlashInit, 5, 4, p->number);
                p->shot_count--;
            }
            if (p->shot == 5 && ObjectMakeRawWithArg(ShotBombInit, p->number + 1, 60, p->number) != NULL) {
                ObjectMakeRawWithArg(MuzzleFlashInit, 5, 4, p->number);
                p->shot_count--;
            }
            if (p->shot_count == 0) {
                p->shot = 0;
            }
        }
        if (p->shots_left != 0 && ObjectMakeRawWithArg(TargetShotInit, p->number + 1, 60, p->number) != NULL) {
            ObjectMakeRawWithArg(MuzzleFlashInit, 5, 4, p->number);
            p->shots_left--;
        }
    }
}

/*
 * @routine 80084D74 RiderItemUse
 * WHAT IT DOES: Lets a rider use his item.
 * HOW: A player presses B. A computer rider tries every ten frames, by the odds
 *   in his record; item 6 he uses only when attack_coming tells him to. The fan waits
 *   while another turns; item 6 waits for flicker_timer to run out.
 * Entry: the rider. Exit: nothing.
 */
void RiderItemUse(Player *p) {
    s32 use;

    use = 0;
    if (p->by_computer == 0) {
        if (p->pad_pressed & PAD_B) {
            use = 1;
        }
    } else {
        if (p->item_wait == 0) {
            if (p->item_odds >= RandomDraw()) {
                use = 1;
            }
            p->item_wait = FIRE_AGAIN;
        } else {
            p->item_wait--;
        }
        if (p->item == 6) {
            if (p->attack_coming != 0) {
                use = 1;
            } else {
                use = 0;
            }
        }
    }
    if (use != 0 && p->item != 0) {
        if (p->item == 1 && p->fan_time == 0) {
            FanGive(p);
            p->item = 0;
        }
        if (p->item == 2) {
            GhostMake(p->number);
            p->item = 0;
        }
        if (p->item == 3) {
            PanMakeAll(p->number);
            p->item = 0;
        }
        if (p->item == 4) {
            ObjectMakeRawWithArg(RockInit, 0, 60, p->number);
            p->item = 0;
        }
        if (p->item == 5) {
            if (p->by_computer == 0) {
                ObjectMakeRawWithArg(RatFaceInit, 0, 3, p->number);
            }
            p->item = 0;
        }
        if (p->item == 6 && p->flicker_timer == 0) {
            p->flicker_timer = 180;
            p->item = 0;
            SoundRequestOnce(0x10, &p->pos, 127, 50);
        }
    }
}
