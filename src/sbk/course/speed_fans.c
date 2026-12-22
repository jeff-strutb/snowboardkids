/* The fans that hang along a course in the speed game: riding through one puts
 * it on the board. */
#include "sbk.h"

typedef struct FanPlace {
    s16 there;       /* not taken yet */
    s16 image;       /* its first picture; -1 ends the list */
    Vec3i pos;
} FanPlace; /* 0x10 */

typedef struct FanField {
    OBJECT_HEAD(FanField);
    Mtx *mtx;        /* 0x18: one for each */
    s16 frame;       /* 0x1C: of six */
    s16 count;       /* 0x1E */
} FanField;

#define DISPLAY_IMAGES 31 /* in the list of loaded files */
#define MATRICES_BLOCK 36
#define FAN_IMAGE 20
#define FAN_TIME 240

extern s16 frame_counter;                    /* counts frames */
extern s16 course;                    /* the course being raced */
extern Gfx *gfx_next;                   /* where the next display-list command goes */
extern Mtx *billboard_mtx;                   /* turns a flat picture towards the eye */
extern Mtx mtx_identity;                    /* the same as the RSP wants it */
extern s16 loaded_blocks[];                  /* memory handles of the loaded files */
extern void *scene_draw_list_5;                  /* draw list */
extern FanPlace *course_fan_lists[];            /* the fans of each course */
extern Vtx course_fan_corners[4];                 /* a square */
extern Gfx flat_drawing_begin[];                  /* render mode for pictures in the picture */
extern Gfx flat_drawing_end[];                  /* and back to the usual one */
extern s16 course_fan_count;                    /* fans on the course */

s32 MemoryTake(s32 size);
void *MemoryAddress(s16 handle);
void SpriteFind(void *file, u16 index, void **image, void **palette);
void DrawQueueAdd(void *list, void (*draw)(), void *o);
void MatrixSetPlace(Mtx *to, Vec3i *pos);
s32 ViewAnyNear(Vec3i *pos);
s32 ViewDrawsPoint(Vec3i *pos);
void ObjectSetUpdate(void *o, void (*update)());
void SoundRequestOnce(s16 sound, void *pos, s16 volume, s16 pitch);
void FanGive(Player *p);
s32 TouchTestRider(Vec3i *pos, s32 radius, s32 height, s16 rider);

/*
 * @routine 800651BC CourseFansDraw
 * WHAT IT DOES: Draws the fans that are still there and near the view.
 * HOW: Loads the picture again only when it is another than the last, but it is
 *   always picture 20 that is loaded, whatever frame was worked out.
 * Entry: the fans. Exit: nothing.
 */
void CourseFansDraw(Object *arg) {
    FanField *o = (FanField *)arg;
    s32 i;
    FanPlace *fan;
    s16 last;
    s32 unused;
    void *image;
    void *palette;
    s32 unused_words;

    last = -1;
    gSPDisplayList(gfx_next++, flat_drawing_begin);
    fan = course_fan_lists[course];
    for (i = 0; fan->image != -1; fan++, i++) {
        if (fan->there != 0 && ViewDrawsPoint(&fan->pos)) {
            if (last != fan->image + o->frame) {
                last = fan->image + o->frame;
                SpriteFind(MemoryAddress(loaded_blocks[DISPLAY_IMAGES]), FAN_IMAGE, &image, &palette);
                gDPLoadTextureBlock_4b(gfx_next++, image, G_IM_FMT_CI, 32, 32, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
                gDPLoadTLUT_pal16(gfx_next++, 0, palette);
            }
            gSPMatrix(gfx_next++, &o->mtx[i], G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
            gSPMatrix(gfx_next++, billboard_mtx, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);
            gSPVertex(gfx_next++, course_fan_corners, 4, 0);
            gSP2Triangles(gfx_next++, 3, 2, 1, 3, 1, 0);
        }
    }
    gSPDisplayList(gfx_next++, flat_drawing_end);
}

/*
 * @routine 80065508 CourseFansUpdate
 * WHAT IT DOES: Turns the fans and lets the first rider take them, in a pause
 *   too.
 * HOW: Within 7 units, 12 high, the fan goes, the count goes up, and he gets a
 *   fan for 240 frames: a new one, or more time for the one he has.
 * Entry: the fans. Exit: the rider's fan_time and his count.
 */
void CourseFansUpdate(FanField *o) {
    FanPlace *fan;

    fan = course_fan_lists[course];
    if (frame_counter & 1) {
        o->frame++;
    }
    if (o->frame >= 6) {
        o->frame = 0;
    }
    while (fan->image != -1) {
        if (fan->there != 0 && ViewAnyNear(&fan->pos) && TouchTestRider(&fan->pos, 0x70000, 0xC0000, 0)) {
            fan->there = 0;
            SoundRequestOnce(0x18, &fan->pos, 127, 50);
            riders[0].fans_taken++;
            if (riders[0].fan_time != 0) {
                riders[0].fan_time = FAN_TIME;
            } else {
                FanGive(&riders[0]);
            }
        }
        fan++;
    }
    DrawQueueAdd(&scene_draw_list_5, CourseFansDraw, o);
}

/*
 * @routine 8006565C CourseFansReset
 * WHAT IT DOES: Puts all fans back and makes their matrices.
 * HOW: They never move, so one matrix each does for the whole race; written out
 *   of the cache for the RSP.
 * Entry: the fans. Exit: nothing.
 */
void CourseFansReset(FanField *o) {
    FanField *field = o;
    FanPlace *fan;
    s32 i;

    fan = course_fan_lists[course];
    for (i = 0; i < field->count; i++) {
        fan->there = 1;
        o->mtx[i] = mtx_identity;
        MatrixSetPlace(&o->mtx[i], &fan->pos);
        fan++;
    }
    osWritebackDCache(o->mtx, o->count * sizeof(Mtx));
}

/*
 * @routine 80065764 CourseFansInit
 * WHAT IT DOES: Sets a course's fans up.
 * HOW: Counts them and gets memory for their matrices. A course with none keeps
 *   coming here every frame, to no effect.
 * Entry: the fans. Exit: how many there are, in course_fan_count too.
 */
void CourseFansInit(FanField *o) {
    FanPlace *fan;
    s32 count;

    count = 0;
    fan = course_fan_lists[course];
    while (fan->image != -1) {
        count++;
        fan++;
    }
    course_fan_count = count;
    o->count = count;
    if (count != 0) {
        loaded_blocks[MATRICES_BLOCK] = MemoryTake(count * sizeof(Mtx));
        o->mtx = MemoryAddress(loaded_blocks[MATRICES_BLOCK]);
        CourseFansReset(o);
        ObjectSetUpdate(o, CourseFansUpdate);
    }
}
