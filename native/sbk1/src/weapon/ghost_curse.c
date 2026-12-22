/* The ghost a rider sets on another: it rises over his head, and when it has
 * faded away it goes over to somebody in front and holds him back. */
#include "sbk.h"

#define EFFECT_IMAGES 28 /* in the list of loaded files */

extern u8 race_paused;                     /* the race stands still */
extern s16 frame_counter;                    /* counts ticks */
extern s8 rider_count;                     /* riders in the race */
extern u8 race_order[4];                  /* the riders in order of place */

/*
 * @routine 8005ECA8 GhostLeave
 * WHAT IT DOES: Fades the ghost away over its first rider, then puts it on one
 *   in front.
 * HOW: Stays over the rider's head, waits, shrinks and fades. Gone, it draws a
 *   random byte. 0 leaves it with the same rider; else it asks fourth, third,
 *   second and first place in turn and goes to the last that will do: somebody
 *   else, with flags bit 0x40 clear, and a byte of at least 1, 2, 3 and 4. The
 *   bit is not looked at for the fourth, and when nobody will do rider 0 has it.
 * Entry: the ghost. Exit: ghost_count of the rider it went to is one higher.
 */
void GhostLeave(CirclingGhost *o) {
    s32 chance;
    s32 next;
    Xform turn;
    Vec3i above;

    if (race_paused == 0) {
        if ((FRAMES(frame_counter) & 1) && TICK_WHOLE) {
            o->frame = (o->frame + 1) & 3;
        }
        above.x = 0;
        above.y = o->height;
        above.z = 0;
        TurnXY(&turn, riders[o->player].pitch, riders[o->player].heading);
        TurnPoint(&turn, &above, &o->pos);
        o->pos.x += riders[o->player].drawn_pos.x;
        o->pos.y += riders[o->player].drawn_pos.y;
        o->pos.z += riders[o->player].drawn_pos.z;
        if (o->life == 0) {
            o->alpha += TickStep(o->alpha_step);
            o->size -= TickStep(0x200);
            if (o->size < 0) {
                o->size = 0;
            }
            if (o->alpha < 0) {
                o->alpha = 0;
                o->alpha_step = 16;
                next = RandomDraw();
                chance = next;
                if (next > 0) {
                    next = 0;
                    if (rider_count >= 4 && race_order[3] != o->player && chance > 0) {
                        next = race_order[3];
                    }
                    if (rider_count >= 3 && race_order[2] != o->player && chance >= 2 && !(riders[race_order[2]].flags & 0x40)) {
                        next = race_order[2];
                    }
                    if (rider_count >= 2 && race_order[1] != o->player && chance >= 3 && !(riders[race_order[1]].flags & 0x40)) {
                        next = race_order[1];
                    }
                    if (rider_count > 0 && race_order[0] != o->player && chance >= 4 && !(riders[race_order[0]].flags & 0x40)) {
                        next = race_order[0];
                    }
                    o->player = next & 3;
                }
                riders[o->player].ghost_count++;
                if (cameras[o->player].shown != 0 && ShownHere(o->player)) {
                    SoundPlay(0x53, 90);
                }
                SoundRequestOnce(0x10, &riders[o->player].pos, 127, 50);
                o->life = TICKS(300);
                ObjectSetUpdate(o, CirclingGhostUpdate);
            }
        } else {
            o->life--;
        }
    }
    DrawQueueAdd(&scene_draw_list_7, CirclingGhostDraw, o);
}

/*
 * @routine 8005EFFC GhostRise
 * WHAT IT DOES: Lets the ghost rise out of the rider who used it.
 * HOW: Two units higher and 16 clearer in two ticks; when it is all there it waits
 *   TICKS(20) for GhostLeave.
 * Entry: the ghost. Exit: nothing.
 */
void GhostRise(CirclingGhost *o) {
    Xform turn;
    Vec3i above;

    if (race_paused == 0) {
        if ((FRAMES(frame_counter) & 1) && TICK_WHOLE) {
            o->frame = (o->frame + 1) & 3;
        }
        above.x = 0;
        above.y = o->height;
        above.z = 0;
        TurnXY(&turn, riders[o->player].pitch, riders[o->player].heading);
        TurnPoint(&turn, &above, &o->pos);
        o->pos.x += riders[o->player].drawn_pos.x;
        o->pos.y += riders[o->player].drawn_pos.y;
        o->pos.z += riders[o->player].drawn_pos.z;
        o->alpha += TickStep(o->alpha_step);
        if (o->alpha >= 256) {
            o->alpha = 255;
            o->alpha_step = -32;
            o->life = TICKS(20);
            ObjectSetUpdate(o, GhostLeave);
        }
        o->height += TickStep(0x20000);
    }
    DrawQueueAdd(&scene_draw_list_7, CirclingGhostDraw, o);
}

/*
 * @routine 8005F174 GhostInit
 * WHAT IT DOES: Sets a new ghost up.
 * HOW: Clear and at full size, in the middle of its rider; finds its four pictures
 *   and plays its sound.
 * Entry: the ghost. Exit: nothing.
 */
void GhostInit(CirclingGhost *o) {
    o->height = 0x20000;
    o->alpha = 0;
    o->alpha_step = 16;
    o->frame = 0;
    o->size = 0x1000;
    o->angle = 0;
    o->pos = riders[o->player].drawn_pos;
    SpriteFind(MemoryAddress(loaded_blocks[EFFECT_IMAGES]), 35, &o->texels[0], &o->palettes[0]);
    SpriteFind(MemoryAddress(loaded_blocks[EFFECT_IMAGES]), 36, &o->texels[1], &o->palettes[1]);
    SpriteFind(MemoryAddress(loaded_blocks[EFFECT_IMAGES]), 37, &o->texels[2], &o->palettes[2]);
    SpriteFind(MemoryAddress(loaded_blocks[EFFECT_IMAGES]), 38, &o->texels[3], &o->palettes[3]);
    SoundRequestOnce(0x10, &riders[o->player].pos, 127, 50);
    ObjectSetUpdate(o, GhostRise);
}

/*
 * @routine 8005F298 GhostMake
 * WHAT IT DOES: Makes a ghost, for a rider who uses one.
 * HOW: Priority 0x62, from the common pool; nothing if that is empty.
 * Entry: the rider's number. Exit: nothing.
 */
void GhostMake(s16 rider) {
    CirclingGhost *o;

    o = (CirclingGhost *)ObjectMakeRaw(GhostInit, 0, 0x62);
    if (o != NULL) {
        o->player = rider;
    }
}
