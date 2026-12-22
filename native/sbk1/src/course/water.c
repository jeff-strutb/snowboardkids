/* Surfaces with a picture that flows over them, such as water. */
#include "sbk.h"

typedef struct {
    Gfx *setup;      /* sets the drawing up */
    Gfx *faces;      /* the triangles between the corners */
    const Vtx *source; /* the corners in the course's file */
    s16 count;       /* of the corners */
    s16 flags;
    u16 sprite;
} Surface;

typedef struct Water {
    OBJECT_HEAD(Water);
    const SbkImage *image;
    const SbkPalette *palette;
    s16 scroll;
    Vtx *corners;    /* this frame's */
    const Vtx *source;
    s16 count;
    Gfx *setup;
    Gfx *faces;
    s32 late;        /* drawn after the solid things */
    s32 second_flag; /* bit 1 of the flags in the table; never read */
} Water;
OBJECT_FITS(Water);

extern u8 first_view_of_frame;        /* the first drawing of this frame */
extern Surface water_surfaces[];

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

    if (first_view_of_frame != 0) {
        o->corners = MatrixHeapAlloc(o->count * sizeof(Vtx));
        if (o->corners != NULL) {
            for (i = 0; i < o->count; i++) {
                o->corners[i] = o->source[i];
                o->corners[i].v.tc[1] += o->scroll;
            }
        }
    }
    if (o->corners != NULL) {
        gDPPipeSync(gfx_next++);
        gSPMatrix(gfx_next++, &mtx_identity, G_MTX_LOAD);
        gSPDisplayList(gfx_next++, o->setup);
        gDPLoadTextureBlock_4b(gfx_next++, o->image, G_IM_FMT_CI, 32, 64, 0, G_TX_WRAP, G_TX_WRAP, 5, 6, 0, 0);
        gDPLoadTLUT_pal16(gfx_next++, 0, o->palette);
        gSPVertex(gfx_next++, o->corners, o->count, 0);
        gSPDisplayList(gfx_next++, o->faces);
    }
}

/*
 * @routine 8006CB50 WaterUpdate
 * WHAT IT DOES: Lets the picture flow on, even while the race is paused.
 * HOW: The scroll goes back by two dots in one of the console's frames and
 *   starts over at one height.
 * Entry: the object. Exit: nothing.
 */
void WaterUpdate(Water *o) {
    o->scroll -= TickStep(0x40);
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
    o->source = water_surfaces[o->arg].source;
    o->count = water_surfaces[o->arg].count;
    o->setup = water_surfaces[o->arg].setup;
    o->faces = water_surfaces[o->arg].faces;
    o->count = water_surfaces[o->arg].count;
    o->late = water_surfaces[o->arg].flags & 1;
    o->second_flag = water_surfaces[o->arg].flags & 2;
    ObjectSetUpdate(o, WaterUpdate);
}
