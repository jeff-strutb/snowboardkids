/* Surfaces with a picture that flows over them, such as water. */
#include "sbk.h"

typedef struct {
    Gfx *setup;      /* sets the drawing up */
    Gfx *faces;      /* the triangles between the corners */
    s32 source;      /* 0x8: where the corners lie in the course's file */
    s16 count;       /* 0xC: of the corners */
    s16 flags;       /* 0xE */
    u16 sprite;      /* 0x10 */
} Surface; /* 0x14 */

typedef struct Water {
    OBJECT_HEAD(Water);
    void *image;     /* 0x18 */
    void *palette;   /* 0x1C */
    s16 scroll;      /* 0x20 */
    Vtx *corners;    /* 0x24: this frame's */
    Vtx *source;     /* 0x28 */
    s16 count;       /* 0x2C */
    Gfx *setup;      /* 0x30 */
    Gfx *faces;      /* 0x34 */
    s32 late;        /* 0x38: drawn after the solid things */
    s32 second_flag; /* bit 1 of the flags in the table; never read */
} Water;

extern s16 loaded_blocks[];     /* handles of the loaded files */
extern Gfx *gfx_next;      /* where the display list goes on */
extern void *scene_draw_list_1;
extern void *scene_draw_list_7;
extern u8 first_view_of_frame;        /* the first drawing of this frame */
extern Surface water_surfaces[];
extern Mtx mtx_identity;       /* the identity */

void *MemoryAddress(s32 handle);
void *SegmentAddress(void *base, s32 offset);
void SpriteFind(void *bank, u16 index, void **image, void **palette);
void DrawQueueAdd(void **list, void (*draw)(), void *o);
void *MatrixHeapAlloc(s32 size);
void ObjectSetUpdate(void *o, void (*update)());

/*
 * @routine 8006C7F4 WaterDraw
 * WHAT IT DOES: Draws the surface with its picture moved on.
 * HOW: Once a frame the corners are copied out of the course's file and the
 *   scroll is added to their place in the picture, 32 by 64, which repeats.
 *   Without memory for the copy nothing is drawn.
 * Entry: the object. Exit: nothing.
 */
void WaterDraw(Water *o) {
    s32 i;
    s32 unused;
    s32 unused2;

    if (first_view_of_frame != 0) {
        o->corners = MatrixHeapAlloc(o->count * sizeof(Vtx));
        if (o->corners != NULL) {
            for (i = 0; i < o->count; i++) {
                o->corners[i] = o->source[i];
                o->corners[i].v.tc[1] += o->scroll;
                o->corners[i].v.tc[1] &= 0xFFFF;
            }
        }
    }
    if (o->corners != NULL) {
        gDPPipeSync(gfx_next++);
        gSPSegment(gfx_next++, 2, MemoryAddress(loaded_blocks[8]));
        gSPMatrix(gfx_next++, &mtx_identity, G_MTX_LOAD);
        gSPDisplayList(gfx_next++, o->setup);
        gDPLoadTextureBlock_4b(gfx_next++, o->image, G_IM_FMT_CI, 32, 64, 0, G_TX_WRAP, G_TX_WRAP, 5, 6, 0, 0);
        gDPLoadTLUT_pal16(gfx_next++, 0, o->palette);
        gSPVertex(gfx_next++, o->corners, o->count * 1, 0);
        gSPDisplayList(gfx_next++, o->faces);
    }
}

/*
 * @routine 8006CB50 WaterUpdate
 * WHAT IT DOES: Lets the picture flow on, even while the race is paused.
 * HOW: The scroll goes back by two dots and starts over at one height.
 * Entry: the object. Exit: nothing.
 */
void WaterUpdate(Water *o) {
    o->scroll -= 0x40;
    o->scroll &= 0x7FF;
    if (o->late != 0) {
        DrawQueueAdd(&scene_draw_list_7, WaterDraw, o);
    } else {
        DrawQueueAdd(&scene_draw_list_1, WaterDraw, o);
    }
}

/*
 * @routine 8006CBBC WaterInit
 * WHAT IT DOES: Sets up a flowing surface.
 * HOW: Copies its entry of the table; the count is written twice.
 * Entry: the object; its arg is the number of the surface. Exit: nothing.
 */
void WaterInit(Water *o) {
    SpriteFind(MemoryAddress(loaded_blocks[28]), water_surfaces[o->arg].sprite, &o->image, &o->palette);
    o->source = SegmentAddress(MemoryAddress(loaded_blocks[8]), water_surfaces[o->arg].source);
    o->count = water_surfaces[o->arg].count;
    o->setup = water_surfaces[o->arg].setup;
    o->faces = water_surfaces[o->arg].faces;
    o->count = water_surfaces[o->arg].count;
    o->late = water_surfaces[o->arg].flags & 1;
    o->second_flag = water_surfaces[o->arg].flags & 2;
    ObjectSetUpdate(o, WaterUpdate);
}
