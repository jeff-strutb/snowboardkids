/* A rider who left the course: the screen fades out, he is set down on the
 * track again, and the screen fades back in. */
#include "sbk.h"

#define KEPT_FLAGS 0xFE0C1FFB /* the flags that outlive a change of state */
#define FL_BACKWARD 0x400
#define FL_FADED 0x80000      /* asks for the player's screen to be dark */

#define FADED_OUT 0xFF

/* What covers a player's screen. */
typedef struct ScreenView {
    u8 pad00[8];
    s16 fade;                /* 0 clear, 0xFF dark */
    u8 pad0A[0xA6];
} ScreenView; /* 0xB0 */

extern ScreenView views[];

void LandingSprayMake(s16 player, s16 item);
void CameraSetMode(u16 player, u16 look);
s32 GroundHeight(s32 segment, s32 x, s32 z);
void SegmentCornerGet(s32 segment, s32 *x, s32 *y, s32 *z, s16 *heading);
void RiderMotionStart(Player *p, s32 animation);
s32 RiderMotionOnce(Player *p);
s32 RiderGroundIsSafe(Player *p);
s32 RiderLeanIntoTurn(Player *p, s32 speed, s16 turn);
void RiderPushAndFrictionPlain(Player *p, s32 a, s32 b, s32 c, s32 d);
s16 Sine(s16 angle);
s16 Cosine(s16 angle);

/*
 * @routine 800936D4 RiderPutBackStuck
 * WHAT IT DOES: State 6 of a rider: he is stuck where he may not be, and is
 *   put back on the track behind a fade.
 * HOW: state_part counts the steps: wait 60 frames, less an eighth for each rider
 *   ahead of him; ask for the dark and, once it is there, try the stretch he was on
 *   and the ones before it until one may be stood on; wait for the light. He
 *   drops all the while.
 * Entry: the rider. Exit: nothing; state is 0 at the end.
 */
void RiderPutBackStuck(Player *p) {
    if (p->state_step == 0) {
        p->state_step++;
        p->state_timer = 60;
        p->flags &= KEPT_FLAGS;
        p->flags |= 0x42000;
        p->state_part = 0;
        CameraSetMode(p->number, 4);
        p->stance_height = 0;
        p->put_back_piece = p->path_piece;
        if (p->is_ghost == 0) {
            LandingSprayMake(p->number, p->surface);
        }
        p->state_timer -= p->state_timer * p->place / 8;
        p->rumble_time = 2;
        p->rumble_pattern = 0;
        RiderMotionStart(p, 0x20);
    }
    switch (p->state_part) {
    case 0:
        p->state_timer--;
        if (p->state_timer == 0) {
            p->state_part++;
        }
        if (RiderMotionOnce(p)) {
            RiderMotionStart(p, 0x21);
        }
        break;
    case 1:
        if (RiderMotionOnce(p)) {
            RiderMotionStart(p, 0x21);
        }
        p->flags |= FL_FADED;
        if (views[p->number].fade == FADED_OUT) {
            p->state_part++;
            p->rise_limit = 0;
            p->path_piece = p->put_back_piece;
            while (1) {
                SegmentCornerGet(p->path_piece, &p->pos.x, &p->pos.y, &p->pos.z, &p->heading);
                if (RiderGroundIsSafe(p)) {
                    break;
                }
                p->path_piece--;
            }
            p->pos.y = GroundHeight(p->path_piece, p->pos.x, p->pos.z);
            p->last_pos = p->pos;
            p->speed.x = 0;
            p->speed.y = 0;
            p->speed.z = 0;
            p->flags &= ~FL_BACKWARD;
            p->board_roll = 0;
            RiderLeanIntoTurn(p, 0, 0);
            RiderMotionStart(p, 1);
            RiderMotionOnce(p);
            CameraSetMode(p->number, 1);
            p->stance_height = 0x40000;
        }
        break;
    case 2:
        p->flags &= ~FL_FADED;
        if (views[p->number].fade == 0) {
            p->state = 0;
            p->state_step = 0;
            p->state_part = 0;
            p->flags = 0;
        }
        RiderMotionOnce(p);
        break;
    }
    p->speed.y -= p->gravity;
    p->pos.y += p->speed.y;
}

