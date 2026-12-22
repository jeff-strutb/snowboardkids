/* Draws every mark the boards left this frame, sorted by image so that each
 * image is loaded once. snow_tracks.c makes them. */
#include "sbk.h"

#define FILE_EFFECTS 28
#define TRACK_IMAGES 4

typedef struct TrackStrip {
    struct TrackStrip *next;
    Vec3i *pos;
    Vtx *shape;
    Mtx *mtx;
    u8 moved; /* its matrix must be made again */
} TrackStrip;

typedef struct TrackDrawer {
    OBJECT_HEAD(TrackDrawer);
    void *image[TRACK_IMAGES];
    void *palette[TRACK_IMAGES];
} TrackDrawer;

extern Gfx *gfx_next;          /* where the frame's next drawing command goes */
extern Mtx *billboard_mtx;          /* the current view's matrix */
extern Xform xform_identity;         /* no turn, no move */
extern u8 first_view_of_frame;            /* the frame's first view is being drawn */
extern Gfx flat_drawing_begin[];                /* sets up: see-through sprites on the ground */
extern Gfx flat_drawing_end[];                /* and back */
extern s16 loaded_blocks[];                /* the loaded files' handles */
extern u16 ground_images[];                /* the effect file's image for each kind of ground */
TrackStrip *track_lists[4];       /* per image, the strips to draw */
extern void *scene_draw_list_6;

void *MemoryAddress(s32 handle);
void SpriteFind(void *file, u16 index, void **image, void **palette);
void DrawQueueAdd(void **layer, void (*draw)(), void *o);
Mtx *MatrixMake(Xform *place);
s32 ViewDrawsPoint(Vec3i *pos);
void ObjectSetUpdate(void *o, void (*update)());

/*
 * @routine 80050458 SnowTracksDraw
 * WHAT IT DOES: Draws the marks of all boards into the current view.
 * HOW: On the frame's first view every strip is told to make its matrix again.
 *   Each image is loaded only if a strip uses it, and strips out of sight are
 *   passed over.
 * Entry: the drawer, with the images. Exit: nothing.
 */
void SnowTracksDraw(Object *arg) {
    TrackDrawer *o = (TrackDrawer *)arg;
    TrackStrip *strip;
    s32 i;
    Xform place;

    place = xform_identity;
    if (first_view_of_frame != 0) {
        for (i = 0; i < TRACK_IMAGES; i++) {
            for (strip = track_lists[i]; strip != NULL; strip = strip->next) {
                strip->moved = 1;
            }
        }
    }
    gSPDisplayList(gfx_next++, flat_drawing_begin);
    for (i = 0; i < TRACK_IMAGES; i++) {
        strip = track_lists[i];
        if (strip != NULL) {
            gDPLoadTextureBlock_4b(gfx_next++, o->image[i], G_IM_FMT_CI, 16, 16, 0, G_TX_CLAMP, G_TX_CLAMP, 0, 0, 0, 0);
            gDPLoadTLUT_pal16(gfx_next++, 0, o->palette[i]);
        }
        while (strip != NULL) {
            if (ViewDrawsPoint(strip->pos)) {
                if (strip->moved != 0) {
                    strip->moved = 0;
                    place.x = strip->pos->x;
                    place.y = strip->pos->y;
                    place.z = strip->pos->z;
                    strip->mtx = MatrixMake(&place);
                }
                gSPMatrix(gfx_next++, strip->mtx, G_MTX_NOPUSH | G_MTX_LOAD | G_MTX_MODELVIEW);
                gSPMatrix(gfx_next++, billboard_mtx, G_MTX_NOPUSH | G_MTX_MUL | G_MTX_MODELVIEW);
                gSPVertex(gfx_next++, strip->shape, 4, 0);
                gSP2Triangles(gfx_next++, 3, 2, 1, 3, 1, 0);
            }
            strip = strip->next;
        }
    }
    gSPDisplayList(gfx_next++, flat_drawing_end);
}

/*
 * @routine 80050888 SnowTracksUpdate
 * WHAT IT DOES: Runs the drawer: empties the lists before the tracks fill them
 *   again and asks to be drawn.
 * HOW: It has a higher priority than the tracks, so it runs before them.
 * Entry: the drawer. Exit: nothing.
 */
void SnowTracksUpdate(TrackDrawer *o) {
    s32 i;

    for (i = 0; i < TRACK_IMAGES; i++) { track_lists[i] = NULL; }
    DrawQueueAdd(&scene_draw_list_6, SnowTracksDraw, o);
}

/*
 * @routine 800508D0 SnowTracksInit
 * WHAT IT DOES: Starts the drawer.
 * HOW: Looks up the four images in the effects file, then runs its first frame.
 * Entry: the drawer. Exit: nothing.
 */
void SnowTracksInit(Object *arg) {
    TrackDrawer *o = (TrackDrawer *)arg;
    s32 i;

    for (i = 0; i < TRACK_IMAGES; i++) {
        SpriteFind(MemoryAddress(loaded_blocks[FILE_EFFECTS]), ground_images[i], &o->image[i], &o->palette[i]);
    }
    SnowTracksUpdate(arg);
    ObjectSetUpdate(arg, SnowTracksUpdate);
}
