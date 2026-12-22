/* The fan: it hangs behind a rider for four seconds and pushes him on. */
#include "sbk.h"

extern u8 fan_frame_dl[];
extern u8 fan_blades_dl[];

#define FAN_TIME 240
#define FAN_TURN 0x240
#define FULL_SIZE 16
#define SEGMENT 6               /* the word that sets where a segment starts */

enum { FAN_OFF, FAN_GROWING, FAN_RUNNING };

extern s16 course_things_model_block;          /* the file with the fan's shape */
extern s16 course_things_pictures_block;          /* and its pictures */
extern u8 race_paused;           /* not 0 while the race stands still */
extern Gfx *gfx_next;
extern s32 scene_draw_list_3;          /* a list of things to draw */
extern u8 first_view_of_frame;

void *MemoryAddress(s32 file);
void DrawQueueAdd(void *list, void (*draw)(Fan *), void *what);
Mtx *MatrixMake(Xform *from);
void LostFanMake(Player *p);
void TurnX(Xform *out, s16 angle);
void TurnY(Xform *out, s16 angle);
void TurnJoin(Xform *a, Xform *b, Xform *out);
void TurnPoint(Xform *turn, Vec3i *in, Vec3i *out);
void XformJoin(Xform *a, Xform *b, Xform *out);

/*
 * @routine 800837D0 FanDraw
 * WHAT IT DOES: Draws a fan: the frame, then the blades.
 * HOW: The matrices are made once a frame, by the first view that draws it.
 * Entry: the fan. Exit: nothing.
 */
void FanDraw(Fan *fan) {
    s32 unused;

    if (first_view_of_frame != 0) {
        fan->stale = 1;
    }
    if (fan->stale != 0) {
        fan->stale = 0;
        fan->frame_mtx = MatrixMake(&fan->frame);
        fan->blades_mtx = MatrixMake(&fan->blades);
    }
    if (fan->frame_mtx != NULL) {
        gDPPipeSync(gfx_next++);
        gMoveWd(gfx_next++, SEGMENT, 2 * 4, MemoryAddress(course_things_model_block));
        gMoveWd(gfx_next++, SEGMENT, 3 * 4, MemoryAddress(course_things_pictures_block));
        gSPMatrix(gfx_next++, fan->frame_mtx, G_MTX_LOAD | G_MTX_MODELVIEW | G_MTX_NOPUSH);
        gSPDisplayList(gfx_next++, fan_frame_dl);
        gSPMatrix(gfx_next++, fan->blades_mtx, G_MTX_LOAD | G_MTX_MODELVIEW | G_MTX_NOPUSH);
        gSPDisplayList(gfx_next++, fan_blades_dl);
    }
}

/*
 * @routine 8008393C FanStep
 * WHAT IT DOES: Runs a rider's fan: it grows, runs for its time, and goes.
 * HOW: Placed each frame from the rider's body and spun. It ends when fan_time has
 *   counted down, or at once in the states that flags 0x3040 mark. The state is
 *   cleared before LostFanMake is told.
 * Entry: the rider. Exit: nothing.
 */
void FanStep(Player *p) {
    Fan *fan;
    Xform turn;

    fan = &p->fan;
    switch (fan->state) {
    case FAN_OFF:
        break;
    case FAN_GROWING:
        fan->spin += FAN_TURN;
        TurnPoint(&p->part_places[0], &fan->offset, &fan->place);
        fan->place.x += p->part_places[0].x;
        fan->place.y += p->part_places[0].y;
        fan->place.z += p->part_places[0].z;
        TurnY(&turn, fan->angle);
        TurnJoin(&turn, &p->part_places[0], &fan->frame);
        fan->frame.x = fan->place.x;
        fan->frame.y = fan->place.y;
        fan->frame.z = fan->place.z;
        fan->frame.m[0][0] = fan->frame.m[0][0] * fan->size / FULL_SIZE;
        fan->frame.m[0][1] = fan->frame.m[0][1] * fan->size / FULL_SIZE;
        fan->frame.m[0][2] = fan->frame.m[0][2] * fan->size / FULL_SIZE;
        fan->frame.m[1][0] = fan->frame.m[1][0] * fan->size / FULL_SIZE;
        fan->frame.m[1][1] = fan->frame.m[1][1] * fan->size / FULL_SIZE;
        fan->frame.m[1][2] = fan->frame.m[1][2] * fan->size / FULL_SIZE;
        fan->frame.m[2][0] = fan->frame.m[2][0] * fan->size / FULL_SIZE;
        fan->frame.m[2][1] = fan->frame.m[2][1] * fan->size / FULL_SIZE;
        fan->frame.m[2][2] = fan->frame.m[2][2] * fan->size / FULL_SIZE;
        TurnX(&turn, fan->spin);
        turn.x = fan->blade_offset.x;
        turn.y = fan->blade_offset.y;
        turn.z = fan->blade_offset.z;
        XformJoin(&turn, &fan->frame, &fan->blades);
        if (race_paused == 0) {
            fan->size++;
        }
        if (fan->size == FULL_SIZE) {
            fan->state = FAN_RUNNING;
        }
        if (p->is_ghost == 0) {
            DrawQueueAdd(&scene_draw_list_3, FanDraw, fan);
        }
        break;
    case FAN_RUNNING:
        fan->spin += FAN_TURN;
        TurnPoint(&p->part_places[0], &fan->offset, &fan->place);
        fan->place.x += p->part_places[0].x;
        fan->place.y += p->part_places[0].y;
        fan->place.z += p->part_places[0].z;
        TurnY(&turn, fan->angle);
        TurnJoin(&turn, &p->part_places[0], &fan->frame);
        fan->frame.x = fan->place.x;
        fan->frame.y = fan->place.y;
        fan->frame.z = fan->place.z;
        TurnX(&turn, fan->spin);
        turn.x = fan->blade_offset.x;
        turn.y = fan->blade_offset.y;
        turn.z = fan->blade_offset.z;
        XformJoin(&turn, &fan->frame, &fan->blades);
        if (p->flags & 0x3040) {
            p->fan_time = 0;
        }
        if (race_paused == 0 && p->fan_time != 0) {
            p->fan_time--;
        }
        if (p->fan_time == 0) {
            fan->state = FAN_OFF;
            LostFanMake(p);
        } else if (p->is_ghost == 0) {
            DrawQueueAdd(&scene_draw_list_3, FanDraw, fan);
        }
        break;
    }
}

/*
 * @routine 80083CFC FanGive
 * WHAT IT DOES: Gives a rider a fan.
 * HOW: Hangs it on the side away from where he rides, which flag 0x400 tells,
 *   smallest size, for FAN_TIME frames.
 * Entry: the rider. Exit: nothing; fan_side says which side.
 */
void FanGive(Player *p) {
    Fan *fan = &p->fan;

    p->fan_time = FAN_TIME;
    if (p->flags & 0x400) {
        fan->offset.x = 0x300000;
        fan->offset.y = 0;
        fan->offset.z = 0;
        fan->angle = 0;
        p->fan_side = 1;
    } else {
        fan->offset.x = -0x300000;
        fan->offset.y = 0;
        fan->offset.z = 0;
        fan->angle = 0x800;
        p->fan_side = 0;
    }
    fan->spin = 0;
    fan->blade_offset.x = 0xF0000;
    fan->blade_offset.y = 0x230000;
    fan->blade_offset.z = 0;
    fan->size = 1;
    fan->state = FAN_GROWING;
}