/*
 * @routine 800939E0 RiderPutBackFallen
 * WHAT IT DOES: State 0x1C of a rider: he falls down off the course and is
 *   put back on the track behind a fade.
 * HOW: state_step counts the steps: the fall, sliding out, lying for 60 frames
 *   less an eighth for each rider ahead of him, the dark and the search as in
 *   RiderPutBackStuck, and the light.
 * Entry: the rider. Exit: nothing; state is 0 at the end.
 */
void RiderPutBackFallen(Player *p) {
    s32 frames;

    p->speed.y -= p->gravity;
    p->pos.y += p->speed.y;
    switch (p->state_step) {
    case 0:
        p->state_step++;
        p->flags &= KEPT_FLAGS;
        p->flags |= 0x42000;
        RiderMotionStart(p, 0xE);
        RiderMotionOnce(p);
        p->state_value = p->path_piece + 2;
        CameraSetMode(p->number, 4);
        p->stance_height = 0;
        if (p->is_ghost == 0) {
            LandingSprayMake(p->number, p->surface);
        }
        p->put_back_piece = p->path_piece;
        p->rumble_time = 2;
        p->rumble_pattern = 0;
    case 1:
        if (RiderMotionOnce(p)) {
            p->state_step++;
            RiderMotionStart(p, 0xF);
        }
        RiderLeanIntoTurn(p, p->speed_along, 0);
        p->speed_limit = 0x20000;
        RiderPushAndFrictionPlain(p, 0, 0x2000, 0x2000, 0x2000);
        p->pos.x += p->speed.x;
        p->pos.y += p->speed.y;
        p->pos.z += p->speed.z;
        break;
    case 2:
        if (RiderMotionOnce(p)) {
            p->state_step++;
            frames = 60;
            p->state_timer = frames - p->place * frames / 8;
            RiderMotionStart(p, 0x20);
        }
        RiderLeanIntoTurn(p, p->speed_along, 0);
        p->speed_limit = 0x20000;
        RiderPushAndFrictionPlain(p, 0, 0x2000, 0x2000, 0x2000);
        p->pos.x += p->speed.x;
        p->pos.y += p->speed.y;
        p->pos.z += p->speed.z;
        break;
    case 3:
        p->state_timer--;
        if (RiderMotionOnce(p)) {
            RiderMotionStart(p, 0x21);
        }
        if (p->state_timer == 0) {
            p->state_step++;
        }
        break;
    case 4:
        if (RiderMotionOnce(p)) {
            RiderMotionStart(p, 0x21);
        }
        p->flags |= FL_FADED;
        if (views[p->number].fade == FADED_OUT) {
            p->state_step++;
            p->path_piece = p->put_back_piece;
            while (1) {
                SegmentCornerGet(p->path_piece, &p->pos.x, &p->pos.y, &p->pos.z, &p->heading);
                if (RiderGroundIsSafe(p)) {
                    break;
                }
                p->path_piece--;
            }
            p->pos.y = GroundHeight(p->path_piece, p->pos.x, p->pos.z);
            p->last_pos = p->pos;
            p->speed.x = 0;
            p->speed.y = 0;
            p->speed.z = 0;
            p->flags &= ~FL_BACKWARD;
            p->board_roll = 0;
            RiderLeanIntoTurn(p, 0, 0);
            RiderMotionStart(p, 1);
            RiderMotionOnce(p);
            CameraSetMode(p->number, 1);
            p->stance_height = 0x40000;
        }
        break;
    case 5:
        p->flags &= ~FL_FADED;
        if (views[p->number].fade == 0) {
            p->state = 0;
            p->state_step = 0;
            p->state_part = 0;
            RiderMotionOnce(p);
            p->flags = 0;
        }
        break;
    }
}

