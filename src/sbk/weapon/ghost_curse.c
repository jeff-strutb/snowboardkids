/* The ghost a rider sets on another: it rises over his head, and when it has
 * faded away it goes over to somebody in front and holds him back. */
#include "sbk.h"

typedef struct Ghost {
    OBJECT_HEAD(Ghost);
    Vec3i pos;       /* 0x18 */
    u8 pad24[4];
    s16 angle;       /* 0x28 */
    s16 pad2A;
    void *palette[4]; /* 0x2C */
    void *image[4];  /* 0x3C */
    s32 height;      /* 0x4C: over the rider's middle */
    s16 alpha;       /* 0x50 */
    s16 alpha_step;  /* 0x52 */
    s16 wait;        /* 0x54 */
    s16 size;        /* 0x56: 0x1000 is full */
    u8 pad58;
    u8 rider;        /* 0x59: the one it is over */
    u8 frame;        /* 0x5A */
} Ghost;

/* One rider's view of the race. */
typedef struct View {
    u8 pad00[0xAC];
    s8 shown; /* 0 for a rider without a screen */
    u8 padAD[3];
} View; /* 0xB0 */

#define EFFECT_IMAGES 28 /* in the list of loaded files */

extern u8 race_paused;                     /* the race stands still */
extern s16 frame_counter;                    /* counts frames */
extern s8 rider_count;                     /* riders in the race */
extern s16 loaded_blocks[];                  /* memory handles of the loaded files */
extern void *scene_draw_list_7;                  /* draw list, see-through things */
extern u8 race_order[4];                  /* the riders in order of place */
extern View cameras[];

void *MemoryAddress(s16 handle);
u8 RandomDraw(void);
void SpriteFind(void *file, u16 index, void **image, void **palette);
void DrawQueueAdd(void *list, void (*draw)(), void *o);
void *ObjectMakeRaw(void (*update)(), u16 pool, s32 priority);
void ObjectSetUpdate(void *o, void (*update)());
s32 SoundPlay(s16 sound, s16 volume);
void SoundRequestOnce(s16 sound, void *pos, s16 volume, s16 pitch);
void TurnXY(Xform *to, s16 pitch, s16 yaw);
void TurnPoint(Xform *by, Vec3i *from, Vec3i *to);
void CirclingGhostDraw(Ghost *o);
void CirclingGhostUpdate(Ghost *o);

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
void GhostLeave(Ghost *o) {
    s32 chance;
    s32 next;
    Xform turn;
    Vec3i above;

    if (race_paused == 0) {
        if (frame_counter & 1) {
            o->frame = (o->frame + 1) & 3;
        }
        above.x = 0;
        above.y = o->height;
        above.z = 0;
        TurnXY(&turn, riders[o->rider].pitch, riders[o->rider].heading);
        TurnPoint(&turn, &above, &o->pos);
        o->pos.x += riders[o->rider].drawn_pos.x;
        o->pos.y += riders[o->rider].drawn_pos.y;
        o->pos.z += riders[o->rider].drawn_pos.z;
        if (o->wait == 0) {
            o->alpha += o->alpha_step;
            o->size -= 0x200;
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
                    if (rider_count >= 4 && race_order[3] != o->rider && chance > 0) {
                        next = race_order[3];
                    }
                    if (rider_count >= 3 && race_order[2] != o->rider && chance >= 2 && !(riders[race_order[2]].flags & 0x40)) {
                        next = race_order[2];
                    }
                    if (rider_count >= 2 && race_order[1] != o->rider && chance >= 3 && !(riders[race_order[1]].flags & 0x40)) {
                        next = race_order[1];
                    }
                    if (rider_count > 0 && race_order[0] != o->rider && chance >= 4 && !(riders[race_order[0]].flags & 0x40)) {
                        next = race_order[0];
                    }
                    o->rider = next & 3;
                }
                riders[o->rider].ghost_count++;
                if (cameras[o->rider].shown != 0) {
                    SoundPlay(0x53, 90);
                }
                SoundRequestOnce(0x10, &riders[o->rider].pos, 127, 50);
                o->wait = 300;
                ObjectSetUpdate(o, CirclingGhostUpdate);
            }
        } else {
            o->wait--;
        }
    }
    DrawQueueAdd(&scene_draw_list_7, CirclingGhostDraw, o);
}

/*
 * @routine 8005EFFC GhostRise
 * WHAT IT DOES: Lets the ghost rise out of the rider who used it.
 * HOW: Two units higher and 16 clearer each frame; when it is all there it waits
 *   20 frames for GhostLeave.
 * Entry: the ghost. Exit: nothing.
 */
void GhostRise(Ghost *o) {
    Xform turn;
    Vec3i above;
    s32 unused[1];

    if (race_paused == 0) {
        if (frame_counter & 1) {
            o->frame = (o->frame + 1) & 3;
        }
        above.x = 0;
        above.y = o->height;
        above.z = 0;
        TurnXY(&turn, riders[o->rider].pitch, riders[o->rider].heading);
        TurnPoint(&turn, &above, &o->pos);
        o->pos.x += riders[o->rider].drawn_pos.x;
        o->pos.y += riders[o->rider].drawn_pos.y;
        o->pos.z += riders[o->rider].drawn_pos.z;
        o->alpha += o->alpha_step;
        if (o->alpha >= 256) {
            o->alpha = 255;
            o->alpha_step = -32;
            o->wait = 20;
            ObjectSetUpdate(o, GhostLeave);
        }
        o->height += 0x20000;
    }
    DrawQueueAdd(&scene_draw_list_7, CirclingGhostDraw, o);
}

/*
 * @routine 8005F174 GhostInit
 * WHAT IT DOES: Sets a new ghost up.
 * HOW: Clear and at full size; finds its four pictures and plays its sound.
 * Entry: the ghost. Exit: nothing.
 */
void GhostInit(Ghost *o) {
    o->height = 0x20000;
    o->alpha = 0;
    o->alpha_step = 16;
    o->frame = 0;
    o->size = 0x1000;
    o->angle = 0;
    SpriteFind(MemoryAddress(loaded_blocks[EFFECT_IMAGES]), 35, &o->image[0], &o->palette[0]);
    SpriteFind(MemoryAddress(loaded_blocks[EFFECT_IMAGES]), 36, &o->image[1], &o->palette[1]);
    SpriteFind(MemoryAddress(loaded_blocks[EFFECT_IMAGES]), 37, &o->image[2], &o->palette[2]);
    SpriteFind(MemoryAddress(loaded_blocks[EFFECT_IMAGES]), 38, &o->image[3], &o->palette[3]);
    SoundRequestOnce(0x10, &riders[o->rider].pos, 127, 50);
    ObjectSetUpdate(o, GhostRise);
}

/*
 * @routine 8005F298 GhostMake
 * WHAT IT DOES: Makes a ghost, for a rider who uses one.
 * HOW: Priority 0x62, from the common pool; nothing if that is empty.
 * Entry: the rider's number. Exit: nothing.
 */
void GhostMake(s16 rider) {
    Ghost *o;

    o = ObjectMakeRaw(GhostInit, 0, 0x62);
    if (o != NULL) {
        o->rider = rider;
    }
}
