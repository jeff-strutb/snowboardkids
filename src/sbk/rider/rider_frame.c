/* One frame of all the riders once their states have moved them: the ground,
 * the sound of the board, and the pictures on the draw lists. */
#include "sbk.h"

#define FL_QUIET 0x41000      /* no snow is thrown up */

#define SPRAY_LEFT 0x3        /* corners_in_snow: an edge of the board is in the snow */
#define SPRAY_RIGHT 0xC

extern void (*ground_routines[])(Player *);
extern s8 rider_count;         /* how many riders there are */
extern u8 race_paused;         /* the race stands still */
extern s32 scene_signal;        /* the race's flags; 1 while nobody may ride */
extern void *scene_draw_list_4;      /* two of the draw lists */
extern void *scene_draw_list_7;

s32 RandomDraw(void);
void DrawQueueAdd(void *list, void (*draw)(Player *), Player *p);
void SnowTrackMake(Vec3i *a, Vec3i *b, Vec3i *c, Vec3i *d, s32 chance, s32 kind);
void SoundRequestWithPitch(s16 sound, Vec3i *at, s16 volume, s16 priority, f32 pitch, s32 rider);
void RiderShadowDraw(Player *p);
void RiderDraw(Player *p);
void RiderClearDraw(Player *p);
void RiderRumbleStep(Player *p);
void FanStep(Player *p);
void RiderBodyBuild(Player *p);
void RaceFinishCheck(Player *p);
void RiderSettle(Player *p);

/*
 * @routine 80096E3C RidersFinishFrame
 * WHAT IT DOES: Finishes the frame for every rider.
 * HOW: Unless the race stands still each rider is settled on the
 *   ground; then all fans are run; then for each the sound of his board is set (silent when
 *   is_ghost is set), his place is kept for the pictures, with the height
 *   shifted, and his drawing routines are put on the lists. A rider with
 *   is_ghost set has one routine, the others two.
 * Entry: nothing. Exit: nothing.
 */
void RidersFinishFrame(void) {
    s32 i;

    if (race_paused == 0) {
        for (i = 0; i < rider_count; i++) {
            RiderSettle(&riders[i]);
        }
    }
    for (i = 0; i < rider_count; i++) {
        FanStep(&riders[i]);
    }
    for (i = 0; i < rider_count; i++) {
        if (riders[i].is_ghost == 0) {
            SoundRequestWithPitch(riders[i].board_sound, &riders[i].pos, riders[i].board_sound_volume, 0x46, riders[i].board_sound_pitch, i);
        } else {
            SoundRequestWithPitch(riders[i].board_sound, &riders[i].pos, 0, 0x46, riders[i].board_sound_pitch, i);
        }
        riders[i].drawn_pos = riders[i].pos;
        riders[i].drawn_pos.y = riders[i].corner_lift + riders[i].drawn_pos.y - riders[i].height_over_board + 0xA000;
        if (riders[i].is_ghost == 0) {
            DrawQueueAdd(&scene_draw_list_4, RiderDraw, &riders[i]);
            DrawQueueAdd(&scene_draw_list_7, RiderShadowDraw, &riders[i]);
        } else {
            DrawQueueAdd(&scene_draw_list_7, RiderClearDraw, &riders[i]);
        }
    }
}

/*
 * @routine 80097038 RiderSettle
 * WHAT IT DOES: Settles one rider after his state has moved him: what the
 *   ground does to him, the snow his board throws up, the end of the race, his
 *   body and the controller's shaking.
 * HOW: The ground's part comes from ground_routines by the state state. Snow is made at
 *   either edge that corners_in_snow says is in it, unless is_ghost is set.
 *   The random number passes through 64 bits on its way, which changes nothing;
 *   SnowTrackMake does not read it.
 * Entry: the rider. Exit: nothing.
 */
void RiderSettle(Player *p) {
    ground_routines[p->state](p);
    if (!(scene_signal & 1) && !(p->flags & FL_QUIET) && p->is_ghost == 0) {
        if (p->corners_in_snow & SPRAY_LEFT) {
            SnowTrackMake(&p->board_corners[0], &p->board_corners[1], &p->last_board_corners[0], &p->last_board_corners[1], (s64)RandomDraw(), p->surface);
        }
        if (p->corners_in_snow & SPRAY_RIGHT) {
            SnowTrackMake(&p->board_corners[2], &p->board_corners[3], &p->last_board_corners[2], &p->last_board_corners[3], (s64)RandomDraw(), p->surface);
        }
    }
    RaceFinishCheck(p);
    RiderBodyBuild(p);
    RiderRumbleStep(p);
}