/*
 * @routine 80093E0C RiderPutBackAhead
 * WHAT IT DOES: State 9 of a rider: as RiderPutBackFallen, but he is set down two
 *   stretches further on than he fell, a little way from its middle.
 * HOW: The place comes from the stretch in state_value without a search; the height
 *   is still read with the old stretch in path_piece. Then he is moved 0x240000
 *   against his heading.
 * Entry: the rider. Exit: nothing; state is 0 at the end.
 */
void RiderPutBackAhead(Player *p) {
    s16 sine;
    s16 cosine;
    s32 frames;

    p->speed.y -= p->gravity;
    p->pos.y += p->speed.y;
    switch (p->state_step) {
    case 0:
        p->state_step++;
        p->flags &= KEPT_FLAGS;
        p->flags |= 0x42000;
        RiderMotionStart(p, 0xE);
        RiderMotionOnce(p);
        p->state_value = p->path_piece + 2;
        CameraSetMode(p->number, 4);
        p->stance_height = 0;
        if (p->is_ghost == 0) {
            LandingSprayMake(p->number, p->surface);
        }
        p->put_back_piece = p->path_piece;
        p->rumble_time = 2;
        p->rumble_pattern = 0;
    case 1:
        if (RiderMotionOnce(p)) {
            p->state_step++;
            RiderMotionStart(p, 0xF);
        }
        RiderLeanIntoTurn(p, p->speed_along, 0);
        p->speed_limit = 0x20000;
        RiderPushAndFrictionPlain(p, 0, 0x2000, 0x2000, 0x2000);
        p->pos.x += p->speed.x;
        p->pos.y += p->speed.y;
        p->pos.z += p->speed.z;
        break;
    case 2:
        if (RiderMotionOnce(p)) {
            p->state_step++;
            frames = 60;
            p->state_timer = frames - p->place * frames / 8;
            RiderMotionStart(p, 0x20);
        }
        RiderLeanIntoTurn(p, p->speed_along, 0);
        p->speed_limit = 0x20000;
        RiderPushAndFrictionPlain(p, 0, 0x2000, 0x2000, 0x2000);
        p->pos.x += p->speed.x;
        p->pos.y += p->speed.y;
        p->pos.z += p->speed.z;
        break;
    case 3:
        if (RiderMotionOnce(p)) {
            RiderMotionStart(p, 0x21);
        }
        p->state_timer--;
        if (p->state_timer == 0) {
            p->state_step++;
        }
        break;
    case 4:
        if (RiderMotionOnce(p)) {
            RiderMotionStart(p, 0x21);
        }
        p->flags |= FL_FADED;
        if (views[p->number].fade == FADED_OUT) {
            p->state_step++;
            p->path_piece = p->put_back_piece;
            SegmentCornerGet(p->state_value, &p->pos.x, &p->pos.y, &p->pos.z, &p->heading);
            p->pos.y = GroundHeight(p->path_piece, p->pos.x, p->pos.z);
            sine = Sine(p->heading);
            cosine = Cosine(p->heading);
            p->pos.x += (s64)sine * -0x240000 / 4096;
            p->pos.z += (s64)cosine * -0x240000 / 4096;
            p->last_pos = p->pos;
            p->speed.x = 0;
            p->speed.y = 0;
            p->speed.z = 0;
            p->rise_limit = 0;
            p->flags &= ~FL_BACKWARD;
            p->board_roll = 0;
            RiderLeanIntoTurn(p, 0, 0);
            RiderMotionStart(p, 1);
            RiderMotionOnce(p);
            CameraSetMode(p->number, 1);
            p->stance_height = 0x40000;
        }
        break;
    case 5:
        p->flags &= ~FL_FADED;
        if (views[p->number].fade == 0) {
            p->state = 0;
            p->state_step = 0;
            p->state_part = 0;
            RiderMotionOnce(p);
            p->flags = 0;
        }
        break;
    }
}
